# JÑĀNA · ज्ञान — Vedic & Modern Science Living Library (Android App)

A cinematic, offline-first Flutter Android application uniting classical Vedic scriptures, Indian scientific treatises, modern scientific classics, empirical case studies, and interactive mental-model labs.

## Highlights (v4.0 — Full 20–30 Page Authentic Monographs, Complete Hindi Mode & Fluid Animations)
- **Complete Pure Hindi Mode + Bilingual Default (`हिन्दी / EN | हिन्दी | EN`)**: Switching to **हिन्दी** translates the entire interface, navigation, filters, metadata (`era`, `author`, `script`, `source`), all 6 interactive calculator labs, and full monograph chapters into Hindi with zero English prose left unrendered.
- **108 Deep 20–30 Page Authentic Monographs (`assets/data/folios/<id>.json`)**: Every single entry loads an offline multi-chapter study book (~20–30 swipeable book pages with Table of Contents, Obsidian ↔ Parchment transitions, page progress bar, verified `sourceRef` & Wikimedia scholarly attributions).
- **Subtle Fluid Animations**: Tactile `FluidTapScale` press physics, `FluidEntrance` card glides, smooth `AnimatedSwitcher` tab transitions, animated coverage progress rings, and luminous Prāṇāyāma breath halos.
  - **28 Vedic Scriptures & Darśanas** (Rigveda *Nāsadīya / Hiraṇyagarbha / Puruṣa*, Kena/Praśna/Kaṭha/Taittirīya/Muṇḍaka/Śvetāśvatara/Aitareya/Māṇḍūkya/Chāndogya/Īśa/Bṛhadāraṇyaka Upaniṣads, Yoga Sūtras, Sāṃkhya, Vaiśeṣika, Praśastapāda, Nyāya, Navya-Nyāya, Mīmāṃsā, *Pūrva-Pakṣa*, Prātiśākhya, Bhagavad Gītā, Śulba Sūtras, Pāṇini)
  - **20 Classical Treatises** (Piṅgala, Āryabhaṭīya, Sūrya Siddhānta, Brahmagupta *Brāhmasphuṭa & Khaṇḍakhādyaka*, Śrīdhara, Bhāskarācārya II *Līlāvatī & Siddhānta Śiromaṇi*, Kerala School & Nīlakaṇṭha *Tantrasaṅgraha*, Caraka, Suśruta, Aṣṭāṅga Hṛdayam, Vṛkṣāyurveda, Rasaratnākara, Mānasāra, Nāṭyaśāstra, Saṅgītaratnākara, Arthaśāstra, Bhartṛhari)
  - **24 Modern Science Books & Papers** (Newton, Maxwell, Darwin, Einstein, Noether, Schrödinger, Heisenberg, Bohm, Gödel, Turing, Shannon, Backus–Naur, Feynman, Hawking, Dawkins, Hofstadter, Meadows, West, Sapolsky, Friston, Vaswani et al., Rovelli, Walker)
  - **18 Empirical & Historical Case Studies** (Zero→Silicon, Bakhshali & Gwalior Zero, Pāṇini→Python, *Meru Prastāra*, Mādhava π Acceleration, Lothal Tidal Dockyard, Zawar Zinc Retorts, Chola Lost-Wax Bronze, Iron Pillar, Wootz Nanotube Steel, Jantar Mantar, Stepwells, Suśruta 1794, Circadian Nobel, Resonance HRV, DMN Meditation, Sanskrit Pandit MRI, Quantum Pioneers)
  - **18 Actionable Cheat Codes** with one-tap copy
- **14 Interactive Concept Bridges** (*Ṛta, Śūnya, Ākāśa, Prāṇa, Māyā, Sphoṭa, Saṃskāra, Dharma, Karma, Agni, Spanda, Saṅkalpa, Kāla, Sūtra*) with explicit epistemic boundaries
- **6 Live Interactive Labs**
  1. Coherent Prāṇāyāma Breath Orb (5.5s / 5.5s HRV resonance)
  2. Tridoṣa × Circadian 24-Hour Solar Wheel (`CustomPainter`)
  3. Ūrdhva-Tiryagbhyām Crosswise Convolution Multiplier (any 2-digit numbers)
  4. Nikhilam Base-100 Fast Multiplier
  5. Piṅgala Binary ↔ Chandas Meter Decoder
  6. Baudhāyana Śulba √2 Series Convergence Engine
- **Luxury Editorial Typography & Reader UX**
  - Bundled offline fonts: **Cormorant Garamond** (display/serif), **Plus Jakarta Sans** (UI), **Noto Serif Devanagari** (Sanskrit), and **JetBrains Mono** (formulas & timelines)
  - **Obsidian Night ↔ Warm Parchment** reading mode toggle, text-size toggle, live reading-progress bar, and edge-to-edge Android cutout safe-area fit
- **Museum-Grade Bundled Artwork** (`assets/images/`) + generated Android launcher icons (`mipmap-*`)

## Download APK via GitHub Actions
Every push to `main` automatically runs [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) to analyze, test, and build `app-release.apk`.
- Go to the **Actions** tab → open the latest **Build JÑĀNA Android APK** run → download **`jnana-android-release-apk`**.
- Pushing a version tag (`git tag v2.0.0 && git push --tags`) publishes the APK directly to **GitHub Releases**.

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
