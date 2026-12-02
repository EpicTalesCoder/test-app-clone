// Evidence: ExamTabView / ExamPrepareVC / schedule_test_en.json / exam_complete strings
// Port of Migii HSK, JLPT, TOEIC, and TOPIK Mock Exam Hub

import SwiftUI

struct ExamHomeView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme
    let onOpenCourseHub: () -> Void

    @State private var activeExamTemplate: ExamTemplate? = nil
    @State private var selectedHistoryRecord: ExamResultRecord? = nil

    private var templates: [ExamTemplate] {
        BundledCatalogLoader.shared.examTemplates(
            for: store.activeCourse,
            level: store.activeLevel,
            language: store.language
        )
    }

    private var history: [ExamResultRecord] {
        store.examHistory(for: store.activeCourse)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                CourseSwitcherBar(onTapCourse: onOpenCourseHub)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        certificationSpecCard

                        if store.activeCourse == .topik && !BundledCatalogLoader.shared.topikSchedule.isEmpty {
                            topikScheduleSection
                        }

                        Text(store.language == .vi ? "Đề thi mô phỏng" : "Mock Exams")
                            .font(MigiiFont.bold(17))
                            .foregroundColor(MigiiColors.primaryText(for: scheme))

                        ForEach(templates) { tpl in
                            examTemplateCard(tpl)
                        }

                        Text(store.language == .vi ? "Lịch sử thi thử" : "Exam History")
                            .font(MigiiFont.bold(17))
                            .foregroundColor(MigiiColors.primaryText(for: scheme))
                            .padding(.top, 4)

                        if history.isEmpty {
                            MigiiCard {
                                HStack(spacing: 12) {
                                    Image(systemName: "doc.text")
                                        .font(.system(size: 24))
                                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                    Text(store.L("no_exam_history"))
                                        .font(MigiiFont.regular(14))
                                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                    Spacer()
                                }
                            }
                        } else {
                            ForEach(history) { rec in
                                Button(action: {
                                    selectedHistoryRecord = rec
                                }) {
                                    MigiiCard {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(rec.examTitle)
                                                    .font(MigiiFont.bold(15))
                                                    .foregroundColor(MigiiColors.primaryText(for: scheme))
                                                Text("\(rec.level) · \(rec.correctCount)/\(rec.totalCount) · \(rec.date.formatted(date: .abbreviated, time: .shortened))")
                                                    .font(MigiiFont.regular(12))
                                                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                            }
                                            Spacer()
                                            MigiiPillBadge(
                                                text: rec.badgeText,
                                                color: rec.passed ? MigiiColors.primaryTeal : MigiiColors.errorRed
                                            )
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationBarHidden(true)
            .fullScreenCover(item: $activeExamTemplate) { tpl in
                ExamRunnerView(template: tpl)
            }
            .sheet(item: $selectedHistoryRecord) { rec in
                NavigationStack {
                    ExamResultView(result: rec, questions: [], selectedAnswers: [:]) {
                        selectedHistoryRecord = nil
                    }
                }
            }
        }
    }

    private var certificationSpecCard: some View {
        let course = store.activeCourse
        let specText: String = {
            switch course {
            case .jlpt:
                return store.language == .vi
                    ? "Thang điểm 180 · Yêu cầu tổng điểm đạt chuẩn & mỗi kỹ năng ≥ 19/60 (điểm liệt)."
                    : "Scale 0–180 · Pass requires level total threshold AND ≥ 19/60 per section."
            case .hsk:
                return store.language == .vi
                    ? "HSK 1–2: 200đ (đậu ≥120) · HSK 3–6: 300đ (đậu ≥180) · HSKK: 100đ (đậu ≥60)."
                    : "HSK 1–2: 200 max (≥120) · HSK 3–6: 300 max (≥180) · HSKK: 100 max (≥60)."
            case .toeic:
                return store.language == .vi
                    ? "Thang quy đổi 10–990 (Nghe 495 + Đọc 495) kèm phân hạng CEFR A1–C1."
                    : "Scaled 10–990 (Listening 495 + Reading 495) with CEFR A1–C1 band."
            case .topik:
                return store.language == .vi
                    ? "TOPIK I: 200đ (Cấp 1 ≥80, Cấp 2 ≥140) · TOPIK II: 300đ (Cấp 3–6 từ 120–230)."
                    : "TOPIK I: 200 max (L1 ≥80, L2 ≥140) · TOPIK II: 300 max (L3–6: 120–230)."
            }
        }()

        return MigiiCard(padding: 15) {
            HStack(spacing: 12) {
                Image(systemName: "rosette")
                    .font(.system(size: 28))
                    .foregroundColor(course.accentColor)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(course.fullTitle) · \(store.activeLevel)")
                        .font(MigiiFont.bold(16))
                    Text(specText)
                        .font(MigiiFont.regular(12.5))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                }
                Spacer()
            }
        }
    }

    private var topikScheduleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(store.language == .vi ? "Lịch thi TOPIK chính thức" : "Official TOPIK Schedule")
                .font(MigiiFont.bold(15))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(BundledCatalogLoader.shared.topikSchedule) { item in
                        MigiiCard(padding: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(MigiiFont.bold(14))
                                    .foregroundColor(MigiiColors.topikAqua)
                                Text("Exam: \(item.test)")
                                    .font(MigiiFont.bold(12.5))
                                Text("Reg: \(item.register)")
                                    .font(MigiiFont.regular(11.5))
                                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                            }
                            .frame(width: 185, alignment: .leading)
                        }
                    }
                }
            }
        }
    }

    private func examTemplateCard(_ tpl: ExamTemplate) -> some View {
        let best = store.bestScore(for: tpl.id)
        return MigiiCard(padding: 15) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(tpl.title)
                                .font(MigiiFont.bold(16))
                            if tpl.isMiniTest {
                                MigiiPillBadge(text: "MINI", color: MigiiColors.warningAmber)
                            }
                        }
                        Text(tpl.subtitle)
                            .font(MigiiFont.regular(12.5))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                    }
                    Spacer()
                }

                HStack(spacing: 14) {
                    Label("\(tpl.durationMinutes)m", systemImage: "clock")
                    Label("\(tpl.questionCount) Qs", systemImage: "list.number")
                    if let best = best {
                        MigiiPillBadge(
                            text: "Best: \(best.totalScore)/\(best.maxScore)",
                            color: best.passed ? MigiiColors.primaryTeal.opacity(0.16) : MigiiColors.errorRed.opacity(0.16),
                            foreground: best.passed ? MigiiColors.primaryTeal : MigiiColors.errorRed
                        )
                    }
                }
                .font(MigiiFont.regular(12.5))
                .foregroundColor(MigiiColors.secondaryText(for: scheme))

                MigiiPrimaryButton(
                    title: best == nil ? store.L("start_exam") : store.L("retry_btn"),
                    icon: "play.fill",
                    tint: tpl.course.accentColor
                ) {
                    activeExamTemplate = tpl
                }
            }
        }
    }
}
