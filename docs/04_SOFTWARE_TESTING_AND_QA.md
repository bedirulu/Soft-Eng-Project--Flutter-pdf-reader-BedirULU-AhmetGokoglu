# Software Testing & Quality Assurance Report
## Study PDF Reader (`Flutter_Exams`)

**Standard Alignment:** IEEE Std 829 & Ian Sommerville *Software Engineering* (Ch. 8: Software Testing)

---

## 1. Testing Strategy (Test Pyramid)
To achieve fast, deterministic regression coverage without requiring physical Android hardware during CI or classroom verification:

```text
          /  Widget Integration Tests (5 tests)  \
         /   UI flows, i18n, theme, workspace,    \
        /    reading mode, RSVP speed reader       \
       /--------------------------------------------\
      /   Controller & Repository Tests (8 tests)    \
     /    ReaderController, SharedPrefs JSON &       \
    /     malformed-data recovery, PDF text extract   \
   /--------------------------------------------------\
  /     Domain & Pure Utility Unit Tests (10 tests)    \
 /  Formatters, RFC-4180 CSV, Models, Localization      \
/--------------------------------------------------------\
```

---

## 2. Executed Verification Summary

| Check | Command | Observed Result |
| :--- | :--- | :--- |
| **Static Analysis & Lints** | `dart analyze` (`package:flutter_lints/flutter.yaml`) | **0 issues found** (down from 13 issues in `v1.0`) |
| **Automated Test Suite** | `flutter test --no-pub --reporter expanded` | **23 / 23 tests passed** (`0` failed, `0` skipped) |
| **Production Web Build** | `flutter build web --no-pub` | **Succeeded** (`Built build\web`, Wasm dry run succeeded) |

*(Note: Native Windows desktop plugin builds require Windows Developer Mode enabled for symlinks via `ms-settings:developers`; Web builds and headless widget/unit tests execute cleanly without it.)*

---

## 3. Automated Test Case Matrix (`23 / 23` Passing)

### 3.1 Unit Tests — `test/unit/formatters_and_models_test.dart` (10 Tests)
| Test ID | Test Description | Linked Req | Status |
| :--- | :--- | :--- | :--- |
| **TC-01** | `Formatters.formatDuration` handles negative, zero, and multi-minute inputs | FR-15 | Passed |
| **TC-02** | `Formatters.calculateReadingProgress` handles 0/1/N pages and clamps `[0, 1]` | FR-15 | Passed |
| **TC-03** | `Formatters.buildWormBookTrack` places `🐛` and `📚` markers accurately | FR-15 | Passed |
| **TC-04** | `Formatters.escapeCsvField` applies RFC 4180 quoting for commas, quotes, newlines | FR-17, NFR-06 | Passed |
| **TC-05** | `StudyNote` JSON serialization/deserialization round-trip equality | FR-08 | Passed |
| **TC-06** | `TextHighlight` JSON serialization/deserialization round-trip equality | FR-07 | Passed |
| **TC-07** | `RecentFile` JSON serialization/deserialization round-trip equality | FR-01 | Passed |
| **TC-08** | `ReaderSettings` clamps slider bounds (`1..10`, `5..25`) and rejects invalid locales | FR-18 | Passed |
| **TC-09** | `ReadingStats.tickOneSecond` awards 1 Silver/sec and 1 Gold/60s | FR-15 | Passed |
| **TC-10** | `AppLocalizations` resolves `tr`/`en`/`es` strings and parameter tokens | FR-18 | Passed |

### 3.2 Service, Controller & Repository Tests — `test/unit/services_and_controller_test.dart` (8 Tests)
| Test ID | Test Description | Linked Req | Status |
| :--- | :--- | :--- | :--- |
| **TC-11** | `AiPromptBuilder` generates localized prompts and target URIs (ChatGPT/Gemini/TDK) | FR-10 | Passed |
| **TC-12** | `ReportExporter` produces valid TXT, RFC-4180 CSV, and Markdown reports | FR-17, NFR-06 | Passed |
| **TC-13** | `DefaultPdfDocumentService` generates 3-page sample PDF and extracts text | FR-02, FR-12 | Passed |
| **TC-14** | `ReaderController` loads sample PDF, toggles reading mode, and restores saved artifacts | FR-03, FR-05, FR-07, FR-08, FR-13 | Passed |
| **TC-15** | `ReaderController` detects rapid scroll flash (`<450ms`), advances idle emoji + vibration, clears effects | FR-16 | Passed |
| **TC-16** | `ReaderController.tickReadingSecond` increments time/tokens only while PDF loaded | FR-15 | Passed |
| **TC-17** | `SharedPrefsStorageRepository` round-trips settings, pages, bookmarks, notes, highlights, vocab, history | FR-03..FR-09, FR-18 | Passed |
| **TC-18** | `SharedPrefsStorageRepository` recovers safely from corrupt JSON values | NFR-03 | Passed |

### 3.3 Widget Integration Tests — `test/widget_test.dart` (5 Tests)
| Test ID | Test Description | Linked Req | Status |
| :--- | :--- | :--- | :--- |
| **TC-19** | Empty home screen renders localized title, picker icon, and Demo PDF button | FR-01, FR-02 | Passed |
| **TC-20** | Settings sheet switches `Türkçe` -> `English` and toggles Dark Theme live | FR-18 | Passed |
| **TC-21** | Loading Sample PDF activates Bookmark, Reading Mode enter/exit FAB, and Study Workspace exports/Highlights | FR-02, FR-05, FR-07, FR-13, FR-17 | Passed |
| **TC-22** | Settings opens About & Feedback dialog with version and GitHub link button | FR-18 | Passed |
| **TC-23** | `SpeedReaderScreen` renders word counter, active token card, and Play/Pause state transitions | FR-12 | Passed |

---

## 4. Defect Resolution Log (Before vs. After Refactoring)

| Defect ID | Severity | Defect Observed in `v1.0` | Resolution Applied in `v1.1.0` |
| :--- | :--- | :--- | :--- |
| **DEF-01** | High | `_okumaModu` (Reading Mode) had an exit FAB when active, but no UI control to enter Reading Mode. | Added `Icons.fullscreen` action in `ReaderHomeScreen` toolbar & compact overflow menu; verified in `TC-14` & `TC-21`. |
| **DEF-02** | High | Bookmarks, notes, highlights, vocabulary, history, theme, and settings were lost on app restart (only last page persisted). | Persisted all user artifacts and preferences in `SharedPrefsStorageRepository`; verified in `TC-14` & `TC-17`. |
| **DEF-03** | Medium | CSV export replaced `,` with spaces instead of quoting, corrupting strings with quotes or newlines. | Implemented RFC-4180 `Formatters.escapeCsvField`; verified in `TC-04` & `TC-12`. |
| **DEF-04** | Medium | Highlights (`_isaretler`) were captured in memory but omitted from the Workspace sheet UI. | Added live Highlights section with color badge, page jump, and delete action in `StudyWorkspaceSheet`; verified in `TC-21`. |
| **DEF-05** | High | `UygulamaIciWebSayfasi` (`webview_flutter`) and sensor/vibration calls risked `UnimplementedError` on Windows/Web/tests. | Wrapped external links and device hardware behind `ExternalLinkService` and `DeviceFeedbackService` adapters. |
| **DEF-06** | Medium | `_pasifEfektleriTemizle()` was an empty stub method; `AppBar` could overflow on narrow phones. | Implemented `ReaderController.clearPassiveEffects()` and added `<640px` responsive overflow menu. |
| **DEF-07** | Low | `_t()` localized only 6 strings; Feedback button showed a stub snackbar. | Expanded `AppLocalizations` (`tr`/`en`/`es`) across all UI views and implemented About & Feedback dialog (`TC-22`). |
| **DEF-08** | Low | `dart analyze` reported 13 lint/deprecation warnings (`avoid_print` in root files, `withOpacity`, `accelerometerEvents`, `DropdownButtonFormField.value`). | Removed obsolete root prototype `.dart` files and migrated all deprecated APIs (`0` analyzer issues). |
