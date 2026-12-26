import XCTest
import SwiftData
@testable import Preiswacht

/// Zählt zugestellte Mitteilungen, statt sie zu schicken.
private actor Zusteller: AlertCenter {
    private(set) var zahl = 0
    func isAuthorized() async -> Bool { true }
    func deliver(id: String, title: String, body: String) async -> Bool {
        zahl += 1
        return true
    }
    func schedule(id: String, at date: Date, title: String, body: String) async {}
    func removePending(prefix: String) async {}
}

/// Falltabelle: Titel, Zeile, Einzelseite, Mitteilung und VoiceOver sagen in jedem Zustand dasselbe darüber, ob die App einen Preis selbst prüft.
@MainActor
final class PruefstandTests: XCTestCase {
    /// Was eine Shop-Seite antwortet.
    private enum Seite: String, CaseIterable {
        case lesbar, gesperrt, keinPreis, ab, ausfuehrungen, fremd, ohneNetz

        func antwort(_ preis: Double = 110) -> Result<PriceParser.Found, PriceFetcher.Failure> {
            switch self {
            case .lesbar: return .success(.init(price: preis, currency: "EUR"))
            case .fremd: return .success(.init(price: 95, currency: "CHF"))
            case .ab: return .success(.init(price: 79, currency: "EUR", isFromPrice: true))
            case .ausfuehrungen:
                return .success(.init(price: 79, currency: "EUR", variants: [.init(key: "R", name: "Rot", price: 79, currency: "EUR"),
                                                                             .init(key: "B", name: "Blau", price: 99, currency: "EUR")]))
            case .gesperrt: return .failure(.blocked)
            case .keinPreis: return .failure(.noPrice)
            case .ohneNetz: return .failure(.network)
            }
        }
    }

    /// Unabhängig vom Code aufgeschrieben: Geht ein Shop oder war er nur ohne Netz, ist nichts gestört, sonst zählt der Grund mit der
    /// hilfreichsten Handlung. Rechnen alle Shops fremd, fragt die Wache nach der Währung.
    private func soll(_ seiten: [Seite]) -> Stoerung? {
        if seiten.isEmpty { return .link }
        if seiten.contains(.lesbar) || seiten.contains(.ohneNetz) { return nil }
        if seiten.contains(.ausfuehrungen) { return .ausfuehrung }
        if seiten.contains(.ab) { return .abPreis }
        if seiten.contains(.keinPreis) { return .keinPreis }
        return seiten.contains(.gesperrt) ? .gesperrt : nil
    }

    /// Alle Listen aus `n` Seiten, jede Reihenfolge.
    private func alle(_ n: Int) -> [[Seite]] {
        n == 0 ? [[]] : alle(n - 1).flatMap { vorn in Seite.allCases.map { vorn + [$0] } }
    }

    private func reihenfolgen(_ n: Int) -> [[Int]] {
        n == 0 ? [[]] : reihenfolgen(n - 1).flatMap { kurz in (0..<n).map { stelle in Array(kurz.prefix(stelle)) + [n - 1] + Array(kurz.dropFirst(stelle)) } }
    }

    private func wache(_ n: Int) -> Watch {
        let w = Watch(title: "Ware", shop: "", price: 120, source: .manual, targetPrice: 100)
        for i in 0..<n { w.addLink("https://shop\(i).example/p") }
        return w
    }

    private func pruefe(_ w: Watch, _ seiten: [Seite], reihe: [Int]? = nil, preis: Double = 110, _ center: AlertCenter) async {
        let ids = w.links.map(\.id)
        for i in reihe ?? Array(ids.indices) { _ = await WatchService.apply(seiten[i].antwort(preis), link: ids[i], to: w, center: center) }
    }

    /// Alle Stellen, die etwas über die Wache sagen, gegen dieselbe Erwartung.
    private func alleSagenDasselbe(_ w: Watch, _ erwartet: Stoerung?, _ was: String, line: UInt = #line) {
        XCTAssertEqual(Pruefstand.stoerung(w), erwartet, was, line: line)
        var fragtWaehrung = false
        if case .currency = PriceRules.status(w) { fragtWaehrung = true }
        let gezaehlt = erwartet == nil && !fragtWaehrung
        // Titel.
        XCTAssertEqual(Pruefstand.prueftSelbst(w), gezaehlt, was, line: line)
        let titel = w.links.isEmpty ? T("list.title.none") : gezaehlt ? T("list.title.one") : T("list.title.some", 0, 1)
        XCTAssertEqual(WatchListView.titel([w]), titel, was, line: line)
        // Zeile: Entweder der Ausweg oder die Meldung steht da, sonst nur der Abstand.
        XCTAssertEqual(StatusText.meldung(w) != nil, fragtWaehrung, was, line: line)
        // Einzelseite: Der genannte Grund steht bei mindestens einem Shop, und gezählt wird nur, wenn einer ohne Grund ist.
        let zustaende = w.links.map { w.zustand($0) }
        XCTAssertEqual(zustaende.contains { $0.isEmpty || $0 == "network" } && !fragtWaehrung, gezaehlt, was, line: line)
        if !w.links.isEmpty { XCTAssertTrue(zustaende.contains(w.befund), was, line: line) }
        // VoiceOver: Steht etwas im Weg, wird es auch vorgelesen.
        let gesprochen = [StatusText.spoken(w), StatusText.note(w)].compactMap { $0 }
        if !gezaehlt {
            let gruende = [T("check.noLink"), T("status.currency", "CHF")] + ["variants", "from", "noPrice", "blocked", "currency"].map(PriceRules.errorText)
            XCTAssertTrue(gesprochen.contains { gruende.contains($0) }, "\(was): \(gesprochen)", line: line)
        }
        // „zuletzt …“ nur, wenn wirklich ein Preis gelesen wurde.
        if !w.links.contains(where: { $0.readAt != nil }) { XCTAssertNil(Pruefstand.gelesen(w), was, line: line) }
    }

    /// Jede Verbindung aus null bis drei Shops, jede Reihenfolge der Antworten, danach ohne Netz geöffnet und jeder Shop einmal entfernt.
    func testEveryCombinationSaysTheSameEverywhere() async throws {
        let center = Zusteller()
        for n in 0...3 {
            for seiten in alle(n) {
                for reihe in reihenfolgen(n) {
                    let was = seiten.map(\.rawValue).joined(separator: "+") + " \(reihe)"
                    let w = wache(n)
                    // Angelegt, noch nicht geprüft.
                    alleSagenDasselbe(w, n == 0 ? .link : nil, was + " angelegt")
                    await pruefe(w, seiten, reihe: reihe, center)
                    alleSagenDasselbe(w, soll(seiten), was)
                    // Ohne Netz geöffnet: Ein bekannter Grund bleibt, bis die Seite wieder gelesen wurde.
                    await pruefe(w, seiten.map { _ in .ohneNetz }, reihe: reihe, center)
                    alleSagenDasselbe(w, soll(seiten), was + " ohne Netz")
                    // Reihenfolgen der Antworten sind geprüft; der Rest hängt nur am Stand danach.
                    guard reihe == Array(0..<n) else { continue }
                    for i in 0..<n {
                        let rest = wache(n)
                        await pruefe(rest, seiten, center)
                        rest.removeLink(rest.links[i].id)
                        WatchService.settle(rest)
                        var uebrig = seiten
                        uebrig.remove(at: i)
                        alleSagenDasselbe(rest, soll(uebrig), was + " ohne Shop \(i)")
                        // Link geändert: Der neue ist noch ungeprüft, die App sieht selbst nach.
                        XCTAssertTrue(rest.addLink("https://neu.example/p"))
                        alleSagenDasselbe(rest, nil, was + " Link \(i) geändert")
                    }
                }
            }
        }
        let zahl = await center.zahl
        XCTAssertEqual(zahl, 0, "110 € bei Wunsch 100 € meldet nie")
    }

    /// Dieselbe Störung kommt durch den echten Abruf an und verschwindet erst, wenn die Seite wieder einen Preis nennt.
    func testReasonStaysUntilThePageIsReadAgain() async {
        let center = Zusteller()
        for seite in Seite.allCases where soll([seite]) != nil {
            let w = wache(1)
            await pruefe(w, [seite], center)
            for _ in 0..<2 { await pruefe(w, [.ohneNetz], center) }
            alleSagenDasselbe(w, soll([seite]), seite.rawValue)
            await pruefe(w, [.lesbar], center)
            alleSagenDasselbe(w, nil, seite.rawValue + " wieder lesbar")
            // War die Seite zuletzt lesbar, ist ohne Netz nichts gestört; der Hinweis steht dabei.
            await pruefe(w, [.ohneNetz], center)
            alleSagenDasselbe(w, nil, seite.rawValue + " lesbar, dann ohne Netz")
            XCTAssertEqual(StatusText.note(w), T("status.error.network"))
        }
    }

    /// Ohne Netz geprüft zählt nicht als Prüfung, auch wenn der Grund der Seite stehen bleibt: Die App versucht es sofort wieder.
    func testOfflineNeverCountsAsACheck() async {
        let w = wache(1), start = Date().addingTimeInterval(-7200)
        _ = await WatchService.apply(.failure(.blocked), link: w.links[0].id, to: w, center: Zusteller(), now: start)
        XCTAssertEqual(w.lastCheck, start)
        await pruefe(w, [.ohneNetz], Zusteller())
        XCTAssertEqual(w.lastCheck, start)
        XCTAssertTrue(PriceRules.isDue(lastCheck: w.lastCheck))
        XCTAssertNotNil(Pruefstand.gescheitert([w]))
    }

    /// Kommt eine Meldung, sagen Titel und Zeile dasselbe wie sie, neben jedem anderen Shop und in beiden Reihenfolgen.
    func testAlarmAndTitleAgree() async {
        for andere in Seite.allCases {
            for reihe in [[0, 1], [1, 0]] {
                let center = Zusteller(), w = wache(2), was = "\(andere.rawValue) \(reihe)"
                await pruefe(w, [.lesbar, andere], reihe: reihe, preis: 90, center)
                let zahl = await center.zahl
                XCTAssertEqual(zahl, 1, was)
                XCTAssertEqual(WatchListView.titel([w]), T("hit.title"), was)
                XCTAssertEqual(PriceRules.status(w), .reached, was)
                XCTAssertNil(Pruefstand.stoerung(w), was)
                XCTAssertEqual(StatusText.spoken(w), T("status.reached"), was)
            }
        }
    }

    /// Nur fremde Shops, und es ist nicht klar, welche Währung gemeint ist: nicht gezählt, mit Ausweg.
    func testDifferentForeignCurrenciesAreNotWatched() async {
        let w = wache(2)
        for (i, code) in ["CHF", "PLN"].enumerated() {
            _ = await WatchService.apply(.success(.init(price: 95, currency: code)), link: w.links[i].id, to: w, center: Zusteller())
        }
        XCTAssertNil(w.suggestedCurrency)
        alleSagenDasselbe(w, .waehrung, "zwei fremde Währungen")
        XCTAssertFalse(Stoerung.waehrung.grund.isEmpty || Stoerung.waehrung.tat.isEmpty)
    }

    /// Nach dem Neustart der App steht überall dasselbe, für jeden Shop-Zustand und jedes Paar.
    func testStateSurvivesARestart() async throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("stand-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = ordner.appendingPathComponent("wachen.store")
        let faelle = alle(1) + alle(2)
        do {
            let c = try ModelContainer(for: Watch.self, configurations: ModelConfiguration(url: datei))
            for (i, seiten) in faelle.enumerated() {
                let w = wache(seiten.count)
                w.title = "\(i)"
                await pruefe(w, seiten, Zusteller())
                c.mainContext.insert(w)
            }
            try c.mainContext.save()
        }
        let c = try ModelContainer(for: Watch.self, configurations: ModelConfiguration(url: datei))
        let da = try c.mainContext.fetch(FetchDescriptor<Watch>())
        XCTAssertEqual(da.count, faelle.count)
        for w in da {
            let seiten = faelle[try XCTUnwrap(Int(w.title))]
            alleSagenDasselbe(w, soll(seiten), "neu gestartet: " + seiten.map(\.rawValue).joined(separator: "+"))
        }
    }

    /// Alte Daten: Was die vorige Fassung falsch gemerkt hatte, zählt nicht mehr; Wachen ohne Shop-Liste behalten ihren Grund.
    func testOldDataIsReadCorrectly() async {
        let w = wache(1)
        w.links[0].error = "from"
        w.links[0].checkedAt = Date()
        w.lastCheck = Date()
        XCTAssertEqual(w.lastError, "", "so hat es das Formular bisher gesichert")
        alleSagenDasselbe(w, .abPreis, "ab-Preis beim Anlegen")
        let zwei = wache(2)
        zwei.links[0].error = "blocked"
        zwei.links[1].error = "blocked"
        zwei.lastError = "network"
        alleSagenDasselbe(zwei, .gesperrt, "von „network“ überdeckt")
        let alt = Watch(title: "Alt", shop: "", price: 120, source: .manual, targetPrice: 100)
        alt.urlString = "https://a.example/p"
        alt.lastError = "blocked"
        XCTAssertEqual(Pruefstand.stoerung(alt), .gesperrt)
        alt.adoptLegacyLink()
        alleSagenDasselbe(alt, .gesperrt, "in die Shop-Liste übernommen")
        let leer = Watch(title: "Alt", shop: "Laden", price: 120, source: .manual, targetPrice: 100)
        leer.lastError = "blocked"
        alleSagenDasselbe(leer, .link, "ohne Link gilt kein alter Fehler")
    }

    /// Ausführung gewählt, dann ohne Netz: Die Frage ist beantwortet und kommt nicht wieder.
    func testChosenVariantAnswersTheQuestion() async {
        let w = wache(1)
        await pruefe(w, [.ausfuehrungen], Zusteller())
        w.waehle("B", for: w.links[0].id)
        XCTAssertEqual(w.links[0].variantKey, "B")
        await pruefe(w, [.ohneNetz], Zusteller())
        alleSagenDasselbe(w, nil, "gewählt, dann ohne Netz")
    }

    // MARK: Durch das Formular bis zum Sichern

    private let seite = URL(string: "https://a.example/p")!

    private func formular(_ s: Seite) -> Eingabe {
        var f = Eingabe()
        f.link = "a.example/p"
        _ = f.beginne(seite)
        switch s.antwort() {
        case .success(var found):
            found.title = "Ware"
            f.geholt(found)
        case .failure(let fehler):
            f.gescheitert(fehler)
            f.title = "Ware"
        }
        return f
    }

    /// T1a: Jeder Zustand der Seite, beim Anlegen gesichert, ist gleich danach richtig gezählt, noch vor der nächsten Prüfung und auch ohne Netz.
    func testSavedFormKnowsWhyItIsNotChecked() async {
        for s in Seite.allCases where s != .fremd {
            var f = formular(s)
            if f.price.isEmpty {
                f.price = 120.0.editable
                f.currency = "EUR"
                f.suggestTarget()
            }
            XCTAssertEqual(f.abschluss, soll([s]) == nil ? .anlegen : .merken, s.rawValue)
            XCTAssertTrue(f.canSave, s.rawValue)
            let w = f.wache(.link)
            alleSagenDasselbe(w, soll([s]), "gesichert: " + s.rawValue)
            await pruefe(w, [.ohneNetz], Zusteller())
            alleSagenDasselbe(w, soll([s]), "gesichert, ohne Netz: " + s.rawValue)
        }
    }

    /// Kennt die App den Preis nicht und kann ihn nicht lesen, muss er dastehen; vorher ist der Knopf gesperrt, und die Meldung ist ein Hinweis.
    func testPageWithoutPriceNeedsOne() {
        for s in [Seite.keinPreis, .gesperrt, .ab, .ausfuehrungen] {
            var f = formular(s)
            XCTAssertFalse(f.canSave, s.rawValue)
            XCTAssertEqual(f.abschluss, .preisFehlt, s.rawValue)
            XCTAssertTrue(f.messageIsNote && !f.message.isEmpty, s.rawValue)
            f.price = 120.0.editable
            XCTAssertTrue(f.canSave, s.rawValue)
        }
        // Ohne Netz bleibt offen, ob die Seite einen Preis nennt: Die App holt ihn später selbst.
        let offline = formular(.ohneNetz)
        XCTAssertTrue(offline.canSave)
        XCTAssertFalse(offline.messageIsNote)
    }

    /// T2: Ausführung gewählt, dann den Preis geändert oder ein Foto gemacht: Die Wahl wird mitgesichert, die Prüfung fragt nicht noch einmal.
    func testChosenVariantSurvivesAnOwnPrice() async throws {
        let html = """
        <script type="application/ld+json">{"@type":"ProductGroup","name":"Handy","hasVariant":[
        {"@type":"Product","name":"128 GB","sku":"H-128","offers":{"price":"299.00","priceCurrency":"EUR"}},
        {"@type":"Product","name":"256 GB","sku":"H-256","offers":{"price":"349.00","priceCurrency":"EUR"}}]}</script>
        """
        let laden = PriceFetcher { request in (Data(html.utf8), HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!) }
        for foto in [false, true] {
            var f = Eingabe()
            f.link = "a.example/p"
            _ = f.beginne(seite)
            f.geholt(try await laden.fetch(seite))
            XCTAssertEqual(f.varianten.count, 2)
            f.waehle(try XCTUnwrap(f.varianten.first { $0.key == "H-256" }))
            XCTAssertEqual(f.price, 349.0.editable)
            f.price = 339.0.editable
            if foto {
                f.hadPhoto = true
                f.photoPrice = f.price
            }
            let w = f.wache(foto ? .photo : .link)
            XCTAssertEqual(w.marks.map(\.source), [foto ? .photo : .manual])
            XCTAssertEqual(w.links.first?.variantKey, "H-256")
            XCTAssertNil(w.lastCheck, "die App sieht gleich selbst nach")
            let gelesen = await WatchService.check(w, fetcher: laden, center: Zusteller())
            XCTAssertTrue(gelesen)
            XCTAssertEqual(w.current, 349)
            alleSagenDasselbe(w, nil, "Ausführung behalten")
        }
        // Eine andere Adresse ist eine andere Ware: Die alte Wahl gilt dort nicht.
        var f = formular(.ausfuehrungen)
        f.waehle(f.varianten[1])
        f.link = "b.example/p"
        XCTAssertEqual(f.wache(.link).links.first?.variantKey, "")
    }

    /// T3: „Kein Link gefunden.“ verschwindet, sobald sich der Link ändert, auch wenn das Formular schon steht. Andere Meldungen bleiben.
    func testMissingLinkMessageGoesWithTheNextInput() {
        for entwurf in [false, true] {
            var f = Eingabe()
            f.hasDraft = entwurf
            f.title = "Ware"
            f.price = 120.0.editable
            f.link = "unsinn"
            f.sage(T("add.link.missing"))
            f.link = "a.example/p"
            XCTAssertEqual(f.message, "")
            XCTAssertEqual(f.abschluss, .anlegen)
            XCTAssertEqual(f.wache(.photo).url, seite)
        }
        var ab = formular(.ab)
        ab.link = "a.example/p?farbe=rot"
        XCTAssertEqual(ab.message, T("add.fromPrice"), "der Hinweis zur geholten Seite bleibt")
    }

    // MARK: Runde 12

    /// Knopf und Satz im Formular gegen den Prüfstand der Wache, die daraus wird, für jeden Befund einschließlich fremder Währung.
    func testButtonPromisesWhatTheWatchKeeps() async {
        var befunde: Set<String> = []
        for s in Seite.allCases {
            for umgestellt in [false, true] where s == .fremd || !umgestellt {
                for way in AddWatchView.Way.allCases {
                    let was = "\(s.rawValue) \(way.rawValue) \(umgestellt)"
                    var f = formular(s)
                    if f.price.isEmpty {
                        // Ohne Eingabe: Kann die App prüfen, legt sie an, sonst fragt der Knopf nach Preis oder Ausführung.
                        let leer: AddWatchView.Abschluss = s == .ohneNetz ? .anlegen : s == .ausfuehrungen && way == .link ? .ausfuehrung : .preisFehlt
                        XCTAssertEqual(f.schritt(way), leer, was)
                        XCTAssertNil(f.ungeprueft, was)
                        f.price = 120.0.editable
                        f.preisGetippt()
                    }
                    if umgestellt { f.currency = "EUR" }
                    let w = f.wache(way), prueft = Pruefstand.prueftSelbst(w)
                    XCTAssertEqual(f.schritt(way), prueft ? .anlegen : .merken, was)
                    XCTAssertEqual(w.befund, f.pruefstand, was)
                    XCTAssertEqual(f.ungeprueft == nil, prueft, was)
                    XCTAssertTrue(f.canSave, was)
                    let satz: [String: String] = ["variants": T("add.unchecked.variants"), "currency": T("add.unchecked.currency", "CHF")]
                    if !prueft { XCTAssertEqual(f.ungeprueft, satz[w.befund] ?? T("add.unchecked"), was) }
                    befunde.insert(w.befund)
                    // Die nächste Prüfung mit derselben Antwort ändert nichts daran.
                    await pruefe(w, [s], Zusteller())
                    XCTAssertEqual(Pruefstand.prueftSelbst(w), prueft, was + " geprüft")
                }
            }
        }
        XCTAssertEqual(befunde, ["", "network", "variants", "from", "noPrice", "blocked", "currency"])
        // Der Link wurde wieder gelöscht: Dann gilt der Weg ohne Link.
        var ohne = formular(.keinPreis)
        ohne.link = ""
        XCTAssertEqual(ohne.schritt(.link), .linkFehlt)
        // Nennt die Seite nicht einmal einen Namen, geht es trotzdem weiter; überall steht dann der Shop.
        var namenlos = formular(.gesperrt)
        namenlos.title = ""
        namenlos.price = 120.0.editable
        XCTAssertTrue(namenlos.canSave)
        XCTAssertEqual(namenlos.wache(.link).name, "a.example")
    }

    /// Mehrere Ausführungen: erst nur die eine Frage; „Preis selbst eintragen“, ein getippter Preis, die Wahl oder ein anderer Link beenden sie.
    func testVariantQuestionStandsAlone() {
        let offen = formular(.ausfuehrungen)
        XCTAssertTrue(offen.fragtAusfuehrung(.link))
        XCTAssertFalse(offen.fragtAusfuehrung(.photo) || offen.fragtAusfuehrung(.hand), "dort bleibt das ganze Formular")
        var selbst = offen
        selbst.selbst = true
        XCTAssertEqual(selbst.schritt(.link), .preisFehlt)
        selbst.price = "99"
        selbst.preisGetippt()
        XCTAssertEqual(selbst.schritt(.link), .merken)
        selbst.price = ""
        selbst.preisGetippt()
        XCTAssertFalse(selbst.fragtAusfuehrung(.link), "beim Löschen verschwindet das Preisfeld nicht")
        XCTAssertFalse(selbst.varianten.isEmpty, "wählen geht weiterhin")
        var gewaehlt = offen
        gewaehlt.waehle(offen.varianten[1])
        XCTAssertEqual(gewaehlt.schritt(.link), .anlegen)
        XCTAssertEqual(gewaehlt.price, 99.0.editable)
        var andere = offen
        andere.link = "b.example/p"
        XCTAssertEqual(andere.schritt(.link), .holen)
        // Ein schon eingetragener Preis wird nicht versteckt.
        var mitPreis = Eingabe()
        mitPreis.link = "a.example/p"
        mitPreis.price = 120.0.editable
        _ = mitPreis.beginne(seite)
        if case .success(let found) = Seite.ausfuehrungen.antwort() { mitPreis.geholt(found) }
        XCTAssertFalse(mitPreis.fragtAusfuehrung(.link))
    }

    /// U3: Löschen und Tippen Ziffer für Ziffer lässt keinen Zwischenwert als Wunschpreis zurück; ein eigener bleibt.
    func testNoLeftoverSuggestionBecomesTheTarget() async {
        func tippe(_ f: inout Eingabe, _ werte: [String]) {
            for wert in werte {
                f.price = wert
                f.preisGetippt()
                XCTAssertEqual(f.target, f.targetEdited ? "200" : PriceParser.number(wert).map { PriceRules.suggestedTarget($0).editable } ?? "", wert)
            }
        }
        for eigener in [false, true] {
            var f = formular(.lesbar)
            if eigener { f.setzeWunsch("200") }
            tippe(&f, ["28", "2", ""])
            XCTAssertEqual(f.schritt(.link), .anlegen, "der Shop liefert den Preis")
            let w = f.wache(.link)
            XCTAssertEqual(w.targetPrice, eigener ? 200 : nil)
            await pruefe(w, [.lesbar], preis: 284, Zusteller())
            XCTAssertEqual(w.current, 284)
            XCTAssertEqual(w.targetPrice, eigener ? 200 : 255)
            tippe(&f, ["3", "34", "349"])
            XCTAssertEqual(f.wache(.link).targetPrice, eigener ? 200 : 314)
            // Auch das Leeren des Versands und ein neuer Preis vom Foto rechnen neu.
            f.gelesen(TagReading(is_offer: true, product: "Ware", brand: "", shop: "", price: 99, currency: "EUR", old_price: 0, url: "", confidence: "", note: ""))
            XCTAssertEqual(f.wache(.photo).targetPrice, eigener ? 200 : 89)
        }
        // Eigenen Wunschpreis wieder geleert: Der Vorschlag gilt.
        var f = formular(.keinPreis)
        f.setzeWunsch("7")
        f.setzeWunsch("")
        tippe(&f, ["1", "10", "100"])
        XCTAssertEqual(f.wache(.link).targetPrice, 90)
    }

    /// U1: Der Knopf führt immer zu dem Shop, dessen Preis groß dasteht, und der steht oben, auch wenn ein günstigerer seit Tagen sperrt.
    func testButtonLeadsToTheShopWithTheShownPrice() async {
        let start = Date().addingTimeInterval(60)
        for reihe in [[0, 1], [1, 0]] {
            let w = wache(2), center = Zusteller()
            w.targetPrice = 75
            func stimmt(_ was: String, line: UInt = #line) {
                XCTAssertEqual(w.shopURL, w.currentLink?.url, was, line: line)
                XCTAssertEqual(w.shopName, w.currentLink?.displayShop, was, line: line)
                XCTAssertEqual(w.rankedLinks.first?.id, w.currentLink?.id, was, line: line)
                XCTAssertEqual(w.currentLink?.price, w.current, was, line: line)
            }
            for i in 0..<2 { _ = await WatchService.apply(.success(.init(price: i == 0 ? 70 : 74, currency: "EUR")), link: w.links[i].id, to: w, center: center, now: start) }
            stimmt("beide gelesen")
            XCTAssertEqual(w.current, 70)
            for tag in 1...10 {
                let zeit = start.addingTimeInterval(Double(tag) * 86_400)
                for i in reihe {
                    let antwort: Result<PriceParser.Found, PriceFetcher.Failure> = i == 0 ? .failure(.blocked) : .success(.init(price: 74, currency: "EUR"))
                    _ = await WatchService.apply(antwort, link: w.links[i].id, to: w, center: center, now: zeit)
                }
                stimmt("Tag \(tag) \(reihe)")
                XCTAssertEqual(w.current, tag < 3 ? 70 : 74, "Tag \(tag)")
                XCTAssertEqual(PriceRules.status(w), .reached)
            }
            // Danach lange ohne Netz: Preis und Knopf bleiben beim selben Shop.
            for l in w.links { _ = await WatchService.apply(.failure(.network), link: l.id, to: w, center: center, now: start.addingTimeInterval(18 * 86_400)) }
            stimmt("ohne Netz")
            // Der günstigere Shop antwortet anders als bisher, in jeder Reihenfolge der Antworten.
            for s in Seite.allCases where s != .lesbar {
                let paar = wache(2)
                await pruefe(paar, [.lesbar, .lesbar], preis: 74, center)
                _ = await WatchService.apply(.success(.init(price: 70, currency: "EUR")), link: paar.links[0].id, to: paar, center: center)
                XCTAssertEqual(paar.shopName, "shop0.example")
                await pruefe(paar, [s, .lesbar], reihe: reihe, preis: 74, center)
                let was = "\(s.rawValue) \(reihe)", bleibt = [Seite.gesperrt, .keinPreis, .ohneNetz].contains(s)
                XCTAssertEqual(paar.current, bleibt ? 70 : 74, was)
                XCTAssertEqual(paar.shopName, bleibt ? "shop0.example" : "shop1.example", was)
                XCTAssertEqual(paar.rankedLinks.first?.displayShop, paar.shopName, was)
            }
        }
    }

    /// U2: Die Zahl am Reiter zählt dieselben Wachen wie Titel und Zeile, und ein echter Treffer steht über einer nicht lieferbaren Ware.
    func testTabCountsOnlyRealHits() {
        let weg = wache(1), da = wache(1), fern = wache(1)
        weg.links[0].inStock = false
        weg.add(price: 50, source: .web)
        da.add(price: 100, source: .web)
        XCTAssertEqual(PriceRules.treffer([weg]), 0)
        XCTAssertNotEqual(WatchListView.titel([weg]), T("hit.title"))
        for reihe in [[weg, da, fern], [fern, da, weg], [da, weg, fern]] {
            let sortiert = reihe.sorted(by: PriceRules.closestFirst)
            XCTAssertEqual(sortiert.first?.uuid, da.uuid)
            XCTAssertEqual(sortiert.last?.uuid, fern.uuid)
            XCTAssertEqual(WatchListView.titel(sortiert), T("hit.title"))
            XCTAssertEqual(PriceRules.treffer(reihe), 1)
        }
        da.archived = true
        XCTAssertEqual(PriceRules.treffer([weg, da, fern]), 0)
    }

    // MARK: Zeichnung

    /// Die Mulde auf der Seite der Wache endet vor dem Griff und fängt im Bild an, auch bei schmalem iPhone, breitem Betrag und größter Schrift.
    func testDentEndsBeforeTheHandle() {
        let now = Date(), steps = [120.0, 110, 75].enumerated().map { StairGeometry.Step(date: now.addingTimeInterval(TimeInterval($0.offset - 3) * 86_400), price: $0.element) }
        for breite in [280.0, 335, 353, 390] as [CGFloat] {
            for griff in [87.0, 103, 152] as [CGFloat] {
                let ort = StringGeometry.vorDemGriff(breite - griff), was = "\(breite) \(griff)"
                XCTAssertLessThanOrEqual(ort.hitX + StringGeometry.reach * ort.mal / 2, breite - griff - 8 + 0.001, was)
                XCTAssertGreaterThanOrEqual(ort.hitX - StringGeometry.reach * ort.mal / 2, 0, was)
                XCTAssertGreaterThanOrEqual(ort.mal, 0.6, was)
                let g = StringGeometry(steps: steps, target: 75, line: 106, hitX: ort.hitX, mal: ort.mal, start: 0, top: 26)
                XCTAssertEqual(g.stairs.first, CGPoint(x: 0, y: 26))
                XCTAssertEqual(g.dotY(fall: 1, ring: 1) - g.line, StringGeometry.depth * ort.mal - 10, accuracy: 0.001, was)
            }
        }
        XCTAssertEqual(StringGeometry.vorDemGriff(353 - 87).mal, 1, "üblicher Fall: dieselbe Mulde wie auf dem Start")
    }

    /// Fehlen 30 % oder mehr, ist die kleine Linie gestrichelt; knapp davor nicht.
    func testFarTargetsAreMarked() {
        for (preis, ziel, fern) in [(1284.5, 100.0, true), (100, 70, true), (100, 71, false), (119.95, 99, false), (284, 279, false), (70, 75, false)] {
            XCTAssertEqual(ScaleStairs.fern(preis, target: ziel), fern, "\(preis) \(ziel)")
        }
        XCTAssertFalse(ScaleStairs.fern(nil, target: 10))
    }

    /// Größte Schrift: Der Knopf der Bezahlseite steht in jeder Sprache in einer Zeile, und Betrag wie Verlängerung sind da.
    func testPaywallButtonIsShortInTheLargestType() {
        XCTAssertEqual(Bezahlseite.knopf(tage: 7, gross: false), T("pay.cta.trial", 7))
        XCTAssertEqual(Bezahlseite.knopf(tage: 7, gross: true), T("pay.cta.trial.short", 7))
        XCTAssertEqual(Bezahlseite.knopf(tage: 0, gross: true), T("pay.cta.start"))
        // Der Betrag und sein Zeitraum stehen in einer Zeile.
        let jahr = Tarif.muster(AppRecipe.config.subscriptions)[0], zeile = Bezahlseite.preiszeile(jahr, ab: Date(), gross: true).split(separator: "\n")
        XCTAssertEqual(zeile.count, 2)
        XCTAssertTrue(zeile.last?.contains(jahr.preis) == true && zeile.last?.contains(jahr.zeitraum) == true)
        XCTAssertFalse(Bezahlseite.preiszeile(jahr, ab: Date(), gross: false).contains("\n"))
        XCTAssertLessThan(Typo.width(Bezahlseite.knopf(tage: 7, gross: true), Stil.knopf.most.size, .medium), 320 - 40 - 24)
    }
}
