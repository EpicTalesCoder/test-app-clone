// Evidence: Unified data contracts covering Migii HSK, Migii JLPT, Migii TOEIC, and Migii TOPIK
// Port of HSKPracticeObject, JLPT dataMyTest, TOEIC cau-hoi/loi-giai/the, TOPIK practice_sections

import Foundation
import SwiftUI

enum ExamCourse: String, CaseIterable, Identifiable, Codable {
    case jlpt
    case hsk
    case toeic
    case topik

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .jlpt: return "JLPT"
        case .hsk: return "HSK"
        case .toeic: return "TOEIC"
        case .topik: return "TOPIK"
        }
    }

    var fullTitle: String {
        switch self {
        case .jlpt: return "Migii JLPT"
        case .hsk: return "Migii HSK"
        case .toeic: return "Migii TOEIC®"
        case .topik: return "Migii TOPIK"
        }
    }

    var languageLabelVi: String {
        switch self {
        case .jlpt: return "Tiếng Nhật"
        case .hsk: return "Tiếng Trung"
        case .toeic: return "Tiếng Anh"
        case .topik: return "Tiếng Hàn"
        }
    }

    var languageLabelEn: String {
        switch self {
        case .jlpt: return "Japanese"
        case .hsk: return "Chinese"
        case .toeic: return "English"
        case .topik: return "Korean"
        }
    }

    var badgeText: String {
        switch self {
        case .jlpt: return "日本語"
        case .hsk: return "汉语"
        case .toeic: return "ENG"
        case .topik: return "한국어"
        }
    }

    var speechLanguageCode: String {
        switch self {
        case .jlpt: return "ja-JP"
        case .hsk: return "zh-CN"
        case .toeic: return "en-US"
        case .topik: return "ko-KR"
        }
    }

    var accentColor: Color {
        switch self {
        case .jlpt: return Color(hex: "#1C7A6C")
        case .hsk: return Color(hex: "#D97706")
        case .toeic: return Color(hex: "#2B7BBB")
        case .topik: return Color(hex: "#4DB5AC")
        }
    }

    var secondaryAccent: Color {
        switch self {
        case .jlpt: return Color(hex: "#D33A49")
        case .hsk: return Color(hex: "#F7A033")
        case .toeic: return Color(hex: "#48BCAA")
        case .topik: return Color(hex: "#3573BE")
        }
    }

    var availableLevels: [String] {
        switch self {
        case .jlpt: return ["N5", "N4", "N3", "N2", "N1"]
        case .hsk: return ["HSK 1", "HSK 2", "HSK 3", "HSK 4", "HSK 5", "HSK 6", "HSKK"]
        case .toeic: return ["L&R 450", "L&R 600", "L&R 750", "L&R 900+", "S&W"]
        case .topik: return ["TOPIK I", "TOPIK II", "EPS-TOPIK"]
        }
    }

    var defaultLevel: String {
        switch self {
        case .jlpt: return "N3"
        case .hsk: return "HSK 4"
        case .toeic: return "L&R 600"
        case .topik: return "TOPIK II"
        }
    }

    var sfSymbol: String {
        switch self {
        case .jlpt: return "character.book.closed.ja"
        case .hsk: return "character.textbox"
        case .toeic: return "headphones.circle.fill"
        case .topik: return "text.book.closed.fill"
        }
    }
}

enum AppLanguage: String, CaseIterable, Codable, Identifiable {
    case vi
    case en
    var id: String { rawValue }
    var displayName: String {
        self == .vi ? "Tiếng Việt" : "English"
    }
}

enum ThemePreference: String, CaseIterable, Codable, Identifiable {
    case system
    case light
    case dark
    var id: String { rawValue }
}

struct UserPreferences: Codable, Equatable {
    var language: AppLanguage = .vi
    var themeMode: ThemePreference = .system
    var fontScale: Double = 1.0
    var audioRate: Double = 1.0
    var dailyGoalMinutes: Int = 20
    var reminderEnabled: Bool = false
    var reminderHour: Int = 20
    var reminderMinute: Int = 0
}

struct PracticeKindItem: Identifiable, Hashable {
    let id: String
    let course: ExamCourse
    let level: String
    let skillName: String
    let skillKey: String
    let title: String
    let subtitle: String
    let instructions: String
    let questionCountHint: Int
    let isListening: Bool
}

struct PracticeSkillGroup: Identifiable {
    var id: String { skillKey }
    let skillKey: String
    let title: String
    let iconName: String
    let kinds: [PracticeKindItem]
}

struct QuestionVocabNote: Identifiable, Codable, Hashable {
    var id: String { "\(word)-\(meaning)" }
    let word: String
    let partOfSpeech: String
    let meaning: String
}

struct UnifiedQuestion: Identifiable, Codable, Hashable {
    let id: String
    let course: ExamCourse
    let level: String
    let sectionName: String
    let kindId: String
    let stem: String
    let passage: String?
    let listeningScript: String?
    let audioURL: String?
    let options: [String]
    let correctIndex: Int
    let explanation: String
    let evidenceExcerpt: String?
    let ruleCardId: String?
    let translation: String?
    let vocabItems: [QuestionVocabNote]
    let isListening: Bool

    var correctOptionText: String {
        guard options.indices.contains(correctIndex) else { return "" }
        return options[correctIndex]
    }
}

struct ExamTemplate: Identifiable, Hashable {
    let id: String
    let course: ExamCourse
    let level: String
    let title: String
    let subtitle: String
    let durationMinutes: Int
    let questionCount: Int
    let isMiniTest: Bool
    let sections: [String]
}

struct ExamSectionScore: Identifiable, Codable, Hashable {
    var id: String { name }
    let name: String
    let correct: Int
    let total: Int
    let scaledScore: Int
    let maxScaledScore: Int
}

struct ExamResultRecord: Identifiable, Codable, Hashable {
    let id: String
    let course: ExamCourse
    let level: String
    let examId: String
    let examTitle: String
    let date: Date
    let durationSeconds: Int
    let totalScore: Int
    let maxScore: Int
    let passed: Bool
    let badgeText: String
    let sectionScores: [ExamSectionScore]
    let correctCount: Int
    let totalCount: Int
}

struct WrongQuestionRecord: Identifiable, Codable, Hashable {
    var id: String { question.id }
    let question: UnifiedQuestion
    var wrongCount: Int
    var lastSelectedIndex: Int
    var updatedAt: Date
}

enum NotebookKind: String, Codable, CaseIterable {
    case vocab
    case grammar
    case rule
}

struct NotebookItem: Identifiable, Codable, Hashable {
    let id: String
    let course: ExamCourse
    let kind: NotebookKind
    let title: String
    let reading: String
    let meaning: String
    let example: String?
    let createdAt: Date
}

struct RoadmapDayTask: Identifiable, Codable, Hashable {
    let id: String
    let dayIndex: Int
    let title: String
    let detail: String
    let taskType: TaskType
    let targetSkillKey: String
    var isCompleted: Bool

    enum TaskType: String, Codable {
        case practice
        case theory
        case flashcard
        case miniExam
    }
}

struct RoadmapPlan: Codable, Hashable {
    let course: ExamCourse
    let targetLevel: String
    let durationDays: Int
    let createdAt: Date
    let diagnosticScorePercent: Int?
    var tasks: [RoadmapDayTask]

    var completionRatio: Double {
        guard !tasks.isEmpty else { return 0 }
        let done = tasks.filter { $0.isCompleted }.count
        return Double(done) / Double(tasks.count)
    }
}

struct KanaEntry: Identifiable, Codable, Hashable {
    var id: Int { stt }
    let stt: Int
    let hiragana: String
    let katakana: String
    let romaji: String
    let row: String

    enum CodingKeys: String, CodingKey {
        case stt
        case hiragana = "text_ques"
        case katakana = "kana_ques"
        case romaji = "romaji_ques"
        case row
    }
}

struct KanaStrokeSVG: Identifiable, Codable, Hashable {
    var id: String { word }
    let word: String
    let svg: String
}

struct KanjiEntry: Identifiable, Hashable {
    var id: String { character }
    let character: String
    let english: String
    let vietnameseMnemonic: String
}

struct RuleCard: Identifiable, Codable, Hashable {
    var id: String { ma }
    let ma: String
    let loai: String
    let nhom: String
    let apCho: String
    let ten: String
    let noiDung: String
    let vdDung: String
    let vdSai: String

    enum CodingKeys: String, CodingKey {
        case ma, loai, nhom, ten
        case apCho = "ap_cho"
        case noiDung = "noi_dung"
        case vdDung = "vd_dung"
        case vdSai = "vd_sai"
    }
}

struct TipSection: Identifiable, Hashable {
    let id: String
    let category: String
    let title: String
    let items: [String]
}

struct ExamReviewItem: Identifiable, Codable, Hashable {
    var id: String { "\(stt)-\(title)" }
    let stt: Int
    let title: String
    let desc: String
}

struct TopikScheduleItem: Identifiable, Codable, Hashable {
    var id: String { "\(name)-\(test)" }
    let name: String
    let test: String
    let register: String
    let result: String
    let location: String
    let date: String
    let type: String
}

struct DictionaryEntry: Identifiable, Hashable {
    let id: String
    let course: ExamCourse
    let headword: String
    let reading: String
    let partOfSpeech: String
    let meaning: String
    let example: String?
    let sourceLabel: String
}
