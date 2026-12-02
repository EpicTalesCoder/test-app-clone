// Evidence: XCTest parity suite verifying bundled 4-app catalogs, official scoring engines, and per-course store isolation

import XCTest
@testable import MigiiAllInOne

final class MigiiAllInOneTests: XCTestCase {

    private var appBundle: Bundle {
        // When hosted in MigiiAllInOne.app, Bundle.main contains BundledData; fallback to test bundle if needed.
        if Bundle.main.url(forResource: "dataJsonHSK", withExtension: "json", subdirectory: "BundledData/hsk") != nil {
            return Bundle.main
        }
        return Bundle(for: BundledCatalogLoader.self)
    }

    func testBundledHSKCatalogDecodes() {
        let loader = BundledCatalogLoader(bundle: appBundle)
        XCTAssertEqual(loader.hskLevels.count, 6)
        XCTAssertEqual(loader.hskkLevels.count, 4)
        XCTAssertFalse(loader.hskTipsVi.isEmpty)
        XCTAssertFalse(loader.hskTipsEn.isEmpty)

        let groups = loader.skillGroups(for: .hsk, level: "HSK 4", language: .vi)
        XCTAssertEqual(groups.count, 3)
        XCTAssertFalse(loader.tipSections(for: .hsk, language: .vi).isEmpty)
    }

    func testBundledJLPTCatalogDecodes() {
        let loader = BundledCatalogLoader(bundle: appBundle)
        XCTAssertEqual(loader.jlptTreeVi.count, 5)
        XCTAssertEqual(loader.jlptKana.count, 51)
        XCTAssertEqual(loader.jlptStrokeSVGs.count, 142)
        XCTAssertGreaterThan(loader.jlptKanjiList.count, 100)

        let parsed = SVGPathParser.parse(loader.jlptStrokeSVGs.first?.svg ?? "")
        XCTAssertNotNil(parsed)

        let groups = loader.skillGroups(for: .jlpt, level: "N3", language: .vi)
        XCTAssertEqual(groups.count, 4)
        XCTAssertFalse(loader.tipSections(for: .jlpt, language: .vi).isEmpty)
    }

    func testBundledTOEICCatalogAnd1500QuestionsDecode() {
        let loader = BundledCatalogLoader(bundle: appBundle)
        XCTAssertGreaterThanOrEqual(loader.toeicQuestions.count, 1500)
        XCTAssertGreaterThanOrEqual(loader.toeicExplanations.count, 1500)
        XCTAssertEqual(loader.toeicRuleCards.count, 89)
        XCTAssertGreaterThan(loader.toeicDiagnosticBank?.cau.count ?? 0, 5)

        let groups = loader.skillGroups(for: .toeic, level: "L&R 600", language: .vi)
        XCTAssertEqual(groups.count, 2)

        let p5Kind = groups[1].kinds.first!
        let qs = loader.practiceQuestions(course: .toeic, level: "L&R 600", kind: p5Kind, count: 10, language: .vi)
        XCTAssertEqual(qs.count, 10)
    }

    func testBundledTOPIKCatalogDecodes() {
        let loader = BundledCatalogLoader(bundle: appBundle)
        XCTAssertEqual(loader.topikSections.count, 3)
        XCTAssertEqual(loader.topikSchedule.count, 5)
        XCTAssertFalse(loader.topikInfoVi.isEmpty)
        XCTAssertFalse(loader.topikExperienceReviews(language: .vi).isEmpty)

        let groups = loader.skillGroups(for: .topik, level: "TOPIK II", language: .vi)
        XCTAssertEqual(groups.count, 4)
    }

    func testExamScoringEnginesAllFourCourses() {
        // HSK 4 (300 max, >= 180 pass)
        let hskPass = ExamScoringEngine.evaluate(
            course: .hsk, level: "HSK 4", examId: "h1", examTitle: "HSK 4",
            durationSeconds: 600,
            sections: [
                SectionAnswerSummary(sectionName: "Listening", correct: 8, total: 10),
                SectionAnswerSummary(sectionName: "Reading", correct: 7, total: 10),
                SectionAnswerSummary(sectionName: "Writing", correct: 6, total: 10),
            ]
        )
        XCTAssertEqual(hskPass.maxScore, 300)
        XCTAssertEqual(hskPass.totalScore, 210)
        XCTAssertTrue(hskPass.passed)

        // JLPT N2 (180 max, >= 90 pass AND >= 19 per section!)
        let jlptFailCutoff = ExamScoringEngine.evaluate(
            course: .jlpt, level: "N2", examId: "j1", examTitle: "JLPT N2",
            durationSeconds: 600,
            sections: [
                SectionAnswerSummary(sectionName: "Vocab & Grammar", correct: 10, total: 10),
                SectionAnswerSummary(sectionName: "Reading", correct: 9, total: 10),
                SectionAnswerSummary(sectionName: "Listening", correct: 1, total: 10), // 6/60 < 19 cutoff!
            ]
        )
        XCTAssertEqual(jlptFailCutoff.maxScore, 180)
        XCTAssertGreaterThanOrEqual(jlptFailCutoff.totalScore, 90)
        XCTAssertFalse(jlptFailCutoff.passed)

        // TOEIC L&R (10-990)
        let toeicRes = ExamScoringEngine.evaluate(
            course: .toeic, level: "L&R 600", examId: "t1", examTitle: "TOEIC",
            durationSeconds: 600,
            sections: [
                SectionAnswerSummary(sectionName: "Listening", correct: 8, total: 10),
                SectionAnswerSummary(sectionName: "Reading", correct: 7, total: 10),
            ]
        )
        XCTAssertEqual(toeicRes.maxScore, 990)
        XCTAssertTrue(toeicRes.totalScore >= 700 && toeicRes.totalScore <= 800)
        XCTAssertTrue(toeicRes.passed)

        // TOPIK II (300 max, Level 5 >= 190)
        let topikRes = ExamScoringEngine.evaluate(
            course: .topik, level: "TOPIK II", examId: "k1", examTitle: "TOPIK II",
            durationSeconds: 600,
            sections: [
                SectionAnswerSummary(sectionName: "Listening", correct: 8, total: 10),
                SectionAnswerSummary(sectionName: "Writing", correct: 6, total: 10),
                SectionAnswerSummary(sectionName: "Reading", correct: 7, total: 10),
            ]
        )
        XCTAssertEqual(topikRes.maxScore, 300)
        XCTAssertEqual(topikRes.totalScore, 210)
        XCTAssertTrue(topikRes.passed)
        XCTAssertTrue(topikRes.badgeText.contains("5"))
    }

    @MainActor
    func testStorePerCourseIsolationAndWrongAnswerCapture() {
        let tmpURL = FileManager.default.temporaryDirectory.appendingPathComponent("test-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: tmpURL) }

        let store = MigiiStore(storageURL: tmpURL)
        store.setLevel("N1", for: .jlpt)
        store.setLevel("HSK 6", for: .hsk)
        XCTAssertEqual(store.selectedLevel(for: .jlpt), "N1")
        XCTAssertEqual(store.selectedLevel(for: .hsk), "HSK 6")

        let q = UnifiedQuestion(
            id: "test-q1", course: .toeic, level: "L&R 600", sectionName: "Reading",
            kindId: "P5", stem: "Test?", passage: nil, listeningScript: nil, audioURL: nil,
            options: ["A", "B", "C", "D"], correctIndex: 1, explanation: "B",
            evidenceExcerpt: nil, ruleCardId: nil, translation: nil, vocabItems: [], isListening: false
        )
        store.recordAnswer(question: q, selectedIndex: 0)
        XCTAssertEqual(store.wrongQuestions(for: .toeic).count, 1)
        XCTAssertEqual(store.wrongQuestions(for: .hsk).count, 0)

        store.recordAnswer(question: q, selectedIndex: 1)
        XCTAssertEqual(store.wrongQuestions(for: .toeic).count, 0)
    }
}
