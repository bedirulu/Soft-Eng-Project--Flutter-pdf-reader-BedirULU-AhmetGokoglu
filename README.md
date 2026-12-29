# Study PDF Reader (`Flutter_Exams`)

**Canlı Demo (GitHub Pages — kurulumsuz):** https://bedirulu.github.io/Soft-Eng-Project--Flutter-pdf-reader-BedirULU-AhmetGokoglu/  
**GitHub Deposu:** https://github.com/bedirulu/Soft-Eng-Project--Flutter-pdf-reader-BedirULU-AhmetGokoglu

A modular, cross-platform **Active PDF Study Assistant** engineered in Flutter according to our Software Engineering course reference curriculum (IEEE 830 SRS, IEEE 1016 SDD, IEEE 1012-1998 Validation Test Plan, UML / DFD / Data Dictionary / PSPEC / CSPEC, WBS / PERT / Gantt, Risk Exposure, ACM/IEEE Code of Ethics, and System Engineering).

---

## Key Features
- **Local & Built-in Demo PDF Support:** Open any `.pdf` from your device or launch a built-in 3-page **Software Engineering Sample PDF** with one click for instant demos.
- **Active Reading Tools:** In-PDF text search, persistent bookmarks, color-coded highlights (Yellow / Green / Pink), page-anchored study notes, and a global vocabulary notebook.
- **Contextual Lookup & AI Study Prompts:** Select any text inside a PDF to launch Google Translate, Google Search, TDK Dictionary, OS Share, or structured ChatGPT / Gemini prompts (*Explain*, *Summarize*, *Discuss*) with input-length bounds and scheme validation.
- **RSVP Speed Reader (`100–700 WPM`):** Extracts document text and presents words sequentially with play/pause, restart, and live progress tracking (WPM bounds centralized in `AppConstants`).
- **Focus & Gamification:** Distraction-free **Reading Mode**, configurable **Auto-Scroll**, session timer, Silver (`🥈`) / Gold (`🥇`) study tokens, worm-book progress bar (`🐛...📚`), fast-scroll flash alert, and accelerometer-dismissible inactivity overlays.
- **Multi-Format Safe Export:** Copy structured study reports in **TXT**, **RFC-4180 CSV** (with formula-injection neutralization), and **Markdown**.
- **Full i18n & Theme:** Live switching between **Türkçe**, **English**, and **Español**, plus persisted Material 3 Light/Dark themes.

---

## Software Engineering Architecture

Refactored from an initial 2,065-line single-file prototype into a **4-Layer Clean Modular Architecture**:

```text
lib/
├── main.dart                     # Composition root & dependency injection
├── core/                         # Constants, TR/EN/ES localizations, M3 themes, formatters & CSV safety
├── domain/                       # Immutable models, repository contract (DIP), prompt & export dispatchers
├── data/                         # SharedPreferences & In-Memory repos, platform-safe adapters
├── application/                  # ReaderController (ChangeNotifier / Observer)
└── presentation/                 # Modular screens, bottom sheets, dialogs & overlays
```

### Applied Design Patterns & Mechanisms
- **Observer Pattern:** `ReaderController` (`ChangeNotifier`) + `ListenableBuilder`
- **Repository Pattern:** `ReaderStorageRepository` interface with `SharedPrefsStorageRepository` and `InMemoryStorageRepository`
- **Adapter / Facade Pattern:** `DeviceFeedbackService`, `ExternalLinkService`, and `PdfDocumentService`
- **Enum-Based Static Dispatchers:** `ReportExporter` (TXT / CSV / Markdown) and `AiPromptBuilder` (TR / EN / ES prompts, Translate / Search / TDK URLs — extensible to polymorphic Strategy classes)

---

## Course Documentation Deliverables (`docs/`)

| Document | Standard / Scope | File |
| :--- | :--- | :--- |
| **Software Requirements Specification (SRS)** | IEEE 830 (`FR-01..18`, `NFR-01..08`, App Type, Data Dictionary, Exact RTM `TC-01..30`) | [docs/01_SOFTWARE_REQUIREMENTS_SPECIFICATION.md](docs/01_SOFTWARE_REQUIREMENTS_SPECIFICATION.md) |
| **System Architecture & Design (SDD)** | IEEE 1016 (4-Layer Architecture, 4 Design Components, Modularity 5 Criteria, PSPEC/CSPEC, Wireframes, Secure Coding) | [docs/02_SYSTEM_ARCHITECTURE_AND_DESIGN.md](docs/02_SYSTEM_ARCHITECTURE_AND_DESIGN.md) |
| **UML, DFD & System Hierarchy Models** | Use Case, Class, Sequence, State Machine (STD), ER, Activity, DFD L0/L1, System Hierarchy | [docs/03_UML_DIAGRAMS.md](docs/03_UML_DIAGRAMS.md) |
| **Software Testing & QA Report** | IEEE 1012-1998 Validation Test Plan + IEEE 829 (Estimation, Test Procedure w/ Expected Results, ALAC, 30 Tests, SPR Log) | [docs/04_SOFTWARE_TESTING_AND_QA.md](docs/04_SOFTWARE_TESTING_AND_QA.md) |
| **SDLC, Project Management & Demo Guide** | 8 SDLC Phases, Model Comparison, Taxonomy, Team Structure, WBS, PERT, Gantt, `p × E` Risk Matrix, Demo Script | [docs/05_SDLC_PROJECT_MANAGEMENT_AND_PRESENTATION_GUIDE.md](docs/05_SDLC_PROJECT_MANAGEMENT_AND_PRESENTATION_GUIDE.md) |
| **Ethics, IP & System Engineering** | ACM/IEEE 8 Principles, Confidentiality/Competence/IP/Misuse, Emergent Properties, Reliability Types, Component Classification | [docs/06_ETHICS_PROFESSIONAL_AND_SYSTEM_ENGINEERING.md](docs/06_ETHICS_PROFESSIONAL_AND_SYSTEM_ENGINEERING.md) |

*(Legacy Turkish v1.0 archive notes: [docs/program_dokumani.md](docs/program_dokumani.md) and [docs/degisiklik_gecmisi.md](docs/degisiklik_gecmisi.md) are retained for historical traceability and marked as superseded by `docs/01..06`.)*

---

## License & Third-Party Notice
Project source code is licensed under the [MIT License](LICENSE). Third-party packages declared in [pubspec.yaml](pubspec.yaml) (notably `syncfusion_flutter_pdfviewer` and `syncfusion_flutter_pdf`) remain governed by their respective Syncfusion Community/Commercial licenses.

---

## Running & Verification

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Static Analysis & Automated Tests
```bash
dart analyze
flutter test --reporter expanded
```
Verified status (`v1.1.0+1`):
- `dart analyze`: **0 issues found**
- `flutter test`: **30 / 30 tests passed** (12 pure unit tests, 12 service/controller/repository/ALAC tests, 6 widget integration tests)

### 3. Run or Build Application
- **Web (Chrome / Edge — ready out of the box on Windows):**
  ```bash
  flutter run -d chrome
  # or production build:
  flutter build web
  ```
- **Android:**
  ```bash
  flutter run -d android
  ```
- **Windows Desktop:** Requires Windows **Developer Mode** enabled (`start ms-settings:developers`) so Flutter can create plugin symlinks:
  ```bash
  flutter run -d windows
  ```
