// Evidence: TheoryVC / GeneralTheoryVC / DetailTipsVC / dataExpExam.json / the.json
// Port of Migii Theory Hub (Tips, Rule Cards, Flashcards, Kana/Kanji, Dictionary, Notebook)

import SwiftUI

struct TheoryHomeView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme
    let onOpenCourseHub: () -> Void

    @State private var showDictionary: Bool = false
    @State private var showFlashcards: Bool = false
    @State private var showNotebook: Bool = false
    @State private var showKanaKanji: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                CourseSwitcherBar(onTapCourse: onOpenCourseHub)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        toolsGrid

                        if store.activeCourse == .topik {
                            topikExperiencesPreview
                        }

                        TipSectionsListView(course: store.activeCourse)
                    }
                    .padding(16)
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationBarHidden(true)
            .sheet(isPresented: $showDictionary) {
                DictionarySheetView()
            }
            .sheet(isPresented: $showFlashcards) {
                NavigationStack {
                    FlashcardDeckView(course: store.activeCourse)
                }
            }
            .sheet(isPresented: $showNotebook) {
                NavigationStack {
                    NotebookView(course: store.activeCourse)
                }
            }
            .sheet(isPresented: $showKanaKanji) {
                NavigationStack {
                    KanaKanjiView()
                }
            }
        }
    }

    private var toolsGrid: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 12) {
            toolTile(
                title: store.L("flashcards"),
                subtitle: store.language == .vi ? "Lật thẻ ghi nhớ" : "Swipe & listen",
                icon: "rectangle.stack.fill",
                tint: store.activeCourse.accentColor
            ) {
                showFlashcards = true
            }

            toolTile(
                title: store.L("dictionary"),
                subtitle: "\(store.activeCourse.shortName) Offline + API",
                icon: "magnifyingglass.circle.fill",
                tint: MigiiColors.topikBlue
            ) {
                showDictionary = true
            }

            toolTile(
                title: store.L("notebook"),
                subtitle: "\(store.notebookItems(for: store.activeCourse).count) saved · \(store.wrongQuestions(for: store.activeCourse).count) wrong",
                icon: "bookmark.circle.fill",
                tint: MigiiColors.warningAmber
            ) {
                showNotebook = true
            }

            if store.activeCourse == .jlpt {
                toolTile(
                    title: store.L("kana_kanji"),
                    subtitle: "51 Kana · 142 SVG",
                    icon: "scribble.variable",
                    tint: MigiiColors.errorRed
                ) {
                    showKanaKanji = true
                }
            } else {
                let count = BundledCatalogLoader.shared.tipSections(for: store.activeCourse, language: store.language).count
                toolTile(
                    title: store.L("tips_guide"),
                    subtitle: "\(count) sections",
                    icon: "lightbulb.circle.fill",
                    tint: MigiiColors.primaryMint
                ) {
                    showFlashcards = true
                }
            }
        }
    }

    private func toolTile(title: String, subtitle: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            MigiiHaptics.tap()
            action()
        }) {
            MigiiCard(padding: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 26))
                        .foregroundColor(tint)
                    Text(title)
                        .font(MigiiFont.bold(15))
                        .foregroundColor(MigiiColors.primaryText(for: scheme))
                    Text(subtitle)
                        .font(MigiiFont.regular(12))
                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }

    private var topikExperiencesPreview: some View {
        let reviews = BundledCatalogLoader.shared.topikExperienceReviews(language: store.language)
        return VStack(alignment: .leading, spacing: 10) {
            Text(store.language == .vi ? "Kinh nghiệm thi TOPIK thực tế" : "Candidate Exam Experiences")
                .font(MigiiFont.bold(16))

            ForEach(reviews.prefix(3)) { rev in
                MigiiCard(padding: 13) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(rev.title)
                            .font(MigiiFont.bold(14.5))
                            .foregroundColor(MigiiColors.topikAqua)
                        Text(rev.desc)
                            .font(MigiiFont.regular(13))
                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                            .lineLimit(4)
                    }
                }
            }
        }
    }
}

struct TipSectionsListView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.colorScheme) private var scheme
    let course: ExamCourse

    @State private var searchText: String = ""

    private var sections: [TipSection] {
        let all = BundledCatalogLoader.shared.tipSections(for: course, language: store.language)
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return all }
        return all.filter {
            $0.title.lowercased().contains(q)
            || $0.category.lowercased().contains(q)
            || $0.items.contains(where: { $0.lowercased().contains(q) })
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(store.language == .vi ? "Kiến thức & Mẹo thi \(course.shortName)" : "\(course.shortName) Tips & Grammar Rules")
                    .font(MigiiFont.bold(16))
                Spacer()
                MigiiPillBadge(text: "\(sections.count)", color: course.accentColor)
            }

            TextField(store.language == .vi ? "Tìm mẹo, quy tắc..." : "Filter tips & rules...", text: $searchText)
                .textFieldStyle(.roundedBorder)

            ForEach(sections.prefix(40)) { sec in
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(sec.items.enumerated()), id: \.offset) { _, line in
                            Text(HTMLTextCleaner.markdownAttributed(line))
                                .font(MigiiFont.regular(13.5, scale: store.fontScale))
                                .foregroundColor(MigiiColors.primaryText(for: scheme))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.top, 8)
                } label: {
                    HStack {
                        MigiiPillBadge(text: sec.category, color: course.accentColor.opacity(0.15), foreground: course.accentColor)
                        Text(sec.title)
                            .font(MigiiFont.bold(14))
                            .foregroundColor(MigiiColors.primaryText(for: scheme))
                            .multilineTextAlignment(.leading)
                    }
                }
                .padding(12)
                .background(MigiiColors.card(for: scheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(MigiiColors.border(for: scheme), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
}
