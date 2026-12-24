import Foundation

// Paket WW-0085 (Fahrplan „Erste Fassung“: Artikel und Anzeige im Speicher trennen). Der Artikel (`ClosetItem`: Teil, Fotos,
// Angaben) bleibt, wie er ist; daneben je Börse eine Anzeige (`BoerseListing`: Stand, Datum, Kennung/Link der Börse,
// Preis dort). Grundlage für „Inserat ändern und löschen“ (WW-0086), die Häkchen-Tafel (WW-0082) und später iPad/Mac über
// iCloud. Gespeichert als ein Block am Teil (`ClosetItem.listingsData`, Standard `nil` = leichte Migration). Ältere Teile:
// Die Anzeigen werden beim Lesen aus den bisherigen Feldern abgeleitet (Häkchen „eingestellt“, „noch online“, „verkauft
// bei“, „dort gelöscht“); nichts geht verloren. Nur lokal, nichts wird übertragen.

extension Boerse.ID: Codable {}

/// Eine Anzeige eines Teils bei einer Börse.
struct BoerseListing: Codable, Equatable, Identifiable {
    enum Status: String, Codable, CaseIterable {
        /// Vorbereitet (Assistent geöffnet), noch nicht bestätigt eingestellt.
        case prepared
        /// WW-0194: An die Börse übergeben – erstes Feld kopiert und App oder Webseite der Börse geöffnet. Ob die Anzeige
        /// dort wirklich steht, weiß die App damit nicht.
        case handedOver
        /// Bei der Börse eingestellt (vom Nutzer abgehakt oder von der Börse gemeldet).
        case listed
        /// Bei dieser Börse verkauft.
        case sold
        /// Dort gelöscht (nach Verkauf woanders).
        case removed
    }

    var boerse: Boerse.ID
    var status: Status
    /// Wann zuletzt der Stand wechselte.
    var updatedAt: Date?
    /// Kennung der Anzeige bei der Börse (z. B. eBay-Angebotsnummer), sobald bekannt.
    var externalID: String?
    /// Adresse der Anzeige, sobald bekannt (nur feste Adresse der Börse).
    var url: URL?
    /// Preis bei dieser Börse, wenn er vom Preis des Teils abweicht.
    var price: Double?
    /// WW-0194: Woher der Stand kommt. `nil` heißt „von dir“ (alle Einträge vor WW-0194 setzte der Nutzer selbst; der
    /// eBay-Weg war nie aktiv), damit ältere Daten ohne Umbau richtig gelesen werden.
    var origin: Origin?

    enum Origin: String, Codable {
        /// Vom Nutzer gesetzt (abgehakt, „Ist online? Ja“, Verkauf eingetragen).
        case user
        /// Von der Börse gemeldet (nur über eine amtliche Schnittstelle, heute nur der vorbereitete eBay-Weg).
        case boerse
    }

    /// Weg der Übergabe (nur bei „übergeben“ von Bedeutung).
    enum Via: String, Codable {
        /// Fenster der Börse in Etikami, vom Nutzer mit „Noch nicht“ geschlossen: Dort steht sicher noch nichts.
        case window
        /// App oder Webseite der Börse: Ob dort abgeschickt wurde, weiß Etikami nicht.
        case app
    }
    /// G1 (24.12.2026): `nil` = keine Angabe (ältere Daten); das zählt wie `app`, also mit Warnung vor einer doppelten Anzeige.
    var via: Via?

    /// Übergeben, und niemand hat gesagt, dass dort noch nichts steht.
    var mayBeOnline: Bool { status == .handedOver && via != .window }

    /// WW-0197: Werte der Felder bei der letzten Übergabe an diese Börse (Feld → Text, nur auf diesem iPhone), damit
    /// „Änderung übernehmen“ nur anbietet, was sich seither geändert hat. `nil` = unbekannt (ältere Daten).
    var handedOverValues: [String: String]?

    /// WW-0198: Anzeige je Börse – eigene Werte dieser Börse und Stand „geprüft“ (`nil` = keine eigenen Werte, ältere Daten).
    var draft: BoerseDraft?

    /// Herkunft mit Altbestand-Regel: fehlt sie, war es der Nutzer.
    var source: Origin { origin ?? .user }

    var id: String { boerse.rawValue }
}

enum BoerseListings {
    static func encode(_ listings: [BoerseListing]) -> Data? {
        listings.isEmpty ? nil : try? JSONEncoder().encode(ordered(listings))
    }

    static func decode(_ data: Data?) -> [BoerseListing]? {
        guard let data else { return nil }
        return try? JSONDecoder().decode([BoerseListing].self, from: data)
    }

    /// Eine Anzeige je Börse, Reihenfolge wie `Boerse.ID.allCases`.
    static func ordered(_ listings: [BoerseListing]) -> [BoerseListing] {
        Boerse.ID.allCases.compactMap { id in listings.last { $0.boerse == id } }
    }

    /// Ältere Teile: Anzeigen aus den bisherigen Feldern ableiten (ohne Datum, das gab es dort nicht).
    static func derived(listed: [Boerse.ID], online: [Boerse.ID], soldOn: Boerse.ID?,
                        removed: [Boerse.ID]) -> [BoerseListing] {
        var byID: [Boerse.ID: BoerseListing.Status] = [:]
        for id in listed { byID[id] = .listed }
        for id in online { byID[id] = .listed }
        for id in removed { byID[id] = .removed }
        if let soldOn { byID[soldOn] = .sold }
        return Boerse.ID.allCases.compactMap { id in byID[id].map { BoerseListing(boerse: id, status: $0) } }
    }

    /// Gespeichertes und Abgeleitetes zusammen: „verkauft“ und „gelöscht“ aus den bisherigen Feldern gehen vor; fehlt eine
    /// Börse im Gespeicherten, kommt sie aus dem Abgeleiteten dazu.
    static func merged(stored: [BoerseListing], derived: [BoerseListing]) -> [BoerseListing] {
        var result = stored
        for entry in derived {
            if let index = result.firstIndex(where: { $0.boerse == entry.boerse }) {
                if entry.status == .sold || entry.status == .removed { result[index].status = entry.status }
            } else {
                result.append(entry)
            }
        }
        return ordered(result)
    }

    /// Stand einer Börse setzen (neu oder ersetzt), mit Zeitpunkt.
    static func setting(_ listings: [BoerseListing], _ id: Boerse.ID, status: BoerseListing.Status, now: Date,
                        externalID: String? = nil, url: URL? = nil, origin: BoerseListing.Origin = .user) -> [BoerseListing] {
        var list = listings.filter { $0.boerse != id }
        var listing = listings.first { $0.boerse == id } ?? BoerseListing(boerse: id, status: status)
        listing.status = status
        listing.updatedAt = now
        listing.origin = origin
        if status != .handedOver { listing.via = nil }
        if let externalID { listing.externalID = externalID }
        if let url { listing.url = url }
        list.append(listing)
        return ordered(list)
    }

    /// WW-0194: „An die Börse übergeben“ nur festhalten, wenn noch nichts Weiteres bekannt ist (nie zurückstufen:
    /// „online“ oder „verkauft“ bleiben, wenn die Einstell-Hilfe ein weiteres Mal öffnet).
    static func handingOver(_ listings: [BoerseListing], _ id: Boerse.ID, now: Date, via: BoerseListing.Via = .app) -> [BoerseListing] {
        let current = listings.first { $0.boerse == id }?.status
        var list = current == nil || current == .prepared ? setting(listings, id, status: .handedOver, now: now) : listings
        if let index = list.firstIndex(where: { $0.boerse == id }), list[index].status == .handedOver { list[index].via = via }
        return list
    }

    /// Anzeige entfernen (Häkchen „eingestellt“ zurückgenommen, solange nichts Weiteres bekannt ist).
    static func removing(_ listings: [BoerseListing], _ id: Boerse.ID) -> [BoerseListing] {
        listings.filter { $0.boerse != id }
    }
}

extension ClosetItem {
    /// Anzeigen dieses Teils. Gespeichertes (Datum, Kennung, Link) zusammen mit dem, was die bisherigen Felder sagen:
    /// Bis „Inserat ändern und löschen“ (WW-0086) alles übernimmt, bleiben Verkauf und „dort gelöscht“ dort maßgeblich.
    var listings: [BoerseListing] {
        get {
            let sold = (stage.isSold && !soldPlatformRaw.isEmpty) ? Boerse.ID(rawValue: soldPlatformRaw) : nil
            let derived = BoerseListings.derived(listed: listedBoersen, online: SoldElsewhere.platforms(onlinePlatformsRaw),
                                                 soldOn: sold, removed: SoldElsewhere.platforms(removedPlatformsRaw))
            return BoerseListings.merged(stored: BoerseListings.decode(listingsData) ?? [], derived: derived)
        }
        set { listingsData = BoerseListings.encode(newValue) }
    }

    func listing(on id: Boerse.ID) -> BoerseListing? { listings.first { $0.boerse == id } }

    /// WW-0247 (Altdaten vor WW-0240): Vorbereitete Anzeigen ohne Anzeige je Börse bekommen eine leere, damit sie in
    /// „Anzeigen prüfen“ stehen und gezählt werden. Löscht nichts; ein zweiter Aufruf ändert nichts. Gibt die Zahl zurück.
    @discardableResult
    func repairMissingDrafts() -> Int {
        var list = listings
        var repaired = 0
        for index in list.indices where list[index].status == .prepared && list[index].draft == nil {
            list[index].draft = BoerseDraft()
            repaired += 1
        }
        if repaired > 0 { listings = list }
        return repaired
    }

    /// WW-0233: Verkauf zurückgenommen: Börsen, die nach dem Verkauf als „dort gelöscht“ vermerkt wurden und eine Anzeige je
    /// Börse haben, sind wieder „vorbereitet“ (neu übergeben); sonst stünde dort weiter „gelöscht“, als wäre die Sache verkauft.
    /// Nimmt sie auch aus der Löschliste des Verkaufsblatts.
    func reopenRemovedAfterUnsell(now: Date) {
        var list = listings
        for listing in list where listing.status == .removed && (listing.draft != nil || listing.handedOverValues != nil) {
            list = BoerseListings.setting(list, listing.boerse, status: .prepared, now: now)
            // WW-0241: Ohne Anzeige je Börse (nur übergebene Werte) eine leere anlegen, damit sie in „Anzeigen prüfen“ steht
            // und gezählt wird (vorher zählte die Startseite sie, die Liste zeigte sie nicht: Schleife).
            if listing.draft == nil, let index = list.firstIndex(where: { $0.boerse == listing.boerse }) {
                list[index].draft = BoerseDraft()
            }
            if SoldElsewhere.platforms(removedPlatformsRaw).contains(listing.boerse) {
                removedPlatformsRaw = SoldElsewhere.toggled(removedPlatformsRaw, listing.boerse)
            }
        }
        listings = list
    }

    /// WW-0228: Nach dem Verkauf woanders: Anzeige bei dieser Börse gelöscht (vom Nutzer bestätigt).
    func recordRemoved(_ id: Boerse.ID, now: Date) {
        listings = BoerseListings.setting(listings, id, status: .removed, now: now)
    }

    /// WW-0085: Häkchen „eingestellt“ (WW-0071) auch als Anzeige festhalten, mit Zeitpunkt. Die bisherigen Felder bleiben
    /// unverändert in Gebrauch; die Anzeigen kommen nur dazu.
    func recordListed(_ id: Boerse.ID, listed: Bool, now: Date) {
        if listed {
            listings = BoerseListings.setting(listings, id, status: .listed, now: now)
        } else if let current = listing(on: id), current.draft != nil {
            // WW-0219: Häkchen zurückgenommen, die Anzeige je Börse (eigene Werte, „geprüft“, übergebene Werte) bleibt.
            listings = BoerseListings.setting(listings, id, status: current.handedOverValues == nil ? .prepared : .handedOver,
                                              now: now)
        } else {
            listings = BoerseListings.removing(listings, id)
        }
    }

    /// WW-0194: Erstes Feld kopiert und Börse geöffnet → „An <Börse> übergeben“ (nur wenn noch nichts Weiteres bekannt ist).
    /// WW-0197: Mit `values` merkt sich die Anzeige die übergebenen Feldwerte (bei jeder Übergabe neu, auch wenn sie schon
    /// online ist: dann war es eine Änderung).
    func recordHandedOver(_ id: Boerse.ID, now: Date, values: [String: String]? = nil, via: BoerseListing.Via = .app) {
        var list = BoerseListings.handingOver(listings, id, now: now, via: via)
        if let values, let index = list.firstIndex(where: { $0.boerse == id }) { list[index].handedOverValues = values }
        listings = list
    }
}
