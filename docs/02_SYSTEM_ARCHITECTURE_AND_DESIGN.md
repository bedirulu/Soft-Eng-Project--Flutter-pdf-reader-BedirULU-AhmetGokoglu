# System Architecture and Software Design Document (SDD)
## Study PDF Reader (`Flutter_Exams`)

**Standard Alignment:** IEEE Std 1016 & Ian Sommerville *Software Engineering* (Ch. 6: Architectural Design, Ch. 7: Design and Implementation)

---

## 1. Architectural Overview & Motivation
In the initial prototype (`v1.0`), all UI widgets, timers, sensor listeners, storage calls, URL builders, and data models resided inside a single **2,065-line `lib/main.dart`** file. This created high coupling, untestable business logic, unreachable dead paths (`_okumaModu`), partial persistence, and desktop runtime risks.

To satisfy Software Engineering architectural quality attributes (**modularity, maintainability, testability, portability**), the system was refactored into a **4-Layer Clean Modular Architecture**:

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

## 2. Module & Directory Structure

```text
lib/
├── main.dart                                   # Dependency composition root & DevSecOpsReader widget
├── core/
│   ├── constants/app_constants.dart            # Storage keys, timing constants, idle emoji timeline
│   ├── localization/app_localizations.dart     # Full TR / EN / ES dictionary with token interpolation
│   ├── theme/app_theme.dart                    # Material 3 Light & Dark theme definitions
│   └── utils/formatters.dart                   # Duration, progress, worm-track, RFC-4180 CSV escaping
├── domain/
│   ├── models/
│   │   ├── reader_settings.dart                # Validated settings value object + JSON serialization
│   │   ├── reading_stats.dart                  # Immutable session timer & silver/gold token model
│   │   ├── recent_file.dart                    # Recent document history entry
│   │   ├── study_note.dart                     # Page-anchored study note model
│   │   └── text_highlight.dart                 # Color-tagged highlight model (ARGB int color)
│   ├── repositories/
│   │   └── reader_storage_repository.dart      # Abstract storage contract (DIP)
│   └── services/
│       ├── prompt_builder.dart                 # AI prompt & lookup URL builder
│       └── report_exporter.dart                # TXT, CSV, and Markdown study report generator
├── data/
│   ├── repositories/
│   │   ├── in_memory_storage_repository.dart   # Deterministic test repository
│   │   └── shared_prefs_storage_repository.dart# JSON-backed SharedPreferences implementation
│   └── services/
│       ├── device_feedback_service.dart        # Platform-safe wakelock, vibration & accelerometer adapter
│       ├── external_link_service.dart          # Mobile WebView vs Desktop/Web browser adapter
│       └── pdf_picker_service.dart             # FilePicker, Syncfusion text extractor & demo PDF builder
├── application/
│   └── reader_controller.dart                  # ChangeNotifier orchestrator (Observer pattern)
└── presentation/
    ├── screens/
    │   ├── in_app_web_screen.dart              # Embedded WebView browser page
    │   ├── reader_home_screen.dart             # Main responsive PDF workspace screen
    │   └── speed_reader_screen.dart            # RSVP speed reader (100-700 WPM)
    └── widgets/
        ├── ai_action_sheet.dart                # ChatGPT & Gemini action picker
        ├── pdf_search_dialog.dart              # In-PDF search modal
        ├── reading_overlays.dart               # IdleEmojiOverlay & FlashOverlay
        ├── reading_status_bar.dart             # Bottom metrics & worm-book bar
        ├── selection_action_sheet.dart         # Text selection contextual drawer
        ├── settings_sheet.dart                 # Preferences & About/Feedback sheet
        └── study_workspace_sheet.dart          # Bookmarks, Highlights, Vocab, Notes, History & Exports
```

---

## 3. Applied Design Patterns & SOLID Principles

| Pattern / Principle | Implementation | Architectural Benefit |
| :--- | :--- | :--- |
| **Observer Pattern** | `ReaderController extends ChangeNotifier` + `ListenableBuilder` in UI (`ReaderHomeScreen`, `StudyWorkspaceSheet`, `SettingsSheet`) | Eliminates scattered `setState` coupling and keeps open bottom sheets synchronized live when items are edited or deleted. |
| **Repository Pattern** | `ReaderStorageRepository` interface with `SharedPrefsStorageRepository` and `InMemoryStorageRepository` | Separates persistence mechanics from application logic; enables 100% deterministic tests without mocking platform channels. |
| **Adapter / Facade Pattern** | `DeviceFeedbackService`, `ExternalLinkService`, `PdfDocumentService` | Isolates `wakelock_plus`, `vibration`, `sensors_plus`, `webview_flutter`, `url_launcher`, and `file_picker` behind clean contracts with safe fallbacks on Windows/Web/tests. |
| **Strategy Pattern** | `ReportExporter` (`ExportFormat.txt / csv / markdown`) & `AiPromptBuilder` (`AiActionType`, `AiProvider`) | Adding a new export format or AI provider requires extending a pure domain service without touching UI widgets. |
| **Dependency Inversion (DIP)** | `DevSecOpsReader` accepts optional repository/service dependencies via constructor injection | High-level `ReaderController` never imports `shared_preferences`, `file_picker`, or `vibration` directly. |
| **Single Responsibility (SRP)** | Pure Dart formatting (`Formatters`), serialization (`StudyNote`, `TextHighlight`), and UI rendering live in separate focused files | Every class has one clear reason to change and remains small and readable. |

---

## 4. Persistence & Data Schema (`SharedPreferences`)

| Key Pattern | Type | Payload Structure |
| :--- | :--- | :--- |
| `reader_settings_v1` | JSON String | `{"isDarkMode": bool, "languageCode": "tr"\|"en"\|"es", "inactivityMinutes": 1..10, "autoScrollSeconds": 5..25}` |
| `son_sayfa_<fileName>` | Integer | Last active page index (`>= 1`) |
| `yer_imleri_v1_<fileName>` | `List<String>` | Sorted integer page numbers (`["1", "4", ...]`) |
| `notlar_v1_<fileName>` | JSON Array | `[{"id", "selectedText", "noteText", "page", "createdAt"}, ...]` |
| `isaretler_v1_<fileName>` | JSON Array | `[{"id", "selectedText", "colorName", "colorValue", "page", "createdAt"}, ...]` |
| `kelime_defteri_v1` | `List<String>` | Saved vocabulary terms |
| `son_dosyalar_v1` | JSON Array | Up to 10 `{"fileName", "openedAt", "totalPages"}` records |

All JSON decoders wrap `jsonDecode` in `try/catch` guards so malformed local entries revert safely to empty lists/defaults instead of crashing on startup.

---

## 5. Cross-Platform Safety & Error Handling Strategy
1. **WebView Desktop/Web Protection (`ExternalLinkService`):** Because `webview_flutter` does not provide a default implementation on Windows desktop or Web browsers, `PlatformExternalLinkService` inspects `kIsWeb` and `defaultTargetPlatform`. Embedded `InAppWebScreen` is pushed only on Android/iOS; Desktop/Web automatically open the external browser via `launchUrl`.
2. **Hardware Sensor / Vibration Safety (`DeviceFeedbackService`):** `PlatformDeviceFeedbackService` guards `WakelockPlus`, `Vibration`, `HapticFeedback`, and `accelerometerEventStream()` with platform checks (`Android`/`iOS`) and exception handling so Windows, Web, and widget tests never crash with `MissingPluginException`.
3. **Responsive AppBar (`ReaderHomeScreen`):** Viewports narrower than `640px` automatically collapse secondary actions into a `PopupMenuButton` so the title and primary icons never overflow on mobile devices.
