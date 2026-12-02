// Evidence: Official HSK 1-6/HSKK, JLPT N5-N1, TOEIC L&R 10-990, and TOPIK I/II scoring rules
// Port of ExamResultVC / ExamHskkResultVC / R1ScoreDetailVC / model/exam/exam_evaluate_object.dart

import Foundation

struct SectionAnswerSummary: Hashable {
    let sectionName: String
    let correct: Int
    let total: Int
}

enum ExamScoringEngine {

    static func evaluate(
        course: ExamCourse,
        level: String,
        examId: String,
        examTitle: String,
        durationSeconds: Int,
        sections: [SectionAnswerSummary]
    ) -> ExamResultRecord {
        let totalCorrect = sections.reduce(0) { $0 + $1.correct }
        let totalQuestions = max(1, sections.reduce(0) { $0 + $1.total })

        switch course {
        case .hsk:
            return scoreHSK(
                level: level,
                examId: examId,
                examTitle: examTitle,
                durationSeconds: durationSeconds,
                sections: sections,
                totalCorrect: totalCorrect,
                totalQuestions: totalQuestions
            )
        case .jlpt:
            return scoreJLPT(
                level: level,
                examId: examId,
                examTitle: examTitle,
                durationSeconds: durationSeconds,
                sections: sections,
                totalCorrect: totalCorrect,
                totalQuestions: totalQuestions
            )
        case .toeic:
            return scoreTOEIC(
                level: level,
                examId: examId,
                examTitle: examTitle,
                durationSeconds: durationSeconds,
                sections: sections,
                totalCorrect: totalCorrect,
                totalQuestions: totalQuestions
            )
        case .topik:
            return scoreTOPIK(
                level: level,
                examId: examId,
                examTitle: examTitle,
                durationSeconds: durationSeconds,
                sections: sections,
                totalCorrect: totalCorrect,
                totalQuestions: totalQuestions
            )
        }
    }

    // MARK: - HSK (1-2: 200 max / 120 pass; 3-6: 300 max / 180 pass; HSKK: 100 max / 60 pass)
    private static func scoreHSK(
        level: String,
        examId: String,
        examTitle: String,
        durationSeconds: Int,
        sections: [SectionAnswerSummary],
        totalCorrect: Int,
        totalQuestions: Int
    ) -> ExamResultRecord {
        let isHSKK = level.uppercased().contains("HSKK")
        let isBasic = level.contains("1") || level.contains("2")

        if isHSKK {
            let scaled = Int((Double(totalCorrect) / Double(totalQuestions) * 100.0).rounded())
            let passed = scaled >= 60
            let secScores = sections.map { s in
                let ratio = Double(s.correct) / Double(max(1, s.total))
                return ExamSectionScore(
                    name: s.sectionName,
                    correct: s.correct,
                    total: s.total,
                    scaledScore: Int((ratio * 100.0).rounded()),
                    maxScaledScore: 100
                )
            }
            return ExamResultRecord(
                id: UUID().uuidString,
                course: .hsk,
                level: level,
                examId: examId,
                examTitle: examTitle,
                date: Date(),
                durationSeconds: durationSeconds,
                totalScore: scaled,
                maxScore: 100,
                passed: passed,
                badgeText: passed ? "PASS (≥ 60/100)" : "RETRY (< 60/100)",
                sectionScores: secScores,
                correctCount: totalCorrect,
                totalCount: totalQuestions
            )
        }

        let secScores: [ExamSectionScore] = sections.map { s in
            let ratio = Double(s.correct) / Double(max(1, s.total))
            return ExamSectionScore(
                name: s.sectionName,
                correct: s.correct,
                total: s.total,
                scaledScore: Int((ratio * 100.0).rounded()),
                maxScaledScore: 100
            )
        }
        let maxScore = isBasic ? 200 : 300
        let passThreshold = isBasic ? 120 : 180
        let sumScaled = min(maxScore, secScores.reduce(0) { $0 + $1.scaledScore })
        let passed = sumScaled >= passThreshold

        return ExamResultRecord(
            id: UUID().uuidString,
            course: .hsk,
            level: level,
            examId: examId,
            examTitle: examTitle,
            date: Date(),
            durationSeconds: durationSeconds,
            totalScore: sumScaled,
            maxScore: maxScore,
            passed: passed,
            badgeText: passed ? "PASS (≥ \(passThreshold)/\(maxScore))" : "RETRY (< \(passThreshold)/\(maxScore))",
            sectionScores: secScores,
            correctCount: totalCorrect,
            totalCount: totalQuestions
        )
    }

    // MARK: - JLPT (180 max; N5>=80, N4>=90, N3>=95, N2>=90, N1>=100 + 19pt sectional cutoffs)
    private static func scoreJLPT(
        level: String,
        examId: String,
        examTitle: String,
        durationSeconds: Int,
        sections: [SectionAnswerSummary],
        totalCorrect: Int,
        totalQuestions: Int
    ) -> ExamResultRecord {
        let upper = level.uppercased()
        let passTotal: Int = {
            if upper.contains("N5") { return 80 }
            if upper.contains("N4") { return 90 }
            if upper.contains("N3") { return 95 }
            if upper.contains("N2") { return 90 }
            return 100 // N1
        }()

        let isN4OrN5 = upper.contains("N4") || upper.contains("N5")
        let count = max(1, sections.count)
        let perSectionMax = isN4OrN5 && count == 2 ? [120, 60] : Array(repeating: 180 / count, count: count)

        var secScores: [ExamSectionScore] = []
        for (idx, s) in sections.enumerated() {
            let maxSec = perSectionMax.indices.contains(idx) ? perSectionMax[idx] : 60
            let ratio = Double(s.correct) / Double(max(1, s.total))
            let scaled = Int((ratio * Double(maxSec)).rounded())
            secScores.append(
                ExamSectionScore(
                    name: s.sectionName,
                    correct: s.correct,
                    total: s.total,
                    scaledScore: scaled,
                    maxScaledScore: maxSec
                )
            )
        }

        let totalScaled = min(180, secScores.reduce(0) { $0 + $1.scaledScore })
        let sectionalOK = secScores.allSatisfy { sec in
            let cutoff = (isN4OrN5 && sec.maxScaledScore >= 100) ? 38 : 19
            return sec.scaledScore >= cutoff
        }
        let passed = totalScaled >= passTotal && sectionalOK
        let reason = !sectionalOK && totalScaled >= passTotal ? " (Section < 19)" : ""

        return ExamResultRecord(
            id: UUID().uuidString,
            course: .jlpt,
            level: level,
            examId: examId,
            examTitle: examTitle,
            date: Date(),
            durationSeconds: durationSeconds,
            totalScore: totalScaled,
            maxScore: 180,
            passed: passed,
            badgeText: passed ? "PASS \(upper) (\(totalScaled)/180)" : "FAIL \(upper)\(reason)",
            sectionScores: secScores,
            correctCount: totalCorrect,
            totalCount: totalQuestions
        )
    }

    // MARK: - TOEIC L&R (10-990 in 5-pt steps; Listening 5-495, Reading 5-495)
    private static func scoreTOEIC(
        level: String,
        examId: String,
        examTitle: String,
        durationSeconds: Int,
        sections: [SectionAnswerSummary],
        totalCorrect: Int,
        totalQuestions: Int
    ) -> ExamResultRecord {
        func roundTo5(_ value: Double) -> Int {
            let clamped = min(495.0, max(5.0, value))
            return Int((clamped / 5.0).rounded()) * 5
        }

        var secScores: [ExamSectionScore] = []
        var totalScaled = 0
        let perMax = sections.count <= 2 ? 495 : max(100, 990 / max(1, sections.count))

        for s in sections {
            let ratio = Double(s.correct) / Double(max(1, s.total))
            let raw = 5.0 + ratio * Double(perMax - 5)
            let scaled = min(perMax, max(5, roundTo5(raw)))
            totalScaled += scaled
            secScores.append(
                ExamSectionScore(
                    name: s.sectionName,
                    correct: s.correct,
                    total: s.total,
                    scaledScore: scaled,
                    maxScaledScore: perMax
                )
            )
        }

        if secScores.count == 1 {
            // Single-section mini test scaled proportionally to 990 preview
            let ratio = Double(totalCorrect) / Double(totalQuestions)
            totalScaled = min(990, max(10, roundTo5(5.0 + ratio * 490.0) * 2))
        }

        let cefr: String = {
            switch totalScaled {
            case 945...: return "CEFR C1"
            case 785..<945: return "CEFR B2"
            case 550..<785: return "CEFR B1"
            case 225..<550: return "CEFR A2"
            default: return "CEFR A1"
            }
        }()

        let targetNum = Int(level.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) ?? 600
        let passed = totalScaled >= min(990, max(350, targetNum))

        return ExamResultRecord(
            id: UUID().uuidString,
            course: .toeic,
            level: level,
            examId: examId,
            examTitle: examTitle,
            date: Date(),
            durationSeconds: durationSeconds,
            totalScore: min(990, totalScaled),
            maxScore: 990,
            passed: passed,
            badgeText: "\(min(990, totalScaled))/990 · \(cefr)",
            sectionScores: secScores,
            correctCount: totalCorrect,
            totalCount: totalQuestions
        )
    }

    // MARK: - TOPIK I (200 max: L1>=80, L2>=140) & TOPIK II (300 max: L3>=120, L4>=150, L5>=190, L6>=230)
    private static func scoreTOPIK(
        level: String,
        examId: String,
        examTitle: String,
        durationSeconds: Int,
        sections: [SectionAnswerSummary],
        totalCorrect: Int,
        totalQuestions: Int
    ) -> ExamResultRecord {
        let isTopikI = level.uppercased().contains("TOPIK I") && !level.uppercased().contains("TOPIK II")
        let isEPS = level.uppercased().contains("EPS")
        let secScores: [ExamSectionScore] = sections.map { s in
            let ratio = Double(s.correct) / Double(max(1, s.total))
            return ExamSectionScore(
                name: s.sectionName,
                correct: s.correct,
                total: s.total,
                scaledScore: Int((ratio * 100.0).rounded()),
                maxScaledScore: 100
            )
        }

        let maxScore = (isTopikI || isEPS) ? 200 : 300
        let totalScaled = min(maxScore, secScores.reduce(0) { $0 + $1.scaledScore })

        let gradeLabel: String
        let passed: Bool
        if isTopikI || isEPS {
            if totalScaled >= 140 {
                gradeLabel = isEPS ? "EPS PASS (\(totalScaled)/200)" : "급 2 (Level 2)"
                passed = true
            } else if totalScaled >= 80 {
                gradeLabel = isEPS ? "EPS BORDERLINE" : "급 1 (Level 1)"
                passed = true
            } else {
                gradeLabel = "RETRY (< 80)"
                passed = false
            }
        } else {
            switch totalScaled {
            case 230...:
                gradeLabel = "급 6 (Level 6)"
                passed = true
            case 190..<230:
                gradeLabel = "급 5 (Level 5)"
                passed = true
            case 150..<190:
                gradeLabel = "급 4 (Level 4)"
                passed = true
            case 120..<150:
                gradeLabel = "급 3 (Level 3)"
                passed = true
            default:
                gradeLabel = "RETRY (< 120)"
                passed = false
            }
        }

        return ExamResultRecord(
            id: UUID().uuidString,
            course: .topik,
            level: level,
            examId: examId,
            examTitle: examTitle,
            date: Date(),
            durationSeconds: durationSeconds,
            totalScore: totalScaled,
            maxScore: maxScore,
            passed: passed,
            badgeText: gradeLabel,
            sectionScores: secScores,
            correctCount: totalCorrect,
            totalCount: totalQuestions
        )
    }
}
