# CLAUDE.md
This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
**Rootine** is a Flutter habit/routine tracker app (SDK ^3.12.0) targeting Android and iOS.
App name: `Rootine` | Bundle ID: `com.rootine.app` | Primary color: `#1D9E75`

---

## Common Commands

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Run tests
flutter test

# Run a single test file
flutter test test/path/to/widget_test.dart

# Static analysis / lint
flutter analyze

# Code generation (Riverpod providers + Hive adapters)
dart run build_runner build --delete-conflicting-outputs

# Watch mode for continuous code generation during development
dart run build_runner watch --delete-conflicting-outputs

# Regenerate launcher icons
dart run flutter_launcher_icons

# Build release App Bundle (Play Store)
flutter build appbundle --release

# Build release APK
flutter build apk --release

# Build iOS release
flutter build ipa --release
```

---

## Architecture

Three-layer clean architecture: Presentation → Domain → Data.
Riverpod providers wire layers together. No direct UI ↔ Storage coupling.

```
lib/
  main.dart                         # Hive init, adapter registration, permission request, ProviderScope
  app.dart                          # MaterialApp + GoRouter + ThemeData + AppLifecycleListener
  features/
    habits/
      domain/habit_model.dart       # @HiveType(typeId: 0) — re-run build_runner after edits
      data/habit_repository_impl.dart
      ui/habits_screen.dart
      ui/add_habit_screen.dart
    tracking/
      domain/completion_record.dart # @HiveType(typeId: 1)
      domain/streak_calculator.dart # Pure Dart — no Flutter deps, fully unit testable
      data/tracking_repository_impl.dart
      ui/today_screen.dart
    onboarding/
      ui/onboarding_screen.dart     # Show-once, 3-page PageView; sets onboarding_done in Hive
      ui/onboarding_illustration_1.dart
      ui/onboarding_illustration_2.dart
      ui/onboarding_illustration_3.dart
    reminders/
      data/notification_service.dart
    analytics/
      ui/analytics_screen.dart
      ui/weekly_bar_chart.dart
      ui/heatmap_widget.dart
    settings/
      ui/settings_screen.dart
  providers/
    habit_providers.dart
    tracking_providers.dart
    notification_providers.dart
  shared/
    theme/app_theme.dart
    router/app_router.dart          # _slideUpFade transition used for addHabit/editHabit
    icons/iconsax.dart              # typedef Iconsax = IconsaxPlusLinear, IconsaxBold = IconsaxPlusBold
    widgets/
      scaffold_with_nav.dart        # Bottom nav shell with fade-in transition on tab switch
      app_snack_bar.dart            # AppSnackBar.show() — use for ALL snack bars
```

---

## State Management — Riverpod

Uses `flutter_riverpod` with `riverpod_generator` for annotation-based provider generation.
Annotate providers with `@riverpod` and run `build_runner` to generate the `.g.dart` files.
`riverpod_lint` / `custom_lint` rules are active.

- Use `ref.watch()` only inside `build()` — never in callbacks or event handlers
- Use `ref.read()` for one-time actions inside `onPressed`, `onTap`, etc.
- All providers declared in `lib/providers/`
- Family providers take a single typed argument (e.g. `streakProvider(habitId)`)

---

## Local Persistence — Hive

Uses `hive_flutter` with `hive_generator` for typed adapters.
Annotate model classes with `@HiveType` / `@HiveField` and run `build_runner` to generate `.g.dart` adapter files.

| Class | typeId | Box name | Key format |
|---|---|---|---|
| `HabitModel` | 0 | `'habits'` | UUID string |
| `CompletionRecord` | 1 | `'completions'` | `habitId__yyyy-MM-dd` |

- Register ALL adapters in `main.dart` BEFORE calling `Hive.openBox()`
- `TimeOfDay` is NOT Hive-serializable — store as `int` (hour * 60 + minute)
- Use `box.put(key, value)` with composite key for `CompletionRecord` — never `box.add()`
- Normalize dates to midnight UTC: `DateTime.utc(d.year, d.month, d.day)`

---

## Navigation — GoRouter

Declarative routing via `go_router`.
Routes defined with `GoRoute` / `ShellRoute` and navigated with `context.go()` / `context.push()`.

| Route name | Path | Screen |
|---|---|---|
| `today` | `/` | TodayScreen |
| `habits` | `/habits` | HabitsScreen |
| `addHabit` | `/habits/add` | AddHabitScreen |
| `editHabit` | `/habits/:id` | EditHabitScreen |
| `analytics` | `/analytics` | AnalyticsScreen |
| `settings` | `/settings` | SettingsScreen |

- Use `context.goNamed('routeName')` — never use `Navigator.push` directly
- Use `IndexedStack` inside `ScaffoldWithNav` to preserve tab state across navigation

---

## Code Generation Pattern

Both Riverpod and Hive rely on `build_runner`.
Generated files end in `.g.dart` and are committed to the repo.
After adding or modifying any `@riverpod`-annotated provider or `@HiveType`-annotated model, re-run:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Other Key Dependencies

| Package | Purpose |
|---|---|
| `fl_chart` | Habit streak / progress charts |
| `flutter_local_notifications` + `timezone` | Scheduled reminder notifications |
| `flutter_slidable` | Swipe-to-delete / swipe actions on list items |
| `flex_color_picker` | Custom color selection for habits |
| `uuid` | Generating unique IDs for habit models |
| `intl` | Date and time formatting |
| `flutter_launcher_icons` | Generates all icon sizes from one source image |
| `iconsax_plus` | Iconsax icon set (v1.0.0) — use instead of Material Icons throughout the app |
| `flutter_screenutil` | Responsive sizing — use `.w`, `.h`, `.sp`, `.r` extensions everywhere |
| `google_fonts` | Poppins font — used ONLY for the "Rootine" wordmark in TodayScreen AppBar |
| `permission_handler` | Runtime POST_NOTIFICATIONS permission request on Android 13+ (called in main.dart) |
| `share_plus` | CSV export via Share sheet in SettingsScreen |
| `url_launcher` | Opens Play Store link from SettingsScreen About section |

---

## Streak Logic

Lives in `streak_calculator.dart` — pure Dart, zero Flutter deps.
Grace period: both TODAY and YESTERDAY are valid streak starts (prevents midnight edge cases).
Always normalize dates to UTC midnight before any comparison.
Do NOT modify streak logic without updating the corresponding unit tests.

---

## Notifications

- Notification IDs = `habit.notificationId` which is `id.hashCode.abs()` — UUID strings cannot be cast to int
- Always call `tz.initializeTimeZones()` before any scheduling
- `matchDateTimeComponents: DateTimeComponents.time` = daily repeat
- Notifications are cleared on device reboot — `AppLifecycleListener` in `app.dart` reschedules on resume
- Cancel by ID when a habit is deleted or its reminder is disabled

---

## Code Style

- Dart 3.x — use records, patterns, and sealed classes where appropriate
- Always use `const` constructors where possible
- Prefer `final` over `var` everywhere
- One public widget per file, named after the file
- No business logic inside widget `build()` — move to providers or domain layer
- Use `DateFormat('yyyy-MM-dd')` from `intl` for all date key formatting
- Theme: Material Design 3, `useMaterial3: true`, `colorSchemeSeed: Color(0xFF1D9E75)`
- Icons: always use `Iconsax` / `IconsaxBold` from `lib/shared/icons/iconsax.dart` — never use `Icons.*`
- `Iconsax` = `IconsaxPlusLinear` (default / unselected states)
- `IconsaxBold` = `IconsaxPlusBold` (selected / active / filled states)
- Usage: `Icon(Iconsax.home)` / `Icon(IconsaxBold.home)` / `Icon(Iconsax.tick_circle, size: 24.r)`
- Always import from the shared typedef: `import 'package:rootine/shared/icons/iconsax.dart'`
- Never import `iconsax_plus` directly in feature files
- Sizing: always use `flutter_screenutil` extensions — never use raw `double` values for sizes
  - Width:       `24.w`
  - Height:      `48.h`
  - Font size:   `16.sp`
  - Radius:      `12.r`
  - Padding:     `EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h)`
- ScreenUtil is initialized in `app.dart` inside `ScreenUtilInit` wrapping `MaterialApp`
- Design size: 390x844 (iPhone 14 — matches Stitch mockups)

---

## Testing Rules

- `StreakCalculator` must have unit tests for: empty, single day, gap, today, yesterday, longest
- Repository tests use in-memory Hive (call `Hive.init('/tmp')` in `setUp`)
- Widget tests use `ProviderScope` overrides to mock repositories
- Always run `flutter test` before committing streak or Hive logic changes

---

## Critical Gotchas

- **build_runner**: forgetting to re-run after model changes is the #1 source of build errors
- **fl_chart**: always guard with `if (data.isEmpty) return` before passing to any chart widget
- **Hive box already open**: use `Hive.isBoxOpen()` guard in tests to avoid conflicts
- **Bundle ID is permanent**: `com.rootine.app` — never change after first Play Store upload
- **TimeOfDay in Hive**: store as int, reconstruct via `TimeOfDay(hour: v ~/ 60, minute: v % 60)`
- **Notifications cleared on reboot**: `AppLifecycleListener` in `app.dart` reschedules all active reminders on every app resume
- **Release build icon tree-shaking**: always build with `--no-tree-shake-icons` because habit icons are stored as dynamic `IconData(codePoint)` at runtime
- **Dynamic IconData requires fontPackage**: when reconstructing from a stored codepoint, always pass both `fontFamily: 'IconsaxPlusLinear'` AND `fontPackage: 'iconsax_plus'` — omitting `fontPackage` makes the icon render as a blank box

---

## What NOT to Do

- Do not call `ref.watch()` inside async functions or callbacks
- Do not store `Color` or `TimeOfDay` directly in Hive — convert to int first
- Do not use `Navigator.of(context).push()` — use GoRouter only
- Do not add backend or authentication — this app is intentionally 100% offline
- Do not put business logic in widget files — keep UI layer dumb
- Do not use `await` inside Hive `watch()` stream callbacks
- Do not use `Icons.*` anywhere — always use `Iconsax.*` or `IconsaxBold.*` from `shared/icons/iconsax.dart`
- Do not import `iconsax_plus` directly — always go through the shared typedef file
- Do not use raw doubles for sizes — always use `.w` / `.h` / `.sp` / `.r` from screenutil
- Do not call `ScreenUtil` extensions outside of a widget tree (not in `const` constructors)
- Do not use `ScaffoldMessenger.of(context).showSnackBar()` directly — always use `AppSnackBar.show()`
- Do not use `GoogleFonts` anywhere except the "Rootine" wordmark in `TodayScreen` AppBar