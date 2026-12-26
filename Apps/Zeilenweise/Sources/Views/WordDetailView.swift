import SwiftUI
import PhotoCore

/// „Welches Wort ist das?“: das Wort groß im Original, die Lesarten als ganze antippbare Zeilen, darunter die Zeile mit der Auswahl.
/// Geändert wird erst mit „Übernehmen“.
struct WordDetailView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let source: PageSource
    let line: ReadLine
    let word: UncertainWord
    let onBack: () -> Void
    let onChoose: (String) -> Void
    let onUndo: () -> Void

    /// Angetippt, aber noch nicht übernommen.
    @State private var marked: String?
    @State private var ownReading = ""
    @State private var isOwn = false
    @FocusState private var isTyping: Bool
    @State private var heights: [String: CGFloat] = [:]
    @State private var viewHeight: CGFloat = 0

    private var page: PageText { source.page }
    /// Schon übernommene Lesart.
    private var chosen: String? { page.edits.chosen[PageText.key(line, word)] }
    private var typed: String { ownReading.trimmingCharacters(in: .whitespacesAndNewlines) }
    /// Was „Übernehmen“ einträgt: Selbst Getipptes geht vor.
    private var pick: String { isOwn && !typed.isEmpty ? typed : marked ?? chosen ?? options.first?.text ?? word.text }

    /// Lesarten der KI, immer mit dem zuerst gelesenen Wort, die wahrscheinlichste oben, höchstens drei; dazu die selbst eingetippte.
    private var options: [WordReading] {
        let all = word.options(in: line, chosen: chosen)
        let rank = ["high": 0, "first": 1, "medium": 2, "low": 3]
        let given = all.filter { $0.confidence != "own" }.enumerated()
            .sorted { (rank[$0.element.confidence] ?? 3, $0.offset) < (rank[$1.element.confidence] ?? 3, $1.offset) }.map(\.element)
        return given.enumerated().filter { $0.offset < 3 || $0.element.text == chosen }.map(\.element) + all.filter { $0.confidence == "own" }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button(action: onBack) { RoundSymbol(symbol: "chevron.left") }.buttonStyle(.plain).accessibilityLabel(T("common.back"))
                Spacer(minLength: 0)
                Text(HomeView.place(of: line, in: page.reading.lines)).font(Typo.small).foregroundStyle(Ink.muted)
            }
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.vertical, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    choices.measuresHeight("choices")
                    VStack(alignment: .leading, spacing: 0) {
                        preview.measuresHeight("preview").padding(.top, previewGap)
                        if let explanation { explained(explanation).padding(.top, 28) }
                    }
                    .padding(.horizontal, StyleMetrics.margin)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, StyleMetrics.endPadding)
            }
            .onPreferenceChange(HeightKey.self) { new in MainActor.assumeIsolated { heights = new } }
            .readsHeight($viewHeight)
            .scrollDismissesKeyboard(.interactively)
        }
        .deskBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            takeButton.padding(.horizontal, StyleMetrics.margin).padding(.vertical, 12).background(Ink.desk.ignoresSafeArea(edges: .bottom))
                .fadesContentAbove()
        }
    }

    /// Bei sehr großer Schrift steht der Vorschausatz ganz da oder beginnt erst unter dem Rand, nie halb ausgeblendet.
    private var previewGap: CGFloat {
        guard typeSize.isAccessibilitySize, !isTyping else { return 28 }
        return ScreenFit.gap(view: viewHeight, above: heights["choices"] ?? 0, block: heights["preview"] ?? 0, veil: 48, usual: 28)
    }

    /// Frage, Wort im Original und die Lesarten.
    private var choices: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("word.question")).font(Typo.screenTitle).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.top, 12)
            WordBand(source: source, line: line, slots: slots).padding(.top, 16)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(options) { option in row(option) }
                ownField.padding(.top, 8)
                if chosen != nil {
                    Button(T("word.undo")) { Haptics.tick(); onUndo(); onBack() }
                        .font(Typo.bold(17, .headline)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
                }
            }
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.top, 10)
        }
    }

    private var takeButton: some View {
        Button { take() } label: { Text(T("word.take")).lineLimit(1).minimumScaleFactor(0.6).frame(maxWidth: .infinity) }.buttonStyle(BlockButtonStyle(filled: true))
    }

    private func take() {
        Haptics.success()
        onChoose(pick)
        onBack()
    }

    /// Plätze des Worts in der Handschrift; `nil`, wenn die Stelle nicht eindeutig ist.
    private var slots: Range<Int>? { PageText.place(word, of: line, in: .original).map { Words.slots(of: $0, in: line.original) } }

    // MARK: Lesarten

    private func row(_ option: WordReading) -> some View {
        let isOn = !(isOwn && !typed.isEmpty) && option.text == pick
        let sureness = T("word.confidence.\(["high", "medium", "own", "first"].contains(option.confidence) ? option.confidence : "low")")
        return Button {
            Haptics.tick()
            marked = option.text
            isOwn = false
            isTyping = false
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    if typeSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: 2) { name(option, isOn); hint(sureness) }
                        Spacer(minLength: 0)
                    } else {
                        name(option, isOn)
                        Spacer(minLength: 0)
                        hint(sureness)
                    }
                    ChoiceMark(isOn: isOn)
                }
                .frame(minHeight: 71)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ option: WordReading, _ isOn: Bool) -> some View {
        Text(option.text).font(Typo.sans(32, .title1)).foregroundStyle(isOn ? Ink.text : Ink.muted).lineLimit(1).minimumScaleFactor(0.6)
    }

    private func hint(_ text: String) -> some View { Text(text).font(Typo.small).foregroundStyle(Ink.muted).lineLimit(1).minimumScaleFactor(0.75) }

    @ViewBuilder private var ownField: some View {
        if isOwn {
            TextField(T("word.own"), text: $ownReading)
                .font(Typo.sans(20, .title3))
                .focused($isTyping)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit { isTyping = false }
                .padding(.horizontal, 18)
                .frame(minHeight: StyleMetrics.pill)
                .background(Ink.hair, in: Capsule())
        } else {
            Button { isOwn = true; isTyping = true } label: { Text(T("word.own")).multilineTextAlignment(.leading) }
                .font(Typo.bold(17, .headline)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
        }
    }

    // MARK: Vorschau und Begriff

    /// So steht die ganze Zeile mit der Auswahl da, das Wort fett.
    private var preview: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("word.preview")).font(Typo.small).foregroundStyle(Ink.muted)
            Text(previewText).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            // Lässt sich die Stelle nur in einer der beiden Zeilen sicher bestimmen, ändert sich auch nur diese.
            if page.layers(line, word).count == 1 {
                Text(T(layer == .modern ? "word.onlyModern" : "word.onlyOriginal")).font(Typo.small).foregroundStyle(Ink.unsureText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var previewText: AttributedString {
        var now = page
        now.choose(pick, line: line, word: word)
        let letters = Array(layer == .modern ? now.modern(line) : now.original(line))
        guard let range = now.marks(line, layer).first(where: { $0.word == word })?.range, range.upperBound <= letters.count else {
            return AttributedString(Words.shown(String(letters)))
        }
        var own = AttributedString(String(letters[range]))
        own.font = Typo.bold(17)
        return AttributedString(Words.shown(String(letters[..<range.lowerBound]))) + own + AttributedString(Words.shown(String(letters[range.upperBound...])))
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
