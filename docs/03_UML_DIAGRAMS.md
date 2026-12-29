# UML, DFD & System Hierarchy Models
## Study PDF Reader (`Flutter_Exams`)

All diagrams below accurately match the `v1.1.0+1` codebase in `lib/`.

---

## 1. Use Case Diagram

```mermaid
flowchart LR
    Student(["Student / Researcher"])
    MobileOS(["Mobile OS Services<br/>(Sensors, Share, WebView)"])
    ExtAI(["External Services<br/>(Translate, Google, TDK, ChatGPT, Gemini)"])

    subgraph System["Study PDF Reader System"]
        UC01["UC-01: Open Local or Sample PDF"]
        UC02["UC-02: Restore Last Page & Study Data"]
        UC03["UC-03: Search Text in PDF"]
        UC04["UC-04: Manage Bookmarks"]
        UC05["UC-05: Highlight Passage & Save Vocabulary"]
        UC06["UC-06: Create & Manage Study Notes"]
        UC07["UC-07: Translate, Search & Launch AI Prompts"]
        UC08["UC-08: Speed Read Document (RSVP)"]
        UC09["UC-09: Use Reading Mode & Auto-Scroll"]
        UC10["UC-10: Track Session Stats & Inactivity Alerts"]
        UC11["UC-11: Export TXT / CSV / Markdown Reports"]
        UC12["UC-12: Configure Language, Theme & Timers"]
    end

    Student --> UC01
    Student --> UC03
    Student --> UC04
    Student --> UC05
    Student --> UC06
    Student --> UC07
    Student --> UC08
    Student --> UC09
    Student --> UC11
    Student --> UC12

    UC01 -.->|"includes"| UC02
    UC07 --> ExtAI
    UC07 --> MobileOS
    UC10 --> MobileOS
```

---

## 2. Architecture & Domain Class Diagram

```mermaid
classDiagram
    class DevSecOpsReader {
        -ReaderController _controller
        -ExternalLinkService _externalLinkService
        +build(context) Widget
    }

    class ReaderController {
        -ReaderStorageRepository _storage
        -DeviceFeedbackService _feedback
        -PdfDocumentService _pdfService
        -ReaderSettings _settings
        -ReadingStats _stats
        -Uint8List? _pdfBytes
        -String? _activeFileName
        +initialize() Future~void~
        +pickAndOpenPdf() Future~bool~
        +openSamplePdf() Future~void~
        +openPdfBytes(bytes, fileName) Future~void~
        +toggleReadingMode() void
        +toggleAutoScroll(onAdvancePage) void
        +stopAutoScroll() void
        +toggleBookmark(page) Future~void~
        +addNote(selectedText, noteText) Future~void~
        +deleteNote(id) Future~void~
        +addHighlight(selectedText, colorName, colorValue) Future~void~
        +deleteHighlight(id) Future~void~
        +addVocabularyWord(word) Future~void~
        +removeVocabularyWord(word) Future~void~
        +extractLoadedDocumentText() String
        +exportReport(format) String
        +clearPassiveEffects() void
    }

    class ReaderStorageRepository {
        <<interface>>
        +loadSettings() Future~ReaderSettings~
        +saveSettings(settings) Future~void~
        +loadLastPage(fileName) Future~int?~
        +saveLastPage(fileName, page) Future~void~
        +loadBookmarks(fileName) Future~Set~int~~
        +saveBookmarks(fileName, bookmarks) Future~void~
        +loadNotes(fileName) Future~List~StudyNote~~
        +saveNotes(fileName, notes) Future~void~
        +loadHighlights(fileName) Future~List~TextHighlight~~
        +saveHighlights(fileName, highlights) Future~void~
        +loadVocabulary() Future~List~String~~
        +saveVocabulary(vocabulary) Future~void~
        +loadRecentFiles() Future~List~RecentFile~~
        +saveRecentFiles(recentFiles) Future~void~
    }

    class SharedPrefsStorageRepository
    class InMemoryStorageRepository

    class DeviceFeedbackService {
        <<interface>>
        +enableWakelock() Future~void~
        +disableWakelock() Future~void~
        +triggerInactivityVibration() Future~void~
        +triggerEmojiTransitionVibration(intense) Future~void~
        +motionMagnitudeStream() Stream~double~
    }

    class PdfDocumentService {
        <<interface>>
        +pickPdf() Future~PickedPdfDocument?~
        +extractText(bytes) String
        +buildSampleStudyPdf() Uint8List
    }

    class ExternalLinkService {
        <<interface>>
        +openUri(context, uri, preferInAppWebView, inAppWebViewBuilder) Future~void~
        +shareText(text, subject) Future~void~
    }

    class StudyNote {
        +String id
        +String selectedText
        +String noteText
        +int page
        +DateTime createdAt
        +toJson() Map
        +fromJson(json) StudyNote
    }

    class TextHighlight {
        +String id
        +String selectedText
        +String colorName
        +int colorValue
        +int page
        +DateTime createdAt
        +toJson() Map
        +fromJson(json) TextHighlight
    }

    class RecentFile {
        +String fileName
        +DateTime openedAt
        +int totalPages
        +toJson() Map
        +fromJson(json) RecentFile
    }

    class ReaderSettings {
        +bool isDarkMode
        +String languageCode
        +int inactivityMinutes
        +int autoScrollSeconds
    }

    class ReadingStats {
        +int readingSeconds
        +int silverTokens
        +int goldTokens
        +int activePage
        +int totalPages
        +tickOneSecond() ReadingStats
    }

    class Formatters {
        <<utility>>
        +formatDuration(totalSeconds) String
        +calculateReadingProgress(activePage, totalPages) double
        +buildWormBookTrack(activePage, totalPages, steps) String
        +neutralizeCsvFormula(value) String
        +escapeCsvField(value) String
        +escapeSafeCsvField(value) String
    }

    class ReportExporter {
        <<dispatcher>>
        +export(format, fileName, bookmarks, vocabulary, notes, highlights, l10n) String
    }

    class AiPromptBuilder {
        <<dispatcher>>
        +truncateForQuery(rawText, maxLength) String
        +isAllowedWebUri(uri) bool
        +buildPrompt(selectedText, action, languageCode) String
        +buildAiUri(prompt, provider) Uri
        +buildTranslateUri(text, sourceLang, targetLang) Uri
        +buildSearchUri(text, languageCode) Uri
        +buildTdkUri(text) Uri
    }

    DevSecOpsReader --> ReaderController : owns
    DevSecOpsReader --> ExternalLinkService : injects
    ReaderController --> ReaderStorageRepository : persists via
    ReaderController --> DeviceFeedbackService : alerts via
    ReaderController --> PdfDocumentService : loads via
    ReaderController --> ReaderSettings : holds
    ReaderController --> ReadingStats : tracks
    ReaderController "1" *-- "0..*" StudyNote : manages
    ReaderController "1" *-- "0..*" TextHighlight : manages
    ReaderController "1" *-- "0..*" RecentFile : tracks
    ReaderController ..> ReportExporter : delegates export
    ReportExporter ..> Formatters : uses CSV safety
    ExternalLinkService ..> AiPromptBuilder : validates http/https
    ReaderStorageRepository <|.. SharedPrefsStorageRepository
    ReaderStorageRepository <|.. InMemoryStorageRepository
```

---

## 3. Sequence Diagrams

### 3.1 Open PDF & Restore Persisted Study State

```mermaid
sequenceDiagram
    actor User
    participant Home as ReaderHomeScreen
    participant Ctrl as ReaderController
    participant PdfSvc as PdfDocumentService
    participant Repo as ReaderStorageRepository
    participant Viewer as SfPdfViewer

    User->>Home: Tap "Select PDF" or "Open Sample PDF"
    Home->>Ctrl: pickAndOpenPdf() / openSamplePdf()
    Ctrl->>PdfSvc: pickPdf() / buildSampleStudyPdf()
    PdfSvc-->>Ctrl: fileName + Uint8List bytes
    Ctrl->>Repo: loadLastPage(fileName)
    Repo-->>Ctrl: savedPage (e.g. 3)
    Ctrl->>Repo: loadBookmarks / loadNotes / loadHighlights(fileName)
    Repo-->>Ctrl: persisted collections
    Ctrl->>Repo: saveRecentFiles(...)
    Ctrl-->>Home: notifyListeners()
    Home->>Viewer: Render SfPdfViewer.memory(bytes)
    Viewer-->>Home: onDocumentLoaded(totalPages)
    Home->>Ctrl: handleDocumentLoaded(totalPages)
    Ctrl-->>Home: clamped restoredPage (3)
    Home->>Viewer: jumpToPage(3)
```

### 3.2 Text Selection → Highlight / Note / AI Prompt Flow

```mermaid
sequenceDiagram
    actor User
    participant Viewer as SfPdfViewer
    participant Home as ReaderHomeScreen
    participant Sheet as SelectionActionSheet
    participant Ctrl as ReaderController
    participant Ext as ExternalLinkService

    User->>Viewer: Select passage in PDF
    Viewer-->>Home: onTextSelectionChanged(details)
    Note over Home: Wait 900ms stabilization timer
    Home->>Viewer: clearSelection()
    Home->>Sheet: showModalBottomSheet(selectedText)
    alt Add Highlight
        User->>Sheet: Pick color (Yellow / Green / Pink)
        Sheet->>Ctrl: addHighlight(text, colorName, colorValue)
        Ctrl->>Ctrl: Persist via ReaderStorageRepository
    else Add Study Note
        User->>Sheet: Tap "Note" -> Enter text -> Save
        Sheet->>Ctrl: addNote(selectedText, noteText)
        Ctrl->>Ctrl: Persist via ReaderStorageRepository
    else Ask AI (ChatGPT / Gemini)
        User->>Sheet: Tap "AI" -> Choose provider & action
        Home->>Ext: openUri(AiPromptBuilder.buildAiUri(...))
        Note over Ext: Validates http/https scheme.<br/>Embedded WebView on Mobile;<br/>External Browser on Windows/Web
    end
```

### 3.3 Inactivity Detection & Accelerometer Shake Dismissal

```mermaid
sequenceDiagram
    participant Timer as InactivityTimer
    participant Ctrl as ReaderController
    participant Fb as DeviceFeedbackService
    participant UI as IdleEmojiOverlay
    participant Accel as AccelerometerStream

    Timer-->>Ctrl: Timeout elapsed (1-10 min)
    Ctrl->>Fb: triggerInactivityVibration()
    Ctrl->>Ctrl: startIdleEmoji()
    Ctrl-->>UI: notifyListeners() -> Show overlay
    loop Every 1 second (up to 81s)
        Ctrl->>Ctrl: advanceIdleEmojiSecond()
        alt Emoji milestone changed
            Ctrl->>Fb: triggerEmojiTransitionVibration(intense: sec >= 50)
        end
    end
    Accel-->>Ctrl: magnitude > 14.0 (device shaken)
    Ctrl->>Ctrl: stopIdleEmoji()
    Ctrl-->>UI: Hide IdleEmojiOverlay
```

---

## 4. State Machine Diagram / STD (Reading Session Lifecycle)

```mermaid
stateDiagram-v2
    [*] --> EmptyState : App launched (no PDF)
    EmptyState --> ActiveReading : openPdfBytes() / openSamplePdf()

    state ActiveReading {
        [*] --> ManualReading
        ManualReading --> ReadingMode : toggleReadingMode(true)
        ReadingMode --> ManualReading : Exit Reading Mode FAB
        ManualReading --> AutoScrolling : toggleAutoScroll(true)
        AutoScrolling --> ManualReading : toggleAutoScroll(false) or last page
        ManualReading --> FastScrollFlash : pageDelta >= 1 within <450ms
        FastScrollFlash --> ManualReading : 220ms flash timer expires
        ManualReading --> IdleAlerting : inactivity timeout reached
        IdleAlerting --> ManualReading : pointer interaction OR shake > 14.0
    }

    ActiveReading --> EmptyState : dispose / session reset
    ActiveReading --> [*] : App closed (persistLastPage)
```

---

## 5. Persistence Entity-Relationship (ER) Diagram

*(Note: `fileName` serves as the logical document key in `SharedPreferences`; two distinct files with identical names currently collide. `READER_SETTINGS` and `VOCABULARY_WORD` are intentionally app-global stores across all PDFs.)*

```mermaid
erDiagram
    APP_GLOBAL_STORE ||--|| READER_SETTINGS : "stores"
    APP_GLOBAL_STORE ||--o{ VOCABULARY_WORD : "stores globally"
    APP_GLOBAL_STORE ||--o{ PDF_DOCUMENT : "tracks recent (max 10)"

    APP_GLOBAL_STORE {
        string scope PK "app-local SharedPreferences"
    }

    READER_SETTINGS {
        bool isDarkMode
        string languageCode
        int inactivityMinutes
        int autoScrollSeconds
    }

    PDF_DOCUMENT {
        string fileName PK "logical key"
        int lastPage
        int totalPages
        datetime openedAt
    }

    BOOKMARK {
        string fileName FK
        int pageNumber
    }

    STUDY_NOTE {
        string id PK
        string fileName FK
        string selectedText
        string noteText
        int page
        datetime createdAt
    }

    TEXT_HIGHLIGHT {
        string id PK
        string fileName FK
        string selectedText
        string colorName
        int colorValue
        int page
        datetime createdAt
    }

    VOCABULARY_WORD {
        string term PK "global, deduplicated"
    }

    PDF_DOCUMENT ||--o{ BOOKMARK : "has"
    PDF_DOCUMENT ||--o{ STUDY_NOTE : "contains"
    PDF_DOCUMENT ||--o{ TEXT_HIGHLIGHT : "contains"
```

---

## 6. Activity Diagram (Study & Report Export Workflow)

```mermaid
flowchart TD
    Start([Launch App]) --> Init[Load Settings, Vocabulary & History]
    Init --> Choice{PDF Source?}
    Choice -->|System Picker| Pick[FilePicker selects PDF]
    Choice -->|Demo Mode| Sample[Generate 3-Page Sample PDF]
    Pick --> Load[Restore Last Page, Bookmarks, Notes & Highlights]
    Sample --> Load
    Load --> Read[Read PDF / Track Time & Tokens]
    Read --> Action{User Action?}
    Action -->|Select Text| Sheet[Open Selection Action Sheet]
    Sheet --> Sub{Action Type}
    Sub -->|Highlight / Note / Vocab| Save[Update Controller & Persist JSON]
    Sub -->|Translate / Search / TDK / AI| Launch[Validate URL & Open WebView/Browser]
    Action -->|Toggle Speed Read| RSVP[Extract Text & Run WPM Reader]
    Action -->|Open Workspace| Export[Review Items & Copy TXT / Safe CSV / MD]
    Save --> Read
    Launch --> Read
    RSVP --> Read
    Export --> End([Study Session Saved])
```

---

## 7. Data Flow Diagrams (DFD — Reference Slides p. 23, 26–27)

### 7.1 DFD Level 0 (Context Diagram)

```mermaid
flowchart LR
    User(["Student / User"])
    Device(["Device Hardware<br/>(Storage, Accelerometer, Vibrator)"])
    Web(["External Web Services<br/>(Translate, Google, TDK, ChatGPT, Gemini)"])
    Sys(["Study PDF Reader<br/>System (0)"])

    User -->|"PDF choice, selections, notes, settings"| Sys
    Sys -->|"Rendered PDF, RSVP words, stats, reports"| User
    Device -->|"PDF bytes, motion events"| Sys
    Sys -->|"JSON persistence, haptic/wakelock"| Device
    Sys -->|"Bounded HTTPS lookup/prompt URL"| Web
    Web -->|"Web page view"| User
```

### 7.2 DFD Level 1

```mermaid
flowchart TD
    User(["Student"])
    Store[("D1: Local Storage<br/>(SharedPreferences)")]
    Ext(["External Web/AI"])

    P1["1.0 Load & Parse PDF"]
    P2["2.0 Manage Annotations<br/>& Bookmarks"]
    P3["3.0 Track Session Metrics<br/>& Inactivity Alerts"]
    P4["4.0 Build Safe Lookup<br/>& AI URLs"]
    P5["5.0 Generate Export<br/>Reports (TXT/CSV/MD)"]

    User -->|"File / Demo request"| P1
    P1 -->|"Read lastPage & items"| Store
    P1 -->|"Document bytes & text"| P3
    User -->|"Highlight / Note / Vocab / Bookmark"| P2
    P2 <-->|"JSON Read/Write"| Store
    User -->|"Pointer / Motion"| P3
    P3 -->|"Time, tokens, overlays"| User
    User -->|"Selected passage"| P4
    P4 -->|"Validated HTTPS URL"| Ext
    Store -->|"Stored study artifacts"| P5
    P5 -->|"Clipboard TXT / Safe CSV / MD"| User
```

---

## 8. System Hierarchy & Environment Diagram (Reference Slides p. 172–173)

```mermaid
flowchart TD
    subgraph Env["Operational Environment (Network, OS, Human Operator)"]
        subgraph Host["User Device (Android / iOS / Desktop / Browser)"]
            OS["OS Services (FilePicker, Clipboard, Share, WebView, Sensors)"]
            subgraph App["Study PDF Reader Application"]
                Pres["Presentation Layer (UI & Overlays)"]
                AppL["Application Layer (ReaderController)"]
                Dom["Domain Layer (Models, Exporter, PromptBuilder)"]
                Data["Data Layer (Repos & Platform Adapters)"]
            end
        end
        Cloud["External Web Services (Translate, Google, TDK, ChatGPT, Gemini, pdf.js CDN)"]
    end
    Pres --> AppL
    AppL --> Dom
    AppL --> Data
    Data --> OS
    Data --> Cloud
```
