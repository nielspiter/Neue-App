import Foundation
import PhotoCore

/// WW-0277 (Inhaber-Video 10.12.2026, „Mein Film 12“, Punkt A1): Der Name der App im Kopf kommt aus genau EINER Stelle.
/// Bis zur Entscheidung des Inhabers (Name, Markenprüfung) bleibt „Wiederwert“ (Text `brand.name`, DE und EN gleich).
/// Zum Tauschen: nur `brand.name` in beiden Sprachen und hier das Zeichen ändern (Name im Store: `project.yml`, Sache des
/// Inhabers). Das Zeichen rechts im Kopf ist ein Platzhalter aus den Systemsymbolen, bis es ein eigenes Logo gibt.
enum AppName {
    /// Name im Kopf der Übersicht.
    static var display: String { T("brand.name") }
    /// Platz für das Logo rechts im Kopf (Systemsymbol als Platzhalter; kein Bild mit fremdem Logo).
    static let logoSymbol = "arrow.triangle.2.circlepath.circle.fill"
}

/// WW-0277 (Video 10.12.): „Archiv“ heißt aus der Werks-Ansicht der Testversion (neue Oberfläche, Vorschau-Schalter ab
/// Werk) heraus, der Code bleibt (wie GainPlate `Z2Archive`). Jedes archivierte Teil hat genau einen Schalter
/// `wiederwert.archive.<name>` (ab Werk AUS = Teil nicht sichtbar) und eine Zeile auf der Seite „Archiv“ im Profil (nur
/// Test-Fassungen, `PreviewPage.isAvailable`). Die Liste steht auch in `APP.md`, Abschnitt „Archiv (Video 10.12.)“.
/// App Store (neue Oberfläche aus) ist unverändert: Dort ist nichts archiviert.
enum Video12Archive {
    enum Item: String, CaseIterable, Identifiable {
        /// B5: Karte „Ein fester Satz am Ende jedes Inserats?“ auf der Übersicht (im Profil bleibt der feste Satz).
        case signatureCard
        /// B6: Abschnitte „Angaben prüfen“ und „In Wiederwert fertig, bei der Plattform ergänzen“ in der Liste, die Zeile
        /// dazu im Kopf und die bisherige Zählung der Kacheln (diese Teile standen unter „Übergeben“).
        case checkSections
        /// D15: Reiter „Einnahmen“ in der Menüleiste.
        case earningsTab
        /// E19: „Einmal fragen statt jedes Mal“ mit der Postleitzahl in „Börsen und Angaben“.
        case setupOnce
        /// E18: „Versandart im Inserat“ als eigene Zeile im Profil (jetzt Unterpunkt von „Versand“ in „Börsen und Angaben“).
        case profileShipping
        /// C12: Antwort-Vorschläge für Käufer („Hallo, danke für dein Interesse …“) im Teil.
        case replies
        /// C12: Maße-Felder (Länge, Breite, Höhe) unter „Teil ändern“.
        case measures
        /// C12: „Dein Inserat“ mit „Ändern“/„Kopieren“ je Feld, die Teilen-Schritte für eine Plattform und „Ist online?“
        /// darunter (jetzt: Inserate je Börse mit Häkchen, Korrigieren und „Veröffentlichen“).
        case singleSteps
        /// C12: Gruppe „Als Nächstes“ (Nächstes offenes Teil, Weiter fotografieren, Noch einmal so ein Teil, Fahrplan);
        /// ab Werk steht dort nur ein Knopf „Weiter fotografieren“ am Ende.
        case nextUp
        /// C12: Börsen-Wahl am Ende des Teils („Bei den Börsen einstellen“ mit „Börsen ändern“); sie steht jetzt am Anfang.
        case boerseChoiceEnd
        /// C12 (Ergebnisseite direkt nach dem Foto): der bisherige Weg „Inserat weitergeben“ (fester Knopf unten mit den
        /// Hinweisen davor), „Dein Inserat“ mit „Ändern“/„Kopieren“ je Feld und die Karte „Bei den Börsen einstellen“. Ab Werk
        /// steht dort nur der neue Ablauf (Börsen mit Häkchen, „Angebot erstellen“, Inserate je Börse, „Veröffentlichen“).
        case resultHandover
        /// Inhaber 14.12.2026 (Test 147): Reiter „Angebot prüfen“ in der Menüleiste („brauche ich nicht“).
        case bargainTab

        var id: String { rawValue }
        /// Schlüssel in den Einstellungen.
        var key: String { Video12Archive.prefix + rawValue }
        /// Name der Zeile im Archiv (DE + EN).
        var titleKey: String { "ww277.archive." + rawValue }
        /// Ein Satz: was zurückkommt.
        var noteKey: String { "ww277.archive." + rawValue + ".note" }
    }

    static let prefix = "wiederwert.archive."

    /// Teil wieder eingeschaltet? Ab Werk aus.
    static func isOn(_ item: Item, defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: item.key)
    }

    /// Fehlt dieses Teil in der jetzigen Ansicht? Nur mit neuer Oberfläche und nur, solange es nicht zurückgeholt ist.
    static func hides(_ item: Item, surfaceOn: Bool = NewSurface.isOn, defaults: UserDefaults = .standard) -> Bool {
        surfaceOn && !isOn(item, defaults: defaults)
    }

    /// Texte der Seite „Archiv“ (für Tests: alle in DE und EN vorhanden).
    static let keys: [String] = ["ww277.archive.title", "ww277.archive.lead"]
        + Item.allCases.flatMap { [$0.titleKey, $0.noteKey] }
}

/// WW-0277 (Video 10.12., B4/B6): vier Kacheln der Übersicht „Angebot prüfen und einstellen“, „Übergeben“, „Online“,
/// „Verkauft“. Teile, die in Wiederwert fertig sind und bei der Plattform noch eine Angabe brauchen, stehen jetzt unter
/// der ersten Kachel (dort macht man alle Angaben), nicht mehr unter „Übergeben“. Reine Logik, Ansicht `StackView`.
enum Video12Overview {
    /// Gilt die neue Einteilung? Nur mit neuer Oberfläche und solange das Archiv die alten Abschnitte nicht zurückholt.
    static func merges(surfaceOn: Bool = NewSurface.isOn, defaults: UserDefaults = .standard) -> Bool {
        Video12Archive.hides(.checkSections, surfaceOn: surfaceOn, defaults: defaults)
    }

    static let prepareKey = "ww277.tile.prepare"

    /// Ein Abschnitt „Angebot prüfen und einstellen“ aus „Angaben prüfen“ und „bei der Plattform ergänzen“ (in dieser
    /// Reihenfolge), davor; die übrigen Abschnitte bleiben, wie sie sind.
    static func merged(_ sections: [StackSection]) -> [StackSection] {
        let isPrepare: (StackSection) -> Bool = { $0.status == .toCheck || $0.atPlatform }
        let prepare = sections.filter(isPrepare).flatMap(\.items)
        let rest = sections.filter { !isPrepare($0) }
        guard !prepare.isEmpty else { return rest }
        return [StackSection(status: .toCheck, atPlatform: false, items: prepare, titleKey: prepareKey)] + rest
    }
}

/// WW-0277 (Video 10.12., E16): Zustand je Börse ganz oben im Profil, ehrlich. „Verbunden“ gibt es nur bei eBay mit echter
/// Verbindung (Anmeldung bei eBay selbst, `EbayConnectCard`); alle anderen gewählten Börsen heißen „Übergabe an die App“:
/// Wiederwert füllt die Anzeige aus und öffnet die App der Börse, abgeschickt wird dort. Keine Anmeldung mit Benutzername
/// und Passwort, keine fremden Passwörter, kein automatisches Einstellen (Grenze der Koordination). Der Schalter heißt
/// „Hier verkaufe ich“ und schreibt die gewählten Börsen der Einrichtung (`BoerseSetup.chosen`).
struct MarketStateRow: Identifiable, Equatable {
    enum State: Equatable {
        case connected
        case connectable
        case handOver
        case notChosen
    }

    let boerse: Boerse.ID
    let name: String
    let chosen: Bool
    let state: State

    var id: String { boerse.rawValue }

    /// Stempel „verbunden“ nur bei echter Verbindung (eBay), sonst keiner.
    var stamp: String? { state == .connected ? T("profile.boerse.stamp") : nil }

    var stateText: String {
        switch state {
        case .connected: return T("profile.boerse.connected")
        case .connectable: return T("profile.boerse.connectable")
        case .handOver: return T("ww277.market.handOver")
        case .notChosen: return T("ww277.market.notChosen")
        }
    }
}

enum MarketStates {
    /// Alle angebotenen Börsen in der Reihenfolge der Auswahl (zuerst die des Landes).
    static func rows(offered: [Boerse.ID], chosen: [Boerse.ID], ebay: EbayConnect.State) -> [MarketStateRow] {
        offered.map { id -> MarketStateRow in
            let isChosen = chosen.contains(id)
            let state: MarketStateRow.State
            if !isChosen {
                state = .notChosen
            } else if id == .ebay {
                switch ebay {
                case .connected: state = .connected
                case .disconnected: state = .connectable
                case .notAvailable: state = .handOver
                }
            } else {
                state = .handOver
            }
            return MarketStateRow(boerse: id, name: Boerse.find(id).name, chosen: isChosen, state: state)
        }
    }

    /// Schalter „Hier verkaufe ich“: Börse an- oder abwählen und die Einrichtung speichern. Die letzte gewählte Börse
    /// bleibt (wie „Fertig“ in der Einrichtung mindestens eine verlangt); dann ändert sich nichts.
    @discardableResult
    static func setChosen(_ id: Boerse.ID, _ on: Bool, defaults: UserDefaults = .standard,
                          country: BoerseCountry = .current) -> Bool {
        var setup = BoerseSetup.load(defaults: defaults, country: country)
        guard setup.chosen.contains(id) != on else { return false }
        setup.toggle(id)
        guard setup.canFinish else { return false }
        setup.save(defaults: defaults)
        return true
    }
}

/// WW-0277 (Video 10.12., E18): „Versandart“ als Unterpunkt von „Versand“ in „Börsen und Angaben“. Mit Versand gibt es
/// zwei Arten: „Nur Versand“ oder „Versand oder Abholung“ (die Versandart des Profils, `Selling.shippingKey`).
enum Video12Shipping {
    static let modes: [ShippingChoice] = [.ship, .both]

    /// Vorauswahl des Unterpunkts aus der gespeicherten Versandart; ohne „Nur Versand“ gilt „Versand oder Abholung“.
    static func mode(from stored: ShippingChoice) -> ShippingChoice { stored == .ship ? .ship : .both }
}

/// WW-0277 (Video 10.12., Teil C, Punkte 8–14): vom Foto zum Inserat je Börse. Nur mit neuer Oberfläche (Werks-Ansicht der
/// Testversion); App Store unverändert. Ablauf: Fotos eines Teils (Kamera des Kerns, bis `PhotoStack.maxScanPhotos`, bzw.
/// die Fotos am Teil), darunter die Börsen aus dem Profil mit Häkchen (`BoerseSetup.chosen`, alle vorgewählt), Knopf
/// „Angebot erstellen“: je Teil und angehakter Börse eine Anzeige je Börse (`BoerseDraft`, ausgefüllt aus
/// `BoerseDrafts.proposal`, Felder genau nach `Boerse.fields`). Mehrere Teile laufen über „Fotos sortieren“ und „Alle der
/// Reihe nach auswerten“; jede Auswertung geht über den normalen Ablauf des Kerns (Zustimmung, Grenzen, Zählung).
/// Veröffentlichen: eBay nur über die vorhandene Verbindung und nur mit `BoerseSafety.connectingAvailable`; alle anderen
/// Börsen bekommen das fertige Inserat übergeben (Fotos in Fotos, Text kopiert, App oder Webseite der Börse öffnet sich),
/// abgeschickt wird dort. Keine Anmeldung mit Passwort, kein automatisches Einstellen, keine fremden Passwörter.
enum Video12Offer {
    /// Werks-Ansicht: neue Oberfläche an.
    static var isOn: Bool { enabled(surfaceOn: NewSurface.isOn) }
    static func enabled(surfaceOn: Bool) -> Bool { surfaceOn }

    /// Zuletzt angehakte Börsen (für das nächste Teil wieder vorgewählt). Nur auf diesem iPhone.
    static let checkedKey = "wiederwert.offer.checked"

    /// Angehakte Börsen: die gespeicherten, soweit im Profil gewählt; sonst alle gewählten Börsen.
    static func checked(chosen: [Boerse.ID], stored: String?) -> [Boerse.ID] {
        let ids = (stored ?? "").split(separator: ",").compactMap { Boerse.ID(rawValue: String($0)) }.filter { chosen.contains($0) }
        return BoerseSetup.ordered(ids.isEmpty ? chosen : ids)
    }

    static func raw(_ ids: [Boerse.ID]) -> String { BoerseSetup.ordered(ids).map(\.rawValue).joined(separator: ",") }

    /// Häkchen einer Börse setzen oder wegnehmen (Reihenfolge wie `Boerse.all`).
    static func toggled(_ ids: [Boerse.ID], _ id: Boerse.ID) -> [Boerse.ID] {
        ids.contains(id) ? ids.filter { $0 != id } : BoerseSetup.ordered(ids + [id])
    }

    /// Je Teil × je angehakter Börse ein Inserat (2 Teile × 2 Börsen = 4).
    static func matrix(items: [UUID], boersen: [Boerse.ID]) -> [BoardCell] {
        let ordered = BoerseSetup.ordered(boersen)
        return items.flatMap { item in ordered.map { BoardCell(itemID: item, boerse: $0) } }
    }

    /// „Inserat erstellen“ für ein Teil: je angehakter Börse eine Anzeige je Börse (Stand „vorbereitet“). Eine schon
    /// vorhandene Anzeige bleibt mit ihren eigenen Werten und ihrem Stand. Gibt die Inserate dieses Teils zurück.
    @discardableResult
    static func create(on item: ClosetItem, boersen: [Boerse.ID], now: Date) -> [BoardCell] {
        for id in BoerseSetup.ordered(boersen) where item.draft(on: id) == nil {
            item.setDraft(BoerseDraft(), on: id, now: now)
        }
        return matrix(items: [item.id], boersen: boersen)
    }

    /// Alle Inserate je Börse (mit Anzeige je Börse), nicht verkauft und nicht gelöscht; Teile in gegebener Reihenfolge.
    static func cells(items: [ClosetItem]) -> [BoardCell] {
        items.filter { !$0.stage.isSold }.flatMap { item in
            Boerse.ID.allCases.compactMap { id -> BoardCell? in
                guard let listing = item.listing(on: id), listing.draft != nil,
                      listing.status != .sold, listing.status != .removed else { return nil }
                return BoardCell(itemID: item.id, boerse: id)
            }
        }
    }

    /// Angehakte, noch offene Inserate eines Teils.
    static func openCells(_ item: ClosetItem, deselected: Set<BoardCell>) -> [BoardCell] {
        cells(items: [item]).filter { !deselected.contains($0) && isOpen(item.listing(on: $0.boerse)?.status) }
    }

    /// Prüfliste (Design-Abstimmung 14.12.2026, Platz 1 „erst was fehlt“): oben die Inserate, denen noch eine Angabe fehlt,
    /// darunter die fertigen; innerhalb beider Gruppen bleibt die gegebene Reihenfolge.
    static func checklist(_ cells: [BoardCell], needsWork: (BoardCell) -> Bool) -> (open: [BoardCell], ready: [BoardCell]) {
        (cells.filter(needsWork), cells.filter { !needsWork($0) })
    }

    /// Veröffentlichen als geführte Reihe (Design Platz 1 „Eine Börse nach der anderen“): die Inserate nach Börse
    /// gruppiert (Reihenfolge wie `Boerse.all`), innerhalb einer Börse in der gegebenen Reihenfolge der Teile.
    static func publishOrder(_ cells: [BoardCell]) -> [BoardCell] {
        BoerseSetup.ordered(cells.map(\.boerse)).flatMap { id in cells.filter { $0.boerse == id } }
    }

    /// Wo steht die Reihe? Börsen der Reihe (in Reihenfolge), Nummer der aktuellen Börse (ab 0) und ihre Inserate.
    static func publishStage(_ queue: [BoardCell], position: Int) -> (boersen: [Boerse.ID], index: Int, cells: [BoardCell]) {
        var boersen: [Boerse.ID] = []
        for cell in queue where !boersen.contains(cell.boerse) { boersen.append(cell.boerse) }
        guard queue.indices.contains(position) else { return (boersen, boersen.count, []) }
        let current = queue[position].boerse
        return (boersen, boersen.firstIndex(of: current) ?? 0, queue.filter { $0.boerse == current })
    }

    /// „2 Teile × 2 Börsen“: verschiedene Teile und verschiedene Börsen der Inserate.
    static func scope(_ cells: [BoardCell]) -> (items: Int, boersen: Int) {
        (Set(cells.map(\.itemID)).count, Set(cells.map(\.boerse)).count)
    }

    /// Noch zu veröffentlichen (Stand „vorbereitet“).
    static func isOpen(_ status: BoerseListing.Status?) -> Bool { status == nil || status == .prepared }

    /// Festpreis oder VB aus der Voreinstellung des Verkäufers (`BoerseSetup.negotiable`, je Börse `BoerseDefaults`).
    static func priceKind(negotiable: Bool?) -> PriceKind? {
        switch negotiable {
        case true?: return .negotiable
        case false?: return .fixed
        case nil: return nil
        }
    }

    /// Felder des Inserats für diese Börse: Vorschlag aus dem Teil und den festen Angaben der Börse, mit eigenen Werten.
    static func steps(for item: ClosetItem, boerse id: Boerse.ID, showPrice: Bool) -> [BoerseStep] {
        let boerse = Boerse.find(id)
        let proposal = BoerseDrafts.proposal(for: item, boerse: boerse, setup: BoerseSetup.load(),
                                             preferences: BoersePreferences.load(for: id), showPrice: showPrice,
                                             confirmed: item.confirmedFacts)
        return BoerseDrafts.applying(proposal, draft: item.draft(on: id), boerse: boerse)
    }

    /// Titel für das Formular im Fenster. Anders als die Kleinanzeigen-App setzt die Webseite ihn nicht selbst: Darum kommt er
    /// auch dort mit, wo `steps` keine Titel-Zeile hat (N1: Bis 22.12.2026 blieb er bei Kleinanzeigen leer).
    static func windowTitle(for item: ClosetItem, boerse id: Boerse.ID, showPrice: Bool) -> String {
        if let own = item.draft(on: id)?.overrides[BoerseField.title.rawValue], !own.isEmpty { return own }
        let facts = BoerseDrafts.facts(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(),
                                       preferences: BoersePreferences.load(for: id), showPrice: showPrice,
                                       confirmed: item.confirmedFacts)
        return facts?.title ?? Selling.safeTitle(of: item)
    }

    /// Alles, was das Fenster der Börse in das Formular einträgt.
    static func windowPayload(for item: ClosetItem, boerse id: Boerse.ID, showPrice: Bool, photos: [Data]) -> MarketWindow.Payload {
        var payload = MarketWindow.payload(steps: steps(for: item, boerse: id, showPrice: showPrice), photos: photos, boerse: id,
                                           title: windowTitle(for: item, boerse: id, showPrice: showPrice))
        payload.priceOpen = payload.price.isEmpty && !leavesPriceOut(item)
        return payload
    }

    // MARK: Preis im Inserat (F2, 23.12.2026)

    /// Der Verkäufer will bewusst keinen Betrag („Ohne Preis“ oder „Zu verschenken“). Nur dann fehlt er ohne Hinweis.
    static func leavesPriceOut(_ item: ClosetItem) -> Bool { item.origin == PriceOrigin.none || item.priceKind == .giveaway }

    /// Vorgeschlagener, noch nicht übernommener Preis eines Teils: der vorgewählte (Herkunft „Orientierung“), sonst die Mitte der
    /// Schätzung. `nil` = schon entschieden, Preisanzeige aus oder kein Vorschlag möglich.
    static func suggestedPrice(of item: ClosetItem, showPrice: Bool) -> Double? {
        guard showPrice, item.stage < .listed, !leavesPriceOut(item), Selling.stackPrice(of: item) == nil else { return nil }
        if Selling.priceUnconfirmed(item) { return item.askingPrice }
        return item.analysis.flatMap { Selling.orientationPrice($0) }
    }

    /// „Inserat erstellen“: Der Tipp übernimmt den Betrag, der mit dem Wort „Vorschlag“ in der Ecke steht, als eigenen Preis.
    static func takeSuggestedPrice(_ item: ClosetItem, showPrice: Bool) {
        guard let price = suggestedPrice(of: item, showPrice: showPrice) else { return }
        PriceStep.apply(PriceDecision(askingPrice: price, origin: .chosen, kind: item.priceKind), to: item)
    }

    /// Aufschrift des Knopfs: Fehlt danach noch etwas, heißt er „Weiter“; was, steht in der Liste darüber.
    static func createTitle(missing: Int, next: Bool) -> String {
        if next { return T("ww277.offer.createNext") }
        return T(missing > 0 ? "missing.next" : "ww277.offer.create")
    }

    // MARK: Nächste Schritte beim Veröffentlichen (F1, 23.12.2026)

    enum Step: Hashable {
        /// Fenster der Börse, dort weitermachen, „Ja, ist online“, App der Börse, „Noch nicht, weitermachen“, nächstes Inserat.
        case window, continueWindow, online, handOver, notYet, next
        /// „Doch nicht online“ (nur im Menü).
        case undo
    }

    /// Knöpfe je Stand, höchstens zwei, der erste ist der Hauptknopf; alles Weitere steht im Menü (`publishMenu`).
    /// `viaApp`: vielleicht schon online (`mayBeOnline`), z. B. an die App der Börse gegeben; dann steht die Frage „Schon online?“ da.
    static func publishSteps(status: BoerseListing.Status?, window: Bool, direct: Bool, viaApp: Bool) -> [Step] {
        if direct || status == .listed || status == .sold || status == .removed { return [.next] }
        if status == .handedOver { return viaApp ? [.online, .notYet] : [window ? .continueWindow : .handOver, .online] }
        return window ? [.window, .handOver] : [.handOver]
    }

    /// Was zusätzlich im Menü „…“ steht (dazu immer „Alle Angaben“ und, solange nichts online ist, „Korrigieren“). `last`: letztes
    /// Inserat der Reihe.
    static func publishMenu(status: BoerseListing.Status?, window: Bool, direct: Bool, viaApp: Bool, last: Bool) -> [Step] {
        let buttons = publishSteps(status: status, window: window, direct: direct, viaApp: viaApp)
        var menu: [Step] = []
        if status == .listed { menu.append(.undo) }
        if status == .handedOver, window, !direct, !buttons.contains(.handOver) { menu.append(.handOver) }
        if !last { menu.append(.next) }
        return menu
    }

    /// Übergebene, noch nicht als online bestätigte Inserate eines Teils: Dort geht es weiter.
    static func resumable(_ item: ClosetItem) -> [BoardCell] {
        cells(items: [item]).filter { item.listing(on: $0.boerse)?.status == .handedOver }
    }

    /// G1, die eine Regel gegen doppelte Anzeigen: Steht dieses Teil bei dieser Börse vielleicht schon? Dann öffnet kein Weg ein
    /// Formular ohne Warnung. Sicher „nein“ heißt es nur vor der ersten Übergabe und nach „Noch nicht“ im Fenster.
    static func mayBeOnline(_ item: ClosetItem, on id: Boerse.ID, defaults: UserDefaults = .standard) -> Bool {
        let listing = item.listing(on: id)
        if item.isListed(on: id) || listing?.status == .listed || listing?.mayBeOnline == true { return true }
        return listing?.status != .handedOver && BoerseSafety.handedOverItems(id, defaults: defaults).contains(item.id)
    }

    /// „Noch nicht“ auf die Frage „Schon online?“: Der Nutzer war gerade dort, also öffnet das Formular ohne Warnung.
    static func notYet(_ item: ClosetItem, on id: Boerse.ID) {
        var list = item.listings
        guard let index = list.firstIndex(where: { $0.boerse == id }), list[index].status == .handedOver else { return }
        list[index].via = .window
        item.listings = list
    }

    /// „Doch nicht online“: Das Inserat ist wieder vorbereitet, mit denselben Angaben. Dort kann noch eine alte Anzeige stehen, darum merkt
    /// sich `BoerseSafety` das Teil, und vor dem nächsten Formular kommt die Warnung.
    static func undoOnline(_ item: ClosetItem, on id: Boerse.ID, now: Date, defaults: UserDefaults = .standard) {
        item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, id, listed: false)
        item.recordListed(id, listed: false, now: now)
        if item.listing(on: id)?.status == .handedOver { item.listings = BoerseListings.setting(item.listings, id, status: .prepared, now: now) }
        BoerseSafety.record(id, itemID: item.id, now: now, counts: false, defaults: defaults)
    }

    static func isOnlineSomewhere(_ item: ClosetItem) -> Bool {
        !item.listedBoersen.isEmpty || item.listings.contains { $0.status == .listed }
    }

    /// Genau ein übergebenes Inserat wartet: Dann gilt „Ja, ist online“ unten auf der Seite für diese Börse. Bei mehreren sagt
    /// nur die Zeile der Börse, welches gemeint ist (G2).
    static func onlineTarget(_ item: ClosetItem) -> Boerse.ID? {
        let waiting = resumable(item)
        return waiting.count == 1 ? waiting[0].boerse : nil
    }

    /// Satz zum Stand „begonnen“: eine Frage, solange Etikami es nicht weiß, sonst die Antwort des Nutzers.
    static func handedKey(mayBeOnline: Bool) -> String { mayBeOnline ? "show.ask.online" : "show.publish.unsent" }

    /// Im Fenster steht jetzt etwas im Formular. Beendet iOS die App, bevor der Nutzer antwortet, fragt sie später nach, statt ein
    /// zweites leeres Formular zu öffnen.
    static func windowFilled(_ item: ClosetItem, boerse id: Boerse.ID, steps: [BoerseStep], now: Date, defaults: UserDefaults = .standard) {
        handedToApp(item, boerse: id, steps: steps, now: now, defaults: defaults)
    }

    /// An App oder Webseite der Börse übergeben: Dort kann der Nutzer jetzt abschicken, ohne dass Etikami es erfährt.
    static func handedToApp(_ item: ClosetItem, boerse id: Boerse.ID, steps: [BoerseStep], now: Date, defaults: UserDefaults = .standard) {
        record(item, boerse: id, steps: steps, via: .app, now: now)
        BoerseSafety.record(id, itemID: item.id, now: now, counts: false, defaults: defaults)
    }

    private static func record(_ item: ClosetItem, boerse id: Boerse.ID, steps: [BoerseStep], via: BoerseListing.Via, now: Date) {
        var values = BoerseChanges.snapshot(steps)
        values[BoerseChanges.photosKey] = item.photoFingerprint
        item.recordHandedOver(id, now: now, values: values, via: via)
        if item.listingReadyAt == nil { item.listingReadyAt = now }
    }

    /// N2: nach dem Fenster festhalten, was der Nutzer sagt: abgeschickt = „online“, noch nicht = „übergeben“ (mit den
    /// Werten, wie bei `handOver`). Zählt für die Tagesgrenze und gegen doppelte Anzeigen (`BoerseSafety`).
    /// `doubt`: Schon vor dem Öffnen war offen, ob dort eine Anzeige steht; „Noch nicht“ gilt dann nur für dieses Fenster.
    static func finishWindow(_ item: ClosetItem, boerse id: Boerse.ID, sent: Bool, steps: [BoerseStep], now: Date, doubt: Bool = false,
                             defaults: UserDefaults = .standard) {
        record(item, boerse: id, steps: steps, via: doubt ? .app : .window, now: now)
        if sent {
            item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, id, listed: true)
            item.recordListed(id, listed: true, now: now)
        }
        // Nur eine abgeschickte Anzeige zählt für die Tagesgrenze; „Noch nicht“ merkt sich nur das Teil.
        BoerseSafety.record(id, itemID: item.id, now: now, counts: sent, defaults: defaults)
    }

    /// Hinweis vor der Übergabe an die App: Wo die Börse den Titel selbst setzt, ist nur die Beschreibung kopiert.
    static func handOverNoteKey(_ steps: [BoerseStep]) -> String {
        steps.contains { $0.field == .title } ? "ww277.publish.handOver.note" : "ww277.publish.handOver.note.text"
    }

    /// Steht statt des Standes „ließ sich nicht öffnen“ da? Bei offener Frage „Schon online?“ steht beides, bei „online“ nichts davon.
    static func saysFailure(_ opened: PlatformOpening?, status: BoerseListing.Status?, doubt: Bool) -> Bool {
        opened == .failed && status != .listed && !(status == .handedOver && doubt)
    }

    /// Text für die Zwischenablage bei der Übergabe: Titel (wo Wiederwert ihn schreibt) und Beschreibung.
    static func clipboardText(_ steps: [BoerseStep]) -> String {
        [BoerseField.title, .description].compactMap { field in steps.first { $0.field == field }?.value }
            .filter { !$0.isEmpty }.joined(separator: "\n\n")
    }

    /// Wie wird veröffentlicht? eBay direkt nur über die vorhandene Verbindung und nur, wenn Verbinden überhaupt
    /// freigegeben ist; alles andere ist eine Übergabe an App oder Webseite der Börse.
    enum Route: Equatable { case ebayDirect, handOver }

    static func route(_ id: Boerse.ID, connectingAvailable: Bool = BoerseSafety.connectingAvailable,
                      ebay: EbayConnect.State) -> Route {
        guard id == .ebay, connectingAvailable else { return .handOver }
        if case .connected = ebay { return .ebayDirect }
        return .handOver
    }

    /// Stand eines Inserats in Worten.
    static func stateKey(_ status: BoerseListing.Status?) -> String {
        switch status {
        case .prepared?, nil: return "ww277.offer.state.prepared"
        case .handedOver?: return "ww277.offer.state.handedOver"
        case .listed?: return "ww277.offer.state.listed"
        case .sold?: return "ww277.offer.state.sold"
        case .removed?: return "ww277.offer.state.removed"
        }
    }

    /// Texte des Ablaufs (für Tests: alle in DE und EN vorhanden).
    static let keys: [String] = [
        "ww277.offer.title", "ww277.offer.lead", "ww277.offer.on", "ww277.offer.off", "ww277.offer.create",
        "ww277.offer.createNext", "ww277.offer.created", "ww277.offer.list.title",
        "ww277.offer.missing", "ww277.offer.correct", "ww277.offer.online", "ww277.offer.publish",
        "ww277.offer.publish.note", "ww277.offer.open", "ww277.offer.state.prepared", "ww277.offer.state.handedOver",
        "ww277.offer.state.listed", "ww277.offer.state.sold", "ww277.offer.state.removed", "ww277.publish.title",
        "ww277.publish.handOver", "ww277.publish.handOver.note", "ww277.publish.handOver.note.text", "ww277.publish.opened.app",
        "ww277.publish.opened.web", "ww277.publish.opened.failed", "ww277.publish.ebay", "ww277.publish.next",
        "ww277.publish.finish", "ww277.publish.done", "ww277.offer.check.count", "ww277.offer.check.scope",
        "ww277.offer.check.open", "ww277.offer.check.ready", "ww277.offer.check.a11y", "ww277.publish.stage",
        "ww277.publish.stage.a11y",
    ]
}
