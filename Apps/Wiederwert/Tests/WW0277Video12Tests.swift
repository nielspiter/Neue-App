import XCTest
@testable import Wiederwert

/// WW-0277 (Inhaber-Video 10.12.2026, „Mein Film 12“): Übersicht mit vier Kacheln, „Teil suchen“, „Angebot einstellen +“,
/// Reiter „Einnahmen“ und weitere Teile im Archiv, Börsen-Zustand oben im Profil, Versandart unter „Versand“, Name aus einer
/// Stelle. Deutsche Texte nur über die .strings-Datei (CI läuft auf Englisch).
final class WW0277Video12Tests: XCTestCase {
    private let suite = "WW0277Video12Tests"
    private static let appURL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

    private func source(_ path: String) throws -> String {
        guard let text = try? String(contentsOf: Self.appURL.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar: \(path)")
        }
        return text
    }

    /// Werte aller Schlüssel einer Sprache (Zeilen `"schluessel" = "wert";`).
    private func strings(_ lang: String) throws -> [String: String] {
        let text = try source("Resources/\(lang).lproj/Localizable.strings")
        var result: [String: String] = [:]
        for line in text.split(separator: "\n") {
            guard line.hasPrefix("\""), let sep = line.range(of: "\" = \"") else { continue }
            result[String(line[line.index(after: line.startIndex)..<sep.lowerBound])] = String(line[sep.upperBound...].dropLast(2))
        }
        return result
    }

    private func freshDefaults() throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    // MARK: B4/B6: Kacheln und Abschnitte

    func testAbschnitteZusammengelegt() {
        let check = ClosetItem(restoringID: UUID())
        let platform = ClosetItem(restoringID: UUID())
        let ready = ClosetItem(restoringID: UUID())
        let online = ClosetItem(restoringID: UUID())
        let sections = [StackSection(status: .toCheck, atPlatform: false, items: [check]),
                        StackSection(status: .ready, atPlatform: true, items: [platform]),
                        StackSection(status: .ready, atPlatform: false, items: [ready]),
                        StackSection(status: .online, atPlatform: false, items: [online])]
        let merged = Video12Overview.merged(sections)
        XCTAssertEqual(merged.count, 3)
        XCTAssertEqual(merged[0].items.map(\.id), [check.id, platform.id], "erst prüfen, dann bei der Plattform ergänzen")
        XCTAssertEqual(merged[0].status, .toCheck)
        XCTAssertFalse(merged[0].atPlatform)
        XCTAssertEqual(merged[0].title, T("ww277.tile.prepare"))
        XCTAssertEqual(merged[1].items.map(\.id), [ready.id])
        XCTAssertEqual(merged[2].items.map(\.id), [online.id])
        XCTAssertEqual(Set(merged.map(\.id)).count, merged.count, "Kennungen eindeutig")
        // Antippen der Kacheln: „Angebot prüfen und einstellen“ zeigt beide, „Übergeben“ nur die vollständigen.
        XCTAssertEqual(StackFilter.toCheck.apply(merged).flatMap(\.items).map(\.id), [check.id, platform.id])
        XCTAssertEqual(StackFilter.ready.apply(merged).flatMap(\.items).map(\.id), [ready.id])
        // Ohne solche Teile bleibt alles, wie es ist; ohne eigenen Titel wie bisher.
        let plain = Video12Overview.merged([StackSection(status: .online, atPlatform: false, items: [online])])
        XCTAssertEqual(plain.count, 1)
        XCTAssertEqual(plain[0].title, StackStatus.online.title)
        XCTAssertEqual(StackSection(status: .ready, atPlatform: true, items: []).title, T("stack.section.atPlatform"))
    }

    func testKachelNamen() {
        XCTAssertEqual(StackFilter.toCheck.tileLabel(merged: true), T("ww277.tile.prepare"))
        XCTAssertEqual(StackFilter.toCheck.tileLabel(merged: false), StackFilter.toCheck.label)
        for filter in [StackFilter.ready, .online, .sold] {
            XCTAssertEqual(filter.tileLabel(merged: true), filter.label, "\(filter)")
        }
        XCTAssertTrue(StackFilter.toCheck.accessibilityLabel(count: 2, merged: true).contains(T("ww277.tile.prepare")))
        XCTAssertEqual(StackFilter.heroFilters, [.toCheck, .ready, .online, .sold], "vier Kacheln")
        let empty = StackDigest.empty
        XCTAssertEqual(StackFilter.counts(in: empty, merged: true).values.reduce(0, +), 0)
    }

    func testTexteDeutschUndEnglisch() throws {
        let de = try strings("de"), en = try strings("en")
        let expected: [(String, String, String)] = [
            ("ww277.search", "Teil suchen", "Search items"),
            ("ww277.tile.prepare", "Angebot prüfen und einstellen", "Check and list"),
            ("stack.filter.ready", "Übergeben", "Handed over"),
            ("stack.filter.online", "Online", "Online"),
            ("stack.filter.sold", "Verkauft", "Sold"),
            ("ww277.create", "Angebot einstellen", "Create listing"),
            ("ww277.market.handOver", "Übergabe an die App", "Hand-over to the app"),
            ("ww277.shipMode", "Versandart", "Shipping method"),
            ("ww277.priceKind", "Festpreis oder VB", "Fixed price or negotiable"),
            ("ww277.archive.title", "Archiv", "Archive"),
        ]
        for (key, german, english) in expected {
            XCTAssertEqual(de[key], german, key)
            XCTAssertEqual(en[key], english, key)
        }
        for key in Video12Archive.keys + ["ww277.market.notChosen", "ww277.market.note", "ww277.market.hint", "ww277.create.hint"] {
            XCTAssertNotNil(de[key], "de: \(key)")
            XCTAssertNotNil(en[key], "en: \(key)")
        }
        XCTAssertFalse(try XCTUnwrap(de["ww277.search"]).contains("Marke"), "nicht mehr „Marke“")
        // Ehrlich: kein „verbunden“ für Börsen ohne Schnittstelle, keine Passwort-Abfrage.
        XCTAssertFalse(try XCTUnwrap(de["ww277.market.handOver"]).lowercased().contains("verbunden"))
        XCTAssertTrue(try XCTUnwrap(de["ww277.market.note"]).contains("nie nach deinem Passwort"))
    }

    // MARK: Archiv

    func testArchivAbWerkAusUndNurMitNeuerOberflaeche() throws {
        let defaults = try freshDefaults()
        // WW-0277 C12: fünf weitere Teile aus dem Teil-Blatt (Antworten, Maße, Ändern/Kopieren je Feld, „Als Nächstes“,
        // Börsen-Wahl am Ende); dazu der bisherige Weg der Ergebnisseite („Inserat weitergeben“, Ändern/Kopieren, Börsen-Karte).
        XCTAssertEqual(Video12Archive.Item.allCases.count, 12)
        for item in Video12Archive.Item.allCases {
            XCTAssertTrue(item.key.hasPrefix("wiederwert.archive."))
            XCTAssertFalse(Video12Archive.isOn(item, defaults: defaults), "\(item) ab Werk aus")
            XCTAssertTrue(Video12Archive.hides(item, surfaceOn: true, defaults: defaults), "\(item) fehlt in der Werks-Ansicht")
            XCTAssertFalse(Video12Archive.hides(item, surfaceOn: false, defaults: defaults), "\(item): App Store unverändert")
            defaults.set(true, forKey: item.key)
            XCTAssertFalse(Video12Archive.hides(item, surfaceOn: true, defaults: defaults), "\(item) zurückgeholt")
        }
        XCTAssertFalse(Video12Overview.merges(surfaceOn: true, defaults: defaults), "Archiv holt die alten Abschnitte zurück")
        defaults.removePersistentDomain(forName: suite)
        XCTAssertTrue(Video12Overview.merges(surfaceOn: true, defaults: defaults))
        XCTAssertFalse(Video12Overview.merges(surfaceOn: false, defaults: defaults))
    }

    func testArchivInAppMd() throws {
        let app = try source("APP.md")
        XCTAssertTrue(app.contains("## Archiv (Video 10.12.)"))
        for item in Video12Archive.Item.allCases {
            XCTAssertTrue(app.contains("`\(item.key)`"), "\(item) fehlt in APP.md")
        }
    }

    // MARK: E16: Börsen im Profil

    func testBoersenZustandEhrlich() {
        let offered: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay, .willhaben]
        let rows = MarketStates.rows(offered: offered, chosen: [.kleinanzeigen, .ebay], ebay: .notAvailable)
        XCTAssertEqual(rows.map(\.boerse), offered, "Reihenfolge der Auswahl")
        XCTAssertEqual(rows.map(\.state), [.handOver, .notChosen, .handOver, .notChosen])
        XCTAssertEqual(rows[0].stateText, T("ww277.market.handOver"))
        XCTAssertEqual(rows[1].stateText, T("ww277.market.notChosen"))
        let until = Date(timeIntervalSince1970: 2_000_000_000)
        XCTAssertEqual(MarketStates.rows(offered: [.ebay], chosen: [.ebay], ebay: .connected(until: until))[0].state, .connected)
        XCTAssertEqual(MarketStates.rows(offered: [.ebay], chosen: [.ebay], ebay: .disconnected)[0].state, .connectable)
        // „Verbunden“ nie für Börsen ohne Schnittstelle, auch wenn eBay verbunden ist.
        let connected = MarketStates.rows(offered: offered, chosen: offered, ebay: .connected(until: until))
        XCTAssertEqual(connected.filter { $0.state == .connected }.map(\.boerse), [.ebay])
    }

    func testSchalterHierVerkaufeIch() throws {
        let defaults = try freshDefaults()
        XCTAssertEqual(BoerseSetup.load(defaults: defaults, country: .de).chosen, [.kleinanzeigen, .vinted, .ebay])
        XCTAssertTrue(MarketStates.setChosen(.willhaben, true, defaults: defaults, country: .de))
        XCTAssertTrue(BoerseSetup.isDone(defaults: defaults), "gespeichert wie die Einrichtung")
        XCTAssertEqual(BoerseSetup.load(defaults: defaults, country: .de).chosen, [.kleinanzeigen, .vinted, .ebay, .willhaben])
        XCTAssertFalse(MarketStates.setChosen(.willhaben, true, defaults: defaults, country: .de), "schon gewählt")
        for id in [Boerse.ID.kleinanzeigen, .vinted, .ebay] {
            XCTAssertTrue(MarketStates.setChosen(id, false, defaults: defaults, country: .de))
        }
        XCTAssertFalse(MarketStates.setChosen(.willhaben, false, defaults: defaults, country: .de), "die letzte bleibt")
        XCTAssertEqual(BoerseSetup.load(defaults: defaults, country: .de).chosen, [.willhaben])
        defaults.removePersistentDomain(forName: suite)
    }

    // MARK: E18: Versandart unter „Versand“

    func testVersandartUnterpunkt() {
        XCTAssertEqual(Video12Shipping.modes, [.ship, .both])
        XCTAssertEqual(Video12Shipping.mode(from: .ship), .ship)
        XCTAssertEqual(Video12Shipping.mode(from: .both), .both)
        XCTAssertEqual(Video12Shipping.mode(from: .pickup), .both)
        XCTAssertEqual(Video12Shipping.mode(from: .unset), .both)
    }

    // MARK: A1: Name aus einer Stelle

    func testNameAusEinerStelle() throws {
        XCTAssertEqual(AppName.display, "Wiederwert")
        XCTAssertFalse(AppName.logoSymbol.isEmpty)
        let stack = try source("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains(".navigationTitle(newSurface ? AppName.display : T(\"stack.title\"))"))
        XCTAssertTrue(stack.contains("Image(systemName: AppName.logoSymbol)"))
    }

    // MARK: Stellen in den Ansichten

    func testAnsichtenAmSchalter() throws {
        let stack = try source("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains(".searchable(text: $search, prompt: newSurface ? T(\"ww277.search\") : T(\"stack.search\"))"))
        XCTAssertTrue(stack.contains("Text(T(\"ww277.create\"))"))
        XCTAssertTrue(stack.contains("Image(systemName: \"plus\").accessibilityHidden(true)"))
        XCTAssertTrue(stack.contains("if signatureAsk, !Video12Archive.hides(.signatureCard), ListingSignature.shouldAsk("))
        XCTAssertTrue(stack.contains("if atPlatform > 0, !mergesSections {"))
        XCTAssertTrue(stack.contains("return stageFilter.apply(mergesSections ? Video12Overview.merged(all) : all)"))
        let root = try source("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("].filter { ($0.id != \"earnings\" || showsEarningsTab) && ($0.id != \"bargain\" || showsBargainTab) },"))
        XCTAssertTrue(root.contains("private var showsEarningsTab: Bool { !Video12Archive.hides(.earningsTab) }"))
        let profile = try source("Sources/Views/OtherViews.swift")
        XCTAssertTrue(profile.contains("if NewFlow.isOn { BoersenProfileSection() } else if NewSurface.isOn { MarketStateSection() }"))
        XCTAssertTrue(profile.contains("if PreviewPage.isAvailable, NewSurface.isOn { ArchivePageSection() }"))
        XCTAssertTrue(profile.contains("if !Video12Archive.hides(.profileShipping) {"))
        let setup = try source("Sources/Views/BoerseSetupView.swift")
        XCTAssertTrue(setup.contains("if showsShipMode, setup.ships == true {"))
        XCTAssertTrue(setup.contains("if !zipBoersen.isEmpty, showsOnceBlock {"))
        let views = try source("Sources/Views/Video12Views.swift")
        XCTAssertFalse(views.contains("SecureField"), "keine Passwort-Abfrage für Börsen")
        XCTAssertTrue(views.contains("EbayConnectCard()"), "eBay über den bisherigen Weg (Anmeldung bei eBay)")
    }

    // MARK: C: vom Foto zum Inserat je Börse

    func testInserateJeTeilUndBoerse() {
        let first = ClosetItem(restoringID: UUID())
        let second = ClosetItem(restoringID: UUID())
        // 2 Teile × 2 Börsen = 4 Inserate, Börsen in fester Reihenfolge.
        let matrix = Video12Offer.matrix(items: [first.id, second.id], boersen: [.vinted, .kleinanzeigen])
        XCTAssertEqual(matrix.count, 4)
        XCTAssertEqual(matrix.map(\.boerse), [.kleinanzeigen, .vinted, .kleinanzeigen, .vinted])
        XCTAssertEqual(matrix.map(\.itemID), [first.id, first.id, second.id, second.id])
        XCTAssertEqual(Video12Offer.matrix(items: [first.id], boersen: []).count, 0)
        // „Angebot erstellen“ legt je Teil und angehakter Börse eine Anzeige je Börse an (vorbereitet).
        XCTAssertEqual(Video12Offer.create(on: first, boersen: [.kleinanzeigen, .vinted], now: .now).count, 2)
        XCTAssertEqual(Video12Offer.create(on: second, boersen: [.kleinanzeigen, .vinted], now: .now).count, 2)
        let cells = Video12Offer.cells(items: [first, second])
        XCTAssertEqual(cells.count, 4)
        XCTAssertEqual(Set(cells), Set(matrix))
        for cell in cells {
            let item = cell.itemID == first.id ? first : second
            XCTAssertNotNil(item.draft(on: cell.boerse))
            XCTAssertEqual(item.listing(on: cell.boerse)?.status, .prepared)
            XCTAssertTrue(Video12Offer.isOpen(item.listing(on: cell.boerse)?.status))
        }
        // Noch einmal: keine doppelten Inserate, eigene Werte bleiben.
        var own = BoerseDraft()
        own.overrides[BoerseField.price.rawValue] = "25"
        first.setDraft(own, on: .vinted, now: .now)
        Video12Offer.create(on: first, boersen: [.kleinanzeigen, .vinted], now: .now)
        XCTAssertEqual(Video12Offer.cells(items: [first, second]).count, 4)
        XCTAssertEqual(first.draft(on: .vinted)?.overrides[BoerseField.price.rawValue], "25")
        // Übergeben ist nicht mehr offen, bleibt aber in der Liste.
        first.recordHandedOver(.kleinanzeigen, now: .now)
        XCTAssertFalse(Video12Offer.isOpen(first.listing(on: .kleinanzeigen)?.status))
        XCTAssertEqual(Video12Offer.cells(items: [first]).count, 2)
    }

    func testAuswahlNurBoersenAusDemProfil() {
        let chosen: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
        XCTAssertEqual(Video12Offer.checked(chosen: chosen, stored: nil), chosen, "ab Werk alle gewählten angehakt")
        XCTAssertEqual(Video12Offer.checked(chosen: chosen, stored: ""), chosen)
        XCTAssertEqual(Video12Offer.checked(chosen: chosen, stored: "ebay,kleinanzeigen"), [.kleinanzeigen, .ebay])
        XCTAssertEqual(Video12Offer.checked(chosen: chosen, stored: "willhaben"), chosen, "nicht im Profil: zählt nicht")
        XCTAssertEqual(Video12Offer.checked(chosen: chosen, stored: "willhaben,vinted"), [.vinted])
        XCTAssertEqual(Video12Offer.toggled([.kleinanzeigen], .ebay), [.kleinanzeigen, .ebay])
        XCTAssertEqual(Video12Offer.toggled([.kleinanzeigen, .ebay], .kleinanzeigen), [.ebay])
        XCTAssertEqual(Video12Offer.raw([.ebay, .kleinanzeigen]), "kleinanzeigen,ebay")
    }

    func testFestpreisOderVBAusDerVoreinstellung() {
        XCTAssertEqual(Video12Offer.priceKind(negotiable: true), .negotiable)
        XCTAssertEqual(Video12Offer.priceKind(negotiable: false), .fixed)
        XCTAssertNil(Video12Offer.priceKind(negotiable: nil))
        func facts(_ negotiable: Bool?) -> BoerseItemFacts {
            BoerseItemFacts(title: "Pullover", description: "Text", conditionGrade: "good", conditionText: "Gut",
                            categoryPath: nil, price: 30, priceKind: Video12Offer.priceKind(negotiable: negotiable), ships: true)
        }
        let vb = BoerseAssistant.steps(for: .kleinanzeigen, facts: facts(true))
        XCTAssertEqual(vb.first { $0.field == .priceKind }?.value, "VB")
        let fixed = BoerseAssistant.steps(for: .kleinanzeigen, facts: facts(false))
        XCTAssertEqual(fixed.first { $0.field == .priceKind }?.value, "Festpreis")
        XCTAssertNil(BoerseAssistant.steps(for: .kleinanzeigen, facts: facts(nil)).first { $0.field == .priceKind })
        // Nur Felder, die die Börse hat: Vinted führt keine Preisart (unbelegt), also keine Zeile dafür.
        XCTAssertNil(BoerseAssistant.steps(for: .vinted, facts: facts(true)).first { $0.field == .priceKind })
        for boerse in Boerse.all {
            let fields = BoerseAssistant.steps(for: boerse, facts: facts(true)).map(\.field)
            XCTAssertTrue(fields.allSatisfy { boerse.fields.contains($0) }, "\(boerse.name): nur eigene Felder")
        }
    }

    func testVeroeffentlichenEhrlich() {
        let until = Date(timeIntervalSince1970: 2_000_000_000)
        // eBay direkt nur mit freigegebenem Verbinden und echter Verbindung; sonst Übergabe an die App.
        XCTAssertEqual(Video12Offer.route(.ebay, connectingAvailable: false, ebay: .connected(until: until)), .handOver)
        XCTAssertEqual(Video12Offer.route(.ebay, connectingAvailable: true, ebay: .connected(until: until)), .ebayDirect)
        XCTAssertEqual(Video12Offer.route(.ebay, connectingAvailable: true, ebay: .disconnected), .handOver)
        XCTAssertEqual(Video12Offer.route(.ebay, connectingAvailable: true, ebay: .notAvailable), .handOver)
        for id in Boerse.ID.allCases where id != .ebay {
            XCTAssertEqual(Video12Offer.route(id, connectingAvailable: true, ebay: .connected(until: until)), .handOver, "\(id)")
        }
        XCTAssertEqual(Video12Offer.route(.ebay, ebay: .connected(until: until)),
                       BoerseSafety.connectingAvailable ? .ebayDirect : .handOver)
        let steps = [BoerseStep(field: .title, value: "Pullover", source: .appText, copies: true),
                     BoerseStep(field: .price, value: "30", source: .appText, copies: true),
                     BoerseStep(field: .description, value: "Schöner Pullover", source: .appText, copies: true)]
        XCTAssertEqual(Video12Offer.clipboardText(steps), "Pullover\n\nSchöner Pullover")
        XCTAssertEqual(Video12Offer.clipboardText(Array(steps.dropFirst())), "Schöner Pullover")
    }

    func testKeinePasswortFelderUndKeinNeuerWegUmDenKern() throws {
        let views = try source("Sources/Views/Video12OfferViews.swift")
        let lower = views.lowercased()
        XCTAssertFalse(lower.contains("securefield"), "keine Passwort-Felder")
        XCTAssertFalse(lower.contains("password"), "keine Passwörter")
        XCTAssertFalse(views.contains("URLSession"), "nichts wird von selbst eingestellt")
        XCTAssertTrue(views.contains("PlatformOpening.openOnDevice(boerse: boerse)"), "Übergabe an App oder Webseite")
        XCTAssertTrue(views.contains("EbayConnectCard(item: item)"), "eBay nur über den vorhandenen Weg")
        XCTAssertTrue(views.contains("if route == .ebayDirect {"))
        let root = try source("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("onAnalyzeAll: NewFlow.isOn || Video12Offer.isOn ? { startSequence() } : nil"))
        XCTAssertTrue(root.contains("presetImages: scanPreset"), "Auswertung weiter über den Ablauf des Kerns")
        let result = try source("Sources/Views/ItemResultView.swift")
        XCTAssertTrue(result.contains("if section == .photos, Video12Offer.isOn {"))
        // Ergebnisseite: bisheriger Weg im Archiv (`resultHandover`), ab Werk nur der neue Ablauf.
        XCTAssertTrue(result.contains("private var showsOldPath: Bool { !Video12Archive.hides(.resultHandover) }"))
        XCTAssertTrue(result.contains("if section == .listing, showsOldPath, let savedItem,"), "Börsen-Karte im Archiv")
        XCTAssertTrue(result.contains("if !priceFocused && !sizeFocused && (handedOver || showsOldPath) {"), "„Inserat weitergeben“ im Archiv")
        XCTAssertTrue(result.contains("case .listing:\n            // WW-0277 (C12): „Dein Inserat“ mit Ändern/Kopieren je Feld im Archiv (`resultHandover`).\n            if showsOldPath {"),
                      "Ändern/Kopieren im Archiv")
        let stack = try source("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains(".accessibilityIdentifier(\"createListing\")"))
        XCTAssertTrue(stack.contains("OfferCreateCard(item: item)"))
        XCTAssertTrue(stack.contains("if !Video12Archive.hides(.singleSteps) {"))
        XCTAssertTrue(stack.contains("!Video12Archive.hides(.replies)"))
        XCTAssertTrue(stack.contains("!Video12Archive.hides(.boerseChoiceEnd)"))
        XCTAssertTrue(stack.contains("if Video12Archive.hides(.nextUp) {"))
        let edit = try source("Sources/Views/StackItemEditCard.swift")
        XCTAssertTrue(edit.contains("if !Video12Archive.hides(.measures) {"))
    }

    func testTexteAblaufDeutschUndEnglisch() throws {
        let de = try strings("de"), en = try strings("en")
        for key in Video12Offer.keys + ["ww277.offer.empty"] {
            XCTAssertNotNil(de[key], "de: \(key)")
            XCTAssertNotNil(en[key], "en: \(key)")
        }
        XCTAssertEqual(de["ww277.offer.create"], "Angebot erstellen")
        XCTAssertEqual(en["ww277.offer.create"], "Create offer")
        XCTAssertEqual(de["ww277.offer.publish"], "Veröffentlichen (%d)")
        XCTAssertEqual(de["stack.keepScanning"], "Weiter fotografieren")
        // Ehrlich: übergeben, dort abschicken; nie Passwort, nichts von selbst.
        let note = try XCTUnwrap(de["ww277.offer.publish.note"])
        XCTAssertTrue(note.contains("abschicken tust du es dort"))
        XCTAssertTrue(note.contains("nie mit deinem Passwort"))
        XCTAssertTrue(try XCTUnwrap(de["ww277.publish.handOver.note"]).contains("abschicken"))
        XCTAssertFalse(try XCTUnwrap(de["ww277.offer.state.handedOver"]).contains("online"), "übergeben ist nicht online")
    }
}
