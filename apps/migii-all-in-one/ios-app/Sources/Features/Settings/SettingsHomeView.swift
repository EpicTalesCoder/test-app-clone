// Evidence: SettingsTabView / setting_language_cell / setting_theme_cell / setting_font_size_cell / user_weekly_process_cell
// Port of Migii Settings + Unified 4-Course Analytics Dashboard

import SwiftUI

struct SettingsHomeView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme
    let onOpenCourseHub: () -> Void

    @State private var showResetConfirm: Bool = false
    @State private var showDataInspector: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                CourseSwitcherBar(onTapCourse: onOpenCourseHub)

                ScrollView {
                    VStack(spacing: 16) {
                        AnalyticsDashboardView()

                        preferencesCard
                        notificationsCard
                        offlineDataCard
                    }
                    .padding(16)
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationBarHidden(true)
            .alert(
                store.language == .vi ? "Xóa tiến độ \(store.activeCourse.shortName)?" : "Reset \(store.activeCourse.shortName) Progress?",
                isPresented: $showResetConfirm
            ) {
                Button(store.language == .vi ? "Hủy" : "Cancel", role: .cancel) {}
                Button(store.language == .vi ? "Xóa" : "Reset", role: .destructive) {
                    store.resetCourse(store.activeCourse)
                }
            }
            .sheet(isPresented: $showDataInspector) {
                OfflineDataInspectorSheet()
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var preferencesCard: some View {
        MigiiCard(padding: 15) {
            VStack(alignment: .leading, spacing: 14) {
                Text(store.language == .vi ? "Tùy chỉnh giao diện" : "Display & Audio")
                    .font(MigiiFont.bold(16))

                HStack {
                    Text(store.language == .vi ? "Ngôn ngữ" : "Language")
                        .font(MigiiFont.regular(14.5))
                    Spacer()
                    Picker("Language", selection: $store.state.preferences.language) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 190)
                }

                HStack {
                    Text(store.language == .vi ? "Giao diện" : "Theme")
                        .font(MigiiFont.regular(14.5))
                    Spacer()
                    Picker("Theme", selection: $store.state.preferences.themeMode) {
                        Text(store.language == .vi ? "Hệ thống" : "Auto").tag(ThemePreference.system)
                        Text(store.language == .vi ? "Sáng" : "Light").tag(ThemePreference.light)
                        Text(store.language == .vi ? "Tối" : "Dark").tag(ThemePreference.dark)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 210)
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(store.language == .vi ? "Cỡ chữ" : "Font Scale")
                            .font(MigiiFont.regular(14.5))
                        Spacer()
                        Text("\(String(format: "%.2gx", store.state.preferences.fontScale))")
                            .font(MigiiFont.numeric(14))
                            .foregroundColor(store.activeCourse.accentColor)
                    }
                    HStack(spacing: 8) {
                        ForEach([0.9, 1.0, 1.15, 1.3], id: \.self) { scale in
                            Button("\(String(format: "%.2gx", scale))") {
                                store.state.preferences.fontScale = scale
                            }
                            .font(MigiiFont.bold(12.5))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(abs(store.state.preferences.fontScale - scale) < 0.02 ? store.activeCourse.accentColor : MigiiColors.elevated(for: scheme))
                            .foregroundColor(abs(store.state.preferences.fontScale - scale) < 0.02 ? .white : MigiiColors.primaryText(for: scheme))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                    }
                }

                HStack {
                    Text(store.language == .vi ? "Tốc độ nghe" : "Audio Speed")
                        .font(MigiiFont.regular(14.5))
                    Spacer()
                    ForEach([0.75, 1.0, 1.25], id: \.self) { rate in
                        Button("\(String(format: "%.2gx", rate))") {
                            store.state.preferences.audioRate = rate
                        }
                        .font(MigiiFont.bold(12.5))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(abs(store.state.preferences.audioRate - rate) < 0.02 ? store.activeCourse.accentColor : MigiiColors.elevated(for: scheme))
                        .foregroundColor(abs(store.state.preferences.audioRate - rate) < 0.02 ? .white : MigiiColors.primaryText(for: scheme))
                        .clipShape(Capsule())
                    }
                }
            }
        }
    }

    private var notificationsCard: some View {
        MigiiCard(padding: 15) {
            VStack(alignment: .leading, spacing: 10) {
                Toggle(isOn: Binding(
                    get: { store.state.preferences.reminderEnabled },
                    set: { enabled in
                        store.updateDailyReminder(
                            enabled: enabled,
                            hour: store.state.preferences.reminderHour,
                            minute: store.state.preferences.reminderMinute
                        )
                    }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.language == .vi ? "Nhắc nhở học hàng ngày" : "Daily Study Reminder")
                            .font(MigiiFont.bold(15))
                        Text(String(format: "%02d:%02d", store.state.preferences.reminderHour, store.state.preferences.reminderMinute))
                            .font(MigiiFont.regular(12.5))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                    }
                }
                .tint(store.activeCourse.accentColor)
            }
        }
    }

    private var offlineDataCard: some View {
        MigiiCard(padding: 15) {
            VStack(spacing: 12) {
                Button(action: { showDataInspector = true }) {
                    HStack {
                        Label(
                            store.language == .vi ? "Dữ liệu gốc đã tích hợp (4 App)" : "Bundled Original Datasets (4 Apps)",
                            systemImage: "internaldrive.fill"
                        )
                        .font(MigiiFont.bold(14.5))
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                }
                .buttonStyle(.plain)

                Divider()

                Button(role: .destructive, action: { showResetConfirm = true }) {
                    HStack {
                        Label(
                            store.language == .vi ? "Đặt lại dữ liệu \(store.activeCourse.shortName)" : "Reset \(store.activeCourse.shortName) Data",
                            systemImage: "trash"
                        )
                        .font(MigiiFont.bold(14.5))
                        Spacer()
                    }
                }
            }
        }
    }
}

struct OfflineDataInspectorSheet: View {
    @Environment(\.dismiss) private var dismiss
    private let loader = BundledCatalogLoader.shared

    var body: some View {
        NavigationStack {
            List {
                Section("Migii HSK (2.0.7)") {
                    row("HSK Levels", "\(loader.hskLevels.count)")
                    row("HSKK Speaking Levels", "\(loader.hskkLevels.count)")
                    row("Flashcards", "\(BundledQuestionBank.hskCoreFlashcards(language: .vi).count)")
                }
                Section("Migii JLPT (6.3.1)") {
                    row("Levels (N1–N5)", "\(loader.jlptTreeVi.count)")
                    row("Hiragana / Katakana", "\(loader.jlptKana.count)")
                    row("KanjiVG Stroke SVGs", "\(loader.jlptStrokeSVGs.count)")
                    row("iKanji Mnemonics", "\(loader.jlptKanjiList.count)")
                }
                Section("Migii TOEIC® (2.0.0)") {
                    row("Bundled Questions (P1–P7)", "\(loader.toeicQuestions.count)")
                    row("Detailed Explanations", "\(loader.toeicExplanations.count)")
                    row("Passage Items", "\(loader.toeicPassageItems.count)")
                    row("Grammar/Strategy Rule Cards", "\(loader.toeicRuleCards.count)")
                    row("Diagnostic Questions", "\(loader.toeicDiagnosticBank?.cau.count ?? 0)")
                }
                Section("Migii TOPIK (1.8.32)") {
                    row("TOPIK Sections (I / II / EPS)", "\(loader.topikSections.count)")
                    row("Official Exam Schedules", "\(loader.topikSchedule.count)")
                    row("Candidate Reviews (VI)", "\(loader.topikExperienceReviews(language: .vi).count)")
                }
            }
            .navigationTitle("Bundled Evidence Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .font(MigiiFont.numeric(14))
                .foregroundColor(MigiiColors.primaryTeal)
        }
    }
}
