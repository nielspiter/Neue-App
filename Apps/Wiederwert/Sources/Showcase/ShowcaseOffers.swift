import SwiftUI
import SwiftData
import PhotoCore

// Design „Schaufenster“, Inserate je Börse: ruhige Zeilen mit genau einem Satz zum Stand, der Hauptknopf nennt den nächsten Schritt,
// „Fehlendes ergänzen“ fragt jede Angabe einmal. Regeln in `MissingFlow.swift` und `Video12.swift`.

/// Stand eines Inserats in der Liste. Einen Haken gibt es nur für „fertig“: nichts fehlt, oder es ist schon online.
enum OfferMark: Equatable {
    case ready, incomplete, off, handedOver

    static func of(_ status: BoerseListing.Status?, selected: Bool, missing: Int) -> OfferMark {
        if Video12Offer.isOpen(status) { return selected ? (missing == 0 ? .ready : .incomplete) : .off }
        return status == .handedOver ? .handedOver : .ready
    }

    /// Zeichen vor dem Satz; Fehlendes hat keines, damit es nicht wie etwas Ausgewähltes aussieht.
    var symbol: String? { self == .ready ? "checkmark" : nil }

    /// Der eine Satz unter dem Namen der Börse.
    static func text(_ status: BoerseListing.Status?, selected: Bool, missing: Int, mayBeOnline: Bool) -> String {
        switch of(status, selected: selected, missing: missing) {
        case .off: return T("show.offer.skipped")
        case .incomplete: return missing == 1 ? T("show.offer.count.one") : T("show.offer.count.many", missing)
        case .handedOver: return T(mayBeOnline ? "show.offer.handed" : "show.offer.unsent")
        case .ready: return Video12Offer.isOpen(status) ? T("show.offer.ready") : T(Video12Offer.stateKey(status))
        }
    }
}

/// Inserate eines Teils je Börse. Die Zeile öffnet die Angaben, langes Drücken (und die Bedienungshilfe) lässt eine Börse aus. Nach
/// der Übergabe führt sie zurück zum Veröffentlichen, rechts steht „Ja, ist online“.
struct OfferRows: View {
    let item: ClosetItem
    let showPrice: Bool
    @Binding var deselected: Set<BoardCell>
    let onOnline: (Boerse.ID) -> Void
    /// Übergeben, aber noch nicht online: dort weitermachen.
    let onResume: (BoardCell) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Angehakte, noch offene Inserate dieses Teils.
    static func chosen(_ item: ClosetItem, deselected: Set<BoardCell>) -> [BoardCell] {
        Video12Offer.cells(items: [item]).filter { !deselected.contains($0) && Video12Offer.isOpen(item.listing(on: $0.boerse)?.status) }
    }

    var body: some View {
        let cells = Video12Offer.cells(items: [item])
        VStack(spacing: 0) {
            ForEach(cells, id: \.self) { cell in
                row(cell)
                if cell != cells.last { RowLine() }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func row(_ cell: BoardCell) -> some View {
        let status = item.listing(on: cell.boerse)?.status
        if Video12Offer.isOpen(status) {
            let skipped = deselected.contains(cell)
            let missing = Video12Offer.missing(item, boerse: cell.boerse, showPrice: showPrice)
            NavigationLink { AdReviewView(item: item, start: cell.boerse, only: true) } label: {
                label(cell, status: status, missing: missing, arrow: true)
            }
            .contextMenu { skipButton(cell, skipped: skipped) }
            .accessibilityActions { skipButton(cell, skipped: skipped) }
            .accessibilityIdentifier("offerRow." + cell.boerse.rawValue)
        } else if status == .handedOver {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                Button { onResume(cell) } label: { label(cell, status: status, missing: [], arrow: false) }
                    .accessibilityHint(T("show.publish.continue", Boerse.find(cell.boerse).name))
                    .accessibilityIdentifier("offerResume." + cell.boerse.rawValue)
                online(cell.boerse)
            }
        } else {
            label(cell, status: status, missing: [], arrow: false)
        }
    }

    private func skipButton(_ cell: BoardCell, skipped: Bool) -> some View {
        Button {
            Haptics.tick()
            if skipped { deselected.remove(cell) } else { deselected.insert(cell) }
        } label: {
            Label(T(skipped ? "show.offer.include" : "show.offer.skip"), systemImage: skipped ? "plus.circle" : "minus.circle")
        }
    }

    private func label(_ cell: BoardCell, status: BoerseListing.Status?, missing: [BoerseField], arrow: Bool) -> some View {
        let style = SurfaceStyle.current
        let selected = !deselected.contains(cell)
        let mark = OfferMark.of(status, selected: selected, missing: missing.count)
        let text = OfferMark.text(status, selected: selected, missing: missing.count, mayBeOnline: item.listing(on: cell.boerse)?.mayBeOnline ?? false)
        let name = Boerse.find(cell.boerse).name
        // Die Zeile nennt nur die Zahl; VoiceOver sagt gleich, was fehlt.
        let details = mark == .incomplete ? ": " + missing.map { BoerseAssistant.fieldName($0) }.joined(separator: ", ") : ""
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                // Der Name ist ein Wort: Er wächst nur so weit, dass er nicht getrennt wird.
                Text(verbatim: name).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    if let symbol = mark.symbol {
                        Image(systemName: symbol).font(.footnote.weight(.bold)).foregroundStyle(style.accentText.color)
                    }
                    Text(text).foregroundStyle(style.secondaryText.color).fixedSize(horizontal: false, vertical: true)
                }
                .font(.subheadline)
            }
            .multilineTextAlignment(.leading)
            .opacity(mark == .off ? 0.6 : 1)
            Spacer(minLength: 0)
            if arrow {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryText.color)
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name + ", " + text + details)
    }

    /// „Online“ setzt nur dieser Tipp des Nutzers, nie die App von selbst.
    private func online(_ id: Boerse.ID) -> some View {
        Button { onOnline(id) } label: {
            Text(T("online.yes")).font(.subheadline.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(T("ww277.offer.online", Boerse.find(id).name))
        .accessibilityIdentifier("isOnline." + id.rawValue)
    }
}

/// Hauptknopf unter den Inseraten: „Fehlendes ergänzen“, solange etwas fehlt, sonst „Veröffentlichen (3)“.
struct OfferButtons: View {
    let action: OfferAction
    let onComplete: () -> Void
    let onPublish: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if action == .complete {
            Button(action: onComplete) { ButtonText(action.title, short: T("show.offer.complete.short")) }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .accessibilityIdentifier("completeOffers")
            if !typeSize.isAccessibilitySize { AnywayButton(action: action, onPublish: onPublish) }
        } else {
            Button(action: onPublish) { ButtonText(action.title) }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(action == .nothing)
                .accessibilityIdentifier("publishOffers")
        }
    }
}

/// „Trotzdem veröffentlichen“; bei sehr großer Schrift steht es unter den Zeilen statt im festen Bereich.
struct AnywayButton: View {
    let action: OfferAction
    let onPublish: () -> Void

    var body: some View {
        if action == .complete {
            Button(action: onPublish) { ButtonText(T("show.offer.anyway")) }
                .buttonStyle(QuietTextButtonStyle())
                .accessibilityIdentifier("publishOffers")
        }
    }
}

/// Eine Runde „Fehlendes ergänzen“ für die angehakten Inserate.
struct MissingRun: Identifiable {
    let id = UUID()
    let cells: [BoardCell]
}

/// „Fehlendes ergänzen“: eine Frage je Seite, für alle Börsen zugleich. Jede Antwort ist sofort gespeichert; Schließen geht jederzeit.
struct MissingSheet: View {
    let items: [ClosetItem]
    let run: MissingRun
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var asked: Set<String> = []

    var body: some View {
        let questions = MissingFlow.questions(run.cells, items: items, showPrice: showPrice, asked: asked)
        Group {
            if let question = questions.first, let item = items.first(where: { $0.id == question.itemID }) {
                MissingPage(question: question, item: item, left: questions.count, namesItem: Set(run.cells.map(\.itemID)).count > 1,
                            onClose: { dismiss() }, onSkip: { asked.insert(question.id) }, onAnswer: { answer in
                                MissingFlow.save(answer, for: question, item: item, showPrice: showPrice)
                                try? context.save()
                                asked.insert(question.id)
                            })
                    .id(question.id)
            } else {
                Color.clear.onAppear { dismiss() }
            }
        }
        .pageGround()
        .solidSheet()
    }
}

private struct MissingPage: View {
    let question: MissingQuestion
    let item: ClosetItem
    /// So viele Angaben sind noch offen, diese mitgezählt.
    let left: Int
    let namesItem: Bool
    let onClose: () -> Void
    let onSkip: () -> Void
    let onAnswer: (MissingAnswer) -> Void

    @State private var text = ""
    @State private var choice: String?
    @State private var kind: PlatformCategory.Kind?
    @State private var audience: PlatformCategory.Audience?
    @State private var remember = true
    /// Vorbelegter Betrag; unverändert übernommen gilt er als gewählter Vorschlag.
    @State private var suggestion: Double?
    @FocusState private var focused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    /// „Ohne …“ als Wert der Auswahl.
    private static let without = "–"

    private var answer: MissingAnswer? {
        let typed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        switch question.field {
        case .category:
            return kind.map { MissingAnswer.category($0, audience) }
        case .brand, .size:
            if choice == Self.without { return .without }
            let value = choice ?? typed
            guard !value.isEmpty else { return nil }
            return question.field == .size ? .size(value) : .text(value)
        case .condition:
            return choice.map { MissingAnswer.grade($0) }
        case .price:
            return Selling.parsePrice(text).map { MissingAnswer.price($0, suggested: $0 == suggestion) }
        case .priceKind:
            return choice.flatMap(PriceKind.init(rawValue:)).map { MissingAnswer.kind($0) }
        case .shipping:
            return choice.flatMap(ShippingChoice.init(rawValue:)).map { MissingAnswer.shipping($0, remember: remember) }
        case .parcelSize:
            return choice.flatMap(ParcelSize.init(rawValue:)).map { MissingAnswer.parcel($0) }
        case .location:
            return BoerseSetup.cleanZip(text).isEmpty ? nil : .zip(text, remember: remember)
        case .photos, .title, .description, .color:
            return typed.isEmpty ? nil : .text(typed)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                control
                if question.field == .shipping || question.field == .location { rememberRow }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button { if let answer { Haptics.tick(); onAnswer(answer) } } label: { ButtonText(T("missing.next")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .disabled(answer == nil)
                    .accessibilityIdentifier("missingNext")
                Button(action: onSkip) { ButtonText(T("missing.skip")) }
                    .buttonStyle(QuietTextButtonStyle())
                    .accessibilityIdentifier("missingSkip")
            }
        }
        .onAppear(perform: prefill)
    }

    private var header: some View {
        let style = SurfaceStyle.current
        let names = question.boersen.map { Boerse.find($0).name }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                Text(left == 1 ? T("missing.left.one") : T("missing.left.many", left))
                    .font(.subheadline).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Spacer(minLength: 12)
                Button(action: onClose) { RoundIcon(systemImage: "xmark", onPage: true) }.buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                    .accessibilityIdentifier("missingClose")
            }
            Text(BoerseAssistant.fieldName(question.field)).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("missing.for", namesItem ? Selling.safeTitle(of: item) + ", " + names : names))
                .font(.subheadline).foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    // MARK: Antwort

    @ViewBuilder
    private var control: some View {
        switch question.field {
        case .category: categoryChoice
        case .brand:
            field(keyboard: .default)
            chips([(Self.without, FactPick.noneTitle(.brand))])
        case .size:
            let shoes = item.analysis.map { MissingField.isShoe($0) } ?? false
            sizeChoice(shoes ? MissingField.shoeSizes : MissingField.letterSizes)
            field(keyboard: .default)
            chips([(Self.without, FactPick.noneTitle(.size))])
        case .condition: chips(FactPick.grades.map { ($0, FactPick.gradeTitle($0)) })
        case .price: priceField
        case .priceKind: chips([(PriceKind.fixed.rawValue, PriceKind.fixed.label), (PriceKind.negotiable.rawValue, T("show.price.negotiable"))])
        case .shipping: chips([ShippingChoice.ship, .both, .pickup].map { ($0.rawValue, $0.title) })
        case .parcelSize: chips(ParcelSize.choices.map { ($0.rawValue, $0.title) })
        case .location: field(keyboard: .numberPad)
        case .photos, .title, .description, .color: field(keyboard: .default)
        }
    }

    private func chips(_ options: [(value: String, label: String)]) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(FlowLayout(spacing: 8))
        return layout {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                ChoiceChip(label: option.label, on: choice == option.value) { pick(option.value) }
            }
        }
    }

    @ViewBuilder
    private func sizeChoice(_ sizes: [String]) -> some View {
        if typeSize.isAccessibilitySize {
            SizeChips(sizes: sizes, selected: choice, onPick: pick)
        } else {
            FlowLayout(spacing: 8) { SizeChips(sizes: sizes, selected: choice, onPick: pick) }
        }
    }

    private func pick(_ value: String) {
        choice = value
        text = ""
        focused = false
    }

    @ViewBuilder
    private var categoryChoice: some View {
        group(T("missing.category.kind")) {
            ForEach(PlatformCategory.Kind.allCases, id: \.self) { option in
                ChoiceChip(label: PlatformCategory.kindTitle(option), on: kind == option) { kind = option }
            }
        }
        group(T("missing.category.who")) {
            ForEach(PlatformCategory.Audience.allCases, id: \.self) { option in
                ChoiceChip(label: MissingFlow.audienceName(option), on: audience == option) { audience = audience == option ? nil : option }
            }
        }
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(FlowLayout(spacing: 8))
        return VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.body.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            layout { content() }
        }
    }

    private var priceField: some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                TextField(text: $text, prompt: Text(verbatim: "0")) { Text(BoerseAssistant.fieldName(.price)) }
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    .fixedSize()
                    .accessibilityIdentifier("missingField")
                Text(Selling.symbol(for: item.analysis?.price.normalized.currency ?? "EUR")).accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .font(.system(size: 56, weight: .light))
            .foregroundStyle(style.primaryText.color)
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            if let suggestion, Selling.parsePrice(text) == suggestion {
                Text(T("result.tag.suggested")).font(.subheadline).foregroundStyle(style.secondaryText.color)
            } else if !text.isEmpty, answer == nil {
                Text(T("sold.reason.notNumber")).font(.subheadline).foregroundStyle(style.accentText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func field(keyboard: UIKeyboardType) -> some View {
        let style = SurfaceStyle.current
        return TextField(text: $text, prompt: Text(verbatim: ""), axis: question.field == .description ? .vertical : .horizontal) {
            Text(BoerseAssistant.fieldName(question.field))
        }
        .keyboardType(keyboard)
        .focused($focused)
        .font(.body).foregroundStyle(style.primaryText.color)
        .padding(.horizontal, 16).padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onChange(of: text) { _, new in if !new.isEmpty { choice = nil } }
        .accessibilityIdentifier("missingField")
    }

    private var rememberRow: some View {
        Toggle(isOn: $remember) {
            Text(T("missing.remember")).font(.body).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .tint(SurfaceStyle.current.toggleOn.color)
        .frame(minHeight: 44)
    }

    /// Vorbelegt wird nur, was die App wirklich schon weiß oder als Vorschlag kennt; übernommen erst mit „Weiter“.
    private func prefill() {
        Announce.sayAfterTransition(BoerseAssistant.fieldName(question.field))
        guard let analysis = item.analysis else { return }
        switch question.field {
        case .category:
            kind = PlatformCategory.kind(analysis, confirmed: item.confirmedFacts)
            audience = PlatformCategory.audience(analysis, confirmed: item.confirmedFacts)
        case .price:
            guard let price = Selling.priceUnconfirmed(item) ? item.askingPrice : Selling.orientationPrice(analysis) else { return }
            suggestion = price
            text = BoerseAssistant.priceCopyText(price)
        case .parcelSize:
            let size = Selling.suggestedParcel(for: analysis, profile: Selling.shipping)
            if size != .unset { choice = size.rawValue }
        case .priceKind:
            if let known = item.priceKind, PriceKind.withAmount.contains(known) { choice = known.rawValue }
        case .location:
            focused = true
        default: break
        }
    }
}
