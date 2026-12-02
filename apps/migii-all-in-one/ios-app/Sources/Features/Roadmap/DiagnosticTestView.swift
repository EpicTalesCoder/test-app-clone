// Evidence: diagnostic/bank.json (TOEIC) / R1TestVC / RoadmapEntranceVC
// Port of interactive diagnostic assessment generating personalized roadmap

import SwiftUI

struct DiagnosticTestView: View {
    @EnvironmentObject private var store: MigiiStore
    @EnvironmentObject private var audioService: AudioPlayerService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let course: ExamCourse
    let onComplete: (Int) -> Void

    @State private var questions: [UnifiedQuestion] = []
    @State private var index: Int = 0
    @State private var answers: [Int: Int] = [:]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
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
                    Text("\(course.shortName) Diagnostic")
                        .font(MigiiFont.bold(16))
                    Spacer()
                    Text("\(min(index + 1, max(1, questions.count)))/\(max(1, questions.count))")
                        .font(MigiiFont.numeric(14))
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                if questions.indices.contains(index) {
                    let q = questions[index]
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            if q.isListening, let script = q.listeningScript {
                                Button(action: {
                                    audioService.togglePlayPause(text: script, languageCode: course.speechLanguageCode, rate: store.state.preferences.audioRate)
                                }) {
                                    Label(audioService.isPlaying ? "Pause Audio" : "Play Audio", systemImage: audioService.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                        .font(MigiiFont.bold(14))
                                        .padding(12)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(course.accentColor.opacity(0.14))
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                            }

                            Text(q.stem)
                                .font(MigiiFont.bold(16))

                            ForEach(Array(q.options.enumerated()), id: \.offset) { optIdx, opt in
                                let chosen = answers[index] == optIdx
                                Button(action: {
                                    MigiiHaptics.tap()
                                    answers[index] = optIdx
                                }) {
                                    HStack {
                                        Text(opt)
                                            .font(MigiiFont.regular(15))
                                            .foregroundColor(MigiiColors.primaryText(for: scheme))
                                        Spacer()
                                        if chosen {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(course.accentColor)
                                        }
                                    }
                                    .padding(14)
                                    .background(chosen ? course.accentColor.opacity(0.14) : MigiiColors.card(for: scheme))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(chosen ? course.accentColor : MigiiColors.border(for: scheme), lineWidth: 1.5)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(16)
                    }

                    let isLast = index >= questions.count - 1
                    MigiiPrimaryButton(
                        title: isLast ? (store.language == .vi ? "Tạo lộ trình từ kết quả" : "Generate Roadmap") : store.L("continue_btn"),
                        tint: course.accentColor
                    ) {
                        audioService.stop()
                        if isLast {
                            let right = questions.enumerated().filter { answers[$0.offset] == $0.element.correctIndex }.count
                            let pct = Int((Double(right) / Double(max(1, questions.count)) * 100.0).rounded())
                            onComplete(pct)
                            dismiss()
                        } else {
                            index += 1
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .onAppear {
                questions = BundledCatalogLoader.shared.diagnosticQuestions(for: course, language: store.language)
            }
            .onDisappear {
                audioService.stop()
            }
        }
    }
}
