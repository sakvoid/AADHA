import { useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';
import { ArrowRight, ChevronDown, Users, ShieldCheck } from 'lucide-react';
import type { RoomAction, RoomUi } from '../../contracts/room';
import { displayAmount } from '../../lib/inr';
import { RoomHeroArtwork } from '../RoomHeroArtwork';
import { AnimatedAmount } from '../AnimatedAmount';
import { AadhaButton } from '../MotionPrimitives';

interface RoomSummaryViewProps {
  state: RoomUi;
  onAction: (action: RoomAction) => void;
  reducedMotion?: boolean;
}

export function RoomSummaryView({
  state,
  onAction,
  reducedMotion = false,
}: RoomSummaryViewProps) {
  const [previewExpanded, setPreviewExpanded] = useState(false);
  const moveInUnknown = state.moveIn === null;

  return (
    <div className="flex flex-1 flex-col">
      <div className="flex-1 space-y-6 px-5 pt-2 pb-6">
        {/* Immersive architectural hero */}
        <RoomHeroArtwork
          locality={state.place}
          residents={state.residentCount}
          stateCode={state.stateCode}
          reducedMotion={reducedMotion}
        />

        {/* Editorial headline block */}
        <header className="space-y-2.5">
          <div className="flex items-center gap-2">
            <span
              className="h-1.5 w-1.5 rounded-full"
              style={{ backgroundColor: 'var(--accent)' }}
              aria-hidden="true"
            />
            <p
              className="text-[11px] font-medium tracking-[0.11em] uppercase"
              style={{ color: 'var(--ink-secondary)', fontFamily: 'var(--font-mono)' }}
            >
              {state.place}
            </p>
          </div>

          <h1 className="text-[31px] leading-[1.06] font-normal tracking-[-0.025em]" style={{ fontFamily: 'var(--font-serif)' }}>
            {state.roomType}
          </h1>

          <div
            className="flex items-center gap-2.5 pt-0.5 text-[14px]"
            style={{ color: 'var(--ink-secondary)' }}
          >
            <div className="flex -space-x-1.5" aria-hidden="true">
              <span
                className="inline-flex h-5 w-5 items-center justify-center rounded-full border-2"
                style={{
                  backgroundColor: 'var(--ink)',
                  borderColor: 'var(--bg)',
                }}
              />
              <span
                className="inline-flex h-5 w-5 items-center justify-center rounded-full border-2"
                style={{
                  backgroundColor: 'var(--sage)',
                  borderColor: 'var(--bg)',
                }}
              />
              <span
                className="inline-flex h-5 w-5 items-center justify-center rounded-full border border-dashed"
                style={{
                  borderColor: 'var(--accent)',
                  backgroundColor: 'var(--bg-accent-tint)',
                }}
              />
            </div>
            <span className="inline-flex items-center gap-1.5 font-medium" style={{ color: 'var(--ink)' }}>
              {state.residents}
            </span>
            <span aria-hidden="true" style={{ color: 'var(--ink-muted)' }}>·</span>
            <span style={{ color: 'var(--ink-muted)' }}>1 room open</span>
          </div>
        </header>

        {/* Quiet dual cost comparison — generous space, zero clutter */}
        <section
          aria-label="Room cost summary"
          className="border-y py-5"
          style={{ borderColor: 'var(--border)' }}
        >
          <div className="grid grid-cols-2 gap-5">
            <div className="space-y-1.5 min-w-0">
              <p
                className="text-[11px] font-medium tracking-[0.07em] uppercase"
                style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}
              >
                Monthly total
              </p>
              <div className="text-[24px] leading-tight font-semibold tracking-[-0.03em] break-words">
                <AnimatedAmount
                  value={state.monthly}
                  paise={state.monthlyPaise}
                  reducedMotion={reducedMotion}
                  ariaLabelPrefix="Monthly total"
                />
              </div>
              <p className="text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                Per person, all bills
              </p>
            </div>

            <div
              className="space-y-1.5 border-l pl-5 min-w-0"
              style={{ borderColor: 'var(--border)' }}
            >
              <p
                className="text-[11px] font-medium tracking-[0.07em] uppercase"
                style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}
              >
                Cash to move in
              </p>
              <div className="text-[24px] leading-tight font-semibold tracking-[-0.03em] break-words">
                <AnimatedAmount
                  value={state.moveIn}
                  paise={state.moveInPaise}
                  reducedMotion={reducedMotion}
                  ariaLabelPrefix="Cash to move in"
                />
              </div>
              <p className="text-[12px]" style={{ color: moveInUnknown ? 'var(--warning-ink)' : 'var(--ink-muted)' }}>
                {moveInUnknown ? 'Deposit pending' : 'Includes 1st month'}
              </p>
            </div>
          </div>
        </section>

        {/* Interactive expense preview disclosure */}
        <section>
          <button
            type="button"
            onClick={() => setPreviewExpanded((prev) => !prev)}
            aria-expanded={previewExpanded}
            className="flex min-h-[48px] w-full items-center justify-between gap-3 py-1 text-left cursor-pointer"
          >
            <div>
              <p className="text-[14px] font-semibold tracking-[-0.01em]">
                Quick cost breakdown
              </p>
              <p className="text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {state.monthlyItems.length} monthly · {state.upfrontItems.length} move-in items
              </p>
            </div>
            <motion.span
              animate={reducedMotion ? undefined : { rotate: previewExpanded ? 180 : 0 }}
              transition={{ type: 'spring', stiffness: 400, damping: 30 }}
              className="flex h-8 w-8 items-center justify-center rounded-full"
              style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink-secondary)' }}
            >
              <ChevronDown className="h-4 w-4" />
            </motion.span>
          </button>

          <AnimatePresence initial={false}>
            {previewExpanded && (
              <motion.div
                initial={reducedMotion ? false : { height: 0, opacity: 0 }}
                animate={{ height: 'auto', opacity: 1 }}
                exit={reducedMotion ? undefined : { height: 0, opacity: 0 }}
                transition={{ duration: 0.25, ease: [0.22, 1, 0.36, 1] }}
                className="overflow-hidden"
              >
                <div className="space-y-2.5 pt-2 pb-1">
                  {state.monthlyItems.map((item) => (
                    <div
                      key={item.label}
                      className="flex items-baseline justify-between gap-4 text-[14px]"
                    >
                      <span style={{ color: 'var(--ink-secondary)' }}>{item.label}</span>
                      <span
                        className={`tabular-nums font-medium ${item.amount === null ? 'italic' : ''}`}
                        style={{ color: item.amount === null ? 'var(--ink-muted)' : 'var(--ink)' }}
                      >
                        {displayAmount(item.amount)}
                      </span>
                    </div>
                  ))}
                  <div
                    className="mt-2 flex items-center gap-2 rounded-xl px-3 py-2 text-[12px]"
                    style={{ backgroundColor: 'var(--bg-sage-tint)', color: 'var(--sage-ink)' }}
                  >
                    <ShieldCheck className="h-3.5 w-3.5 shrink-0" />
                    <span>Unknown charges stay labelled “Ask resident” — never zero.</span>
                  </div>
                </div>
              </motion.div>
            )}
          </AnimatePresence>
        </section>

        {/* Quiet household note */}
        <div
          className="flex items-start gap-3 rounded-2xl p-3.5"
          style={{ backgroundColor: 'var(--bg-subtle)' }}
        >
          <Users className="mt-0.5 h-4 w-4 shrink-0" style={{ color: 'var(--ink-secondary)' }} />
          <div className="space-y-0.5 text-[13px] leading-[1.45]">
            <p className="font-semibold" style={{ color: 'var(--ink)' }}>
              Two individuals, one shared pace
            </p>
            <p style={{ color: 'var(--ink-secondary)' }}>
              {state.canInvite
                ? 'As host, review the cost sheet before sharing a private 48-hour invite.'
                : 'Review every monthly and one-time figure before asking about a visit.'}
            </p>
          </div>
        </div>
      </div>

      {/* Sticky action dock */}
      <footer
        className="sticky bottom-0 z-20 border-t px-5 pt-3.5 pb-6 backdrop-blur-md"
        style={{
          backgroundColor: 'color-mix(in srgb, var(--bg) 92%, transparent)',
          borderColor: 'var(--border)',
        }}
      >
        <div className="flex flex-col gap-2.5">
          <AadhaButton
            variant="primary"
            fullWidth
            reducedMotion={reducedMotion}
            onClick={() => onAction('openCosts')}
          >
            <span>See costs</span>
            <ArrowRight className="h-4 w-4" />
          </AadhaButton>

          {state.canInvite && (
            <AadhaButton
              variant="outline"
              fullWidth
              reducedMotion={reducedMotion}
              onClick={() => onAction('reviewInvite')}
            >
              Invite a flatmate
            </AadhaButton>
          )}
        </div>
      </footer>
    </div>
  );
}
