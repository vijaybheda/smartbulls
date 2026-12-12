# Decisions — SmartBulls

## ADR-001: Dual font families (Manrope + DejaVu Sans Mono)

**Date:** 2026-12-12  
**Status:** Accepted  

**Decision:** Use the same font system as assesment_021:

| Family | Asset | Use |
|--------|--------|-----|
| `AppSans` | Manrope (400/500/600/700) | All UI copy — headlines, body, labels, buttons, eyebrows |
| `TickerMono` | DejaVu Sans Mono (400/700) | Live numbers only — LTP, P&L, ROI, quantities, balances |

**Why:** Single-font apps make tickers jitter as digit widths change. Tabular mono keeps market rows stable. Manrope matches the reference trading UI. Bundled TTFs avoid runtime `google_fonts` downloads.

**API:** `AppTypography.textTheme` / `eyebrow` / `buttonLabel` → Manrope; `AppTypography.ticker` / `heroFigure` → mono. Never apply Manrope to live prices.

## ADR-002: Hugeicons for all product icons

**Date:** 2026-12-12  
**Status:** Accepted  

**Decision:** Use [`hugeicons`](https://pub.dev/packages/hugeicons) (`HugeIcon` + `HugeIcons.strokeRounded*`) behind `AppIcons` / `AppIcon`. Remove Lucide / Material `Icons.*` from product UI.

**Why:** Large consistent stroke set, SVG scaling, stroke-width control, tree-shaking. Central `AppIcons` keeps screens free of package-specific names.
