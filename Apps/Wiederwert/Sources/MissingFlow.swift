import Foundation
import PhotoCore

// „Fehlendes ergänzen“ (Design D3, 24.12.2026): Was einem Inserat fehlt, was der Hauptknopf damit tut und wo eine Antwort landet.
// Jede Angabe wird je Teil einmal für alle Börsen gefragt, die sie brauchen. Reine Regeln ohne Ansicht, damit Tests sie prüfen.

extension Video12Offer {
    /// Angaben, die dieses Inserat braucht und noch nicht hat. Nicht als fehlend zählt, was der Verkäufer bewusst weggelassen hat
    /// (ohne Marke, ohne Größe, ohne Preis) oder was hier nicht passt (Größe bei einem Stuhl, Paketgröße bei Abholung).
    static func missing(_ item: ClosetItem, boerse id: Boerse.ID, showPrice: Bool) -> [BoerseField] {
        let steps = Self.steps(for: item, boerse: id, showPrice: showPrice)
        let facts = item.confirmedFacts
        return BoerseDrafts.missing(steps, boerse: Boerse.find(id)).filter { field in
            switch field {
            case .brand: return !facts.contains(FactPick.noneID(.brand))
            case .size: return !facts.contains(FactPick.noneID(.size)) && item.analysis.map(Selling.needsSize) ?? true
            case .price, .priceKind: return !leavesPriceOut(item)
            case .parcelSize: return item.shippingSelection.size != .pickup
            default: return true
            }
        }
    }
}

/// Was der Hauptknopf unter den Inseraten tut. Eine Regel für alle Seiten.
enum OfferAction: Equatable {
    /// Nichts angehakt.
    case nothing
    /// Einem angehakten Inserat fehlt noch etwas.
    case complete
    case publish(Int)

    static func of(missing counts: [Int]) -> OfferAction {
        if counts.isEmpty { return .nothing }
        return counts.contains { $0 > 0 } ? .complete : .publish(counts.count)
    }

    static func of(_ cells: [BoardCell], items: [ClosetItem], showPrice: Bool) -> OfferAction {
        of(missing: cells.compactMap { cell in
            items.first { $0.id == cell.itemID }.map { Video12Offer.missing($0, boerse: cell.boerse, showPrice: showPrice).count }
        })
    }

    var title: String {
        switch self {
        case .complete: return T("show.offer.complete")
        case .nothing: return T("ww277.offer.publish", 0)
        case .publish(let count): return T("ww277.offer.publish", count)
        }
    }
}

/// Eine Frage: eine Angabe eines Teils, für alle Börsen, denen sie fehlt.
struct MissingQuestion: Equatable, Identifiable {
    let itemID: UUID
    let field: BoerseField
    let boersen: [Boerse.ID]

    var id: String { itemID.uuidString + "." + field.rawValue }
}

/// Die Antwort des Verkäufers auf eine Frage.
enum MissingAnswer: Equatable {
    case text(String)
    /// Bewusst ohne (Marke, Größe).
    case without
    case size(String)
    case grade(String)
    case category(PlatformCategory.Kind, PlatformCategory.Audience?)
    /// `suggested`: der Vorschlag, unverändert übernommen.
    case price(Double, suggested: Bool)
    case kind(PriceKind)
    case shipping(ShippingChoice, remember: Bool)
    case parcel(ParcelSize)
    case zip(String, remember: Bool)
}

enum MissingFlow {
    /// Die eine Zählung für Start, Teil, Inserate und „Fehlendes ergänzen“: was den angehakten Inseraten fehlt; gibt es noch keine, was ihnen
    /// nach dem Anlegen fehlen würde (Börsen wie zuletzt gewählt).
    static func open(_ item: ClosetItem, deselected: Set<BoardCell> = [], showPrice: Bool, defaults: UserDefaults = .standard) -> [MissingQuestion] {
        if startsFresh(item) { return before(item, boersen: firstMarkets(item, defaults: defaults), showPrice: showPrice) }
        return questions(Video12Offer.openCells(item, deselected: deselected), items: [item], showPrice: showPrice)
    }

    /// Noch kein Inserat und noch nirgends online: Die Börsen sind mit der letzten Wahl vorbelegt.
    static func startsFresh(_ item: ClosetItem) -> Bool { item.stage < .listed && Video12Offer.cells(items: [item]).isEmpty }

    static func firstMarkets(_ item: ClosetItem, defaults: UserDefaults = .standard) -> [Boerse.ID] {
        let chosen = BoerseSetup.load(defaults: defaults).chosen
        return Video12Offer.checked(chosen: chosen, stored: defaults.string(forKey: Video12Offer.checkedKey)).filter { !item.isAlreadyOn($0) }
    }

    /// Was in neuen Inseraten dieses Teils fehlen würde; der vorgeschlagene Preis gilt mit dem Anlegen.
    static func before(_ item: ClosetItem, boersen: [Boerse.ID], showPrice: Bool) -> [MissingQuestion] {
        guard let analysis = item.analysis else { return [] }
        let suggested = Video12Offer.suggestedPrice(of: item, showPrice: showPrice).map { PriceDecision(askingPrice: $0, origin: .chosen, kind: item.priceKind) }
        return questionsBefore(analysis, confirmed: item.confirmedFacts, shipping: item.shippingSelection,
                               decision: suggested ?? PriceDecision(askingPrice: item.askingPrice, origin: item.origin, kind: item.priceKind),
                               boersen: boersen, showPrice: showPrice)
    }

    /// Von der Kategorie ist nur noch eine Hälfte offen: für wen, oder was es ist. Nur danach wird gefragt.
    enum CategoryPart: Equatable {
        case who, kind

        var question: String { T(self == .who ? "missing.category.who" : "missing.category.kind") }
        /// In einer Aufzählung („Für wen, Marke, Größe“).
        var name: String { self == .who ? T("missing.category.who.name") : BoerseAssistant.fieldName(.category) }
    }

    static func categoryPart(_ analysis: ResaleAnalysis?, confirmed: Set<String>) -> CategoryPart? {
        guard let analysis else { return nil }
        switch (PlatformCategory.kind(analysis, confirmed: confirmed), PlatformCategory.audience(analysis, confirmed: confirmed)) {
        case (.some, nil): return .who
        case (nil, .some): return .kind
        default: return nil
        }
    }

    static func categoryPart(_ item: ClosetItem) -> CategoryPart? { categoryPart(item.analysis, confirmed: item.confirmedFacts) }

    /// Alle offenen Fragen: Teil für Teil, je Angabe eine. Nach jeder Antwort neu gerechnet; `asked` sind die in dieser Runde schon
    /// gestellten, damit keine zweimal kommt (auch keine übersprungene).
    static func questions(_ cells: [BoardCell], items: [ClosetItem], showPrice: Bool, asked: Set<String> = []) -> [MissingQuestion] {
        items.flatMap { item -> [MissingQuestion] in
            let boersen = BoerseSetup.ordered(cells.filter { $0.itemID == item.id }.map(\.boerse))
            let open = boersen.map { (id: $0, fields: Video12Offer.missing(item, boerse: $0, showPrice: showPrice)) }
            return BoerseField.allCases.compactMap { field -> MissingQuestion? in
                let wanting = open.filter { $0.fields.contains(field) }.map { $0.id }
                return wanting.isEmpty ? nil : MissingQuestion(itemID: item.id, field: field, boersen: wanting)
            }
        }
        .filter { !asked.contains($0.id) }
    }

    /// Die eine Zahl auf allen Seiten: verschiedene Angaben je Teil, gleich viele wie Fragen in „Fehlendes ergänzen“.
    static func count(_ cells: [BoardCell], items: [ClosetItem], showPrice: Bool) -> Int {
        questions(cells, items: items, showPrice: showPrice).count
    }

    /// Mit dieser Angabe beginnen, die übrigen danach in ihrer Reihenfolge.
    static func starting(with first: BoerseField?, _ questions: [MissingQuestion]) -> [MissingQuestion] {
        questions.filter { $0.field == first } + questions.filter { $0.field != first }
    }

    /// Dieselben Fragen, bevor es die Inserate gibt: gerechnet an einer Kopie des Teils, wie es nach dem Tipp auf den Knopf aussieht
    /// (`decision` ist dann der Preis, auch der vorgeschlagene).
    static func questionsBefore(_ analysis: ResaleAnalysis, confirmed: Set<String>, shipping: ShippingSelection, decision: PriceDecision?,
                                boersen: [Boerse.ID], showPrice: Bool) -> [MissingQuestion] {
        guard !boersen.isEmpty else { return [] }
        let copy = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        copy.confirmedFacts = confirmed
        copy.shippingSelection = shipping
        if let decision { PriceStep.apply(decision, to: copy) }
        return questions(Video12Offer.matrix(items: [copy.id], boersen: boersen), items: [copy], showPrice: showPrice)
    }

    /// Antwort speichern. Was zum Teil gehört (Größe, Preis, Zustand, Paket), steht am Teil und gilt für jede Börse in ihren Worten;
    /// der Rest nur in den Inseraten, denen es fehlte.
    static func save(_ answer: MissingAnswer, for question: MissingQuestion, item: ClosetItem, showPrice: Bool, now: Date = .now) {
        switch answer {
        case .text(let value):
            write(value, question.field, to: item, on: question.boersen, showPrice: showPrice, now: now)
        case .without:
            guard let field = FactPick.Field(rawValue: question.field.rawValue) else { return }
            item.confirmedFacts = FactPick.applying(.withoutValue, field: field, to: item.confirmedFacts)
        case .size(let size):
            guard let analysis = item.analysis else { return }
            item.analysisData = try? JSONEncoder().encode(PriceStep.withSize(analysis, size: size))
            item.confirmedFacts.remove(FactPick.noneID(.size))
        case .grade(let grade):
            guard let analysis = item.analysis else { return }
            item.analysisData = try? JSONEncoder().encode(FactPick.withCondition(analysis, grade: grade))
            item.confirmedFacts.insert(FactPick.Field.condition.rawValue)
        case .category(let kind, let audience):
            var facts = item.confirmedFacts.filter { !$0.hasPrefix(PlatformCategory.kindPrefix) && !$0.hasPrefix(PlatformCategory.audiencePrefix) }
            facts.insert(PlatformCategory.id(kind))
            if let audience { facts.insert(PlatformCategory.id(audience)) }
            item.confirmedFacts = facts
            // Börsen ohne eigenen Pfad bekommen die Wahl als Text.
            let still = question.boersen.filter { Video12Offer.missing(item, boerse: $0, showPrice: showPrice).contains(.category) }
            write(categoryText(kind, audience), .category, to: item, on: still, showPrice: showPrice, now: now)
        case .price(let amount, let suggested):
            guard amount > 0 else { return }
            if showPrice {
                PriceStep.apply(PriceDecision(askingPrice: amount, origin: suggested ? .chosen : .own, kind: item.priceKind), to: item)
            } else {
                write(BoerseAssistant.priceCopyText(amount), .price, to: item, on: question.boersen, showPrice: showPrice, now: now)
            }
        case .kind(let kind):
            item.priceKind = kind
            // Mit ausgeschalteter Preisanzeige liest das Inserat die Preisart nicht vom Teil.
            let still = question.boersen.filter { Video12Offer.missing(item, boerse: $0, showPrice: showPrice).contains(.priceKind) }
            for id in still { write(Boerse.find(id).words.priceWord(kind) ?? kind.label, .priceKind, to: item, on: [id], showPrice: showPrice, now: now) }
        case .shipping(let choice, let remember):
            for id in question.boersen {
                var preferences = BoersePreferences.load(for: id)
                preferences.shippingRaw = choice.rawValue
                if remember {
                    BoersePreferences.save(preferences, for: id)
                } else if let step = proposal(item, on: id, preferences: preferences, showPrice: showPrice).first(where: { $0.field == .shipping }) {
                    write(step.value, .shipping, to: item, on: [id], showPrice: showPrice, now: now)
                }
            }
        case .parcel(let size):
            item.shippingSelection.size = size
        case .zip(let text, let remember):
            let zip = BoerseSetup.cleanZip(text)
            guard !zip.isEmpty else { return }
            if remember {
                for id in question.boersen {
                    var preferences = BoersePreferences.load(for: id)
                    preferences.zip = zip
                    BoersePreferences.save(preferences, for: id)
                }
            } else {
                write(zip, .location, to: item, on: question.boersen, showPrice: showPrice, now: now)
            }
        }
    }

    /// „Damen, Jeans“: die Wahl des Verkäufers in Worten.
    static func categoryText(_ kind: PlatformCategory.Kind, _ audience: PlatformCategory.Audience?) -> String {
        [audience.map(audienceName), PlatformCategory.kindTitle(kind)].compactMap { $0 }.joined(separator: ", ")
    }

    /// „Damen“ aus „Bereich: Damen“ (auf der Seite steht die Frage schon darüber).
    static func audienceName(_ audience: PlatformCategory.Audience) -> String {
        let title = PlatformCategory.audienceTitle(audience)
        return title.split(separator: ":").last.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? title
    }

    private static func proposal(_ item: ClosetItem, on id: Boerse.ID, preferences: BoerseDefaults, showPrice: Bool) -> [BoerseStep] {
        BoerseDrafts.proposal(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(), preferences: preferences, showPrice: showPrice,
                              confirmed: item.confirmedFacts)
    }

    /// Eigener Wert dieser Inserate.
    private static func write(_ value: String, _ field: BoerseField, to item: ClosetItem, on boersen: [Boerse.ID], showPrice: Bool, now: Date) {
        for id in boersen {
            let base = proposal(item, on: id, preferences: BoersePreferences.load(for: id), showPrice: showPrice)
            item.setDraft(BoerseDrafts.overriding(item.draft(on: id), field: field, value: value, proposal: base), on: id, now: now)
        }
    }
}

/// Von Hand geänderter Wert im Blatt „Angaben je Börse“: Was darf gespeichert werden?
enum AdEdit {
    /// Der Preis nur als lesbarer Betrag über 0; leer nur, um einen eigenen Preis wieder zu entfernen (G6).
    static func canSave(_ field: BoerseField, text: String, hasOwn: Bool, locale: Locale = .current) -> Bool {
        guard field == .price else { return true }
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return hasOwn }
        return Selling.parsePrice(text, locale: locale) != nil
    }

    /// So steht der Wert danach im Inserat, der Preis wie überall („30“, „12,50“).
    static func value(_ field: BoerseField, text: String, locale: Locale = .current) -> String {
        guard field == .price, let price = Selling.parsePrice(text, locale: locale) else { return text }
        return BoerseAssistant.priceCopyText(price)
    }
}

/// Zahl der fehlenden Angaben für die Startseite, gemerkt, bis sich am Teil oder an den Einstellungen dazu etwas ändert: Beim Rollen durch
/// viele Teile wird nichts doppelt gerechnet.
@MainActor
enum MissingCount {
    private static var known: [UUID: (key: Int, fields: [BoerseField])] = [:]

    static func of(_ item: ClosetItem, defaults: UserDefaults = .standard) -> Int { fields(item, defaults: defaults).count }

    /// Welche Angaben fehlen, in der Reihenfolge der Fragen.
    static func fields(_ item: ClosetItem, defaults: UserDefaults = .standard) -> [BoerseField] {
        let showPrice = defaults.object(forKey: Selling.showPriceKey) as? Bool ?? true
        let key = Self.key(item, showPrice: showPrice, defaults: defaults)
        if let entry = known[item.id], entry.key == key { return entry.fields }
        let fields = MissingFlow.open(item, showPrice: showPrice, defaults: defaults).map(\.field)
        known[item.id] = (key, fields)
        return fields
    }

    /// Alles, wovon die Zahl abhängt.
    private static func key(_ item: ClosetItem, showPrice: Bool, defaults: UserDefaults) -> Int {
        var hasher = Hasher()
        hasher.combine(ItemFingerprint(item, showPrice: showPrice))
        hasher.combine(item.listingsData)
        hasher.combine(item.listedBoersenRaw)
        hasher.combine(item.priceKindRaw)
        hasher.combine(item.parcelSize)
        hasher.combine(item.shippingIncluded)
        hasher.combine(BoerseSetup.fingerprint(defaults: defaults))
        hasher.combine(defaults.string(forKey: Video12Offer.checkedKey))
        for name in [BoersePreferences.key, BoersePreferences.ownKey] { hasher.combine(defaults.data(forKey: name)) }
        return hasher.finalize()
    }
}
