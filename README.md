# SmartBulls

<p align="center">
  <img src="assets/branding/app_icon_1024.png" alt="SmartBulls logo" width="120" />
</p>

<p align="center">
  <strong>Learn · practice · paper-trade Equity, F&amp;O and Crypto — one Flutter app</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-8E24AA?style=for-the-badge" alt="State" />
  <img src="https://img.shields.io/badge/Nav-go__router-4CAF50?style=for-the-badge" alt="Navigation" />
  <img src="https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-FF6F00?style=for-the-badge" alt="Platforms" />
</p>

> **NOTE: I BUILT THIS FOR DEMO PURPOSES ONLY. NO RECRUITER ASKED ME TO DO THIS. I DEVELOPED IT TO MIMIC FINTECH REALTIME UPDATES IN-APP AND TO SHOWCASE THAT EXPERIENCE.**

An integrated retail financial learning and simulated multi-asset trading app
for Indian traders and beginners. Paper-trade Equity, F&O and Crypto with
virtual capital, complete structured courses and quizzes, compete in PracTests,
and earn SmartBonus (`SB`) coins — all in one Flutter experience.

Prices are simulated; everything else behaves like a real product —
persistence survives restarts, money is exact (paise), and the UI stays smooth
under live ticks.

| Resource | Link |
|---|---|
| **Package / application ID** | `com.smartbulls.smartbulls` |
| **Dart package name** | `smartbulls` |
| **Support** | `bhedavijay489@gmail.com` |

---

## Showcase

End-to-end walkthrough of home, markets, portfolio and learn — light and dark,
live mock quotes, and floating nav.

<p align="center">
  <img src="screenshots/smartbull.gif" alt="SmartBulls app showcase" width="360" />
</p>

[`screenshots/smartbull.gif`](screenshots/smartbull.gif)

### Screenshots

Frames pulled from the walkthrough GIF — light and dark side by side.

| Scene | Light | Dark |
|---|:---:|:---:|
| Home | <img src="screenshots/home-light.png" width="180" alt="Home light"> | <img src="screenshots/home-dark.png" width="180" alt="Home dark"> |
| Markets — Equity watchlist | <img src="screenshots/markets-equity-light.png" width="180" alt="Equity light"> | <img src="screenshots/markets-equity-dark.png" width="180" alt="Equity dark"> |
| Markets — F&O | <img src="screenshots/markets-fno-light.png" width="180" alt="F&O light"> | <img src="screenshots/markets-fno-dark.png" width="180" alt="F&O dark"> |
| Markets — Crypto | <img src="screenshots/markets-crypto-light.png" width="180" alt="Crypto light"> | <img src="screenshots/markets-crypto-dark.png" width="180" alt="Crypto dark"> |
| Instant order sheet | <img src="screenshots/order-sheet-light.png" width="180" alt="Order sheet light"> | <img src="screenshots/order-sheet-dark.png" width="180" alt="Order sheet dark"> |
| Portfolio | <img src="screenshots/portfolio-light.png" width="180" alt="Portfolio light"> | — |
| Learn Hub | <img src="screenshots/learn-light.png" width="180" alt="Learn light"> | — |
| Profile / appearance | <img src="screenshots/profile-light.png" width="180" alt="Profile light"> | <img src="screenshots/profile-dark.png" width="180" alt="Profile dark"> |

---

## Run

```bash
fvm flutter pub get
fvm flutter run
```

No API keys or backend required for v1. Flutter stable **3.50** / Dart **3.14**
(pinned via FVM). Platforms: Android + iOS.

```bash
fvm flutter analyze   # very_good_analysis
fvm dart format .
```

Release APK: `fvm flutter build apk --release --split-per-abi`.

App / notification icons use the brand mark from
[smartbulls.com/images/sm3.png](https://www.smartbulls.com/images/sm3.png)
(`assets/branding/`).

---

## What is where

| Area | Screens / entry | Core logic |
|---|---|---|
| Onboarding & auth | Welcome, mobile entry, OTP, profile+PIN, PIN unlock | `AuthCubit`, `SessionCubit`, secure PIN storage |
| Home | Tab 1 — hero portfolio, segment launchers, discovery | `PortfolioRepository` + `MarketBloc` join |
| Markets | Tab 2 — Equity / F&O / Crypto watchlist + order sheet | `MockFeedEngine`, `MarketDataRepository`, `MarketBloc` |
| Portfolio | Tab 3 — Positions / Orders / Segment summary | `PortfolioRepository` (locked order execution) |
| Learn | Tab 4 — Courses / Quizzes / PracTests | Seeded course / quiz / contest datasources |
| Wallet & utilities | Profile, top-up, refer, account, FAQs, support, notifications | Wallet ledger + SB coins |
| Shell | Frosted `FloatingNavBar` (BackdropFilter) + bell / profile | `MarketBloc` pause on lifecycle |

Instrument seed data: `assets/seed/instruments.json` (Equity, F&O, Crypto with
previous close and tick size).

---

## Architecture

```mermaid
flowchart LR
  subgraph UI
    Home --- Markets --- Portfolio --- Learn
  end
  subgraph Blocs
    MB[MarketBloc]
    AC[AuthCubit]
    TC[ThemeCubit]
  end
  subgraph Data
    MDR[MarketDataRepository] --> ENG[MockFeedEngine]
    PR[PortfolioRepository]
    AR[AuthRepository]
  end
  UI --> Blocs
  MB --> MDR
  Markets --> MB
  Portfolio --> PR
  PR -. "LTP at submit" .-> MDR
  AC --> AR
```

```
lib/
  app/            MaterialApp, router, AppDependencies, theme
  core/           money, strings, extensions (context.theme / colors)
  shared/         market feed, portfolio, settings, UI kit, motion
  features/       onboarding, auth, home, markets, portfolio, learn, …
```

**SOP modules:** `arch-standard`, `state-bloc`, `nav-gorouter` (see
`sop.manifest.yaml`). Repositories own data and streams; Cubits/Blocs turn them
into UI state; widgets read ambient theme via `context.theme` /
`context.colors` / `context.textTheme` — never static theme snapshots.

### Theme access (required pattern)

```dart
@override
Widget build(BuildContext context) {
  final theme = context.theme;       // ThemeData
  final colors = context.colors;     // AppColors extension
  final text = context.textTheme;    // TextTheme
  // …
  Text('Title', style: text.titleLarge);
  Text(price, style: AppTypography.ticker(size: 15, color: colors.textPrimary));
}
```

Light / dark / system mode is driven by `ThemeCubit` and applied through
`MaterialApp.router(theme:, darkTheme:, themeMode:)`. Widgets must not call
`AppTheme.light()` themselves.

---

## Realtime behaviour

- **One feed.** A single timer drives a pure `MockFeedEngine`. Watchlists,
  portfolio MTM and order execution share the same quotes.
- **Exact tick rate.** Fractional carry converts elapsed time into ticks so
  configured rates stay accurate despite timer drift.
- **Rebuild isolation.** `LiveQuotePrice` uses `BlocSelector` per symbol;
  quotes compare by `(symbol, seq)` so one tick rebuilds one price cell.
  Rows sit behind `RepaintBoundary`.
- **Lifecycle.** The feed pauses when the app is backgrounded and resumes on
  return so battery and CPU stay sane.

## Money

All amounts are integer paise (`Money`); percentages are basis points
(`BasisPoints`). Display uses Indian grouping (`₹1,00,000.00`) and a true
minus sign. Catalog prices are decimal strings parsed without floating point.

## Orders

Market orders execute under a repository lock at the LTP read *inside* the
lock, deduct margin + simulated charges, and persist before publishing.
Limit / SL orders reserve pending amount until fill or cancel. Insufficient
balance routes to Top-Up plans.

Registration credits **₹1,00,000** virtual capital; referral completion grants
**100 SB** to both parties.

## Design

- **Colours:** SmartBulls emerald brand tokens (`AppColors`) — gain/loss reserved
  for numbers; segment accents for F&O / Equity / Crypto.
- **Type:** Manrope (`AppSans`) for UI copy; DejaVu Sans Mono (`TickerMono`) with
  tabular figures for live prices so digits never jitter.
- **Motion:** `flutter_animate` entrances, price flash on tick, brand pulse on
  splash/welcome; respects `MediaQuery.disableAnimationsOf`.
- **Icons:** [Hugeicons](https://pub.dev/packages/hugeicons) stroke-rounded via `AppIcons` / `AppIcon` (no Material `Icons.*`).
- **Platform:** Launcher + notification icon from brand mark; Android
  notification small icon is a white silhouette of the same mark.
- **Shell:** Adaptive glass / Material chrome via `adaptive_platform_ui`;
  floating nav paints above content (sheets use the root navigator).

## Pre-API data

Remote datasources simulate latency (`Future.delayed`) and parse JSON through
DTOs with `// TODO(api-integration): …` comments. No standalone mock packages.

## Trade-offs and next steps

- Feed is in-process; a live exchange feed would implement the same
  `PriceSource` / `MarketDataRepository` surface.
- Payments, SMS OTP and push are out of scope for v1 (interfaces ready).

## Credits

Manrope (SIL OFL) and DejaVu Sans Mono (Bitstream Vera) are bundled under
`assets/fonts/`. Brand mark © SmartBulls. Market prices are simulated for
education — not investment advice.
