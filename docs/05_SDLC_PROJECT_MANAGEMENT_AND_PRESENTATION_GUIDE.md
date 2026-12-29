# Software Process, Project Management & Presentation Guide
## Study PDF Reader (`Flutter_Exams`)

**Standard Alignment:** Course Reference Slides (*SDLC 8 Phases, Traditional vs Agile/XP/Scrum, SDLC vs ADDIE, Team Organization, Project Taxonomy, WBS, PERT, Gantt, Quantitative Risk Exposure*)  
**Version:** `1.1.0+1`

---

## 1. Software Development Life Cycle (SDLC) — Phases & Model Choice

### 1.1 Mapping to the 8 Classic SDLC Phases (Slides p. 43–51)
| Classic Phase | Project Artifact / Activity | Alternative 5-Stage Mapping (p. 52) |
| :--- | :--- | :--- |
| **1. Problem Definition** | Passive PDF reading gap, personas, `FR-01..18` / `NFR-01..08` (`docs/01`) | Planning / Analysis |
| **2. Program Design** | 4-Layer Architecture, Data Dictionary, DFD, UML, PSPEC/CSPEC, Wireframes (`docs/02`, `docs/03`) | Design |
| **3. Coding** | Modular Dart/Flutter implementation across `lib/` (3 iterations) | Verify |
| **4. Debugging** | Resolving dead `_okumaModu`, desktop plugin exceptions, lint deprecations (`SPR-01..11`) | Maintenance / Verify |
| **5. Testing** | IEEE 1012-1998 plan, 30 automated unit/service/ALAC/widget tests + 7 manual checks (`docs/04`) | Verify |
| **6. Documentation** | `README.md`, `LICENSE`, `docs/01..06`, archived v1.0 Turkish notes | Ongoing |
| **7. Maintenance** | `SharedPreferences` corruption recovery, version sync, security hardening (`SPR-09..11`) | Maintenance |
| **8. Extension & Redesign** | Re-engineering monolith → 4 layers; future roadmap (§6 below) | Maintenance |

### 1.2 Git Evolution (Iterative & Incremental Agile Execution)
| Iteration | Phase | Milestones Achieved |
| :--- | :--- | :--- |
| **Iteration 1: Exploratory Prototype** | Feasibility & UI Spike | Initial `MaterialApp`, `AppBar`, `SfPdfViewer` experiments (`exams.dart`, `mypdfviewernotes.dart`). |
| **Iteration 2: Feature Expansion** | Monolithic MVP | Selection sheet, Google/TDK, ChatGPT/Gemini, RSVP reader, inactivity emoji + vibration, wakelock, notes, highlights, bookmarks, TXT/CSV export inside `lib/main.dart`. |
| **Iteration 3: Re-engineering & Hardening** | Quality & Reference Upgrade | 4-layer refactoring, security hardening (WebView scheme guard, CSV formula safety, input bounds), `30` automated tests, IEEE 1012-1998 QA report, `docs/01..06`, `LICENSE`. |

### 1.3 SDLC Model Comparison & Rationale (Slides p. 58–85)
| Model | Fit for This Project | Reason |
| :--- | :--- | :--- |
| **Waterfall** | Low | Requirements evolved heavily between Iterations 1–3; rigid phase gates slow down UI prototyping. |
| **Prototyping** | Partial (Iteration 1) | Used early to validate PDF rendering and selection UI feasibility. |
| **Iterative & Incremental / Agile (XP/Scrum-inspired)** | **Selected** | Small 2-person student team, evolving UI/feature ideas, concurrent coding + automated testing (`flutter test`), rapid working increments. |
| **SDLC vs ADDIE (Slide p. 63)** | SDLC chosen | Although the app targets education, it is a multi-platform software system requiring feasibility, architecture, security, and testing rather than pure linear instructional content design (ADDIE). |

---

## 2. Taxonomy of Software Projects (Slides p. 143–147)

| Characteristic | Level | Project Justification |
| :--- | :--- | :--- |
| **Product Certainty** (clear, stable requirements) | **High** | Core PDF reading, bookmarking, noting, RSVP, and export requirements are well defined (`FR-01..18`). |
| **Process Certainty** (predictable, measurable process) | **Low** | Student academic schedule with evolving tooling/platform constraints (Windows Developer Mode, CDN `pdf.js`). |
| **Resource Certainty** (qualified dedicated staff) | **Low** | Part-time 2-person student team learning/applying Flutter plugins and SE standards concurrently. |

- **Classification:** **Design Problem** (Slide p. 146) — best managed via an **iterative & incremental process** with **standardized work outputs** (UML/DFD diagrams, Data Dictionary, automated unit/widget tests) and historical-data estimation rather than rigid waterfall contracts.

---

## 3. Team & Organizational Structure (Slides p. 86–95, 134–141)

- **Format:** **Project Format** (not Functional Format). Per slides p. 94–95, functional formats are unsuitable for small organizations/teams handling 1–2 projects because specialists cannot be dedicated solely to testing, maintenance, or coding.
- **Team Structure:** **Democratic / Open Structured Team** (egoless shared ownership of code & docs in Git) with **job rotation** across analyst, designer, coder, and tester roles:
  - `bedirulu`: Architecture, refactoring, security hardening, test suite, SE documentation, GitHub release.
  - `Ahmet Gökoğlu`: Core feature expansion (Iteration 2), UI enhancements, peer review.
- **Scrum Mapping (adapted for 2 members):** Instructor acts as external stakeholder/reviewer; team rotates Product Owner backlog prioritization and Scrum Master impediment tracking.
- **Project Management Theories Applied (Slide p. 135):**
  - *Brooks' Law:* Adding last-minute contributors before course submission increases communication overhead more than velocity; scope was kept focused and modular instead.
  - *Boehm's "Impossible Region":* Features requiring heavy backend infrastructure (cloud auth, sync servers) were intentionally kept out of scope to avoid schedule collapse.

---

## 4. Planning Techniques: WBS, PERT & Gantt (Slides p. 150–152)

### 4.1 Work Breakdown Structure (WBS — decomposes scope; no duration/precedence)
```text
Study PDF Reader (v1.1.0+1)
├── 1. Requirements & Analysis
│   ├── 1.1 Personas, App Type & SRS (FR/NFR)
│   ├── 1.2 Data Dictionary & RTM
│   └── 1.3 Security & Ethics Assessment
├── 2. System & Software Design
│   ├── 2.1 4-Layer Architecture & DIP Interfaces
│   ├── 2.2 UML, DFD (L0/L1) & System Hierarchy
│   └── 2.3 PSPEC / CSPEC & Wireframes
├── 3. Implementation & Hardening
│   ├── 3.1 Core Utilities, CSV Safety & TR/EN/ES i18n
│   ├── 3.2 Domain Models & Bounded Prompt/Export Services
│   ├── 3.3 Persistence Repository & Platform Adapters
│   └── 3.4 Modular Screens, WebView Guard & Sample PDF
└── 4. Verification, QA & Release
    ├── 4.1 Static Analysis (0 issues)
    ├── 4.2 Automated Tests (30 tests) & IEEE 1012-1998 Plan
    └── 4.3 Web Build, Demo Readiness & GitHub Push
```

### 4.2 PERT Chart (shows duration in days & precedence relations; Slide p. 151)
```mermaid
flowchart LR
    T1["T1: Requirements & SRS<br/>(2d)"] --> T2["T2: Architecture, UML & DFD<br/>(2d)"]
    T1 --> T3["T3: Test Plan (IEEE 1012)<br/>(1d)"]
    T2 --> T4["T4: Core, Domain & Data<br/>(3d)"]
    T2 --> T5["T5: UI Screens & Overlays<br/>(3d)"]
    T4 --> T6["T6: Security Hardening<br/>(1d)"]
    T5 --> T6
    T3 --> T7["T7: Automated Tests (30)<br/>(2d)"]
    T6 --> T7
    T7 --> T8["T8: Web Build, Docs & Demo<br/>(1d)"]
```
*(Critical path: `T1 (2) → T2 (2) → T4/T5 (3) → T6 (1) → T7 (2) → T8 (1)` = **`11` working days**.)*

### 4.3 Gantt Chart (schedule timeline & parallel work; Slide p. 152)
```mermaid
gantt
    title Study PDF Reader Refactoring & QA Schedule
    dateFormat  YYYY-MM-DD
    axisFormat  %d %b
    section Analysis
    T1 Requirements & SRS       :a1, 2026-12-15, 2d
    section Design & Planning
    T2 Architecture, UML & DFD  :d1, after a1, 2d
    T3 IEEE 1012 Test Plan      :d2, after a1, 1d
    section Implementation
    T4 Core, Domain & Data      :i1, after d1, 3d
    T5 UI Screens & Overlays    :i2, after d1, 3d
    T6 Security Hardening       :i3, after i1, 1d
    section QA & Release
    T7 Automated Tests (30)     :q1, after i3, 2d
    T8 Build, Docs & Demo       :q2, after q1, 1d
```

---

## 5. Quantitative Risk Management Matrix (Slides p. 148–149)

Formula: **`Risk Exposure (RE) = p (probability, 0.0–1.0) × E (effect in person-months)`**  
Strategy Taxonomy: **Avoid** | **Transfer** | **Accept (+ contingency plan)**

| Risk ID | Risk Factor | `p` | `E` (PM) | `RE = p × E` | Strategy | Mitigation / Contingency Plan |
| :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| **RSK-01** | `webview_flutter` throws `UnimplementedError` on Windows/Web (bad external component) | 0.9 | 0.25 | **0.225** | **Avoid** | `PlatformExternalLinkService` checks `kIsWeb` and platform, routing safely to `launchUrl`. |
| **RSK-02** | Hardware plugins crash in headless tests / desktop (bad external component) | 0.9 | 0.20 | **0.180** | **Avoid** | `DeviceFeedbackService` adapter + `NoOpDeviceFeedbackService` + `try/catch` guards. |
| **RSK-03** | Notes/highlights lost on restart (wrong functionality) | 0.6 | 0.25 | **0.150** | **Avoid** | Guarded JSON persistence in `SharedPrefsStorageRepository`, tested in `TC-18`, `TC-23`, `TC-24`. |
| **RSK-04** | Untrusted URL navigation / CSV formula injection (security) | 0.4 | 0.30 | **0.120** | **Avoid** | `NavigationDelegate` `http`/`https` whitelist, `neutralizeCsvFormula()`, `1,500`-char bound. |
| **RSK-05** | No PDF file ready during live demo (schedule/usability) | 0.5 | 0.15 | **0.075** | **Transfer** | Built-in `buildSampleStudyPdf()` button creates a 3-page SE study PDF in memory instantly. |
| **RSK-06** | Windows Developer Mode disabled blocks native desktop build (environment) | 0.7 | 0.10 | **0.070** | **Accept** | Contingency: run and demonstrate via Chrome/Edge Web build (`flutter run -d chrome`); document `ms-settings:developers`. |
| **RSK-07** | Plaintext `SharedPreferences` unsuitable for sensitive data (data sensitivity) | 0.3 | 0.20 | **0.060** | **Accept** | Contingency: disclose in `NFR-07` & Ethics doc; backlog encrypted storage migration. |
| **RSK-08** | Small student team availability / schedule pressure (personnel shortfall) | 0.4 | 0.25 | **0.100** | **Transfer** | Prioritize core MVP via WBS; defer cloud sync/multi-user backend. |

---

## 6. Maintenance, Extension & Redesign Roadmap (Slides p. 50–51)
1. **Encrypted Local Storage (`SPR-12`):** Migrate sensitive notes/settings from plaintext `SharedPreferences` to encrypted storage (`flutter_secure_storage` / encrypted SQLite).
2. **Content-Hash Document Keys:** Replace `fileName`-only keys with `SHA-256(bytes)` or path-based IDs to prevent collisions between same-named PDFs.
3. **Polymorphic Strategy Interfaces:** Extract `ExportStrategy` / `PromptStrategy` interfaces if user-defined export formats or custom AI providers are added.
4. **Offline Web `pdf.js` & SRI:** Bundle `pdf.js` assets locally or add Subresource Integrity (`integrity=`) attributes in `web/index.html`.
5. **Load / Stress & Device Testing:** Execute `MT-01..07` on Android/iOS and stress-test 500-page PDFs.

---

## 7. Classroom Live Presentation Script (5–7 Minutes)
1. **Problem & Motivation (30 sec):** Explain why passive PDF reading causes focus loss and fragmented notes.
2. **Architecture, Design & Ethics (1.5 min):** Show 4-layer architecture (`docs/02`), UML/DFD (`docs/03`), RTM (`docs/01`), PERT/Gantt/`p × E` risks (`docs/05`), and ACM/IEEE Ethics & IP notice (`docs/06`).
3. **Live Demo (2.5 min):** Open Chrome app → click **"Örnek Çalışma PDF’i Aç (Demo)"** → Bookmark → Reading Mode → Select `"Observer Pattern"` → Highlight/Note/Vocab/AI → Study Workspace (`TXT`/`CSV`/`MD` export) → Speed Reader (`100–700 WPM`) → Settings (`TR ↔ EN`, Dark Theme).
4. **QA & Verification Proof (1 min):** Run `dart analyze` (`0` issues) and `flutter test` (`30 / 30` passed) live.
