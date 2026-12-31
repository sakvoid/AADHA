import React, { useEffect } from 'react';
import { AnimatePresence, motion } from 'framer-motion';
import { X } from 'lucide-react';
import { AadhaLoadingMark } from './AadhaMark';

export type ButtonVariant = 'primary' | 'secondary' | 'outline' | 'ghost';

interface AadhaButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  loading?: boolean;
  fullWidth?: boolean;
  reducedMotion?: boolean;
  children: React.ReactNode;
}

export function AadhaButton({
  variant = 'primary',
  loading = false,
  fullWidth = false,
  reducedMotion = false,
  disabled,
  className = '',
  children,
  ...rest
}: AadhaButtonProps) {
  const isDisabled = Boolean(disabled || loading);

  const variantStyles: Record<ButtonVariant, React.CSSProperties> = {
    primary: {
      backgroundColor: 'var(--accent)',
      color: 'var(--accent-ink)',
      border: '1px solid transparent',
    },
    secondary: {
      backgroundColor: 'var(--ink)',
      color: 'var(--bg)',
      border: '1px solid transparent',
    },
    outline: {
      backgroundColor: 'transparent',
      color: 'var(--ink)',
      border: '1px solid var(--border-strong)',
    },
    ghost: {
      backgroundColor: 'transparent',
      color: 'var(--ink-secondary)',
      border: '1px solid transparent',
    },
  };

  return (
    <motion.button
      whileTap={!isDisabled && !reducedMotion ? { scale: 0.98 } : undefined}
      transition={{ type: 'spring', stiffness: 480, damping: 32 }}
      disabled={isDisabled}
      aria-busy={loading || undefined}
      className={[
        'inline-flex min-h-[50px] items-center justify-center gap-2 rounded-full px-5 py-3 text-[15px] font-semibold tracking-[-0.01em] transition-opacity select-none cursor-pointer',
        fullWidth ? 'w-full' : '',
        isDisabled ? 'opacity-60 cursor-not-allowed' : 'hover:opacity-92',
        className,
      ].join(' ')}
      style={variantStyles[variant]}
      {...(rest as React.ComponentProps<typeof motion.button>)}
    >
      {loading && (
        <span
          className="inline-block h-4 w-4 animate-spin rounded-full border-2 border-current border-t-transparent"
          aria-hidden="true"
        />
      )}
      {children}
    </motion.button>
  );
}

interface AadhaBottomSheetProps {
  open: boolean;
  onClose: () => void;
  title: string;
  reducedMotion?: boolean;
  children: React.ReactNode;
}

export function AadhaBottomSheet({
  open,
  onClose,
  title,
  reducedMotion = false,
  children,
}: AadhaBottomSheetProps) {
  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open, onClose]);

  return (
    <AnimatePresence>
      {open && (
        <div
          className="absolute inset-0 z-50 flex items-end justify-center"
          role="dialog"
          aria-modal="true"
          aria-label={title}
        >
          <motion.div
            className="absolute inset-0 bg-black/45"
            initial={reducedMotion ? false : { opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={reducedMotion ? undefined : { opacity: 0 }}
            transition={{ duration: 0.2 }}
            onClick={onClose}
          />
          <motion.div
            className="relative z-10 w-full rounded-t-[26px] border-t px-5 pt-3 pb-7"
            style={{
              backgroundColor: 'var(--bg-elevated)',
              borderColor: 'var(--border)',
              color: 'var(--ink)',
            }}
            initial={reducedMotion ? false : { y: '100%' }}
            animate={{ y: 0 }}
            exit={reducedMotion ? undefined : { y: '100%' }}
            transition={{ type: 'spring', stiffness: 360, damping: 34 }}
          >
            <div className="mx-auto mb-3 h-1 w-9 rounded-full" style={{ backgroundColor: 'var(--border-strong)' }} />
            <div className="mb-4 flex items-center justify-between gap-4">
              <h2 className="text-[17px] font-semibold tracking-[-0.02em]">{title}</h2>
              <button
                type="button"
                onClick={onClose}
                aria-label="Close"
                className="flex h-10 w-10 items-center justify-center rounded-full cursor-pointer"
                style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink)' }}
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            {children}
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}

export function RoomLoadingSkeleton({ reducedMotion = false }: { reducedMotion?: boolean }) {
  return (
    <div className="flex flex-col gap-5 px-5 pt-2 pb-10" role="status" aria-label="Loading room details">
      <div className="flex items-center justify-between py-2">
        <div className="aadha-skeleton h-10 w-10 rounded-full" />
        <AadhaLoadingMark reducedMotion={reducedMotion} label="Loading room" />
        <div className="w-10" />
      </div>

      <div className="aadha-skeleton w-full rounded-[22px]" style={{ aspectRatio: '16 / 10.5' }} />

      <div className="space-y-2.5">
        <div className="aadha-skeleton h-3 w-24 rounded-full" />
        <div className="aadha-skeleton h-8 w-4/5 rounded-lg" />
        <div className="aadha-skeleton h-4 w-2/3 rounded-md" />
      </div>

      <div className="grid grid-cols-2 gap-3 pt-2">
        <div className="aadha-skeleton h-24 rounded-2xl" />
        <div className="aadha-skeleton h-24 rounded-2xl" />
      </div>

      <div className="space-y-3 pt-2">
        <div className="aadha-skeleton h-12 w-full rounded-full" />
        <div className="aadha-skeleton h-12 w-full rounded-full" />
      </div>
    </div>
  );
}
