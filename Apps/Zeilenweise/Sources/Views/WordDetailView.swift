import SwiftUI
import PhotoCore

/// Wort-Detail: Ausschnitt groß, Lesarten als ganze antippbare Zeilen mit Haken, Vorschau der Zeile, Begriff erklärt.
struct WordDetailView: View {
    let title: String
    let line: ReadLine
    let word: UncertainWord
    let strips: PageStrips?
    let page: PageText
    let onChoose: (String) -> Void
    let onUndo: () -> Void

    @State private var ownReading = ""
    @FocusState private var isTyping: Bool

    private var chosen: String? { page.edits.chosen[PageText.key(line, word)] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("word.where", title, line.line)).font(Typo.small).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                cutout.padding(.top, 20)
                RuleLabel(text: T("word.question")).padding(.top, 28).padding(.bottom, 4)
                ForEach(options) { option in row(option) }
                ownField.padding(.top, 14)
                if chosen != nil {
                    Button(T("word.undo")) { Haptics.tick(); onUndo() }
                        .font(Typo.medium(17)).foregroundStyle(Ink.accentText).frame(minHeight: 44).padding(.top, 6)
                }
                preview.padding(.top, 28)
                if let explanation { explained(explanation).padding(.top, 28) }
            }
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.top, 8)
            .padding(.bottom, StyleMetrics.endPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .deskBackground()
        .keepsClockClear()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Lesarten der KI, immer mit dem zuerst gelesenen Wort, dazu die selbst eingetippte, falls gewählt.
    private var options: [WordReading] { word.options(in: line, chosen: chosen) }

    // MARK: Ausschnitt

    /// Das fragliche Wort groß: Tinte freigestellt, rundum etwas von den Nachbarwörtern, gepunktete Linie darunter.
    @ViewBuilder private var cutout: some View {
        Group {
            if let ink = strips?.ink(of: line), let slot, ink.words.indices.contains(slot) {
                WordCutout(ink: ink, slot: slot)
            } else {
                HandwritingStrip(strips: strips, line: line, height: 64)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("word.a11y.cutout", word.text))
    }

    private var slot: Int? {
        PageText.place(word, of: line, in: .original) == nil ? nil : ReadingRow.slots(of: word, in: line, count: .max).first
    }

    // MARK: Lesarten

    private func row(_ option: WordReading) -> some View {
        let selected = option.text == chosen
        return Button {
            Haptics.tick()
            onChoose(option.text)
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(option.text).font(Typo.bold(24, .title2)).foregroundStyle(Ink.text)
                            .lineLimit(1).minimumScaleFactor(0.75)
                        Text(T("word.confidence.\(["high", "medium", "own", "first"].contains(option.confidence) ? option.confidence : "low")"))
                            .font(Typo.small).foregroundStyle(Ink.muted).lineLimit(1).minimumScaleFactor(0.75)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "checkmark").font(.system(size: 20, weight: .semibold)).foregroundStyle(Ink.accentText)
                        .opacity(selected ? 1 : 0)
                }
                .frame(minHeight: 72)
                Rectangle().fill(Ink.rule).frame(height: 0.5)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private var ownField: some View {
        HStack(spacing: 8) {
            TextField(T("word.own"), text: $ownReading)
                .font(Typo.body)
                .focused($isTyping)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit(takeOwn)
            if !ownReading.trimmingCharacters(in: .whitespaces).isEmpty {
                Button(T("word.take"), action: takeOwn).font(Typo.bold(17)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: StyleMetrics.pill)
        .background(Ink.hair, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func takeOwn() {
        let text = ownReading.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        onChoose(text)
        ownReading = ""
        isTyping = false
    }

    // MARK: Vorschau und Begriff

    /// So steht die ganze Zeile mit der gewählten Lesart da.
    private var preview: some View {
        VStack(alignment: .leading, spacing: 6) {
            RuleLabel(text: T("word.preview"))
            MarkedLineText(text: layer == .modern ? page.modern(line) : page.original(line), marks: page.marks(line, layer), font: Typo.reading)
            // Lässt sich die Stelle nur in einer der beiden Zeilen sicher bestimmen, ändert sich auch nur diese.
            if page.layers(line, word).count == 1 {
                Text(T(layer == .modern ? "word.onlyModern" : "word.onlyOriginal")).font(Typo.small).foregroundStyle(Ink.unsureText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Die Zeile, in der die Wahl wirkt.
    private var layer: TextLayer { page.layers(line, word) == [.original] ? .original : .modern }

    private var explanation: (String, String, String?)? {
        let texts = word.readings.map(\.text) + [word.text]
        if let entry = texts.lazy.compactMap({ Glossary.entry(for: $0) }).first { return (entry.term, entry.meaningText(), entry.todayText()) }
        return word.term.isEmpty ? nil : (word.text, word.term, nil)
    }

    private func explained(_ item: (String, String, String?)) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            RuleLabel(text: T("word.term"))
            Text(item.0).font(Typo.bold(17)).foregroundStyle(Ink.text)
            Text(item.1).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if let today = item.2, !today.isEmpty { Text(T("dict.today", today)).font(Typo.small).foregroundStyle(Ink.muted) }
        }
    }
}

/// Ein Wort der Handschrift groß in der Mitte, die Nachbarn laufen blass aus.
struct WordCutout: View {
    let ink: InkLine
    let slot: Int
    var height: CGFloat = 104

    var body: some View {
        Canvas { context, size in
            let word = ink.words[slot]
            let length = max(1, word.end - word.start)
            let scale = min((size.width - 56) / length, (size.height - 10) / ink.height)
            let shift = size.width / 2 - word.center * scale
            let rect = CGRect(x: shift, y: (size.height - 10 - ink.height * scale) / 2, width: ink.width * scale, height: ink.height * scale)
            let from = word.start * scale + shift, to = word.end * scale + shift
            let lean = ink.slant * rect.height / 2
            let edgeL = slot == 0 ? from - size.width : (ink.words[slot - 1].end * scale + shift + from) / 2
            let edgeR = slot == ink.words.count - 1 ? to + size.width : (ink.words[slot + 1].start * scale + shift + to) / 2
            var own = Path()
            own.move(to: CGPoint(x: edgeL + lean, y: rect.minY)); own.addLine(to: CGPoint(x: edgeR + lean, y: rect.minY))
            own.addLine(to: CGPoint(x: edgeR - lean, y: rect.maxY)); own.addLine(to: CGPoint(x: edgeL - lean, y: rect.maxY)); own.closeSubpath()
            var image = context.resolve(Image(uiImage: ink.image).renderingMode(.template))
            image.shading = .color(Ink.text.opacity(0.18))
            context.draw(image, in: rect)
            var strong = context
            strong.clip(to: own)
            strong.fill(Path(rect.insetBy(dx: 0, dy: -4)), with: .color(Ink.desk))
            image.shading = .color(Ink.text)
            strong.draw(image, in: rect)
            var line = Path()
            line.move(to: CGPoint(x: from, y: size.height - 4)); line.addLine(to: CGPoint(x: to, y: size.height - 4))
            context.stroke(line, with: .color(Ink.unsure), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [0.01, 7]))
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
    }
}
