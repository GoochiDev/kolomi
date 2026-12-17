# Kolomi

**Save your spare change.** Kolomi rounds up every purchase to the next dollar and drops the difference into a savings jar. Give the jar a goal, watch it fill, and lock it so you can't touch the money early.

> Kolomi is a fictional brand made for a portfolio project. The app runs in demo mode with sample spending: no real money, cards or banks.

One Flutter codebase runs on **iPhone, Android and the web**.

![Kolomi screens](test/shots/02-home.png)

## What it does

| Screen | What you can do |
|---|---|
| Welcome | Three intro slides, then type your name and start the demo |
| Jar (home) | See the smiling jar fill toward your goal, this week's round-ups and a 7-day chart |
| Add purchase | Pick or type a purchase; watch $4.60 roll up to $5.00 and a coin drop into the jar |
| Activity | Every purchase grouped by day, with the spare change it saved |
| Goals | Create jars with a name, emoji and target; choose which jar gets the round-ups |
| Goal detail | Lock a jar for 2 weeks to 6 months (no early unlock), or move savings back to spending |
| Settings | Round-up boost (1x, 2x, 3x), change your name, reset the demo |

## How it's built

- **Flutter 3.50 / Dart 3.14**, Material via `material_ui`
- **State:** one `ChangeNotifier` (`lib/store.dart`) shared with an `InheritedNotifier`, no extra state library
- **Saving:** `shared_preferences` keeps the demo data on the device as JSON
- **Money in cents:** every amount is a whole number of cents, so there are no rounding errors (`lib/money.dart`)
- **Custom drawing:** the jar mascot is a `CustomPainter` with an animated fill (`lib/widgets/jar.dart`)
- **Animations:** implicit animations for bars and numbers, plus an `AnimationController` with `Interval`s for the coin drop and the padlock snap
- **Fonts:** Fredoka and Nunito ship inside the app (`assets/google_fonts`, SIL Open Font License)
- **Tests:** unit tests for the round-up maths, and screenshot tests that render every screen

```
lib/
  main.dart            app start, theme, phone frame on wide screens
  theme.dart           brand colours and the rounded card style
  models.dart          Goal, Purchase, categories, quick-pick merchants
  money.dart           round-up maths and dollar formatting
  store.dart           app state + saving
  demo_data.dart       a believable first week of spending
  widgets/             jar mascot, progress bar, cards, chart
  screens/             onboarding, home, activity, goals, goal detail, settings, add-purchase sheet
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
