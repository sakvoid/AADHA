import { motion } from 'framer-motion';

interface AadhaMarkProps {
  size?: number;
  className?: string;
  gap?: number;
  tone?: 'brand' | 'mono' | 'sage';
}

/**
 * Signature AADHA geometric emblem: two complementary halves coming together.
 * Represents shared space, mutual agreement, and two individuals meeting halfway.
 */
export function AadhaMark({ size = 24, className = '', gap = 2, tone = 'brand' }: AadhaMarkProps) {
  const leftFill = 'currentColor';
  const rightFill =
    tone === 'mono'
      ? 'currentColor'
      : tone === 'sage'
        ? 'var(--sage)'
        : 'var(--accent)';

  const halfOffset = gap / 2;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 32 32"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      className={className}
      aria-hidden="true"
    >
      {/* Left half */}
      <path
        d={`M${16 - halfOffset} 4A12 12 0 0 0 ${16 - halfOffset} 28V4Z`}
        fill={leftFill}
      />
      {/* Right complementary half */}
      <path
        d={`M${16 + halfOffset} 4A12 12 0 0 1 ${16 + halfOffset} 28V4Z`}
        fill={rightFill}
        fillOpacity={tone === 'mono' ? 0.35 : 1}
      />
    </svg>
  );
}

interface AadhaLoadingMarkProps {
  reducedMotion?: boolean;
  label?: string;
}

/**
 * Subtle loading animation where two halves gently draw together and breathe apart.
 */
export function AadhaLoadingMark({ reducedMotion = false, label = 'Loading' }: AadhaLoadingMarkProps) {
  if (reducedMotion) {
    return (
      <div className="inline-flex items-center gap-2.5" role="status" aria-label={label}>
        <AadhaMark size={28} gap={2.5} />
      </div>
    );
  }

  return (
    <div className="inline-flex items-center justify-center" role="status" aria-label={label}>
      <svg
        width={40}
        height={32}
        viewBox="0 0 40 32"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
        aria-hidden="true"
      >
        <motion.path
          d="M19 4A12 12 0 0 0 19 28V4Z"
          fill="var(--ink)"
          animate={{ x: [-3.5, 0, -3.5] }}
          transition={{ duration: 1.8, ease: [0.4, 0, 0.2, 1], repeat: Infinity }}
        />
        <motion.path
          d="M21 4A12 12 0 0 1 21 28V4Z"
          fill="var(--accent)"
          animate={{ x: [3.5, 0, 3.5] }}
          transition={{ duration: 1.8, ease: [0.4, 0, 0.2, 1], repeat: Infinity }}
        />
      </svg>
    </div>
  );
}

export function AadhaHalvesRule({ className = '' }: { className?: string }) {
  return (
    <div className={`flex items-center gap-3 ${className}`} aria-hidden="true">
      <div className="h-px flex-1" style={{ backgroundColor: 'var(--border)' }} />
      <AadhaMark size={10} gap={1.5} tone="sage" />
      <div className="h-px flex-1" style={{ backgroundColor: 'var(--border)' }} />
    </div>
  );
}
