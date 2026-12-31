# Smart Translator

A modern, offline-first Flutter application designed for **meaning-first translation**, idiom recognition, and smart vocabulary learning. Instead of word-for-word dictionary swaps, Smart Translator leverages AI to capture cultural nuance, real speaker intent, and contextual meanings.

---

## 🚀 Key Capabilities & Features

### 1. 🤖 AI-Powered Meaning-First Translation
- **Intent Over Words:** Translates real intent and cultural nuance rather than literal word-for-word swaps (e.g., *"fat cat"* $\rightarrow$ *"a rich, powerful person"*).
- **Rich Context:** Provides definitions, example sentences, and example definitions for every translated phrase.

### 2. 🌟 Word of the Day & Hero Showcase
- **Animated Meaning Reveal:** Hero stage displays daily idioms or featured vocabulary with an animated strikethrough line revealing the true meaning.
- **One-Tap Translation:** Instantly try translating featured phrases directly into the main translation view.

### 3. 📂 Smart Vocabulary & Folder Management
- **Folder Organization:** Group terms into custom folders (e.g., *Daily Idioms*, *Business*, *Travel*).
- **Recent Words & Search:** Instant search and quick access to recently translated words.
- **Slide-to-Delete Gestures:** Smooth right-to-left swiping on cards to remove local folder items or delete cloud-synced terms.

### 4. ☁️ Cloud Sync & Multi-Device Deck
- **Synced vs. Device-Only Status:** Live indicators distinguish between cloud-backed terms (**Synced** green badge) and local-only terms (**Tap to sync** amber badge).
- **Conflict Resolution:** Handles backend conflicts (`409 Conflict`) automatically by merging server and local term collections.

### 5. 🎴 Flashcard Practice Mode
- **Spaced Review:** Review saved vocabulary with interactive flip-cards and accuracy ring metrics.
- **Session Summaries:** Detailed stat breakdown at the end of practice sessions without forced timers or pressure.

### 6. 🔊 Audio Synthesis & Pronunciation
- **Text-to-Speech (TTS):** Integrated ElevenLabs & audio playback support for accurate native pronunciation with local disk caching.

### 7. 🌐 Offline-First Architecture & Server Health
- **Full Offline Access:** Saved terms, folders, and flashcards work completely offline using local SQLite persistence.
- **Backend Health:** Checks backend availability (`ServerHealthCubit`) and displays server status; a health request can also trigger a sleeping hosted instance to start.

### 8. 🌍 Multi-Language & RTL Support
- **Full Localization:** English (`app_en.arb`) and Arabic (`app_ar.arb`) localizations out of the box.
- **RTL Helper:** Right-to-left layout assistance (`wrapRtl`) for Arabic and Kurdish text; Kurdish is normalized for backend message headers but is not an app localization bundle.

### 9. 🎨 Adaptive Violet & Lavender Material 3 Theme
- Custom Material 3 color system for **Light** and **Dark** modes, with system theme selection and in-app controls.

---

## 🛠️ Technologies & Packages Used

### 📱 Core & UI Framework
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `flutter` | `>=3.13.0` | Cross-platform UI toolkit |
| `material_ui` | `^1.11.1` | Material Design 3 component library |
| `cupertino_ui` | `^1.1.7` | iOS-styled widgets and page transitions |
| `skeletonizer` | `^3.0.0` | Shimmer loading placeholders |
| `flutter_slidable` | `5.2.0` | Touch gesture slide-to-delete actions |

### 🧠 State Management & Routing
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `flutter_bloc` | `^9.1.1` | Predictable state management (BLoC & Cubit) |
| `go_router` | `^18.1.3` | Declarative routing and deep-linking |

### 💾 Local Database & Storage
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `drift` | `2.36.0` | Reactive SQLite ORM for Dart & Flutter |
| `drift_flutter` | `^0.3.1` | Flutter integration for Drift database |
| `sqlite3` | `^3.9.3` | Native SQLite library bindings |
| `flutter_secure_storage` | `^11.2.0` | Encrypted platform KeyStore / Keychain storage |
| `path_provider` | `^2.1.6` | Accessing device file system directories |

### 🌐 Networking & REST APIs
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `dio` | `^5.11.1` | Powerful HTTP client with interceptors and queued requests |
| `retrofit` | `^4.10.0` | Type-safe REST client generator |
| `pretty_dio_logger` | `^1.4.0` | Development HTTP request/response logging |
| `connectivity_plus` | `^7.3.2` | Real-time device network connection tracking |

### 🔊 Audio & Utilities
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `audioplayers` | `^6.8.1` | Native audio synthesis and playback |
| `crypto` | `^3.0.8` | SHA-256 certificate fingerprint calculation and cryptographic utilities |
| `intl` | `^0.20.2` | Date/time formatting, plurals, and internationalization |

### 📊 Observability & Monitoring
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `sentry_flutter` | `^10.8.0` | Production crash reporting and performance tracing |

### 🧪 Development & Code Generation
| Package | Version | Purpose |
| :--- | :--- | :--- |
| `build_runner` | `^2.17.1` | Code generation orchestrator |
| `drift_dev` | `2.36.0` | Drift database code generator |
| `retrofit_generator` | `^10.3.3` | Retrofit REST API code generator |
| `json_serializable` | `^6.15.2` | JSON model serialization generator |
| `mocktail` | `^1.0.4` | Null-safe mocking library for unit/widget tests |
| `bloc_test` | `^10.0.0` | Unit testing harness for BLoCs and Cubits |
| `very_good_analysis` | `^11.1.0` | Strict linting rules for code quality |

---

## 🔒 Security Logic & Network Interceptors

```
[ Outgoing Request ]
         │
         ▼
[ NetworkInterceptor ]  ──> Rejects requests locally if device is offline
         │
         ▼
[ LanguageInterceptor ] ──> Attaches Accept-Language header (en, ar, krd)
         │
         ▼
[ AuthInterceptor ]     ──> Injects Bearer token; handles 401 token refresh queue
         │
         ▼
[ TLS Certificate Validation ] ──> Uses platform trust by default; supports optional certificate configuration
         │
         ▼
[ Spring Boot Server ]
```

1. **Secure Storage Caching (`SecureStorageService`):**
   - JWT Access and Refresh tokens are stored in hardware-backed encrypted storage (`FlutterSecureStorage`).
   - In-memory caching avoids unnecessary asynchronous platform-channel calls on every request.

2. **Automated Token Refresh (`AuthInterceptor`):**
   - Extends `QueuedInterceptor` to handle expired access tokens (`401 Unauthorized`).
   - Automatically pauses outgoing requests, invokes `/api/v1/auth/refresh`, updates tokens securely, and retries original requests without session deadlocks or token exposure.

3. **TLS Certificate Configuration (`DioClient`):**
   - Native HTTP clients use certificate validation by default. Optional `SSL_CERT_PEM` and `SSL_FINGERPRINT` settings configure certificate trust/checking; fingerprints are SHA-256 hashes of the full certificate DER, not SPKI hashes. Do not treat this setting as SPKI pinning.

4. **Localized API Header Interception (`LanguageInterceptor`):**
   - Automatically injects the `Accept-Language` header into outgoing HTTP requests based on the app's selected locale.
   - Normalizes Kurdish variants (`krd`, `ckb`, `ku`) to `'krd'` to align with Spring backend resource bundles (`messages_krd.properties`).

5. **PII Sanitization & Observability (`AppObservability` & `PiiRedactor`):**
   - Redacts sensitive user information (tokens, authorization headers, emails) before printing logs or transmitting error reports to Sentry.

### Runtime configuration

The API base URL defaults to the hosted translator backend. Override compile-time settings with Flutter `--dart-define` options when running or building the app:

| Define | Purpose |
|---|---|
| `BASE_URL` | Backend base URL; defaults to `https://just-translator.denmarkeast.cloudapp.azure.com`. |
| `ENV` | Runtime environment label (`development` or `production`); controls development-only logging. |
| `SSL_CERT_PEM` | Optional PEM certificate input for native TLS configuration. |
| `SSL_FINGERPRINT` | Optional comma-separated SHA-256 certificate DER fingerprints (hex, colons optional). |
| `SENTRY_DSN` | Optional Sentry project DSN for error reporting. |
| `GOOGLE_OIDC_WEB_CLIENT_ID` | Public Google Web OAuth client ID used as the backend ID-token audience. |
| `GOOGLE_OIDC_IOS_CLIENT_ID` | Public Google iOS OAuth client ID used by the native iOS sign-in bridge. |

### Google sign-in

This Flutter checkout currently targets **Android and iOS**. The app obtains a Google identity token on-device, then exchanges it with the Spring API for its normal access/refresh-token session; provider tokens are not stored. Flutter Web and Windows are not configured in this checkout, so the social button is hidden on those platforms rather than showing a flow that cannot work.

#### Google setup

1. In Google Cloud, create an OAuth Web client and Android and iOS OAuth clients for the actual app package/bundle ID and signing certificates. Android ID tokens can use the Web client ID as `aud` and Android client ID as `azp`; add both to the backend's `GOOGLE_OIDC_CLIENT_IDS` allowlist. Likewise allowlist any iOS client ID that appears in `aud` or `azp` for your actual token flow.
2. Set `GOOGLE_OIDC_WEB_CLIENT_ID` and `GOOGLE_OIDC_IOS_CLIENT_ID` as Flutter `--dart-define` values. For iOS, copy `ios/Flutter/GoogleAuth.xcconfig.example` to the ignored `ios/Flutter/GoogleAuth.xcconfig` and replace all three values with the matching IDs from Google Cloud; `Info.plist` reads these Xcode build settings. The iOS client ID and web client ID in this file must match the two Dart defines, and the reversed client ID must match Google's iOS URL scheme. Without these values, iOS Google sign-in is intentionally unconfigured.

#### Run and account linking

The IDs below are public client identifiers, not secrets. Never add an OAuth client secret or service signing secret to Flutter, a `--dart-define`, or source control. Configure the matching Google audience allowlist on the backend and use the exact production API base URL for real provider tests.

```powershell
flutter run --flavor prod --dart-define=ENV=production --dart-define=GOOGLE_OIDC_WEB_CLIENT_ID=your-web-client-id.apps.googleusercontent.com --dart-define=GOOGLE_OIDC_IOS_CLIENT_ID=your-ios-client-id.apps.googleusercontent.com
```

Each attempt first requests a fresh one-use nonce from `POST /api/v1/auth/social/nonce`, obtains a Google ID token containing that nonce, then sends `{ "provider": "google", "idToken": "...", "nonce": "..." }` to `POST /api/v1/auth/social`. The API returns its existing session and local profile, including `data.user.username` and `data.user.email`; tokens are stored with the app's encrypted session storage. If the email already belongs to a password account, sign in with that account and choose **Profile → Social accounts → Link Google**. This explicitly links the Google identity to the existing user and keeps their saved vocabulary; the app never merges based on email alone.

---

## 💾 Local Database & Offline Architecture

- **Drift (SQLite ORM):** Manages local tables for `folders` and `terms` (`lib/core/storage/app_database.dart`).
- **Offline First:** Users can search, create, and practice vocabulary without an active internet connection.
- **Sync Reconciliation:** When online, terms synced with the backend store server IDs (`id > 0`). If deleted or unsynced, terms gracefully fall back to local-only mode (`id = 0`) without losing local folder associations.
- **Data Privacy & Logout:** Calling `clearToken()` and `clearAllData()` safely purges local user databases and secure storage tokens upon logout.

---

## 📐 Project Structure

```
lib/
├── app.dart                        # MaterialApp.router configuration & M3 Themes
├── main.dart                       # Entrypoint, DI initialization & global providers
├── core/
│   ├── config/                     # Environment configuration (Env variables)
│   ├── error/                      # AppExceptions, PII Redactor & Sentry Observability
│   ├── extensions/                 # BuildContext & localization extensions
│   ├── network/                    # DioClient, Interceptors (Auth, Language, Network)
│   ├── route/                      # GoRouter route definitions & Navigation shell
│   ├── services/                   # Audio player service
│   ├── storage/                    # Drift AppDatabase & SecureStorageService
│   ├── util/                       # RTL helpers, API response models, Language enums
│   └── widgets/                    # Shared UI components (PulsingDot, ServerIndicator, Banner)
├── features/
│   ├── auth/                       # Login, Register, OTP Verification (BLoC & Pages)
│   ├── home/                       # Dashboard, Hero showcase, Bento grid & FAQ
│   ├── onboarding/                 # Initial onboarding flow
│   ├── practice/                   # Flashcard practice session Cubit, UI & Summaries
│   ├── setting/                    # Theme & Locale settings Cubits & Settings page
│   ├── translate/                  # AI translation search, Result cards & Speech
│   ├── user/                       # Profile management & account details
│   └── vocabulary/                 # Folders, Synced vocabulary & TermTile widgets
└── l10n/                           # ARB translation bundles (app_en.arb, app_ar.arb)
```

---

## ⚡ Performance Profiling & Production Testing

To profile rendering, memory, and CPU behavior without Debug mode overhead, run an Android profile build. The Android `prod` flavor selects the production application variant; set `ENV` separately because the flavor does not set that Dart define:

```bash
# Android profile build with production runtime settings
flutter run --profile --flavor prod --dart-define=ENV=production
```

### Why Profile Mode?
- **AOT Compilation:** Uses Ahead-Of-Time (AOT) compiled binaries matching production performance.
- **DevTools Profiling:** Enables Flutter DevTools timeline, memory allocation analysis, CPU profiling, and rasterization jank tracking.
- **Accurate FPS Metrics:** Disables debug banners and assertion checks for accurate 60fps/120fps frame rendering analysis.

---

## 🧪 Testing & Quality Assurance

The project includes an extensive test suite covering unit tests, BLoC/Cubit tests, database performance tests, and widget UI tests:

```bash
# Run all unit and widget tests
flutter test

# Run static analysis
flutter analyze
```

---

## 🚀 Getting Started

Run these commands from the Flutter project root. The app uses the hosted backend by default; pass `BASE_URL` to target another deployment.

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Generate localizations and code files when needed:**
   ```bash
   flutter gen-l10n
   dart run build_runner build --delete-conflicting-outputs
   ```

3. **Run the Android development flavor:**
   ```bash
   flutter run --flavor dev
   ```
