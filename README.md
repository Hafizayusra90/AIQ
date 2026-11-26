# AdaptIQ — Privacy-First Adaptive Learning Platform

> **Subtitle:** Privacy-First Adaptive Learning Platform  
> **Architecture:** Clean Architecture (Domain, Data, Presentation)  
> **State Management:** Provider (ChangeNotifier)  
> **Storage:** Zero-Cloud, 100% On-Device Encrypted Local Storage (Hive)  
> **UI Framework:** Flutter (Material 3)

---

## 🏛️ 1. System Architecture Overview

AdaptIQ strictly follows Uncle Bob’s **Clean Architecture** with unidirectional data flow and inversion of control. Domain entities and business rules remain completely isolated from UI frameworks, network libraries, and disk adapters.

```
                    ┌───────────────────────────────┐
                    │      Presentation Layer       │
                    │  (Widgets, Providers, Screens)│
                    └───────────────┬───────────────┘
                                    │ calls
                                    ▼
                    ┌───────────────────────────────┐
                    │         Domain Layer          │
                    │   (Entities, Use Cases,       │
                    │     Repository Contracts)     │
                    └───────────────▲───────────────┘
                                    │ implements
                                    │
                    ┌───────────────┴───────────────┐
                    │          Data Layer           │
                    │  (Data Sources, Models, Hive) │
                    └───────────────────────────────┘
```

### Layer Responsibilities

1. **Domain Layer (`lib/features/*/domain/`)**:
   - **Entities**: Pure Dart objects representing core domain models (`ContextState`, `StudyMode`, `TaskDeadline`, `EmotionalState`, `EqReflectionEntry`, `LearningModule`, `AdaptationProfile`).
   - **Repository Interfaces**: Abstract contracts (`ContextRepository`, `EqReflectionRepository`, `AdaptiveLearningRepository`) that define what the domain requires without knowing how data is fetched or persisted.
   - **Use Cases**: Encapsulated business rules (`DetermineStudyModeUseCase`, `GetRecommendedModulesUseCase`, `SaveReflectionUseCase`, `ManageDeadlinesUseCase`).
   - **Error Modeling**: Explicit functional `Result<T>` pattern (`Success<T>` and `Error<T>`) preventing untyped exceptions from bubbling up.

2. **Data Layer (`lib/features/*/data/`)**:
   - **Models**: Data transfer objects extending Domain Entities with serialization methods (`toMap`, `fromMap`, `fromEntity`).
   - **Data Sources**: Direct handlers interfacing with `ILocalStorageService` (Hive boxes: `adaptiq_context_box`, `adaptiq_eq_reflections_box`, `adaptiq_learning_modules_box`, `adaptiq_task_deadlines_box`).
   - **Repository Implementations**: Implement domain contracts, coordinate data sources, and manage reactive change streams.

3. **Presentation Layer (`lib/features/*/presentation/`)**:
   - **Providers**: `ChangeNotifier` classes that invoke Use Cases and expose state to widgets.
   - **Widgets & Screens**: Material 3 responsive UI components.

---

## 🛡️ 2. Privacy-First & Zero-Surveillance Policy

Unlike invasive educational platforms that require continuous webcam biometric tracking, eye movement tracking, or cloud surveillance:
- **Camera-Free**: No camera, microphone, or biometric sensors are ever requested or initialized (`0% Usage`).
- **Zero-Cloud Telemetry**: All data remains on the physical device in encrypted Hive boxes.
- **Psychological Safety**: Users self-report emotional state (e.g. *Energized*, *Calm*, *Overwhelmed*, *Fatigued*) via interactive sliders and emoji pickers without feeling surveilled.
- **Privacy Audit Screen**: Built-in verification screen reporting 0 outbound network packets, permissions audit, and one-tap local storage purge.

---

## ⚡ 3. Real-Time Context Engine & Heuristics

The **Context Engine** monitors three primary contextual signals:
1. **Time of Day Cycles**:
   - *Morning Focus Window* (06:00 - 12:00): Optimized for high-strain conceptual architecture and deep coding.
   - *Midday Momentum* (12:00 - 18:00): Interactive problem solving, coding drills, and quizzes.
   - *Evening Synthesis* (18:00 - 22:00): Spaced repetition and memory consolidation.
   - *Night Micro-Review* (22:00 - 06:00): Gentle 3-5 minute low-strain micro-bites.
2. **Device Connectivity State**:
   - Detected via `connectivity_plus`. If disconnected, AdaptIQ immediately switches to **Offline Vault Mode**, serving 100% locally cached interactive modules.
3. **Task Deadline Tracking**:
   - Deadlines due within 24 hours trigger an override: **High-Yield Sprint** prioritizing high-yield summaries and formula sheets.

---

## 📱 4. Production Application Screens Flow

### 0. Authentication & Security Onboarding (`lib/features/auth/`)
- **Login Page (`LoginScreen`):**
  - Email / Username and Password input fields with show/hide password toggle.
  - **Fast Biometric Unlock:** Meezan/NayaPay-style bottom sheet biometric prompt (Fingerprint / Face ID simulation).
  - **Local Security Notice:** Confirms credentials remain 100% on-device with zero cloud telemetry.
  - Quick link to Sign Up.
- **Sign Up Page (`SignUpScreen`):**
  - Full Name, Email, and Master Password fields.
  - **Zero-Cloud Local Security Pledge:** Explains air-gapped cryptographic guarantees.
  - Direct account creation and instant redirection to the Dashboard.

### 1. Dashboard / Home Screen (`lib/features/dashboard/`)
- **Context Header**: Dynamic circadian greeting (`Good morning / afternoon / evening, Architect`) + current analytical window (e.g., *Morning Focus Window 06:00 - 12:00*).
- **Offline Status Badge**: Instant *Offline Vault Mode* warning banner when air-gapped.
- **Inline Mood & Energy Calibration**: Directly embedded `MoodSelectorBar` and `EnergySliderWidget` (1–10) adapting curriculum ranking without modal friction.
- **Recommended Modules Carousel**: Horizontal carousel contrasting 3-min micro-bites vs 45-min deep architectural syntheses.
- **Deadline Alert Banner**: Eye-catching *High-Yield Sprint* alert triggered when deadlines $\le 24$ hours remain.

### 2. Interactive Learning & Module Screen (`lib/features/adaptive_learning/`)
- **Micro-Byte View**: Monospace copyable code snippets, 3D animated flip flashcards with deck progression, and bite-sized theory cards.
- **Architecture Deep Dive View**: Rich technical text, concept pillars checklist, and an interactive `CleanArchitectureDiagramWidget` visualizing concentric layer boundaries.
- **Progress & Reflection Check**: Post-study calibration dialog (`PostModuleReflectionDialog`) re-evaluating mood & energy upon 100% module mastery.

### 3. Task & Deadline Manager Screen (`lib/features/context_engine/`)
- Countdown timers for assignments and exams.
- High-yield formula sprint shortcuts:
  - *System Latency Numbers Every Dev Knows*
  - *CAP Theorem & Raft Consensus Formulas*
  - *Clean Architecture Dependency Inversion Principles*

### 4. Privacy & Audit Screen (`lib/features/privacy_audit/`)
- **Network Traffic Inspector**: Visual confirmation of `0 Bytes Leaked` and 0 outbound network calls.
- **Hive Storage Breakdown**: Local footprint in KB and record counts for all 5 boxes.
- **Local Data Purge**: Irreversible one-tap database wipe modal.

### 5. Settings & Local Vault Manager (`lib/features/settings_vault/`)
- **Offline Vault Management**: Pre-cache all curriculum modules or purge transient cache.
- **Theme & Interface Controls**: Material 3 Dark theme, OLED Pure Dark mode, and glassmorphism styling toggles.

---

## 📂 5. Complete Project Directory Structure

```
adapt_iq/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── lib/
│   ├── main.dart
│   ├── app_shell.dart                                  # MainNavigationShell (Material 3 Bottom Navigation)
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   └── app_colors.dart
│   │   ├── navigation/
│   │   │   └── app_navigation_provider.dart            # Active tab state & page transitions
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   ├── storage/
│   │   │   ├── hive_storage_service.dart
│   │   │   └── local_storage_interface.dart
│   │   ├── network/
│   │   │   └── network_info.dart
│   │   ├── di/
│   │   │   └── injection_container.dart
│   │   ├── usecase/
│   │   │   └── usecase.dart
│   │   ├── error/
│   │   │   └── failures.dart
│   │   └── utils/
│   │       ├── date_time_utils.dart
│   │       └── result.dart
│   └── features/
│       ├── auth/
│       │   ├── domain/                                 # UserProfile, AuthRepository, Login/SignUp UseCases
│       │   ├── data/                                   # AuthLocalDataSource (Hive on-device store)
│       │   └── presentation/                           # AuthProvider, LoginScreen & SignUpScreen
│       ├── context_engine/
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   ├── context_state.dart
│       │   │   │   ├── study_mode.dart
│       │   │   │   └── task_deadline.dart
│       │   │   ├── repositories/
│       │   │   │   └── context_repository.dart
│       │   │   └── usecases/
│       │   │       ├── get_current_context_usecase.dart
│       │   │       ├── determine_study_mode_usecase.dart
│       │   │       └── manage_deadlines_usecase.dart
│       │   ├── data/
│       │   │   ├── models/
│       │   │   │   ├── context_state_model.dart
│       │   │   │   └── task_deadline_model.dart
│       │   │   ├── datasources/
│       │   │   │   └── context_local_datasource.dart
│       │   │   └── repositories/
│       │   │       └── context_repository_impl.dart
│       │   └── presentation/
│       │       ├── providers/
│       │       │   └── context_engine_provider.dart
│       │       └── widgets/
│       │           ├── context_banner_card.dart
│       │           ├── study_mode_chip.dart
│       │           └── deadline_countdown_widget.dart
│       ├── eq_reflection/
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   ├── emotional_state.dart
│       │   │   │   ├── cognitive_energy_level.dart
│       │   │   │   └── eq_reflection_entry.dart
│       │   │   ├── repositories/
│       │   │   │   └── eq_reflection_repository.dart
│       │   │   └── usecases/
│       │   │       ├── save_reflection_usecase.dart
│       │   │       ├── get_latest_reflection_usecase.dart
│       │   │       └── get_reflection_history_usecase.dart
│       │   ├── data/
│       │   │   ├── models/
│       │   │   │   └── eq_reflection_model.dart
│       │   │   ├── datasources/
│       │   │   │   └── eq_local_datasource.dart
│       │   │   └── repositories/
│       │   │       └── eq_reflection_repository_impl.dart
│       │   └── presentation/
│       │       ├── providers/
│       │       │   └── eq_reflection_provider.dart
│       │       ├── screens/
│       │       │   ├── eq_reflection_screen.dart
│       │       │   └── deep_check_in_screen.dart       # Deep mind & multi-metric sliders
│       │       └── widgets/
│       │           ├── camera_free_privacy_badge.dart
│       │           ├── mood_selector_bar.dart
│       │           ├── energy_slider_widget.dart
│       │           └── reflection_modal_sheet.dart
│       ├── adaptive_learning/
│       │   ├── domain/
│       │   ├── data/
│       │   └── presentation/
│       │       ├── providers/
│       │       ├── screens/
│       │       │   ├── learning_queue_screen.dart
│       │       │   └── learning_module_detail_screen.dart # Interactive flashcard & reading
│       │       └── widgets/
│       ├── privacy_audit/
│       │   ├── domain/
│       │   │   └── entities/network_traffic_record.dart
│       │   └── presentation/
│       │       ├── screens/
│       │       │   └── privacy_audit_screen.dart       # Live 0-outbound inspector & Hive purge
│       │       └── widgets/
│       │           └── network_traffic_inspector.dart
│       └── dashboard/
│           └── presentation/
│               └── screens/
│                   ├── dashboard_overview_tab.dart
│                   └── eq_history_screen.dart
└── test/
    ├── core/
    │   └── result_test.dart
    └── features/
        ├── context_engine/
        │   └── determine_study_mode_usecase_test.dart
        └── adaptive_learning/
            └── get_recommended_modules_usecase_test.dart
```

---

## 🚀 5. Getting Started

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run test suite
flutter test

# 3. Launch application on device or simulator
flutter run
```
