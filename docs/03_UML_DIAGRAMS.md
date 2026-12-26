# UML Diagrams & Behavioral Models
## Study PDF Reader (`Flutter_Exams`)

All diagrams below accurately model the refactored production codebase in `lib/`.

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
        +toggleBookmark(page) Future~void~
        +addNote(selectedText, noteText) Future~void~
        +addHighlight(selectedText, colorName, colorValue) Future~void~
        +addVocabularyWord(word) Future~void~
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
        +openUri(context, uri) Future~void~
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

    class ReportExporter {
        <<service>>
        +export(format, ...) String
    }

    class AiPromptBuilder {
        <<service>>
        +buildPrompt(text, action, languageCode) String
        +buildAiUri(prompt, provider) Uri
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
    ReaderController ..> ReportExporter : delegates export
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
        Note over Ext: Embedded WebView on Mobile;<br/>External Browser on Windows/Web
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

## 4. State Machine Diagram (Reading Session Lifecycle)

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

```mermaid
erDiagram
    READER_SETTINGS {
        bool isDarkMode
        string languageCode
        int inactivityMinutes
        int autoScrollSeconds
    }

    PDF_DOCUMENT {
        string fileName PK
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
        string term PK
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
    Sub -->|Translate / Search / TDK / AI| Launch[Open WebView or Browser]
    Action -->|Toggle Speed Read| RSVP[Extract Text & Run WPM Reader]
    Action -->|Open Workspace| Export[Review Items & Copy TXT / CSV / MD]
    Save --> Read
    Launch --> Read
    RSVP --> Read
    Export --> End([Study Session Saved])
```
