# AGENTS.md — SmartBulls

**Mandatory:** Read `sop.manifest.yaml`, this file, and flutter-sop `SOP-CORE.md` before tasks.

## Active modules

| Category | Module |
| --- | --- |
| Architecture | `arch-standard` |
| State | `state-bloc` |
| Navigation | `nav-gorouter` |
| Agents | `agents-core` |
| Standards | coding-dart-flutter, api-integration, env-flavors-secrets, logging-monitoring |
| Docs | living-docs |

## Rules

- Use `fvm flutter` / `fvm dart`.
- Never write test cases.
- Tokens only: `AppColors`, `AppSpacing`, `AppStrings`, `AppTypography`.
- Ambient theme: use `context.theme` / `context.textTheme` / `context.colors` / `context.colorScheme` from `core/extensions/theme_context.dart`. Do not snapshot static `AppTheme` inside widgets.
- Fonts: `AppSans` (Manrope) for UI copy; `TickerMono` (DejaVu Sans Mono) for live numbers via `AppTypography.ticker` / `heroFigure`. Never Manrope on tickers.
- Icons: [hugeicons](https://pub.dev/packages/hugeicons) via `AppIcons` + `AppIcon` (`HugeIcon`). No Material `Icons.*` / Lucide in product UI.
- No `Icons.*` / `CupertinoIcons.*` — use `AppIcons` (Lucide).
- Pre-API: simulate in remote datasources with 2s delay + jsonDecode + `TODO(api-integration)`.
- Cubit by default; Bloc when event streams earn cost.
- Navigate via `goNamed` / `pushNamed` only; side effects in `BlocListener`.
- Reference patterns from `/Users/deeppinara/Documents/develop/flutter/assesment_021` (market feed, portfolio lock, UI kit) — SmartBulls emerald brand.
