# Design System: Flanki Workspace

## 0. Calibration Dials
- `DESIGN_VARIANCE: 3/10` (2-pane desktop browser/editor, centered study stage)
- `MOTION_INTENSITY: 3/10` (150-220ms transitions, 0.94 FSRS press, 3D flip; no decorative loops)
- `VISUAL_DENSITY: 6/10` (8/12/16px rhythm, `tabular-nums` on counts & intervals)

## 1. Visual Theme & Atmosphere
Mochi/RemNote reading clarity + **Shadcn Zinc** precision for distraction-free FSRS spaced repetition, grammar drills, and mock exams across Desktop & Mobile.
- **Light (Studio Paper):** Unified `#FCFCFD` page/cards (no white-on-tinted mismatch), `#F3F4F7` wells, `#14151B` ink, `1px` `#E2E4EA` hairlines.
- **Dark (Night Carbon):** `#0C0D12` page, `#14161D` cards, `#1E2028` wells, `#F5F6FA` ink, `#272A34` hairlines.

## 2. Color Tokens (`:root`, `.dark`, Tailwind)
Primary `#16171D`; FSRS/Heatmap/Flags are semantic status signals only. Zero `#FFFFFF` or `#000000`.
```css
:root{--bg-page:#FCFCFD;--bg-card:#FCFCFD;--bg-subtle:#F3F4F7;--shadow-card:0 1px 2px rgba(20,21,27,.04);--brand-primary:#16171D;--brand-dark:#0C0D12;--brand-soft:#ECEEF2;--brand-ink:#F8F9FB;--ink-primary:#14151B;--ink-muted:#5E616E;--border-hairline:#E2E4EA;--border-focus:#16171D;--rating-again:#DC2626;--rating-again-soft:#FEF2F2;--rating-again-ink:#991B1B;--rating-hard:#D97706;--rating-hard-soft:#FFFBEB;--rating-hard-ink:#92400E;--rating-good:#2563EB;--rating-good-soft:#EFF6FF;--rating-good-ink:#1E40AF;--rating-easy:#16A34A;--rating-easy-soft:#F0FDF4;--rating-easy-ink:#166534;--streak-flame:#EA580C;--cram-amber:#D97706;--cram-soft:#FFFBEB;--heatmap-l1:#DCFCE7;--heatmap-l2:#4ADE80;--heatmap-l3:#16A34A;--flag-red:#DC2626;--flag-orange:#EA580C;--flag-green:#16A34A;--flag-blue:#2563EB;--flag-pink:#DB2777;--flag-cyan:#0891B2;--flag-purple:#7C3AED}
.dark{--bg-page:#0C0D12;--bg-card:#14161D;--bg-subtle:#1E2028;--brand-primary:#F5F6FA;--brand-dark:#E4E6EE;--brand-soft:#232631;--brand-ink:#0C0D12;--ink-primary:#F5F6FA;--ink-muted:#9EA2B0;--border-hairline:#272A34;--border-focus:#F5F6FA;--rating-again:#F87171;--rating-again-soft:#2B1418;--rating-again-ink:#FCA5A5;--rating-hard:#FB923C;--rating-hard-soft:#2A1D12;--rating-hard-ink:#FDBA74;--rating-good:#60A5FA;--rating-good-soft:#132036;--rating-good-ink:#93C5FD;--rating-easy:#34D399;--rating-easy-soft:#112920;--rating-easy-ink:#6EE7B7;--heatmap-l1:#14532D;--heatmap-l2:#15803D;--heatmap-l3:#4ADE80}
```
- **Tailwind `theme.extend`:** `colors:{page:'var(--bg-page)',card:'var(--bg-card)',subtle:'var(--bg-subtle)',brand:{DEFAULT:'var(--brand-primary)',dark:'var(--brand-dark)',soft:'var(--brand-soft)',ink:'var(--brand-ink)'},ink:{DEFAULT:'var(--ink-primary)',muted:'var(--ink-muted)'},hairline:'var(--border-hairline)'}`, `borderRadius:{md:'8px',lg:'12px'}`, `boxShadow:{card:'var(--shadow-card)'}`.

## 3. Typography Rules
- **Sans/Mono:** `Be Vietnam Pro` (`font-display:swap`, `-0.02em` titles, `1.5` body, `1.2` heads) + `JetBrains Mono` (`tabular-nums` for counts, FSRS metrics, timers, `<kbd>`).
- **Scale:** Title `24px` desktop / `18px` mobile (`w700`); Card `16-20px` (`w600`); Body `16px` (`14px` dense lists, max `65ch`); Nav/CTA `14px` (`w600`); `<kbd>`/badge `12px` (`11px` keycaps), sentence case, untracked. Banned: `Inter`, generic serifs, uppercase eyebrows.

## 4. Components & 8 States
- **Buttons:** Flat fill/`1px` border, `8px` radius, `min-h-[40px]-44px` (`44x44px` icon, `48px` rating bar). 1 primary CTA/screen. Instant `:focus-visible` (`2px` `--border-focus`, `2px` offset). `:active` scale `0.97` (`0.94` rating). `:disabled`: muted fill + ink + `cursor-not-allowed` + `disabled` attr.
- **Cards (Zero Nesting):** `1px` hairline, `8-12px` radius; inner rows use `divide-y` or borderless `bg-subtle` wells. **Legacy Refactor:** Flatten `DeckStatsBar` into 1 card with `divide-x` cells/wells (no bordered `StatMiniBox` inside card); replace fire emoji with `local_fire_department` (`aria-hidden="true"`).
- **Inputs/Chips/States:** `40px` search (`8px` radius); `32px` pills (`whitespace-nowrap shrink-0`). Layout-matched skeleton shimmer (`motion-reduce:animate-none`, no bare spinners); composed Empty State (icon + guide + 1 CTA); inline Error + retry.
- **Shell:** Desktop (`>=1024px`) `240px` sidebar (`Flanki` + `FSRS v5`, 6 tabs `Ctrl+1..6`, sync); Tablet `72px` rail; Mobile `<600px` 4-tab bottom pill bar (hidden in Study/Exam).

## 5. Layout, Motion & Sloplint Floor (0 FAIL)
- **Containers:** Decks `960px`, Study `760px`, Browser `420px`+detail, Grammar/Exam `1200px`, Stats/Settings `880px`. `overflow-x:clip`, `min-h-dvh`, `min-w-0`+`truncate`.
- **Motion:** Explicit `transition-colors`/`transition-transform` (`150-220ms`, `cubic-bezier(0.22,1,0.36,1)`), no `transition:all`; `prefers-reduced-motion:reduce` reset.
- **Floor:** CSS line 1 `/* Hallmark · shape: app screen · genre: modern-minimal · ... */`. Zero `#FFFFFF`/`#000000`, zero `transition:all`, zero nested cards, zero purple/blue glows, zero emoji icons, zero em/en-dashes in HTML copy, zero fake metrics (real data: `Từ vựng IELTS 7.5+`, `JLPT N2`, `Unit 01: Present Simple vs. Present Continuous`, `FSRS v5`).
