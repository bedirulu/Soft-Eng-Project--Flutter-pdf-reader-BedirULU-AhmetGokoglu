# Software Process, Project Management & Presentation Guide
## Study PDF Reader (`Flutter_Exams`)

**Standard Alignment:** Ian Sommerville *Software Engineering* (Ch. 2: Software Processes, Ch. 22–23: Project Management & Estimation)

---

## 1. Software Development Life Cycle (SDLC) & Git Evolution

The project followed an **Iterative & Incremental Development Process** observable directly in the repository's commit history:

| Iteration | Phase | Milestones Achieved |
| :--- | :--- | :--- |
| **Iteration 1: Exploratory Prototype** | Feasibility & UI Spike | Initial `MaterialApp`, `AppBar`, `SfPdfViewer.network` & `SfPdfViewer.memory` experiments (`exams.dart`, `mypdfviewernotes.dart`). |
| **Iteration 2: Feature Expansion** | Monolithic MVP | Added text selection sheet, Google/TDK search, ChatGPT/Gemini links, RSVP speed reader, inactivity emoji + vibration, wakelock, notes, highlights, bookmarks, and TXT/CSV export inside `lib/main.dart`. |
| **Iteration 3: Re-engineering & Refactoring** | Software Engineering Quality Upgrade | Decomposed the 2,065-line monolith into a 4-layer architecture (`core`, `domain`, `data`, `application`, `presentation`), fixed unreachable Reading Mode and CSV quoting defects, added full persistence and i18n, added built-in Demo PDF generator, eliminated all analyzer warnings, built comprehensive unit/widget tests, and produced IEEE-aligned SRS, SDD, UML, and QA artifacts. |

---

## 2. Work Breakdown Structure (WBS)

```text
Study PDF Reader (v1.1.0)
├── 1. Requirements & Analysis
│   ├── 1.1 Stakeholder & Persona Definition
│   ├── 1.2 Functional & Non-Functional Specification (SRS)
│   └── 1.3 Requirements Traceability Matrix (RTM)
├── 2. System & Software Design
│   ├── 2.1 4-Layer Architecture & DIP Interfaces
│   ├── 2.2 UML Behavioral & Structural Modeling
│   └── 2.3 Cross-Platform Compatibility Design
├── 3. Implementation & Integration
│   ├── 3.1 Core Utilities, Theme & Full TR/EN/ES Localization
│   ├── 3.2 Domain Models & Export/Prompt Services
│   ├── 3.3 Persistence Repository & Platform Adapters
│   └── 3.4 Modular UI Screens, Overlays & Sample PDF Demo
└── 4. Verification, QA & Release
    ├── 4.1 Static Analysis & Lint Compliance (0 issues)
    ├── 4.2 Unit & Widget Test Automation
    └── 4.3 Web Build Verification & Documentation Audit
```

---

## 3. Risk Management Matrix

| Risk ID | Risk Description | Likelihood | Impact | Mitigation Strategy Implemented |
| :--- | :--- | :--- | :--- | :--- |
| **RSK-01** | `webview_flutter` throws `UnimplementedError` during live Windows/Chrome demo. | High | High | `PlatformExternalLinkService` checks `kIsWeb` and `defaultTargetPlatform`, routing Desktop/Web safely to `url_launcher`. |
| **RSK-02** | Hardware plugins (`sensors_plus`, `vibration`, `wakelock_plus`) crash in headless tests or desktop. | High | Medium | `DeviceFeedbackService` abstracts hardware access and provides `NoOpDeviceFeedbackService` for tests + `try/catch` guards in production. |
| **RSK-03** | Study notes and highlights vanish on restart, hurting demo credibility. | Medium | High | `SharedPrefsStorageRepository` serializes bookmarks, notes, highlights, vocabulary, history, and settings as guarded JSON. |
| **RSK-04** | Presenter does not have a clean PDF file ready during live classroom demo. | Medium | Medium | Built-in `buildSampleStudyPdf()` button loads a 3-page Software Engineering study PDF immediately in memory. |
| **RSK-05** | Windows Developer Mode disabled blocks native Windows plugin compilation. | Medium | Medium | `flutter build web` works without Developer Mode; setup instructions document `ms-settings:developers` clearly. |

---

## 4. Classroom Live Presentation Script (5–7 Minutes)

Follow this sequence when presenting to your Software Engineering instructor:

1. **Problem & Motivation (30 sec):**
   - Explain why passive PDF reading makes students lose focus and forget vocabulary/notes across files.
2. **Architecture & Engineering Transformation (1.5 min):**
   - Mention how the app evolved from an initial 2,065-line single-file prototype into a **4-layer architecture** (`Presentation`, `Application`, `Domain`, `Data`) applying **Observer**, **Repository**, **Adapter/Facade**, and **Strategy** patterns.
   - Show the **UML Class & Sequence Diagrams** in `docs/03_UML_DIAGRAMS.md` and the **SRS / RTM** in `docs/01_SOFTWARE_REQUIREMENTS_SPECIFICATION.md`.
3. **Live Application Demo (2.5 min):**
   - Click **"Örnek Çalışma PDF’i Aç (Demo)"** on the home screen (no file hunting needed!).
   - Show **Bookmark** toggle, **Focus / Reading Mode** (`Fullscreen` icon -> `Okuma Modundan Çık`), and **In-PDF Search**.
   - Select a phrase (e.g., `"Observer Pattern"`) -> show **Highlight (Color)**, **Add Note**, **Vocabulary**, and **AI / Translate** actions.
   - Open **Study Workspace** (`dashboard_customize` icon) -> show saved Bookmark, colored Highlight, Note, and copy **Markdown / CSV / TXT** export.
   - Tap **Speed Reader** (`speed` icon) -> demonstrate live WPM slider (`100–700 WPM`) and Play/Pause.
   - Open **Settings** -> switch `Türkçe` ↔ `English` and toggle **Dark Theme** live.
4. **Quality Assurance & Testing Proof (1 min):**
   - Run `dart analyze` (**0 issues**) and `flutter test` live in terminal to prove automated regression coverage across domain models, RFC-4180 CSV escaping, controller persistence, and UI flows.
