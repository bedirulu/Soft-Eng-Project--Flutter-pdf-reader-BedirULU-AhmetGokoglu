# Software Testing & Validation Report
## Study PDF Reader (`Flutter_Exams`)

**Standard Alignment:** **IEEE Std 1012-1998 Validation Test Plan** (course reference slides p. 132–133) & IEEE Std 829 test documentation  
**Version:** `1.1.0+1`

---

## Part A — Validation Test Plan (IEEE Std 1012-1998)

### 1. Overview
- **1a. Organization:** Small agile student team (`bedirulu` — Developer/Architect; `Ahmet Gökoğlu` — Feature Contributor/Peer Reviewer). Per the good testing practice *"it is impossible to test your own program"* (slide p. 101), automated regression tests run independently inside CI/local Flutter runner, and final **Acceptance Testing** is performed by the course instructor/peer reviewer acting as the end customer.
- **1b. Tasks & Schedules:** Aligned with Iterations 1–3 and the PERT/Gantt schedule in [docs/05_SDLC_PROJECT_MANAGEMENT_AND_PRESENTATION_GUIDE.md](05_SDLC_PROJECT_MANAGEMENT_AND_PRESENTATION_GUIDE.md).
- **1c. Responsibilities:**
  - *Unit & Service Tests:* Automated verification of pure domain rules, CSV security, URL guards, controller logic, and persistence.
  - *Widget Integration Tests:* Automated verification of core UI flows without hardware channels.
  - *Manual / Platform Tests (`MT-01..07`):* Real-device checks by peer reviewer / instructor.
- **1d. Tools, Techniques & Methods:** `dart analyze` (`flutter_lints`), `flutter_test` (headless Dart/Widget runner), `flutter build web`, **White-box / glass-box** path & boundary tests, **Black-box** functional tests, **ALAC (*Act-Like-A-Customer*)** negative scenarios, and **Top-down / Bottom-up** integration testing using test doubles (`InMemoryStorageRepository`, `NoOpDeviceFeedbackService`).

### 2. Processes (IEEE 1012-1998 §2)
- **2a. Management:** Track test counts, pass/fail/`not run` status, cumulative test time, and SPR lifecycle.
- **2b. Acquisition:** Verify third-party packages (`syncfusion_flutter_pdf*`, `file_picker`, `webview_flutter`, `shared_preferences`, `sensors_plus`, `vibration`, `wakelock_plus`) operate safely behind adapters.
- **2c. Supply:** Validate deliverable package builds cleanly (`flutter build web`) and contains docs `01..06` + `LICENSE`.
- **2d. Development:** Run `dart analyze` and regression subset after every module edit (concurrently with coding — Agile iteration principle).
- **2e. Operation:** Verify graceful degradation on Desktop/Web (missing mobile sensors/WebView) and malformed local storage recovery.
- **2f. Maintenance:** Run full regression bucket (`TC-01..30`) before releases; use module complexity (e.g., `ReaderController`) to prioritize regression checks.

### 3. Reporting Requirements
All failed checks generate a **Software Problem Report (SPR)** tracked in Part D with status (`open`, `fixed`, `verified`, `deferred`, `not a bug`), changed module(s), baseline change assessment, and find-fix cycle time.

### 4. Administrative Requirements
Re-verification requires clean `git status`, pinned `pubspec.lock`, and identical `AppConstants.appVersion` / `pubspec.yaml` version (`1.1.0+1`).

### 5. Documentation Requirements
Deliverables maintained in `docs/`: Test Plan (Part A), Test Procedure with clean scripts & expected results (Part B), Test Execution Report (Part C), and SPR Log (Part D).

### 6. Resource Requirements
Flutter `3.41.2` / Dart `3.11.0`, Chrome/Edge browser (Web target), optional Android/iOS physical device for `MT-01..07`, Windows Developer Mode (`ms-settings:developers`) only if compiling native Windows desktop target.

### 7. Completion Criteria
- `dart analyze`: **0 errors, 0 warnings, 0 infos**.
- Automated suite (`TC-01..30`): **100% passed (`0 failed`)**.
- Production build (`flutter build web`): **Exit code 0**.
- Zero `open` High-severity SPRs.

### Test Estimation & Cost Context (Reference Slides p. 18, 128–130)
*(Course FAQ notes ~60% development / ~40% testing cost on average projects.)*

| Question | Estimate | Rationale |
| :--- | :--- | :--- |
| **How many tests are needed?** | `30` automated + `7` manual (`MT-01..07`) | Covers every testable `FR-01..18`, `NFR-03/06/07`, plus ALAC negative cases. |
| **Time to develop tests?** | ~`6–8` person-hours | Many small focused unit tests (`24`) + `6` widget tests instead of a few fragile mega-tests (slide p. 130). |
| **Time to execute tests?** | ~`10–25 s` automated; ~`15 min` manual | Automated tests require zero human intervention and run across iterations; hardware/UI checks remain manual. |
| **Regression Bucket vs Subset** | Full bucket: `TC-01..30`; Smoke subset: `TC-05, TC-14, TC-16, TC-18, TC-27` | Subset runs after small edits; full bucket runs before commits/releases (slide p. 117). |

### Integration Testing Strategy (Top-Down & Bottom-Up — Slides p. 106–113)
- **Bottom-Up (Data/Core → Controller):** Pure formatters/models (`TC-01..12`) and `SharedPrefsStorageRepository` (`TC-23..24`) are tested first with mock preferences (`test` runner acting as **driver**), verifying leaf modules before combining upward.
- **Top-Down (UI/Controller → Stubs):** `DevSecOpsReader` and `ReaderController` (`TC-18..22`, `TC-25..28`) run with **stubs/fakes** (`InMemoryStorageRepository`, `NoOpDeviceFeedbackService`), isolating orchestration errors early without hardware dependencies.

### Test Types Coverage Matrix (Slide p. 121)
| Type | Covered By |
| :--- | :--- |
| Functional | `TC-07..13`, `TC-15`, `TC-17`, `TC-18`, `TC-21`, `TC-23`, `TC-25..30` |
| Algorithmic | `TC-01..03`, `TC-11`, `TC-17` |
| Positive | `TC-01..13`, `TC-15`, `TC-17..21`, `TC-23`, `TC-25..30` |
| Negative / Security / ALAC | `TC-05`, `TC-14`, `TC-16`, `TC-22`, `TC-24` |
| Boundary | `TC-01`, `TC-02`, `TC-06`, `TC-10`, `TC-14`, `TC-22` |
| Usability / Localization / Layout | `TC-12`, `TC-26`, `TC-28`, `TC-29`, `TC-30` |
| Startup / Shutdown / Lifecycle | `TC-18` (reload restore), `TC-25`, `dispose()` check (`NFR-08`) |
| Platform | Web build (`flutter build web`); physical Android/iOS (`MT-01..07`: `not run` locally) |
| Load / Stress | `not run` (large 500-page PDF stress test planned for future iteration) |

---

## Part B — Test Procedure (Clean Test Scripts & Expected Results)

*(Note: Automated test scripts in `test/` serve as the clean, reusable, unexecuted procedure copy referenced on slide p. 131.)*

### B.1 Unit Tests — `test/unit/formatters_and_models_test.dart` (`12` Tests)
| Test ID | Method | Linked Req | Test Input / Action | Expected Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-01** | White-box / Boundary | FR-15 | `formatDuration(-5, 0, 9, 65, 3661)` | Returns `'00:00'`, `'00:00'`, `'00:09'`, `'01:05'`, `'61:01'` | Passed |
| **TC-02** | White-box / Boundary | FR-15 | `calculateReadingProgress((1,0),(1,1),(1,5),(3,5),(5,5),(99,5))` | Returns `0.0, 1.0, 0.0, 0.5, 1.0, 1.0` | Passed |
| **TC-03** | White-box | FR-15 | `buildWormBookTrack(1,5, steps:4)` & `(5,5, steps:4)` | Starts with `🐛` and ends with `📚` at page 1; ends with `🐛` at page 5 | Passed |
| **TC-04** | White-box | FR-17, NFR-06 | `escapeCsvField` w/ plain, comma, quotes, newline | RFC-4180 quoting applied (`"say ""hi"""`, etc.) | Passed |
| **TC-05** | Security / Negative | FR-17, NFR-06, NFR-07 | `neutralizeCsvFormula` & `escapeSafeCsvField` on `=`, `+`, `-`, `@`, `\t`, `\r` | Prefixed with `'` and safely quoted; plain text unchanged | Passed |
| **TC-06** | Boundary | FR-10, FR-12, FR-16, FR-18, NFR-07 | Check `AppConstants` bounds | `min < default < max` for WPM/sliders; `maxPromptSourceLength > 100` | Passed |
| **TC-07** | Functional | FR-08 | `StudyNote.fromJson(note.toJson())` | Round-tripped instance equals original | Passed |
| **TC-08** | Functional | FR-07 | `TextHighlight.fromJson(h.toJson())` | Round-tripped instance equals original | Passed |
| **TC-09** | Functional | FR-01 | `RecentFile.fromJson(r.toJson())` | Round-tripped instance equals original | Passed |
| **TC-10** | Boundary / Negative | FR-18 | `ReaderSettings.copyWith(inactivity:99, autoScroll:1, lang:'xx')` | Clamps to `10`, `5`, falls back to `'tr'`, round-trips JSON | Passed |
| **TC-11** | Algorithmic | FR-15 | `ReadingStats.tickOneSecond()` × 60 | `readingSeconds=60`, `silverTokens=60`, `goldTokens=1` | Passed |
| **TC-12** | Functional | FR-18 | `AppLocalizations('tr'\|'en'\|'es').t(...)` | Resolves exact localized labels & substitutes `{current}/{total}` | Passed |

### B.2 Service, Controller & Repository Tests — `test/unit/services_and_controller_test.dart` (`12` Tests)
| Test ID | Method | Linked Req | Test Input / Action | Expected Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-13** | Functional | FR-10 | `AiPromptBuilder.buildPrompt` & `buildAiUri`/`buildTdkUri` | Localized prompt text and hosts `chatgpt.com`, `gemini.google.com`, `sozluk.gov.tr` | Passed |
| **TC-14** | Security / ALAC | FR-10, NFR-07 | Oversized text (`+400`), `javascript:`/`file:`/`data:`, bad lang params | Truncates to `1,500`; blocks disallowed schemes; falls back to `sl=auto`, `tl=tr`; localizes `en`/`es` search | Passed |
| **TC-15** | Functional | FR-17, NFR-06 | `ReportExporter.export` (TXT / CSV / Markdown) | Contains sorted bookmarks, vocab, quoted CSV fields, highlights, Markdown headers | Passed |
| **TC-16** | Security / ALAC | FR-17, NFR-06, NFR-07 | `ReportExporter` CSV w/ `=CMD()`, `+1+1`, `@danger` | Neutralizes all 3 cells with leading `'` | Passed |
| **TC-17** | Bottom-Up / Functional | FR-02, FR-12 | `DefaultPdfDocumentService.buildSampleStudyPdf()` → `extractText()` | Non-empty bytes; extracted text contains `'Observer Pattern'` & `'DevSecOps'` | Passed |
| **TC-18** | Top-Down / Integration | FR-02, FR-03, FR-05, FR-07..09, FR-13 | Open sample PDF, save artifacts, reload fresh controller | Restores page `3`, bookmark `2`, note, highlight, and vocab | Passed |
| **TC-19** | Functional | FR-16 | Rapid page jumps + `startIdleEmoji()` + `advanceIdleEmojiSecond()` × 2 + clear | Flash activates; emoji transitions trigger vibration; `clearPassiveEffects()` resets flags | Passed |
| **TC-20** | Boundary | FR-15 | `tickReadingSecond()` before & after PDF load | Remains `0` without doc; increments to `1` & `1` silver with doc | Passed |
| **TC-21** | Functional | FR-07..09, FR-14 | Add duplicate vocab, delete vocab/note/highlight, toggle/stop auto-scroll | No duplicates; deletes clear lists; `isAutoScrolling` toggles `true → false` | Passed |
| **TC-22** | ALAC Negative | FR-03, FR-08, FR-09, FR-12, NFR-03 | Do nothing (no doc), whitespace inputs, out-of-range page `999` | Empty text, `null` page for `0` pages, blank note/vocab rejected, `999` clamped to `3` | Passed |
| **TC-23** | Bottom-Up / Integration | FR-03, FR-05, FR-07..09, FR-18 | `SharedPrefsStorageRepository` save & load all 7 collections | Exact equality for settings, page, bookmarks, notes, highlights, vocab, history | Passed |
| **TC-24** | Negative / Fault Injection | NFR-03 | Corrupt JSON strings in `SharedPreferences` | Returns default settings & empty lists without throwing | Passed |

### B.3 Widget Integration Tests — `test/widget_test.dart` (`6` Tests)
| Test ID | Method | Linked Req | Test Input / Action | Expected Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-25** | Black-box | FR-01, FR-02 | Launch `DevSecOpsReader` (empty state) | Displays `'PDF Okuyucu'`, folder icon, and Demo PDF button | Passed |
| **TC-26** | Black-box | FR-18 | Open Settings → select `English` → toggle Dark Theme | Live switch to `'Settings'`, `'PDF Reader'`, and `ThemeMode.dark` | Passed |
| **TC-27** | Top-Down / Integration | FR-02, FR-05, FR-07, FR-13, FR-17 | Load Demo PDF → Bookmark → Enter/Exit Reading Mode → Open Workspace | Header updates; bookmark fills; FAB enters/exits; Workspace shows TXT/CSV/MD & Highlights | Passed |
| **TC-28** | Black-box | FR-18 | Settings → `Hakkında & Geri Bildirim` | Opens dialog with `v1.1.0` title and `'GitHub Deposunu Aç'` button | Passed |
| **TC-29** | Black-box | FR-12 | Render `SpeedReaderScreen` → tap `Pause` | Shows `'Word 1 / 4'`, `'Software'`, button toggles to `'Play'` | Passed |
| **TC-30** | Black-box | FR-06, FR-07, FR-09, FR-10, FR-11 | Render `SelectionActionSheet` → tap `Translate`, `Highlight`, `Save Word`, Yellow swatch | All 7 actions visible; callbacks fire accurately (`Yellow`, `vocabAdded`, `translateCalled`) | Passed |

### B.4 Manual / Real-Device Verification Procedures (`not run` in headless environment)
| ID | Scenario | Expected Result | Status |
| :--- | :--- | :--- | :--- |
| **MT-01** | Open local `.pdf` via OS file picker (FR-01) | PDF loads bytes, saves history, restores last page | `not run` |
| **MT-02** | In-PDF search dialog Prev/Next/Clear (FR-04) | Highlights matching terms and navigates cleanly | `not run` |
| **MT-03** | Drag-select text inside real PDF (FR-06) | Sheet opens after `900ms`, selection clears | `not run` |
| **MT-04** | Tap ChatGPT/Gemini/Translate/TDK (FR-10) | Opens `InAppWebScreen` on mobile or browser tab on Web/Desktop | `not run` |
| **MT-05** | Tap Share button (FR-11) | OS share sheet shows formatted quote + filename | `not run` |
| **MT-06** | Enable Auto-Scroll on 3-page demo PDF (FR-14) | Advances every N sec and stops on page 3 | `not run` |
| **MT-07** | Physical shake > `14.0` during idle emoji (FR-16) | Vibration fires on idle; shaking dismisses overlay | `not run` |

---

## Part C — Test Execution Report (`v1.1.0+1`)

- **Command 1:** `dart analyze` → **0 issues found**
- **Command 2:** `flutter test --no-pub --reporter expanded` → **30 passed / 0 failed / 0 skipped** *(exact run time recorded on final verification)*
- **Command 3:** `flutter build web --no-pub` → **Succeeded**
- **Manual/Platform Tests (`MT-01..07`):** **7 `not run`** (awaiting user interactive browser/device testing)
- **Cumulative Test Time (Reliability Growth Tracking — Slide p. 125):** `~0.5 h` automated local/iteration execution + pending manual QA session (`target >= 2.0 h` before final course grading).

---

## Part D — Formal Validation & Software Problem Reports (SPR Log)

*(SPR Status Taxonomy per slide p. 122: `open`, `fixed`, `verified`, `deferred`, `not a bug`.)*

| SPR ID | Severity | Defect Summary | Changed Module(s) | Find-Fix Cycle | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **SPR-01** | High | `_okumaModu` had exit FAB but no UI entry trigger | `reader_home_screen.dart`, `reader_controller.dart` | ~15 min | `verified` (`TC-18`, `TC-27`) |
| **SPR-02** | High | Bookmarks, notes, highlights, vocab, history, and settings lost on restart | `shared_prefs_storage_repository.dart`, `reader_controller.dart` | ~45 min | `verified` (`TC-18`, `TC-23`) |
| **SPR-03** | Medium | CSV replaced commas with spaces instead of RFC-4180 quoting | `formatters.dart`, `report_exporter.dart` | ~20 min | `verified` (`TC-04`, `TC-15`) |
| **SPR-04** | Medium | Highlights missing from Study Workspace UI | `study_workspace_sheet.dart` | ~20 min | `verified` (`TC-27`) |
| **SPR-05** | High | `webview_flutter` / hardware plugins lacked desktop/web safety guards | `external_link_service.dart`, `device_feedback_service.dart` | ~30 min | `verified` (Web build + headless tests) |
| **SPR-06** | Medium | `_pasifEfektleriTemizle()` was an empty stub; `AppBar` could overflow on `<640px` | `reader_controller.dart`, `reader_home_screen.dart` | ~20 min | `verified` (`TC-19`) |
| **SPR-07** | Low | `_t()` covered only 6 strings; Feedback button was a stub snackbar | `app_localizations.dart`, `settings_sheet.dart` | ~35 min | `verified` (`TC-12`, `TC-26`, `TC-28`) |
| **SPR-08** | Low | `13` lint/deprecation warnings in root prototype `.dart` files | Deleted `exams.dart`, `mypdfviewernotes.dart`; migrated APIs | ~20 min | `verified` (`dart analyze`: 0) |
| **SPR-09** | Medium | **RTM ID mismatch** (`01_SRS` vs `04_TESTING`), `pubspec.yaml` version `1.0.0+1` vs `1.1.0` | `pubspec.yaml`, `web/index.html`, `docs/01`, `docs/04` | ~15 min | `verified` |
| **SPR-10** | High | `InAppWebScreen` lacked `NavigationDelegate` scheme whitelist & opened stale `widget.url` | `in_app_web_screen.dart`, `external_link_service.dart`, `prompt_builder.dart` | ~20 min | `verified` (`TC-14` + analyze) |
| **SPR-11** | Medium | CSV export lacked formula-injection neutralization (`=`, `+`, `-`, `@`, `\t`, `\r`); prompts lacked length bounds | `formatters.dart`, `report_exporter.dart`, `prompt_builder.dart`, `app_constants.dart` | ~15 min | `verified` (`TC-05`, `TC-06`, `TC-14`, `TC-16`) |
| **SPR-12** | Low | Plaintext `SharedPreferences` storage not encrypted at rest | Future backlog | — | `deferred` (documented in `NFR-07`) |

**Baseline Change Assessment:** Changes in `v1.1.0+1` (`SPR-09..11`) were strictly confined to constants, URL/CSV security helpers, WebView navigation control, version metadata, tests, and documentation — no unintended feature creep introduced.  
**Informal Code Review:** Conducted during refactoring audit against the 176-page SE lecture deck before re-running the full `30`-test bucket.
