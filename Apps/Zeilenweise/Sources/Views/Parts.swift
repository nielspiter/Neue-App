import SwiftUI

/// Einfaches Umbrechen nebeneinander (wie Fließtext).
struct FlowTabs: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0 && x + size.width > width { x = 0; y += row + spacing; row = 0 }
            x += size.width + spacing
            row = max(row, size.height)
        }
        return CGSize(width: width, height: y + row)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, row: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x > bounds.minX && x + size.width > bounds.maxX { x = bounds.minX; y += row + spacing; row = 0 }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            row = max(row, size.height)
        }
    }
}

/// Suchfeld für Wörterbuch und Mappe.
struct SearchField: View {
    let title: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            TextField(title, text: $text, prompt: Text(title).foregroundStyle(Ink.muted))
                .font(Typo.body)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Ink.muted).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("dict.clear"))
            }
        }
        .padding(.leading, 18)
        .padding(.trailing, text.isEmpty ? 18 : 2)
        .frame(minHeight: 48)
        .background(Ink.hair, in: Capsule())
    }
}

/// Schalter als Pille: gewählt in der Akzentfarbe gefüllt, sonst grau.
struct PillLabel: View {
    let title: String
    let selected: Bool
    /// Öffnet eine Auswahl (kleiner Pfeil).
    var opens = false

    var body: some View {
        HStack(spacing: 8) {
            Text(title).font(Typo.bold(16, .callout)).lineLimit(1).minimumScaleFactor(0.7)
            if opens { Image(systemName: "chevron.up.chevron.down").font(Typo.bold(11, .callout)).accessibilityHidden(true) }
        }
        .foregroundStyle(selected ? Color.white : Ink.text)
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
        .background(selected ? Ink.accent : Ink.hair, in: Capsule())
        .contentShape(Capsule())
    }
}

/// Druckschrift-Zeile mit markierten Wörtern: gepunktet auf zartem Bernstein = unsicher, durchgezogen = entschieden (nicht nur Farbe). Mit `onWord`
/// lassen sie sich antippen.
struct MarkedLineText: View {
    let text: String
    var marks: [WordMark] = []
    let font: Font
    var color: Color = Ink.text
    /// Alles in einer Zeile, auch wenn es zu breit wird (für `ViewThatFits`).
    var isSingle = false
    var onWord: ((UncertainWord) -> Void)? = nil
    /// Wie `onWord`, meldet den Platz in `marks`.
    var onMark: ((Int) -> Void)? = nil

    private var canOpen: Bool { onWord != nil || onMark != nil }

    var body: some View {
        Text(attributed)
            .font(font)
            .foregroundStyle(color)
            .tint(color)
            .lineLimit(isSingle ? 1 : nil)
            .fixedSize(horizontal: isSingle, vertical: true)
            .environment(\.openURL, OpenURLAction { url in
                guard canOpen, let index = Int(url.lastPathComponent), marks.indices.contains(index) else { return .discarded }
                onWord?(marks[index].word)
                onMark?(index)
                return .handled
            })
    }

    private var attributed: AttributedString {
        let letters = Array(text)
        var out = AttributedString()
        var from = 0
        for (index, mark) in marks.enumerated() where mark.range.lowerBound >= from && mark.range.upperBound <= letters.count {
            out += AttributedString(Words.shown(String(letters[from..<mark.range.lowerBound])))
            var marked = AttributedString(Words.shown(String(letters[mark.range])))
            marked.underlineStyle = mark.isOpen ? Text.LineStyle(pattern: .dot, color: Ink.unsure) : Text.LineStyle(pattern: .solid, color: Ink.muted)
            if mark.isOpen { marked.backgroundColor = Ink.unsure.opacity(0.16) }
            if canOpen { marked.link = URL(string: "manulinea-word:/\(index)") }
            out += marked
            from = mark.range.upperBound
        }
        out += AttributedString(Words.shown(String(letters[from...])))
        return out
    }
}

/// Text unter einem Streifen. Er soll wie die Zeile darüber in eine Reihe passen: erst 17 pt, dann 16 pt, sonst bricht er um.
struct FittedLine: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String
    var marks: [WordMark] = []
    var color: Color = Ink.text
    var onWord: ((UncertainWord) -> Void)? = nil

    var body: some View {
        if typeSize.isAccessibilitySize {
            MarkedLineText(text: text, marks: marks, font: Typo.body, color: color, onWord: onWord)
        } else {
            ViewThatFits(in: .horizontal) {
                MarkedLineText(text: text, marks: marks, font: Typo.body, color: color, isSingle: true, onWord: onWord)
                MarkedLineText(text: text, marks: marks, font: Typo.sans(16), color: color, isSingle: true, onWord: onWord)
                MarkedLineText(text: text, marks: marks, font: Typo.body, color: color, onWord: onWord)
            }
        }
    }
}

/// Vorschau in einer Zeile. Was nicht passt, endet nach einem ganzen Wort, nicht mitten darin („Dr. Schm…“).
struct OneLine: View {
    let text: String

    var body: some View {
        let words = text.split(separator: " ")
        ViewThatFits(in: .horizontal) {
            line(text)
            // Mehr als zwölf Wörter passen nie in eine Zeile.
            ForEach((1...12).reversed().filter { $0 < words.count }, id: \.self) { count in
                line(words.prefix(count).joined(separator: " ").trimmingCharacters(in: CharacterSet(charactersIn: ",;:")) + "\u{00A0}…")
            }
            Text(text).lineLimit(1)
        }
        .font(Typo.small).foregroundStyle(Ink.muted)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }

    private func line(_ text: String) -> some View { Text(text).lineLimit(1).fixedSize() }
}

/// Eine alte Zeile und derselbe Satz in der gewählten Zielsprache: zeigt, was die Wahl bewirkt. Geht über die volle Breite.
struct TargetSample: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let language: String

    var body: some View {
        if let source = Samples.source(Samples.ids[0], target: language) {
            let text = Samples.firstSentence(of: source, in: language)
            VStack(alignment: .leading, spacing: 10) {
                SourceBand(source: source, lines: Array(source.page.reading.lines.prefix(1)))
                Text(text).font(Typo.medium(20, .title3)).foregroundStyle(Ink.text)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.opacity)
                    .animation(.easeInOut(duration: 0.2), value: text)
                    .padding(.horizontal, StyleMetrics.margin)
            }
        }
    }
}

/// Foto-Knopf, fest über der Menüleiste.
struct ScanBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // „Seite fotografieren“; bei sehr großer Schrift nur „Fotografieren“, damit nichts umbricht.
            Label(T(typeSize.isAccessibilitySize ? "scan.button" : "scan.title"), systemImage: "camera")
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(BlockButtonStyle(filled: true))
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.vertical, 8)
        .background(Ink.desk)
        .fadesContentAbove()
    }
}

/// Zeile einer ruhigen Liste: Beschriftung links, Wert oder Pfeil rechts, Haarlinie darunter. Passt beides nicht nebeneinander, steht
/// der Wert darunter.
struct ListRow<Trailing: View>: View {
    let title: String
    var color: Color = Ink.text
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { label.fixedSize(); Spacer(minLength: 0); trailing().fixedSize() }
                VStack(alignment: .leading, spacing: 4) { label.fixedSize(horizontal: false, vertical: true); trailing() }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 55)
            Hairline()
        }
        .contentShape(Rectangle())
    }

    private var label: some View { Text(title).font(Typo.body).foregroundStyle(color).multilineTextAlignment(.leading) }
}

extension ListRow where Trailing == RowChevron {
    init(title: String, value: String = "") { self.init(title: title) { RowChevron(value: value) } }
}

/// Grauer Wert und Pfeil am Ende einer Zeile.
struct RowChevron: View {
    let value: String
    var body: some View {
        HStack(spacing: 8) {
            if !value.isEmpty { Text(value).font(Typo.body).foregroundStyle(Ink.muted) }
            Image(systemName: "chevron.right").font(Typo.bold(13)).foregroundStyle(Ink.muted).accessibilityHidden(true)
        }
    }
}
