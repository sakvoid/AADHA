import {
  ApiFailure,
  type CostLine,
  type FailureCode,
  type InvitePayload,
  type RoomPage,
  type RoomPayload,
  type RoomUi,
} from '../contracts/room';
import { formatInrPaise, labelForCostKey } from './inr';

export type DemoRole = 'demo-host' | 'demo-viewer';
export type DemoScenario = 'default' | 'unknown_deposit' | 'offline' | 'unavailable';

export async function fetchRoom(
  roomId: string,
  token: DemoRole,
): Promise<RoomPayload> {
  const response = await fetch(`/v1/rooms/${encodeURIComponent(roomId)}`, {
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: 'application/json',
    },
  });

  if (!response.ok) {
    let code: FailureCode = 'unavailable';
    try {
      const body = (await response.json()) as { code?: FailureCode };
      if (body.code) code = body.code;
    } catch {
      // fall through
    }
    throw new ApiFailure(code);
  }

  return (await response.json()) as RoomPayload;
}

export async function requestInvite(
  roomId: string,
  roomRevision: number,
  token: DemoRole,
): Promise<InvitePayload> {
  const response = await fetch(`/v1/rooms/${encodeURIComponent(roomId)}/invites`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
      Accept: 'application/json',
    },
    body: JSON.stringify({ roomRevision }),
  });

  if (!response.ok) {
    let code: FailureCode = 'unavailable';
    try {
      const body = (await response.json()) as { code?: FailureCode };
      if (body.code) code = body.code;
    } catch {
      // fall through
    }
    throw new ApiFailure(code);
  }

  return (await response.json()) as InvitePayload;
}

export function mapRoomPayloadToUi(
  room: RoomPayload,
  page: RoomPage,
  extras?: { sharing?: boolean; feedback?: string | null; inviteSharedAt?: string | null },
): RoomUi {
  const toLine = (key: string, amountPaise: number | null): CostLine => ({
    label: labelForCostKey(key),
    amount: formatInrPaise(amountPaise),
    amountPaise,
  });

  return {
    page,
    status: 'ready',
    place: `${room.locality}, ${room.city}`,
    roomType: room.roomType,
    residents:
      room.residents === 1
        ? '1 current resident'
        : `${room.residents} current residents`,
    residentCount: room.residents,
    monthly: formatInrPaise(room.monthlyPaise),
    moveIn: formatInrPaise(room.moveInPaise),
    monthlyPaise: room.monthlyPaise,
    moveInPaise: room.moveInPaise,
    monthlyItems: room.monthlyItems.map((i) => toLine(i.key, i.amountPaise)),
    upfrontItems: room.upfrontItems.map((i) => toLine(i.key, i.amountPaise)),
    canInvite: room.canInvite,
    sharing: extras?.sharing ?? false,
    feedback: extras?.feedback ?? null,
    inviteSharedAt: extras?.inviteSharedAt ?? null,
    revision: room.revision,
    stateCode: room.stateCode,
  };
}
