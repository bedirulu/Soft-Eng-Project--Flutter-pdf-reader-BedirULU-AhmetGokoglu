# Software Requirements Specification (SRS)
## Study PDF Reader (`pdf_projesi` / `Flutter_Exams`)

**Standard Alignment:** IEEE Std 830-1998 & Ian Sommerville *Software Engineering* (Ch. 4: Requirements Engineering)  
**Version:** 1.1.0  
**Target Course:** Software Engineering (`Yazılım Mühendisliği`)

---

## 1. Introduction

### 1.1 Purpose
This Software Requirements Specification (SRS) defines the functional, non-functional, interface, and traceability requirements for **Study PDF Reader** (`DevSecOpsReader` / `PDF Okuyucu`), a cross-platform Flutter study assistant designed to transform passive PDF reading into an active, measurable, and exportable learning workflow.

### 1.2 Scope
The application enables students and researchers to:
- Open local PDF documents or load a built-in multi-page sample study PDF (`Software_Engineering_Study_Sample.pdf`).
- Search text, bookmark pages, highlight passages, save vocabulary terms, and record page-anchored study notes.
- Launch contextual external lookups (Google Translate, Google Search, TDK Turkish Dictionary) and structured AI study prompts (ChatGPT, Gemini) from selected passages.
- Read entire documents via a configurable **RSVP (Rapid Serial Visual Presentation) Speed Reader** (`100–700 WPM`).
- Stay focused through active session timers, gamified Silver/Gold study tokens, visual progress tracking, fast-scroll warnings, wakelock management, and accelerometer-dismissible inactivity alerts.
- Persist all study data across restarts and export portable study reports in **TXT**, **RFC-4180 CSV**, and **Markdown**.

### 1.3 Definitions and Acronyms
| Term | Definition |
| :--- | :--- |
| **SRS** | Software Requirements Specification |
| **RSVP** | Rapid Serial Visual Presentation (single-word sequential reading) |
| **WPM** | Words Per Minute |
| **RFC 4180** | Standard CSV format specification defining field quoting rules |
| **RTM** | Requirements Traceability Matrix |
| **DI / DIP** | Dependency Injection / Dependency Inversion Principle |
| **i18n** | Internationalization (multi-language UI support: `tr`, `en`, `es`) |

---

## 2. Overall Description

### 2.1 Product Perspective
Originally prototyped as a monolithic single-file script (`lib/main.dart`, >2,000 lines), the production course deliverable has been re-engineered into a **4-layer modular Flutter application** (`Presentation`, `Application`, `Domain`, `Data`) backed by persistent local storage (`SharedPreferences`) and hardware-safe platform adapters.

### 2.2 User Personas
1. **University Student (Primary):** Reads lecture slides/e-books, translates unfamiliar technical terms, saves vocabulary, highlights key sections, and exports study summaries before exams.
2. **Technical Researcher / Exam Candidate:** Uses Focus/Reading Mode, RSVP Speed Reader, and structured ChatGPT/Gemini explanation prompts to digest dense papers or certification guides.
3. **Course Evaluator / Presenter:** Launches the built-in multi-page Sample PDF demo without requiring external local files and inspects automated test/documentation traceability.

### 2.3 Operating Environment
- **Mobile:** Android (API 21+) & iOS (full support including embedded `WebView`, `Vibration`, `WakelockPlus`, and `Accelerometer`).
- **Web:** Chrome / Edge (`pdf.js` Web worker integration + external tab link handling).
- **Desktop:** Windows / macOS / Linux (graceful no-op hardware fallback + external browser link handling).

### 2.4 Constraints, Assumptions, and Dependencies
- Local storage does not require an external backend or user account; all study records remain strictly client-side.
- Windows native desktop builds require Windows Developer Mode enabled for Flutter plugin symlinks (`ms-settings:developers`); Web and automated test suites run without Developer Mode.
- External lookups (Translate, Google, TDK, ChatGPT, Gemini) assume active internet connectivity.

---

## 3. Functional Requirements

| ID | Requirement | Priority | Acceptance Criteria |
| :--- | :--- | :--- | :--- |
| **FR-01** | **Local PDF Selection** | Must | Users can pick `.pdf` files via system file picker (`FilePicker`); selecting a file loads bytes, records history, and restores saved page/annotations. |
| **FR-02** | **Built-in Demo PDF Loader** | Should | Users can open a generated 3-page Software Engineering sample PDF from the empty state with one click without external file dependencies. |
| **FR-03** | **Last Read Page Restoration** | Must | On opening a previously read PDF, the viewer automatically jumps to the last persisted page clamped within `[1, totalPages]`. |
| **FR-04** | **In-Document Text Search** | Must | Users can search case/text matches inside the loaded PDF and step through `Previous`, `Next`, and `Clear` instances. |
| **FR-05** | **Bookmarks Management** | Must | Users can toggle page bookmarks from the toolbar, view sorted bookmarks in the workspace sheet, jump to bookmarked pages, and delete them; bookmarks persist across restarts. |
| **FR-06** | **Contextual Text Selection Sheet** | Must | Selecting text inside the PDF opens an action bottom sheet after a `900ms` stabilization delay with Translate, Search, TDK, Highlight, Note, AI, and Share options. |
| **FR-07** | **Color Highlighting & Persistence** | Must | Users can tag selected text with Yellow, Green, or Pink highlights; highlights are persisted per document, displayed in the workspace sheet with color indicators, and deletable. |
| **FR-08** | **Page-Anchored Study Notes** | Must | Users can attach custom notes to selected text and current page; notes persist per document, jump to source page on tap, and support deletion. |
| **FR-09** | **Vocabulary Notebook** | Should | Words translated or manually added via "Add to Vocabulary" persist globally, appear in the workspace sheet, trigger PDF search on tap, and support deletion. |
| **FR-10** | **External Lookup & AI Prompt Builder** | Should | Generates localized (`tr`/`en`/`es`) prompts (`Explain`, `Summarize`, `Discuss`) for ChatGPT/Gemini, copies Gemini prompts to clipboard, and opens Translate/Google/TDK safely. |
| **FR-11** | **Native Text Sharing** | Could | Users can share selected quotes along with source filename via the platform share dialog. |
| **FR-12** | **RSVP Speed Reader** | Must | Extracts full PDF text and displays one word at a time at `100–700 WPM` with Play/Pause, Restart, live progress bar, and word counter. |
| **FR-13** | **Focus / Reading Mode** | Must | Toolbar fullscreen button activates distraction-free mode (hiding the `AppBar`) and exposes an `Exit Reading Mode` FAB to restore controls. |
| **FR-14** | **Auto-Scroll Mode** | Should | Automatically advances pages at a user-configured interval (`5–25s`) and stops gracefully upon reaching the final page. |
| **FR-15** | **Reading Metrics & Gamification** | Should | Tracks active reading duration (`MM:SS`), awards `1` Silver token per active second and `1` Gold token per `60` seconds, and renders the worm-book progress bar. |
| **FR-16** | **Inactivity & Fast-Scroll Alerts** | Could | Triggers haptic/vibration + progressive idle emoji overlay after inactivity (`1–10 min`, dismissed via touch or accelerometer shake > `14.0`) and brief flash on rapid page jumps (`<450ms`). |
| **FR-17** | **Multi-Format Study Export** | Must | Exports bookmarks, vocabulary, notes, and highlights to clipboard in **TXT**, **RFC-4180 CSV** (properly quoting commas/quotes/newlines), and **Markdown**. |
| **FR-18** | **i18n, Theme & Persistent Settings** | Must | Supports `Türkçe`, `English`, and `Español` UI localization, Light/Dark Material 3 theme switching, slider preferences, and an About/Repository dialog; settings persist across restarts. |

---

## 4. Non-Functional Requirements

| ID | Category | Requirement | Verification Method |
| :--- | :--- | :--- | :--- |
| **NFR-01** | **Maintainability** | Codebase shall be structured into strict `core`, `domain`, `data`, `application`, and `presentation` layers with zero `dart analyze` issues. | `dart analyze` + architecture review |
| **NFR-02** | **Testability** | Business logic and controller state shall be decoupled from Flutter UI and hardware plugins via interfaces (`ReaderStorageRepository`, `DeviceFeedbackService`, `PdfDocumentService`). | Automated unit & widget test suite |
| **NFR-03** | **Reliability & Fault Tolerance** | Missing hardware sensors, unsupported desktop WebViews, or corrupt JSON in `SharedPreferences` must degrade gracefully without throwing uncaught exceptions. | Platform guards + unit tests |
| **NFR-04** | **Portability** | App must compile cleanly for Web (`flutter build web`) and run tests headlessly on desktop without platform channel crashes. | `flutter build web` + `flutter test` |
| **NFR-05** | **Usability & Responsiveness** | Toolbar actions must adapt cleanly to narrow screens (`<640px`) via an overflow menu to prevent `RenderFlex` overflow errors. | Responsive layout review + widget tests |
| **NFR-06** | **Data Integrity** | CSV exports must conform to RFC 4180 quoting so embedded commas, quotes, or line breaks never shift spreadsheet columns. | Unit test `escapeCsvField` |
| **NFR-07** | **Security & Privacy** | All user notes, highlights, and reading history remain local; external URLs encode query parameters with `Uri.encodeComponent` / `Uri.encodeQueryComponent`. | Code inspection + URL unit tests |
| **NFR-08** | **Resource Lifecycle** | All `Timer`, `StreamSubscription`, and `TextEditingController` instances must be cancelled/disposed when screens or controllers terminate. | `dispose()` verification |

---

## 5. Requirements Traceability Matrix (RTM)

| Req ID | Use Case | Implementing Module(s) | Test Case(s) |
| :--- | :--- | :--- | :--- |
| **FR-01, FR-02** | UC-01 | `pdf_picker_service.dart`, `reader_controller.dart`, `reader_home_screen.dart` | `TC-09`, `TC-10`, `TC-16` |
| **FR-03** | UC-02 | `reader_controller.dart`, `shared_prefs_storage_repository.dart` | `TC-11` |
| **FR-04** | UC-03 | `reader_home_screen.dart`, `pdf_search_dialog.dart` | `TC-16` |
| **FR-05** | UC-04 | `reader_controller.dart`, `study_workspace_sheet.dart` | `TC-11`, `TC-17` |
| **FR-06, FR-07, FR-08, FR-09** | UC-05, UC-06 | `selection_action_sheet.dart`, `study_note.dart`, `text_highlight.dart`, `reader_controller.dart` | `TC-05`, `TC-06`, `TC-11` |
| **FR-10, FR-11** | UC-07 | `prompt_builder.dart`, `ai_action_sheet.dart`, `external_link_service.dart`, `in_app_web_screen.dart` | `TC-08` |
| **FR-12** | UC-08 | `speed_reader_screen.dart`, `pdf_picker_service.dart` | `TC-09`, `TC-18` |
| **FR-13, FR-14** | UC-09 | `reader_controller.dart`, `reader_home_screen.dart` | `TC-11`, `TC-17` |
| **FR-15, FR-16** | UC-10 | `reading_stats.dart`, `formatters.dart`, `device_feedback_service.dart`, `reading_overlays.dart` | `TC-01..03`, `TC-07`, `TC-12`, `TC-13` |
| **FR-17** | UC-11 | `report_exporter.dart`, `formatters.dart`, `study_workspace_sheet.dart` | `TC-04`, `TC-08`, `TC-17` |
| **FR-18** | UC-12 | `app_localizations.dart`, `reader_settings.dart`, `settings_sheet.dart`, `app_theme.dart` | `TC-06`, `TC-15` |
