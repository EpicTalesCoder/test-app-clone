# Architecture Map (Stage 1) — `migii-all-in-one`

> **Evidence Base**: Static binary inspection of `Migii HSK` (`2.0.7`), `Migii` JLPT (`6.3.1`), `Migii TOEIC®` (`2.0.0`), and `Migii TOPIK` (`1.8.32` `App.framework` Dart AOT), plus `analysis/metadata/{Info-*.plist.xml, macho-headers.txt, api-endpoints.txt, screens-inventory.txt}`.

---

## 1. Unified 4-in-1 Architecture Overview

All 4 Migii apps are developed by **EUP Group (`eupgroup.net` / `migii.net`)** and share an almost identical 5-tab mental model (`Practice`, `Exam`, `Roadmap`, `Theory`, `Settings`) with localized learning workflows, dictionary lookup integration, wrong-answer notebooks, flashcards, and diagnostic entrance tests.

To preserve **1:1 fidelity** of every individual app while unifying them into **one seamless iOS 16.1.1 application** (`MigiiAllInOne`):
1. **Top Course Switcher Bar (`CourseSwitcherBar`)**: Always accessible at the top of the 5 primary tabs, displaying the active track (`JLPT`, `HSK`, `TOEIC`, `TOPIK`), active certification level (`N5–N1`, `HSK 1–6 / HSKK`, `TOEIC L&R / S&W`, `TOPIK I / II / EPS`), and instant 1-tap course switcher sheet (`CourseHubSheet`).
2. **Isolated Per-Course State (`MigiiStore`)**: Selected target level, completed skill counts, exam history, wrong-answer queue, saved notebook items, and active 30/45/60/90-day study roadmaps are partitioned by `ExamCourse` so practicing HSK never pollutes JLPT/TOEIC/TOPIK progress, while the **Unified Progress Dashboard** in Settings aggregates study streaks and 7-day activity across all 4 exams.
3. **Zero External Package Dependencies**: Pure iOS 16.0+ Apple frameworks (`SwiftUI`, `UIKit`, `AVFoundation`, `Charts`, `UserNotifications`, `Combine`) targeting `arm64` and `SWIFT_VERSION: "5.0"` for reliable Xcode 16 GitHub Actions CI builds.

---

## 2. Screen & ViewController / Route Parity Mapping

### Shared 5-Tab Shell (Evidence: `Migii HSK` & `Migii TOEIC` `*TabView`, `Migii JLPT` `TabBarVC`, `Migii TOPIK` `view/router.dart`)

| Tab | Original Symbols Cited | Rebuilt SwiftUI Destination | Core 1:1 Capabilities |
|---|---|---|---|
| **1. Luyện tập / Practice** | `PracticeTabView`, `HomeVC`, `KindPracticeVC`, `PreparePracticeVC`, `PreparePracticeWrongVC`, `PracticeQuestionsVC`, `PracticeResultVC`, `PracticeAnswerVC`, `PartPracticeVC` | `PracticeHomeView` → `PracticeSessionView` → `PracticeResultView` | Skill-grouped practice cards from original JSONs (`dataJsonHSK`, `dataMyTestVN/EN`, `dataMigiiVN/EN`, `practice_sections`), question-count config sheet, listening TTS/audio player, instant answer feedback, structured explanations (`loi-giai.json` + `the.json`), auto-saved wrong-question retry. |
| **2. Thi thử / Exam** | `ExamTabView`, `ExamPrepareVC`, `ExamTestVC`, `ExamSummaryAnswerVC`, `ExamResultVC`, `ExamAnswerDetailVC`, `ExamHskkResultVC`, `exam_pause_dialog` | `ExamHomeView` → `ExamRunnerView` → `ExamResultView` | Official exam format specs, TOPIK exam calendar (`schedule_test_en.json`), full & mini mock exams, countdown timer with pause/resume modal, question grid navigator (`ExamSummaryAnswerVC`), official scaled score + pass/fail breakdown (`Charts`), full answer review. |
| **3. Lộ trình / Roadmap** | `RoadmapTabView`, `RoadmapEntranceVC`, `RoadmapEvaluateVC`, `R1GoalVC`, `R1StartVC`, `R1TestVC`, `R1ResultVC`, `R1PlanVC`, `model/roadmap/*` | `RoadmapHomeView` + `DiagnosticTestView` | Target level & 30/45/60/90-day duration picker, Entrance Diagnostic Assessment (using `diagnostic/bank.json` for TOEIC and level-calibrated sets for HSK/JLPT/TOPIK), daily task timeline launching directly into Practice/Theory/Exam tasks. |
| **4. Lý thuyết / Theory** | `TheoryVC`, `GeneralTheoryVC`, `GrammarLessonVC`, `VocabLessonVC`, `FlashCardVC`, `FlashCardHanTuVC`, `DetailWordSearchVC`, `DialogTraTuVC`, `NotebookVocabVC`, `NotebookQuestionsVC` | `TheoryHomeView`, `FlashcardDeckView`, `KanaKanjiView`, `DictionarySheetView`, `NotebookView` | Bundled tips & strategy libraries (`data_tips_*`, `tips_*`, `knowledge_*`, `strategy_*`, 89 TOEIC `the.json` rule cards, TOPIK `topik_info_*` & `dataExpExam`), swipeable Flashcards with audio, JLPT 51 Kana grid + 142 SVG Kanji stroke-order renderer (`json_test.json`) + `ikanji.txt` mnemonics, unified Dictionary + Notebook. |
| **5. Cài đặt / Settings** | `SettingsTabView`, `UserProfileVC`, `setting_font_size_cell`, `setting_language_cell`, `setting_theme_cell`, `user_weekly_process_cell` | `SettingsHomeView`, `AnalyticsDashboardView` | 4-course unified progress summary & 7-day `Charts` bar chart, Dark/Light/System theme, VN/EN language switch, dynamic font scale (`0.9x–1.3x`), listening speed (`0.75x–1.25x`), daily study notification (`UNUserNotificationCenter`), bundled dataset inspector. |

---

## 3. Visual Design System (iPhone XS Max `414×896 pt @3x`)

### Exact Color Palette (Extracted from `Migii TOEIC®` Mach-O & `Migii TOPIK` SVGs)
- **Primary Brand Teal**: `#1C7A6C` (Light) / `#48BCAA` (Dark)
- **Accent Mint / Highlight**: `#72E4D1`, `#DEF3F0` (soft pill fill), `#E4EDEA` / `#E4F1EE` (light card tint)
- **OLED Dark Mode Surfaces (iPhone XS Max)**: `#04110F` (canvas), `#06201C` (card surface), `#10201E` / `#132724` (elevated surface), `#1B322E` / `#1D423C` (borders & selected chips)
- **Semantic Status**:
  - Success: `#1C7A6C` / `#48BCAA`
  - Warning / Streak / HSK Gold: `#F7A033` / `#FCB424` / `#A85600`
  - Error / Wrong Answer / JLPT Crimson: `#D33A49` / `#F0626E` / `#F9E3E6`
  - TOPIK Aqua & Royal: `#4DB5AC` / `#3573BE`
- **Typography**: Registered `SVN-AVO.TTF` (Regular), `SVN-AVO-BOLD.TTF` (Bold), `SVN-AVO-ITALIC.TTF` (Italic), `Play-Bold.ttf` (Numeric score displays), `MigiiSerif-Bold.ttf` (Editorial headings).
- **Safe Area Compliance**: Zero hardcoded Dynamic Island `59 pt` offsets; native SwiftUI safe areas honor XS Max Notch `44 pt` top / `34 pt` bottom portrait and `44 pt` horizontal / `21 pt` bottom landscape.

---

## 4. Official Certification Scoring Engine (`ExamScoringEngine.swift`)

| Course | Official Scale | Passing & Grade Thresholds |
|---|---|---|
| **HSK 1–2** | `0–200` (Listening `100` + Reading `100`) | Pass `>= 120` |
| **HSK 3–6** | `0–300` (Listening `100` + Reading `100` + Writing `100`) | Pass `>= 180` |
| **HSKK** | `0–100` | Pass `>= 60` |
| **JLPT N5–N1** | `0–180` (Vocab/Grammar `60` + Reading `60` + Listening `60`; N4/N5 combines Language+Reading `120` + Listening `60`) | Overall pass: N5 `>= 80`, N4 `>= 90`, N3 `>= 95`, N2 `>= 90`, N1 `>= 100`; **AND** every section `>= 19` (`>= 38` combined Lang+Read on N4/N5) |
| **TOEIC L&R** | `10–990` (Listening `5–495` + Reading `5–495`, 5-point increments) | Scaled ratio curve + CEFR band (`A1 < 225`, `A2 >= 225`, `B1 >= 550`, `B2 >= 785`, `C1 >= 945`) |
| **TOPIK I** | `0–200` (Listening `100` + Reading `100`) | Level 1 `>= 80`, Level 2 `>= 140` |
| **TOPIK II** | `0–300` (Listening `100` + Writing `100` + Reading `100`) | Level 3 `>= 120`, Level 4 `>= 150`, Level 5 `>= 190`, Level 6 `>= 230` |

---

## 5. Recovered Live API Endpoints (`analysis/metadata/api-endpoints.txt`)

- **HSK**: `https://hsk-v2.migii.net/question/get-question-practice`, `https://hsk-v2.migii.net/question-test`, `https://hsk.migii.net/resapi/Questions/getQuestionByIds`, `https://api.hanzii.net/api/search/`
- **JLPT**: `https://mytest.eupgroup.net/resapi/Questions/getQuestionByIncorrect`, `https://mazii.net/api/search/word/v3`, `https://mazii.net/api/search/kanji/v3`
- **TOEIC**: `https://toeic.migii.net/resapi/Questions/practice`, `https://toeic.migii.net/resapi/Questions/listExam`, `https://toeic.migii.net/resapi/Questions/testExam`, `https://api.dunno.ai/api/search/`
- **TOPIK**: `https://topik-api.migii.net/resapi/Questions/practiceV2`, `https://topik-api.migii.net/resapi/Questions/listExam`, `https://topik-api.migii.net/resapi/Questions/testExam`, `https://search.jaemy.net/search`
- **Shared Audio CDN**: `https://audio.eupgroup.net/audio/getLink`

All dictionary & question fetch calls gracefully degrade to 100% offline bundled data and `AVSpeechSynthesizer` audio when network/auth is unavailable.
