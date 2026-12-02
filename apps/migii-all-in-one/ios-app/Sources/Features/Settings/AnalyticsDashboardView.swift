// Evidence: user_weekly_process_cell.dart / DGCharts (Migii JLPT) / Charts iOS 16+
// Port of Unified 4-Course Study Analytics & 7-Day Activity Chart

import Charts
import SwiftUI

struct AnalyticsDashboardView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 14) {
            MigiiCard(padding: 15) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(store.language == .vi ? "Tổng quan 4 chứng chỉ" : "4-in-1 Exam Hub")
                            .font(MigiiFont.bold(16))
                        Spacer()
                        MigiiPillBadge(
                            text: "🔥 \(store.currentStreakDays)d streak",
                            color: MigiiColors.warningAmber.opacity(0.18),
                            foreground: MigiiColors.warningDark
                        )
                    }

                    let cols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
                    LazyVGrid(columns: cols, spacing: 10) {
                        ForEach(ExamCourse.allCases) { course in
                            let done = store.totalCompletedQuestions(for: course)
                            let exams = store.examHistory(for: course).count
                            Button(action: {
                                store.activeCourse = course
                            }) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(course.shortName)
                                            .font(MigiiFont.bold(14))
                                            .foregroundColor(course.accentColor)
                                        Spacer()
                                        Text(store.selectedLevel(for: course))
                                            .font(MigiiFont.bold(11))
                                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                    }
                                    Text("\(done) Qs · \(exams) exams")
                                        .font(MigiiFont.regular(12))
                                        .foregroundColor(MigiiColors.primaryText(for: scheme))
                                }
                                .padding(10)
                                .background(store.activeCourse == course ? course.accentColor.opacity(0.14) : MigiiColors.elevated(for: scheme))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(store.activeCourse == course ? course.accentColor : Color.clear, lineWidth: 1.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            MigiiCard(padding: 15) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(store.language == .vi ? "Hoạt động 7 ngày qua" : "7-Day Study Activity")
                        .font(MigiiFont.bold(15))

                    Chart(store.last7DaysActivity()) { point in
                        BarMark(
                            x: .value("Day", point.shortLabel),
                            y: .value("Items", point.count)
                        )
                        .foregroundStyle(store.activeCourse.accentColor.gradient)
                        .cornerRadius(5)
                    }
                    .frame(height: 140)
                }
            }
        }
    }
}
