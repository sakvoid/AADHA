import { motion } from 'framer-motion';

interface RoomHeroArtworkProps {
  locality: string;
  residents: number;
  stateCode: string;
  reducedMotion?: boolean;
}

/**
 * Architectural editorial room placeholder when photographs are unavailable.
 * Drawn as a warm sunlit floor-plan vignette inspired by architectural monographs.
 * Keeps copy tasteful and honest — never pretends to be a real room photograph.
 */
export function RoomHeroArtwork({
  locality,
  residents,
  stateCode,
  reducedMotion = false,
}: RoomHeroArtworkProps) {
  const safeLocality = locality.split(',')[0]?.trim() || 'Shared home';
  const regionLabel = stateCode ? stateCode.replace('IN-', '') : 'IN';

  return (
    <div
      className="relative w-full overflow-hidden rounded-[22px] border select-none"
      style={{
        backgroundColor: 'var(--bg-subtle)',
        borderColor: 'var(--border)',
        aspectRatio: '16 / 10.5',
      }}
      role="img"
      aria-label={`Architectural illustration for a private room in ${safeLocality}. No photograph uploaded yet.`}
    >
      {/* Subtle architectural drafting grid */}
      <svg
        className="absolute inset-0 h-full w-full"
        viewBox="0 0 400 262"
        preserveAspectRatio="xMidYMid slice"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        <defs>
          <pattern id="aadha-grid" width="24" height="24" patternUnits="userSpaceOnUse">
            <path
              d="M 24 0 L 0 0 0 24"
              fill="none"
              stroke="var(--ink)"
              strokeOpacity="0.045"
              strokeWidth="0.75"
            />
          </pattern>
          <linearGradient id="sun-beam" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stopColor="var(--accent)" stopOpacity="0.16" />
            <stop offset="65%" stopColor="var(--accent)" stopOpacity="0.04" />
            <stop offset="100%" stopColor="var(--accent)" stopOpacity="0" />
          </linearGradient>
        </defs>

        <rect width="400" height="262" fill="url(#aadha-grid)" />

        {/* Soft sunlight trapezoid entering from window */}
        <motion.polygon
          points="242,32 346,32 372,226 154,226"
          fill="url(#sun-beam)"
          initial={reducedMotion ? false : { opacity: 0.7 }}
          animate={reducedMotion ? undefined : { opacity: [0.7, 1, 0.7] }}
          transition={{ duration: 6, repeat: Infinity, ease: 'easeInOut' }}
        />

        {/* Room architectural plan outer walls */}
        <rect
          x="44"
          y="32"
          width="312"
          height="194"
          rx="4"
          fill="var(--bg-elevated)"
          fillOpacity="0.72"
          stroke="var(--ink)"
          strokeOpacity="0.22"
          strokeWidth="1.5"
        />

        {/* Window opening on top-right wall */}
        <line
          x1="242"
          y1="32"
          x2="340"
          y2="32"
          stroke="var(--accent)"
          strokeWidth="3.5"
        />
        <line
          x1="242"
          y1="26"
          x2="340"
          y2="26"
          stroke="var(--ink)"
          strokeOpacity="0.28"
          strokeWidth="0.75"
          strokeDasharray="3 3"
        />

        {/* Interior partition wall dividing private room & shared living */}
        <line
          x1="196"
          y1="32"
          x2="196"
          y2="132"
          stroke="var(--ink)"
          strokeOpacity="0.2"
          strokeWidth="1.5"
        />
        {/* Door swing arc */}
        <path
          d="M196 132 L196 168 A36 36 0 0 0 232 132"
          stroke="var(--ink)"
          strokeOpacity="0.24"
          strokeWidth="1"
          strokeDasharray="3 3"
          fill="none"
        />
        <line
          x1="196"
          y1="132"
          x2="232"
          y2="132"
          stroke="var(--ink)"
          strokeOpacity="0.45"
          strokeWidth="1.6"
        />

        {/* Private bed silhouette (left side) */}
        <rect
          x="64"
          y="54"
          width="102"
          height="136"
          rx="8"
          fill="var(--bg-subtle)"
          stroke="var(--ink)"
          strokeOpacity="0.18"
          strokeWidth="1.1"
        />
        {/* Pillows */}
        <rect
          x="74"
          y="63"
          width="38"
          height="20"
          rx="5"
          fill="var(--bg-elevated)"
          stroke="var(--ink)"
          strokeOpacity="0.16"
          strokeWidth="0.9"
        />
        <rect
          x="118"
          y="63"
          width="38"
          height="20"
          rx="5"
          fill="var(--bg-elevated)"
          stroke="var(--ink)"
          strokeOpacity="0.16"
          strokeWidth="0.9"
        />
        {/* Burnt orange throw blanket (signature accent) */}
        <rect
          x="64"
          y="132"
          width="102"
          height="58"
          rx="6"
          fill="var(--accent)"
          fillOpacity="0.88"
        />
        <line
          x1="64"
          y1="146"
          x2="166"
          y2="146"
          stroke="var(--accent-ink)"
          strokeOpacity="0.35"
          strokeWidth="1"
        />

        {/* Signature two complementary halves rug in living area */}
        <g transform="translate(274, 152)">
          <path d="M-2 -42 A42 42 0 0 0 -2 42 Z" fill="var(--sage)" fillOpacity="0.55" />
          <path d="M2 -42 A42 42 0 0 1 2 42 Z" fill="var(--ink)" fillOpacity="0.09" />
          <circle cx="0" cy="0" r="14" fill="var(--bg-elevated)" stroke="var(--ink)" strokeOpacity="0.14" strokeWidth="1" />
        </g>

        {/* Study desk under window */}
        <rect
          x="236"
          y="44"
          width="98"
          height="32"
          rx="4"
          fill="var(--bg-elevated)"
          stroke="var(--ink)"
          strokeOpacity="0.22"
          strokeWidth="1.1"
        />
        {/* Minimal desk lamp dot */}
        <circle cx="318" cy="59" r="5" fill="var(--accent)" fillOpacity="0.85" />
        {/* Desk chair */}
        <circle
          cx="282"
          cy="90"
          r="11"
          fill="var(--bg-subtle)"
          stroke="var(--ink)"
          strokeOpacity="0.22"
          strokeWidth="1"
        />

        {/* Sage balcony plant */}
        <g transform="translate(334, 198)">
          <circle cx="0" cy="0" r="13" fill="var(--sage)" fillOpacity="0.8" />
          <circle cx="-6" cy="-5" r="7" fill="var(--sage)" />
          <circle cx="6" cy="4" r="6" fill="var(--sage-ink)" fillOpacity="0.22" />
        </g>

        {/* Subtle dimension ticks */}
        <line x1="44" y1="242" x2="196" y2="242" stroke="var(--ink)" strokeOpacity="0.25" strokeWidth="0.75" />
        <line x1="44" y1="238" x2="44" y2="246" stroke="var(--ink)" strokeOpacity="0.25" strokeWidth="0.75" />
        <line x1="196" y1="238" x2="196" y2="246" stroke="var(--ink)" strokeOpacity="0.25" strokeWidth="0.75" />
        <text
          x="120"
          y="254"
          textAnchor="middle"
          fill="var(--ink)"
          fillOpacity="0.45"
          fontSize="8"
          fontFamily="var(--font-mono)"
          letterSpacing="0.08em"
        >
          PRIVATE
        </text>
        <text
          x="276"
          y="254"
          textAnchor="middle"
          fill="var(--ink)"
          fillOpacity="0.45"
          fontSize="8"
          fontFamily="var(--font-mono)"
          letterSpacing="0.08em"
        >
          SHARED · 3 BHK
        </text>
      </svg>

      {/* Quiet top-left editorial plate label */}
      <div className="pointer-events-none absolute top-3.5 left-3.5 flex items-center gap-2">
        <span
          className="inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-[10px] font-medium tracking-[0.08em] uppercase"
          style={{
            backgroundColor: 'var(--bg-elevated)',
            color: 'var(--ink-secondary)',
            border: '1px solid var(--border)',
            fontFamily: 'var(--font-mono)',
          }}
        >
          Floor plan view
        </span>
      </div>

      {/* Quiet top-right region index */}
      <div className="pointer-events-none absolute top-3.5 right-3.5">
        <span
          className="inline-flex items-center rounded-full px-2 py-1 text-[10px] font-medium tracking-[0.08em]"
          style={{
            backgroundColor: 'var(--bg-elevated)',
            color: 'var(--ink-muted)',
            border: '1px solid var(--border)',
            fontFamily: 'var(--font-mono)',
          }}
        >
          {regionLabel} · {residents + 1}P
        </span>
      </div>

      {/* Subtle caption along bottom-left */}
      <div className="pointer-events-none absolute bottom-3 left-3.5 right-3.5 flex items-center justify-between">
        <span
          className="text-[10px] tracking-[0.04em]"
          style={{ color: 'var(--ink-muted)', fontFamily: 'var(--font-mono)' }}
        >
          Photos pending host upload
        </span>
      </div>
    </div>
  );
}
