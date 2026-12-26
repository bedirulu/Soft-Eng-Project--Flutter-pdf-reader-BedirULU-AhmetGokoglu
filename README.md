# Study PDF Reader (`Flutter_Exams`)

A modular, cross-platform **Active PDF Study Assistant** engineered in Flutter according to Software Engineering curriculum standards (IEEE 830 SRS, 4-Layer Architecture, UML Modeling, Automated Testing, and Full Traceability).

---

## Key Features
- **Local & Built-in Demo PDF Support:** Open any `.pdf` from your device or launch a built-in 3-page **Software Engineering Sample PDF** with one click for instant demos.
- **Active Reading Tools:** In-PDF text search, persistent bookmarks, color-coded highlights (Yellow / Green / Pink), page-anchored study notes, and a global vocabulary notebook.
- **Contextual Lookup & AI Study Prompts:** Select any text inside a PDF to launch Google Translate, Google Search, TDK Dictionary, OS Share, or structured ChatGPT / Gemini prompts (*Explain*, *Summarize*, *Discuss*).
- **RSVP Speed Reader (`100–700 WPM`):** Extracts document text and presents words sequentially with play/pause, rewind, and live progress tracking.
- **Focus & Gamification:** Distraction-free **Reading Mode**, configurable **Auto-Scroll**, session timer, Silver (`🥈`) / Gold (`🥇`) study tokens, worm-book progress bar (`🐛...📚`), fast-scroll flash alert, and accelerometer-dismissible inactivity overlays.
- **Multi-Format Export:** Copy structured study reports in **TXT**, **RFC-4180 CSV**, and **Markdown**.
- **Full i18n & Theme:** Live switching between **Türkçe**, **English**, and **Español**, plus persisted Material 3 Light/Dark themes.

---

## Software Engineering Architecture

Refactored from an initial 2,065-line single-file prototype into a **4-Layer Clean Modular Architecture**:

```text
lib/
├── main.dart                     # Composition root & dependency injection
├── core/                         # Constants, TR/EN/ES localizations, M3 themes, formatters
├── domain/                       # Immutable models, repository contract (DIP), prompt & export strategies
├── data/                         # SharedPreferences & In-Memory repos, platform-safe adapters
├── application/                  # ReaderController (ChangeNotifier / Observer)
└── presentation/                 # Modular screens, bottom sheets, dialogs & overlays
```

### Applied Design Patterns
- **Observer Pattern:** `ReaderController` (`ChangeNotifier`) + `ListenableBuilder`
- **Repository Pattern:** `ReaderStorageRepository` interface with `SharedPrefsStorageRepository` and `InMemoryStorageRepository`
- **Adapter / Facade Pattern:** `DeviceFeedbackService`, `ExternalLinkService`, and `PdfDocumentService`
- **Strategy Pattern:** `ReportExporter` (TXT / CSV / Markdown) and `AiPromptBuilder` (TR / EN / ES prompts)

---

## Course Documentation Deliverables (`docs/`)

| Document | Standard / Scope | File |
| :--- | :--- | :--- |
| **Software Requirements Specification (SRS)** | IEEE 830 (`FR-01..18`, `NFR-01..08`, RTM) | [docs/01_SOFTWARE_REQUIREMENTS_SPECIFICATION.md](docs/01_SOFTWARE_REQUIREMENTS_SPECIFICATION.md) |
| **System Architecture & Design (SDD)** | IEEE 1016 (4-Layer Architecture, Design Patterns, Schema) | [docs/02_SYSTEM_ARCHITECTURE_AND_DESIGN.md](docs/02_SYSTEM_ARCHITECTURE_AND_DESIGN.md) |
| **UML Diagrams** | Use Case, Class, Sequence, State Machine, ER, Activity (Mermaid) | [docs/03_UML_DIAGRAMS.md](docs/03_UML_DIAGRAMS.md) |
| **Software Testing & QA Report** | IEEE 829 (23 Automated Test Cases, Defect Log, Build Proof) | [docs/04_SOFTWARE_TESTING_AND_QA.md](docs/04_SOFTWARE_TESTING_AND_QA.md) |
| **SDLC & Live Presentation Guide** | Iterative Process, WBS, Risk Matrix, Demo Script | [docs/05_SDLC_PROJECT_MANAGEMENT_AND_PRESENTATION_GUIDE.md](docs/05_SDLC_PROJECT_MANAGEMENT_AND_PRESENTATION_GUIDE.md) |

---

## Running & Verification

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Static Analysis & Automated Tests
```bash
dart analyze
flutter test
```
Verified status:
- `dart analyze`: **0 issues found**
- `flutter test`: **23 / 23 tests passed** (10 pure unit tests, 8 controller/service/repository tests, 5 widget integration tests)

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
