// Evidence: FlashCardVC / FlashCardHanTuVC / Koloda.framework / flash_card.dart
// Port of flippable flashcard deck with speech playback and Known/Review counters

import SwiftUI

struct FlashcardDeckView: View {
    @EnvironmentObject private var store: MigiiStore
    @EnvironmentObject private var audioService: AudioPlayerService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let course: ExamCourse

    @State private var cards: [NotebookItem] = []
    @State private var index: Int = 0
    @State private var isFlipped: Bool = false
    @State private var knownCount: Int = 0
    @State private var reviewAgainCount: Int = 0

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                MigiiPillBadge(text: "✓ \(knownCount)", color: MigiiColors.primaryTeal)
                Spacer()
                Text("\(min(index + 1, max(1, cards.count))) / \(max(1, cards.count))")
                    .font(MigiiFont.numeric(15))
                Spacer()
                MigiiPillBadge(text: "↻ \(reviewAgainCount)", color: MigiiColors.warningAmber)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            if cards.indices.contains(index) {
                let card = cards[index]
                Spacer()

                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                        isFlipped.toggle()
                    }
                    MigiiHaptics.tap()
                }) {
                    MigiiCard(padding: 24, cornerRadius: 24) {
                        VStack(spacing: 14) {
                            HStack {
                                MigiiPillBadge(text: course.shortName, color: course.accentColor)
                                Spacer()
                                Button(action: {
                                    audioService.playQuestionAudio(
                                        text: card.title,
                                        languageCode: course.speechLanguageCode,
                                        rate: store.state.preferences.audioRate
                                    )
                                }) {
                                    Image(systemName: "speaker.wave.2.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(course.accentColor)
                                }
                                Button(action: {
                                    store.toggleNotebookItem(card)
                                }) {
                                    Image(systemName: store.isSavedInNotebook(id: card.id) ? "bookmark.fill" : "bookmark")
                                        .font(.system(size: 20))
                                        .foregroundColor(MigiiColors.warningAmber)
                                }
                            }

                            Spacer()

                            Text(card.title)
                                .font(MigiiFont.bold(30))
                                .foregroundColor(MigiiColors.primaryText(for: scheme))
                                .multilineTextAlignment(.center)

                            if isFlipped {
                                Divider()
                                if !card.reading.isEmpty {
                                    Text(card.reading)
                                        .font(MigiiFont.italic(16))
                                        .foregroundColor(course.accentColor)
                                }
                                Text(card.meaning)
                                    .font(MigiiFont.bold(17))
                                    .multilineTextAlignment(.center)
                                if let ex = card.example, !ex.isEmpty {
                                    Text(ex)
                                        .font(MigiiFont.regular(13.5))
                                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                        .multilineTextAlignment(.center)
                                }
                            } else {
                                Text(store.language == .vi ? "Chạm để xem nghĩa" : "Tap card to reveal")
                                    .font(MigiiFont.regular(13))
                                    .foregroundColor(MigiiColors.secondaryText(for: scheme))
                            }

                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 310)
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)

                Spacer()

                HStack(spacing: 12) {
                    MigiiPrimaryButton(
                        title: store.language == .vi ? "Học lại" : "Study Again",
                        icon: "arrow.counterclockwise",
                        tint: MigiiColors.warningAmber
                    ) {
                        reviewAgainCount += 1
                        advanceCard()
                    }
                    MigiiPrimaryButton(
                        title: store.language == .vi ? "Đã nhớ" : "Mastered",
                        icon: "checkmark",
                        tint: course.accentColor
                    ) {
                        knownCount += 1
                        advanceCard()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .background(MigiiColors.canvas(for: scheme))
        .navigationTitle("\(course.shortName) Flashcards")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(store.language == .vi ? "Đóng" : "Done") { dismiss() }
            }
        }
        .onAppear {
            cards = BundledCatalogLoader.shared.flashcards(for: course, language: store.language)
        }
        .onDisappear {
            audioService.stop()
        }
    }

    private func advanceCard() {
        isFlipped = false
        if index + 1 < cards.count {
            index += 1
        } else {
            index = 0
        }
    }
}
