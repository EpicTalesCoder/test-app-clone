// Evidence: Application Support JSON persistence + UserDefaults preferences across all 4 Migii tracks
// Port of DefaultHelper / UserDefaults / userSyncPracticeInsert / userSynchronizedHistory

import Foundation
import SwiftUI
import UserNotifications

struct MigiiPersistedState: Codable {
    var activeCourse: ExamCourse = .jlpt
    var selectedLevelByCourse: [String: String] = [:]
    var completedKindCounts: [String: Int] = [:]
    var examHistory: [ExamResultRecord] = []
    var wrongQuestions: [WrongQuestionRecord] = []
    var notebookItems: [NotebookItem] = []
    var roadmaps: [String: RoadmapPlan] = [:]
    var studyActivityByDay: [String: Int] = [:]
    var preferences: UserPreferences = UserPreferences()
}

@MainActor
final class MigiiStore: ObservableObject {
    @Published var state: MigiiPersistedState {
        didSet { saveToDisk() }
    }

    private let storageURL: URL

    init(storageURL: URL? = nil) {
        if let custom = storageURL {
            self.storageURL = custom
        } else {
            let supportDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            try? FileManager.default.createDirectory(at: supportDir, withIntermediateDirectories: true)
            self.storageURL = supportDir.appendingPathComponent("migii_all_in_one_state.json")
        }

        if let data = try? Data(contentsOf: self.storageURL),
           let decoded = try? JSONDecoder().decode(MigiiPersistedState.self, from: data) {
            self.state = decoded
        } else {
            self.state = MigiiPersistedState()
        }
    }

    // MARK: - Active Course & Level

    var activeCourse: ExamCourse {
        get { state.activeCourse }
        set {
            state.activeCourse = newValue
            MigiiHaptics.tap()
        }
    }

    func selectedLevel(for course: ExamCourse) -> String {
        state.selectedLevelByCourse[course.rawValue] ?? course.defaultLevel
    }

    func setLevel(_ level: String, for course: ExamCourse) {
        state.selectedLevelByCourse[course.rawValue] = level
    }

    var activeLevel: String {
        selectedLevel(for: activeCourse)
    }

    var language: AppLanguage {
        state.preferences.language
    }

    var fontScale: Double {
        state.preferences.fontScale
    }

    // MARK: - Localized UI Copy (Derived from vi.lproj & en.lproj Localizable.strings)

    func L(_ key: String) -> String {
        let isVi = state.preferences.language == .vi
        switch key {
        case "tab_practice": return isVi ? "Luyện tập" : "Practice"
        case "tab_exam": return isVi ? "Thi" : "Exam"
        case "tab_roadmap": return isVi ? "Lộ trình" : "Roadmap"
        case "tab_theory": return isVi ? "Lý thuyết" : "Theory"
        case "tab_settings": return isVi ? "Cài đặt" : "Settings"
        case "switch_course": return isVi ? "Chuyển môn thi" : "Switch Exam Track"
        case "wrong_questions": return isVi ? "Câu hay sai" : "Wrong Answers"
        case "quick_diagnostic": return isVi ? "Kiểm tra đầu vào" : "Diagnostic Test"
        case "tips_guide": return isVi ? "Mẹo làm bài" : "Exam Tips"
        case "dictionary": return isVi ? "Tra từ điển" : "Dictionary"
        case "start_practice": return isVi ? "Làm bài luyện tập" : "Start Practice"
        case "start_exam": return isVi ? "Bắt đầu thi thử" : "Start Mock Exam"
        case "submit_exam": return isVi ? "Nộp bài" : "Submit Exam"
        case "continue_btn": return isVi ? "Tiếp tục" : "Continue"
        case "retry_btn": return isVi ? "Làm lại ngay" : "Retry Now"
        case "explanation": return isVi ? "Giải thích chi tiết" : "Detailed Explanation"
        case "notebook": return isVi ? "Sổ tay" : "Notebook"
        case "flashcards": return isVi ? "Flashcard" : "Flashcards"
        case "kana_kanji": return isVi ? "Bảng chữ & Kanji" : "Kana & Kanji"
        case "no_exam_history": return isVi ? "Bạn chưa làm bài thi thử nào" : "No mock exams completed yet"
        case "no_wrong": return isVi ? "Tuyệt vời! Bạn chưa có câu sai nào" : "Great! No wrong questions saved"
        default: return key
        }
    }

    // MARK: - Practice & Wrong Questions

    func kindCompletedCount(course: ExamCourse, level: String, kindId: String) -> Int {
        state.completedKindCounts["\(course.rawValue):\(level):\(kindId)"] ?? 0
    }

    func recordPracticeCompletion(course: ExamCourse, level: String, kindId: String, answeredCount: Int) {
        let key = "\(course.rawValue):\(level):\(kindId)"
        state.completedKindCounts[key] = (state.completedKindCounts[key] ?? 0) + answeredCount
        incrementTodayActivity(by: max(1, answeredCount))
    }

    func recordAnswer(question: UnifiedQuestion, selectedIndex: Int) {
        if selectedIndex == question.correctIndex {
            // Remove from wrong queue if mastered
            state.wrongQuestions.removeAll { $0.question.id == question.id }
        } else {
            if let idx = state.wrongQuestions.firstIndex(where: { $0.question.id == question.id }) {
                state.wrongQuestions[idx].wrongCount += 1
                state.wrongQuestions[idx].lastSelectedIndex = selectedIndex
                state.wrongQuestions[idx].updatedAt = Date()
            } else {
                state.wrongQuestions.insert(
                    WrongQuestionRecord(
                        question: question,
                        wrongCount: 1,
                        lastSelectedIndex: selectedIndex,
                        updatedAt: Date()
                    ),
                    at: 0
                )
            }
        }
    }

    func wrongQuestions(for course: ExamCourse) -> [WrongQuestionRecord] {
        state.wrongQuestions.filter { $0.question.course == course }
    }

    func removeWrongQuestion(id: String) {
        state.wrongQuestions.removeAll { $0.id == id }
    }

    // MARK: - Exam History

    func saveExamResult(_ result: ExamResultRecord) {
        state.examHistory.insert(result, at: 0)
        incrementTodayActivity(by: max(5, result.totalCount))
    }

    func examHistory(for course: ExamCourse) -> [ExamResultRecord] {
        state.examHistory.filter { $0.course == course }
    }

    func bestScore(for examId: String) -> ExamResultRecord? {
        state.examHistory
            .filter { $0.examId == examId }
            .max { $0.totalScore < $1.totalScore }
    }

    // MARK: - Notebook

    func isSavedInNotebook(id: String) -> Bool {
        state.notebookItems.contains { $0.id == id }
    }

    func toggleNotebookItem(_ item: NotebookItem) {
        if let idx = state.notebookItems.firstIndex(where: { $0.id == item.id }) {
            state.notebookItems.remove(at: idx)
        } else {
            state.notebookItems.insert(item, at: 0)
        }
    }

    func notebookItems(for course: ExamCourse, kind: NotebookKind? = nil) -> [NotebookItem] {
        state.notebookItems.filter { item in
            item.course == course && (kind == nil || item.kind == kind)
        }
    }

    // MARK: - Roadmap

    func roadmap(for course: ExamCourse) -> RoadmapPlan? {
        state.roadmaps[course.rawValue]
    }

    func createRoadmap(for course: ExamCourse, targetLevel: String, durationDays: Int, diagnosticPercent: Int?) {
        let isVi = state.preferences.language == .vi
        let skills = BundledCatalogLoader.shared.skillGroups(for: course, level: targetLevel, language: state.preferences.language)
        let firstSkill = skills.first?.skillKey ?? "core"
        let secondSkill = skills.dropFirst().first?.skillKey ?? firstSkill

        var tasks: [RoadmapDayTask] = []
        let totalDays = min(max(7, durationDays), 30)
        for day in 1...totalDays {
            let isExamDay = day % 5 == 0
            if isExamDay {
                tasks.append(RoadmapDayTask(
                    id: "\(course.rawValue)-d\(day)-exam",
                    dayIndex: day,
                    title: isVi ? "Ngày \(day): Thi thử tổng hợp" : "Day \(day): Checkpoint Mini-Exam",
                    detail: isVi ? "Đánh giá tiến độ mục tiêu \(targetLevel)" : "Check progress toward \(targetLevel)",
                    taskType: .miniExam,
                    targetSkillKey: firstSkill,
                    isCompleted: false
                ))
            } else {
                tasks.append(RoadmapDayTask(
                    id: "\(course.rawValue)-d\(day)-p",
                    dayIndex: day,
                    title: isVi ? "Ngày \(day): Luyện kỹ năng trọng tâm" : "Day \(day): Core Skill Drill",
                    detail: isVi ? "Hoàn thành 10 câu luyện tập + xem giải thích" : "Complete 10 practice items + review",
                    taskType: .practice,
                    targetSkillKey: day % 2 == 0 ? secondSkill : firstSkill,
                    isCompleted: false
                ))
                tasks.append(RoadmapDayTask(
                    id: "\(course.rawValue)-d\(day)-fc",
                    dayIndex: day,
                    title: isVi ? "Ngày \(day): Ôn Flashcard & Mẹo thi" : "Day \(day): Flashcards & Tips",
                    detail: isVi ? "Ôn 10 thẻ từ vựng và 1 mẹo làm bài" : "Review 10 vocabulary cards & 1 tip",
                    taskType: day % 3 == 0 ? .theory : .flashcard,
                    targetSkillKey: firstSkill,
                    isCompleted: false
                ))
            }
        }

        state.roadmaps[course.rawValue] = RoadmapPlan(
            course: course,
            targetLevel: targetLevel,
            durationDays: durationDays,
            createdAt: Date(),
            diagnosticScorePercent: diagnosticPercent,
            tasks: tasks
        )
    }

    func toggleRoadmapTask(course: ExamCourse, taskId: String) {
        guard var plan = state.roadmaps[course.rawValue],
              let idx = plan.tasks.firstIndex(where: { $0.id == taskId }) else { return }
        plan.tasks[idx].isCompleted.toggle()
        state.roadmaps[course.rawValue] = plan
        if plan.tasks[idx].isCompleted {
            incrementTodayActivity(by: 5)
        }
    }

    func deleteRoadmap(for course: ExamCourse) {
        state.roadmaps.removeValue(forKey: course.rawValue)
    }

    // MARK: - Activity & Streak Analytics

    struct DailyActivityPoint: Identifiable {
        var id: String { dayKey }
        let dayKey: String
        let shortLabel: String
        let count: Int
    }

    func last7DaysActivity() -> [DailyActivityPoint] {
        let cal = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let shortFmt = DateFormatter()
        shortFmt.dateFormat = "dd/MM"

        return (0..<7).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            let key = fmt.string(from: date)
            return DailyActivityPoint(
                dayKey: key,
                shortLabel: shortFmt.string(from: date),
                count: state.studyActivityByDay[key] ?? 0
            )
        }
    }

    var currentStreakDays: Int {
        let cal = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        var streak = 0
        for offset in 0..<365 {
            guard let date = cal.date(byAdding: .day, value: -offset, to: Date()) else { break }
            let key = fmt.string(from: date)
            if (state.studyActivityByDay[key] ?? 0) > 0 {
                streak += 1
            } else if offset > 0 {
                break
            }
        }
        return streak
    }

    func totalCompletedQuestions(for course: ExamCourse) -> Int {
        let prefix = "\(course.rawValue):"
        return state.completedKindCounts
            .filter { $0.key.hasPrefix(prefix) }
            .values
            .reduce(0, +)
    }

    func resetCourse(_ course: ExamCourse) {
        let prefix = "\(course.rawValue):"
        for key in Array(state.completedKindCounts.keys) where key.hasPrefix(prefix) {
            state.completedKindCounts.removeValue(forKey: key)
        }
        state.examHistory.removeAll { $0.course == course }
        state.wrongQuestions.removeAll { $0.question.course == course }
        state.notebookItems.removeAll { $0.course == course }
        state.roadmaps.removeValue(forKey: course.rawValue)
    }

    // MARK: - Notifications

    func updateDailyReminder(enabled: Bool, hour: Int, minute: Int) {
        state.preferences.reminderEnabled = enabled
        state.preferences.reminderHour = hour
        state.preferences.reminderMinute = minute

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["migii-daily-reminder"])
        guard enabled else { return }

        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "Migii All-in-One"
            content.body = "Đã đến giờ ôn luyện 15 phút để giữ vững chuỗi học tập của bạn!"
            content.sound = .default

            var comps = DateComponents()
            comps.hour = hour
            comps.minute = minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let req = UNNotificationRequest(identifier: "migii-daily-reminder", content: content, trigger: trigger)
            center.add(req)
        }
    }

    private func incrementTodayActivity(by amount: Int) {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let key = fmt.string(from: Date())
        state.studyActivityByDay[key] = (state.studyActivityByDay[key] ?? 0) + amount
    }

    private func saveToDisk() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }
}
