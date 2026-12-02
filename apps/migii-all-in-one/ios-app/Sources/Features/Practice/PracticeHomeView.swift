// Evidence: PracticeTabView / KindPracticeVC / PreparePracticeVC / PreparePracticeWrongVC
// Port of Migii HSK, JLPT, TOEIC, and TOPIK Practice Home screens

import SwiftUI

struct PracticeHomeView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme
    let onOpenCourseHub: () -> Void
    let onSwitchTab: (MigiiTab) -> Void

    @State private var selectedSkillIndex: Int = 0
    @State private var activeConfigKind: PracticeKindItem? = nil
    @State private var activeSessionPayload: PracticeSessionPayload? = nil
    @State private var showDictionary: Bool = false
    @State private var showTipsSheet: Bool = false

    private var skillGroups: [PracticeSkillGroup] {
        BundledCatalogLoader.shared.skillGroups(
            for: store.activeCourse,
            level: store.activeLevel,
            language: store.language
        )
    }

    private var currentSkillGroup: PracticeSkillGroup? {
        guard !skillGroups.isEmpty else { return nil }
        let safeIdx = min(selectedSkillIndex, skillGroups.count - 1)
        return skillGroups[safeIdx]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                CourseSwitcherBar(onTapCourse: onOpenCourseHub)

                ScrollView {
                    VStack(spacing: 16) {
                        heroBanner
                        quickActionsStrip
                        skillSegmentStrip
                        kindsListSection
                    }
                    .padding(16)
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationBarHidden(true)
            .onChange(of: store.activeCourse) { _ in
                selectedSkillIndex = 0
            }
            .onChange(of: store.activeLevel) { _ in
                selectedSkillIndex = 0
            }
            .sheet(item: $activeConfigKind) { kind in
                PreparePracticeSheet(kind: kind) { count in
                    let qs = BundledCatalogLoader.shared.practiceQuestions(
                        course: kind.course,
                        level: kind.level,
                        kind: kind,
                        count: count,
                        language: store.language
                    )
                    activeSessionPayload = PracticeSessionPayload(
                        title: kind.title,
                        course: kind.course,
                        level: kind.level,
                        kindId: kind.id,
                        questions: qs
                    )
                }
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
            .fullScreenCover(item: $activeSessionPayload) { payload in
                PracticeSessionView(payload: payload)
            }
            .sheet(isPresented: $showDictionary) {
                DictionarySheetView()
            }
            .sheet(isPresented: $showTipsSheet) {
                NavigationStack {
                    TipSectionsListView(course: store.activeCourse)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button(store.language == .vi ? "Đóng" : "Done") { showTipsSheet = false }
                            }
                        }
                }
            }
        }
    }

    private var heroBanner: some View {
        let course = store.activeCourse
        let completed = store.totalCompletedQuestions(for: course)
        let wrongCount = store.wrongQuestions(for: course).count
        return MigiiCard(padding: 16) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        MigiiPillBadge(text: store.activeLevel, color: course.accentColor)
                        MigiiPillBadge(
                            text: "🔥 \(store.currentStreakDays)d",
                            color: MigiiColors.warningAmber.opacity(0.18),
                            foreground: MigiiColors.warningDark
                        )
                    }
                    Text(store.language == .vi ? "Chinh phục \(course.shortName) \(store.activeLevel)" : "Master \(course.shortName) \(store.activeLevel)")
                        .font(MigiiFont.bold(18, scale: store.fontScale))
                        .foregroundColor(MigiiColors.primaryText(for: scheme))
                    Text(store.language == .vi
                         ? "Đã hoàn thành \(completed) câu · \(wrongCount) câu cần ôn"
                         : "\(completed) completed · \(wrongCount) to review")
                        .font(MigiiFont.regular(13, scale: store.fontScale))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                }

                Spacer()

                MigiiProgressRing(
                    progress: min(1.0, Double(completed % 100) / 100.0),
                    tint: course.accentColor,
                    lineWidth: 7,
                    size: 62,
                    centerLabel: "\(completed % 100)%"
                )
            }
        }
    }

    private var quickActionsStrip: some View {
        let wrongs = store.wrongQuestions(for: store.activeCourse)
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                quickChip(
                    title: "\(store.L("wrong_questions")) (\(wrongs.count))",
                    icon: "exclamationmark.triangle.fill",
                    tint: MigiiColors.errorRed
                ) {
                    if !wrongs.isEmpty {
                        activeSessionPayload = PracticeSessionPayload(
                            title: store.L("wrong_questions"),
                            course: store.activeCourse,
                            level: store.activeLevel,
                            kindId: "wrong-review",
                            questions: wrongs.map { $0.question }
                        )
                    } else {
                        onSwitchTab(.theory)
                    }
                }

                quickChip(
                    title: store.L("quick_diagnostic"),
                    icon: "bolt.fill",
                    tint: store.activeCourse.accentColor
                ) {
                    onSwitchTab(.roadmap)
                }

                quickChip(
                    title: store.L("tips_guide"),
                    icon: "lightbulb.fill",
                    tint: MigiiColors.warningAmber
                ) {
                    showTipsSheet = true
                }

                quickChip(
                    title: store.L("dictionary"),
                    icon: "magnifyingglass",
                    tint: MigiiColors.topikBlue
                ) {
                    showDictionary = true
                }
            }
        }
    }

    private func quickChip(title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            MigiiHaptics.tap()
            action()
        }) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(tint)
                Text(title)
                    .font(MigiiFont.bold(12.5))
                    .foregroundColor(MigiiColors.primaryText(for: scheme))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(MigiiColors.card(for: scheme))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(MigiiColors.border(for: scheme), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var skillSegmentStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(skillGroups.enumerated()), id: \.element.id) { idx, group in
                    let isSelected = idx == min(selectedSkillIndex, max(0, skillGroups.count - 1))
                    Button(action: {
                        MigiiHaptics.tap()
                        selectedSkillIndex = idx
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: group.iconName)
                                .font(.system(size: 13, weight: .semibold))
                            Text(group.title)
                                .font(MigiiFont.bold(13))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(isSelected ? store.activeCourse.accentColor : MigiiColors.card(for: scheme))
                        .foregroundColor(isSelected ? .white : MigiiColors.primaryText(for: scheme))
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? Color.clear : MigiiColors.border(for: scheme), lineWidth: 1)
                        )
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var kindsListSection: some View {
        VStack(spacing: 10) {
            if let group = currentSkillGroup {
                ForEach(group.kinds) { kind in
                    let doneCount = store.kindCompletedCount(course: kind.course, level: kind.level, kindId: kind.id)
                    Button(action: {
                        MigiiHaptics.tap()
                        activeConfigKind = kind
                    }) {
                        MigiiCard(padding: 14) {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(store.activeCourse.accentColor.opacity(0.13))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: kind.isListening ? "headphones" : group.iconName)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(store.activeCourse.accentColor)
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(kind.title)
                                        .font(MigiiFont.bold(15, scale: store.fontScale))
                                        .foregroundColor(MigiiColors.primaryText(for: scheme))
                                        .multilineTextAlignment(.leading)
                                    Text(kind.subtitle)
                                        .font(MigiiFont.regular(12.5, scale: store.fontScale))
                                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    if doneCount > 0 {
                                        MigiiPillBadge(
                                            text: "\(doneCount) ✓",
                                            color: store.activeCourse.accentColor.opacity(0.16),
                                            foreground: store.activeCourse.accentColor
                                        )
                                    }
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct PreparePracticeSheet: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let kind: PracticeKindItem
    let onStart: (Int) -> Void

    @State private var selectedCount: Int = 10
    private let counts = [5, 10, 15, 20]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    MigiiPillBadge(text: "\(kind.course.shortName) · \(kind.level)", color: kind.course.accentColor)
                    Text(kind.title)
                        .font(MigiiFont.bold(19))
                        .foregroundColor(MigiiColors.primaryText(for: scheme))
                    if !kind.instructions.isEmpty {
                        Text(kind.instructions)
                            .font(MigiiFont.regular(13))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                            .lineLimit(4)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(store.language == .vi ? "Số lượng câu hỏi" : "Number of questions")
                        .font(MigiiFont.bold(14))
                    HStack(spacing: 10) {
                        ForEach(counts, id: \.self) { cnt in
                            Button(action: {
                                MigiiHaptics.tap()
                                selectedCount = cnt
                            }) {
                                Text("\(cnt)")
                                    .font(MigiiFont.numeric(16))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(selectedCount == cnt ? kind.course.accentColor : MigiiColors.elevated(for: scheme))
                                    .foregroundColor(selectedCount == cnt ? .white : MigiiColors.primaryText(for: scheme))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Spacer()

                MigiiPrimaryButton(
                    title: store.L("start_practice"),
                    icon: "play.fill",
                    tint: kind.course.accentColor
                ) {
                    dismiss()
                    onStart(selectedCount)
                }
            }
            .padding(20)
            .background(MigiiColors.canvas(for: scheme))
            .navigationTitle(store.language == .vi ? "Chuẩn bị luyện tập" : "Practice Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(store.language == .vi ? "Đóng" : "Close") { dismiss() }
                }
            }
        }
        .onAppear {
            selectedCount = counts.contains(kind.questionCountHint) ? kind.questionCountHint : 10
        }
    }
}
