# FedCaretex-Mobile

Cross-platform **Flutter** patient application for privacy-preserving Type 2 Diabetes risk screening, Explainable AI (Exact SHAP), interactive *What-If* simulation, On-Device Federated Learning, Open Wearables integration, and daily health routines.

## Architecture & Highlights
- **Design System (`lib/core/widgets/ui_kit/`):** Modular **Pastel Glass × Obsidian** component kit (`AppPrimaryButton`, `AppIridescentButton`, `AppSecondaryButton`, `AppDangerButton`, `GlassCard`, `ObsidianHeroCard`, `AppDropdownField`, `AppSegmentedSwitch`, `AppNavbar` Floating Obsidian Dock) with editorial `Inter` typography and monochrome iconography.
- **On-Device FL & XAI Engine (`lib/features/fl_engine/`):** Pure Dart implementation of the `15 → 32 → 16 → 1` MLP, Exact Shapley Values ($2^8 = 256$ coalitions), L2 Differential Privacy + Box-Muller Gaussian noise, canonical `FLM1` binary serialization, and Ed25519 signing — mathematically verified against Python (`test/engine_parity_test.dart`).
- **Open Wearables Integration (`lib/features/wearables/`):** Unified biometric sync supporting OS Health permissions (Health Connect / Apple Health), Cloud OAuth (Garmin, Oura, Whoop, Polar), and BLE sensors with 1-tap auto-fill to the clinical check form.
- **Patient Companion Features:**
  - Animated 3-slide Onboarding + Email/Password & Google/Apple OAuth login.
  - Consistent 24-hour Medication Scheduler with automatic daily checklist reset.
  - Daily Notes & To-Do List (`Every Day` recurring vs `Today Only`).
  - Adaptive PERKENI/ADA nutrition guidance tailored to risk tier and top SHAP drivers.
  - Runtime Server Settings sheet (Cloud HTTPS, Local Wi-Fi, Android Emulator) with live health check.

## Running & Building
```bash
flutter pub get
flutter run
```

Build a production Android release APK pointing to a custom HTTPS backend:
```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://nurillanwarr-fedcaretex-ai.hf.space
```

## Verification
```bash
flutter analyze
flutter test
```
Includes Dart ↔ Python golden hash & Ed25519 parity tests plus UI Kit widget smoke tests.
