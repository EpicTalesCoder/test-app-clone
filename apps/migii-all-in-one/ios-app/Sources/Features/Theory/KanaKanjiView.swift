// Evidence: json_summary_alphabet.json (51 Kana), json_test.json (142 KanjiVG SVGs), ikanji.txt
// Port of Migii JLPT Alphabet & Kanji Stroke Viewer

import SwiftUI

struct KanaKanjiView: View {
    @EnvironmentObject private var store: MigiiStore
    @EnvironmentObject private var audioService: AudioPlayerService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var mode: Int = 0 // 0 = Kana, 1 = Kanji + SVG strokes
    @State private var searchText: String = ""
    @State private var selectedSVG: KanaStrokeSVG? = nil

    private let loader = BundledCatalogLoader.shared

    var body: some View {
        VStack(spacing: 12) {
            Picker("Mode", selection: $mode) {
                Text("Hiragana / Katakana (51)").tag(0)
                Text("Kanji & SVG Strokes (\(loader.jlptStrokeSVGs.count))").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)

            if mode == 0 {
                ScrollView {
                    let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)
                    LazyVGrid(columns: cols, spacing: 10) {
                        ForEach(loader.jlptKana) { item in
                            Button(action: {
                                MigiiHaptics.tap()
                                audioService.playQuestionAudio(text: item.hiragana, languageCode: "ja-JP", rate: store.state.preferences.audioRate)
                            }) {
                                VStack(spacing: 3) {
                                    Text(item.hiragana)
                                        .font(MigiiFont.bold(20))
                                    Text(item.katakana)
                                        .font(MigiiFont.regular(13))
                                        .foregroundColor(MigiiColors.primaryTeal)
                                    Text(item.romaji)
                                        .font(MigiiFont.regular(11))
                                        .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(MigiiColors.card(for: scheme))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(MigiiColors.border(for: scheme), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            } else {
                TextField(store.language == .vi ? "Tìm Kanji hoặc nghĩa..." : "Search Kanji or meaning...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 16)

                ScrollView {
                    VStack(spacing: 10) {
                        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                        let items = loader.jlptKanjiList.filter {
                            q.isEmpty || $0.character.contains(q) || $0.english.lowercased().contains(q) || $0.vietnameseMnemonic.lowercased().contains(q)
                        }.prefix(80)

                        ForEach(Array(items)) { entry in
                            let matchedSVG = loader.jlptStrokeSVGs.first(where: { $0.word == entry.character })
                            MigiiCard(padding: 12) {
                                HStack(spacing: 12) {
                                    Text(entry.character)
                                        .font(MigiiFont.bold(28))
                                        .frame(width: 48, height: 48)
                                        .background(MigiiColors.primaryTeal.opacity(0.14))
                                        .foregroundColor(MigiiColors.primaryTeal)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(entry.english.capitalized)
                                            .font(MigiiFont.bold(15))
                                        Text(entry.vietnameseMnemonic)
                                            .font(MigiiFont.regular(12.5))
                                            .foregroundColor(MigiiColors.secondaryText(for: scheme))
                                    }

                                    Spacer()

                                    if let svg = matchedSVG {
                                        Button(action: { selectedSVG = svg }) {
                                            Image(systemName: "pencil.and.outline")
                                                .font(.system(size: 18))
                                                .foregroundColor(MigiiColors.primaryTeal)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
        }
        .background(MigiiColors.canvas(for: scheme))
        .navigationTitle(store.L("kana_kanji"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(store.language == .vi ? "Đóng" : "Done") { dismiss() }
            }
        }
        .sheet(item: $selectedSVG) { svgItem in
            NavigationStack {
                VStack(spacing: 18) {
                    Text(svgItem.word)
                        .font(MigiiFont.bold(36))
                    SVGStrokeCanvasView(svgMarkup: svgItem.svg)
                        .frame(width: 220, height: 220)
                        .padding(16)
                        .background(MigiiColors.card(for: scheme))
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    Spacer()
                }
                .padding(24)
                .background(MigiiColors.canvas(for: scheme))
                .navigationTitle("KanjiVG Stroke Order")
                .navigationBarTitleDisplayMode(.inline)
            }
            .presentationDetents([.medium])
        }
    }
}

struct SVGStrokeCanvasView: View {
    let svgMarkup: String

    private var strokePaths: [Path] {
        let pattern = #"d="([^"]+)""#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = svgMarkup as NSString
        let matches = regex.matches(in: svgMarkup, range: NSRange(location: 0, length: ns.length))
        return matches.compactMap { m in
            guard m.numberOfRanges > 1 else { return nil }
            let d = ns.substring(with: m.range(at: 1))
            return SVGPathParser.parse(d)
        }
    }

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 109.0
            context.scaleBy(x: scale, y: scale)
            for path in strokePaths {
                context.stroke(path, with: .color(MigiiColors.primaryTeal), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            }
        }
    }
}

enum SVGPathParser {
    static func parse(_ d: String) -> Path {
        var path = Path()
        var current = CGPoint.zero
        var startPoint = CGPoint.zero

        // Tokenize commands and numbers
        let pattern = #"[MmLlHhVvCcSsQqTtZz]|[-+]?\d*\.?\d+"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return path }
        let ns = d as NSString
        let tokens = regex.matches(in: d, range: NSRange(location: 0, length: ns.length)).map { ns.substring(with: $0.range) }

        var idx = 0
        var cmd: Character = "M"

        func nextNum() -> CGFloat? {
            guard idx < tokens.count, let val = Double(tokens[idx]) else { return nil }
            idx += 1
            return CGFloat(val)
        }

        while idx < tokens.count {
            let tok = tokens[idx]
            if tok.count == 1, let ch = tok.first, ch.isLetter {
                cmd = ch
                idx += 1
                if cmd == "Z" || cmd == "z" {
                    path.closeSubpath()
                    current = startPoint
                }
                continue
            }

            switch cmd {
            case "M", "m":
                guard let x = nextNum(), let y = nextNum() else { break }
                let pt = cmd == "m" ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.move(to: pt)
                current = pt
                startPoint = pt
                cmd = (cmd == "m") ? "l" : "L"
            case "L", "l":
                guard let x = nextNum(), let y = nextNum() else { break }
                let pt = cmd == "l" ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addLine(to: pt)
                current = pt
            case "H", "h":
                guard let x = nextNum() else { break }
                let pt = CGPoint(x: cmd == "h" ? current.x + x : x, y: current.y)
                path.addLine(to: pt)
                current = pt
            case "V", "v":
                guard let y = nextNum() else { break }
                let pt = CGPoint(x: current.x, y: cmd == "v" ? current.y + y : y)
                path.addLine(to: pt)
                current = pt
            case "C", "c":
                guard let x1 = nextNum(), let y1 = nextNum(),
                      let x2 = nextNum(), let y2 = nextNum(),
                      let x = nextNum(), let y = nextNum() else { break }
                let rel = cmd == "c"
                let c1 = rel ? CGPoint(x: current.x + x1, y: current.y + y1) : CGPoint(x: x1, y: y1)
                let c2 = rel ? CGPoint(x: current.x + x2, y: current.y + y2) : CGPoint(x: x2, y: y2)
                let pt = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addCurve(to: pt, control1: c1, control2: c2)
                current = pt
            case "S", "s":
                guard let x2 = nextNum(), let y2 = nextNum(),
                      let x = nextNum(), let y = nextNum() else { break }
                let rel = cmd == "s"
                let c2 = rel ? CGPoint(x: current.x + x2, y: current.y + y2) : CGPoint(x: x2, y: y2)
                let pt = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addQuadCurve(to: pt, control: c2)
                current = pt
            case "Q", "q":
                guard let x1 = nextNum(), let y1 = nextNum(),
                      let x = nextNum(), let y = nextNum() else { break }
                let rel = cmd == "q"
                let c1 = rel ? CGPoint(x: current.x + x1, y: current.y + y1) : CGPoint(x: x1, y: y1)
                let pt = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addQuadCurve(to: pt, control: c1)
                current = pt
            default:
                idx += 1
            }
        }
        return path
    }
}
