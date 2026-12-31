import { AnimatePresence, motion } from 'framer-motion';
import { ChevronLeft } from 'lucide-react';
import type { RoomAction, RoomPage, RoomUi } from '../../contracts/room';
import { AadhaMark } from '../AadhaMark';
import { RoomLoadingSkeleton } from '../MotionPrimitives';
import { NonReadyStateView } from '../StateViews';
import { RoomSummaryView } from './RoomSummaryView';
import { RoomCostsView } from './RoomCostsView';
import { RoomInviteView } from './RoomInviteView';

export interface RoomScreenProps {
  state: RoomUi;
  onAction: (action: RoomAction) => void;
  reducedMotion?: boolean;
}

const PAGE_INDEX: Record<RoomPage, number> = {
  summary: 0,
  costs: 1,
  invite: 2,
};

const PAGE_TITLE: Record<RoomPage, string> = {
  summary: 'Rooms & flatmates',
  costs: 'Cost sheet',
  invite: 'Private invite',
};

/**
 * Canonical M1 RoomScreen widget migrated to React/TypeScript.
 * Strictly renders supplied RoomUi state and emits RoomAction callbacks only.
 */
export function RoomScreen({
  state,
  onAction,
  reducedMotion = false,
}: RoomScreenProps) {
  const stepIndex = PAGE_INDEX[state.page];
  const isReady = state.status === 'ready';

  return (
    <div
      className="relative flex min-h-full flex-1 flex-col"
      style={{ backgroundColor: 'var(--bg)', color: 'var(--ink)' }}
    >
      {/* Top navigation bar (hidden only during skeleton loading which has its own balanced header) */}
      {state.status !== 'loading' && (
        <header
          className="sticky top-0 z-30 flex items-center justify-between px-4 py-2.5 backdrop-blur-md"
          style={{
            backgroundColor: 'color-mix(in srgb, var(--bg) 90%, transparent)',
          }}
        >
          <button
            type="button"
            onClick={() => onAction('back')}
            aria-label="Back"
            className="flex h-12 w-12 items-center justify-center rounded-full transition-colors cursor-pointer"
            style={{ color: 'var(--ink)' }}
          >
            <ChevronLeft className="h-5 w-5" strokeWidth={2} />
          </button>

          <div className="flex flex-col items-center gap-1">
            <div className="flex items-center gap-1.5">
              <AadhaMark size={16} gap={1.5} />
              <span className="text-[13px] font-semibold tracking-[-0.01em]">
                {isReady ? PAGE_TITLE[state.page] : 'Rooms & flatmates'}
              </span>
            </div>

            {isReady && (
              <div className="flex items-center gap-1" aria-label={`Step ${stepIndex + 1} of 3`}>
                {[0, 1, 2].map((i) => (
                  <span
                    key={i}
                    className="h-1 rounded-full transition-all duration-300"
                    style={{
                      width: i === stepIndex ? '18px' : '5px',
                      backgroundColor: i <= stepIndex ? 'var(--accent)' : 'var(--border-strong)',
                    }}
                  />
                ))}
              </div>
            )}
          </div>

          {/* Right spacer keeps title optically centered */}
          <div className="flex h-12 w-12 items-center justify-center">
            {isReady && state.revision !== null && (
              <span
                className="text-[10px] font-medium tracking-[0.06em]"
                style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}
                title={`Room revision ${state.revision}`}
              >
                R{state.revision}
              </span>
            )}
          </div>
        </header>
      )}

      {/* Body content switched strictly on status + page */}
      <AnimatePresence mode="wait" initial={false}>
        {state.status === 'loading' && (
          <motion.div
            key="loading"
            className="flex flex-1 flex-col"
            initial={reducedMotion ? false : { opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={reducedMotion ? undefined : { opacity: 0 }}
            transition={{ duration: 0.18 }}
          >
            <RoomLoadingSkeleton reducedMotion={reducedMotion} />
          </motion.div>
        )}

        {(state.status === 'offline' || state.status === 'unavailable') && (
          <motion.div
            key={state.status}
            className="flex flex-1 flex-col"
            initial={reducedMotion ? false : { opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            exit={reducedMotion ? undefined : { opacity: 0, y: -8 }}
            transition={{ duration: 0.24, ease: [0.22, 1, 0.36, 1] }}
          >
            <NonReadyStateView
              kind={state.status}
              feedback={state.feedback}
              onAction={onAction}
              reducedMotion={reducedMotion}
            />
          </motion.div>
        )}

        {isReady && (
          <motion.main
            key={state.page}
            className="flex flex-1 flex-col"
            initial={reducedMotion ? false : { opacity: 0, x: 14 }}
            animate={{ opacity: 1, x: 0 }}
            exit={reducedMotion ? undefined : { opacity: 0, x: -12 }}
            transition={{ type: 'spring', stiffness: 360, damping: 34 }}
          >
            {state.page === 'summary' && (
              <RoomSummaryView
                state={state}
                onAction={onAction}
                reducedMotion={reducedMotion}
              />
            )}
            {state.page === 'costs' && (
              <RoomCostsView
                state={state}
                onAction={onAction}
                reducedMotion={reducedMotion}
              />
            )}
            {state.page === 'invite' && (
              <RoomInviteView
                state={state}
                onAction={onAction}
                reducedMotion={reducedMotion}
              />
            )}
          </motion.main>
        )}
      </AnimatePresence>
    </div>
  );
}
