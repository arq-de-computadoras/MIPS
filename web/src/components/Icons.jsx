// Iconos originales del escritorio (SVG de 32 x 32).

export function ChipIcon({ size = 32 }) {
  const pins = [9, 15, 21]
  return (
    <svg width={size} height={size} viewBox="0 0 32 32" aria-hidden="true">
      <g fill="#c3cddd">
        {pins.map((p) => (
          <g key={p}>
            <rect x={p} y="2" width="2" height="5" />
            <rect x={p} y="25" width="2" height="5" />
            <rect x="2" y={p} width="5" height="2" />
            <rect x="25" y={p} width="5" height="2" />
          </g>
        ))}
      </g>
      <rect x="6" y="6" width="20" height="20" rx="2" fill="#1d2b44" stroke="#6b86b5" />
      <rect x="9" y="9" width="14" height="14" rx="1" fill="none" stroke="#33496e" />
      <text x="16" y="20.5" textAnchor="middle" fontFamily="Tahoma, Verdana, sans-serif"
        fontSize="11" fontWeight="bold" fill="#8fd18f">M</text>
    </svg>
  )
}

function Page({ children, band = '#2f6fd6' }) {
  return (
    <svg width="32" height="32" viewBox="0 0 32 32" aria-hidden="true">
      <path d="M6 2h14l6 6v22H6z" fill="#fff" stroke="#7a8799" />
      <path d="M20 2v6h6" fill="#e3e8f0" stroke="#7a8799" />
      <rect x="6.5" y="9" width="19" height="4" fill={band} />
      {children}
    </svg>
  )
}

export function ReportIcon() {
  return (
    <Page>
      <rect x="9" y="16" width="14" height="1.6" fill="#9aa6b8" />
      <rect x="9" y="19.5" width="14" height="1.6" fill="#9aa6b8" />
      <rect x="9" y="23" width="9" height="1.6" fill="#9aa6b8" />
    </Page>
  )
}

export function DocIcon() {
  return (
    <Page band="#5a6b82">
      <text x="16" y="25" textAnchor="middle" fontFamily="Lucida Console, Consolas, monospace"
        fontSize="8" fontWeight="bold" fill="#33496e">.md</text>
    </Page>
  )
}

export function TestIcon() {
  return (
    <Page band="#2e8b57">
      {[16, 21].map((y) => (
        <g key={y}>
          <path d={`M9 ${y + 0.5} l2 2 l3.5 -4`} fill="none" stroke="#2e8b57" strokeWidth="1.8" />
          <rect x="16" y={y} width="7" height="1.6" fill="#9aa6b8" />
        </g>
      ))}
    </Page>
  )
}

export function GlobeIcon() {
  return (
    <svg width="32" height="32" viewBox="0 0 32 32" aria-hidden="true">
      <circle cx="16" cy="16" r="12" fill="#3b82d6" stroke="#1d4f91" />
      <path d="M8 11c3 1 4 4 7 3s2-4 5-3 3 3 4 2M7 18c3-1 5 1 6 3s4 3 6 1 4-1 6 0" fill="none" stroke="#7fd07f" strokeWidth="2.4" />
      <ellipse cx="16" cy="16" rx="5.5" ry="12" fill="none" stroke="#bfe0ff" strokeOpacity=".7" />
      <path d="M4 16h24" stroke="#bfe0ff" strokeOpacity=".7" />
    </svg>
  )
}
