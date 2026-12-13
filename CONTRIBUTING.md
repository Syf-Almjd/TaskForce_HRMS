# Contributing to TaskForce HRMS

Thanks for helping improve the project. This guide keeps changes small, reviewable and green in CI.

## Setup

1. Install Flutter **3.19.x** (the version CI uses is 3.19.6). Newer Flutter versions do not compile the app yet; see "Limitations and known issues" in the README.
2. Clone and fetch packages:

   ```bash
   git clone https://github.com/Syf-Almjd/TaskForce_HRMS.git
   cd TaskForce_HRMS
   flutter pub get
   ```

3. Run on a physical Android or iOS device if your change touches the camera, GPS or biometrics.

Do not commit `pubspec.lock` changes unless your PR is specifically about dependencies.

## Branch naming

Create a branch from `master`:

| Type | Pattern | Example |
| --- | --- | --- |
| Feature | `feat/<short-name>` | `feat/password-reset` |
| Bug fix | `fix/<short-name>` | `fix/change-password-condition` |
| Docs | `docs/<short-name>` | `docs/firestore-rules` |
| Tooling / CI | `chore/<short-name>` | `chore/upgrade-flutter` |
| Tests | `test/<short-name>` | `test/remote-data-cubit` |

## Before opening a pull request

Run the same checks as CI:

```bash
flutter analyze
flutter test test/domain
```

CI fails on analyzer errors and warnings. Existing infos are allowed for now; do not add new ones in files you touch.

## Code guidelines

- State lives in Cubits/Blocs (`flutter_bloc`). Firebase and SharedPreferences calls go through `RemoteDataCubit` and `LocalDataCubit`, not directly from widgets.
- Firestore paths belong in `AppConstants`.
- New models go in `lib/src/domain/Models` with `fromJson` / `toJson` and a unit test in `test/domain`.
- User-facing strings should go in the ARB files under `lib/src/config/utils/localization`.
- Never commit secrets, service-account keys or signing keystores.

## Pull request checklist

- [ ] The branch is up to date with `master`.
- [ ] `flutter analyze` shows no errors or warnings.
- [ ] `flutter test test/domain` passes, and new logic has tests where practical.
- [ ] The PR description explains what changed and why, and links the issue.
- [ ] Screenshots or a short recording are attached for UI changes.
- [ ] README is updated if setup, features or known issues changed.

## Reporting bugs and requesting features

Use the issue templates under **Issues → New issue**. For bugs, include the Flutter version (`flutter --version`), device and OS version, and steps to reproduce.
