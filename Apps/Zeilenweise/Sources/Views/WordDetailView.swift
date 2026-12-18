import SwiftUI
import PhotoCore

/// Wort-Detail (Platz 1, Entwurf 4-2): Ausschnitt groß, Lesarten mit Sicherheits-Balken, „nehmen“, Begriff erklärt.
struct WordDetailView: View {
    let title: String
    let line: ReadLine
    let word: UncertainWord
    let strip: UIImage?
    let chosen: String?
    let onChoose: (String) -> Void

    @State private var ownReading = ""
    @State private var zoom: CGFloat = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("word.where", title, line.line)).font(Typo.small).foregroundStyle(Ink.accent)
                cutout
                RuleLabel(text: T("word.readings", readings.count))
                VStack(spacing: 0) {
                    ForEach(Array(readings.enumerated()), id: \.element.id) { index, reading in
                        readingRow(reading, primary: chosen.map { $0 == reading.text } ?? (index == 0))
                        Rectangle().fill(Ink.rule).frame(height: 1)
                    }
                }
                if let explanation {
                    explained(explanation)
                }
                ownField
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .deskBackground()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var readings: [WordReading] {
        word.readings.isEmpty ? [WordReading(text: word.text, confidence: "low")] : word.readings
    }

    /// Ausschnitt: Zeilenstreifen groß und mittig, mit zwei Fingern vergrößerbar; Hinweis darunter statt über der Schrift.
    private var cutout: some View {
        VStack(alignment: .trailing, spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Ink.strip)
                if let strip {
                    Image(uiImage: strip)
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(zoom)
                        .gesture(MagnificationGesture().onChanged { zoom = min(4, max(1, $0)) })
                        .padding(8)
                }
            }
            .frame(height: cutoutHeight)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Ink.unsure, style: StrokeStyle(lineWidth: 2, dash: [6, 4])))
            .accessibilityLabel(T("word.a11y.cutout", word.text))
            if strip != nil {
                Text(T("word.zoom")).font(Typo.small).foregroundStyle(Ink.muted)
            }
        }
    }

    /// Höhe nach Seitenverhältnis des Streifens, damit kein leeres Feld entsteht (60–170 pt).
    private var cutoutHeight: CGFloat {
        guard let strip, strip.size.width > 0 else { return 90 }
        let width = UIScreen.main.bounds.width - 36 - 16
        return min(170, max(60, width * strip.size.height / strip.size.width + 16))
    }

    private func readingRow(_ reading: WordReading, primary: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(reading.text).font(Typo.bold(30, .title)).foregroundStyle(Ink.text)
                    .lineLimit(1).minimumScaleFactor(0.6)
                HStack(spacing: 8) {
                    HStack(spacing: 3) {
                        ForEach(0..<5, id: \.self) { i in
                            RoundedRectangle(cornerRadius: 2).fill(i < reading.bars ? Ink.text : Ink.hair).frame(width: 12, height: 10)
                        }
                    }
                    Text(T("word.confidence.\(["high", "medium"].contains(reading.confidence) ? reading.confidence : "low")"))
                        .font(Typo.small).foregroundStyle(Ink.muted)
                        .lineLimit(1).fixedSize()
                }
            }
            Spacer(minLength: 8)
            Button(T("word.take")) { onChoose(reading.text) }
                .buttonStyle(BlockButtonStyle(filled: primary))
                .accessibilityLabel(T("word.take.a11y", reading.text))
        }
        .padding(.vertical, 14)
    }

    private var explanation: (String, String, String?)? {
        if let entry = readings.lazy.compactMap({ Glossary.entry(for: $0.text) }).first ?? Glossary.entry(for: word.text) {
            return (entry.term, entry.meaningText(), entry.todayText())
        }
        if !word.term.isEmpty { return (word.text, word.term, nil) }
        return nil
    }

    private func explained(_ item: (String, String, String?)) -> some View {
        HStack(spacing: 0) {
            Rectangle().fill(Ink.translation).frame(width: 4)
            VStack(alignment: .leading, spacing: 6) {
                RuleLabel(text: T("word.term"))
                Text(item.0).font(Typo.bold(20)).foregroundStyle(Ink.text)
                Text(item.1).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                if let today = item.2, !today.isEmpty {
                    Text(T("dict.today", today)).font(Typo.italic(17)).foregroundStyle(Ink.translation)
                }
            }
            .padding(.leading, 14)
            .padding(.vertical, 4)
        }
    }

    private var ownField: some View {
        HStack {
            TextField(T("word.own"), text: $ownReading)
                .font(Typo.body)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit(takeOwn)
            if !ownReading.trimmingCharacters(in: .whitespaces).isEmpty {
                Button(T("word.take"), action: takeOwn).buttonStyle(BlockButtonStyle(filled: true))
            }
        }
        .padding(12)
        .frame(minHeight: 54)
        .overlay(Rectangle().stroke(Ink.rule, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
    }

    private func takeOwn() {
        let text = ownReading.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        onChoose(text)
    }
}
