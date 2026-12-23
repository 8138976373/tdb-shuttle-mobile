# TDB Shuttle Mobile (`tdb_shuttle_mobile`)

Flutter project structured with **BLoC + Clean Architecture**, **PaperBala-style reusable `lib/core/` common components & utilities**, **unified Secured Local Storage**, and an **in-memory realistic/unreliable Mock API (`lib/api/`)**.

## Architecture

- **`lib/api/` — In-Memory Mock API**:
  - `MockApi`: Keeps all collections, bearer tokens, and idempotency keys in memory (`InMemoryStore` with deep-copy isolation).
  - Every API call returns a `Future` and simulates a random **`200–1500 ms`** network latency (`MockNetworkConfig`).
  - Simulates an unreliable mobile network via `failureRate` (random timeouts, connection resets, `503 Service Unavailable`, `500 Internal Server Error`) and runtime `setOffline(isOffline: true)` toggling.
  - Supports custom route registration (`registerRoute`), automatic RESTful collection endpoints (`GET/POST/PUT/PATCH/DELETE`), and automatic Bearer token resolution from `SecureLocalStorage`.

- **`lib/core/` — Common Codes & Shared Components**:
  - `storage/`: `SecureLocalStorage` (`FlutterSecureLocalStorage` backed by Keychain on iOS/macOS and `EncryptedSharedPreferences` / Keystore on Android via `flutter_secure_storage`, plus `InMemorySecureLocalStorage` for tests). All local persistence (auth tokens, user sessions, theme, locale, and key-value data) uses secured local storage exclusively.
  - `bloc/`: `AppBlocObserver`, `LoadStatus` / `SubmitStatus`, `ThemeCubit`, `LocaleCubit`, `ConnectivityCubit`
  - `di/`: `GetIt` dependency injection (`configureDependencies`)
  - `errors/`: `Failure` hierarchy, sealed `Result<T>` (`Success` / `Err`), PaperBala-style `sanitizeApiErrorMessage`
  - `network/`: `BaseRepository` (unified `MockApiException` + `DioException` -> `Result<T>` mapper), `DioClient`, `AppDioInterceptor`
  - `router/`: `GoRouter` configuration (`AppRouter`, `AppRoutes`)
  - `theme/`: Material 3 light & dark themes, `DesignTokens`, `AppColors`
  - `usecases/`: `UseCase<TResult, Params>` & `NoParams`
  - `utils/` & `validators/`: `DigitNormalizer` (Malayalam/Arabic-Indic/Hindi digits), `PhoneNormalizer`, `DateTimeUtil`, `Debouncer`, `FormFocusCoordinator`, `AppValidators`
  - `widgets/`: `AppTextField` (live + on-save validation, Enter-to-next only when valid, `ExcludeFocus` password eye toggle), `AppDatePicker` + `showCommonDatePicker` (PaperBala instant-select compact calendar without OK button), `AppButton` (double-submit guard), `AppDropdown`, `AppCard`, `AppLuxuryRowCard`, `AppStatusBadge`, `AppInitialsAvatar`, `AppSectionHeader`, `AppSearchField`, `AppFilterPills`, `AppSnackbar`, `AppDialog`, `AppBottomSheet`, `AppLoader`, `EmptyState`, `ErrorState`, `OfflineBanner`, `LanguagePickerSheet`, `OtpCodeField`.

- **`lib/features/` — Feature Slices (`data` / `domain` / `presentation`)**:
  - Ready for upcoming feature tasks & PRs.
