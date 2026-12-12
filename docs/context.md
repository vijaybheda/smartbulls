# SmartBulls — project context

Living context for humans and agents working in this repo. Prefer this file plus
`AGENTS.md`, `DECISIONS.md`, `sop.manifest.yaml`, and `README.md` before large
changes.

---

## Purpose and disclaimer

**What this is:** A Flutter redesign / portfolio demo of a retail fintech
learning + simulated multi-asset trading app inspired by SmartBulls (Equity,
F&O, Crypto paper trading, courses, quizzes, PracTests, wallet / SB coins).

**What this is not:** An official SmartBulls product, production backend, or
recruiter take-home assignment.

> **NOTE: BUILT FOR DEMO PURPOSES ONLY. NO RECRUITER ASKED FOR THIS WORK. BUILT
> TO MIMIC FINTECH REALTIME UPDATES IN-APP AND TO SHOWCASE ENGINEERING /
> UX APPROACH.**

Prices are simulated. Not investment advice. Release APKs are currently signed
with **debug** keys for sideload demos (not Play Store–ready).

| Item | Value |
|---|---|
| GitHub | https://github.com/vijaybheda/smartbulls |
| Package / application ID | `com.smartbulls.smartbulls` |
| Dart package | `smartbulls` |
| Version | `1.0.0+1` (pubspec + git tag) |
| Author contact | `bhedavijay489@gmail.com` · +91 75672 73674 · https://vijaybheda.is-a.dev/ |

---

## Why it was built (session / hiring context)

- Author applied for a **Flutter Developer** role listed on
  [smartbulls.com/career.html](https://www.smartbulls.com/career.html).
- Built this redesign in a short focused window (~hours) as a concrete sample of
  how work is done — architecture, live-feel market UI, light/dark, shipping an
  installable APK and a public README with GIF + screenshots.
- Follow-up outreach targets included `hr@smartbulls.com` /
  `support@smartbulls.com`, with openness to SmartBulls or sister company
  **IKON Marketing Consultants** mobile openings.
- Reference UI / engineering patterns: assessment-style trading apps (e.g.
  `zerotwoone_trade` / assesment_021 market feed, portfolio lock, UI kit) with
  **SmartBulls emerald** branding instead of the reference brand.

---

## Toolchain

| Tool | Version / note |
|---|---|
| Flutter | **3.50.1** (FVM — use `fvm flutter` / `fvm dart`) |
| Dart | **3.14.0** |
| Platforms | Android + iOS (min Android SDK 24, iOS 14 per SOP) |
| Analysis | `very_good_analysis` |
| SOP modules | `arch-standard`, `state-bloc`, `nav-gorouter`, agents-core, living-docs |

**Agent rules (hard):**

- Never author test cases (human-owned).
- Tokens only: `AppColors`, `AppSpacing`, `AppStrings`, `AppTypography`.
- Ambient theme via `context.theme` / `context.colors` / `context.textTheme` /
  `context.colorScheme` — never snapshot static `AppTheme` inside widgets.
- Icons: [hugeicons](https://pub.dev/packages/hugeicons) via `AppIcons` /
  `AppIcon` — no Material `Icons.*` / Lucide / CupertinoIcons in product UI.
- Pre-API: remote datasources use delay + `jsonDecode` + `TODO(api-integration)`.
- Cubit by default; Bloc when event streams justify cost.
- Navigate with `goNamed` / `pushNamed`; side effects in `BlocListener`.

---

## Architecture snapshot

```
lib/
  app/            MaterialApp.router, AppDependencies, theme, GoRouter
  core/           money (paise), strings, theme_context extensions
  shared/         market feed, portfolio, settings, UI kit, motion
  features/       onboarding, auth, home, markets, portfolio, learn,
                  practests, wallet, profile, notifications, …
  debug/          screenshot tour (--dart-define=SCREENSHOT_TOUR=true)
```

**Layers:** presentation → domain → data (feature-first folders).

**State:**

- `MarketBloc` — live quotes from `MockFeedEngine` / `MarketDataRepository`
- `AuthCubit` / `SessionCubit` — guest explore, OTP-shaped flow, PIN
- `ThemeCubit` — light / dark / system

**Navigation:** `go_router` with root `navigatorKey`; shell tabs + stacked
routes for profile/wallet/learn detail.

**Money:** integer **paise** (`Money`) and basis points; Indian grouping display;
no floating point for catalog prices.

**Orders:** repository lock; LTP read inside lock; margin + simulated charges;
insufficient balance → top-up plans. Registration credit ₹1,00,000 virtual;
referral completion grants 100 SB (simulated).

**Realtime behaviour:**

- One feed timer → `MockFeedEngine`
- Fractional tick carry for stable rates
- `LiveQuotePrice` + `BlocSelector` / `(symbol, seq)` equality
- Feed pauses on app background

---

## Product surfaces

| Area | Notes |
|---|---|
| Onboarding / auth | Welcome carousel, mobile entry, OTP, profile+PIN, unlock, guest explore |
| Home | Hero portfolio card, Equity/F&O/Crypto trade launchers, quiz/courses/refer |
| Markets | Segment paging Equity → F&O → Crypto; Watchlist / Orders / Positions; live chip |
| Instant order sheet | Buy/Sell, Market/Limit, product type, qty; **root navigator** so sheet sits above floating nav |
| Portfolio | Positions / Orders / Segment summary |
| Learn | Courses, quizzes, PracTests contest terminal |
| Wallet / profile | Top-up, refer, FAQs, support, about, appearance toggle |
| Shell | Frosted / adaptive floating `FloatingNavBar`; bell + profile |

**UI polish decisions from build:**

- Floating nav: no white body slab; clearance via scroll padding / sheet insets
  (`FloatingNavBar.clearance`), not a opaque footer pad that reads as a card.
- Markets: flat multi-page `PageView` for nested horizontal paging (segment +
  watchlist/orders/positions) without gesture fights.
- Instrument avatars: `fast_cached_network_image` + monogram fallback; equity
  CDN 403s silenced (`showErrorLog: false`, null image URLs where needed).
- Adaptive glass / Material chrome via `adaptive_platform_ui` where appropriate.
- Brand icons / splash from `assets/branding/` (sm3-derived mark).

---

## Design system

| Token | Role |
|---|---|
| `AppColors` | Emerald brand; gain/loss reserved for numbers; segment accents |
| `AppSans` / Manrope | UI copy |
| `TickerMono` / DejaVu Sans Mono | Live numbers only (`AppTypography.ticker` / `heroFigure`) |
| `AppIcons` / Hugeicons stroke-rounded | All product icons |
| `AppMotion` / `flutter_animate` | Entrances, tick flash; respect reduce-motion |

See `DECISIONS.md` ADR-001 (fonts) and ADR-002 (Hugeicons).

---

## Screenshots and showcase

| Asset | Role |
|---|---|
| `screenshots/smartbull.gif` | Compressed walkthrough (~20 MB) — light + dark flows |
| `screenshots/*-light.png` / `*-dark.png` | Still frames for README table (home, markets segments, order sheet, portfolio, learn, profile) |
| README Showcase | GIF + side-by-side light/dark table |

Screenshot tour helper: `lib/debug/screenshot_tour.dart` +
`tool/capture_tour.sh` (when present). Enable with
`--dart-define=SCREENSHOT_TOUR=true`. Tour must use **router navigator
context** for sheets (MaterialApp.builder context has no Navigator).

iPhone Duo / multi-display simulators need `simctl io … screenshot --display=1`
(and optionally `--display=3`).

---

## Releases

| Item | Detail |
|---|---|
| Git tag | `1.0.0+1` (annotated) on GitHub |
| Universal APK | `releases/smartbulls-1.0.0+1.apk` (local; do not commit large APKs) |
| Split APKs | `build/app/outputs/flutter-apk/app-{armeabi-v7a,arm64-v8a,x86_64}-release.apk` |
| Build | `fvm flutter build apk --release` / `--split-per-abi` |
| Lint workaround | `android/app/build.gradle.kts` sets `lint { checkReleaseBuilds = false }` to avoid AGP `lintVital` crash in `image_picker_android` |

Suggested GitHub Release page:
https://github.com/vijaybheda/smartbulls/releases/new?tag=1.0.0%2B1

---

## Run / analyze

```bash
fvm flutter pub get
fvm flutter run
fvm flutter analyze
fvm dart format .
```

No API keys required for v1. Seed instruments: `assets/seed/instruments.json`.

---

## Known pitfalls (agents)

1. **Bottom sheets under nav** — always `useRootNavigator: true` + bottom
   padding ≥ floating nav clearance.
2. **Screenshot tour Navigator errors** — use
   `router.routerDelegate.navigatorKey.currentContext`, not the
   `MaterialApp.builder` context.
3. **Release APK lintVital** — already disabled for release; do not re-enable
   without fixing the upstream lint/JDK issue.
4. **Debug image 403 spam** — equity logo URLs may 403; keep cache logging off
   and monogram fallbacks.
5. **Do not commit** `build/`, `.dart_tool/`, `tool/.capture_*`, huge raw GIFs,
   or `releases/*.apk` unless explicitly requested.
6. **Tests** — do not add test files per project policy.

---

## Doc map

| File | Role |
|---|---|
| `README.md` | Public pitch, showcase, run instructions |
| `docs/context.md` | This file — full working context |
| `AGENTS.md` | Agent operating rules |
| `DECISIONS.md` | ADRs |
| `sop.manifest.yaml` | Active SOP modules + deviations |

---

## Changelog of this demo ship (high level)

1. Scaffold Flutter app with feature-first layout, BLoC/Cubit, go_router.
2. Market mock feed, portfolio lock, order sheet, learn/wallet/profile shells.
3. Emerald theme, dual fonts, Hugeicons, floating adaptive nav.
4. Public README with demo disclaimer, GIF, light/dark stills.
5. Tag `1.0.0+1`, release APK build path documented for GitHub Releases.
