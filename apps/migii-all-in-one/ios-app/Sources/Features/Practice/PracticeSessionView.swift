// Evidence: PracticeQuestionsVC / PracticeAnswerVC / PartAnswerVC / DeThiGiaiThichVC
// Port of interactive question runner with audio bar, passage view, and loi-giai.json explanation drawer

import SwiftUI

struct PracticeSessionPayload: Identifiable {
    let id = UUID().uuidString
    let title: String
    let course: ExamCourse
    let level: String
    let kindId: String
    let questions: [UnifiedQuestion]
}

struct PracticeSessionView: View {
    @EnvironmentObject private var store: MigiiStore
    @EnvironmentObject private var audioService: AudioPlayerService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let payload: PracticeSessionPayload

    @State private var currentIndex: Int = 0
    @State private var selectedAnswers: [Int: Int] = [:]
    @State private var showSummary: Bool = false

    private var currentQuestion: UnifiedQuestion? {
        guard payload.questions.indices.contains(currentIndex) else { return nil }
        return payload.questions[currentIndex]
    }

    private var answeredCount: Int { selectedAnswers.count }
    private var correctCount: Int {
        payload.questions.enumerated().filter { idx, q in
            selectedAnswers[idx] == q.correctIndex
        }.count
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progressHeader

                if showSummary {
                    PracticeResultView(
                        title: payload.title,
                        course: payload.course,
                        correctCount: correctCount,
                        totalCount: payload.questions.count,
                        onRetryWrong: {
                            let wrongQs = payload.questions.enumerated().compactMap { idx, q in
                                selectedAnswers[idx] == q.correctIndex ? nil : q
                            }
                            if !wrongQs.isEmpty {
                                selectedAnswers = [:]
                                currentIndex = 0
                                showSummary = false
                            } else {
                                dismiss()
                            }
                        },
                        onFinish: { dismiss() }
                    )
                } else if let q = currentQuestion {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            questionHeaderRow(q)

                            if q.isListening {
                                listeningAudioBar(q)
                            }

                            if let passage = q.passage, !passage.isEmpty {
                                MigiiCard {
                                    Text(passage)
                                        .font(MigiiFont.regular(15, scale: store.fontScale))
                                        .foregroundColor(MigiiColors.primaryText(for: scheme))
                                }
                            }

                            Text(q.stem)
                                .font(MigiiFont.bold(16.5, scale: store.fontScale))
                                .foregroundColor(MigiiColors.primaryText(for: scheme))
                                .padding(.vertical, 4)

                            optionsSection(q)

                            if selectedAnswers[currentIndex] != nil {
                                explanationDrawer(q)
                            }
                        }
                        .padding(16)
                    }

                    bottomNavBar
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationBarHidden(true)
            .onDisappear {
                audioService.stop()
            }
        }
    }

    private var progressHeader: some View {
        VStack(spacing: 8) {
            HStack {
                Button(action: {
                    audioService.stop()
                    dismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                }
                Spacer()
                Text(payload.title)
                    .font(MigiiFont.bold(14))
                    .lineLimit(1)
                Spacer()
                Text("\(min(currentIndex + 1, max(1, payload.questions.count)))/\(max(1, payload.questions.count))")
                    .font(MigiiFont.numeric(14))
                    .foregroundColor(payload.course.accentColor)
            }

            ProgressView(
                value: Double(min(currentIndex + 1, max(1, payload.questions.count))),
                total: Double(max(1, payload.questions.count))
            )
            .tint(payload.course.accentColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(MigiiColors.card(for: scheme))
    }

    private func questionHeaderRow(_ q: UnifiedQuestion) -> some View {
        let nbId = "q-\(q.id)"
        let saved = store.isSavedInNotebook(id: nbId)
        return HStack {
            MigiiPillBadge(text: "\(q.sectionName) · \(q.kindId)", color: payload.course.accentColor.opacity(0.16), foreground: payload.course.accentColor)
            Spacer()
            Button(action: {
                MigiiHaptics.tap()
                store.toggleNotebookItem(NotebookItem(
                    id: nbId,
                    course: q.course,
                    kind: .rule,
                    title: q.stem,
                    reading: q.correctOptionText,
                    meaning: q.explanation,
                    example: q.translation,
                    createdAt: Date()
                ))
            }) {
                Image(systemName: saved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 18))
                    .foregroundColor(saved ? MigiiColors.warningAmber : MigiiColors.secondaryText(for: scheme))
            }
        }
    }

    private func listeningAudioBar(_ q: UnifiedQuestion) -> some View {
        let script = q.listeningScript ?? q.stem
        return MigiiCard(padding: 12) {
            HStack(spacing: 12) {
                Button(action: {
                    audioService.togglePlayPause(
                        text: script,
                        languageCode: q.course.speechLanguageCode,
                        remoteURL: q.audioURL,
                        rate: store.state.preferences.audioRate
                    )
                }) {
                    Image(systemName: audioService.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(payload.course.accentColor)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(store.language == .vi ? "Nghe đoạn âm thanh" : "Listen to Audio")
                        .font(MigiiFont.bold(14))
                    Text("\(q.course.speechLanguageCode) · \(String(format: "%.2gx", store.state.preferences.audioRate))")
                        .font(MigiiFont.regular(12))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                }

                Spacer()

                Menu {
                    ForEach([0.75, 1.0, 1.25], id: \.self) { r in
                        Button("\(String(format: "%.2gx", r))") {
                            store.state.preferences.audioRate = r
                            audioService.playQuestionAudio(text: script, languageCode: q.course.speechLanguageCode, remoteURL: q.audioURL, rate: r)
                        }
                    }
                } label: {
                    MigiiPillBadge(
                        text: "\(String(format: "%.2gx", store.state.preferences.audioRate))",
                        color: payload.course.accentColor.opacity(0.14),
                        foreground: payload.course.accentColor
                    )
                }
            }
        }
    }

    private func optionsSection(_ q: UnifiedQuestion) -> some View {
        let letters = ["A", "B", "C", "D"]
        let chosen = selectedAnswers[currentIndex]

        return VStack(spacing: 10) {
            ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                let isChosen = chosen == idx
                let isCorrect = idx == q.correctIndex
                let borderColor: Color = {
                    guard chosen != nil else { return MigiiColors.border(for: scheme) }
                    if isCorrect { return MigiiColors.primaryTeal }
                    if isChosen { return MigiiColors.errorRed }
                    return MigiiColors.border(for: scheme)
                }()
                let fillColor: Color = {
                    guard chosen != nil else { return MigiiColors.card(for: scheme) }
                    if isCorrect { return MigiiColors.primaryTeal.opacity(0.12) }
                    if isChosen { return MigiiColors.errorRed.opacity(0.12) }
                    return MigiiColors.card(for: scheme)
                }()

                Button(action: {
                    guard selectedAnswers[currentIndex] == nil else { return }
                    selectedAnswers[currentIndex] = idx
                    store.recordAnswer(question: q, selectedIndex: idx)
                    if idx == q.correctIndex {
                        MigiiHaptics.success()
                    } else {
                        MigiiHaptics.error()
                    }
                }) {
                    HStack(spacing: 12) {
                        Text(letters.indices.contains(idx) ? letters[idx] : "\(idx + 1)")
                            .font(MigiiFont.bold(14))
                            .frame(width: 30, height: 30)
                            .background(borderColor.opacity(chosen == nil ? 0.16 : 0.9))
                            .foregroundColor(chosen != nil && (isCorrect || isChosen) ? .white : MigiiColors.primaryText(for: scheme))
                            .clipShape(Circle())

                        Text(option)
                            .font(MigiiFont.regular(15, scale: store.fontScale))
                            .foregroundColor(MigiiColors.primaryText(for: scheme))
                            .multilineTextAlignment(.leading)

                        Spacer()

                        if chosen != nil {
                            if isCorrect {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(MigiiColors.primaryTeal)
                            } else if isChosen {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(MigiiColors.errorRed)
                            }
                        }
                    }
                    .padding(14)
                    .background(fillColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(borderColor, lineWidth: chosen != nil && (isCorrect || isChosen) ? 1.8 : 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func explanationDrawer(_ q: UnifiedQuestion) -> some View {
        MigiiCard(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(store.L("explanation"), systemImage: "lightbulb.fill")
                        .font(MigiiFont.bold(15))
                        .foregroundColor(payload.course.accentColor)
                    Spacer()
                    if let ruleId = q.ruleCardId, !ruleId.isEmpty {
                        MigiiPillBadge(text: ruleId, color: payload.course.accentColor.opacity(0.15), foreground: payload.course.accentColor)
                    }
                }

                Text(HTMLTextCleaner.markdownAttributed(q.explanation))
                    .font(MigiiFont.regular(14, scale: store.fontScale))
                    .foregroundColor(MigiiColors.primaryText(for: scheme))

                if let script = q.listeningScript, !script.isEmpty {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Transcript")
                            .font(MigiiFont.bold(12))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                        Text(script)
                            .font(MigiiFont.regular(13.5))
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(MigiiColors.elevated(for: scheme))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                if let trans = q.translation, !trans.isEmpty {
                    Text(trans)
                        .font(MigiiFont.italic(13))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                }

                if !q.vocabItems.isEmpty {
                    Divider()
                    ForEach(q.vocabItems) { v in
                        HStack(alignment: .top) {
                            Text("• \(v.word) (\(v.partOfSpeech)):")
                                .font(MigiiFont.bold(13))
                            Text(v.meaning)
                                .font(MigiiFont.regular(13))
                                .foregroundColor(MigiiColors.secondaryText(for: scheme))
                        }
                    }
                }
            }
        }
    }

    private var bottomNavBar: some View {
        HStack(spacing: 12) {
            Button(action: {
                if currentIndex > 0 {
                    audioService.stop()
                    currentIndex -= 1
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .frame(width: 48, height: 48)
                    .background(MigiiColors.card(for: scheme))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(currentIndex == 0)

            let isLast = currentIndex >= payload.questions.count - 1
            MigiiPrimaryButton(
                title: isLast ? (store.language == .vi ? "Hoàn thành" : "Finish") : store.L("continue_btn"),
                icon: isLast ? "checkmark.seal.fill" : "chevron.right",
                tint: payload.course.accentColor
            ) {
                audioService.stop()
                if isLast {
                    store.recordPracticeCompletion(
                        course: payload.course,
                        level: payload.level,
                        kindId: payload.kindId,
                        answeredCount: answeredCount
                    )
                    showSummary = true
                } else {
                    currentIndex += 1
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(MigiiColors.card(for: scheme))
    }
}
