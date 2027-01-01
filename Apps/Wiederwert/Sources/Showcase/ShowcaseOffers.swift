import SwiftUI
import SwiftData
import PhotoCore

// Design „Schaufenster“, Inserate je Börse: ruhige Zeilen mit genau einem Satz zum Stand, der Hauptknopf nennt den nächsten Schritt,
// „Fehlendes ergänzen“ fragt jede Angabe einmal. Regeln in `MissingFlow.swift` und `Video12.swift`.

/// Stand eines Inserats in der Liste, ein Wort je Zustand. Einen Haken gibt es nur für Fertiges: „bereit“ und „online“.
enum OfferMark: Equatable {
    case ready, incomplete, off
    /// Begonnen, und Etikami weiß nicht, ob es dort steht.
    case asks
    /// Im Fenster hat der Nutzer „Noch nicht“ gesagt.
    case unsent
    case online, notOnline

    static func of(_ status: BoerseListing.Status?, selected: Bool, missing: Int, mayBeOnline: Bool) -> OfferMark {
        if Video12Offer.isOpen(status) {
            guard selected else { return .off }
            return missing > 0 ? .incomplete : mayBeOnline ? .notOnline : .ready
        }
        if status == .handedOver { return mayBeOnline ? .asks : .unsent }
        return .online
    }

    var symbol: String? { self == .ready || self == .online ? "checkmark" : nil }
    /// Offene Aufgabe in der Farbe dafür.
    var isTask: Bool { self == .notOnline }

    /// Der eine Satz unter dem Namen der Börse.
    var text: String {
        switch self {
        case .ready: return T("show.offer.ready")
        case .incomplete: return T("show.offer.notready")
        case .off: return T("show.offer.skipped")
        case .asks: return T("ww277.offer.state.handedOver")
        case .unsent: return T("show.publish.unsent")
        case .online: return T("ww277.offer.state.listed")
        case .notOnline: return T("show.offer.notonline")
        }
    }
}

/// Inserate eines Teils je Börse. Offene Zeilen öffnen die Angaben, langes Drücken (und die Bedienungshilfe) lässt eine Börse aus.
/// Begonnene haben eine Pille „Ist online“ (das sagt nur der Nutzer); ein Tipp auf die Zeile führt dort weiter, auch mit „Noch nicht“. Bei
/// „online“ nimmt „…“ es zurück.
struct OfferRows: View {
    let item: ClosetItem
    let showPrice: Bool
    @Binding var deselected: Set<BoardCell>
    /// Auf der Seite eines Teils trennt auch die letzte Zeile eine Linie vom Folgenden.
    var lastLine = false
    /// Neue Gestaltung: der Stand so groß und dunkel wie der übrige Text.
    var isStrong = false
    let onOnline: (Boerse.ID) -> Void
    let onNotOnline: (Boerse.ID) -> Void
    /// Begonnen, aber noch nicht online: dort weitermachen.
    let onResume: (BoardCell) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let cells = Video12Offer.cells(items: [item])
        VStack(spacing: 0) {
            ForEach(cells, id: \.self) { cell in
                row(cell)
                if lastLine || cell != cells.last { RowLine() }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func row(_ cell: BoardCell) -> some View {
        let status = item.listing(on: cell.boerse)?.status
        let missing = Video12Offer.isOpen(status) ? Video12Offer.missing(item, boerse: cell.boerse, showPrice: showPrice) : []
        let mark = OfferMark.of(status, selected: !deselected.contains(cell), missing: missing.count, mayBeOnline: Video12Offer.mayBeOnline(item, on: cell.boerse))
        switch mark {
        case .ready, .incomplete, .off, .notOnline:
            let skipped = mark == .off
            NavigationLink { AdReviewView(item: item, start: cell.boerse, only: true) } label: {
                label(cell, mark: mark, missing: missing, arrow: true)
            }
            .contextMenu { skipButton(cell, skipped: skipped) }
            .accessibilityActions { skipButton(cell, skipped: skipped) }
            .accessibilityIdentifier("offerRow." + cell.boerse.rawValue)
        case .asks, .unsent: begun(cell, mark: mark)
        case .online:
            HStack(spacing: 8) {
                label(cell, mark: mark, missing: [], arrow: false)
                Menu {
                    Button { onNotOnline(cell.boerse) } label: { Label(T("online.undo"), systemImage: "arrow.uturn.backward") }
                } label: {
                    Image(systemName: "ellipsis").font(.body.weight(.medium)).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                        .frame(width: 44, height: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Boerse.find(cell.boerse).name + ", " + T("result.more"))
                .accessibilityIdentifier("onlineMenu." + cell.boerse.rawValue)
            }
        }
    }

    /// Name und Stand, rechts eine Pille; sehr große Schrift: Pille darunter. „Online“ setzt nur der Tipp des Nutzers.
    private func begun(_ cell: BoardCell, mark: OfferMark) -> some View {
        let large = typeSize.isAccessibilitySize
        let name = Boerse.find(cell.boerse).name
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Button { onResume(cell) } label: { label(cell, mark: mark, missing: [], arrow: false, leads: true) }
                .accessibilityHint(T("show.publish.continue", name))
                .accessibilityIdentifier("offerResume." + cell.boerse.rawValue)
            if mark == .asks {
                QuietPill(label: T("show.publish.online.short"), spoken: T("ww277.offer.online", name)) { onOnline(cell.boerse) }
                    .accessibilityIdentifier("isOnline." + cell.boerse.rawValue)
                    .padding(.bottom, large ? 12 : 0)
            }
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

    /// `leads`: kleiner Pfeil gleich hinter dem Stand, weil rechts eine Pille steht.
    private func label(_ cell: BoardCell, mark: OfferMark, missing: [BoerseField], arrow: Bool, leads: Bool = false) -> some View {
        let style = SurfaceStyle.current
        let name = Boerse.find(cell.boerse).name
        // Die Zahl für das ganze Teil steht darüber; hier, was genau dieser Börse fehlt. Sehr große Schrift: nur wie viele.
        let part = mark == .incomplete ? MissingFlow.categoryPart(item) : nil
        let shown = mark != .incomplete ? mark.text
            : typeSize.isAccessibilitySize ? MissingNamesLine.count(missing.count) : MissingNamesLine.text(missing, part: part, most: 2)
        let spoken = mark == .incomplete ? MissingNamesLine.text(missing, part: part, all: true) : mark.text
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                // Der Name ist ein Wort: Er wächst nur so weit, dass er nicht getrennt wird.
                Text(verbatim: name).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    if let symbol = mark.symbol {
                        Image(systemName: symbol).font(.footnote.weight(.bold)).foregroundStyle(style.accentText.color)
                    }
                    Text(shown).fontWeight(mark.isTask ? .medium : .regular)
                        .foregroundStyle(mark.isTask ? style.accentText.color : isStrong ? style.primaryText.color : style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    if leads { Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(style.secondaryText.color) }
                }
                .font(isStrong ? .callout : .subheadline)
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
        .accessibilityLabel(name + ", " + spoken)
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

/// Eine Runde „Veröffentlichen“.
struct PublishRun: Identifiable {
    let id = UUID()
    let cells: [BoardCell]
}

/// Eine Runde „Fehlendes ergänzen“ für die angehakten Inserate.
struct MissingRun: Identifiable {
    let id = UUID()
    let cells: [BoardCell]
    /// Mit dieser Angabe beginnen (in der Liste angetippt).
    var first: BoerseField? = nil
}

/// „Fehlendes ergänzen“: eine Frage je Seite, für alle Börsen zugleich. Jede Antwort ist sofort gespeichert; Schließen geht jederzeit.
struct MissingSheet: View {
    let items: [ClosetItem]
    let run: MissingRun
    /// Alle Fragen sind beantwortet oder übersprungen (nicht beim Schließen mittendrin).
    var onDone: () -> Void = {}
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var asked: Set<String> = []

    var body: some View {
        let questions = MissingFlow.starting(with: run.first, MissingFlow.questions(run.cells, items: items, showPrice: showPrice, asked: asked))
        Group {
            if let question = questions.first, let item = items.first(where: { $0.id == question.itemID }) {
                MissingPage(question: question, item: item, left: questions.count, namesItem: Set(run.cells.map(\.itemID)).count > 1,
                            onClose: { dismiss() }, onSkip: { asked.insert(question.id) }, onAnswer: { answer in
                                MissingFlow.save(answer, for: question, item: item, showPrice: showPrice)
                                context.keep()
                                asked.insert(question.id)
                            })
                    .id(question.id)
            } else {
                Color.clear.onAppear { onDone(); dismiss() }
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
    /// „Für alle“ gewählt: bewusst ohne Bereich.
    @State private var forAll = false
    /// Nur diese Hälfte der Kategorie ist offen; „Ändern“ fragt wieder beides.
    @State private var part: MissingFlow.CategoryPart?
    @State private var remember = true
    /// Vorbelegter Betrag; unverändert übernommen gilt er als gewählter Vorschlag.
    @State private var suggestion: Double?
    @FocusState private var focused: Bool

    /// „Ohne …“ als Wert der Auswahl.
    private static let without = "–"

    private var answer: MissingAnswer? {
        let typed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        switch question.field {
        case .category:
            if part == .who, audience == nil, !forAll { return nil }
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
            .padding(.top, 14)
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

    private var title: String { part?.question ?? BoerseAssistant.fieldName(question.field) }

    private var header: some View {
        let style = SurfaceStyle.current
        let names = question.boersen.map { Boerse.find($0).name }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .center) {
                Text(MissingNamesLine.count(left))
                    .font(.subheadline).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Spacer(minLength: 12)
                Button(action: onClose) { RoundIcon(systemImage: "xmark", onPage: true) }.buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                    .accessibilityIdentifier("missingClose")
            }
            Text(title).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 1)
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
            SizeChips(sizes: shoes ? MissingField.shoeSizes : MissingField.letterSizes, selected: choice, onPick: pick)
            field(keyboard: .default)
            chips([(Self.without, FactPick.noneTitle(.size))])
        case .condition: chips(FactPick.grades.map { ($0, FactPick.gradeTitle($0)) })
        case .price: priceField
        case .priceKind: chips([(PriceKind.fixed.rawValue, PriceKind.fixed.label), (PriceKind.negotiable.rawValue, T("show.price.negotiable"))])
        case .shipping: wideChips([ShippingChoice.ship, .both, .pickup].map { ($0.rawValue, $0.title) })
        case .parcelSize: chips(ParcelSize.choices.map { ($0.rawValue, $0.title) })
        case .location: zipField
        case .photos, .title, .description, .color: field(keyboard: .default)
        }
    }

    private func chips(_ options: [(value: String, label: String)]) -> some View {
        ChipFlow {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                ChoiceChip(label: option.label, on: choice == option.value) { pick(option.value) }
            }
        }
    }

    /// Wenige lange Möglichkeiten: je eine Zeile über die ganze Breite.
    private func wideChips(_ options: [(value: String, label: String)]) -> some View {
        let style = SurfaceStyle.current
        return VStack(spacing: 8) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                let on = choice == option.value
                let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
                Button { Haptics.tick(); pick(option.value) } label: {
                    Text(option.label).font(.body.weight(on ? .semibold : .medium)).foregroundStyle(style.primaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 23).padding(.vertical, 8)
                        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                        .background(on ? style.secondaryButtonFill.color : Color.clear, in: shape)
                        .overlay(shape.strokeBorder(on ? style.primaryText.color : style.chipBorder.color, lineWidth: on ? 2 : 1))
                        .contentShape(shape)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    /// Postleitzahl groß wie der Preis; ein Tipp irgendwo in der Zeile setzt den Cursor.
    private var zipField: some View {
        TextField(text: $text, prompt: Text(verbatim: "")) { Text(BoerseAssistant.fieldName(.location)) }
            .keyboardType(.numberPad)
            .textContentType(.postalCode)
            .focused($focused)
            .font(.system(size: 56, weight: .light)).tracking(-2)
            .foregroundStyle(SurfaceStyle.current.primaryText.color)
            .tint(SurfaceStyle.current.accentText.color)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            .accessibilityIdentifier("missingField")
    }

    private func pick(_ value: String) {
        choice = value
        text = ""
        focused = false
    }

    @ViewBuilder
    private var categoryChoice: some View {
        switch part {
        case .who:
            ChipFlow { audienceChips }
            known(BoerseAssistant.fieldName(.category), kind.map(PlatformCategory.kindTitle))
        case .kind:
            ChipFlow { kindChips }
            known(T("missing.category.who"), audience.map(MissingFlow.audienceName))
        case nil:
            group(T("missing.category.kind")) { kindChips }
            group(T("missing.category.who")) { audienceChips }
        }
    }

    private var kindChips: some View {
        ForEach(PlatformCategory.Kind.allCases, id: \.self) { option in
            ChoiceChip(label: PlatformCategory.kindTitle(option), on: kind == option) { kind = option }
        }
    }

    @ViewBuilder
    private var audienceChips: some View {
        ForEach(PlatformCategory.Audience.allCases, id: \.self) { option in
            ChoiceChip(label: MissingFlow.audienceName(option), on: audience == option) {
                audience = audience == option ? nil : option
                forAll = false
            }
        }
        ChoiceChip(label: T("missing.category.all"), on: forAll) {
            forAll.toggle()
            audience = nil
        }
    }

    /// Was schon feststeht, als Zeile; „Ändern“ öffnet wieder beide Fragen.
    @ViewBuilder
    private func known(_ title: String, _ value: String?) -> some View {
        if let value {
            let style = SurfaceStyle.current
            VStack(spacing: 0) {
                RowLine()
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.subheadline).foregroundStyle(style.secondaryText.color)
                        Text(value).font(.body).foregroundStyle(style.primaryText.color)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                    Spacer(minLength: 0)
                    QuietPill(label: T("result.ownPrice.change"), spoken: T("result.ownPrice.change") + ", " + title) { WWMotion.change { part = nil } }
                        .accessibilityIdentifier("missingChange")
                }
                .padding(.vertical, 12)
                RowLine()
            }
        }
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: @escaping () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.body.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ChipFlow(content: content)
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
        let example = question.field == .size ? "M, 38, W32/L34" : ""
        return TextField(text: $text, prompt: Text(verbatim: example).foregroundStyle(style.secondaryTextOnTint.color),
                         axis: question.field == .description ? .vertical : .horizontal) {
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
        if question.field == .category { part = MissingFlow.categoryPart(item) }
        Announce.sayAfterTransition(title)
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
