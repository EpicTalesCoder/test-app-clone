// Evidence: PracticeResultVC / complete_practice strings
// Port of Practice completion summary ring & wrong-answer retry actions

import SwiftUI

struct PracticeResultView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme

    let title: String
    let course: ExamCourse
    let correctCount: Int
    let totalCount: Int
    let onRetryWrong: () -> Void
    let onFinish: () -> Void

    private var accuracy: Double {
        guard totalCount > 0 else { return 0 }
        return Double(correctCount) / Double(totalCount)
    }

    var body: some View {
        VStack(spacing: 22) {
            Spacer()

            MigiiProgressRing(
                progress: accuracy,
                tint: course.accentColor,
                lineWidth: 14,
                size: 148,
                centerLabel: "\(Int((accuracy * 100).rounded()))%"
            )

            VStack(spacing: 6) {
                Text(store.language == .vi ? "Hoàn thành luyện tập!" : "Practice Complete!")
                    .font(MigiiFont.bold(22))
                    .foregroundColor(MigiiColors.primaryText(for: scheme))
                Text(title)
                    .font(MigiiFont.regular(14))
                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
            }

            MigiiCard(padding: 16) {
                HStack {
                    statColumn(
                        label: store.language == .vi ? "Chính xác" : "Correct",
                        value: "\(correctCount)/\(totalCount)",
                        color: MigiiColors.primaryTeal
                    )
                    Divider().frame(height: 36)
                    statColumn(
                        label: store.language == .vi ? "Cần ôn lại" : "Wrong",
                        value: "\(max(0, totalCount - correctCount))",
                        color: MigiiColors.errorRed
                    )
                    Divider().frame(height: 36)
                    statColumn(
                        label: "Streak",
                        value: "🔥 \(store.currentStreakDays)d",
                        color: MigiiColors.warningAmber
                    )
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            VStack(spacing: 10) {
                if correctCount < totalCount {
                    MigiiPrimaryButton(
                        title: store.language == .vi ? "Làm lại câu sai" : "Retry Wrong Questions",
                        icon: "arrow.counterclockwise",
                        tint: MigiiColors.warningAmber,
                        action: onRetryWrong
                    )
                }
                MigiiPrimaryButton(
                    title: store.language == .vi ? "Quay lại danh sách" : "Back to Practice",
                    icon: "checkmark",
                    tint: course.accentColor,
                    action: onFinish
                )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MigiiColors.canvas(for: scheme))
    }

    private func statColumn(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(MigiiFont.numeric(18))
                .foregroundColor(color)
            Text(label)
                .font(MigiiFont.regular(12))
                .foregroundColor(MigiiColors.secondaryText(for: scheme))
        }
        .frame(maxWidth: .infinity)
    }
}
