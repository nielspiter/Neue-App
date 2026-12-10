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
        XCTAssertEqual(Video12Archive.Item.allCases.count, 5)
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
        XCTAssertTrue(root.contains("].filter { $0.id != \"earnings\" || showsEarningsTab },"))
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
}
