import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import express, { type Request, type Response, type NextFunction } from 'express';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const PORT = Number(process.env.PORT ?? 3000);
const NODE_ENV = process.env.NODE_ENV ?? 'development';
const AADHA_ENV = (process.env.AADHA_ENV ?? 'local').toLowerCase();
const IS_PROD_AADHA = AADHA_ENV === 'production';
const ALLOW_DEMO_AUTH = (process.env.AADHA_ALLOW_DEMO_AUTH ?? 'true').toLowerCase() === 'true';
const SESSION_SIGNING_KEY = process.env.AADHA_SESSION_SIGNING_KEY ?? '';
const INVITE_DIGEST_KEY = process.env.AADHA_INVITE_DIGEST_KEY || 'local-only-invite-key';
const APP_BASE_URL = process.env.AADHA_APP_BASE_URL ?? 'https://example.invalid';

interface Identity {
  userId: string;
  adult: boolean;
}

interface CostItem {
  key: string;
  amountPaise: number | null;
}

interface RoomRecord {
  id: string;
  revision: number;
  locality: string;
  city: string;
  stateCode: string;
  roomType: string;
  residents: number;
  monthlyItems: CostItem[];
  upfrontItems: CostItem[];
  status: 'live' | 'closed';
}

interface Membership {
  roomId: string;
  userId: string;
  role: 'host' | 'viewer';
}

interface InviteRecord {
  id: string;
  roomId: string;
  digest: string;
  expiresAt: string;
  issuedBy: string;
}

class ApiError extends Error {
  constructor(
    public statusCode: number,
    public code: 'sign_in_required' | 'forbidden' | 'unavailable' | 'stale_revision' | 'rate_limited',
  ) {
    super(code);
  }
}

function calculateTotal(items: CostItem[]): number | null {
  if (items.some((item) => item.amountPaise === null)) {
    return null;
  }
  return items.reduce((sum, item) => sum + (item.amountPaise ?? 0), 0);
}

function digestSecret(secret: string): string {
  return crypto.createHmac('sha256', INVITE_DIGEST_KEY).update(secret).digest('hex');
}

// In-memory store mirroring server/app/store.py for AI Studio runtime.
const rooms = new Map<string, RoomRecord>([
  [
    'room_pune_01',
    {
      id: 'room_pune_01',
      revision: 3,
      locality: 'Baner',
      city: 'Pune',
      stateCode: 'IN-MH',
      roomType: 'Private room in a 3 BHK',
      residents: 2,
      monthlyItems: [
        { key: 'rent', amountPaise: 1_550_000 },
        { key: 'maintenance', amountPaise: 80_000 },
        { key: 'cook_cleaner', amountPaise: 90_000 },
        { key: 'utilities', amountPaise: 70_000 },
      ],
      upfrontItems: [
        { key: 'first_month', amountPaise: 1_790_000 },
        { key: 'refundable_deposit', amountPaise: 4_500_000 },
        { key: 'setup', amountPaise: 500_000 },
      ],
      status: 'live',
    },
  ],
  [
    'room_pune_unknown_deposit',
    {
      id: 'room_pune_unknown_deposit',
      revision: 4,
      locality: 'Baner',
      city: 'Pune',
      stateCode: 'IN-MH',
      roomType: 'Private room in a 3 BHK',
      residents: 2,
      monthlyItems: [
        { key: 'rent', amountPaise: 1_550_000 },
        { key: 'maintenance', amountPaise: 80_000 },
        { key: 'cook_cleaner', amountPaise: 90_000 },
        { key: 'utilities', amountPaise: 70_000 },
      ],
      upfrontItems: [
        { key: 'first_month', amountPaise: 1_790_000 },
        { key: 'refundable_deposit', amountPaise: null },
        { key: 'setup', amountPaise: 500_000 },
      ],
      status: 'live',
    },
  ],
]);

const memberships = new Map<string, Membership>([
  ['room_pune_01:user_host', { roomId: 'room_pune_01', userId: 'user_host', role: 'host' }],
  ['room_pune_01:user_viewer', { roomId: 'room_pune_01', userId: 'user_viewer', role: 'viewer' }],
  [
    'room_pune_unknown_deposit:user_host',
    { roomId: 'room_pune_unknown_deposit', userId: 'user_host', role: 'host' },
  ],
  [
    'room_pune_unknown_deposit:user_viewer',
    { roomId: 'room_pune_unknown_deposit', userId: 'user_viewer', role: 'viewer' },
  ],
]);

const invites = new Map<string, InviteRecord>();

function verifySignedToken(token: string): Identity | null {
  if (!SESSION_SIGNING_KEY || !token.includes('.')) return null;
  const idx = token.lastIndexOf('.');
  const payload = token.slice(0, idx);
  const signature = token.slice(idx + 1);
  const expected = crypto.createHmac('sha256', SESSION_SIGNING_KEY).update(payload).digest();
  try {
    const provided = Buffer.from(signature, 'base64url');
    if (expected.length !== provided.length || !crypto.timingSafeEqual(expected, provided)) {
      return null;
    }
    const decoded = Buffer.from(payload, 'base64url').toString('utf8');
    const [userId, adultFlag] = decoded.split(':', 2);
    if (!userId) return null;
    return { userId, adult: adultFlag === '1' };
  } catch {
    return null;
  }
}

function resolveIdentity(req: Request): Identity {
  const auth = req.header('authorization');
  if (!auth || !auth.startsWith('Bearer ')) {
    throw new ApiError(401, 'sign_in_required');
  }
  const token = auth.slice('Bearer '.length).trim();

  if (ALLOW_DEMO_AUTH && !IS_PROD_AADHA) {
    if (token === 'demo-host') return { userId: 'user_host', adult: true };
    if (token === 'demo-viewer') return { userId: 'user_viewer', adult: true };
    if (token === 'demo-minor') return { userId: 'user_minor', adult: false };
  }

  const identity = verifySignedToken(token);
  if (!identity) {
    throw new ApiError(401, 'sign_in_required');
  }
  return identity;
}

function getRoomAndMembership(roomId: string, identity: Identity): [RoomRecord, Membership] {
  if (!identity.adult) {
    throw new ApiError(403, 'forbidden');
  }
  const room = rooms.get(roomId);
  const membership = memberships.get(`${roomId}:${identity.userId}`);
  if (!room || !membership || room.status !== 'live') {
    throw new ApiError(404, 'unavailable');
  }
  return [room, membership];
}

async function startServer() {
  const app = express();
  app.use(express.json());

  app.get('/healthz', (_req: Request, res: Response) => {
    res.json({ status: 'ok' });
  });

  app.get('/v1/rooms/:roomId', (req: Request, res: Response, next: NextFunction) => {
    try {
      const roomId = String(req.params.roomId ?? '').trim();
      if (!roomId) throw new ApiError(404, 'unavailable');
      const identity = resolveIdentity(req);
      const [room, membership] = getRoomAndMembership(roomId, identity);
      res.json({
        id: room.id,
        revision: room.revision,
        locality: room.locality,
        city: room.city,
        stateCode: room.stateCode,
        roomType: room.roomType,
        residents: room.residents,
        monthlyItems: room.monthlyItems,
        upfrontItems: room.upfrontItems,
        monthlyPaise: calculateTotal(room.monthlyItems),
        moveInPaise: calculateTotal(room.upfrontItems),
        canInvite: membership.role === 'host',
      });
    } catch (error) {
      next(error);
    }
  });

  app.post('/v1/rooms/:roomId/invites', (req: Request, res: Response, next: NextFunction) => {
    try {
      const roomId = String(req.params.roomId ?? '').trim();
      const identity = resolveIdentity(req);
      const [room, membership] = getRoomAndMembership(roomId, identity);
      if (membership.role !== 'host') {
        throw new ApiError(403, 'forbidden');
      }
      const roomRevision = req.body?.roomRevision;
      if (typeof roomRevision !== 'number' || !Number.isInteger(roomRevision) || roomRevision !== room.revision) {
        throw new ApiError(409, 'stale_revision');
      }

      const secret = crypto.randomBytes(32).toString('base64url');
      const inviteId = `invite_${crypto.randomUUID().replaceAll('-', '')}`;
      const expiresAt = new Date(Date.now() + 48 * 60 * 60 * 1000).toISOString();

      invites.set(inviteId, {
        id: inviteId,
        roomId,
        digest: digestSecret(secret),
        expiresAt,
        issuedBy: identity.userId,
      });

      res.setHeader('Cache-Control', 'no-store');
      res.status(201).json({
        id: inviteId,
        shareUrl: `${APP_BASE_URL}/join#${secret}`,
        expiresAt,
      });
    } catch (error) {
      next(error);
    }
  });

  app.use((err: unknown, _req: Request, res: Response, _next: NextFunction) => {
    if (err instanceof ApiError) {
      res.status(err.statusCode).json({ code: err.code });
      return;
    }
    res.status(500).json({ code: 'unavailable' });
  });

  if (NODE_ENV !== 'production') {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.resolve(__dirname, 'dist');
    app.use(express.static(distDir));
    app.use((req: Request, res: Response) => {
      if (req.path.startsWith('/v1/')) {
        res.status(404).json({ code: 'unavailable' });
        return;
      }
      const indexHtml = path.join(distDir, 'index.html');
      if (fs.existsSync(indexHtml)) {
        res.sendFile(indexHtml);
      } else {
        res.status(404).send('Build output missing');
      }
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`AADHA running on http://0.0.0.0:${PORT}`);
  });
}

startServer().catch((err) => {
  console.error('Failed to start AADHA server:', err);
  process.exit(1);
});
