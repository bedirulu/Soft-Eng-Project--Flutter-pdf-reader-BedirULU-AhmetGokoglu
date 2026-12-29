# Professional Ethics, IP Rights & System Engineering Analysis
## Study PDF Reader (`Flutter_Exams`)

**Standard Alignment:** Course Reference Slides (*Professional & Ethical Responsibility, ACM/IEEE Code of Ethics, System Engineering, Emergent Properties, Reliability Engineering*)  
**Version:** `1.1.0+1`

---

## 1. Issues of Professional Responsibility (Slides p. 154–156)

| Issue | Project Relevance & Compliance |
| :--- | :--- |
| **Confidentiality** | All PDFs, notes, highlights, and vocabulary remain local to the user's device; no telemetry, analytics, or hidden background upload occurs. Users are transparently informed (`NFR-07`) that `SharedPreferences` is plaintext and external AI prompts (`ChatGPT`/`Gemini`) only transmit text upon explicit user click. |
| **Competence** | Features outside the team's current verification scope (e.g., encrypted enterprise DRM, HIPAA/KVKK backend sync, real-device `MT-01..07` checks) are explicitly marked as `deferred` or `not run` rather than misrepresented as verified. |
| **Intellectual Property Rights** | Original project code is released under the [MIT License](../LICENSE). Third-party dependencies (`syncfusion_flutter_pdfviewer`, `syncfusion_flutter_pdf`) remain governed by Syncfusion's Community or Commercial License; users must not share copyrighted PDFs via the OS Share / AI prompt buttons without permission. |
| **Computer Misuse** | Input validation (`http`/`https` scheme whitelist, query length cap, translate lang regex) and CSV formula neutralization (`=`, `+`, `-`, `@`, `\t`, `\r`) prevent the reader from acting as a relay for injection or spreadsheet-macro attacks. |

---

## 2. ACM/IEEE Code of Ethics — 8 Principles Mapping (Slides p. 157–161)

| # | Principle | How This Project Upholds It |
| :---: | :--- | :--- |
| **1** | **PUBLIC** | Local-first privacy, non-deceptive security disclosures, accessible multi-language UI (`tr`/`en`/`es`), and protection against malicious redirects and CSV macros. |
| **2** | **CLIENT AND EMPLOYER** | Honest reporting of test status (`30` automated passed, `7` manual `not run`) and known platform requirements (Windows Developer Mode). |
| **3** | **PRODUCT** | Refactored 2,065-line prototype into 4 testable layers, fixed functional defects (`SPR-01..11`), and achieved `0` `dart analyze` issues. |
| **4** | **JUDGMENT** | Reported `Strategy Pattern` inaccuracy, plaintext storage caveat, and RTM mismatches candidly during audit rather than hiding flaws. |
| **5** | **MANAGEMENT** | Realistic WBS, PERT critical path, Gantt schedule, quantitative `RE = p × E` risk tracking, and avoiding scope creep (*Boehm's impossible region*). |
| **6** | **PROFESSION** | Clean documentation (`docs/01..06`), adherence to IEEE 830 / 1016 / 1012-1998 frameworks, reproducible automated tests. |
| **7** | **COLLEAGUES** | Democratic/egoless Git ownership recognizing contributions from both `bedirulu` and `Ahmet Gökoğlu`, modular code easy for teammates to extend. |
| **8** | **SELF** | Continuous learning demonstrated by migrating from a single-file script to layered architecture, secure coding, and automated testing. |

### Ethical Dilemmas Considered (Slide p. 162)
- **Shipping untested features vs honest disclosure:** Unverified hardware/device flows (`MT-01..07`) are labeled `not run` instead of claiming full cross-device certification.
- **Sending copyrighted/sensitive passages to external AI:** Prompts are triggered strictly by explicit user action (never automatically) so users retain consent and IP control.

---

## 3. System Engineering & Environment (Slides p. 163–173)

A **system** is a purposeful collection of interrelated hardware, software, and human components operating inside an environment:
- **Hardware:** Mobile/desktop CPU, memory, screen, storage, accelerometer sensor, vibration motor.
- **Software:** Flutter runtime, OS services (`FilePicker`, `Share`, `WebView`, `Clipboard`), `Study PDF Reader` 4 layers, external web apps (`Translate`, `Google`, `TDK`, `ChatGPT`, `Gemini`, `pdf.js` CDN).
- **People:** University student/researcher (operator) and course evaluator/peer reviewer.
- **Environment Constraints:** Network availability affects external lookups and Web `pdf.js`; OS permissions affect file access, vibration, and Windows symlinks.

*(See [docs/03_UML_DIAGRAMS.md](03_UML_DIAGRAMS.md#L332-L353) §8 for the full System Hierarchy & Environment diagram.)*

---

## 4. Emergent Properties (Slides p. 167–169)

Properties observable only after integrating all subsystems:

| Type | Emergent Property | How It Emerges & Is Assessed |
| :--- | :--- | :--- |
| **Functional** | Active Study Workflow | Emerges when PDF viewer, selection sheet, storage repo, AI prompt builder, and report exporter work together (`TC-18`, `TC-27`). |
| **Non-Functional** | **Reliability** | Depends on interaction between `SharedPrefs` fault recovery, plugin `try/catch` guards, timers, and `dispose()` cleanup. |
| **Non-Functional** | **Usability** | Depends on responsive AppBar (`<640px` menu), `900ms` selection delay, theme contrast, i18n clarity, and human operator habits. |
| **Non-Functional** | **Security** | Emerges from combining `AiPromptBuilder` truncation/validation + `InAppWebScreen` `NavigationDelegate` + `Formatters.escapeSafeCsvField`. |
| **Non-Functional** | **Performance** | Depends on PDF byte caching (`ObjectKey`), bounded prompt size, and stopping timers when no PDF is loaded. |

---

## 5. System Reliability Engineering (Slide p. 171)

| Reliability Dimension | Failure Mode Example | Mitigation |
| :--- | :--- | :--- |
| **Hardware Reliability** | Missing accelerometer, broken vibration motor, desktop without mobile sensors | `PlatformDeviceFeedbackService` checks platform + catches exceptions; UI stays usable without hardware alerts. |
| **Software Reliability** | Corrupt JSON in `SharedPreferences`, disallowed URL scheme, rapid page scroll crash | `try/catch` JSON fallback (`TC-24`), scheme whitelist (`TC-14`), clamped bounds (`TC-10`, `TC-22`), `30` regression tests. *(Software does not wear out, but logic faults can propagate across layers.)* |
| **Operator Reliability** | User enters empty note, selects huge text, imports CSV into Excel, leaves PDF open | Blank-note rejection (`TC-22`), `1,500`-char cap (`TC-14`), CSV formula neutralization (`TC-16`), `15 min` wakelock auto-off + idle alerts. |
