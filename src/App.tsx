import { useCallback, useEffect, useRef, useState } from 'react';
import { MotionConfig } from 'framer-motion';
import { Moon, Sun, SlidersHorizontal, X } from 'lucide-react';
import {
  ApiFailure,
  EMPTY_ROOM_UI,
  type RoomAction,
  type RoomPage,
  type RoomPayload,
  type RoomUi,
} from './contracts/room';
import {
  fetchRoom,
  mapRoomPayloadToUi,
  requestInvite,
  type DemoRole,
  type DemoScenario,
} from './lib/roomClient';
import { safeErrorMessage } from './lib/inr';
import { AadhaMark } from './components/AadhaMark';
import { RoomScreen } from './components/room/RoomScreen';

type DeviceWidth = 320 | 390 | 430;
type ThemeMode = 'light' | 'dark';

export default function App() {
  const [theme, setTheme] = useState<ThemeMode>('light');
  const [role, setRole] = useState<DemoRole>('demo-host');
  const [scenario, setScenario] = useState<DemoScenario>('default');
  const [deviceWidth, setDeviceWidth] = useState<DeviceWidth>(390);
  const [manualReducedMotion, setManualReducedMotion] = useState(false);
  const [systemReducedMotion, setSystemReducedMotion] = useState(false);
  const [isDesktop, setIsDesktop] = useState(false);
  const [mobileControlsOpen, setMobileControlsOpen] = useState(false);

  const [ui, setUi] = useState<RoomUi>(EMPTY_ROOM_UI);
  const roomRef = useRef<RoomPayload | null>(null);
  const sharingRef = useRef(false);

  const reducedMotion = manualReducedMotion || systemReducedMotion;

  useEffect(() => {
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)');
    setSystemReducedMotion(mq.matches);
    const handler = (e: MediaQueryListEvent) => setSystemReducedMotion(e.matches);
    mq.addEventListener('change', handler);
    return () => mq.removeEventListener('change', handler);
  }, []);

  useEffect(() => {
    const mq = window.matchMedia('(min-width: 768px)');
    setIsDesktop(mq.matches);
    const handler = (e: MediaQueryListEvent) => setIsDesktop(e.matches);
    mq.addEventListener('change', handler);
    return () => mq.removeEventListener('change', handler);
  }, []);

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', theme);
  }, [theme]);

  useEffect(() => {
    document.documentElement.setAttribute('data-reduced-motion', String(reducedMotion));
  }, [reducedMotion]);

  const loadRoom = useCallback(
    async (targetRole: DemoRole, targetScenario: DemoScenario, preservePage: RoomPage = 'summary') => {
      roomRef.current = null;
      setUi((prev) => ({
        ...EMPTY_ROOM_UI,
        page: preservePage ?? prev.page,
        status: 'loading',
      }));

      // Simulated non-ready contract states for testing without leaking stale prices
      if (targetScenario === 'offline') {
        await new Promise((r) => setTimeout(r, 260));
        setUi({
          ...EMPTY_ROOM_UI,
          page: 'summary',
          status: 'offline',
          feedback: 'Could not reach the server. Check your connection and retry.',
        });
        return;
      }

      if (targetScenario === 'unavailable') {
        await new Promise((r) => setTimeout(r, 260));
        setUi({
          ...EMPTY_ROOM_UI,
          page: 'summary',
          status: 'unavailable',
          feedback: 'This room has been closed or is no longer visible to your account.',
        });
        return;
      }

      const roomId =
        targetScenario === 'unknown_deposit' ? 'room_pune_unknown_deposit' : 'room_pune_01';

      try {
        const [payload] = await Promise.all([
          fetchRoom(roomId, targetRole),
          new Promise((r) => setTimeout(r, 280)),
        ]);
        roomRef.current = payload;
        setUi(mapRoomPayloadToUi(payload, preservePage));
      } catch (err) {
        if (err instanceof ApiFailure) {
          setUi({
            ...EMPTY_ROOM_UI,
            page: preservePage,
            status: err.code === 'unavailable' ? 'unavailable' : 'offline',
            feedback: safeErrorMessage(err.code),
          });
        } else {
          setUi({
            ...EMPTY_ROOM_UI,
            page: preservePage,
            status: 'offline',
            feedback: 'Could not load this room. Try again.',
          });
        }
      }
    },
    [],
  );

  useEffect(() => {
    void loadRoom(role, scenario, 'summary');
  }, [role, scenario, loadRoom]);

  const handleAction = useCallback(
    async (action: RoomAction) => {
      switch (action) {
        case 'retry': {
          const nextScenario = scenario === 'offline' ? 'default' : scenario;
          if (nextScenario !== scenario) {
            setScenario(nextScenario);
          } else {
            await loadRoom(role, scenario, 'summary');
          }
          return;
        }

        case 'back': {
          setUi((prev) => {
            if (prev.status !== 'ready') {
              return prev;
            }
            const nextPage: RoomPage =
              prev.page === 'invite' ? 'costs' : prev.page === 'costs' ? 'summary' : 'summary';
            if (roomRef.current) {
              return mapRoomPayloadToUi(roomRef.current, nextPage);
            }
            return { ...prev, page: nextPage, feedback: null };
          });
          return;
        }

        case 'openCosts': {
          if (!roomRef.current) return;
          setUi(mapRoomPayloadToUi(roomRef.current, 'costs'));
          return;
        }

        case 'reviewInvite': {
          if (!roomRef.current) return;
          setUi(mapRoomPayloadToUi(roomRef.current, 'invite'));
          return;
        }

        case 'shareInvite': {
          const room = roomRef.current;
          if (!room || !room.canInvite || sharingRef.current) return;
          sharingRef.current = true;
          setUi(mapRoomPayloadToUi(room, 'invite', { sharing: true }));

          try {
            // Single-use invite issued server-side; secret URL is intentionally never rendered in UI.
            await requestInvite(room.id, room.revision, role);
            const nowLabel = new Date().toLocaleTimeString([], {
              hour: '2-digit',
              minute: '2-digit',
            });
            setUi(
              mapRoomPayloadToUi(room, 'invite', {
                sharing: false,
                feedback: 'Private invite ready to share. It expires in 48 hours.',
                inviteSharedAt: nowLabel,
              }),
            );
          } catch (err) {
            const msg =
              err instanceof ApiFailure
                ? safeErrorMessage(err.code)
                : 'Invite was not shared. Try again.';
            setUi(mapRoomPayloadToUi(room, 'invite', { sharing: false, feedback: msg }));
          } finally {
            sharingRef.current = false;
          }
          return;
        }
      }
    },
    [role, scenario, loadRoom],
  );

  const controlsContent = (
    <div className="space-y-5">
      {/* Theme */}
      <div className="space-y-2">
        <p className="text-[11px] font-medium uppercase tracking-[0.09em]" style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}>
          Appearance
        </p>
        <div className="grid grid-cols-2 gap-1.5 rounded-xl p-1" style={{ backgroundColor: 'var(--bg-subtle)' }}>
          {(['light', 'dark'] as ThemeMode[]).map((mode) => (
            <button
              key={mode}
              type="button"
              onClick={() => setTheme(mode)}
              className="flex min-h-[38px] items-center justify-center gap-1.5 rounded-lg text-[13px] font-medium capitalize transition-colors cursor-pointer"
              style={{
                backgroundColor: theme === mode ? 'var(--bg-elevated)' : 'transparent',
                color: theme === mode ? 'var(--ink)' : 'var(--ink-muted)',
                border: theme === mode ? '1px solid var(--border)' : '1px solid transparent',
              }}
            >
              {mode === 'light' ? <Sun className="h-3.5 w-3.5" /> : <Moon className="h-3.5 w-3.5" />}
              {mode}
            </button>
          ))}
        </div>
      </div>

      {/* Role */}
      <div className="space-y-2">
        <p className="text-[11px] font-medium uppercase tracking-[0.09em]" style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}>
          Access role
        </p>
        <div className="grid grid-cols-2 gap-1.5 rounded-xl p-1" style={{ backgroundColor: 'var(--bg-subtle)' }}>
          {[
            { id: 'demo-host' as DemoRole, label: 'Host' },
            { id: 'demo-viewer' as DemoRole, label: 'Viewer' },
          ].map((item) => (
            <button
              key={item.id}
              type="button"
              onClick={() => setRole(item.id)}
              className="flex min-h-[38px] items-center justify-center rounded-lg text-[13px] font-medium transition-colors cursor-pointer"
              style={{
                backgroundColor: role === item.id ? 'var(--bg-elevated)' : 'transparent',
                color: role === item.id ? 'var(--ink)' : 'var(--ink-muted)',
                border: role === item.id ? '1px solid var(--border)' : '1px solid transparent',
              }}
            >
              {item.label}
            </button>
          ))}
        </div>
      </div>

      {/* Contract state */}
      <div className="space-y-2">
        <p className="text-[11px] font-medium uppercase tracking-[0.09em]" style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}>
          Room state
        </p>
        <div className="flex flex-col gap-1">
          {[
            { id: 'default' as DemoScenario, label: 'Ready · Baner, Pune (₹67,900)' },
            { id: 'unknown_deposit' as DemoScenario, label: 'Ready · Deposit unknown' },
            { id: 'offline' as DemoScenario, label: 'Offline' },
            { id: 'unavailable' as DemoScenario, label: 'Unavailable' },
          ].map((item) => {
            const active = scenario === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => {
                  setScenario(item.id);
                  setMobileControlsOpen(false);
                }}
                className="flex min-h-[38px] items-center justify-between rounded-xl px-3 text-left text-[13px] font-medium transition-colors cursor-pointer"
                style={{
                  backgroundColor: active ? 'var(--bg-elevated)' : 'transparent',
                  color: active ? 'var(--ink)' : 'var(--ink-secondary)',
                  border: active ? '1px solid var(--border-strong)' : '1px solid transparent',
                }}
              >
                <span>{item.label}</span>
                {active && (
                  <span
                    className="h-2 w-2 rounded-full shrink-0"
                    style={{ backgroundColor: 'var(--accent)' }}
                  />
                )}
              </button>
            );
          })}
        </div>
      </div>

      {/* Screen jump */}
      {ui.status === 'ready' && (
        <div className="space-y-2">
          <p className="text-[11px] font-medium uppercase tracking-[0.09em]" style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}>
            M1 flow
          </p>
          <div className="grid grid-cols-3 gap-1.5 rounded-xl p-1" style={{ backgroundColor: 'var(--bg-subtle)' }}>
            {(['summary', 'costs', 'invite'] as RoomPage[]).map((p) => (
              <button
                key={p}
                type="button"
                onClick={() => {
                  if (roomRef.current) {
                    setUi(mapRoomPayloadToUi(roomRef.current, p));
                  }
                  setMobileControlsOpen(false);
                }}
                className="flex min-h-[36px] items-center justify-center rounded-lg text-[12.5px] font-medium capitalize transition-colors cursor-pointer"
                style={{
                  backgroundColor: ui.page === p ? 'var(--bg-elevated)' : 'transparent',
                  color: ui.page === p ? 'var(--ink)' : 'var(--ink-muted)',
                  border: ui.page === p ? '1px solid var(--border)' : '1px solid transparent',
                }}
              >
                {p}
              </button>
            ))}
          </div>
        </div>
      )}

      {/* Viewport width (desktop only) */}
      <div className="hidden md:block space-y-2">
        <p className="text-[11px] font-medium uppercase tracking-[0.09em]" style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}>
          Phone width
        </p>
        <div className="grid grid-cols-3 gap-1.5 rounded-xl p-1" style={{ backgroundColor: 'var(--bg-subtle)' }}>
          {([320, 390, 430] as DeviceWidth[]).map((w) => (
            <button
              key={w}
              type="button"
              onClick={() => setDeviceWidth(w)}
              className="flex min-h-[36px] items-center justify-center rounded-lg text-[12px] font-medium tabular-nums transition-colors cursor-pointer"
              style={{
                backgroundColor: deviceWidth === w ? 'var(--bg-elevated)' : 'transparent',
                color: deviceWidth === w ? 'var(--ink)' : 'var(--ink-muted)',
                border: deviceWidth === w ? '1px solid var(--border)' : '1px solid transparent',
                fontFamily: 'var(--font-mono)',
              }}
            >
              {w}px
            </button>
          ))}
        </div>
      </div>

      {/* Reduced motion */}
      <label className="flex min-h-[40px] items-center justify-between gap-3 cursor-pointer">
        <span className="text-[13px] font-medium" style={{ color: 'var(--ink-secondary)' }}>
          Reduced motion
        </span>
        <input
          type="checkbox"
          checked={manualReducedMotion}
          onChange={(e) => setManualReducedMotion(e.target.checked)}
          className="h-4 w-4 accent-[var(--accent)] cursor-pointer"
        />
      </label>
    </div>
  );

  return (
    <MotionConfig reducedMotion={reducedMotion ? 'always' : 'user'}>
      <div
        className="min-h-dvh w-full transition-colors duration-200"
        style={{ backgroundColor: 'var(--frame-backdrop)', color: 'var(--ink)' }}
      >
        {/* Desktop layout: editorial companion rail + live phone canvas */}
        <div className="mx-auto flex min-h-dvh w-full max-w-[1040px] flex-col items-center justify-center md:flex-row md:items-center md:gap-14 md:px-8 md:py-10">
          {/* Desktop side companion */}
          <aside className="hidden w-[290px] shrink-0 md:flex md:flex-col md:gap-7">
            <div className="space-y-3">
              <div className="inline-flex items-center gap-2.5">
                <AadhaMark size={26} gap={2} />
                <span className="text-[15px] font-bold tracking-[0.14em] uppercase" style={{ fontFamily: 'var(--font-mono)' }}>
                  AADHA
                </span>
              </div>
              <h2 className="text-[32px] leading-[1.05] font-normal tracking-[-0.025em]" style={{ fontFamily: 'var(--font-serif)' }}>
                Two halves, one shared pace.
              </h2>
              <p className="text-[13.5px] leading-[1.55]" style={{ color: 'var(--ink-secondary)' }}>
                M1 room summary, cost breakdown, and private host invite flow. Backed by the live OpenAPI room contract.
              </p>
            </div>

            <div className="border-t pt-6" style={{ borderColor: 'var(--border)' }}>
              {controlsContent}
            </div>
          </aside>

          {/* Phone canvas: full-bleed on mobile, framed device on desktop */}
          <div className="relative flex w-full flex-1 flex-col md:flex-none md:items-center">
            <div
              className="relative flex min-h-dvh w-full flex-col overflow-hidden transition-[width] duration-300 md:h-[820px] md:min-h-0 md:max-h-[90dvh] md:rounded-[38px]"
              style={{
                width: isDesktop ? `${deviceWidth}px` : undefined,
                maxWidth: '100%',
                backgroundColor: 'var(--bg)',
                boxShadow: 'var(--shadow-device)',
              }}
            >
              {/* Scrollable app surface */}
              <div className="aadha-scroll flex flex-1 flex-col overflow-y-auto">
                <RoomScreen
                  state={ui}
                  onAction={handleAction}
                  reducedMotion={reducedMotion}
                />
              </div>

              {/* Compact mobile preview toggle floating subtly in bottom-right */}
              <button
                type="button"
                onClick={() => setMobileControlsOpen(true)}
                aria-label="Open preview controls"
                className="fixed top-3 right-3 z-40 flex h-10 w-10 items-center justify-center rounded-full border md:hidden cursor-pointer"
                style={{
                  backgroundColor: 'var(--bg-elevated)',
                  borderColor: 'var(--border)',
                  color: 'var(--ink-secondary)',
                }}
              >
                <SlidersHorizontal className="h-4 w-4" />
              </button>

              {mobileControlsOpen && (
                <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/45 md:hidden">
                  <div
                    className="w-full rounded-t-[26px] border-t px-5 pt-4 pb-8"
                    style={{
                      backgroundColor: 'var(--bg-elevated)',
                      borderColor: 'var(--border)',
                    }}
                  >
                    <div className="mb-4 flex items-center justify-between">
                      <span className="text-[16px] font-semibold">Preview controls</span>
                      <button
                        type="button"
                        onClick={() => setMobileControlsOpen(false)}
                        aria-label="Close preview controls"
                        className="flex h-9 w-9 items-center justify-center rounded-full cursor-pointer"
                        style={{ backgroundColor: 'var(--bg-subtle)' }}
                      >
                        <X className="h-4 w-4" />
                      </button>
                    </div>
                    {controlsContent}
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
    </MotionConfig>
  );
}
