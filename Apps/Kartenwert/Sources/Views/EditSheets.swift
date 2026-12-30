import SwiftUI
import PhotoCore

/// Angaben einer Karte von Hand ändern. Alles bleibt auf dem iPhone, es wird nichts neu ausgewertet.
struct CardEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: CardAnalysis
    let onSave: (CardAnalysis) -> Void

    @State private var facts: CardFacts
    @State private var grade: String
    private let startGrade: String

    init(analysis: CardAnalysis, onSave: @escaping (CardAnalysis) -> Void) {
        self.analysis = analysis
        self.onSave = onSave
        _facts = State(initialValue: analysis.card)
        startGrade = analysis.condition.isUnknown ? "" : analysis.condition.safeGrade
        _grade = State(initialValue: startGrade)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("lookup.game"), selection: $facts.game) {
                        ForEach(CardGame.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    EditField(label: T("fix.name"), text: $facts.name)
                    EditField(label: T("fix.set"), prompt: T("fix.set.ph"), text: $facts.setName)
                    EditField(label: T("fix.number"), prompt: "125/197", text: $facts.number)
                    EditField(label: T("fix.variant"), prompt: T("fix.variant.ph"), text: $facts.variant)
                    EditField(label: T("fix.language"), prompt: T("fix.language.ph"), text: $facts.language)
                    NavigationLink { GradePage(grade: $grade) } label: {
                        LabeledContent(T("fix.condition"), value: grade.isEmpty ? T("grade.unknown.word") : T("grade.\(grade)"))
                    }
                } footer: {
                    Text(T("fix.footer"))
                }
                .listRowBackground(KWStyle.soft)
            }
            .scrollContentBackground(.hidden)
            .kwScreen()
            .navigationTitle(T("fix.title"))
            .navigationBarTitleDisplayMode(.inline)
            .editToolbar(canSave: !facts.name.trimmingCharacters(in: .whitespaces).isEmpty, hasChanges: facts != analysis.card || grade != startGrade) {
                onSave(analysis.with(facts: facts.trimmed, grade: grade))
                dismiss()
            } cancel: { dismiss() }
        }
    }
}

/// Nur den Zustand ändern, aus der Nahansicht heraus. Antippen übernimmt ihn und schließt das Blatt.
struct GradeSheet: View {
    @Environment(\.dismiss) private var dismiss
    let grade: String
    let corner: GradePage.Corner?
    let onPick: (String) -> Void

    var body: some View {
        NavigationStack {
            GradePage(grade: Binding(get: { grade }, set: { onPick($0) }), corner: corner)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } }
                }
        }
        .tint(KWStyle.fg)
    }
}

/// Zustand wählen: oben fest das eigene Foto, darunter rollen die Beispielbilder derselben Kartenecke, von makellos bis beschädigt.
struct GradePage: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var grade: String
    var corner: Corner?

    /// Ecke des eigenen Fotos (0 oben links bis 3 unten rechts).
    struct Corner {
        let image: UIImage
        let index: Int
    }

    /// Beispielbild einer Stufe: `stufe-1` ist makellos, `stufe-7` beschädigt.
    static func photo(_ grade: String) -> String { "stufe-\((CardCondition.grades.firstIndex(of: grade) ?? 0) + 1)" }

    var body: some View {
        VStack(spacing: 0) {
            if let corner { mine(corner) }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("grade.pick"))
                        .font(KWStyle.body(20, weight: .semibold, relativeTo: .title3, fitting: T("grade.pick")))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.bottom, 4)
                    ForEach(CardCondition.grades, id: \.self) { option($0) }
                    Text(T("grade.examples"))
                        .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(KWStyle.fg)
                .padding(.horizontal, KWStyle.side)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .kwScreen()
        .navigationTitle(T("fix.condition"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Alle Beispiele sind gleich groß.
    private var cropSize: CGSize { typeSize.isAccessibilitySize ? CGSize(width: 220, height: 160) : CGSize(width: 104, height: 76) }

    /// So nah, dass nur die Ecke im Bild ist und kein Schriftzug ablenkt. Die letzte Stufe zeigt mehr, sonst läge ihr Knick außerhalb.
    static func zoom(_ grade: String) -> CGFloat { grade == CardCondition.grades.last ? 1.2 : 1.7 }

    /// Die eigene Ecke in voller Breite; sie bleibt stehen, während die Beispiele rollen.
    private func mine(_ corner: Corner) -> some View {
        CornerCrop(image: corner.image, corner: corner.index)
            .frame(height: typeSize.isAccessibilitySize ? 136 : 152)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                // Liegt auf einem Foto und bleibt darum auch im dunklen Modus weiß.
                Text(T("grade.mine"))
                    .font(.system(size: min(KWStyle.scaled(13, .footnote), 24), weight: .semibold))
                    .foregroundStyle(Color(uiColor: KWStyle.uiColor(0x111317)))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.white, in: Capsule())
                    .padding(10)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("grade.mine"))
            .accessibilityAddTraits(.isImage)
            .padding(.horizontal, KWStyle.side)
            .padding(.top, 8)
            .padding(.bottom, 4)
    }

    @ViewBuilder
    private func example(_ value: String) -> some View {
        if let image = ScreenshotSupport.photo(Self.photo(value)).flatMap({ UIImage(data: $0) }) {
            CornerCrop(image: image, corner: 2, zoom: Self.zoom(value))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
        }
    }

    /// Links das Beispielbild, daneben Stufe und Erklärung; in sehr großer Schrift steht das Bild darüber.
    private func option(_ value: String) -> some View {
        let isOn = value == grade, isLarge = typeSize.isAccessibilitySize
        let title = ConditionText.headline(T("grade.\(value).word")), help = Self.help(value)
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 14))
        return Button {
            Haptics.tick()
            grade = value
            dismiss()
        } label: {
            layout {
                example(value).frame(width: cropSize.width, height: cropSize.height)
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                        Text(help).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 23, weight: isOn ? .regular : .light))
                        .foregroundStyle(isOn ? KWStyle.fg : KWStyle.mute)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: 76)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title + ". " + help)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// „Gut: sichtbare Spuren …“ ohne das Wort davor, das schon als Titel da steht.
    static func help(_ grade: String) -> String {
        let parts = T("grade.\(grade).help").components(separatedBy: ":")
        return ConditionText.sentence(parts.count == 2 ? parts[1] : parts.joined(separator: ":"))
    }
}

/// Angaben einer Münze von Hand ändern.
struct CoinEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: CoinAnalysis
    let onSave: (CoinAnalysis) -> Void

    @State private var coin: CoinFacts
    @State private var grade: String
    /// Vorauswahl beim Öffnen: Nur eine echte Änderung des Zustands wird gespeichert.
    private let shownGrade: String

    init(analysis: CoinAnalysis, onSave: @escaping (CoinAnalysis) -> Void) {
        self.analysis = analysis
        self.onSave = onSave
        _coin = State(initialValue: analysis.coin)
        shownGrade = CoinCondition.grades.contains(analysis.condition.grade) ? analysis.condition.grade : "fine"
        _grade = State(initialValue: shownGrade)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    EditField(label: T("fix.name"), text: $coin.name)
                    EditField(label: T("coin.fix.country"), text: $coin.country)
                    EditField(label: T("coin.fix.year"), prompt: "1972", text: $coin.year)
                    EditField(label: T("coin.fix.mint"), prompt: "D", text: $coin.mintMark)
                    EditField(label: T("fix.variant"), text: $coin.variant)
                    Picker(T("fix.condition"), selection: $grade) {
                        ForEach(CoinCondition.grades, id: \.self) { Text(T("coin.grade.\($0)")).tag($0) }
                    }
                    .pickerStyle(.navigationLink)
                } footer: {
                    Text(T("fix.footer"))
                }
                .listRowBackground(KWStyle.soft)
            }
            .scrollContentBackground(.hidden)
            .kwScreen()
            .navigationTitle(T("coin.fix.title"))
            .navigationBarTitleDisplayMode(.inline)
            .editToolbar(canSave: !coin.name.trimmingCharacters(in: .whitespaces).isEmpty, hasChanges: coin != analysis.coin || grade != shownGrade) {
                onSave(analysis.with(coin: coin, grade: grade == shownGrade ? nil : grade))
                dismiss()
            } cancel: { dismiss() }
        }
    }
}

private struct EditField: View {
    let label: String
    var prompt = ""
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.footnote).foregroundStyle(KWStyle.mute)
            TextField(label, text: $text, prompt: Text(prompt))
                .autocorrectionDisabled()
        }
    }
}

private extension View {
    /// Abbrechen und Sichern. Mit ungesicherten Änderungen schließt Wischen das Blatt nicht, und „Abbrechen“ fragt nach.
    func editToolbar(canSave: Bool, hasChanges: Bool, save: @escaping () -> Void, cancel: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .cancellationAction) { DraftCancel(hasChanges: hasChanges, action: cancel) }
            ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save).disabled(!canSave) }
        }
        .interactiveDismissDisabled(hasChanges)
    }
}

/// Schließt ein Blatt zum Bearbeiten. Ist etwas geändert, geht es nicht still verloren: erst „Änderungen verwerfen?“.
struct DraftCancel: View {
    let hasChanges: Bool
    /// Kreuz statt „Abbrechen“.
    var isCross = false
    let action: () -> Void
    @State private var asks = false

    var body: some View {
        Group {
            if isCross {
                KWBarButton(symbol: "xmark", label: T("common.close"), action: tapped)
            } else {
                Button(T("common.cancel"), action: tapped)
            }
        }
        .confirmationDialog(T("draft.title"), isPresented: $asks, titleVisibility: .visible) {
            Button(T("result.discard"), role: .destructive, action: action)
            Button(T("draft.keep"), role: .cancel) {}
        }
    }

    private func tapped() {
        if hasChanges { asks = true } else { action() }
    }
}

extension CardFacts {
    var trimmed: CardFacts {
        var copy = self
        copy.name = name.trimmingCharacters(in: .whitespaces)
        copy.setName = setName.trimmingCharacters(in: .whitespaces)
        copy.number = number.trimmingCharacters(in: .whitespaces)
        copy.variant = variant.trimmingCharacters(in: .whitespaces)
        copy.language = language.trimmingCharacters(in: .whitespaces)
        return copy
    }
}

/// Eingabefeld für einen Betrag. Übernommen wird erst, was der Nutzer wirklich tippt; das Öffnen ändert nie etwas.
struct AmountField: View {
    let label: String
    let currency: String
    let value: Double
    /// Meldet, ob gerade etwas im Feld steht, das kein Betrag ist.
    var isUnreadable: Binding<Bool> = .constant(false)
    let onChange: (Double) -> Void
    @State private var text = ""
    @FocusState private var isEditing: Bool

    /// Etwas steht im Feld, aber es ist kein Betrag, etwa nur ein Komma.
    static func isNoAmount(_ text: String) -> Bool {
        !text.trimmingCharacters(in: .whitespaces).isEmpty && AmountText.parse(text) == nil
    }

    private var isWrong: Bool { Self.isNoAmount(text) }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            row
            if isWrong {
                Text(T("amount.unreadable", AmountText.string(12.5)))
                    .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: isWrong) { _, wrong in isUnreadable.wrappedValue = wrong }
    }

    private var row: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                Text(label).fixedSize()
                Spacer(minLength: 12)
                field.frame(width: 110)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(label).fixedSize(horizontal: false, vertical: true)
                field
            }
        }
        .font(KWStyle.body(17))
        .onAppear { text = AmountText.string(value) }
        .onChange(of: value) { _, new in
            if !isEditing { text = AmountText.string(new) }
        }
        .onChange(of: text) { _, new in
            guard isEditing else { return }
            if new.trimmingCharacters(in: .whitespaces).isEmpty {
                onChange(0)
            } else if let amount = AmountText.parse(new) {
                onChange(amount)
            }
        }
        .onChange(of: isEditing) { _, editing in
            // Unlesbares bleibt stehen, mit dem Hinweis darunter: So verschwindet nichts still.
            if !editing, !isWrong { text = AmountText.string(value) }
        }
    }

    private var field: some View {
        HStack(spacing: 6) {
            TextField(label, text: $text, prompt: Text("–"))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .focused($isEditing)
                .monospacedDigit()
                .frame(minHeight: 44)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        if isEditing {
                            Spacer()
                            Button(T("common.done")) { isEditing = false }
                        }
                    }
                }
            Text(currency == "EUR" ? "€" : currency).foregroundStyle(KWStyle.mute)
        }
    }
}
