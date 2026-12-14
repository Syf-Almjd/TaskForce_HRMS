# TaskForce HRMS

![Flutter](https://img.shields.io/badge/Flutter-3.19-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)
![State](https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-5C6BC0)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)
![Last commit](https://img.shields.io/github/last-commit/Syf-Almjd/TaskForce_HRMS)

A Flutter + Firebase mobile app that lets staff record attendance, request leave and read company announcements and events from their phone.

## The problem it solves

Small organisations often track attendance and leave on paper or in spreadsheets, which makes the records hard to verify and slow to collect. TaskForce HRMS moves those tasks into a mobile app: each check-in, check-out and leave request is saved to Cloud Firestore with a timestamp, a camera photo, GPS coordinates and the resolved city name, so an administrator can review them centrally.

Administrators use a separate web dashboard, [TaskForce-HRMS-Dashboard](https://github.com/Syf-Almjd/TaskForce-HRMS-Dashboard), which uses the same Firebase project (`taskforce-hrms`) and the same `PPKstaff` Firestore collections.

## Features

### Implemented

- **Email/password authentication** with Firebase Auth (login, registration, email verification request on sign-up).
- **Gated registration**: a new employee must enter a staff registration code that is checked against a value stored in Firestore. A wrong code temporarily locks the screen (`tempLockUser` from `dart_secure`).
- **Biometric unlock on launch** (fingerprint / Face ID through `dart_secure`, which uses `local_auth`). Users can turn it off in Settings.
- **Attendance check-in and check-out** with a camera photo, GPS position (`geolocator`) and the city name from a reverse-geocoding API. Recording is only allowed between 06:00–08:59 and 18:00–20:59 device time.
- **Attendance history** list for the signed-in user.
- **E-Leave requests** with a description, camera photo and location, plus an e-leave history list.
- **Announcements and events** feeds read from Firestore; events can be opened in an external maps app.
- **Profile**: view and edit profile details and photo; logout signs out of Firebase and clears local data.
- **Onboarding slides** for users who are not signed in.
- **Localization scaffolding** with ARB files for English, Arabic and Indonesian (`lib/src/config/utils/localization`).

### Planned / experimental (not finished in the code)

- **Reminders** (attendance, e-leave approval, announcements, events): the switches exist in Settings but only show a "Coming Soon!" message.
- **Share attendance**: `ShareAttendanceScreen` is a placeholder and its tab button is commented out.
- **In-app language switching**: `AppLocalizationCubit.changeAppLanguage` exists but no screen calls it, and most UI strings are still hard-coded in English.
- **Forgot password**: the link shows a "contact your employer" message; there is no password-reset flow.
- **Change password** (Edit Profile): wired up but not working as intended, see [Known issues](#limitations-and-known-issues).
- **Admin role in the app**: `NaviCubit.navigateToAdmin` is an empty stub; admin features live in the dashboard repo.
- **Dark theme**: `darkTheme` is commented out in `app.dart`.
- The original project description mentions "Python for AI". There is no Python or AI code in this repository.

## Screenshots

No screenshots are committed to the repository yet. The images under `assets/` are app icons and logos only.

## Architecture

The app follows a layered folder layout (`config`, `data`, `domain`, `presentation`) with [flutter_bloc](https://pub.dev/packages/flutter_bloc) for state management. All Cubits/Blocs are created once in `MultiBlocProvider` in `lib/src/app.dart`. Two Cubits do most of the I/O:

- `RemoteDataCubit` calls Firebase Auth, Cloud Firestore and the reverse-geocoding HTTP API.
- `LocalDataCubit` reads and writes `SharedPreferences` (cached user profile, language, last attendance/e-leave time, biometric opt-out) and triggers biometric authentication.

Screens call these Cubits directly; there is no separate repository or use-case layer.

```mermaid
flowchart TD
    subgraph UI["presentation/Modules (screens)"]
        Auth["Authentication: Login, Register, Biometric"]
        Home["Home + Tabs: Attendance, E-Leave, Announcements, Events, Profile"]
    end

    subgraph State["State (flutter_bloc, provided in app.dart)"]
        Navi["NaviCubit"]
        Lang["AppLocalizationCubit"]
        RegBloc["RegisterNavigationBloc / UserRegisterBloc"]
        Remote["RemoteDataCubit"]
        Local["LocalDataCubit"]
    end

    subgraph Domain["domain/Models"]
        Models["UserModel, AttendanceModel, CheckoutModel, EleaveModel, EventModel, AnnouncementModel"]
    end

    subgraph Device["Device APIs"]
        Cam["Camera (image_picker)"]
        GPS["GPS (geolocator)"]
        Bio["Biometrics (dart_secure / local_auth)"]
    end

    subgraph Backend["External services"]
        FAuth["Firebase Auth"]
        FS[("Cloud Firestore")]
        Geo["bigdatacloud.net reverse geocoding"]
        Prefs[("SharedPreferences")]
    end

    Dash["TaskForce-HRMS-Dashboard (separate repo)"]

    Auth --> Navi
    Auth --> RegBloc
    Auth --> Remote
    Home --> Remote
    Home --> Local
    Home --> Cam
    Home --> GPS
    Lang --> Local
    Remote --> Models
    Local --> Models
    Remote --> FAuth
    Remote --> FS
    Remote --> Geo
    Local --> Prefs
    Local --> Bio
    Dash --> FS
```

### Firestore layout used by the app

Paths come from `lib/src/config/utils/managers/app_constants.dart`:

| Data | Path |
| --- | --- |
| Staff profiles | `/Users/PPKstaff/members/{uid}` |
| Registration code | `/Users/PPKstaff` field `staffKey` |
| Attendance records | `/Tabs/attendance/PPKstaff/{uid}/attendanceRecord/{dateTime}` |
| E-Leave records | `/Tabs/eleave/PPKstaff/{uid}/eleaveRecord/{dateTime}` |
| Announcements | `/Tabs/announcement/PPKstaff` |
| Events | `/Tabs/events/PPKstaff` |

## Tech stack

Versions are the constraints in `pubspec.yaml` (resolved version from `pubspec.lock` in brackets).

| Area | Package |
| --- | --- |
| Framework | Flutter, Dart SDK `>=3.0.1 <4.0.0` (lockfile requires Dart `>=3.2.0`, Flutter `>=3.16.0`) |
| State management | `flutter_bloc ^8.1.3` (8.1.4) |
| Backend | `firebase_core ^2.15.1` (2.25.4), `firebase_auth ^4.8.0` (4.17.4), `cloud_firestore ^4.9.0` (4.15.4) |
| Local storage | `shared_preferences ^2.2.0` (2.2.2) |
| Security helpers | `dart_secure ^0.5.0` (0.5.40), `local_auth ^2.1.6` (2.1.8, declared under dev_dependencies) |
| Device | `geolocator ^10.1.0`, `image_picker ^1.0.4` (1.0.7), `url_launcher ^6.1.12` (6.2.4) |
| UI | `google_fonts`, `introduction_screen`, `table_calendar`, `toastification`, `loading_animation_widget`, `hexcolor` |
| Localization | `flutter_localizations`, `intl` (0.18.1), `flutter gen-l10n` via `l10n.yaml` |
| Dev tools | `device_preview` (enabled in non-release builds), `flutter_lints ^2.0.2`, `flutter_launcher_icons` |

Declared but not imported anywhere in `lib/`: `firebase_storage`, `firebase_in_app_messaging`, `file_picker`, `adaptive_theme`.

## Getting started

### Prerequisites

- Flutter **3.19.x** (stable). The committed `pubspec.lock` was resolved with Flutter 3.19 (Dart 3.3). CI uses Flutter 3.19.6. Newer Flutter versions do not compile the app as-is (see [Known issues](#limitations-and-known-issues)).
- Android Studio / Android SDK for Android builds (`compileSdkVersion 34`), or Xcode + CocoaPods for iOS.
- A physical device is recommended: the app uses the camera, GPS and biometrics.

### Install and run

```bash
git clone https://github.com/Syf-Almjd/TaskForce_HRMS.git
cd TaskForce_HRMS
flutter pub get
flutter run
```

The repository already contains Firebase client configuration for the `taskforce-hrms` project (`lib/src/data/remote/firebase_options.dart`, `android/app/google-services.json`, `ios/firebase_app_id_file.json`). To point the app at your own Firebase project, run `flutterfire configure` and replace those files. You will then need:

- Email/password sign-in enabled in Firebase Auth.
- A document at `/Users/PPKstaff` with a `staffKey` field (the registration code new employees must enter).

### Run the checks

```bash
flutter analyze
flutter test test/domain
```

## Project structure

```text
lib/
├── main.dart                     # Firebase init, BlocObserver, DevicePreview wrapper
├── generated/                    # flutter_intl generated messages
├── l10n/                         # intl_en.arb (flutter_intl)
└── src/
    ├── app.dart                  # MultiBlocProvider + MaterialApp
    ├── config/
    │   ├── themes/               # theme_manager.dart
    │   └── utils/
    │       ├── localization/     # app_en.arb, app_ar.arb, app_id.arb (gen-l10n)
    │       ├── managers/         # constants, enums, extensions, asset paths
    │       └── styles/           # colors, fonts, text styles
    ├── data/
    │   ├── local/                # LocalDataCubit (SharedPreferences, biometrics)
    │   └── remote/               # RemoteDataCubit (Firebase), HTTP reverse geocoding, firebase_options.dart
    ├── domain/
    │   ├── Models/               # User, Attendance, Checkout, Eleave, Event, Announcement, Language
    │   └── entities/             # AuthPage, sign-in layout, BlocObserver
    └── presentation/
        ├── Cubits/               # NaviCubit, AppLocalizationCubit, registration Blocs
        ├── Modules/
        │   ├── Authentication/   # Login, biometric login, 3-step registration, registration code
        │   ├── Home/             # Home page and tab bar
        │   └── Tabs/             # Attendance, ELeave, Announcements, Events, Profile
        └── Shared/               # shared widgets, toast/dialog helpers, geolocation, maps launcher
test/
└── domain/models_test.dart       # unit tests for the Firestore models
```

Platform folders `android/`, `ios/`, `web/`, `macos/`, `linux/` and `windows/` exist. Firebase options are only defined for Android, iOS, macOS and web; Windows and Linux throw `UnsupportedError` at startup. The app is built and shipped for Android and iOS (see `codemagic.yaml`).

## Security considerations

What the code does today:

- Sign-in uses Firebase Auth. When the profile is cached in `SharedPreferences`, the password field is replaced with `"PasswordLess"`.
- Changing the password calls `reauthenticateWithCredential` before `updatePassword`.
- Optional biometric check on every launch before the home screen is shown.
- New accounts require a registration code stored in Firestore; wrong codes trigger a temporary lock.
- Firestore paths are scoped by the signed-in user's `uid`.

Things to be aware of:

- **The user's password is stored in plaintext in the Firestore staff document.** Registration and Edit Profile write `UserModel.toJson()`, which includes `password`, and the change-password flow reads it back to re-authenticate. This should be replaced by asking the user for their current password; Firebase Auth already stores the credential.
- The registration code is compared on the client, so anyone who can read `/Users/PPKstaff` can read it. Access control depends entirely on Firestore Security Rules, which are not in this repository.
- Firebase client config files are committed. These are not secrets by themselves, but the project's Security Rules must restrict access.
- Photos are stored as base64 strings inside Firestore documents rather than in Cloud Storage.
- Attendance time windows are checked against the device clock only.

## Testing

- `test/domain/models_test.dart`: 11 unit tests covering JSON serialization of every model in `lib/src/domain/Models` (field mapping, round-trips, and failure on missing or null fields).
- There are no widget, integration or Cubit tests yet. The Cubits call `FirebaseAuth.instance` / `FirebaseFirestore.instance` directly, so testing them would need dependency injection or Firebase mocks.
- `test/widget_test.dart` is the original Flutter template and is fully commented out. Because it has no `main()`, running plain `flutter test` reports a load failure for that file; run `flutter test test/domain` instead.

CI (`.github/workflows/ci.yml`) runs `flutter analyze` and the unit tests on pushes to `master` and on pull requests, using Flutter 3.19.6 on a macOS runner. On Flutter 3.19.6 the analyzer reports 0 errors, 0 warnings and 52 infos. Errors and warnings fail the build, infos do not. There is also a `codemagic.yaml` with Android, iOS and web release workflows.

## Limitations and known issues

- **Pinned to an old Flutter.** With current Flutter (tested with 3.38.5) `flutter pub get` succeeds but `flutter analyze` reports 6 errors: the `package:flutter_gen/gen_l10n/...` synthetic package import was removed from newer Flutter, and `CardTheme` must now be `CardThemeData`. Use Flutter 3.19.x until the code is migrated.
- **Case-sensitive import paths.** `app_extensions.dart` and `WidgetBuilders.dart` import `Tabs/announcemnets/...` but the folder is `Tabs/Announcemnets/`. This works on macOS and Windows (case-insensitive file systems) but fails to compile on Linux, so CI runs on a macOS runner.
- **Outdated dependencies.** Firebase packages are on the 2.x/4.x line from early 2024; several packages have newer major versions.
- **Unused dependencies**: `firebase_storage`, `firebase_in_app_messaging`, `file_picker`, `adaptive_theme`.
- **Dependency placement**: `device_preview` and `local_auth` are listed under `dev_dependencies` although `device_preview` is imported in `lib/main.dart`; `http` is imported but only available transitively.
- **Analyzer infos**: 52 on Flutter 3.19.6, mostly file naming (`file_names`) and `use_build_context_synchronously`.
- **Change password condition looks inverted**: in `edit_profile_screen.dart` `changePassword` is only called when the new password is empty or 8 characters or fewer.
- Editing the email in Edit Profile updates the Firestore document only, not the Firebase Auth email.
- **Limited test coverage**: only model serialization is tested.
- **Hard-coded values**: support phone number, Play Store link and attendance time windows are hard-coded.
- Data is fetched one document at a time for lists (one `get()` per document after the collection query).
- The organisation name `PPKstaff` is hard-coded in all Firestore paths, so the app serves a single organisation.
- See also [Planned / experimental](#planned--experimental-not-finished-in-the-code).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports and feature requests use the templates in `.github/ISSUE_TEMPLATE`.

## License

Released under the [MIT License](LICENSE).

## More projects

- [Ravel](https://github.com/Syf-Almjd/Ravel): zero-trust security gateway for LLM agents
- [agentic-clean-coded](https://github.com/Syf-Almjd/agentic-clean-coded): template where people and AI agents ship together
- [flutter_clean_coded](https://github.com/Syf-Almjd/flutter_clean_coded): feature-first Clean Architecture starter
- [dart_secure](https://github.com/Syf-Almjd/dart_secure): Flutter security toolkit on pub.dev

## Author

**Saif Almajd** - full-stack / Flutter / AI engineer. GitHub: [@Syf-Almjd](https://github.com/Syf-Almjd)
