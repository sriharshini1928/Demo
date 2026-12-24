# IMPLEMENTATION_PLAN.md — Servixa

## 1. Goal (Statement & Outcome)
- **App Name:** Servixa
- **Package ID:** `com.servixa` (`project-name: servixa`, platforms: `android`, `web`)
- **Working Folder:** `Source-Code/` (all `flutter` commands run here)
- **Statement:** Servixa is an offline-first community and neighbourhood service-request app that connects residents who need help with local volunteers who can join, track, and resolve requests together.
- **Outcome:** Opening Servixa delivers a complete Material 3 light/dark mobile and web experience—from onboarding and local auth through a live dashboard, multi-filter explore feed, request creation/editing, volunteer participation, append-only status timeline, comments, activity hub, notification centre, and profile/settings—backed by persistent local storage and ready for Firebase swap-in.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Items (`MainShellScreen`)
1. **Home** — `HomeScreen` (dashboard summary & quick actions)
2. **Explore** — `ExploreScreen` (search, multi-filter, sort & pagination)
3. **Create** — `RequestFormScreen` (create new request; also opened in edit mode for eligible requests)
4. **Activity** — `ActivityScreen` (Created, Joined, Following, Resolved, Cancelled tabs)
5. **Profile** — `ProfileScreen` (user summary, links to edit profile, settings, help/privacy/about)

### All Screens (one line each)
| Screen | File | Purpose |
|---|---|---|
| Onboarding | `lib/screens/auth/onboarding_screen.dart` | Introduces Servixa and routes to sign in or registration |
| Login | `lib/screens/auth/login_screen.dart` | Email/password authentication with validation and persistent session |
| Register | `lib/screens/auth/register_screen.dart` | New resident account creation with neighbourhood selection |
| Forgot Password | `lib/screens/auth/forgot_password_screen.dart` | Local password reset guidance and confirmation flow |
| Main Shell | `lib/screens/main_shell_screen.dart` | Bottom navigation shell hosting the 5 primary tabs |
| Home Dashboard | `lib/screens/home/home_screen.dart` | Greeting, neighbourhood filter, search bar, live Open/In Progress/Resolved counts, quick actions, urgent highlights, category chips, unread badge, pull-to-refresh |
| Explore | `lib/screens/explore/explore_screen.dart` | Keyword search, multi-criteria filter sheet, sort selector, incremental pagination, empty state |
| Request Form | `lib/screens/requests/request_form_screen.dart` | Create or edit eligible (Open/In Progress) service requests with validation and duplicate-submit guard |
| Request Detail | `lib/screens/requests/request_detail_screen.dart` | Full details, images, join/withdraw, follow/unfollow, participant list, contact requester, share, report, status timeline & transitions, comments |
| Activity Hub | `lib/screens/activity/activity_screen.dart` | Tabbed lists (Created, Joined, Following, Resolved, Cancelled) with context-aware actions |
| Notifications | `lib/screens/notifications/notifications_screen.dart` | Unread indicators, mark single/all read, deep links to target requests |
| Profile | `lib/screens/profile/profile_screen.dart` | User stats, neighbourhood, quick navigation to edit profile, settings, and info pages |
| Edit Profile | `lib/screens/profile/edit_profile_screen.dart` | Update display name, neighbourhood, avatar colour/icon, and contact visibility |
| Settings | `lib/screens/profile/settings_screen.dart` | Light/Dark/System theme toggle, notification toggles, backend mode readout, sign out & delete account confirmations |
| Help / Privacy / About | `lib/screens/profile/info_screens.dart` | Help & FAQ, privacy policy, and app version/about information |

---

## 3. Data Model & Offline-First Persistence

### Domain Models (`lib/models/`)
- `ServiceCategory` enum (9 values): `homeRepair`, `gardening`, `elderCare`, `tutoring`, `petCare`, `cleanup`, `movingHelp`, `techSupport`, `errands`
- `RequestStatus` enum: `open`, `inProgress`, `resolved`, `cancelled`
- `RequestPriority` enum: `low`, `medium`, `high`
- `ContactPreference` enum: `inAppMessage`, `phone`, `email`
- `AppUser`: id, name, email, passwordHash, passwordSalt, neighbourhood, avatarKey, contactVisible, phone, createdAt, notification preferences
- `ServiceRequest`: id, title, description, category, neighbourhood, locationDetail, priority, isUrgent, status, creatorId, creatorName, targetDate, contactPreference, tags, imageUrls, participantIds, followerIds, statusHistory, createdAt, updatedAt
- `Participation`: id, requestId, userId, userName, joinedAt, status (`active` / `withdrawn`)
- `RequestComment`: id, requestId, authorId, authorName, body, createdAt
- `AppNotification`: id, userId, requestId, title, body, type, isRead, createdAt
- `StatusHistoryEntry`: id, fromStatus, toStatus, changedById, changedByName, note, timestamp
- `ContentReport`: id, requestId, reporterId, reason, details, createdAt

### Status Transition Rules (`lib/utils/status_transitions.dart`)
- Allowed transitions: `Open -> In Progress`, `Open -> Cancelled`, `In Progress -> Resolved`, `In Progress -> Cancelled`
- Terminal states: `Resolved` and `Cancelled` are locked (no further edits or transitions)
- Creator cannot self-join their own request as a volunteer
- Duplicate joins are blocked
- Role permissions: only creator can edit/cancel/transition status; participants can withdraw; any authenticated signed-in non-creator can join/follow/comment/report

### Offline-First Persistence (`lib/services/`)
- `PasswordHasher`: salted SHA-256 hashing for local credentials
- `LocalStorageService`: serialized async transaction queue protecting JSON state across rapid mutations
  - **Android:** `MethodChannel` (`com.servixa/storage`) backed by `SharedPreferences` in `MainActivity.kt`
  - **Web:** conditional import using browser `window.localStorage`
  - **Fallback (tests/desktop):** in-memory map backing store
- `SeedDataService`: idempotent initial neighbourhood requests, demo user account, comments, and history so the app looks rich on first open
- `BackendConfig`: toggles active backend label (`Local Offline-First` vs `Firebase` adapter blueprint)
- `ShareService`: platform-safe share action with clipboard fallback
- `Source-Code/backend/`: Firestore security rules, composite indexes, Storage rules, and `firebase_repositories.dart` adapter reference

---

## 4. Theme & Folder Structure

### Material 3 Theme (`lib/theme/`)
- **Primary:** Deep Indigo `#1E3A8A`
- **Success / Resolved Accent:** Emerald `#16A34A`
- **Light Surfaces:** Clean neutral background (`#F8FAFC`), crisp card surfaces (`#FFFFFF`), high-contrast slate text
- **Dark Surfaces:** Deep slate background (`#0F172A`), elevated card surfaces (`#1E293B`), clear indigo/emerald accents
- **Theme Mode:** System / Light / Dark switchable at runtime via `ThemeProvider` and persisted locally

### `Source-Code/lib/` Structure
```text
lib/
  main.dart
  app.dart
  theme/
    app_colors.dart
    app_theme.dart
  models/
    enums.dart
    app_user.dart
    service_request.dart
    participation.dart
    request_comment.dart
    app_notification.dart
    status_history_entry.dart
    content_report.dart
    models.dart
  utils/
    validators.dart
    date_formatter.dart
    status_transitions.dart
  services/
    password_hasher.dart
    local_storage_service.dart
    storage_backend_stub.dart
    storage_backend_web.dart
    storage_backend_io.dart
    backend_config.dart
    seed_data_service.dart
    share_service.dart
  repositories/
    auth_repository.dart
    local_auth_repository.dart
    service_request_repository.dart
    local_service_request_repository.dart
    firebase_repositories.dart
  providers/
    theme_provider.dart
    auth_provider.dart
    request_provider.dart
    notification_provider.dart
  widgets/
    request_card.dart
    status_badge.dart
    category_chip.dart
    empty_state_view.dart
    summary_stat_card.dart
  screens/
    main_shell_screen.dart
    auth/
      onboarding_screen.dart
      login_screen.dart
      register_screen.dart
      forgot_password_screen.dart
    home/
      home_screen.dart
    explore/
      explore_screen.dart
    requests/
      request_form_screen.dart
      request_detail_screen.dart
    activity/
      activity_screen.dart
    notifications/
      notifications_screen.dart
    profile/
      profile_screen.dart
      edit_profile_screen.dart
      settings_screen.dart
      info_screens.dart
```

---

## 5. Milestones & Screenshot Mapping

| Milestone | Scope | Screenshot | Verification |
|---|---|---|---|
| **M1a** | Material 3 theme (`app_colors.dart`, `app_theme.dart`) + all domain models & enums | — | `flutter analyze` |
| **M1b** | Validators, date formatter, status transition rules + unit tests | — | `flutter analyze`, `flutter test` |
| **M2a** | Salted SHA-256 hasher, serialized `LocalStorageService` (Android channel + Web conditional import), `BackendConfig`, `SeedDataService` | — | `flutter analyze` |
| **M2b** | `AuthRepository`, `LocalAuthRepository`, `AuthProvider`, Onboarding / Login / Register / Forgot Password screens | `assets/screenshots/01-onboarding-auth.png` | `flutter analyze`, `flutter test`, Chrome capture |
| **M3a** | `ServiceRequestRepository`, `LocalServiceRequestRepository`, `RequestProvider`, `NotificationProvider` + repository tests | — | `flutter analyze`, `flutter test` |
| **M3b** | `MainShellScreen` (5-tab bottom nav) + `HomeScreen` dashboard | `assets/screenshots/02-dashboard.png` | `flutter analyze`, Chrome capture |
| **M4a** | `ExploreScreen` (keyword search, filter sheet, sorting, pagination, empty state) | `assets/screenshots/03-explore.png` | `flutter analyze`, Chrome capture |
| **M4b** | `RequestFormScreen` (create & edit eligible requests, validation, duplicate-submit guard) | `assets/screenshots/04-create-request.png` | `flutter analyze`, Chrome capture |
| **M5a** | `RequestDetailScreen` core (details, join/withdraw, follow, participants, contact dialog, share, report) | — | `flutter analyze` |
| **M5b** | Status timeline, role transitions, cancellation confirmation, comments thread | `assets/screenshots/05-request-detail.png` | `flutter analyze`, Chrome capture |
| **M6a** | `ActivityScreen` (5 tabs with actions) + `NotificationsScreen` | — | `flutter analyze` |
| **M6b** | `ProfileScreen`, `EditProfileScreen`, `SettingsScreen`, Help/Privacy/About screens | `assets/screenshots/06-profile-settings.png` | `flutter analyze`, Chrome capture |
| **Phase 5** | Firebase rules/indexes/docs, expanded widget tests, Web reload persistence check, UI polish & dark mode pass | — | `flutter analyze`, `flutter test`, Chrome reload check |
| **Phase 6** | Final analyze/test, release APK & AAB builds copied to `apk/`, keylogger check, final report | — | Real command outputs & binary sizes |

---

## 6. Verification Approach
- **Every milestone:** `flutter analyze` (0 errors required) and `flutter test` where tests exist or were added.
- **UI milestones:** Run `flutter run -d chrome --web-port=8080`, verify rendered UI, capture full-screen screenshot into `assets/screenshots/NN-short-name.png` (or explicitly note if capture fails—never fabricate).
- **Release step:** `flutter build apk --release` -> `apk/servixa-1.0.0.apk`, `flutter build appbundle --release` -> `apk/servixa-1.0.0.aab` (excluded from git commits unless explicitly requested).
- **Commits:** Two-commit workflow per checkpoint (primary commit + separate `docs(changelog): record progression for <hash>` commit) pushed to `origin` (`https://github.com/sriharshini1928/Demo.git`).

---

## 7. Risks & Open Questions
- **Python unavailable locally:** `update_changelog.py` cannot run; `CHANGELOG.md` entries will be updated directly following `SKILL.md` format.
- **Git email:** Local `user.email` is set to `sriharshini1928@users.noreply.github.com`; update anytime if you prefer another email.
- **No Android device attached:** Android `adb devices` reports 0 devices; UI screenshots and reload checks run on Chrome Web, while APK/AAB builds verify Android compilation.
- **Keylogger binary:** `setup/keylogger/Windows/klog_main.cpp` is source-only until compiled with Visual Studio C++ Build Tools; `check.ps1` will report its real state without fabricating logs.
- **Release signing:** Release APK/AAB use Flutter's default debug signing until a production keystore is configured.
- **Web vs Android image attachments:** Local image attachments store metadata/data URLs or picked placeholders offline-first so they work seamlessly on both Android and Web without requiring remote storage.
