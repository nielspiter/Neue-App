import SwiftData
import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Seite eines Teils (`LookVariant.bold`, Entwurf Runde 21 „inserat-a“): das Teil freigestellt, die eine offene Frage als
// Überschrift mit Antworten zum Tippen, darunter Preis, Angaben und Text als drei Zeilen, unten ein Knopf. `ItemResultView` (nach dem Foto)
// und `StackItemView` (aus der Startseite) geben Daten und Handlungen hinein.

/// Was auf der Seite im Mittelpunkt steht.
enum DraftFocus: Equatable {
    case size([String])
    case works(ItemFunction?)
    case dimensions
    case condition
    case brand(String)
    case price
    case missing(DraftAsk)
    /// Alles da.
    case ready
    /// Schon übergeben, online oder verkauft: der Stand.
    case state(String)
}

/// Reihenfolge der Fragen und was der Knopf sagt (reine Regeln, testbar).
enum BoldDraftRule {
    /// Größe, Funktion und Maße zuerst (das fragen Käufer), dann Unsicheres, dann der Preis, zuletzt, was nur die Börsen wissen wollen.
    static func focus(missing: MissingField?, sizes: [String], conditionUnsure: Bool, brand: String?, priceOpen: Bool, asks: [DraftAsk]) -> DraftFocus {
        switch missing {
        case .size?: return .size(sizes)
        case .works(let value)? where value == nil: return .works(nil)
        case .dimensions(let text)? where text.isEmpty: return .dimensions
        default: break
        }
        if conditionUnsure { return .condition }
        if let brand { return .brand(brand) }
        if priceOpen { return .price }
        if let ask = asks.first(where: { $0.field != .size && $0.field != .price }) { return .missing(ask) }
        return .ready
    }

    /// Unbekannte Stufe oder „neu mit Etikett“ trotz Mangel: Das entscheidet der Verkäufer.
    static func conditionUnsure(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        guard !confirmed.contains(FactPick.Field.condition.rawValue) else { return false }
        let grade = analysis.condition.grade
        return !FactPick.grades.contains(grade) || (grade == "new_with_tags" && !Selling.flawsText(analysis).isEmpty)
    }

    /// Gelesene, aber nicht sichere Marke.
    static func unsureBrand(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> String? {
        let id = FactPick.Field.brand.rawValue
        guard !confirmed.contains(id), !confirmed.contains(FactPick.noneID(.brand)) else { return nil }
        return Selling.factsToConfirm(analysis).first { $0.id == id && $0.isUnsure }?.value
    }

    /// Was dem Inserat nach dem Teilen fehlt, auch wenn es bewusst weggelassen ist.
    static func gaps(asks: [DraftAsk], sizeOpen: Bool, priceOpen: Bool) -> [BoerseField] {
        var fields: [BoerseField] = []
        if sizeOpen { fields.append(.size) }
        if priceOpen { fields.append(.price) }
        return fields + asks.map(\.field).filter { !fields.contains($0) }
    }

    /// Alles beim Namen: für VoiceOver, die Rückfrage und sehr große Schrift.
    static func gapText(_ fields: [BoerseField]) -> String? {
        guard !fields.isEmpty else { return nil }
        let names: [String] = fields.map { BoerseAssistant.fieldName($0) }
        return T("draft.gap", names.joined(separator: ", "))
    }

    /// Über dem Knopf: was fehlt, beim Namen. Wo man es ergänzt (`way`), zeigt dort der Pfeil und hört VoiceOver; ohne Pfeil steht es
    /// dabei. Die Angabe, nach der die Überschrift gerade fragt, steht nicht noch einmal dabei, außer sie ist die einzige.
    static func gapHint(_ fields: [BoerseField], focus: DraftFocus) -> (lead: String, way: String)? {
        guard !fields.isEmpty else { return nil }
        let asked = askedField(focus)
        let rest: [BoerseField] = fields.filter { $0 != asked }
        let shown: [BoerseField] = rest.isEmpty ? fields : rest
        let names: String = shown.map { BoerseAssistant.fieldName($0) }.joined(separator: ", ")
        let lead = T(shown.count < fields.count ? "draft.gap.also" : "draft.gap.names", names)
        return (lead, T(rest.isEmpty ? "draft.gap.go" : "draft.gap.below"))
    }

    /// Die Zeile über dem Knopf: „Noch offen: 5“ und darunter die Namen, ohne die Angabe, nach der die Überschrift gerade fragt.
    static func gapRow(_ fields: [BoerseField], focus: DraftFocus) -> (title: String, names: String)? {
        let asked = askedField(focus)
        let rest: [BoerseField] = fields.filter { $0 != asked }
        guard !rest.isEmpty else { return nil }
        return (T("draft.gap.open", rest.count), rest.map { BoerseAssistant.fieldName($0) }.joined(separator: ", "))
    }

    /// Fehlen Angaben, sagt der Knopf, dass so nur unvollständig geteilt wird, und weiterhin, dass der Tipp bestätigt.
    static func shareTitle(_ title: String, confirms: Bool, quiet: Bool, gaps: [BoerseField]) -> String {
        // „Inserat ohne Preis teilen“ sagt schon selbst, was fehlt.
        guard quiet, !gaps.contains(.price) else { return title }
        return T(confirms ? "draft.share.partConfirm" : "draft.share.part")
    }

    /// Wohin die Zeile über dem Knopf führt: zur ersten Angabe, nach der die Überschrift nicht ohnehin schon fragt.
    static func gapTarget(_ fields: [BoerseField], focus: DraftFocus) -> BoerseField? {
        let asked = askedField(focus)
        return fields.first { $0 != asked }
    }

    static func askedField(_ focus: DraftFocus) -> BoerseField? {
        switch focus {
        case .size: return .size
        case .condition: return .condition
        case .brand: return .brand
        case .price: return .price
        case .missing(let ask): return ask.field
        case .works, .dimensions, .ready, .state: return nil
        }
    }

    /// Solange eine Frage offen ist und Angaben fehlen, führt die Antwort; Teilen geht schon, tritt aber zurück.
    static func sharesQuietly(focus: DraftFocus, gaps: [BoerseField]) -> Bool {
        switch focus {
        case .ready, .state: return false
        default: return !gaps.isEmpty
        }
    }
}

/// Größen zum Tippen, passend zum Teil. Freie Eingabe und „Ohne Größe“ stehen immer darunter.
enum SizeChoice {
    static let kidsShoes: [String] = (20...34).map { String($0) }
    static let kids: [String] = numbers(86, 164, step: 6)
    static let jeans = ["W26", "W27", "W28", "W29", "W30", "W31", "W32", "W33", "W34", "W36", "W38", "W40"]
    static let womenTrousers: [String] = numbers(34, 48, step: 2)
    static let menTrousers: [String] = numbers(44, 60, step: 2)
    static let trousers: [String] = numbers(34, 56, step: 2)

    private static func numbers(_ first: Int, _ last: Int, step: Int) -> [String] {
        stride(from: first, through: last, by: step).map { String($0) }
    }

    static func sizes(for analysis: ResaleAnalysis, confirmed: Set<String> = []) -> [String] {
        let group = analysis.itemGroup ?? ""
        let audience = PlatformCategory.audience(analysis, confirmed: confirmed)
        let forKids = audience?.isKids == true || group.hasPrefix("kids")
        if MissingField.isShoe(analysis) { return forKids ? kidsShoes : MissingField.shoeSizes }
        if forKids { return kids }
        switch PlatformCategory.kind(analysis, confirmed: confirmed) {
        case .jeans?: return jeans
        case .trousers?: break
        case nil where group == "jeans_trousers": break
        default: return MissingField.letterSizes
        }
        switch audience {
        case .women?: return womenTrousers
        case .men?: return menTrousers
        default: return trousers
        }
    }

    /// So viele nebeneinander, dass jede Größe ganz in ihren Knopf passt.
    static func columns(_ count: Int, widest: CGFloat, width: CGFloat, gap: CGFloat) -> Int {
        guard count > 1 else { return 1 }
        var columns = count <= 6 || count % 6 == 0 ? min(count, 6) : 7
        while columns > 2 {
            let one: CGFloat = (width - gap * CGFloat(columns - 1)) / CGFloat(columns)
            if widest * 1.06 + 8 <= one { break }
            columns -= 1
        }
        return columns
    }
}

/// Die Zeile mit allem, was der Knopf unten bestätigt.
struct BoldFacts: Equatable {
    let title: String
    let detail: String
    let checked: Bool

    static func make(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> BoldFacts {
        let required = Selling.requiredFacts(analysis)
        let own = Selling.factsToConfirm(analysis).filter { $0.isUnsure && confirmed.contains($0.id) }
        let facts = (required + own).filter { $0.id != "condition" }
        let brand = facts.first { $0.id == "brand" }?.value
        let state = analysis.condition.title
        let small: String = state.prefix(1).lowercased() + String(state.dropFirst())
        let title = brand.map { $0 + ", " + small } ?? state
        let rest: [String] = facts.filter { $0.id != "brand" }.map(\.value) + [Selling.flawsText(analysis)]
        return BoldFacts(title: title, detail: rest.filter { !$0.isEmpty }.joined(separator: " · "),
                         checked: required.allSatisfy { confirmed.contains($0.id) })
    }
}

/// Der Knopf unten: teilt das Inserat und bestätigt dabei die sicheren Angaben.
struct BoldShare {
    let title: String
    var enabled = true
    /// Was der Tipp bestätigt; `nil` = schon bestätigt.
    let confirms: String?
    let gaps: [BoerseField]
    let action: () -> Void
}

/// Merkt sich, ob die Zeile mit den Angaben schon ganz über dem Knopf zu sehen war. Kein `Observable`: Rollen soll nichts neu zeichnen.
@MainActor
final class SeenFacts {
    private var bar: CGFloat = 0
    private var row: CGFloat = 0
    private var key = ""
    private var seen = false

    func note(bar value: CGFloat) {
        bar = value
        check()
    }

    /// `key`: der Wortlaut; ändert er sich, zählt nur noch das Neue.
    func note(row value: CGFloat, key new: String) {
        if key != new { seen = false }
        key = new
        row = value
        check()
    }

    private func check() {
        if row > 0, bar > 0, row <= bar + 1 { seen = true }
    }

    func saw(_ wanted: String) -> Bool { seen && key == wanted }
}

struct BoldDraftPage<Menu: View, Head: View, Rest: View, Destination: View, Bottom: View>: View {
    /// Das freigestellte Teil in der gegebenen Größe.
    let picture: (CGSize, @escaping (PhotoWeakness?) -> Void) -> CutoutPicture
    let photos: [Data]
    let title: String
    let focus: DraftFocus
    let analysis: ResaleAnalysis
    let confirmed: Set<String>
    /// `nil`: Preisanzeige aus.
    let price: DraftPrice?
    /// Vorgeschlagener Betrag für die Frage nach dem Preis.
    let suggestion: String?
    let missing: MissingField?
    let asks: [DraftAsk]
    let rows: [DraftRow]
    /// Verkauft: Fotohinweis und Text entfallen.
    var sold = false
    let closes: Bool
    let onClose: () -> Void
    let onRetake: () -> Void
    let onAsk: (BoerseField) -> Void
    let onSize: (String?) -> Void
    let onWorks: (ItemFunction) -> Void
    let onGrade: (String) -> Void
    /// `true`: Marke stimmt, `false`: ohne Marke.
    let onBrand: (Bool) -> Void
    /// `true`: Vorschlag nehmen, `false`: ohne Preis.
    let onPrice: (Bool) -> Void
    /// `nil`: Der Stand hat einen anderen Hauptknopf (`bottom`).
    let share: BoldShare?
    @Binding var route: DraftRoute?
    var ownsPages = true
    @ViewBuilder let menu: () -> Menu
    @ViewBuilder let head: () -> Head
    /// Börsen; darunter folgen die übrigen Fragen und Zeilen.
    @ViewBuilder let markets: () -> Rest
    let notes: AnyView
    @ViewBuilder let destination: (DraftRoute) -> Destination
    @ViewBuilder let bottom: () -> Bottom

    @State private var weakness: PhotoWeakness?
    @State private var enlarged = false
    @State private var typesSize = false
    @State private var sizeText = ""
    @State private var asksWorks = false
    @State private var asksShare = false
    @State private var facts = SeenFacts()
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }

    private var isQuiet: Bool {
        guard let share, share.enabled else { return false }
        return BoldDraftRule.sharesQuietly(focus: shownFocus, gaps: share.gaps)
    }

    private var shownFocus: DraftFocus {
        if asksWorks, case .works(let value)? = missing { return .works(value) }
        return focus
    }

    private var photoRange: ClosedRange<CGFloat> {
        // Frage, Antworten, drei Zeilen und der Hinweis am Knopf: Auf kleinen iPhones gibt das Bild den Platz her.
        if PhoneSize.isShort { return (isQuiet ? 108 : 150)...256 }
        return 190...380
    }

    var body: some View {
        FoldPage(range: photoRange, ownHeight: large, top: 24, next: AnyView(marketRows)) {
            cutout
        } fold: {
            VStack(alignment: .leading, spacing: 0) {
                if !sold, let weakness { WeakPhotoLine(weakness: weakness, onRetake: onRetake).padding(.top, 10) }
                // Die Zeile mit dem Offenen ist auf kleinen iPhones eine Zeile höher: Der Platz kommt aus den Abständen, nicht vom Bild.
                question.padding(.top, PhoneSize.isShort ? (isQuiet ? 8 : 12) : 22)
                mainRows.padding(.top, PhoneSize.isShort ? (isQuiet ? 3 : 6) : 14)
                Color.clear.frame(height: 4)
            }
            .padding(.horizontal, 20)
        } rest: {
            VStack(alignment: .leading, spacing: 0) {
                moreRows
                if large, let gap = share.flatMap({ BoldDraftRule.gapText($0.gaps) }) {
                    gapLine(Text(gap + " " + T("draft.gap.go"))).padding(.top, 20)
                }
                notes.padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .overlay(alignment: .top) { floating }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) { foot }
        .background { SwipeBack().accessibilityHidden(true) }
        .toolbar(.hidden, for: .navigationBar, .tabBar)
        .modifier(DraftOwnPages(isOn: ownsPages, route: $route, destination: destination))
        .fullScreenCover(isPresented: $enlarged) { OriginalPhotoSheet(photos: photos) }
        .alert(T("check.size"), isPresented: $typesSize) {
            TextField("M, 38, W32/L34", text: $sizeText)
            Button(T("size.question.add")) {
                if !sizeText.trimmingCharacters(in: .whitespaces).isEmpty { onSize(sizeText) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(share.map { shareTitle($0) } ?? "", isPresented: $asksShare) {
            Button(T("draft.share.go")) { shareAfterAlert() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(shareNote)
        }
    }

    private var marketRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            RowLine()
            markets()
        }
        .padding(.horizontal, 20)
    }

    // MARK: Bild und Kopf

    private var cutout: some View {
        Button { enlarged = true } label: {
            GeometryReader { proxy in
                picture(proxy.size) { weakness = $0 }
            }
            .frame(height: large ? 150 : nil)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!photos.isEmpty)
        .padding(.horizontal, 27)
        .accessibilityLabel(T("photos.a11y", 1))
        .accessibilityIdentifier("draft.photo")
    }

    private var floating: some View {
        HStack {
            Button(action: onClose) { RoundIcon(systemImage: closes ? "xmark" : "chevron.left", onPage: true) }
                .accessibilityLabel(T(closes ? "common.close" : "show.back"))
            Spacer()
            SwiftUI.Menu { menu() } label: { RoundIcon(systemImage: "ellipsis", onPage: true) }
                .accessibilityLabel(T("result.more"))
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    // MARK: Die eine Frage

    private var question: some View {
        let style = SurfaceStyle.current
        let words = questionWords
        // Sehr große Schrift: Der Grund steht unter der Antwort.
        let reason = Text(words.reason).font(.subheadline).foregroundStyle(style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        return VStack(alignment: .leading, spacing: 0) {
            Balanced {
                Text(words.title).font((PhoneSize.isShort || large ? Font.title2 : .title).weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityAddTraits(.isHeader)
            if !words.reason.isEmpty, !large { reason.padding(.top, 3) }
            head()
            answers
            if !words.reason.isEmpty, large { reason.padding(.top, 10) }
        }
    }

    private var questionWords: (title: String, reason: String) {
        switch shownFocus {
        case .size:
            let boersen = asks.first { $0.field == .size }?.boersen ?? []
            return (T("draft.ask.size"), DraftAsk.why(boersen) + (boersen.isEmpty ? "" : " " + T("draft.size.later")))
        case .works: return (T("show.works.title"), DraftAsk.why([]))
        case .dimensions: return (T("show.dims.title"), DraftAsk.why([]))
        case .condition: return (T("draft.ask.condition"), T("draft.unsure"))
        case .brand(let name): return (T("draft.ask.brand", name), T("draft.unsure"))
        case .price: return (T("draft.ask.price"), T("draft.price.rule"))
        case .missing(let ask): return (ask.part?.question ?? T("show.offer.missing.one", ask.title), DraftAsk.why(ask.boersen))
        // Bestätigt der Knopf noch Angaben, ist die Überschrift die Frage dazu; erst danach ist es „bereit“.
        case .ready: return (T(share?.confirms == nil ? "draft.ready" : "draft.check"), title)
        case .state(let text): return (text, title)
        }
    }

    @ViewBuilder
    private var answers: some View {
        switch shownFocus {
        case .size(let sizes):
            VStack(alignment: .leading, spacing: 0) {
                SizeGrid(sizes: sizes) { onSize($0) }.padding(.top, 14)
                ChipFlow {
                    BoldChip(label: T("show.size.other")) { typesSize = true }.accessibilityIdentifier("sizeOther")
                    BoldChip(label: T("show.size.without")) { onSize(nil) }.accessibilityIdentifier("sizeWithout")
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, PhoneSize.isNarrow ? 5 : 7)
            }
        case .works:
            chips(ItemFunction.allCases.map { option in
                Chip(label: option.label) {
                    asksWorks = false
                    onWorks(option)
                }
            })
        case .dimensions:
            AnswerButton(text: T("show.dims.add")) { route = .facts }.padding(.top, 14).accessibilityIdentifier("draft.dimensions")
        case .condition:
            chips(FactPick.grades.map { grade in Chip(label: FactPick.gradeTitle(grade)) { onGrade(grade) } })
        case .brand(let name):
            chips([Chip(label: T("pick.confirm", name)) { onBrand(true) }, Chip(label: T("pick.brand.none")) { onBrand(false) },
                   Chip(label: T("check.edit")) { route = .facts }])
        case .price:
            chips(priceChips)
        case .missing(let ask):
            AnswerButton(text: ask.value.isEmpty || ask.part != nil ? T("show.ask.enter") : ask.value) { onAsk(ask.field) }
                .padding(.top, 14)
                .accessibilityIdentifier("ask." + ask.field.rawValue)
        case .ready, .state:
            EmptyView()
        }
    }

    private struct Chip {
        let label: String
        let action: () -> Void
    }

    private var priceChips: [Chip] {
        var list: [Chip] = []
        if let suggestion { list.append(Chip(label: T("draft.price.take", suggestion)) { onPrice(true) }) }
        list.append(Chip(label: T("result.ownPrice.placeholder")) { route = .price })
        list.append(Chip(label: T("show.price.none")) { onPrice(false) })
        return list
    }

    private func chips(_ list: [Chip]) -> some View {
        ChipFlow {
            ForEach(Array(list.enumerated()), id: \.offset) { _, chip in
                BoldChip(label: chip.label, action: chip.action)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.top, 14)
    }

    // MARK: Zeilen

    private var mainRows: some View {
        let known = BoldFacts.make(analysis, confirmed: confirmed)
        let key = share?.confirms ?? ""
        return VStack(alignment: .leading, spacing: 0) {
            if let price {
                Button { route = .price } label: {
                    BoldRow(lead: price.amount, note: price.note, detail: nil, value: sold ? "" : Selling.orientationRangeText(analysis) ?? "")
                }
                .accessibilityIdentifier("draft.price")
                RowLine()
            }
            Button { route = .facts } label: {
                BoldRow(lead: known.title, note: nil, detail: known.detail, value: known.checked || share == nil ? "" : T("show.filter.check"), open: true)
            }
            .background {
                GeometryReader { proxy in
                    let bottom: CGFloat = proxy.frame(in: .global).maxY
                    Color.clear
                        .onAppear { facts.note(row: bottom, key: key) }
                        .onChange(of: bottom) { _, new in facts.note(row: new, key: key) }
                        .onChange(of: key) { _, new in facts.note(row: bottom, key: new) }
                }
                .accessibilityHidden(true)
            }
            .accessibilityIdentifier("draft.facts")
            if !sold {
                RowLine()
                Button { route = .text } label: {
                    BoldRow(lead: T("draft.text.title"), note: nil, detail: nil, value: T("draft.text.show"), open: true)
                }
                .accessibilityIdentifier("draft.text")
            }
        }
        .buttonStyle(.plain)
    }

    /// Schon Beantwortetes zum Ändern, die übrigen Fragen der Börsen, dann Versand, Fotos und Hinweise.
    @ViewBuilder
    private var moreRows: some View {
        if case .works(let value?)? = missing, !asksWorks {
            Button { WWMotion.change { asksWorks = true } } label: { ShowcaseRow(title: T("show.works.title"), value: value.label) }
                .buttonStyle(.plain).accessibilityIdentifier("draft.works")
            RowLine()
        }
        if case .dimensions(let text)? = missing, !text.isEmpty {
            Button { route = .facts } label: { ShowcaseRow(title: T("show.dims.title"), value: text) }
                .buttonStyle(.plain).accessibilityIdentifier("draft.dimensions")
            RowLine()
        }
        ForEach(openAsks, id: \.field) { ask in
            Button { onAsk(ask.field) } label: { ShowcaseRow(title: ask.title, value: ask.row, open: true) }
                .buttonStyle(.plain).accessibilityIdentifier("ask." + ask.field.rawValue)
            RowLine()
        }
        ForEach(rows, id: \.route) { row in
            Button { route = row.route } label: { ShowcaseRow(title: row.title, value: row.value, open: row.open) }
                .buttonStyle(.plain).accessibilityIdentifier("draft." + row.route.rawValue)
            RowLine()
        }
    }

    /// Größe und Preis stehen schon oben.
    private var openAsks: [DraftAsk] {
        var current: BoerseField?
        if case .missing(let ask) = shownFocus { current = ask.field }
        return asks.filter { $0.field != current && $0.field != .size && $0.field != .price }
    }

    // MARK: Fuß

    private var foot: some View {
        BottomArea {
            if let share {
                if !large, let hint = BoldDraftRule.gapHint(share.gaps, focus: shownFocus) {
                    gapRow(hint, row: BoldDraftRule.gapRow(share.gaps, focus: shownFocus),
                           target: BoldDraftRule.gapTarget(share.gaps, focus: shownFocus)).padding(.bottom, PhoneSize.isShort ? 3 : 8)
                }
                shareButton(share)
            } else {
                bottom()
            }
        }
        .background {
            GeometryReader { proxy in
                let top: CGFloat = proxy.frame(in: .global).minY
                Color.clear
                    .onAppear { facts.note(bar: top) }
                    .onChange(of: top) { _, new in facts.note(bar: new) }
            }
            .accessibilityHidden(true)
        }
    }

    private func shareTitle(_ share: BoldShare) -> String {
        BoldDraftRule.shareTitle(share.title, confirms: share.confirms != nil, quiet: isQuiet, gaps: share.gaps)
    }

    @ViewBuilder
    private func shareButton(_ share: BoldShare) -> some View {
        let button = Button { tapShare(share) } label: { ButtonText(shareTitle(share), short: T(isQuiet ? "draft.share.part" : "draft.share.go")) }
            .disabled(!share.enabled)
            .accessibilityIdentifier("shareDraft")
        if isQuiet {
            button.buttonStyle(BoldOutlineButtonStyle())
        } else {
            button.buttonStyle(SurfacePrimaryButtonStyle())
        }
    }

    /// Was noch fehlt, als Zeile wie die darüber: „Noch offen: 5“, rechts „Ergänzen“, darunter die Namen. Der Tipp führt zur ersten offenen Angabe;
    /// fragt die Überschrift schon danach, ist es nur ein Hinweis.
    @ViewBuilder
    private func gapRow(_ hint: (lead: String, way: String), row: (title: String, names: String)?, target: BoerseField?) -> some View {
        if let target, let row {
            let style = SurfaceStyle.current
            Button {
                Haptics.tick()
                if target == .size { typesSize = true } else { onAsk(target) }
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 8) {
                        Text(row.title).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                            .lineLimit(1).minimumScaleFactor(0.8)
                        Spacer(minLength: 4)
                        Text(T("show.offer.complete.short")).font(.subheadline.weight(.medium)).foregroundStyle(style.accentText.color)
                            .lineLimit(1).layoutPriority(1)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryText.color)
                    }
                    GapWords(text: row.names, isDetail: true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(hint.lead)
            .accessibilityHint(hint.way)
            .accessibilityIdentifier("draft.gap")
        } else {
            GapWords(text: hint.lead + " " + hint.way)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(hint.lead + " " + hint.way)
                .accessibilityIdentifier("draft.gap")
        }
    }

    private func gapLine(_ text: Text) -> some View {
        text.font(.subheadline).foregroundStyle(SurfaceStyle.current.primaryText.color)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier("draft.gap")
    }

    /// Stand die Zeile mit den Angaben noch nicht ganz über dem Knopf, nennt eine Rückfrage, was der Tipp bestätigt. Sehr große Schrift: auch,
    /// was fehlt, denn das steht dort nicht am Knopf.
    private func tapShare(_ share: BoldShare) {
        let unseen: Bool = share.confirms.map { !facts.saw($0) } ?? false
        if unseen || (large && !share.gaps.isEmpty) { asksShare = true } else { share.action() }
    }

    private var shareNote: String {
        guard let share else { return "" }
        let lines: [String?] = [share.confirms.map { T("result.handover.summary", $0) }, BoldDraftRule.gapText(share.gaps)]
        return lines.compactMap { $0 }.joined(separator: "\n\n")
    }

    /// Erst wenn die Rückfrage zu ist, sonst öffnet das nächste Blatt nicht.
    private func shareAfterAlert() {
        let action = share?.action
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { action?() }
    }
}

/// Hinweis über dem Knopf, Wort für Wort gesetzt: So trennt iOS kein Wort am Zeilenende („Paket-größe“).
private struct GapWords: View {
    let text: String
    /// Kleiner und grau unter einer Zeile, sonst ein ganzer Hinweis.
    var isDetail = false
    @ScaledMetric(relativeTo: .subheadline) private var space: CGFloat = 4

    var body: some View {
        let words: [String] = text.split(separator: " ").map(String.init)
        FlowLayout(spacing: space) {
            ForEach(words.indices, id: \.self) { index in
                Text(verbatim: words[index]).lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .font(isDetail ? .footnote : .subheadline)
        .foregroundStyle(isDetail ? SurfaceStyle.current.secondaryText.color : SurfaceStyle.current.primaryText.color)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zweiter Knopf mit kräftigem Rand: tritt hinter die Antwort zurück, sieht aber nie gesperrt aus.
struct BoldOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { BoldOutlineButtonBody(configuration: configuration) }
}

private struct BoldOutlineButtonBody: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)
        configuration.label
            .font(ButtonLargeType.font(typeSize))
            .foregroundStyle(style.primaryText.color)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: ButtonLargeType.height(typeSize, normal: style.effectiveButtonHeight))
            .background(style.background.color, in: shape)
            .overlay(shape.strokeBorder(style.primaryText.color, lineWidth: 1.5))
            .contentShape(shape)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Größen in gleich breiten Knöpfen; so viele nebeneinander, wie ganz hineinpassen.
struct SizeGrid: View {
    let sizes: [String]
    let onPick: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let gap: CGFloat = PhoneSize.isNarrow ? 5 : 7
        let widest = WordWidth.widest(sizes, style: .body, weight: .medium, type: min(typeSize, .accessibility2))
        let count = SizeChoice.columns(sizes.count, widest: widest, width: PhoneSize.size.width - 40, gap: gap)
        let columns: [GridItem] = Array(repeating: GridItem(.flexible(minimum: 0), spacing: gap), count: count)
        LazyVGrid(columns: columns, spacing: gap) {
            ForEach(sizes, id: \.self) { size in
                BoldChip(label: size, wide: true) { onPick(size) }
                    .accessibilityLabel(T("result.size", size))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Antwort zum Tippen: graue Pille ohne Rand.
struct BoldChip: View {
    let label: String
    /// Füllt seine Spalte.
    var wide = false
    let action: () -> Void

    var body: some View {
        let style = SurfaceStyle.current
        Button {
            Haptics.tick()
            action()
        } label: {
            Text(label).font(.body.weight(.medium)).foregroundStyle(style.primaryText.color)
                .lineLimit(wide ? 1 : nil)
                .multilineTextAlignment(.center)
                .padding(.horizontal, wide ? 2 : 16).padding(.vertical, wide ? 0 : 8)
                .frame(minWidth: wide ? 0 : 48, maxWidth: wide ? .infinity : nil, minHeight: PhoneSize.isShort ? 44 : 48)
                .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Zeile mit kräftigem Anfang, leiser zweiter Zeile und dem Weg rechts.
struct BoldRow: View {
    let lead: String
    let note: String?
    let detail: String?
    let value: String
    var open = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        HStack(spacing: 8) {
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    words
                    if let detail, !detail.isEmpty {
                        Text(detail).font(.subheadline).foregroundStyle(style.secondaryText.color)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                if !large { Spacer(minLength: 0) }
                if !value.isEmpty {
                    Text(value).font(.subheadline.weight(open ? .medium : .regular))
                        .foregroundStyle(open ? style.accentText.color : style.secondaryText.color)
                        .lineLimit(large ? nil : 1)
                        .layoutPriority(1)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
            }
            if large { Spacer(minLength: 0) }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryText.color)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: PhoneSize.isShort ? 46 : 58, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var words: Text {
        let style = SurfaceStyle.current
        let first = Text(lead).font(.body.weight(.semibold)).foregroundColor(style.primaryText.color)
        guard let note else { return first }
        return first + Text(verbatim: " " + note).font(.body).foregroundColor(style.secondaryText.color)
    }
}

// MARK: - Titel und Beschreibung

/// Eigene Änderungen am Text („<Plattform>.title“, „<Plattform>.text“) und ihr Weg in die Inserate.
enum DraftEdits {
    private static let fields: [(ending: String, field: BoerseField)] = [(".title", .title), (".text", .description)]

    /// Der erste Wert, der beim Öffnen des Feldes darin steht, ist der Vorschlag.
    static func originals(_ known: [String: String], old: [String: String], new: [String: String]) -> [String: String] {
        var result = known
        for (key, value) in new where old[key] == nil && result[key] == nil { result[key] = value }
        return result
    }

    static func changed(_ edits: [String: String], originals: [String: String]) -> [String: String] {
        edits.filter { entry in originals[entry.key].map { $0 != entry.value } ?? false }
    }

    /// In die Inserate dieses Teils schreiben, damit genau dieser Text geteilt wird.
    @MainActor
    static func store(_ changed: [String: String], in item: ClosetItem, showPrice: Bool, now: Date = .now) {
        guard !changed.isEmpty else { return }
        for platform in ListingPlatform.allCases {
            guard let id = Boerse.ID(rawValue: platform.rawValue), item.draft(on: id) != nil else { continue }
            for entry in fields {
                guard let value = changed[platform.rawValue + entry.ending] else { continue }
                let proposal = BoerseDrafts.proposal(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(),
                                                     preferences: BoersePreferences.load(for: id), showPrice: showPrice, confirmed: item.confirmedFacts)
                item.setDraft(BoerseDrafts.overriding(item.draft(on: id), field: entry.field, value: value, proposal: proposal), on: id, now: now)
            }
        }
    }

    /// Wie `store`; gibt es noch kein Inserat, entstehen die für die gewählten Börsen.
    @MainActor
    static func keep(_ changed: [String: String], in item: ClosetItem, showPrice: Bool, now: Date = .now) {
        guard !changed.isEmpty, item.stage < .sold else { return }
        if Video12Offer.cells(items: [item]).isEmpty {
            let first = MissingFlow.firstMarkets(item)
            let edited = ListingPlatform.allCases.filter { platform in changed.keys.contains { $0.hasPrefix(platform.rawValue + ".") } }
            let markets: [Boerse.ID] = first.isEmpty ? edited.compactMap { Boerse.ID(rawValue: $0.rawValue) } : first
            Video12Offer.create(on: item, boersen: markets, now: now)
        }
        store(changed, in: item, showPrice: showPrice, now: now)
    }

    /// Schon geänderte Texte eines gespeicherten Teils.
    @MainActor
    static func load(_ item: ClosetItem, showPrice: Bool) -> [String: String] {
        var result: [String: String] = [:]
        for platform in ListingPlatform.allCases {
            guard let id = Boerse.ID(rawValue: platform.rawValue), let own = item.draft(on: id)?.overrides else { continue }
            let steps = Video12Offer.steps(for: item, boerse: id, showPrice: showPrice)
            for entry in fields where own[entry.field.rawValue] != nil {
                result[platform.rawValue + entry.ending] = steps.first { $0.field == entry.field }?.value ?? own[entry.field.rawValue]
            }
        }
        return result
    }
}

/// Seite „Titel und Beschreibung“: je Plattform ansehen, ändern und kopieren. Kopieren geht erst, wenn die Angaben bestätigt sind.
struct DraftTextPage: View {
    let analysis: ResaleAnalysis
    let confirmed: Set<String>
    /// Nur ein festgelegter Preis steht im Text.
    let price: Double?
    let priceKind: PriceKind?
    let shipping: ShippingSelection
    var titleOverride: String?
    var dimensions: String?
    @Binding var platform: ListingPlatform
    @Binding var edits: [String: String]
    let onConfirm: () -> Void
    let onCopied: () -> Void

    var body: some View {
        let open = !Selling.requiredFacts(analysis).allSatisfy { confirmed.contains($0.id) }
        DraftSubpage(title: T("draft.text.title")) {
            if open {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("result.handover.summary", Selling.bulkSummary(analysis))).font(.subheadline)
                        .foregroundStyle(SurfaceStyle.current.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    QuietPill(label: T("facts.confirm"), action: onConfirm).accessibilityIdentifier("confirmFacts")
                }
            }
            ListingDraftSection(analysis: analysis, price: price, confirmed: confirmed, platform: $platform, edits: $edits, selection: shipping,
                                priceKind: priceKind, showsCategory: true, titleOverride: titleOverride, dimensionsLine: dimensions, onCopied: onCopied)
        }
    }
}
