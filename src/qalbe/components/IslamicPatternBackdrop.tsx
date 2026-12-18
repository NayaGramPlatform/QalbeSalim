import React from 'react';

/**
 * Lightweight, GPU-composited Islamic geometric background (8-point Rub el Hizb star lattice).
 * Uses only transform & opacity keyframes so CPU, RAM, and battery usage stay minimal.
 * Automatically pauses when the user enables prefers-reduced-motion.
 */
export const IslamicPatternBackdrop: React.FC = () => {
  return (
    <div
      aria-hidden="true"
      className="pointer-events-none fixed inset-0 z-0 overflow-hidden select-none"
    >
      {/* Subtle luminous radial light washes */}
      <div className="qs-ambient-glow absolute -left-24 -top-24 h-80 w-80 rounded-full bg-sky-200/35 blur-3xl dark:bg-cyan-700/15" />
      <div
        className="qs-ambient-glow absolute -right-24 top-1/3 h-96 w-96 rounded-full bg-emerald-200/30 blur-3xl dark:bg-emerald-700/15"
        style={{ animationDelay: '-11s' }}
      />

      {/* Repeating subtle Islamic 8-point star geometric lattice */}
      <svg
        className="qs-pattern-drift h-[112%] w-[112%] -ml-[6%] -mt-[6%] text-[#0284C7]/[0.055] dark:text-cyan-300/[0.045]"
        xmlns="http://www.w3.org/2000/svg"
      >
        <defs>
          <pattern
            id="qs-islamic-lattice"
            width="96"
            height="96"
            patternUnits="userSpaceOnUse"
          >
            <g fill="none" stroke="currentColor" strokeWidth="1">
              <rect x="28" y="28" width="40" height="40" />
              <rect x="28" y="28" width="40" height="40" transform="rotate(45 48 48)" />
              <circle cx="48" cy="48" r="14" />
              <path d="M48 0 L48 20 M48 76 L48 96 M0 48 L20 48 M76 48 L96 48" strokeOpacity="0.65" />
            </g>
          </pattern>
        </defs>
        <rect width="100%" height="100%" fill="url(#qs-islamic-lattice)" />
      </svg>

      {/* Slow rotating floating Rub el Hizb medallion accent */}
      <svg
        viewBox="0 0 240 240"
        className="qs-star-rotate absolute -right-14 bottom-24 h-64 w-64 text-[#059669]/[0.07] dark:text-emerald-300/[0.06]"
        fill="none"
        stroke="currentColor"
        strokeWidth="1.25"
      >
        <rect x="52" y="52" width="136" height="136" />
        <rect x="52" y="52" width="136" height="136" transform="rotate(45 120 120)" />
        <circle cx="120" cy="120" r="88" strokeDasharray="4 6" />
        <circle cx="120" cy="120" r="46" />
      </svg>
    </div>
  );
};
