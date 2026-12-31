import { useEffect, useState } from 'react';
import { displayAmount } from '../lib/inr';

interface AnimatedAmountProps {
  value: string | null;
  paise: number | null;
  className?: string;
  reducedMotion?: boolean;
  /** Accessible label prefix (e.g. "Monthly total") */
  ariaLabelPrefix?: string;
}

/**
 * Displays formatted INR currency strings with crisp tabular numerals.
 * Smoothly counts between known rupee values; renders "Ask resident" immediately when null.
 */
export function AnimatedAmount({
  value,
  paise,
  className = '',
  reducedMotion = false,
  ariaLabelPrefix,
}: AnimatedAmountProps) {
  const [displayed, setDisplayed] = useState<string>(displayAmount(value));

  useEffect(() => {
    if (value === null || paise === null || reducedMotion) {
      setDisplayed(displayAmount(value));
      return;
    }

    const targetRupees = Math.trunc(paise / 100);
    // Start slightly below for subtle editorial arrival
    const startRupees = Math.max(0, Math.round(targetRupees * 0.86));
    const duration = 360;
    const startTime = performance.now();
    let frameId = 0;

    const formatRupees = (r: number): string => {
      const digits = Math.abs(r).toString();
      if (digits.length <= 3) return `₹${digits}`;
      const lastThree = digits.slice(-3);
      let prefix = digits.slice(0, -3);
      const groups: string[] = [];
      while (prefix.length > 2) {
        groups.unshift(prefix.slice(-2));
        prefix = prefix.slice(0, -2);
      }
      groups.unshift(prefix);
      return `₹${groups.join(',')},${lastThree}`;
    };

    const tick = (now: number) => {
      const elapsed = now - startTime;
      const t = Math.min(1, elapsed / duration);
      // easeOutCubic
      const eased = 1 - Math.pow(1 - t, 3);
      const current = Math.round(startRupees + (targetRupees - startRupees) * eased);
      setDisplayed(t < 1 ? formatRupees(current) : value);
      if (t < 1) {
        frameId = requestAnimationFrame(tick);
      }
    };

    frameId = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frameId);
  }, [value, paise, reducedMotion]);

  const isUnknown = value === null;
  const fullLabel = ariaLabelPrefix ? `${ariaLabelPrefix}: ${displayAmount(value)}` : undefined;

  return (
    <span
      className={`tabular-nums ${isUnknown ? 'italic font-medium' : ''} ${className}`}
      style={isUnknown ? { color: 'var(--ink-muted)' } : undefined}
      aria-label={fullLabel}
    >
      {displayed}
    </span>
  );
}
