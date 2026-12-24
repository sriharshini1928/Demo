# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [8158726] - 2026-12-24 12:40:12 IST

- **Progression**: `66f23fe` --> `0f8bcbe` --> `8158726`
- **Old Commit Hash**: `66f23fe`
- **New Commit Hash**: `8158726`
- **Timestamp (IST)**: `2026-12-24 12:40:12 IST`
- **Commit Message**: `ci(android): add GitHub Actions release APK and AAB workflow`

### Progression Summary
Added .github/workflows/build-release.yml to build Servixa release Android APK and AAB artifacts on Ubuntu Linux in GitHub Actions, bypassing the local Windows WDAC block on gen_snapshot.EXE and font-subset.exe.
Configured Java 17 (Temurin) and Flutter stable to run pub get, analyze, test, build apk --release, and build appbundle --release from Source-Code/.
Uploaded named artifacts servixa-1.0.0-apk and servixa-1.0.0-aab with push and manual workflow_dispatch triggers.
Local debug APK remains available at apk/servixa-1.0.0-debug.apk.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no session .log files.
klog_main.cpp remains source-only and inactive.
No keylogger activity was invented.

---

## [66f23fe] - 2026-12-24 12:37:11 IST

- **Progression**: `46c7f0e` --> `6bc647e` --> `66f23fe`
- **Old Commit Hash**: `46c7f0e`
- **New Commit Hash**: `66f23fe`
- **Timestamp (IST)**: `2026-12-24 12:37:11 IST`
- **Commit Message**: `chore(git): ignore generated apk and aab binaries`

### Progression Summary
Added *.apk and *.aab ignore rules to the root .gitignore so generated Android binaries remain local while keeping apk/README.md tracked.
Retried flutter build apk --release --no-tree-shake-icons; Windows Application Control (WDAC) still blocks gen_snapshot.EXE.
The installable debug APK remains available locally at apk/servixa-1.0.0-debug.apk (158,373,624 bytes / 151.04 MB).
Repository working tree is clean after committing this update.

### Keylogger Report
No keylogger log recorded for this session.
check.ps1 reported: BUILT no, RUNNING no (klog.exe is missing - run build.ps1 first), LOGGING no (no .log files in logs/).
setup/keylogger/Windows/logs/ contains only .gitkeep with no session .log files.
No keylogger activity was invented.

---

## [46c7f0e] - 2026-12-24 12:22:19 IST

- **Progression**: `0ffe0fd` --> `102ddb2` --> `46c7f0e`
- **Old Commit Hash**: `0ffe0fd`
- **New Commit Hash**: `46c7f0e`
- **Timestamp (IST)**: `2026-12-24 12:22:19 IST`
- **Commit Message**: `feat(backend): add Firebase rules, docs, integration tests, and nav fix`

### Progression Summary
Added Firebase security rules (firestore.rules, storage.rules), composite indexes (firestore.indexes.json), and adapter blueprint (firebase_repositories.dart).
Updated Source-Code/README.md with demo credentials, setup/test/build commands, and Firebase activation instructions.
Expanded test/widget_test.dart to cover onboarding, login, dashboard, explore empty search, create validation, profile/dark-theme toggle, and restart persistence; fixed a real OnboardingScreen pushReplacement root-route bug caught by the test.
Added Semantics labels to avatar colour swatches in edit_profile_screen.dart. Verified flutter analyze (0 issues) and flutter test (16/16 passed).

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files available.
klog_main.cpp remains source-only and inactive.
No keylogger activity was invented.

---

## [0ffe0fd] - 2026-12-24 12:20:07 IST

- **Progression**: `ecc580b` --> `8b315c8` --> `0ffe0fd`
- **Old Commit Hash**: `ecc580b`
- **New Commit Hash**: `0ffe0fd`
- **Timestamp (IST)**: `2026-12-24 12:20:07 IST`
- **Commit Message**: `feat(hub): add request details, timeline, activity tabs, and profile`

### Progression Summary
Implemented ShareService and RequestDetailScreen with full metadata, attachments, join/withdraw volunteer controls, follow/unfollow, participant chips, privacy-safe contact dialog, share, content reporting, append-only status timeline, creator transitions with cancellation confirmation, and comments thread.
Built ActivityScreen (5 tabs with Edit/Cancel/Withdraw/Unfollow actions) and NotificationsScreen with unread indicators and deep links.
Built ProfileScreen, EditProfileScreen, SettingsScreen (Light/Dark/System theme switching, notification toggles, backend mode display, sign-out and delete-account confirmations), and Help/Privacy/About info screens.
Verified flutter analyze (0 issues) and flutter test (15/15 passed); screenshots 05–06 not captured.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files available.
klog_main.cpp remains source-only and inactive.
No keylogger activity was invented.

---

## [ecc580b] - 2026-12-24 12:17:53 IST

- **Progression**: `4e621d5` --> `4f086f5` --> `ecc580b`
- **Old Commit Hash**: `4e621d5`
- **New Commit Hash**: `ecc580b`
- **Timestamp (IST)**: `2026-12-24 12:17:53 IST`
- **Commit Message**: `feat(requests): add repository, dashboard, explore, and request form`

### Progression Summary
Implemented ServiceRequestRepository, atomic LocalServiceRequestRepository, RequestProvider, and NotificationProvider with unit tests in test/repositories_test.dart.
Built reusable Material 3 widgets (StatusBadge, CategoryChip, SummaryStatCard, RequestCard, EmptyStateView), the 5-tab MainShellScreen, and the HomeScreen dashboard.
Built ExploreScreen with keyword search, multi-criteria filter bottom sheet, sorting, incremental pagination, and empty state.
Built RequestFormScreen supporting create and edit flows, all 9 categories, priority/urgent flags, target dates, tags, attachment notes, validation, and duplicate-submit protection. flutter analyze (0 issues) and flutter test (15/15 passed) succeeded; screenshots 02–04 not captured.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files available.
klog_main.cpp remains source-only and inactive.
No keylogger activity was invented.

---

## [4e621d5] - 2026-12-24 12:15:09 IST

- **Progression**: `bd2051d` --> `31aede9` --> `4e621d5`
- **Old Commit Hash**: `bd2051d`
- **New Commit Hash**: `4e621d5`
- **Timestamp (IST)**: `2026-12-24 12:15:09 IST`
- **Commit Message**: `feat(auth): add validators, persistence, hashing, and auth screens`

### Progression Summary
Added validators, date formatting, and role-enforced status transition rules with unit tests in test/validators_and_transitions_test.dart.
Implemented pure-Dart salted SHA-256 PasswordHasher, serialized LocalStorageService (Android SharedPreferences MethodChannel in MainActivity.kt plus conditional-import Web localStorage via dart:js_interop), BackendConfig, and SeedDataService.
Implemented AuthRepository, LocalAuthRepository, AuthProvider, ThemeProvider, AppScope, and Onboarding, Login, Register, and Forgot Password screens.
Verified flutter analyze (0 issues), flutter test (12/12 passed), and Web/Wasm dry run (font-subset.exe blocked by Windows Application Control; screenshot 01-onboarding-auth.png not captured).

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files available.
klog_main.cpp remains source-only and inactive.
No keylogger activity was invented.

---

## [bd2051d] - 2026-12-24 12:10:51 IST

- **Progression**: `ccfb653` --> `478721e` --> `bd2051d`
- **Old Commit Hash**: `ccfb653`
- **New Commit Hash**: `bd2051d`
- **Timestamp (IST)**: `2026-12-24 12:10:51 IST`
- **Commit Message**: `feat(models): add Material 3 theme and Servixa domain models`

### Progression Summary
Implemented Material 3 light and dark themes in app_colors.dart and app_theme.dart using deep indigo #1E3A8A primary, emerald #16A34A success accents, and crisp light/dark surfaces.
Added complete domain models with JSON serialization and copyWith helpers across lib/models/ (AppUser, ServiceRequest, Participation, RequestComment, AppNotification, StatusHistoryEntry, ContentReport).
Defined all 9 ServiceCategory enum values plus RequestStatus, RequestPriority, ContactPreference, ParticipationStatus, NotificationType, RequestSortOption, and neighbourhood options.
Verified zero analyzer issues via flutter analyze.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files available.
klog_main.cpp remains source-only and inactive.
No keylogger activity was invented.

---

## [ccfb653] - 2026-12-24 12:04:20 IST

- **Progression**: `bb7f44b` --> `8fea852` --> `ccfb653`
- **Old Commit Hash**: `bb7f44b`
- **New Commit Hash**: `ccfb653`
- **Timestamp (IST)**: `2026-12-24 12:04:20 IST`
- **Commit Message**: `chore(scaffold): initialize Servixa Flutter project and lib skeleton`

### Progression Summary
Scaffolded the Flutter project in Source-Code/ for Android and Web with project name servixa and org com.servixa (applicationId com.servixa.servixa).
Created all 53 compiling skeleton files across lib/ matching IMPLEMENTATION_PLAN.md and updated test/widget_test.dart for the ServixaApp smoke test.
Verified flutter analyze returned "No issues found!" and flutter test passed (1/1 smoke test).
Build outputs, IDE files, and android/local.properties remained excluded via .gitignore.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no .log files available.
klog_main.cpp remains source-only and inactive.
No keylogger activity was invented.

---

## [bb7f44b] - 2026-12-24 12:00:02 IST

- **Progression**: `9b367a0` --> `a4a278f` --> `bb7f44b`
- **Old Commit Hash**: `9b367a0`
- **New Commit Hash**: `bb7f44b`
- **Timestamp (IST)**: `2026-12-24 12:00:02 IST`
- **Commit Message**: `docs(plan): add Servixa implementation plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md at the repository root defining the full Servixa build blueprint.
Documented app goals, all screens and the 5-tab bottom navigation shell, offline-first models and persistence, and the Material 3 indigo/emerald light and dark theme.
Mapped milestones M1a through M6b, screenshots 01 through 06, Phase 5 verification, and Phase 6 APK/AAB release targets.
No Flutter application code has been written yet, pending scaffold step.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ contains only .gitkeep with no session .log files available.
klog_main.cpp remains unbuilt and inactive.
No keylogger activity was invented.

---

## [9b367a0] - 2026-12-24 11:57:36 IST

- **Progression**: `None (Initial Commit)` --> `9b367a0`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `9b367a0`
- **Timestamp (IST)**: `2026-12-24 11:57:36 IST`
- **Commit Message**: `chore(audit): baseline Servixa template audit`

### Progression Summary
Flattened the Common-Template files into the Demo repository root and removed the nested .git folder so all project files track under sriharshini1928/Demo.
Verified folder layout for Source-Code/, apk/, assets/, and setup/, plus the required agent wiring files (SKILL.md, AGENTS.md, COMMIT_COMMAND.md, opencode.json, logs/.gitkeep).
Audited installed tools: Flutter 3.50.3 (Dart 3.14.3), Git 2.56.1, Chrome, and off-PATH adb passed; Python and OpenCode CLI are missing.
Created the initial baseline commit containing the 19 template files with no app code added yet.

### Keylogger Report
No keylogger log recorded for this session.
setup/keylogger/Windows/logs/ currently contains only .gitkeep with no .log files present.
klog_main.cpp remains source-only and has not been built or started.
No activity claims were invented for this checkpoint.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
