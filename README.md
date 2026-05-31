# 🌿 Rootine


Rootine helps you build lasting habits with daily check-ins, streak tracking, and visual analytics — all stored **100% on-device**. No accounts, no backend, no tracking.

<p align="left">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.12%2B-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white">
  <img alt="State" src="https://img.shields.io/badge/State-Riverpod-7C4DFF">
  <img alt="Storage" src="https://img.shields.io/badge/Storage-Hive-FFCA28">
  <img alt="Platform" src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-3DDC84">
  <img alt="Offline" src="https://img.shields.io/badge/Offline-100%25-1D9E75">
</p>


---

## 📸 Screenshots

| Today | Habits | Add Habit | Analytics | Settings |
|---|---|---|---|---|
| ![Today](screenshots/01_today.png) | ![Habits](screenshots/02_habits.png) | ![Add Habit](screenshots/03_add_habit.png) | ![Analytics](screenshots/04_analytics.png) | ![Settings](screenshots/05_settings.png) |

---

## ✨ Features

- ✅ **Daily check-ins** — mark habits complete from the Today screen
- 🔥 **Streak tracking** — current & longest streaks with a forgiving grace period
- 📊 **Analytics** — weekly bar chart + 30-day completion heatmap
- 🎨 **Custom habits** — pick an icon, color, target days, and reminder time
- 🔔 **Reminders** — daily local notifications (auto-rescheduled after reboot)
- 🌗 **Light / Dark / System** theme
- 📤 **CSV export** via the system share sheet
- 🛠️ **Developer tools** — seed test data, test notifications, and Screenshot Mode
- 📴 **Fully offline** — all data lives in local Hive boxes

---

## 🏛️ Architecture

Three-layer **clean architecture** — Presentation → Domain → Data — wired together by Riverpod providers. The UI never touches storage directly.

```mermaid
flowchart TD
    subgraph Presentation["🖼️ Presentation Layer"]
        UI["Screens & Widgets<br/>(today, habits, analytics, settings)"]
    end

    subgraph State["⚡ Riverpod Providers"]
        P["habit_providers<br/>tracking_providers<br/>notification_providers"]
    end

    subgraph Domain["🧠 Domain Layer"]
        M["HabitModel · CompletionRecord"]
        S["StreakCalculator<br/>(pure Dart)"]
    end

    subgraph Data["💾 Data Layer"]
        R["Repositories"]
        N["NotificationService"]
    end

    subgraph Storage["🗄️ Local Storage"]
        H[("Hive Boxes<br/>habits · completions · settings")]
        OS["flutter_local_notifications"]
    end

    UI -->|watch / read| P
    P --> R
    P --> N
    R --> M
    P --> S
    S --> M
    R --> H
    N --> OS
```

> **Rule:** No business logic inside `build()` — it belongs in providers or the domain layer.

---

## 🔄 Completion Flow

What happens when you tap to complete a habit on the Today screen:

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant UI as Today Screen
    participant P as Riverpod Provider
    participant R as TrackingRepository
    participant H as Hive (completions)
    participant SC as StreakCalculator

    U->>UI: Tap habit checkbox
    UI->>P: ref.read(...).toggleComplete(habitId)
    P->>R: put('habitId__yyyy-MM-dd', record)
    R->>H: box.put(key, CompletionRecord)
    H-->>R: ✓ persisted
    H-->>P: box.watch() fires
    P->>SC: recompute streaks
    SC-->>P: current / longest streak
    P-->>UI: rebuild with new state 🔥
```

---

## 🗺️ Navigation Map

Declarative routing via **GoRouter** with a `ShellRoute` bottom-nav shell (state preserved across tabs with `IndexedStack`).

```mermaid
flowchart LR
    Root["ScaffoldWithNav<br/>(bottom nav shell)"]

    Root --> T["today<br/>/"]
    Root --> H["habits<br/>/habits"]
    Root --> A["analytics<br/>/analytics"]
    Root --> S["settings<br/>/settings"]

    H --> Add["addHabit<br/>/habits/add"]
    H --> Edit["editHabit<br/>/habits/:id"]

    T -.->|first launch| OB["onboarding<br/>(show once)"]

    style Root fill:#1D9E75,color:#fff
    style OB fill:#eee,stroke:#999,stroke-dasharray: 4 4
```

---

## 🧱 Data Model

Two Hive-persisted types. Keys and `typeId`s are fixed — don't change them.

```mermaid
erDiagram
    HABIT_MODEL ||--o{ COMPLETION_RECORD : "has many"

    HABIT_MODEL {
        string id PK "UUID"
        string name
        int iconCodePoint
        int colorValue
        list targetDays "0=Mon … 6=Sun"
        int reminderTime "minutes since midnight"
        datetime createdAt
    }

    COMPLETION_RECORD {
        string habitId FK
        datetime date "UTC midnight"
        datetime completedAt
    }
```

| Class | `typeId` | Box | Key format |
|---|---|---|---|
| `HabitModel` | `0` | `habits` | UUID string |
| `CompletionRecord` | `1` | `completions` | `habitId__yyyy-MM-dd` |

---

## 🧰 Tech Stack

| Concern | Package |
|---|---|
| State management | `flutter_riverpod` + `riverpod_generator` |
| Local storage | `hive_flutter` + `hive_generator` |
| Navigation | `go_router` |
| Charts | `fl_chart` |
| Notifications | `flutter_local_notifications` + `timezone` |
| Icons | `iconsax_plus` |
| Responsive sizing | `flutter_screenutil` (design size 390×844) |
| Color picker | `flex_color_picker` |
| Swipe actions | `flutter_slidable` |
| Sharing / export | `share_plus` |
| Permissions | `permission_handler` |

---

## 🚀 Getting Started

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Riverpod providers + Hive adapters
dart run build_runner build --delete-conflicting-outputs

# 3. Run the app
flutter run
```

> 🔁 Re-run `build_runner` after editing any `@riverpod` provider or `@HiveType` model.

### Common commands

```bash
flutter test                                          # run all tests
flutter analyze                                       # static analysis / lint
dart run build_runner watch --delete-conflicting-outputs   # codegen watch mode
dart run flutter_launcher_icons                       # regenerate app icons

# Release builds (note the icon flag — habit icons are dynamic IconData)
flutter build appbundle --release --no-tree-shake-icons
flutter build apk --release --no-tree-shake-icons
flutter build ipa --release --no-tree-shake-icons
```

---

## 🗂️ Project Structure

```
lib/
├── main.dart                  # Hive init, adapters, ProviderScope
├── app.dart                   # MaterialApp + GoRouter + theme + lifecycle
├── features/
│   ├── habits/                # domain · data · ui
│   ├── tracking/              # completions + streak_calculator (pure Dart)
│   ├── onboarding/            # 3-page show-once intro
│   ├── reminders/             # notification_service
│   ├── analytics/             # weekly chart + heatmap
│   └── settings/              # settings + Developer tools
├── providers/                 # all Riverpod providers
└── shared/
    ├── theme/  router/  icons/  utils/  widgets/
screenshots/                   # capture.ps1 + generated PNGs
test/                          # unit + widget tests
```

---

## 🧪 Testing

- `StreakCalculator` has unit tests for empty, single-day, gap, today, yesterday & longest cases
- Repository tests use **in-memory Hive**
- Widget tests use `ProviderScope` overrides to mock repositories

```bash
flutter test
flutter test test/path/to/specific_test.dart
```

---


<p align="center">Built with 🌿 and Flutter.</p>
