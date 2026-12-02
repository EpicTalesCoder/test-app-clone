// Evidence: DetailWordSearchVC / DialogTraTuVC / api.hanzii.net / mazii.net / api.dunno.ai / search.jaemy.net
// Port of Migii cross-app dictionary lookup (Offline + Live EUP APIs)

import SwiftUI

struct DictionarySheetView: View {
    @EnvironmentObject private var store: MigiiStore
    @EnvironmentObject private var audioService: AudioPlayerService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var query: String = ""
    @State private var results: [DictionaryEntry] = []
    @State private var isSearchingOnline: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    TextField(
                        store.language == .vi ? "Nhập từ cần tra (\(store.activeCourse.shortName))..." : "Search \(store.activeCourse.shortName)...",
                        text: $query
                    )
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit { runSearch() }

                    Button(action: runSearch) {
                        Image(systemName: "magnifyingglass")
                            .padding(10)
                            .background(store.activeCourse.accentColor)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                if isSearchingOnline {
                    ProgressView()
                        .padding(.vertical, 6)
                }

                ScrollView {
                    VStack(spacing: 10) {
                        if results.isEmpty {
                            MigiiCard {
                                Text(store.language == .vi
                                     ? "Gợi ý: thử tìm 'approximately', '一', '学习', '도서관' hoặc bật mạng để tra trực tiếp từ từ điển EUP."
                                     : "Try searching 'approximately', '一', '学习', '도서관' or use live EUP dictionary APIs.")
                                    .font(MigiiFont.regular(13.5))
                                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                            }
                        } else {
                            ForEach(results) { item in
                                MigiiCard(padding: 13) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Text(item.headword)
                                                .font(MigiiFont.bold(17))
                                            if !item.reading.isEmpty {
                                                Text("[\(item.reading)]")
                                                    .font(MigiiFont.italic(13))
                                                    .foregroundColor(store.activeCourse.accentColor)
                                            }
                                            Spacer()
                                            Button(action: {
                                                audioService.playQuestionAudio(text: item.headword, languageCode: item.course.speechLanguageCode)
                                            }) {
                                                Image(systemName: "speaker.wave.2")
                                                    .foregroundColor(store.activeCourse.accentColor)
                                            }
                                            Button(action: {
                                                store.toggleNotebookItem(NotebookItem(
                                                    id: item.id,
                                                    course: item.course,
                                                    kind: .vocab,
                                                    title: item.headword,
                                                    reading: item.reading,
                                                    meaning: item.meaning,
                                                    example: item.example,
                                                    createdAt: Date()
                                                ))
                                            }) {
                                                Image(systemName: store.isSavedInNotebook(id: item.id) ? "bookmark.fill" : "bookmark")
                                                    .foregroundColor(MigiiColors.warningAmber)
                                            }
                                        }
                                        Text(item.meaning)
                                            .font(MigiiFont.regular(14))
                                        Text(item.sourceLabel)
                                            .font(MigiiFont.regular(11))
                                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .background(MigiiColors.canvas(for: scheme))
            .navigationTitle("\(store.activeCourse.shortName) \(store.L("dictionary"))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(store.language == .vi ? "Đóng" : "Done") { dismiss() }
                }
            }
        }
    }

    private func runSearch() {
        let local = BundledCatalogLoader.shared.localDictionarySearch(
            course: store.activeCourse,
            query: query,
            language: store.language
        )
        results = local

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isSearchingOnline = true
        Task {
            let remote = await MigiiAPIClient.shared.lookupDictionaryRemote(course: store.activeCourse, query: trimmed)
            await MainActor.run {
                isSearchingOnline = false
                if !remote.isEmpty {
                    results = remote + local
                }
            }
        }
    }
}
