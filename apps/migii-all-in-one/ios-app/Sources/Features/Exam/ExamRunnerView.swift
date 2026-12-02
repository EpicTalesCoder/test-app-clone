// Evidence: ExamTestVC / ExamSummaryAnswerVC / exam_pause_dialog / exam_quit_dialog
// Port of timed mock exam runner with pause, question navigator sheet, and official grading

import SwiftUI

struct ExamRunnerView: View {
    @EnvironmentObject private var store: MigiiStore
    @EnvironmentObject private var audioService: AudioPlayerService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let template: ExamTemplate

    @State private var questions: [UnifiedQuestion] = []
    @State private var currentIndex: Int = 0
    @State private var selectedAnswers: [Int: Int] = [:]
    @State private var flaggedIndices: Set<Int> = []
    @State private var remainingSeconds: Int = 0
    @State private var isPaused: Bool = false
    @State private var showGridSheet: Bool = false
    @State private var showSubmitAlert: Bool = false
    @State private var completedResult: ExamResultRecord? = nil

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let result = completedResult {
                    ExamResultView(result: result, questions: questions, selectedAnswers: selectedAnswers) {
                        dismiss()
                    }
                } else {
                    topTimerBar

                    if questions.indices.contains(currentIndex) {
                        let q = questions[currentIndex]
                        ScrollView {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack {
                                    MigiiPillBadge(text: "\(q.sectionName) · #\(currentIndex + 1)", color: template.course.accentColor.opacity(0.15), foreground: template.course.accentColor)
                                    Spacer()
                                    Button(action: {
                                        if flaggedIndices.contains(currentIndex) {
                                            flaggedIndices.remove(currentIndex)
                                        } else {
                                            flaggedIndices.insert(currentIndex)
                                        }
                                    }) {
                                        Image(systemName: flaggedIndices.contains(currentIndex) ? "flag.fill" : "flag")
                                            .foregroundColor(flaggedIndices.contains(currentIndex) ? MigiiColors.warningAmber : MigiiColors.secondaryText(for: scheme))
                                    }
                                }

                                if q.isListening {
                                    let script = q.listeningScript ?? q.stem
                                    MigiiCard(padding: 12) {
                                        HStack {
                                            Button(action: {
                                                audioService.togglePlayPause(
                                                    text: script,
                                                    languageCode: template.course.speechLanguageCode,
                                                    remoteURL: q.audioURL,
                                                    rate: store.state.preferences.audioRate
                                                )
                                            }) {
                                                Image(systemName: audioService.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                                    .font(.system(size: 32))
                                                    .foregroundColor(template.course.accentColor)
                                            }
                                            Text(store.language == .vi ? "Phát âm thanh câu \(currentIndex + 1)" : "Play audio item \(currentIndex + 1)")
                                                .font(MigiiFont.bold(14))
                                            Spacer()
                                        }
                                    }
                                }

                                if let passage = q.passage, !passage.isEmpty {
                                    MigiiCard {
                                        Text(passage)
                                            .font(MigiiFont.regular(14.5, scale: store.fontScale))
                                    }
                                }

                                Text(q.stem)
                                    .font(MigiiFont.bold(16.5, scale: store.fontScale))
                                    .foregroundColor(MigiiColors.primaryText(for: scheme))

                                let letters = ["A", "B", "C", "D"]
                                VStack(spacing: 10) {
                                    ForEach(Array(q.options.enumerated()), id: \.offset) { idx, opt in
                                        let isChosen = selectedAnswers[currentIndex] == idx
                                        Button(action: {
                                            MigiiHaptics.tap()
                                            selectedAnswers[currentIndex] = idx
                                        }) {
                                            HStack(spacing: 12) {
                                                Text(letters.indices.contains(idx) ? letters[idx] : "\(idx + 1)")
                                                    .font(MigiiFont.bold(14))
                                                    .frame(width: 30, height: 30)
                                                    .background(isChosen ? template.course.accentColor : MigiiColors.elevated(for: scheme))
                                                    .foregroundColor(isChosen ? .white : MigiiColors.primaryText(for: scheme))
                                                    .clipShape(Circle())
                                                Text(opt)
                                                    .font(MigiiFont.regular(15, scale: store.fontScale))
                                                    .foregroundColor(MigiiColors.primaryText(for: scheme))
                                                    .multilineTextAlignment(.leading)
                                                Spacer()
                                            }
                                            .padding(14)
                                            .background(isChosen ? template.course.accentColor.opacity(0.12) : MigiiColors.card(for: scheme))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .stroke(isChosen ? template.course.accentColor : MigiiColors.border(for: scheme), lineWidth: isChosen ? 1.8 : 1)
                                            )
                                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            .padding(16)
                        }
                    }

                    bottomBar
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationBarHidden(true)
            .onAppear {
                questions = BundledCatalogLoader.shared.examQuestions(for: template, language: store.language)
                remainingSeconds = template.durationMinutes * 60
            }
            .onReceive(timer) { _ in
                guard completedResult == nil, !isPaused, remainingSeconds > 0 else { return }
                remainingSeconds -= 1
                if remainingSeconds == 0 {
                    submitExam()
                }
            }
            .onDisappear {
                audioService.stop()
            }
            .sheet(isPresented: $showGridSheet) {
                ExamQuestionGridSheet(
                    total: questions.count,
                    currentIndex: currentIndex,
                    selectedAnswers: selectedAnswers,
                    flaggedIndices: flaggedIndices,
                    accent: template.course.accentColor
                ) { idx in
                    currentIndex = idx
                    showGridSheet = false
                }
                .presentationDetents([.medium, .large])
            }
            .alert(store.language == .vi ? "Tạm dừng bài thi?" : "Exam Paused", isPresented: $isPaused) {
                Button(store.language == .vi ? "Tiếp tục thi" : "Resume") { isPaused = false }
                Button(store.language == .vi ? "Nộp bài ngay" : "Submit Now") { submitExam() }
                Button(store.language == .vi ? "Thoát" : "Quit", role: .destructive) { dismiss() }
            }
            .alert(store.language == .vi ? "Xác nhận nộp bài?" : "Submit Exam?", isPresented: $showSubmitAlert) {
                Button(store.language == .vi ? "Hủy" : "Cancel", role: .cancel) {}
                Button(store.L("submit_exam")) { submitExam() }
            } message: {
                Text(store.language == .vi
                     ? "Bạn đã trả lời \(selectedAnswers.count)/\(questions.count) câu hỏi."
                     : "You answered \(selectedAnswers.count)/\(questions.count) questions.")
            }
        }
    }

    private var topTimerBar: some View {
        HStack {
            Button(action: { isPaused = true }) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
            }

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "timer")
                Text(formatClock(remainingSeconds))
                    .font(MigiiFont.numeric(16))
            }
            .foregroundColor(remainingSeconds < 120 ? MigiiColors.errorRed : template.course.accentColor)

            Spacer()

            Button(action: { showGridSheet = true }) {
                Image(systemName: "square.grid.3x3.fill")
                    .font(.system(size: 20))
                    .foregroundColor(template.course.accentColor)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(MigiiColors.card(for: scheme))
    }

    private var bottomBar: some View {
        HStack(spacing: 10) {
            Button(action: {
                if currentIndex > 0 { currentIndex -= 1 }
            }) {
                Image(systemName: "chevron.left")
                    .frame(width: 44, height: 46)
                    .background(MigiiColors.card(for: scheme))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .disabled(currentIndex == 0)

            Button(action: {
                if currentIndex < questions.count - 1 { currentIndex += 1 }
            }) {
                Image(systemName: "chevron.right")
                    .frame(width: 44, height: 46)
                    .background(MigiiColors.card(for: scheme))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .disabled(currentIndex >= questions.count - 1)

            MigiiPrimaryButton(
                title: "\(store.L("submit_exam")) (\(selectedAnswers.count)/\(questions.count))",
                icon: "paperplane.fill",
                tint: template.course.accentColor
            ) {
                showSubmitAlert = true
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(MigiiColors.card(for: scheme))
    }

    private func submitExam() {
        audioService.stop()
        var grouped: [String: (correct: Int, total: Int)] = [:]
        for (idx, q) in questions.enumerated() {
            let chosen = selectedAnswers[idx]
            if let chosen = chosen {
                store.recordAnswer(question: q, selectedIndex: chosen)
            } else {
                store.recordAnswer(question: q, selectedIndex: -1)
            }
            let cur = grouped[q.sectionName] ?? (0, 0)
            let isRight = chosen == q.correctIndex
            grouped[q.sectionName] = (cur.correct + (isRight ? 1 : 0), cur.total + 1)
        }

        let orderedSections: [SectionAnswerSummary] = template.sections.compactMap { secName in
            if let hit = grouped[secName] {
                return SectionAnswerSummary(sectionName: secName, correct: hit.correct, total: hit.total)
            }
            return nil
        }
        let finalSections = orderedSections.isEmpty
            ? grouped.map { SectionAnswerSummary(sectionName: $0.key, correct: $0.value.correct, total: $0.value.total) }
            : orderedSections

        let elapsed = max(1, template.durationMinutes * 60 - remainingSeconds)
        let record = ExamScoringEngine.evaluate(
            course: template.course,
            level: template.level,
            examId: template.id,
            examTitle: template.title,
            durationSeconds: elapsed,
            sections: finalSections
        )
        store.saveExamResult(record)
        completedResult = record
    }

    private func formatClock(_ sec: Int) -> String {
        let m = sec / 60
        let s = sec % 60
        return String(format: "%02d:%02d", m, s)
    }
}

struct ExamQuestionGridSheet: View {
    let total: Int
    let currentIndex: Int
    let selectedAnswers: [Int: Int]
    let flaggedIndices: Set<Int>
    let accent: Color
    let onSelect: (Int) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(0..<total, id: \.self) { idx in
                        let answered = selectedAnswers[idx] != nil
                        let flagged = flaggedIndices.contains(idx)
                        Button(action: { onSelect(idx) }) {
                            ZStack(alignment: .topTrailing) {
                                Text("\(idx + 1)")
                                    .font(MigiiFont.numeric(15))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(idx == currentIndex ? accent : (answered ? accent.opacity(0.2) : Color.gray.opacity(0.15)))
                                    .foregroundColor(idx == currentIndex ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                if flagged {
                                    Circle()
                                        .fill(MigiiColors.warningAmber)
                                        .frame(width: 9, height: 9)
                                        .padding(4)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Question Navigator")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
