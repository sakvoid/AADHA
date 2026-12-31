import { WifiOff, Home } from 'lucide-react';
import type { RoomAction } from '../contracts/room';
import { AadhaButton } from './MotionPrimitives';
import { AadhaHalvesRule } from './AadhaMark';

interface NonReadyStateProps {
  kind: 'offline' | 'unavailable';
  feedback: string | null;
  onAction: (action: RoomAction) => void;
  reducedMotion?: boolean;
}

/**
 * Calm, editorial offline and unavailable states.
 * Never exposes stale prices or active invite buttons.
 */
export function NonReadyStateView({
  kind,
  feedback,
  onAction,
  reducedMotion = false,
}: NonReadyStateProps) {
  const isOffline = kind === 'offline';

  return (
    <div className="flex flex-1 flex-col justify-between px-6 pt-12 pb-8">
      <div className="flex flex-1 flex-col items-start justify-center">
        <div
          className="mb-6 flex h-14 w-14 items-center justify-center rounded-2xl"
          style={{
            backgroundColor: isOffline ? 'var(--bg-accent-tint)' : 'var(--bg-subtle)',
            color: isOffline ? 'var(--accent)' : 'var(--ink-secondary)',
          }}
        >
          {isOffline ? <WifiOff className="h-6 w-6" strokeWidth={1.75} /> : <Home className="h-6 w-6" strokeWidth={1.75} />}
        </div>

        <p
          className="mb-2 text-[11px] font-medium tracking-[0.1em] uppercase"
          style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}
        >
          {isOffline ? 'Connection interrupted' : 'Listing closed'}
        </p>

        <h1 className="text-[28px] leading-[1.12] font-semibold tracking-[-0.03em]">
          {isOffline ? 'You appear to be offline.' : 'Room no longer available'}
        </h1>

        <p
          className="mt-3 max-w-[30ch] text-[15px] leading-[1.55]"
          style={{ color: 'var(--ink-secondary)' }}
        >
          {feedback ??
            (isOffline
              ? 'Prices and invite status are hidden until we can confirm the latest details from the household.'
              : 'This room has been filled, paused, or removed by its residents.')}
        </p>

        <AadhaHalvesRule className="mt-8 w-full max-w-[160px]" />
      </div>

      <div className="flex flex-col gap-3 pt-6">
        {isOffline ? (
          <>
            <AadhaButton
              variant="primary"
              fullWidth
              reducedMotion={reducedMotion}
              onClick={() => onAction('retry')}
            >
              Retry
            </AadhaButton>
            <AadhaButton
              variant="outline"
              fullWidth
              reducedMotion={reducedMotion}
              onClick={() => onAction('back')}
            >
              Back
            </AadhaButton>
          </>
        ) : (
          <AadhaButton
            variant="secondary"
            fullWidth
            reducedMotion={reducedMotion}
            onClick={() => onAction('back')}
          >
            Back
          </AadhaButton>
        )}
      </div>
    </div>
  );
}
