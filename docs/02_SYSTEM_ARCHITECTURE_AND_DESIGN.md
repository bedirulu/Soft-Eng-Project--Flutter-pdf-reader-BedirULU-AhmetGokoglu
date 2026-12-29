# System Architecture and Software Design Document (SDD)
## Study PDF Reader (`Flutter_Exams`)

**Standard Alignment:** IEEE Std 1016 & Course Reference (*Software Design: Data/Architectural/Interface/Procedural, Modularity 5 Criteria, Risk Analysis, Secure Coding, System Architecture Component Types*)  
**Version:** `1.1.0+1`

---

## 1. Architectural Overview & Motivation
In the initial prototype (`v1.0`), all UI widgets, timers, sensor listeners, storage calls, URL builders, and data models resided inside a single **2,065-line `lib/main.dart`** file. This created high coupling, untestable business logic, unreachable dead paths (`_okumaModu`), partial persistence, and desktop runtime risks.

To satisfy Software Engineering architectural quality attributes (**maintainability, dependability/security, efficiency, acceptability**), the system was refactored into a **4-Layer Clean Modular Architecture**:

```text
+-------------------------------------------------------------------+
|                        PRESENTATION LAYER                         |
|  ReaderHomeScreen, SpeedReaderScreen, InAppWebScreen,             |
|  StudyWorkspaceSheet, SelectionActionSheet, SettingsSheet, ...    |
+---------------------------------+---------------------------------+
                                  | observes (ListenableBuilder)
                                  v
+---------------------------------+---------------------------------+
|                        APPLICATION LAYER                          |
|  ReaderController (ChangeNotifier)                                |
|  Coordinates state, timers, sessions, bookmarks, notes, export    |
+----------------+--------------------------------+-----------------+
                 | uses pure rules & models       | depends on interfaces
                 v                                v
+----------------+----------------+   +-----------+-----------------+
|          DOMAIN LAYER           |   |         DATA LAYER          |
|  Models: StudyNote,             |   |  SharedPrefsStorageRepo     |
|   TextHighlight, RecentFile,    |   |  InMemoryStorageRepo        |
|   ReaderSettings, ReadingStats  |   |  PlatformDeviceFeedbackSvc  |
|  Services: AiPromptBuilder,     |   |  DefaultPdfDocumentService  |
|   ReportExporter                |   |  PlatformExternalLinkSvc    |
|  Repo Interface:                |   +-----------------------------+
|   ReaderStorageRepository       |
+---------------------------------+
                 ^
+----------------+--------------------------------------------------+
|                       CORE / CROSS-CUTTING                        |
|  AppConstants, AppLocalizations (tr/en/es), AppTheme, Formatters  |
+-------------------------------------------------------------------+
```

---

## 2. Four Components of the Design Model (Analysis → Design Mapping)

Per the course reference design model:

| Design Component | Analysis Input | Concrete Project Representation |
| :--- | :--- | :--- |
| **1. Data Design** | ER Diagram & Data Dictionary (`docs/01` §5, `docs/03` §5) | Immutable Dart models (`ReaderSettings`, `ReadingStats`, `StudyNote`, `TextHighlight`, `RecentFile`) + `SharedPreferences` JSON schema (§5 below) |
| **2. Architectural Design** | System Specification & DFD (`docs/03` §7) | 4-Layer Architecture (`Presentation`, `Application`, `Domain`, `Data` + `Core`) + Observer/Repository/Adapter patterns |
| **3. Interface Design** | DFD & Control Flow / Use Cases | Human-UI screens & bottom sheets (wireframes in §8) + Dart contracts (`ReaderStorageRepository`, `DeviceFeedbackService`, `PdfDocumentService`, `ExternalLinkService`) + External Web URI contracts |
| **4. Procedural / Component-Level Design** | PSPEC, CSPEC & State Transition Diagram (`docs/03` §4) | Pseudocode & control specifications in §7 below |

### Architectural Properties (Reference Slide p. 38)
- **Structural Properties:** Strict unidirectional dependency boundaries; `Presentation` observes `ReaderController`, which depends on abstractions (`ReaderStorageRepository`, `DeviceFeedbackService`, `PdfDocumentService`), never importing `shared_preferences`, `vibration`, or `file_picker` directly.
- **Extra-Functional Properties:**
  - *Performance/Efficiency:* `ObjectKey(bytes)` avoids unnecessary PDF reloads; timers stop when no PDF is loaded or screen disposes; query length bounded at `1,500` chars.
  - *Reliability:* Corrupt JSON falls back cleanly (`try/catch`), unsupported desktop/web hardware calls degrade to no-ops.
  - *Security:* Allowed scheme whitelist (`http`/`https`), URL encoding, translate language regex validation, CSV formula-injection neutralization.
  - *Adaptability:* `AppLocalizations` (`tr`/`en`/`es`) and Material 3 light/dark themes switch live without restarts.
- **Families of Related Systems:** `PdfDocumentService`, `ReaderStorageRepository`, and `DeviceFeedbackService` can be swapped to build variants (e.g., cloud-synced reader, e-book reader, exam-kiosk reader) reusing `core/`, `domain/`, and `application/`.

---

## 3. Modularity Evaluation (5 Criteria — Reference Slides p. 36–37)

| Criterion | How Satisfied in `Flutter_Exams` |
| :--- | :--- |
| **Modular Understandability** | Pure classes (`Formatters`, `StudyNote`, `ReportExporter`, `AiPromptBuilder`) can be read and understood standalone without inspecting UI widgets. |
| **Modular Continuity** | Changing CSV quoting or formula neutralization touches only `formatters.dart` / `report_exporter.dart`; changing persistence touches only `data/repositories/`. |
| **Modular Protection** | Hardware exceptions stay trapped inside `DeviceFeedbackService`; malformed JSON stays trapped inside `SharedPrefsStorageRepository._decodeList()`. |
| **Modular Composability** | `SelectionActionSheet`, `SettingsSheet`, `SpeedReaderScreen`, and `InMemoryStorageRepository` are reusable in isolation and in widget tests. |
| **Modular Decomposability** | The 2,065-line monolith was systematically decomposed into `25+` small, single-purpose modules across 5 cohesive directories. |

---

## 4. Applied Design Patterns & SOLID Principles

| Pattern / Principle | Implementation | Architectural Benefit |
| :--- | :--- | :--- |
| **Observer Pattern** | `ReaderController extends ChangeNotifier` + `ListenableBuilder` in UI (`ReaderHomeScreen`, `StudyWorkspaceSheet`, `SettingsSheet`) | Eliminates scattered `setState` coupling and keeps open bottom sheets synchronized live when items are edited or deleted. |
| **Repository Pattern** | `ReaderStorageRepository` interface with `SharedPrefsStorageRepository` and `InMemoryStorageRepository` | Separates persistence mechanics from application logic; enables 100% deterministic tests without mocking platform channels. |
| **Adapter / Facade Pattern** | `DeviceFeedbackService`, `ExternalLinkService`, `PdfDocumentService` | Isolates `wakelock_plus`, `vibration`, `sensors_plus`, `webview_flutter`, `url_launcher`, and `file_picker` behind clean contracts with safe fallbacks on Windows/Web/tests. |
| **Enum-Based Static Dispatchers** | `ReportExporter` (`ExportFormat.txt / csv / markdown`) & `AiPromptBuilder` (`AiActionType`, `AiProvider`) using `abstract final class` + `switch` | Centralizes export/prompt rules in pure domain services decoupled from UI. *(Note: implemented as static dispatchers rather than full polymorphic Strategy interfaces; easily refactored to `abstract interface class` strategies if third-party plugins are introduced.)* |
| **Dependency Inversion (DIP)** | `DevSecOpsReader` accepts optional repository/service dependencies via constructor injection | High-level `ReaderController` depends on abstractions rather than platform plugins. |
| **Single Responsibility (SRP)** | Pure formatting (`Formatters`), serialization (`StudyNote`, `TextHighlight`), and UI rendering live in separate focused files | Every class has one clear reason to change and remains readable. |

---

## 5. Persistence & Data Schema (`SharedPreferences`)

| Key Pattern | Type | Payload Structure |
| :--- | :--- | :--- |
| `reader_settings_v1` | JSON String | `{"isDarkMode": bool, "languageCode": "tr"\|"en"\|"es", "inactivityMinutes": 1..10, "autoScrollSeconds": 5..25}` |
| `son_sayfa_<fileName>` | Integer | Last active page index (`>= 1`) |
| `yer_imleri_v1_<fileName>` | `List<String>` | Sorted integer page numbers (`["1", "4", ...]`) |
| `notlar_v1_<fileName>` | JSON Array | `[{"id", "selectedText", "noteText", "page", "createdAt"}, ...]` |
| `isaretler_v1_<fileName>` | JSON Array | `[{"id", "selectedText", "colorName", "colorValue", "page", "createdAt"}, ...]` |
| `kelime_defteri_v1` | `List<String>` | Saved vocabulary terms (trimmed, deduplicated) |
| `son_dosyalar_v1` | JSON Array | Up to 10 `{"fileName", "openedAt", "totalPages"}` records |

All JSON decoders wrap `jsonDecode` in `try/catch` guards so malformed local entries revert safely to empty lists/defaults instead of crashing on startup.

---

## 6. Risk Analysis & Secure Coding Controls (Reference Slides p. 53–57)

| Threat / Vulnerability Area | Risk / Attack Vector | Control Implemented | Residual Limitation |
| :--- | :--- | :--- | :--- |
| **Untrusted WebView Navigation / Code Injection** | Opening `javascript:`, `file:`, or `data:` URIs inside `InAppWebScreen` (`JavaScriptMode.unrestricted`) | `AiPromptBuilder.isAllowedWebUri()` allows only `http`/`https`; `NavigationDelegate.onNavigationRequest` blocks disallowed schemes; `ExternalLinkService.openUri` enforces the same guard; `open_in_browser` opens tracked `_currentUrl`. | Third-party AI/dictionary sites still require JavaScript to function. |
| **CSV Formula Injection** | Malicious PDF text starting with `=`, `+`, `-`, `@`, `\t`, or `\r` executing as a spreadsheet formula when exported | `Formatters.neutralizeCsvFormula()` + `escapeSafeCsvField()` prepends `'` before RFC-4180 quoting in `ReportExporter._buildCsv()`. | Verified via `TC-05` & `TC-16`. |
| **Oversized Input / URL Overflow** | Selecting an entire multi-page chapter and constructing a giant external URL | `AiPromptBuilder.truncateForQuery()` caps prompt/query source text at `1,500` chars (`AppConstants.maxPromptSourceLength`). | Long selections are cleanly truncated. |
| **Parameter / Language Injection** | Arbitrary `sourceLang`/`targetLang` injected into Translate query URL | Regex `^[a-zA-Z]{2,8}(-[a-zA-Z]{2,4})?$` falls back to `'auto'` / `'tr'`; all parameters encoded with `Uri.encodeComponent` / `Uri.encodeQueryComponent`. | Verified via `TC-14`. |
| **Local Data Sensitivity (At-Rest)** | Study notes/highlights stored in plaintext `SharedPreferences` | Client-side only (no external server transmission, no secrets stored by the app). | Not encrypted at rest; future iteration can migrate to `flutter_secure_storage` / encrypted SQLite. |
| **External CDN Dependency (`web/index.html`)** | `pdf.js` loaded from `cdnjs.cloudflare.com` without SRI hash | HTTPS-only CDN URL; pinned version `2.11.338`. | Offline web usage or CDN tampering risk; future enhancement: bundle `pdf.js` locally or add SRI hash. |
| **Cross-Platform / Memory Safety** | Dart runtime prevents classic C/C++ buffer overflows; bounds checks prevent UI/state overflows | Clamping on page index, WPM (`100..700`), sliders (`1..10`, `5..25`), `maxRecentFiles = 10`, and `try/catch` plugin guards. | Negative/fuzz testing documented in `docs/04`. |

---

## 7. Procedural / Component-Level Specifications (PSPEC & CSPEC)

### 7.1 PSPEC — `ReaderController.handlePageChanged(oldPage, newPage)`
```text
INPUT:  oldPage (int), newPage (int)
STATE:  _isAutoScrolling, _lastPageTransitionAt, _stats, _activeFileName
PROCESS:
  now <- current timestamp
  IF NOT _isAutoScrolling AND _lastPageTransitionAt != null THEN
      elapsedMs <- (now - _lastPageTransitionAt) in milliseconds
      pageDelta <- |newPage - oldPage|
      IF pageDelta >= 1 AND elapsedMs < 450 THEN
          triggerFlash()   // turns _isFlashActive = true for 220ms
      END IF
  END IF
  _lastPageTransitionAt <- now
  _stats.activePage <- newPage
  resetScreenWakeTimer()   // keeps screen awake for 15 min
  persistLastPage()        // async write to ReaderStorageRepository
  notifyListeners()
```

### 7.2 PSPEC — `ReportExporter._buildCsv(...)`
```text
INPUT:  bookmarks, vocabulary, notes, highlights
OUTPUT: RFC-4180 + formula-safe CSV string
PROCESS:
  emit header "type,page,text,detail"
  FOR EACH page IN sort(bookmarks) -> emit "bookmark,<page>,,"
  FOR EACH word IN vocabulary      -> emit "vocabulary,,<escapeSafeCsvField(word)>,"
  FOR EACH note IN notes           -> emit "note,<page>,<escapeSafeCsvField(selectedText)>,<escapeSafeCsvField(noteText)>"
  FOR EACH h IN highlights         -> emit "highlight,<page>,<escapeSafeCsvField(selectedText)>,<escapeSafeCsvField(colorName)>"
```

### 7.3 CSPEC — Control Event Table (`ReaderController`)
| Event / Condition | Current State | Action | Next State |
| :--- | :--- | :--- | :--- |
| `openPdfBytes()` | `EmptyState` or `ActiveReading` | Reset session, load persisted artifacts, start session & inactivity timers | `ManualReading` |
| `inactivityTimer` fires | `ManualReading` | Trigger vibration, start `0–81s` idle emoji loop, reschedule repeat (`45s`) | `IdleAlerting` |
| Pointer input OR `motion > 14.0` | `IdleAlerting` | Cancel emoji timer, reset inactivity & wakelock timers | `ManualReading` |
| `toggleReadingMode(true)` | `ManualReading` | Hide `AppBar`, display Exit Reading Mode FAB | `ReadingMode` |
| `toggleAutoScroll(true)` | `ManualReading` | Clear passive effects, start periodic page-advance timer | `AutoScrolling` |
| `activePage >= totalPages` during auto-scroll | `AutoScrolling` | Cancel auto-scroll timer, restart inactivity timer | `ManualReading` |

---

## 8. Screen Layout Diagrams (Wireframes — Reference Slide p. 46)

```text
[1] Empty State (< 640px Compact / >= 640px Full AppBar)
+--------------------------------------------------+
| PDF Okuyucu                 [Folder][Panel][...] |
+--------------------------------------------------+
|                                                  |
|                 [ PDF Icon ]                     |
|      [ Bilgisayardan / Telefondan PDF Sec ]      |
|      [  Ornek Calisma PDF'i Ac (Demo)     ]      |
|    Test ve ders sunumu icin ornek PDF yukleyin.  |
|                                                  |
+--------------------------------------------------+

[2] Active Reader Screen
+--------------------------------------------------+
| PDF Okuyucu • Sayfa 2   [F][S][B][FS][T][Sp][P]  |
+--------------------------------------------------+
|                                                  |
|           SfPdfViewer.memory(bytes)              |
|   (IdleEmojiOverlay / FlashOverlay layered on    |
|    Stack when active; Reading Mode hides AppBar) |
|                                                  |
+--------------------------------------------------+
| Okuma: 01:12                  🥈 72   🥇 1       |
| ▫️▫️▫️▫️▫️🐛📄📄📄📄📄📄📄📚        Sayfa 2/3  |
+--------------------------------------------------+

[3] Selection Action Bottom Sheet  /  Study Workspace Sheet
+--------------------------------------------------+
| Secilen: "Observer Pattern"                      |
| [Cevir][Ara][TDK][Isaretle][Not][AI][Paylas]     |
|   (When Highlight tapped: [●][●][●][Deftere Ekle])|
+--------------------------------------------------+
```

---

## 9. System Architecture Component Types (Reference Slides p. 175–176)

| Slide Component Type | Role in System | Project Module(s) |
| :--- | :--- | :--- |
| **Sensor** | Detects external/user environmental changes | `sensors_plus` accelerometer stream inside `PlatformDeviceFeedbackService`, PDF pointer/selection listeners in `ReaderHomeScreen` |
| **Actuator** | Produces physical/visual alert effects | `Vibration`, `HapticFeedback`, `WakelockPlus` in `PlatformDeviceFeedbackService`, `IdleEmojiOverlay`, `FlashOverlay` |
| **Communication** | Interfaces with external systems / networks | `PlatformExternalLinkService`, `InAppWebScreen`, `Share.share`, `AiPromptBuilder` |
| **Co-ordination** | Orchestrates subsystems, rules, and state | `ReaderController` (`ChangeNotifier`) |
| **Interface** | Presents controls and information to human users | `ReaderHomeScreen`, `SpeedReaderScreen`, `SelectionActionSheet`, `StudyWorkspaceSheet`, `SettingsSheet`, `ReadingStatusBar` |

*(For System Hierarchies, Emergent Properties, and Hardware/Software/Operator Reliability engineering, see [docs/06_ETHICS_PROFESSIONAL_AND_SYSTEM_ENGINEERING.md](06_ETHICS_PROFESSIONAL_AND_SYSTEM_ENGINEERING.md).)*
