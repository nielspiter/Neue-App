import SwiftUI
import PhotoCore

/// Angaben einer Karte von Hand ändern. Alles bleibt auf dem iPhone, es wird nichts neu ausgewertet.
struct CardEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: CardAnalysis
    let onSave: (CardAnalysis) -> Void

    @State private var facts: CardFacts
    @State private var grade: String

    init(analysis: CardAnalysis, onSave: @escaping (CardAnalysis) -> Void) {
        self.analysis = analysis
        self.onSave = onSave
        _facts = State(initialValue: analysis.card)
        _grade = State(initialValue: analysis.condition.safeGrade)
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
                        LabeledContent(T("fix.condition"), value: T("grade.\(grade)"))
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
            .editToolbar(canSave: !facts.name.trimmingCharacters(in: .whitespaces).isEmpty) {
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

/// Zustand wählen im Vergleich mit vier Beispiel-Ecken, von perfekt bis stark abgenutzt; oben, wenn vorhanden, die eigene Ecke.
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

    /// Welche Stufen zu welchem Beispielbild gehören.
    static let groups: [(photo: String, grades: [String])] = [
        ("wear-1", ["mint"]), ("wear-2", ["near_mint", "excellent"]), ("wear-3", ["good", "light_played"]), ("wear-4", ["played", "poor"])
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if let corner {
                    CornerCrop(image: corner.image, corner: corner.index)
                        .frame(maxWidth: .infinity)
                        .frame(height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(T("choose.photo"))
                        .accessibilityAddTraits(.isImage)
                }
                Text(T("grade.pick"))
                    .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: T("grade.pick")))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Self.groups, id: \.photo) { group in row(group.photo, grades: group.grades) }
                Text(T("grade.examples"))
                    .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .kwScreen()
        .navigationTitle(T("fix.condition"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Links das Beispielbild, so hoch wie die Stufen daneben; in sehr großer Schrift darüber.
    @ViewBuilder
    private func row(_ photo: String, grades: [String]) -> some View {
        let options = VStack(alignment: .leading, spacing: 0) {
            ForEach(grades, id: \.self) { option($0) }
        }
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                example(photo).frame(height: 150)
                options
            }
        } else {
            options.padding(.leading, 110)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .leading) { example(photo).frame(width: 96) }
        }
    }

    @ViewBuilder
    private func example(_ name: String) -> some View {
        if let image = ScreenshotSupport.photo(name).flatMap({ UIImage(data: $0) }) {
            CornerCrop(image: image, corner: 2)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
        }
    }

    private func option(_ value: String) -> some View {
        let isOn = value == grade
        let title = ConditionText.headline(T("grade.\(value).word")), help = Self.help(value)
        return Button {
            Haptics.tick()
            grade = value
            dismiss()
        } label: {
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
            .frame(minHeight: 66)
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

    init(analysis: CoinAnalysis, onSave: @escaping (CoinAnalysis) -> Void) {
        self.analysis = analysis
        self.onSave = onSave
        _coin = State(initialValue: analysis.coin)
        _grade = State(initialValue: CoinCondition.grades.contains(analysis.condition.grade) ? analysis.condition.grade : "fine")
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
            .editToolbar(canSave: !coin.name.trimmingCharacters(in: .whitespaces).isEmpty) {
                onSave(analysis.with(coin: coin, grade: grade))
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
    func editToolbar(canSave: Bool, save: @escaping () -> Void, cancel: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel"), action: cancel) }
            ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save).disabled(!canSave) }
        }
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
    let onChange: (Double) -> Void
    @State private var text = ""
    @FocusState private var isEditing: Bool

    var body: some View {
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
            if !editing { text = AmountText.string(value) }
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
