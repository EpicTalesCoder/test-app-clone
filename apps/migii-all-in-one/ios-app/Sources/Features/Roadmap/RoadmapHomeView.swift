// Evidence: RoadmapTabView / RoadmapEntranceVC / R1GoalVC / R1PlanVC / model/roadmap/*
// Port of Migii 30/45/60/90-day Study Roadmap + Diagnostic Entrance Test launcher

import SwiftUI

struct RoadmapHomeView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme
    let onOpenCourseHub: () -> Void
    let onSwitchTab: (MigiiTab) -> Void

    @State private var selectedDuration: Int = 30
    @State private var targetLevel: String = ""
    @State private var showDiagnostic: Bool = false

    private var activePlan: RoadmapPlan? {
        store.roadmap(for: store.activeCourse)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                CourseSwitcherBar(onTapCourse: onOpenCourseHub)

                ScrollView {
                    VStack(spacing: 16) {
                        if let plan = activePlan {
                            activeRoadmapHeader(plan)
                            tasksTimeline(plan)
                        } else {
                            setupRoadmapCard
                        }
                    }
                    .padding(16)
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationBarHidden(true)
            .onAppear {
                targetLevel = store.activeLevel
            }
            .onChange(of: store.activeCourse) { _ in
                targetLevel = store.activeLevel
            }
            .fullScreenCover(isPresented: $showDiagnostic) {
                DiagnosticTestView(course: store.activeCourse) { scorePercent in
                    let chosenLevel = targetLevel.isEmpty ? store.activeLevel : targetLevel
                    store.createRoadmap(
                        for: store.activeCourse,
                        targetLevel: chosenLevel,
                        durationDays: selectedDuration,
                        diagnosticPercent: scorePercent
                    )
                }
            }
        }
    }

    private var setupRoadmapCard: some View {
        let course = store.activeCourse
        return VStack(spacing: 16) {
            MigiiCard(padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    MigiiPillBadge(text: course.fullTitle, color: course.accentColor)
                    Text(store.language == .vi
                         ? "Xây dựng lộ trình chinh phục \(course.shortName)"
                         : "Build Your \(course.shortName) Study Roadmap")
                        .font(MigiiFont.bold(20))
                    Text(store.language == .vi
                         ? "Chọn mục tiêu và làm bài kiểm tra chẩn đoán nhanh để cá nhân hóa lịch học hàng ngày."
                         : "Select your target level or take a quick diagnostic test to generate your daily schedule.")
                        .font(MigiiFont.regular(13.5))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(store.language == .vi ? "Mục tiêu" : "Target Level")
                            .font(MigiiFont.bold(13.5))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(course.availableLevels, id: \.self) { lvl in
                                    let sel = (targetLevel.isEmpty ? store.activeLevel : targetLevel) == lvl
                                    Button(lvl) {
                                        targetLevel = lvl
                                    }
                                    .font(MigiiFont.bold(13))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(sel ? course.accentColor : MigiiColors.elevated(for: scheme))
                                    .foregroundColor(sel ? .white : MigiiColors.primaryText(for: scheme))
                                    .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(store.language == .vi ? "Thời gian (ngày)" : "Duration (days)")
                            .font(MigiiFont.bold(13.5))
                        HStack(spacing: 8) {
                            ForEach([30, 45, 60, 90], id: \.self) { days in
                                Button("\(days)d") {
                                    selectedDuration = days
                                }
                                .font(MigiiFont.numeric(14))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(selectedDuration == days ? course.accentColor : MigiiColors.elevated(for: scheme))
                                .foregroundColor(selectedDuration == days ? .white : MigiiColors.primaryText(for: scheme))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }
                    }

                    MigiiPrimaryButton(
                        title: store.language == .vi ? "Làm kiểm tra đầu vào" : "Take Diagnostic Test",
                        icon: "bolt.fill",
                        tint: course.accentColor
                    ) {
                        showDiagnostic = true
                    }

                    Button(action: {
                        let lvl = targetLevel.isEmpty ? store.activeLevel : targetLevel
                        store.createRoadmap(for: course, targetLevel: lvl, durationDays: selectedDuration, diagnosticPercent: nil)
                    }) {
                        Text(store.language == .vi ? "Tạo nhanh lộ trình không cần thi thử" : "Create Roadmap Directly")
                            .font(MigiiFont.bold(14))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .foregroundColor(course.accentColor)
                    }
                }
            }
        }
    }

    private func activeRoadmapHeader(_ plan: RoadmapPlan) -> some View {
        MigiiCard(padding: 16) {
            HStack(spacing: 14) {
                MigiiProgressRing(
                    progress: plan.completionRatio,
                    tint: plan.course.accentColor,
                    lineWidth: 8,
                    size: 68,
                    centerLabel: "\(Int((plan.completionRatio * 100).rounded()))%"
                )

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("\(plan.course.shortName) \(plan.targetLevel)")
                            .font(MigiiFont.bold(17))
                        MigiiPillBadge(text: "\(plan.durationDays)d", color: plan.course.accentColor)
                    }
                    if let diag = plan.diagnosticScorePercent {
                        Text(store.language == .vi ? "Điểm đầu vào: \(diag)%" : "Diagnostic: \(diag)%")
                            .font(MigiiFont.regular(12.5))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                    }
                    let done = plan.tasks.filter { $0.isCompleted }.count
                    Text("\(done)/\(plan.tasks.count) " + (store.language == .vi ? "nhiệm vụ hoàn thành" : "tasks completed"))
                        .font(MigiiFont.regular(13))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                }

                Spacer()

                Button(action: {
                    store.deleteRoadmap(for: plan.course)
                }) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                }
            }
        }
    }

    private func tasksTimeline(_ plan: RoadmapPlan) -> some View {
        VStack(spacing: 10) {
            ForEach(plan.tasks) { task in
                MigiiCard(padding: 13) {
                    HStack(spacing: 12) {
                        Button(action: {
                            MigiiHaptics.tap()
                            store.toggleRoadmapTask(course: plan.course, taskId: task.id)
                        }) {
                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 24))
                                .foregroundColor(task.isCompleted ? plan.course.accentColor : MigiiColors.secondaryText(for: scheme))
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(task.title)
                                .font(MigiiFont.bold(14.5))
                                .strikethrough(task.isCompleted)
                            Text(task.detail)
                                .font(MigiiFont.regular(12.5))
                                .foregroundColor(MigiiColors.secondaryText(for: scheme))
                        }

                        Spacer()

                        Button(action: {
                            switch task.taskType {
                            case .practice: onSwitchTab(.practice)
                            case .miniExam: onSwitchTab(.exam)
                            case .theory, .flashcard: onSwitchTab(.theory)
                            }
                        }) {
                            Image(systemName: "arrow.up.right.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(plan.course.accentColor.opacity(0.85))
                        }
                    }
                }
            }
        }
    }
}
