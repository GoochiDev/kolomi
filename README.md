# Kolomi

**Save your spare change.** Kolomi rounds up every purchase to the next dollar and drops the difference into a savings jar. Give the jar a goal, watch it fill, and lock it so you can't touch the money early.

> Kolomi is a fictional brand made for a portfolio project. The app runs in demo mode with sample spending: no real money, cards or banks.

One Flutter codebase runs on **iPhone, Android and the web**.

![Kolomi screens](test/shots/02-home.png)

## What it does

| Screen | What you can do |
|---|---|
| Welcome | Three short intro pages (round-ups, locked goals, progress), then your name |
| Home | Total saved with a 30-day line, today's and this month's round-ups, the goal you're saving for, a spending insight and recent payments |
| Log payment | Pick a recent place or type one; see $4.60 become $5.00, then a coin drops into the jar and the goal ticks up |
| Activity | 30-day totals, filter by category, every payment grouped by day |
| Goals | Available vs locked money, the active goal with its jar, locked goals in amber, and new goals with an icon |
| Goal detail | Jar, key figures, weekly round-ups chart; lock for 2 weeks to 6 months (no early unlock) or move savings to spending |
| Settings | Round-up boost (1x, 2x, 3x), your name, reset the demo |

## Design

A calm, credible money app rather than a cartoon one: one deep green brand colour on warm paper, amber only for locked money, red only for destructive actions. Fraunces (a serif) for headings and big balances, IBM Plex Sans for everything else, whose figures are all the same width so amounts line up. Cards vary by job: a dark hero balance, compact stat tiles, list rows, a measured jar, charts and a locked-goal card. Motion is small and purposeful: balances count up, lines draw in, jars fill, tiles press in, and tabs cross-fade.

## How it's built

- **Flutter 3.50 / Dart 3.14**, Material via `material_ui`
- **State:** one `ChangeNotifier` (`lib/store.dart`) shared with an `InheritedNotifier`, no extra state library
- **Saving:** `shared_preferences` keeps the demo data on the device as JSON
- **Money in cents:** every amount is a whole number of cents, so there are no rounding errors (`lib/money.dart`)
- **Custom drawing:** the jar, the savings line and the weekly bars are `CustomPainter`s with animated values (`lib/widgets/`)
- **Animations:** implicit animations for numbers, meters and charts, staggered reveals, plus an `AnimationController` for the padlock snap
- **Fonts:** Fraunces and IBM Plex Sans ship inside the app (`assets/google_fonts`, SIL Open Font License)
- **Demo data:** a seeded month of payments at made-up merchants, so the charts have a real shape
- **Tests:** unit tests for the round-up maths, and screenshot tests that render every screen

```
lib/
  main.dart            app start, theme, phone frame on wide screens
  theme.dart           colours, type and the Panel surface
  models.dart          Goal, Purchase, categories, quick-pick merchants
  money.dart           round-up maths and dollar formatting
  store.dart           app state + saving
  demo_data.dart       a believable month of spending
  widgets/             jar, charts, payment rows, motion helpers
  screens/             onboarding, home, activity, goals, goal detail, settings, log-payment sheet
```

## Run it

You need **Flutter 3.50 or newer**. Check with `flutter --version`; if it's older, run `flutter upgrade`.

```bash
flutter pub get
flutter run -d chrome      # web
flutter run                # a connected phone or an open simulator
flutter test               # round-up maths tests
```

Make fresh screenshots of every screen (1170 x 2532 PNGs in `test/shots/`):

```bash
flutter test --update-goldens --tags screenshots
```

## Put it online (Vercel)

`vercel.json` and `vercel-build.sh` let Vercel build the web version: import the repository in Vercel, keep the settings it reads from `vercel.json`, and deploy.
