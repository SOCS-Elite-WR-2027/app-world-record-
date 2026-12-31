# RemindMeThere

> **Platform:** Android & Web (Flutter, Material 3)  
> **Package ID:** `com.example.remindmethere`  
> **Latest Release:** `v1.0.0` — `apk/remindmethere-1.0.0.apk` (`50.5 MB` / `52,948,287 bytes`, built locally)  
> **Status:** Completed & Verified (`flutter analyze`: 0 issues, `flutter test`: 39/39 passed, release APK built)

---

## Description

**RemindMeThere** is a modern, offline-first Flutter application that helps users remember important tasks at the right **time** and **place**. Built with a crisp **Blue, White & Purple** Material 3 design system supporting both **Light** and **Dark** themes, it combines smart reminder scheduling, interactive map marker selection, geofence arrival/departure triggers, local notification alerts, collaborative shared reminders, category organization, calendar scheduling, and productivity analytics.

All reminders, saved places, theme settings, and preferences persist locally on the device using a resilient `SharedPreferences` storage layer with schema versioning, per-record migration, and JSON backup export/merge-import.

---

## Outcome

- **User Impact:** Keeps everyday errands, college deadlines, work tasks, health check-ins, personal goals, and travel plans organized with zero cloud dependency.
- **Functional Deliverable:** Complete Flutter app with Splash, Login, Registration, Forgot Password, 5-tab main shell (Dashboard, My Reminders, Map & Places, Shared Reminders, Profile), Add/Edit Reminder, Analytics, Calendar, and Settings screens.
- **Quality & Reliability:** Verified with `flutter analyze` (**0 issues**), `flutter test` (**39/39 tests passed**), `flutter build web`, and a verified Android release APK (`52,948,287 bytes`).

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter `3.50.4` (stable), Dart `3.14.4` |
| **UI & Design** | Material 3 (`RemindMeTheme`, Blue/White/Purple palette, Light & Dark modes, responsive layouts) |
| **State Management** | `ChangeNotifier` (`AuthProvider`, `ReminderProvider`, `SharedReminderProvider`, `LocationPermissionProvider`, `LocationProvider`, `NotificationProvider`, `ThemeProvider`) |
| **Local Storage** | `shared_preferences` JSON store with schema versioning (`v2`), corrupt-entry resilience & JSON backup/merge |
| **Location & Geofencing** | `LocationPermissionService`, `LocationService`, `GeofenceService` (Haversine distance, arrival/departure triggers, 10-min cooldown) |
| **Notifications** | `NotificationService` (`POST_NOTIFICATIONS` permission gating, arrival/departure alerts, tap routing) |
| **Testing & Quality** | `flutter_test`, `flutter analyze`, `flutter build web`, `flutter build apk --release` |
| **Version Control** | Git & GitHub (two-commit progression workflow documented in [CHANGELOG.md](CHANGELOG.md)) |

---

## Key Features

- **Animated Onboarding & Auth (Demo Mode):** Pulsing location-pin & notification logo splash screen, Login (with email/password validation, show-password toggle, Remember Me, Forgot Password screen), Registration (with confirm password validation), and clearly labelled **Demo Auth Mode** (passwords are **never** stored).
- **Responsive 5-Tab Navigation:** Custom floating blue-to-purple bottom navigation bar with smooth `AnimatedSwitcher` transitions across **Dashboard**, **Reminders**, **Map**, **Shared**, and **Profile**.
- **Full Reminder CRUD & Filtering:** Create, edit, complete, restore, and delete reminders (with confirmation dialogs), plus live search and combined filters for **All**, **Pending**, **Completed**, **High Priority**, **Category**, **Location**, and **Date**.
- **6 Reminder Categories:** **Shopping**, **College**, **Work**, **Health**, **Personal**, and **Travel** — each with a unique icon and color.
- **Interactive Map, Radius & Geofencing:** Tap-to-place reminder markers, current location dot, configurable validated radius (`50m–5000m`), arrival/departure triggers, battery-conscious monitoring config (`50m` filter, `2m` check, `10m` cooldown), and Android 10+ background location policy guidance.
- **Shared Reminders:** Invite family or friends with copyable `RMT-XXXX` invite codes, explicit **Ownership** (`Owner: You` / `Shared by ...`) and **Status** (`Pending`, `Accepted`, `Completed`, `Declined`) badges, ready to swap to Cloud Firestore.
- **Calendar & Analytics:** Monthly calendar grid with indicator dots and per-day view/add/edit, plus a custom-painted **Completion Donut Chart**, **Category Bar Chart**, and priority distribution cards.
- **Complete Settings & Profile:** Avatar picker, live stats, **Notification Preferences**, **Location Settings**, **Light / Dark / System** theme selector, **Privacy Information**, **App Information** (`v1.0.0`), and confirmed **Logout**.

---

## Screenshots

| App Shell |
| :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) |

---

## Latest Release & APK

- **Version:** `v1.0.0`
- **Package ID:** `com.example.remindmethere`
- **Build Command:** `flutter build apk --release --no-pub`
- **Gradle Output:** `Source-Code/build/app/outputs/flutter-apk/app-release.apk`
- **Release Copy:** `apk/remindmethere-1.0.0.apk` (**`52,948,287 bytes` / `50.5 MB`** — not committed to Git due to binary size)
- **Changelog:** Full commit-by-commit progression is in [CHANGELOG.md](CHANGELOG.md).

---

## Project Structure

```text
.
├── Source-Code/
│   ├── lib/
│   │   ├── models/       # Reminder, SavedPlace, SharedReminder, AuthUser, CurrentLocation, ReminderCategory
│   │   ├── providers/    # ChangeNotifier state controllers
│   │   ├── routes/       # Named route constants
│   │   ├── screens/      # Splash, Login, Register, ForgotPassword, Dashboard, Reminders, Map, Shared, Profile, Calendar, Analytics, Settings, AddReminder
│   │   ├── services/     # AuthService, ReminderStorageService, GeofenceService, LocationService, LocationPermissionService, NotificationService, SharedReminderService
│   │   ├── theme/        # AppColors, AppSpacing, AppTextTheme, RemindMeTheme (Light + Dark)
│   │   ├── utils/        # Constants, DateFormatter, Validators
│   │   └── widgets/      # Bottom nav, ReminderCard, CategoryBadge, PriorityChip, Analytics charts, Map picker, Feedback widgets
│   ├── android/          # Android Gradle config, AndroidManifest.xml (permissions & API key placeholder), MainActivity.kt
│   ├── web/              # Web entry & manifest titled RemindMeThere
│   └── test/             # 39 unit & widget tests covering every module
├── apk/                  # Release APK output folder (binary ignored from Git)
├── assets/               # Screenshots & optional icon.png
├── .agents/              # Commit progression changelog builder skill
├── setup/                # Setup scripts & workflow instructions
├── CHANGELOG.md          # Complete two-commit progression history
└── README.md             # Project documentation
```

---

## Getting Started

### Prerequisites
- Flutter SDK (`3.50.x` or compatible stable)
- Android SDK & JDK 17 (for Android builds)
- Git

### Run Locally
```bash
cd Source-Code
flutter pub get
flutter run                        # On connected Android device/emulator
flutter run -d chrome --web-port=8080  # Quick web preview
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | PASS — `No issues found!` |
| Unit & Widget Tests | `flutter test` | PASS — `39/39 tests passed` |
| Web Release Build | `flutter build web --no-pub` | PASS — `√ Built build\web` |
| Android Release APK | `flutter build apk --release --no-pub` | PASS — `50.5 MB` (`52,948,287 bytes`) |

---

## Notes & Future Scope

- **Offline / Demo Services:** Auth, Sharing, Location Lookup, and Local Notifications currently use clean, swappable offline/demo service contracts so the app builds and runs without external secrets.
- **To Enable Live Integrations:**
  - **Firebase Auth & Cloud Firestore:** Add `firebase_core`, `firebase_auth`, `cloud_firestore`, `google-services.json`, and `firebase_options.dart`.
  - **Google Maps:** Add `google_maps_flutter` and supply your restricted API key via Gradle manifest placeholder (never commit secrets).
  - **Native GPS & Background Geofencing:** Add `geolocator` and uncomment `ACCESS_BACKGROUND_LOCATION` in `AndroidManifest.xml` following Android 10+ incremental consent rules.
  - **Custom Launcher Icon:** Place a `1024×1024` PNG at `assets/icon.png` and run `dart run flutter_launcher_icons`.

---

## Changelog

View the full two-commit progression history in [CHANGELOG.md](CHANGELOG.md).
