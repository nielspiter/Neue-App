import Foundation
import PhotoCore

/// Paket WW-0032: Der Stapel und die Einnahmen bleiben mit vielen Teilen (500) flott. Nur hinter `NewSurface.isOn`.
///
/// Wo es teuer war: `ClosetItem.analysis` liest die gespeicherte Antwort jedes Mal neu aus dem Text (JSON). Titel, Marke,
/// Stand, nächste Aufgabe, Saison und Plattform-Lücken rufen es je Teil mehrfach auf, und die Ansicht rechnet das bei jedem
/// Neuzeichnen (jeder Buchstabe in der Suche) für alle Teile von vorn. Hier wird je Teil einmal gerechnet und gemerkt;
/// erst wenn sich etwas an dem Teil ändert (`ItemFingerprint`), wird es neu gerechnet. Alle Regeln bleiben die aus `Selling`,
/// hier wird nichts neu entschieden. Rein rechnend, damit ein Test es ohne Oberfläche prüfen kann.

/// Alles, was Anzeige und Rechnung eines Teils bestimmt. Ändert sich nichts davon, gilt der gemerkte Wert weiter.
struct ItemFingerprint: Hashable {
    let id: UUID
    let createdAt: Date
    let title: String
    let brand: String
    let analysisSize: Int
    let analysisHash: Int
    let stageRaw: Int
    let askingPrice: Double
    let priceOrigin: String
    let marketplace: String
    let confirmedFactsRaw: String
    let listingReadyAt: Date?
    let listedAt: Date?
    let soldAt: Date?
    let soldPrice: Double
    let quantity: Int
    let purchasePrice: Double
    let showPrice: Bool

    init(_ item: ClosetItem, showPrice: Bool) {
        id = item.id
        createdAt = item.createdAt
        title = item.title
        brand = item.brand
        analysisSize = item.analysisData?.count ?? 0
        analysisHash = item.analysisData?.hashValue ?? 0
        stageRaw = item.stageRaw
        askingPrice = item.askingPrice
        priceOrigin = item.priceOrigin
        marketplace = item.marketplace
        confirmedFactsRaw = item.confirmedFactsRaw
        listingReadyAt = item.listingReadyAt
        listedAt = item.listedAt
        soldAt = item.soldAt
        soldPrice = item.soldPrice
        quantity = item.quantity
        purchasePrice = item.purchasePrice
        self.showPrice = showPrice
    }

    /// Ein Wert für eine ganze Liste (Reihenfolge und Teile-Objekte zählen mit).
    static func signature(of items: [ClosetItem], showPrice: Bool) -> Int {
        var hasher = Hasher()
        hasher.combine(items.count)
        for item in items {
            hasher.combine(ObjectIdentifier(item))
            hasher.combine(ItemFingerprint(item, showPrice: showPrice))
        }
        return hasher.finalize()
    }
}

extension StackRowContent {
    /// Wie `init(item:showPrice:)`, nur dass das Foto von außen kommt (das Foto liegt in einer Datei und soll nur gelesen werden,
    /// wenn die Zeile wirklich gezeigt wird). Gleiche Regeln, Gleichheit mit der alten Rechnung prüft ein Test.
    init(item: ClosetItem, showPrice: Bool, photo: Data?) {
        id = item.id
        self.photo = photo
        title = Selling.safeTitle(of: item)
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        let price = Self.priceText(of: item, showPrice: showPrice, currency: currency)
        self.price = price.text
        priceOpen = price.open
        status = Selling.stackTitle(of: item, showPrice: showPrice)
        nextTask = Selling.taskTitle(of: item, showPrice: showPrice)
        isOpen = Selling.isOpenInStack(item, showPrice: showPrice)
        canMarkSold = Self.canMarkSold(item)
    }

    /// Gemerkter Inhalt (ohne Foto) mit dem Foto der Zeile.
    init(_ base: StackRowContent, photo: Data?) {
        id = base.id
        self.photo = photo
        title = base.title
        price = base.price
        priceOpen = base.priceOpen
        status = base.status
        nextTask = base.nextTask
        isOpen = base.isOpen
        canMarkSold = base.canMarkSold
    }
}

/// Was für ein Teil einmal gerechnet und dann gemerkt wird.
struct StackItemDerived {
    /// Zeileninhalt ohne Foto.
    let content: StackRowContent
    let brand: String
    let status: StackStatus
    let task: StackTask?
    let awaitsPlatform: Bool
    let priceUnconfirmed: Bool
    /// Bestätigter Inseratspreis (`Selling.stackPrice`), sonst `nil`.
    let confirmedPrice: Double?
    let currency: String
    /// Text für die Saison (Name und Art) und ob das Teil als Geschenk passt.
    let seasonText: String
    let giftable: Bool
    /// Schneller Preis, nur für Teile, die online sind (für den Vorschlag zum Preissenken).
    let quickPrice: Double
    /// WW-0174: darf auf die Häkchen-Tafel (`BoerseBoard.isEligible`); einmal mit der Auswertung gerechnet.
    let boardEligible: Bool

    init(item: ClosetItem, showPrice: Bool) {
        let analysis = item.analysis
        content = StackRowContent(item: item, showPrice: showPrice, photo: nil)
        brand = Selling.safeBrand(of: item)
        status = Selling.stackStatus(of: item, showPrice: showPrice)
        let task = Selling.nextTask(of: item, showPrice: showPrice)
        self.task = task
        awaitsPlatform = task == .completeAtPlatform
        priceUnconfirmed = Selling.priceUnconfirmed(item)
        confirmedPrice = Selling.stackPrice(of: item)?.price
        currency = analysis?.price.normalized.currency ?? "EUR"
        seasonText = item.title + " " + (analysis?.item.category ?? "")
        giftable = analysis?.tagsAttached == true || analysis?.condition.grade == "new_with_tags"
        quickPrice = item.stage == .listed
            ? (analysis.map { Selling.estimate(for: $0, marketplace: item.marketplace).price(for: .quick) } ?? 0) : 0
        boardEligible = BoerseBoard.isEligible(sold: item.stage.isSold, usable: analysis?.isUsable ?? false)
    }
}

/// Der Stapel auf einen Blick, aus den gemerkten Werten zusammengesetzt (ein Durchgang ohne Auswertungs-Lesen).
struct StackDigest {
    struct Row {
        let item: ClosetItem
        let derived: StackItemDerived
    }

    /// WW-0174: wie viele Teile auf die Häkchen-Tafel dürfen (für die Schwelle des Menüpunkts).
    var boardEligibleCount: Int { rows.filter(\.derived.boardEligible).count }

    /// In der Reihenfolge der Teile (wie `@Query`).
    let rows: [Row]
    /// Neueste zuerst (Reihenfolge der Abschnitte).
    private let newestFirst: [Row]
    let signature: Int

    init(rows: [Row], signature: Int) {
        self.rows = rows
        self.signature = signature
        newestFirst = rows.sorted { $0.item.createdAt > $1.item.createdAt }
    }

    static let empty = StackDigest(rows: [], signature: 0)

    var items: [ClosetItem] { rows.map(\.item) }

    /// Teile, die in Wiederwert fertig sind, deren Übergabe aber noch nicht vollständig ist.
    var atPlatform: Int { rows.filter(\.derived.awaitsPlatform).count }

    /// Wie `StackView.count`: „fertig“ zählt nur vollständige Übergaben.
    func count(_ status: StackStatus) -> Int {
        let all = rows.filter { $0.derived.status == status }.count
        return status == .ready ? all - atPlatform : all
    }

    /// Wie `Selling.needingYou`.
    var needing: [ClosetItem] {
        rows.filter { $0.derived.task?.needsYou == true }.sorted { lhs, rhs in
            let left = lhs.derived.status.rawValue, right = rhs.derived.status.rawValue
            if left != right { return left < right }
            return lhs.item.createdAt > rhs.item.createdAt
        }.map(\.item)
    }

    /// Wie `Selling.confirmedListingSum`.
    var confirmedSum: Double {
        rows.filter { !$0.item.stage.isSold }.compactMap { row in
            row.derived.confirmedPrice.map { $0 * Double(ItemQuantity.units(of: row.item)) }
        }.reduce(0, +)
    }

    /// Währung für „Bestätigte Inseratspreise“ (erstes noch nicht verkauftes Teil).
    var confirmedCurrency: String {
        rows.first(where: { !$0.item.stage.isSold })?.derived.currency ?? "EUR"
    }

    /// Teile mit noch offenem Preis (nicht verkauft, Preis nur aus der Orientierung).
    var openPriceCount: Int {
        rows.filter { !$0.item.stage.isSold && $0.derived.priceUnconfirmed }.count
    }

    /// Wie `Selling.staleSuggestion(of:)` für alle Teile, die einen Vorschlag haben.
    func stale(now: Date = .now) -> [ClosetItem] {
        rows.filter {
            Selling.staleSuggestion(stage: $0.item.stage, listedAt: $0.item.listedAt, askingPrice: $0.item.askingPrice,
                                    quickPrice: $0.derived.quickPrice, now: now) != nil
        }.map(\.item)
    }

    /// Wie `Selling.seasonHint`.
    func season(on date: Date = .now, calendar: Calendar = .current) -> SeasonHint? {
        let month = calendar.component(.month, from: date)
        let open = rows.filter { !$0.item.stage.isSold }
        var best: SeasonHint?
        for season in SaleSeason.allCases where season.isActive(month: month) {
            let matching = open.filter { ($0.derived.giftable && season == .gifts) || Selling.seasonMatches(season, text: $0.derived.seasonText) }
                .map(\.item)
            if !matching.isEmpty, matching.count > (best?.items.count ?? 0) {
                best = SeasonHint(season: season, items: matching)
            }
        }
        return best
    }

    /// Gefilterte Zeilen: erst Saison (nur diese Teile), dann Suche nach Name und Marke (wie die alte Ansicht).
    func filtered(query: String, onlyIDs: Set<UUID>? = nil) -> [Row] {
        var base = rows
        if let onlyIDs { base = base.filter { onlyIDs.contains($0.item.id) } }
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return base }
        return base.filter {
            $0.derived.content.title.localizedCaseInsensitiveContains(query) || $0.derived.brand.localizedCaseInsensitiveContains(query)
        }
    }

    /// Wie `Selling.stackSections` auf den gefilterten Teilen.
    func sections(query: String = "", onlyIDs: Set<UUID>? = nil) -> [StackSection] {
        let keep = Set(filtered(query: query, onlyIDs: onlyIDs).map(\.item.id))
        let visible = newestFirst.filter { keep.contains($0.item.id) }
        return StackStatus.allCases.flatMap { status -> [StackSection] in
            let group = visible.filter { $0.derived.status == status }
            guard !group.isEmpty else { return [] }
            guard status == .ready else { return [StackSection(status: status, atPlatform: false, items: group.map(\.item))] }
            let waiting = group.filter { $0.derived.awaitsPlatform }.map(\.item)
            let complete = group.filter { !$0.derived.awaitsPlatform }.map(\.item)
            return [StackSection(status: .ready, atPlatform: true, items: waiting), StackSection(status: .ready, atPlatform: false, items: complete)]
                .filter { !$0.items.isEmpty }
        }
    }
}

/// Merkt die Werte je Teil. Eine Instanz gehört zu einer Ansicht (`@State`); nur auf dem Hauptthread benutzt.
final class StackDerivedCache {
    private struct Entry {
        let fingerprint: ItemFingerprint
        let derived: StackItemDerived
    }

    private var entries: [UUID: Entry] = [:]
    private var language = Locale.preferredLanguages.first ?? ""
    /// WW-0267: Die Preiszeile hängt im neuen Ablauf auch an `NewFlow` (eigene Preise immer); Umschalten rechnet neu.
    private var flowOn = NewFlow.isOn
    private var lastSignature: Int?
    private var csvSignature: Int?
    private var csvText = ""

    /// Arbeitsschritte, damit ein Test ohne Uhr prüfen kann, dass nichts doppelt gerechnet wird.
    private(set) var derivations = 0
    private(set) var digestBuilds = 0
    private(set) var csvBuilds = 0
    private(set) var seasonBuilds = 0
    private var seasonKey: (signature: Int, month: Int)?
    private var seasonValue: SeasonHint?

    /// Zuletzt gebauter Überblick; die Ansicht ruft zu Beginn von `body` `refresh` auf und liest danach hier.
    private(set) var current = StackDigest.empty

    @discardableResult
    func refresh(_ items: [ClosetItem], showPrice: Bool) -> StackDigest {
        let currentLanguage = Locale.preferredLanguages.first ?? ""
        if currentLanguage != language {
            // Sprache gewechselt: alle gemerkten Texte sind veraltet.
            language = currentLanguage
            entries.removeAll()
            lastSignature = nil
        }
        let currentFlow = NewFlow.isOn
        if currentFlow != flowOn {
            flowOn = currentFlow
            entries.removeAll()
            lastSignature = nil
        }
        let signature = ItemFingerprint.signature(of: items, showPrice: showPrice)
        if signature == lastSignature { return current }
        var rows: [StackDigest.Row] = []
        rows.reserveCapacity(items.count)
        for item in items {
            let fingerprint = ItemFingerprint(item, showPrice: showPrice)
            if let entry = entries[item.id], entry.fingerprint == fingerprint {
                rows.append(.init(item: item, derived: entry.derived))
            } else {
                let derived = StackItemDerived(item: item, showPrice: showPrice)
                derivations += 1
                entries[item.id] = Entry(fingerprint: fingerprint, derived: derived)
                rows.append(.init(item: item, derived: derived))
            }
        }
        if entries.count > items.count {
            let ids = Set(items.map(\.id))
            entries = entries.filter { ids.contains($0.key) }
        }
        current = StackDigest(rows: rows, signature: signature)
        lastSignature = signature
        digestBuilds += 1
        return current
    }

    /// Zeileninhalt eines Teils aus dem Gemerkten; nur das Foto kommt frisch vom Teil.
    func content(for item: ClosetItem, showPrice: Bool) -> StackRowContent {
        let fingerprint = ItemFingerprint(item, showPrice: showPrice)
        let derived: StackItemDerived
        if let entry = entries[item.id], entry.fingerprint == fingerprint {
            derived = entry.derived
        } else {
            derived = StackItemDerived(item: item, showPrice: showPrice)
            derivations += 1
            entries[item.id] = Entry(fingerprint: fingerprint, derived: derived)
        }
        return StackRowContent(derived.content, photo: item.photo)
    }

    /// Saison-Hinweis: nur neu gerechnet, wenn sich am Stapel oder der Monat ändert.
    func season(on date: Date = .now) -> SeasonHint? {
        let month = Calendar.current.component(.month, from: date)
        if seasonKey?.signature != current.signature || seasonKey?.month != month {
            seasonValue = current.season(on: date)
            seasonKey = (current.signature, month)
            seasonBuilds += 1
        }
        return seasonValue
    }

    /// Tabelle (CSV) aller Teile: nur neu gebaut, wenn sich am Stapel etwas geändert hat.
    func csv() -> String {
        if csvSignature == current.signature { return csvText }
        csvText = Selling.csv(current.items)
        csvSignature = current.signature
        csvBuilds += 1
        return csvText
    }
}

/// Kennzahlen der Einnahmen, einmal gerechnet statt bei jedem Neuzeichnen.
struct EarningsDigest {
    let summary: Selling.Summary
    let week: WeekReview
    /// Die letzten fünf Verkäufe (neueste zuerst).
    let recent: [ClosetItem]
    let accuracy: OrientationAccuracy?
    let curve: [EarningPoint]
    let months: [MonthEarning]
    /// Summe der Preise der noch nicht verkauften Teile, als Text (Kachel „offen“).
    let openSumText: String?

    init(items: [ClosetItem], now: Date = .now) {
        summary = Selling.summary(of: items)
        week = Selling.week(items, now: now)
        recent = Array(items.filter { $0.soldPrice > 0 }.sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }.prefix(5))
        accuracy = Selling.orientationAccuracy(items)
        curve = Selling.cumulativeEarnings(items)
        months = Selling.monthly(items, now: now)
        openSumText = Selling.sumText(items.filter { !$0.stage.isSold }.compactMap { Selling.stackPrice(of: $0) })
    }
}

/// Merkt den Einnahmen-Überblick, bis sich ein Teil ändert (oder eine Stunde vergeht, wegen „diese Woche“ und der Monate).
final class EarningsDigestCache {
    private var lastSignature: Int?
    private var lastHour: Int?
    private(set) var builds = 0
    private(set) var current = EarningsDigest(items: [])

    @discardableResult
    func refresh(_ items: [ClosetItem], now: Date = .now) -> EarningsDigest {
        let signature = ItemFingerprint.signature(of: items, showPrice: true)
        let hour = Int(now.timeIntervalSince1970 / 3600)
        if signature == lastSignature, hour == lastHour { return current }
        current = EarningsDigest(items: items, now: now)
        lastSignature = signature
        lastHour = hour
        builds += 1
        return current
    }
}
