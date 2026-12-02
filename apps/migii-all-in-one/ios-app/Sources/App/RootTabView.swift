// Evidence: PracticeTabView, ExamTabView, RoadmapTabView, TheoryVC, SettingsTabView across all 4 Migii binaries
// Port of TabBarVC (JLPT) + HomeVC (HSK/TOEIC) + router.dart (TOPIK)

import SwiftUI

enum MigiiTab: Int, CaseIterable {
    case practice
    case exam
    case roadmap
    case theory
    case settings
}

struct RootTabView: View {
    @EnvironmentObject private var store: MigiiStore
    @State private var selectedTab: MigiiTab = .practice
    @State private var showCourseHub: Bool = false

    var body: some View {
        TabView(selection: $selectedTab) {
            PracticeHomeView(
                onOpenCourseHub: { showCourseHub = true },
                onSwitchTab: { selectedTab = $0 }
            )
            .tabItem {
                Label(store.L("tab_practice"), systemImage: "square.grid.2x2.fill")
            }
            .tag(MigiiTab.practice)

            ExamHomeView(onOpenCourseHub: { showCourseHub = true })
                .tabItem {
                    Label(store.L("tab_exam"), systemImage: "doc.text.magnifyingglass")
                }
                .tag(MigiiTab.exam)

            RoadmapHomeView(
                onOpenCourseHub: { showCourseHub = true },
                onSwitchTab: { selectedTab = $0 }
            )
            .tabItem {
                Label(store.L("tab_roadmap"), systemImage: "map.fill")
            }
            .tag(MigiiTab.roadmap)

            TheoryHomeView(onOpenCourseHub: { showCourseHub = true })
                .tabItem {
                    Label(store.L("tab_theory"), systemImage: "books.vertical.fill")
                }
                .tag(MigiiTab.theory)

            SettingsHomeView(onOpenCourseHub: { showCourseHub = true })
                .tabItem {
                    Label(store.L("tab_settings"), systemImage: "gearshape.fill")
                }
                .tag(MigiiTab.settings)
        }
        .tint(store.activeCourse.accentColor)
        .sheet(isPresented: $showCourseHub) {
            CourseHubSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}

struct CourseSwitcherBar: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme
    let onTapCourse: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: {
                MigiiHaptics.tap()
                onTapCourse()
            }) {
                HStack(spacing: 8) {
                    Text(store.activeCourse.badgeText)
                        .font(MigiiFont.bold(12))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(store.activeCourse.accentColor)
                        .foregroundColor(.white)
                        .clipShape(Capsule())

                    VStack(alignment: .leading, spacing: 1) {
                        Text(store.activeCourse.fullTitle)
                            .font(MigiiFont.bold(15, scale: store.fontScale))
                            .foregroundColor(MigiiColors.primaryText(for: scheme))
                        Text(store.language == .vi ? store.activeCourse.languageLabelVi : store.activeCourse.languageLabelEn)
                            .font(MigiiFont.regular(11))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                    }

                    Image(systemName: "chevron.down.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(store.activeCourse.accentColor)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            Menu {
                ForEach(store.activeCourse.availableLevels, id: \.self) { lvl in
                    Button(action: {
                        MigiiHaptics.tap()
                        store.setLevel(lvl, for: store.activeCourse)
                    }) {
                        HStack {
                            Text(lvl)
                            if store.activeLevel == lvl {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(store.activeLevel)
                        .font(MigiiFont.bold(13))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10, weight: .bold))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(store.activeCourse.accentColor.opacity(0.14))
                .foregroundColor(store.activeCourse.accentColor)
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(MigiiColors.card(for: scheme))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(MigiiColors.border(for: scheme)),
            alignment: .bottom
        )
    }
}

struct CourseHubSheet: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(ExamCourse.allCases) { course in
                        let isSelected = store.activeCourse == course
                        Button(action: {
                            store.activeCourse = course
                            dismiss()
                        }) {
                            MigiiCard {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(course.accentColor.opacity(0.15))
                                            .frame(width: 56, height: 56)
                                        Text(course.badgeText)
                                            .font(MigiiFont.bold(15))
                                            .foregroundColor(course.accentColor)
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 6) {
                                            Text(course.fullTitle)
                                                .font(MigiiFont.bold(16))
                                                .foregroundColor(MigiiColors.primaryText(for: scheme))
                                            if isSelected {
                                                MigiiPillBadge(
                                                    text: store.language == .vi ? "Đang chọn" : "Active",
                                                    color: course.accentColor
                                                )
                                            }
                                        }
                                        Text("\(store.selectedLevel(for: course)) · \(store.language == .vi ? course.languageLabelVi : course.languageLabelEn)")
                                            .font(MigiiFont.regular(13))
                                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                        Text(courseSummary(course))
                                            .font(MigiiFont.regular(12))
                                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                    }

                                    Spacer()

                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "chevron.right")
                                        .foregroundColor(isSelected ? course.accentColor : MigiiColors.secondaryText(for: scheme))
                                }
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(isSelected ? course.accentColor : Color.clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationTitle(store.L("switch_course"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(store.language == .vi ? "Đóng" : "Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func courseSummary(_ course: ExamCourse) -> String {
        let done = store.totalCompletedQuestions(for: course)
        let exams = store.examHistory(for: course).count
        return store.language == .vi
            ? "\(done) câu đã luyện · \(exams) bài thi"
            : "\(done) practiced · \(exams) exams"
    }
}
