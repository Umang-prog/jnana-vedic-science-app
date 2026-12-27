# JÑĀNA · ज्ञान — Vedic & Modern Science Living Library (Android App)

A cinematic, offline-first Flutter Android application uniting classical Vedic scriptures, Indian scientific treatises, modern scientific classics, empirical case studies, and interactive mental-model labs.

## Highlights
- **72 Original Curated Entries** (`assets/data/jnana_corpus.json`)
  - 20 Vedic Scriptures & Darśanas (Rigveda *Nāsadīya* / *Hiraṇyagarbha* / *Puruṣa*, Upaniṣads, Yoga Sūtras, Sāṃkhya, Vaiśeṣika, Nyāya, Gītā, Śulba, Pāṇini, *Pūrva-Pakṣa*)
  - 12 Classical Treatises (Piṅgala, Āryabhaṭīya, Brahmagupta, Bhāskarācārya II, Kerala School, Caraka, Suśruta, Aṣṭāṅga Hṛdayam, Nāṭyaśāstra, Arthaśāstra, Bhartṛhari)
  - 16 Modern Science Books & Papers (Einstein, Schrödinger, Heisenberg, Bohm, Noether, Gödel, Shannon, Turing, Backus–Naur, Darwin, Hofstadter, Meadows, Friston, Vaswani et al., Rovelli, Walker)
  - 12 Empirical & Historical Case Studies (Zero→Silicon, Pāṇini→Python, *Meru Prastāra*, Circadian Nobel, HRV Breath, DMN Meditation, Stepwells, Iron Pillar, Wootz Steel, Jantar Mantar, Suśruta 1794, Quantum Pioneers)
  - 12 Actionable Cheat Codes with one-tap copy
- **10 Interactive Concept Bridges** (*Ṛta, Śūnya, Ākāśa, Prāṇa, Māyā, Sphoṭa, Saṃskāra, Dharma, Karma, Agni*) with explicit epistemic boundaries
- **5 Live Interactive Labs**
  1. Coherent Prāṇāyāma Breath Orb (5.5s / 5.5s HRV resonance with haptics)
  2. Tridoṣa × Circadian 24-Hour Solar Wheel (`CustomPainter`)
  3. Nikhilam Base-100 Fast Multiplier
  4. Piṅgala Binary ↔ Chandas Meter Decoder
  5. Baudhāyana Śulba √2 Series Convergence Engine
- **Museum-Grade Bundled Artwork** (`assets/images/`) + generated Android launcher icons (`mipmap-*`)
- **Offline Persistence** via `shared_preferences` (bookmarks, read progress, custom folios)
- **5 Guided Reading Paths** + **Custom Folio Creator**

## Download APK via GitHub Actions
Every push to `main` automatically runs [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) to analyze, test, and build `app-release.apk`.
- Go to the **Actions** tab → open the latest **Build JÑĀNA Android APK** run → download **`jnana-android-release-apk`**.
- Pushing a version tag (`git tag v1.0.0 && git push --tags`) also publishes the APK to **GitHub Releases**.

## Interactive Web Preview
A self-contained cinematic preview is included at [`docs/index.html`](docs/index.html) (enable **GitHub Pages → `main` / `/docs`** to host it live).

## Build Android APK Locally
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

> Note: This project uses Flutter 3.50 (`material_ui`) and Java 17/21 target with Android SDK 34–36.
