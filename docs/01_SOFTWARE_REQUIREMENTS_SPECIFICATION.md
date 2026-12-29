# Software Requirements Specification (SRS)
## Study PDF Reader (`pdf_projesi` / `Flutter_Exams`)

**Standard Alignment:** IEEE Std 830-1998 & Software Engineering Reference Curriculum (SE Activities, Application Types, Data Dictionary, Requirements Traceability)  
**Version:** `1.1.0+1` (aligned with `pubspec.yaml` and `AppConstants.appVersion`)  
**Target Course:** Software Engineering (`Yazılım Mühendisliği`)

---

## 1. Introduction

### 1.1 Purpose
This Software Requirements Specification (SRS) defines the functional, non-functional, data-dictionary, interface, and traceability requirements for **Study PDF Reader** (`DevSecOpsReader` / `PDF Okuyucu`), a cross-platform Flutter study assistant designed to transform passive PDF reading into an active, measurable, and safely exportable learning workflow.

### 1.2 Scope
The application enables students and researchers to:
- Open local PDF documents or load a built-in multi-page sample study PDF (`Software_Engineering_Study_Sample.pdf`).
- Search text, bookmark pages, highlight passages, save vocabulary terms, and record page-anchored study notes.
- Launch contextual external lookups (Google Translate, Google Search, TDK Turkish Dictionary) and structured AI study prompts (ChatGPT, Gemini) from selected passages with input-length bounds and URL scheme validation.
- Read entire documents via a configurable **RSVP (Rapid Serial Visual Presentation) Speed Reader** (`100–700 WPM`).
- Stay focused through active session timers, gamified Silver/Gold study tokens, visual progress tracking, fast-scroll warnings, wakelock management, and accelerometer-dismissible inactivity alerts.
- Persist all study data across restarts and export portable study reports in **TXT**, **RFC-4180 CSV** (formula-injection neutralized), and **Markdown**.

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
| **ALAC** | Act-Like-A-Customer negative/boundary testing technique |
| **SPR** | Software Problem Report |

---

## 2. Overall Description

### 2.1 Product Perspective & Application Type Classification
Per the Software Engineering course application-type taxonomy (8 types: *Stand-alone, Interactive Transaction-based, Embedded, Batch, Entertainment, Modeling/Simulation, Data Collection, Systems of Systems*):
- **Primary Type:** **Stand-alone Application** — PDF viewing, text extraction, notes, highlights, bookmarks, vocabulary, RSVP speed reading, and reporting run fully locally without requiring a backend server or network connection.
- **Secondary / Hybrid Aspect:** **Web-Service Integrated Client** — Contextual lookup actions (`Translate`, `Google Search`, `TDK`, `ChatGPT`, `Gemini`) integrate outward with cloud-hosted web applications via validated `http`/`https` URLs.

Originally prototyped as a monolithic single-file script (`lib/main.dart`, >2,000 lines), the deliverable (`v1.1.0+1`) has been re-engineered into a **4-layer modular Flutter application** (`Presentation`, `Application`, `Domain`, `Data`) backed by persistent local storage (`SharedPreferences`) and hardware-safe platform adapters.

### 2.2 User Personas
1. **University Student (Primary):** Reads lecture slides/e-books, translates unfamiliar technical terms, saves vocabulary, highlights key sections, and exports study summaries before exams.
2. **Technical Researcher / Exam Candidate:** Uses Focus/Reading Mode, RSVP Speed Reader, and structured ChatGPT/Gemini explanation prompts to digest dense papers or certification guides.
3. **Course Evaluator / Presenter:** Launches the built-in multi-page Sample PDF demo without requiring external local files and inspects automated test/documentation traceability.

### 2.3 Operating Environment
- **Mobile:** Android (API 21+) & iOS (full support including embedded `WebView`, `Vibration`, `WakelockPlus`, and `Accelerometer`).
- **Web:** Chrome / Edge (`pdf.js` CDN worker script + external browser tab link handling).
- **Desktop:** Windows / macOS / Linux (graceful no-op hardware fallback + external browser link handling).

### 2.4 Constraints, Assumptions, and Dependencies
- Local storage does not require an external backend or user account; all study records remain strictly client-side in **unencrypted `SharedPreferences`** (see `NFR-07` caveat).
- Windows native desktop builds require Windows Developer Mode enabled for Flutter plugin symlinks (`ms-settings:developers`); Web builds and headless automated tests run without Developer Mode.
- External lookups (Translate, Google, TDK, ChatGPT, Gemini) and Web `pdf.js` script loading (`cdnjs.cloudflare.com`) assume active internet connectivity.
- Document state is keyed by `fileName`; two distinct local PDFs with the exact same file name share persisted metadata until a content-hash/path key is introduced in a future version.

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
| **FR-08** | **Page-Anchored Study Notes** | Must | Users can attach custom non-empty notes to selected text and current page; notes persist per document, jump to source page on tap, and support deletion. |
| **FR-09** | **Vocabulary Notebook** | Should | Words translated or manually added via "Save Word" persist globally without duplicates, appear in the workspace sheet, trigger PDF search on tap, and support deletion. |
| **FR-10** | **External Lookup & AI Prompt Builder** | Should | Generates localized (`tr`/`en`/`es`) prompts (`Explain`, `Summarize`, `Discuss`) bounded to `1,500` source chars, validates `http`/`https` schemes and language codes, copies Gemini prompts to clipboard, and opens Translate/Google/TDK safely. |
| **FR-11** | **Native Text Sharing** | Could | Users can share selected quotes along with source filename via the platform share dialog. |
| **FR-12** | **RSVP Speed Reader** | Must | Extracts full PDF text and displays one word at a time at `100–700 WPM` (`default 220`) with Play/Pause, Restart, live progress bar, and word counter. |
| **FR-13** | **Focus / Reading Mode** | Must | Toolbar fullscreen button activates distraction-free mode (hiding the `AppBar`) and exposes an `Exit Reading Mode` FAB to restore controls. |
| **FR-14** | **Auto-Scroll Mode** | Should | Automatically advances pages at a user-configured interval (`5–25s`) and stops gracefully upon reaching the final page. |
| **FR-15** | **Reading Metrics & Gamification** | Should | Tracks active reading duration (`MM:SS`), awards `1` Silver token per active second and `1` Gold token per `60` seconds, and renders the worm-book progress bar. |
| **FR-16** | **Inactivity & Fast-Scroll Alerts** | Could | Triggers haptic/vibration + progressive idle emoji overlay (`0–81s`) after inactivity (`1–10 min`, dismissed via touch or accelerometer shake > `14.0`) and brief `220ms` flash on rapid page jumps (`<450ms`). |
| **FR-17** | **Multi-Format Study Export** | Must | Exports bookmarks, vocabulary, notes, and highlights to clipboard in **TXT**, **RFC-4180 CSV** (properly quoting and neutralizing formula prefixes `=`, `+`, `-`, `@`, `\t`, `\r`), and **Markdown**. |
| **FR-18** | **i18n, Theme & Persistent Settings** | Must | Supports `Türkçe`, `English`, and `Español` UI localization, Light/Dark Material 3 theme switching, slider preferences, and an About/Repository dialog; settings persist across restarts. |

---

## 4. Non-Functional Requirements

| ID | Category | Requirement | Verification Method |
| :--- | :--- | :--- | :--- |
| **NFR-01** | **Maintainability** | Codebase shall be structured into strict `core`, `domain`, `data`, `application`, and `presentation` layers with zero `dart analyze` issues. | `dart analyze` + architecture review |
| **NFR-02** | **Testability** | Business logic and controller state shall be decoupled from Flutter UI and hardware plugins via interfaces (`ReaderStorageRepository`, `DeviceFeedbackService`, `PdfDocumentService`, `ExternalLinkService`). | Automated unit & widget test suite (`TC-01..30`) |
| **NFR-03** | **Reliability & Fault Tolerance** | Missing hardware sensors, unsupported desktop WebViews, empty/out-of-range inputs, or corrupt JSON in `SharedPreferences` must degrade gracefully without throwing uncaught exceptions. | Platform guards + `TC-22`, `TC-24` |
| **NFR-04** | **Portability** | App must compile cleanly for Web (`flutter build web`) and run tests headlessly on desktop without platform channel crashes. | `flutter build web` + `flutter test` |
| **NFR-05** | **Usability & Responsiveness** | Toolbar actions must adapt cleanly to narrow screens (`<640px`) via an overflow menu to prevent `RenderFlex` overflow errors. | Responsive layout review + widget tests |
| **NFR-06** | **Data Integrity** | CSV exports must conform to RFC 4180 quoting so embedded commas, quotes, or line breaks never shift spreadsheet columns. | `TC-04`, `TC-05`, `TC-15`, `TC-16` |
| **NFR-07** | **Security & Privacy** | External URLs must allow only `http`/`https` schemes, encode parameters safely, bound prompt lengths (`<= 1,500` source chars), validate translate language tags, and neutralize CSV formula injection. **Known limitation:** local `SharedPreferences` storage is plaintext (no at-rest encryption); do not store regulated secrets in study notes. | `TC-05`, `TC-06`, `TC-14`, `TC-16` + code audit |
| **NFR-08** | **Resource Lifecycle** | All `Timer`, `StreamSubscription`, `PdfDocument`, and `TextEditingController` instances must be cancelled/disposed when screens or controllers terminate. | `dispose()` / `finally` inspection |

---

## 5. Data Dictionary (Analysis Information Model)

| Entity / Key | Field | Type | Nullable | Constraints / Range | Default | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `ReaderSettings` (`reader_settings_v1`) | `isDarkMode` | `bool` | No | `true \| false` | `false` | Material 3 theme mode |
| `ReaderSettings` | `languageCode` | `String` | No | `'tr' \| 'en' \| 'es'` | `'tr'` | Invalid values fall back to `'tr'` |
| `ReaderSettings` | `inactivityMinutes` | `int` | No | `1..10` (clamped) | `3` | Idle alert trigger delay |
| `ReaderSettings` | `autoScrollSeconds` | `int` | No | `5..25` (clamped) | `12` | Auto-scroll page interval |
| `ReadingStats` (in-memory) | `readingSeconds` | `int` | No | `>= 0` | `0` | Active reading counter |
| `ReadingStats` | `silverTokens` | `int` | No | `>= 0` | `0` | `+1` per active second |
| `ReadingStats` | `goldTokens` | `int` | No | `>= 0` | `0` | `+1` per 60 active seconds |
| `ReadingStats` | `activePage` | `int` | No | `>= 1` | `1` | Active PDF page index |
| `ReadingStats` | `totalPages` | `int` | No | `>= 0` | `0` | `0` before document loads |
| `StudyNote` (`notlar_v1_<fileName>`) | `id` | `String` | No | microsecond epoch text | `''` (decode) | Unique per note |
| `StudyNote` | `selectedText` | `String` | No | trimmed string | `''` | Quoted PDF excerpt |
| `StudyNote` | `noteText` | `String` | No | non-empty trimmed | — | Blank notes rejected by controller |
| `StudyNote` | `page` | `int` | No | `>= 1` | `1` | Source page number |
| `StudyNote` | `createdAt` | `DateTime` | No | ISO-8601 UTC/local | `DateTime.now()` | Creation timestamp |
| `TextHighlight` (`isaretler_v1_<fileName>`) | `id` | `String` | No | microsecond epoch text | `''` (decode) | Unique per highlight |
| `TextHighlight` | `selectedText` | `String` | No | trimmed string | `''` | Highlighted text |
| `TextHighlight` | `colorName` | `String` | No | localized label | `'Sarı'` | Yellow / Green / Pink |
| `TextHighlight` | `colorValue` | `int` | No | 32-bit ARGB int | `0xFFFFEB3B` | Flutter `Color.toARGB32()` |
| `TextHighlight` | `page` | `int` | No | `>= 1` | `1` | Source page number |
| `TextHighlight` | `createdAt` | `DateTime` | No | ISO-8601 | `DateTime.now()` | Creation timestamp |
| `RecentFile` (`son_dosyalar_v1`) | `fileName` | `String` | No | max 10 entries total | `''` | Most recent first |
| `RecentFile` | `openedAt` | `DateTime` | No | ISO-8601 | `DateTime.now()` | Last open timestamp |
| `RecentFile` | `totalPages` | `int` | No | `>= 0` | `0` | Updated on `handleDocumentLoaded` |
| `lastPage` (`son_sayfa_<fileName>`) | value | `int` | Yes | `>= 1` (clamped on load) | `null` | Restored within `[1, totalPages]` |
| `bookmarks` (`yer_imleri_v1_<fileName>`) | value | `List<String>` | No | stringified ints, sorted | `[]` | Decoded to `Set<int>` |
| `vocabulary` (`kelime_defteri_v1`) | value | `List<String>` | No | trimmed, deduplicated | `[]` | App-global vocabulary list |

---

## 6. Requirements Traceability Matrix (RTM — 1:1 Verified Against `docs/04`)

| Req ID | Use Case | Implementing Module(s) | Automated Test Case(s) | Manual / Device Verification |
| :--- | :--- | :--- | :--- | :--- |
| **FR-01** | UC-01 | `pdf_picker_service.dart`, `reader_controller.dart`, `reader_home_screen.dart` | `TC-09`, `TC-25` | `MT-01` (OS file dialog) |
| **FR-02** | UC-01 | `pdf_picker_service.dart`, `reader_controller.dart`, `reader_home_screen.dart` | `TC-17`, `TC-18`, `TC-25`, `TC-27` | — |
| **FR-03** | UC-02 | `reader_controller.dart`, `shared_prefs_storage_repository.dart` | `TC-18`, `TC-22`, `TC-23` | — |
| **FR-04** | UC-03 | `reader_home_screen.dart`, `pdf_search_dialog.dart` | *(UI plugin wrapper — no headless Syncfusion search test)* | `MT-02` (In-PDF search Prev/Next/Clear) |
| **FR-05** | UC-04 | `reader_controller.dart`, `study_workspace_sheet.dart` | `TC-18`, `TC-23`, `TC-27` | — |
| **FR-06** | UC-05 | `selection_action_sheet.dart`, `reader_home_screen.dart` | `TC-30` | `MT-03` (`900ms` PDF drag selection) |
| **FR-07** | UC-05 | `text_highlight.dart`, `selection_action_sheet.dart`, `reader_controller.dart`, `study_workspace_sheet.dart` | `TC-08`, `TC-18`, `TC-21`, `TC-23`, `TC-27`, `TC-30` | — |
| **FR-08** | UC-06 | `study_note.dart`, `reader_controller.dart`, `study_workspace_sheet.dart` | `TC-07`, `TC-18`, `TC-21`, `TC-22`, `TC-23` | — |
| **FR-09** | UC-05 | `reader_controller.dart`, `selection_action_sheet.dart`, `study_workspace_sheet.dart` | `TC-18`, `TC-21`, `TC-22`, `TC-23`, `TC-30` | — |
| **FR-10** | UC-07 | `prompt_builder.dart`, `ai_action_sheet.dart`, `external_link_service.dart`, `in_app_web_screen.dart` | `TC-06`, `TC-13`, `TC-14`, `TC-30` | `MT-04` (live WebView/browser launch) |
| **FR-11** | UC-07 | `external_link_service.dart`, `selection_action_sheet.dart` | `TC-30` (callback button present) | `MT-05` (OS share sheet) |
| **FR-12** | UC-08 | `speed_reader_screen.dart`, `pdf_picker_service.dart`, `app_constants.dart` | `TC-06`, `TC-17`, `TC-22`, `TC-29` | — |
| **FR-13** | UC-09 | `reader_controller.dart`, `reader_home_screen.dart` | `TC-18`, `TC-27` | — |
| **FR-14** | UC-09 | `reader_controller.dart`, `reader_home_screen.dart` | `TC-21` (toggle/stop state) | `MT-06` (timed auto-advance on multi-page PDF) |
| **FR-15** | UC-10 | `reading_stats.dart`, `formatters.dart`, `reader_controller.dart` | `TC-01`, `TC-02`, `TC-03`, `TC-11`, `TC-20` | — |
| **FR-16** | UC-10 | `device_feedback_service.dart`, `reader_controller.dart`, `reading_overlays.dart` | `TC-06`, `TC-19` | `MT-07` (physical vibration & shake) |
| **FR-17** | UC-11 | `report_exporter.dart`, `formatters.dart`, `study_workspace_sheet.dart` | `TC-04`, `TC-05`, `TC-15`, `TC-16`, `TC-27` | — |
| **FR-18** | UC-12 | `app_localizations.dart`, `reader_settings.dart`, `settings_sheet.dart`, `app_theme.dart` | `TC-06`, `TC-10`, `TC-12`, `TC-23`, `TC-26`, `TC-28` | — |
| **NFR-01** | — | Whole `lib/` | `dart analyze` (`0` issues) | — |
| **NFR-03** | — | `shared_prefs_storage_repository.dart`, `reader_controller.dart` | `TC-22`, `TC-24` | — |
| **NFR-06** | — | `formatters.dart`, `report_exporter.dart` | `TC-04`, `TC-05`, `TC-15`, `TC-16` | — |
| **NFR-07** | — | `prompt_builder.dart`, `in_app_web_screen.dart`, `external_link_service.dart`, `report_exporter.dart` | `TC-05`, `TC-06`, `TC-14`, `TC-16` | Code inspection (plaintext storage note) |
