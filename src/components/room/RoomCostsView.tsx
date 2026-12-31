import { useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';
import { ChevronDown, Info } from 'lucide-react';
import type { CostLine, RoomAction, RoomUi } from '../../contracts/room';
import { displayAmount } from '../../lib/inr';
import { AnimatedAmount } from '../AnimatedAmount';
import { AadhaButton } from '../MotionPrimitives';

type CostTab = 'monthly' | 'upfront';

interface RoomCostsViewProps {
  state: RoomUi;
  onAction: (action: RoomAction) => void;
  reducedMotion?: boolean;
}

export function RoomCostsView({
  state,
  onAction,
  reducedMotion = false,
}: RoomCostsViewProps) {
  const [activeTab, setActiveTab] = useState<CostTab>('monthly');
  const [monthlyOpen, setMonthlyOpen] = useState(true);
  const [upfrontOpen, setUpfrontOpen] = useState(true);

  const tabs: { id: CostTab; label: string; total: string | null }[] = [
    { id: 'monthly', label: 'Monthly', total: state.monthly },
    { id: 'upfront', label: 'Move-in', total: state.moveIn },
  ];

  const handleSelectTab = (id: CostTab) => {
    setActiveTab(id);
    if (id === 'monthly') {
      setMonthlyOpen(true);
    } else {
      setUpfrontOpen(true);
    }
  };

  return (
    <div className="flex flex-1 flex-col">
      <div className="flex-1 space-y-6 px-5 pt-2 pb-6">
        {/* Heading */}
        <header className="space-y-1.5">
          <p
            className="text-[11px] font-medium tracking-[0.11em] uppercase"
            style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}
          >
            {state.place} · Per person
          </p>
          <h1 className="text-[30px] leading-[1.08] font-normal tracking-[-0.025em]" style={{ fontFamily: 'var(--font-serif)' }}>
            Cost breakdown
          </h1>
          <p className="text-[14px] leading-[1.5]" style={{ color: 'var(--ink-secondary)' }}>
            Recurring monthly bills and one-time move-in cash, kept separate.
          </p>
        </header>

        {/* Minimal Apple/Spotify-inspired segmented underline tabs */}
        <div
          className="grid grid-cols-2 rounded-2xl p-1"
          style={{ backgroundColor: 'var(--bg-subtle)' }}
          role="tablist"
          aria-label="Cost categories"
        >
          {tabs.map((tab) => {
            const selected = activeTab === tab.id;
            return (
              <button
                key={tab.id}
                type="button"
                role="tab"
                aria-selected={selected}
                onClick={() => handleSelectTab(tab.id)}
                className="relative min-h-[48px] rounded-xl px-3 py-2 text-center transition-colors cursor-pointer"
                style={{ color: selected ? 'var(--ink)' : 'var(--ink-muted)' }}
              >
                {selected && (
                  <motion.span
                    layoutId={reducedMotion ? undefined : 'aadha-cost-tab'}
                    transition={{ type: 'spring', stiffness: 450, damping: 34 }}
                    className="absolute inset-0 rounded-xl shadow-sm"
                    style={{
                      backgroundColor: 'var(--bg-elevated)',
                      border: '1px solid var(--border)',
                    }}
                  />
                )}
                <span className="relative z-10 flex flex-col items-center">
                  <span className="text-[11px] font-medium uppercase tracking-[0.07em]" style={{ fontFamily: 'var(--font-mono)' }}>
                    {tab.label}
                  </span>
                  <span className={`tabular-nums text-[15px] font-semibold ${tab.total === null ? 'italic font-medium' : ''}`}>
                    {displayAmount(tab.total)}
                  </span>
                </span>
              </button>
            );
          })}
        </div>

        {/* Highlighted section renders first for responsive navigation, both expandable */}
        {activeTab === 'monthly' ? (
          <>
            <CostSection
              title="Monthly recurring"
              subtitle="Expected every month per person"
              accent="var(--accent)"
              items={state.monthlyItems}
              total={state.monthly}
              totalPaise={state.monthlyPaise}
              totalLabel="Monthly total"
              open={monthlyOpen}
              onToggle={() => setMonthlyOpen((v) => !v)}
              reducedMotion={reducedMotion}
              showShareBars
            />
            <CostSection
              title="Cash to move in"
              subtitle="Paid once before or on move-in"
              accent="var(--sage)"
              items={state.upfrontItems}
              total={state.moveIn}
              totalPaise={state.moveInPaise}
              totalLabel="Move-in total"
              open={upfrontOpen}
              onToggle={() => setUpfrontOpen((v) => !v)}
              reducedMotion={reducedMotion}
              footnote="First month is already included above — never counted twice."
            />
          </>
        ) : (
          <>
            <CostSection
              title="Cash to move in"
              subtitle="Paid once before or on move-in"
              accent="var(--accent)"
              items={state.upfrontItems}
              total={state.moveIn}
              totalPaise={state.moveInPaise}
              totalLabel="Move-in total"
              open={upfrontOpen}
              onToggle={() => setUpfrontOpen((v) => !v)}
              reducedMotion={reducedMotion}
              footnote="First month is already included above — never counted twice."
              showShareBars
            />
            <CostSection
              title="Monthly recurring"
              subtitle="Expected every month per person"
              accent="var(--sage)"
              items={state.monthlyItems}
              total={state.monthly}
              totalPaise={state.monthlyPaise}
              totalLabel="Monthly total"
              open={monthlyOpen}
              onToggle={() => setMonthlyOpen((v) => !v)}
              reducedMotion={reducedMotion}
            />
          </>
        )}

        {/* Transparent unknown-item notice */}
        <div
          className="flex items-start gap-2.5 rounded-2xl px-3.5 py-3 text-[12.5px] leading-[1.45]"
          style={{
            backgroundColor: state.moveIn === null ? 'var(--warning-bg)' : 'var(--bg-sage-tint)',
            color: state.moveIn === null ? 'var(--warning-ink)' : 'var(--sage-ink)',
          }}
        >
          <Info className="mt-0.5 h-4 w-4 shrink-0" />
          <p>
            {state.moveIn === null
              ? 'One or more move-in items are unconfirmed. Both the missing item and move-in total display “Ask resident” until confirmed — never ₹0.'
              : 'All amounts shown are per person in integer INR rupees. Genuine ₹0 charges are shown explicitly as ₹0.'}
          </p>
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
        {state.canInvite ? (
          <AadhaButton
            variant="primary"
            fullWidth
            reducedMotion={reducedMotion}
            onClick={() => onAction('reviewInvite')}
          >
            Invite a flatmate
          </AadhaButton>
        ) : (
          <AadhaButton
            variant="secondary"
            fullWidth
            reducedMotion={reducedMotion}
            onClick={() => onAction('back')}
          >
            Back to summary
          </AadhaButton>
        )}
      </footer>
    </div>
  );
}

interface CostSectionProps {
  title: string;
  subtitle: string;
  accent: string;
  items: CostLine[];
  total: string | null;
  totalPaise: number | null;
  totalLabel: string;
  open: boolean;
  onToggle: () => void;
  reducedMotion: boolean;
  footnote?: string;
  showShareBars?: boolean;
}

function CostSection({
  title,
  subtitle,
  accent,
  items,
  total,
  totalPaise,
  totalLabel,
  open,
  onToggle,
  reducedMotion,
  footnote,
  showShareBars = false,
}: CostSectionProps) {
  return (
    <section
      className="border-t pt-4"
      style={{ borderColor: 'var(--border)' }}
    >
      <button
        type="button"
        onClick={onToggle}
        aria-expanded={open}
        className="flex min-h-[48px] w-full items-center justify-between gap-3 text-left cursor-pointer"
      >
        <div className="flex items-center gap-2.5">
          <span
            className="h-2.5 w-2.5 rounded-full shrink-0"
            style={{ backgroundColor: accent }}
            aria-hidden="true"
          />
          <div>
            <h2 className="text-[16px] font-semibold tracking-[-0.015em]">{title}</h2>
            <p className="text-[12px]" style={{ color: 'var(--ink-muted)' }}>
              {subtitle}
            </p>
          </div>
        </div>
        <motion.span
          animate={reducedMotion ? undefined : { rotate: open ? 180 : 0 }}
          transition={{ type: 'spring', stiffness: 400, damping: 32 }}
          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full"
          style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink-secondary)' }}
        >
          <ChevronDown className="h-4 w-4" />
        </motion.span>
      </button>

      <AnimatePresence initial={false}>
        {open && (
          <motion.div
            initial={reducedMotion ? false : { height: 0, opacity: 0 }}
            animate={{ height: 'auto', opacity: 1 }}
            exit={reducedMotion ? undefined : { height: 0, opacity: 0 }}
            transition={{ duration: 0.28, ease: [0.22, 1, 0.36, 1] }}
            className="overflow-hidden"
          >
            <div className="space-y-3.5 pt-4">
              {items.map((item) => {
                const isUnknown = item.amount === null;
                const share =
                  showShareBars && totalPaise && totalPaise > 0 && item.amountPaise !== null
                    ? Math.max(4, Math.min(100, Math.round((item.amountPaise / totalPaise) * 100)))
                    : null;

                return (
                  <div
                    key={item.label}
                    className="space-y-1.5"
                    aria-label={`${item.label}: ${displayAmount(item.amount)}`}
                  >
                    <div className="flex items-baseline justify-between gap-4">
                      <span
                        className="text-[14.5px]"
                        style={{ color: 'var(--ink-secondary)' }}
                      >
                        {item.label}
                      </span>
                      <span
                        className={`tabular-nums text-[15px] shrink-0 ${isUnknown ? 'italic font-medium' : 'font-semibold'}`}
                        style={{ color: isUnknown ? 'var(--warning-ink)' : 'var(--ink)' }}
                      >
                        {displayAmount(item.amount)}
                      </span>
                    </div>

                    {share !== null && (
                      <div
                        className="h-1 w-full overflow-hidden rounded-full"
                        style={{ backgroundColor: 'var(--bg-subtle)' }}
                        aria-hidden="true"
                      >
                        <motion.div
                          initial={reducedMotion ? false : { width: 0 }}
                          animate={{ width: `${share}%` }}
                          transition={{ duration: 0.45, ease: [0.22, 1, 0.36, 1] }}
                          className="h-full rounded-full"
                          style={{ backgroundColor: accent }}
                        />
                      </div>
                    )}
                  </div>
                );
              })}

              {/* Authoritative total row */}
              <div
                className="flex items-baseline justify-between gap-4 border-t pt-3.5 mt-2"
                style={{ borderColor: 'var(--border-strong)' }}
              >
                <span className="text-[14px] font-semibold" style={{ color: 'var(--ink)' }}>
                  {totalLabel}
                </span>
                <div className="text-[21px] font-semibold tracking-[-0.025em]">
                  <AnimatedAmount
                    value={total}
                    paise={totalPaise}
                    reducedMotion={reducedMotion}
                    ariaLabelPrefix={totalLabel}
                  />
                </div>
              </div>

              {footnote && (
                <p className="text-[12px] leading-[1.45]" style={{ color: 'var(--ink-muted)' }}>
                  {footnote}
                </p>
              )}
            </div>
          </motion.div>
        )}
      </AnimatePresence>
    </section>
  );
}
