// Evidence: ExamResultVC / ExamAnswerDetailVC / score_report_chart.dart
// Port of scaled certification score report with native iOS 16 Swift Charts & answer review

import Charts
import SwiftUI

struct ExamResultView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme

    let result: ExamResultRecord
    let questions: [UnifiedQuestion]
    let selectedAnswers: [Int: Int]
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MigiiCard(padding: 18) {
                    VStack(spacing: 12) {
                        MigiiPillBadge(
                            text: result.badgeText,
                            color: result.passed ? MigiiColors.primaryTeal : MigiiColors.errorRed
                        )

                        Text("\(result.totalScore) / \(result.maxScore)")
                            .font(MigiiFont.numeric(34))
                            .foregroundColor(result.passed ? MigiiColors.primaryTeal : MigiiColors.errorRed)

                        Text(result.examTitle)
                            .font(MigiiFont.bold(16))

                        Text("\(result.correctCount)/\(result.totalCount) correct · \(result.durationSeconds / 60)m \(result.durationSeconds % 60)s")
                            .font(MigiiFont.regular(13))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                    }
                    .frame(maxWidth: .infinity)
                }

                if !result.sectionScores.isEmpty {
                    MigiiCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(store.language == .vi ? "Phân tích theo kỹ năng" : "Section Breakdown")
                                .font(MigiiFont.bold(15))

                            Chart(result.sectionScores) { sec in
                                BarMark(
                                    x: .value("Section", sec.name),
                                    y: .value("Score", sec.scaledScore)
                                )
                                .foregroundStyle(result.course.accentColor.gradient)
                                .cornerRadius(6)
                            }
                            .frame(height: 170)

                            ForEach(result.sectionScores) { sec in
                                HStack {
                                    Text(sec.name)
                                        .font(MigiiFont.bold(13.5))
                                    Spacer()
                                    Text("\(sec.correct)/\(sec.total) (\(sec.scaledScore)/\(sec.maxScaledScore))")
                                        .font(MigiiFont.numeric(13.5))
                                        .foregroundColor(result.course.accentColor)
                                }
                            }
                        }
                    }
                }

                if !questions.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(store.language == .vi ? "Chi tiết đáp án" : "Answer Review")
                            .font(MigiiFont.bold(16))

                        ForEach(Array(questions.enumerated()), id: \.element.id) { idx, q in
                            let chosen = selectedAnswers[idx]
                            let isRight = chosen == q.correctIndex
                            MigiiCard(padding: 13) {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text("#\(idx + 1) · \(q.sectionName)")
                                            .font(MigiiFont.bold(13))
                                        Spacer()
                                        Image(systemName: isRight ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .foregroundColor(isRight ? MigiiColors.primaryTeal : MigiiColors.errorRed)
                                    }
                                    Text(q.stem)
                                        .font(MigiiFont.regular(13.5))
                                    Text("✓ \(q.correctOptionText)")
                                        .font(MigiiFont.bold(13))
                                        .foregroundColor(MigiiColors.primaryTeal)
                                    Text(HTMLTextCleaner.plainText(from: q.explanation))
                                        .font(MigiiFont.regular(12.5))
                                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                }
                            }
                        }
                    }
                }

                MigiiPrimaryButton(
                    title: store.language == .vi ? "Hoàn tất" : "Done",
                    icon: "checkmark",
                    tint: result.course.accentColor,
                    action: onClose
                )
            }
            .padding(16)
        }
        .background(MigiiColors.canvas(for: scheme))
        .navigationTitle(store.language == .vi ? "Kết quả bài thi" : "Exam Result")
        .navigationBarTitleDisplayMode(.inline)
    }
}
