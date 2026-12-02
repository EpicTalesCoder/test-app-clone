// Evidence: NotebookVocabVC / NotebookQuestionsVC / NotebookGrammarVC / DetailNotebookVC
// Port of Migii 3-segment Notebook (Saved Vocab, Wrong Questions, Saved Rules)

import SwiftUI

struct NotebookView: View {
    @EnvironmentObject private var store: MigiiStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let course: ExamCourse

    @State private var segment: Int = 0
    @State private var retryWrongPayload: PracticeSessionPayload? = nil

    var body: some View {
        VStack(spacing: 12) {
            Picker("Notebook", selection: $segment) {
                Text(store.language == .vi ? "Từ vựng" : "Vocab").tag(0)
                Text("\(store.L("wrong_questions")) (\(store.wrongQuestions(for: course).count))").tag(1)
                Text(store.language == .vi ? "Ghi chú" : "Rules").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 8)

            ScrollView {
                VStack(spacing: 10) {
                    if segment == 1 {
                        let wrongs = store.wrongQuestions(for: course)
                        if wrongs.isEmpty {
                            emptyBanner(store.L("no_wrong"))
                        } else {
                            MigiiPrimaryButton(
                                title: store.language == .vi ? "Ôn ngay \(wrongs.count) câu sai" : "Practice \(wrongs.count) Wrong Items",
                                icon: "play.fill",
                                tint: MigiiColors.errorRed
                            ) {
                                retryWrongPayload = PracticeSessionPayload(
                                    title: store.L("wrong_questions"),
                                    course: course,
                                    level: store.selectedLevel(for: course),
                                    kindId: "wrong-notebook",
                                    questions: wrongs.map { $0.question }
                                )
                            }

                            ForEach(wrongs) { rec in
                                MigiiCard(padding: 13) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            MigiiPillBadge(text: "×\(rec.wrongCount)", color: MigiiColors.errorRed)
                                            Text(rec.question.sectionName)
                                                .font(MigiiFont.bold(13))
                                            Spacer()
                                            Button(action: { store.removeWrongQuestion(id: rec.id) }) {
                                                Image(systemName: "trash")
                                                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                            }
                                        }
                                        Text(rec.question.stem)
                                            .font(MigiiFont.bold(14))
                                        Text("✓ \(rec.question.correctOptionText)")
                                            .font(MigiiFont.regular(13))
                                            .foregroundColor(MigiiColors.primaryTeal)
                                    }
                                }
                            }
                        }
                    } else {
                        let kind: NotebookKind = (segment == 0) ? .vocab : .rule
                        let items = store.notebookItems(for: course, kind: kind)
                        if items.isEmpty {
                            emptyBanner(store.language == .vi ? "Chưa có mục nào được lưu" : "No saved items yet")
                        } else {
                            ForEach(items) { item in
                                MigiiCard(padding: 13) {
                                    VStack(alignment: .leading, spacing: 5) {
                                        HStack {
                                            Text(item.title)
                                                .font(MigiiFont.bold(15))
                                            Spacer()
                                            Button(action: { store.toggleNotebookItem(item) }) {
                                                Image(systemName: "bookmark.slash")
                                                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                            }
                                        }
                                        if !item.reading.isEmpty {
                                            Text(item.reading)
                                                .font(MigiiFont.italic(13))
                                                .foregroundColor(course.accentColor)
                                        }
                                        Text(item.meaning)
                                            .font(MigiiFont.regular(13.5))
                                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(MigiiColors.canvas(for: scheme))
        .navigationTitle("\(course.shortName) \(store.L("notebook"))")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(store.language == .vi ? "Đóng" : "Done") { dismiss() }
            }
        }
        .fullScreenCover(item: $retryWrongPayload) { payload in
            PracticeSessionView(payload: payload)
        }
    }

    private func emptyBanner(_ text: String) -> some View {
        MigiiCard {
            HStack {
                Image(systemName: "tray")
                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                Text(text)
                    .font(MigiiFont.regular(14))
                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                Spacer()
            }
        }
    }
}
