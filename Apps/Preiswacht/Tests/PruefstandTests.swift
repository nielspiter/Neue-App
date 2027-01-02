import XCTest
import SwiftData
import SwiftUI
import PhotoCore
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
        let offen = erwartet == .ausfuehrung ? T("list.title.choice") : T("list.title.some", 0, 1)
        let titel = w.links.isEmpty ? T("list.title.none") : gezaehlt ? T("list.title.one") : offen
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

    // MARK: Neue Gestaltung

    /// „Geprüft wird, wenn Sie die App öffnen“ steht nur da, wenn genau das stimmt.
    func testFirstPricePageOnlyWhenEveryLineIsTrue() {
        func wache(_ preis: Double? = 120, ziel: Double? = 100, link: String = "https://a.example/p") -> Watch {
            Watch(title: "Ware", shop: "a.example", urlString: link, price: preis, source: .manual, targetPrice: ziel)
        }
        XCTAssertTrue(ErsterPreis.gilt([wache()], plus: false))
        XCTAssertFalse(ErsterPreis.gilt([wache()], plus: true), "mit Plus auch im Hintergrund")
        XCTAssertFalse(ErsterPreis.gilt([], plus: false))
        XCTAssertFalse(ErsterPreis.gilt([wache(), wache()], plus: false))
        XCTAssertFalse(ErsterPreis.gilt([wache(link: "")], plus: false), "ohne Link prüft die App nichts")
        // Ohne Angabe schlägt die App selbst einen Wunschpreis vor; hier ist er ausdrücklich gelöscht.
        let ohneZiel = wache()
        ohneZiel.targetPrice = nil
        XCTAssertFalse(ErsterPreis.gilt([ohneZiel], plus: false))
        XCTAssertFalse(ErsterPreis.gilt([wache(nil)], plus: false))
        XCTAssertFalse(ErsterPreis.gilt([wache(90)], plus: false), "schon erreicht")
        let gesperrt = wache()
        gesperrt.links[0].error = "blocked"
        XCTAssertFalse(ErsterPreis.gilt([gesperrt], plus: false))
    }

    /// Die eine Frage nach dem Preis gilt nur ohne lesbaren Preis. Beim Tippen bleibt sie stehen, danach kommt das Formular und bleibt.
    func testAskingForThePriceEndsWithThePrice() {
        for s in Seite.allCases {
            let gilt = OhnePreisForm.gilt(formular(s), way: .link, tippt: false, fertig: false)
            XCTAssertEqual(gilt, [.gesperrt, .keinPreis].contains(s), s.rawValue)
        }
        var f = formular(.keinPreis)
        XCTAssertFalse(OhnePreisForm.gilt(f, way: .photo, tippt: false, fertig: false))
        f.price = 120.0.editable
        f.preisGetippt()
        XCTAssertTrue(OhnePreisForm.gilt(f, way: .link, tippt: true, fertig: false), "mitten im Tippen")
        XCTAssertFalse(OhnePreisForm.gilt(f, way: .link, tippt: false, fertig: false))
        XCTAssertEqual(f.abschluss, .merken)
        XCTAssertTrue(f.canSave)
        f.price = ""
        XCTAssertFalse(OhnePreisForm.gilt(f, way: .link, tippt: true, fertig: true), "im Formular gelöscht")
        f.price = 120.0.editable
        f.link = "b.example/q"
        XCTAssertFalse(OhnePreisForm.gilt(f, way: .link, tippt: true, fertig: false), "anderer Link")
        f.hadPhoto = true
        let neu = OhnePreisForm.neu(nach: f)
        XCTAssertTrue(neu.hadPhoto)
        XCTAssertFalse(neu.begonnen)
    }

    private func stufen(_ preise: [Double], _ jetzt: Date = Date()) -> [StairGeometry.Step] {
        var out: [StairGeometry.Step] = []
        for (i, preis) in preise.enumerated() {
            let tage = Double(preise.count - i)
            out.append(.init(date: jetzt.addingTimeInterval(-tage * 86_400), price: preis))
        }
        return out
    }

    /// Höchstens acht Stufen, immer mit dem ersten, letzten, höchsten und tiefsten Preis, der Reihe nach und mit der wahren Gesamtzahl.
    func testStepsKeepTheImportantPrices() {
        func wahl(_ preise: [Double]) -> Stufenwahl { Stufenwahl(stufen(preise)) }
        XCTAssertEqual(wahl([80]).stufen.count, 1)
        XCTAssertEqual(wahl([]).stufen.count, 0)
        XCTAssertFalse(wahl([80]).zeigtAnfang, "der einzige Preis steht neben seiner Stufe")
        XCTAssertEqual(wahl([80, 80, 80]).gesamt, 1, "gleicher Preis ist keine neue Stufe")
        XCTAssertEqual(wahl([93.9, 89.9, 86.9, 81.9, 76.9, 75]).stufen.count, 6, "sechs Preise passen alle ins Bild")
        var preise: [Double] = [90, 95, 88, 70]
        for i in 0..<16 { preise.append(i.isMultiple(of: 2) ? 85 : 84) }
        preise.append(79)
        let viele = wahl(preise)
        XCTAssertEqual(viele.gesamt, 21)
        XCTAssertEqual(viele.stufen.count, Stufenwahl.hoechstens)
        XCTAssertEqual(viele.stufen.map(\.date), viele.stufen.map(\.date).sorted())
        for preis in [90.0, 95, 70, 79] { XCTAssertTrue(viele.stufen.contains { $0.price == preis }, "\(preis)") }
        XCTAssertEqual(viele.stufen.first?.price, 90, "beschriftet ist der erste")
        XCTAssertEqual(viele.stufen.last?.price, 79, "und der heutige")
        let gross = Stufenwahl(stufen(preise), hoechstens: Stufenwahl.hoechstensGross)
        for preis in [90.0, 95, 70, 79] { XCTAssertTrue(gross.stufen.contains { $0.price == preis }, "\(preis)") }
    }

    /// 1 € ist überall gleich hoch, der Boden ist der Wunschpreis, und wer teurer wird, steigt.
    func testStepHeightsAreTrue() {
        let h = Stufenmass.hoehen([93.9, 89.9, 86.9, 81.9, 76.9], ziel: 75, platz: 348)
        XCTAssertEqual(h[0], 348, accuracy: 0.01)
        for (i, preis) in [93.9, 89.9, 86.9, 81.9, 76.9].enumerated() {
            XCTAssertEqual(h[i], 348 * CGFloat((preis - 75) / 18.9), accuracy: 0.01)
        }
        let rauf = Stufenmass.hoehen([78.9, 81.9, 89.9], ziel: 75, platz: 200)
        XCTAssertTrue(rauf[0] < rauf[1] && rauf[1] < rauf[2])
        let da = Stufenmass.hoehen([93.9, 75, 70], ziel: 75, platz: 200)
        XCTAssertEqual(da[0], 200, accuracy: 0.01)
        XCTAssertEqual(Array(da.dropFirst()), [0, 0], "erreicht liegt im Boden")
        XCTAssertEqual(Stufenmass.hoehen([70], ziel: 75, platz: 200), [0])
        XCTAssertEqual(Stufenmass.hoehen([2349, 100.01], ziel: 100, platz: 200)[1], Stufenmass.kante, "auch ein Cent bleibt zu sehen")
        XCTAssertLessThanOrEqual(Stufenmass.kante, 4, "nicht höher, als es der Maßstab hergibt")
        let ohne = Stufenmass.hoehen([90, 80, 85], ziel: nil, platz: 200)
        XCTAssertEqual(ohne[0] - ohne[2], ohne[2] - ohne[1], accuracy: 0.01)
        XCTAssertGreaterThan(ohne[1], 0)
    }

    /// Alle Stufen sind gleich breit. Der erste Preis steht nie auf einer höheren Stufe, sondern dann in der Zeile über dem Bild, und der heutige
    /// im Boden hat rechts Platz für seine Beschriftung.
    func testStepPlacesKeepLabelsClear() {
        let preise: [Double] = [93.9, 96.9, 91.4, 89.9, 92.9, 84.9, 79.4, 76.9]
        let platz: CGFloat = Stufenmass.platz(hoehe: 240, schild: 40, anteil: Stufenmass.anteil(preise, ziel: 75))
        let h: [CGFloat] = Stufenmass.hoehen(preise, ziel: 75, platz: platz)
        XCTAssertLessThanOrEqual(h[0] + 40 + Stufenmass.darueber, 240.01)
        XCTAssertLessThanOrEqual(h[1], 240.01)
        XCTAssertEqual(h[1] / h[0], 21.9 / 18.9, accuracy: 0.001, "das Verhältnis bleibt")
        let unterZeile: [CGFloat] = Stufenmass.hoehen(preise, ziel: 75, platz: Stufenmass.platz(hoehe: 240, schild: 22))
        XCTAssertLessThanOrEqual((unterZeile.max() ?? 0) + 22 + Stufenmass.darueber, 240.01, "keine Stufe reicht in die Zeile über dem Bild")
        for innen in [CGFloat(335), 353] {
            let lage = Stufenlage(hoehen: h, innen: innen, seite: 82, schild: 62).plaetze
            XCTAssertEqual(lage.count, 8)
            XCTAssertEqual(Set(lage.map(\.breite)).count, 1)
            XCTAssertTrue(Stufenlage(hoehen: h, innen: innen, seite: 82, schild: 62).verdeckt, "die zweite Stufe ist höher")
            XCTAssertEqual(lage[7].x + lage[7].breite, innen - 82 - Stufenlage.abstand, accuracy: 0.01)
            XCTAssertGreaterThan(lage[7].breite, 14)
        }
        let treffer = Stufenlage(hoehen: [100, 79, 63, 36, 10, 0], innen: 353, seite: 50, schild: 62).plaetze
        XCTAssertEqual(Set(treffer.map(\.breite)).count, 1, "auch der heutige ist so breit wie die anderen")
        XCTAssertEqual(treffer[5].x + treffer[5].breite, 353, accuracy: 0.01)
        let breit = Stufenlage(hoehen: [100, 79, 63, 36, 10, 0], innen: 353, seite: 120, schild: 62)
        XCTAssertEqual(breit.plaetze[5].x + 120, 353, accuracy: 0.01, "eine breite Beschriftung passt rechts noch ganz hinein")
        XCTAssertFalse(breit.verdeckt, "fällt der Preis, steht der erste über seiner Stufe")
        XCTAssertEqual(Stufenlage(hoehen: [100], innen: 353, seite: 82, schild: 0).plaetze.first?.breite ?? 0, 261, accuracy: 0.01)
    }

    private func linie(_ preise: [Double], tage: [Double], ziel: Double? = 75, breite: CGFloat = 240, hoehe: CGFloat = 200,
                       schild: CGSize = CGSize(width: 62, height: 40)) -> Linienlage {
        let ende = Date()
        let steps: [StairGeometry.Step] = zip(tage, preise).map { .init(date: ende.addingTimeInterval(-$0 * 86_400), price: $1) }
        return Linienlage(steps, ziel: ziel, ende: ende, breite: breite, hoehe: hoehe, schild: schild)
    }

    /// Waagrecht zählt die Zeit, senkrecht der Euro ab dem Wunschpreis; die Linie zeigt jeden Preis und endet am letzten Tag.
    func testPriceLineIsTrueToTimeAndPrice() {
        let lage = linie([95, 85, 80], tage: [40, 30, 10])
        XCTAssertEqual(lage.ecken.count, 6)
        XCTAssertEqual(lage.ecken.map { Double($0.x) }.map { ($0 * 10).rounded() / 10 }, [0, 60, 60, 180, 180, 240])
        let hoch: [CGFloat] = lage.ecken.map { 200 - $0.y }
        XCTAssertEqual(hoch[2] / hoch[0], 0.5, accuracy: 0.001, "10 € über dem Wunsch sind halb so hoch wie 20 €")
        XCTAssertEqual(hoch[5] / hoch[0], 0.25, accuracy: 0.001)
        let oben: CGFloat = lage.schildY
        XCTAssertEqual(oben, 0, accuracy: 0.01)
        XCTAssertLessThanOrEqual(oben + 40 + Stufenmass.darueber, lage.ecken[0].y + 0.01)
        let viele: [Double] = (0..<60).map { 120 - Double($0) / 2 }
        XCTAssertEqual(linie(viele, tage: (0..<60).map { Double(60 - $0) }).ecken.count, 120, "alle Preise, keine Auswahl")
    }

    /// Erreicht liegt das Ende genau auf dem Band, sonst bleibt auch bei einem Cent ein Spalt.
    func testPriceLineTouchesTheBandOnlyWhenReached() {
        XCTAssertEqual(linie([95, 75], tage: [30, 0]).ecken.last, CGPoint(x: 240, y: 200))
        XCTAssertEqual(linie([95, 70], tage: [30, 0]).ecken.last?.y ?? 0, 200, accuracy: 0.01)
        XCTAssertEqual(linie([95, 75.01], tage: [30, 2]).ecken.last?.y ?? 0, 200 - Linienlage.spalt, accuracy: 0.01)
        XCTAssertGreaterThan(Linienlage.spalt, 5, "der Endpunkt berührt das Band nicht")
    }

    /// Der erste Preis steht nie auf der Linie, eine höhere Stufe daneben wird erkannt, und nichts ragt aus dem Bild.
    func testStartPriceStaysClearOfTheLine() {
        let reihen: [([Double], [Double])] = [
            ([93.9, 96.9, 91.4, 89.9, 92.9, 84.9, 76.9], [36, 34, 31, 28, 24, 21, 2]), ([78.9, 81.9, 86.9, 89.9], [36, 28, 9, 2]),
            ([76, 120, 90], [36, 35, 1]), ([75, 99], [10, 5]), ([90, 90, 80], [3, 2, 1]),
        ]
        for (preise, tage) in reihen {
            for hoehe in [CGFloat(100), 150, 240, 360] {
                for schild in [CGSize(width: 62, height: 40), CGSize(width: 110, height: 58)] {
                    let lage = linie(preise, tage: tage, hoehe: hoehe, schild: schild)
                    // Beginnt unter der Beschriftung eine höhere Stufe, steht sie links vor der Linie.
                    let hoeher: Bool = lage.ecken.contains { $0.x < schild.width + 8 && $0.y < lage.ecken[0].y - 0.01 }
                    XCTAssertEqual(lage.verdeckt, hoeher, "\(preise) \(hoehe)")
                    XCTAssertGreaterThanOrEqual(lage.schildY, 0)
                    for ecke in lage.ecken {
                        XCTAssertGreaterThanOrEqual(ecke.y, -0.01, "\(preise) \(hoehe)")
                        XCTAssertLessThanOrEqual(ecke.y, hoehe + 0.01)
                        if ecke.x < schild.width {
                            XCTAssertGreaterThanOrEqual(ecke.y, lage.schildY + schild.height, "\(preise) \(hoehe)")
                        }
                    }
                }
            }
        }
    }

    /// Der höchste Preis steht an seiner Spitze: im Bild, nie auf der Linie und nie auf dem ersten Preis. Ist er der erste oder letzte, entfällt er.
    func testHighestPriceIsNamedOnTheLine() throws {
        let reihen: [([Double], [Double])] = [
            ([93.9, 96.9, 91.4, 89.9, 92.9, 84.9, 76.9], [36, 34, 31, 28, 24, 21, 2]), ([76, 120, 90], [36, 35, 1]),
            ([90, 92, 80], [36, 25, 2]), ([80, 99, 78], [36, 12, 2]), ([90, 91, 80], [36, 24, 2]),
        ]
        let text = CGSize(width: 58, height: 20)
        for (preise, tage) in reihen {
            for hoehe in [CGFloat(120), 200, 300] {
                for schild in [CGSize(width: 62, height: 22), .zero] {
                    let ende = Date()
                    let steps: [StairGeometry.Step] = zip(tage, preise).map { .init(date: ende.addingTimeInterval(-$0 * 86_400), price: $1) }
                    let lage = Linienlage(steps, ziel: 75, ende: ende, breite: 240, hoehe: hoehe, schild: schild, spitze: text.height)
                    let erster: CGRect? = schild.height > 0 ? CGRect(origin: CGPoint(x: 0, y: lage.schildY), size: schild) : nil
                    let ort = try XCTUnwrap(lage.spitzeOrt(preise, bild: CGSize(width: 240, height: hoehe), text: text, belegt: erster), "\(preise) \(hoehe)")
                    let flaeche = CGRect(origin: ort, size: text)
                    XCTAssertTrue(CGRect(x: 0, y: 0, width: 240, height: hoehe).contains(flaeche), "\(preise) \(hoehe)")
                    if let erster { XCTAssertFalse(erster.intersects(flaeche), "\(preise) \(hoehe)") }
                    for (platz, hoch) in zip(lage.stufen, lage.hoehen) {
                        let stufe = CGRect(x: platz.x, y: hoehe - hoch, width: platz.breite, height: hoch)
                        XCTAssertFalse(stufe.intersects(flaeche), "\(preise) \(hoehe)")
                    }
                }
            }
        }
        for preise in [[95.0, 85, 80], [78, 82, 90]] {
            let lage = linie(preise, tage: [40, 30, 10])
            XCTAssertNil(lage.spitzeOrt(preise, bild: CGSize(width: 240, height: 200), text: text, belegt: nil))
        }
    }

    /// Steigt der Preis gleich nach dem Anfang, steht der erste nicht über der Linie, sondern darunter in der Fläche: Oben bleibt nur der höchste, rechts an
    /// seiner Spitze, frei von der Linie.
    func testStartPriceLeavesThePictureWhenThePeakFollows() throws {
        let schild = CGSize(width: 62, height: 22), text = CGSize(width: 58, height: 20)
        let reihen: [([Double], [Double])] = [
            ([93.9, 96.9, 91.4, 89.9, 92.9, 84.9, 76.9], [36, 34, 31, 28, 24, 21, 2]), ([76, 120, 90], [36, 35, 1]),
        ]
        let ende = Date()
        for (preise, tage) in reihen {
            let steps: [StairGeometry.Step] = zip(tage, preise).map { .init(date: ende.addingTimeInterval(-$0 * 86_400), price: $1) }
            for hoehe in [CGFloat(200), 300] {
                let bild = CGSize(width: 240, height: hoehe)
                XCTAssertTrue(linie(preise, tage: tage, hoehe: hoehe, schild: schild).verdeckt)
                let lage = Linienlage(steps, ziel: 75, ende: ende, breite: bild.width, hoehe: hoehe, schild: .zero, spitze: text.height)
                XCTAssertFalse(lage.verdeckt)
                XCTAssertEqual(lage.ecken.first?.x, 0, "die Linie beginnt am linken Rand")
                let ort = try XCTUnwrap(lage.spitzeOrt(preise, bild: bild, text: text, belegt: nil, rechts: true), "\(preise) \(hoehe)")
                let spitze = CGRect(origin: ort, size: text)
                XCTAssertTrue(CGRect(origin: .zero, size: bild).contains(spitze))
                XCTAssertGreaterThan(spitze.minX, lage.stufen[1].x, "nicht ganz links, wo der erste Preis stünde")
                for (platz, hoch) in zip(lage.stufen, lage.hoehen) {
                    let stufe = CGRect(x: platz.x, y: hoehe - hoch, width: platz.breite, height: hoch)
                    XCTAssertFalse(stufe.intersects(spitze), "\(preise) \(hoehe)")
                }
            }
        }
        // Fällt der Preis zuerst, steht der erste wie gewohnt über dem Anfang der Linie.
        XCTAssertFalse(linie([93.9, 89.9, 76.9], tage: [36, 20, 2], schild: schild).verdeckt)
    }

    /// Der erste Preis mit seinem Tag steht unter dem Anfang der Linie nur, wenn er dort ganz in der Fläche liegt: frei von Linie und gelbem Band.
    func testStartLabelFitsUnderTheLineOrNotAtAll() throws {
        let text = CGSize(width: 126, height: 22)
        let hoch = linie([93.9, 96.9, 91.4, 89.9, 92.9, 84.9, 76.9], tage: [36, 34, 31, 28, 24, 15, 2], schild: .zero)
        let ort = try XCTUnwrap(hoch.unterDemAnfang(text, hoehe: 200))
        XCTAssertLessThanOrEqual(ort.y + text.height + 4, 200)
        for (platz, stufe) in zip(hoch.stufen, hoch.hoehen) where platz.x < ort.x + text.width {
            XCTAssertGreaterThanOrEqual(ort.y, 200 - stufe + 5.9, "nie auf der Linie")
        }
        XCTAssertNil(linie([76, 120, 90], tage: [36, 35, 1], schild: .zero).unterDemAnfang(text, hoehe: 200), "zu nah am Band")
        XCTAssertNil(linie([], tage: []).unterDemAnfang(text, hoehe: 200))
    }

    /// „heute“ steht im Band genau unter dem Endpunkt, auch ganz rechts, und nie auf dem Wunschpreis.
    func testDayStandsUnderTheEndOfTheLine() {
        for ganz in [CGFloat(375), 393, 440] {
            for breite in [CGFloat(40), 46, 90] {
                let innen: CGFloat = ganz - 2 * Bandtag.seite
                let rechts = Bandtag(wort: "heute", breite: breite, mitte: Bandtag.seite + innen - Bandtag.einzug(breite))
                XCTAssertEqual(rechts.links(ganz) + breite / 2, rechts.mitte, accuracy: 0.01, "Treffer, \(ganz) \(breite)")
                XCTAssertLessThanOrEqual(rechts.links(ganz) + breite, ganz - Bandtag.rand + 0.01)
                let mitte = Bandtag(wort: "heute", breite: breite, mitte: Bandtag.seite + innen - 94)
                XCTAssertEqual(mitte.links(ganz) + breite / 2, mitte.mitte, accuracy: 0.01)
            }
        }
        let tag = Bandtag(wort: "heute", breite: 46, mitte: 260)
        XCTAssertTrue(tag.nebenWunsch(120, ganz: 375))
        XCTAssertFalse(tag.nebenWunsch(230, ganz: 375), "große Schrift: zwei Zeilen statt übereinander")
    }

    /// Die kleine Treppe einer Zeile: je näher am Wunschpreis, desto tiefer der Punkt; auf der gelben Linie liegt er nur, wenn der Preis da ist.
    @MainActor
    func testRowStairsShowHowCloseThePriceIs() {
        let jetzt = Date()
        func ende(_ preise: [Double], _ ziel: Double) -> CGPoint {
            let steps: [StairGeometry.Step] = preise.enumerated().map { i, p in
                .init(date: jetzt.addingTimeInterval(Double(i - preise.count) * 86_400), price: p)
            }
            let ecken: [CGPoint] = Naehe.ecken(steps, ziel: ziel, now: jetzt)
            for ecke in ecken {
                XCTAssertTrue(ecke.y >= 0 && ecke.y <= Naehe.hoehe, "\(preise)")
                XCTAssertTrue(ecke.x >= 0 && ecke.x <= Naehe.breite, "\(preise)")
            }
            return ecken.last ?? .zero
        }
        let nah: CGPoint = ende([349, 284], 279), mittel: CGPoint = ende([529, 489], 449), fern: CGPoint = ende([129.95, 119.95], 99)
        XCTAssertGreaterThan(nah.y, mittel.y)
        XCTAssertGreaterThan(mittel.y, fern.y)
        let da: CGPoint = ende([90, 75], 75)
        XCTAssertGreaterThan(da.y, ende([90, 75.01], 75).y + 2, "ein Cent fehlt: Der Punkt liegt noch darüber")
        XCTAssertTrue(Naehe.ecken([], ziel: 75, now: jetzt).isEmpty)
    }

    /// Ein einziger Preis ist eine ruhige Gerade in voller Breite, mit und ohne Wunschpreis.
    func testSinglePriceIsAFlatLine() {
        for ziel in [Double?.some(75), nil] {
            for tage in [0.0, 3] {
                let lage = linie([80], tage: [tage], ziel: ziel, schild: .zero)
                XCTAssertEqual(lage.ecken.first?.x, 0)
                XCTAssertEqual(lage.ecken.last?.x, 240)
                XCTAssertEqual(Set(lage.ecken.map(\.y)).count, 1)
                XCTAssertGreaterThan(lage.ecken[0].y, 20)
                XCTAssertLessThan(lage.ecken[0].y, 199)
            }
        }
        XCTAssertTrue(linie([], tage: []).ecken.isEmpty)
    }

    /// War ein späterer Preis der höchste, steht er frei an seiner Stufe: nie auf einer anderen, nie auf einer Beschriftung.
    func testHighestPriceIsNamedAtItsStep() throws {
        XCTAssertNil(Stufenspitze.stufe([93.9, 89.9, 76.9]), "der erste ist der höchste")
        XCTAssertNil(Stufenspitze.stufe([78.9, 81.9, 89.9]), "der heutige ist der höchste")
        XCTAssertNil(Stufenspitze.stufe([80]))
        XCTAssertNil(Stufenspitze.stufe([]))
        let preise: [Double] = [93.9, 96.9, 91.4, 92.9, 84.9, 84.8, 82, 76.9]
        XCTAssertEqual(Stufenspitze.stufe(preise), 1)
        let text = CGSize(width: 90, height: 17)
        for hoehe in [CGFloat(150), 240, 290] {
            let h: [CGFloat] = Stufenmass.hoehen(preise, ziel: 75, platz: Stufenmass.platz(hoehe: hoehe, schild: 22))
            let lage = Stufenlage(hoehen: h, innen: 335, seite: 82, schild: 62)
            XCTAssertTrue(lage.verdeckt)
            let zeile = CGRect(x: 0, y: 0, width: 115, height: 22)
            let ort = try XCTUnwrap(Stufenspitze.ort(1, hoehen: h, plaetze: lage.plaetze, bild: CGSize(width: 335, height: hoehe), text: text,
                                                     belegt: [zeile]))
            XCTAssertEqual(ort.x, lage.plaetze[1].x + lage.plaetze[1].breite + 6, accuracy: 0.01, "rechts neben der Spitze")
            XCTAssertEqual(ort.y, hoehe - h[1], accuracy: 0.01)
        }
        let orte: [Stufenlage.Platz] = [0, 54, 108].map { Stufenlage.Platz(x: $0, breite: 50) }
        func ort(_ h: [CGFloat], _ breit: CGFloat, _ belegt: [CGRect] = []) -> CGPoint? {
            Stufenspitze.ort(1, hoehen: h, plaetze: orte, bild: CGSize(width: 158, height: 100), text: CGSize(width: breit, height: 17), belegt: belegt)
        }
        XCTAssertEqual(ort([40, 70, 60], 90), CGPoint(x: 34, y: 9), "über der Stufe, wenn dort Platz ist")
        XCTAssertNil(ort([95, 100, 95], 40), "kein Platz: dann lieber nichts")
        XCTAssertNil(ort([40, 100, 40], 60), "zu breit für die Seite")
        XCTAssertNil(ort([40, 70, 60], 90, [CGRect(x: 0, y: 0, width: 60, height: 20)]), "nie auf einer anderen Beschriftung")
    }

    /// Der Knopf nennt den Preis nur mit dem Laden, zu dem er führt.
    func testShopButtonWithPrice() {
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 75, source: .web, targetPrice: 80)
        XCTAssertEqual(w.shopButtonMitPreis, T("hit.shopPrice", 75.0.money("EUR"), w.shopName))
        XCTAssertNil(Watch(title: "Ware", shop: "", price: 5, source: .manual).shopButtonMitPreis)
    }

    /// Über der ersten Stufe ist Platz für ihre Beschriftung, und die neben der letzten ragt weder oben noch in den gelben Boden hinaus.
    func testStepLabelsStayInThePicture() {
        for (schild, block) in [(CGFloat(0), CGFloat(60)), (40, 60), (58, 86)] {
            let hoehe: CGFloat = Stufenmass.mindestens(schild: schild, block: block)
            let platz: CGFloat = Stufenmass.platz(hoehe: hoehe, schild: schild)
            XCTAssertGreaterThanOrEqual(platz, 50)
            XCTAssertLessThanOrEqual(platz + schild, hoehe)
            for stufe in stride(from: CGFloat(0), through: platz, by: 1) {
                let y: CGFloat = Stufenmass.daneben(stufe: stufe, hoehe: hoehe, block: block)
                XCTAssertGreaterThanOrEqual(y, 0, "\(schild) \(stufe)")
                XCTAssertLessThan(y + block, hoehe, "\(schild) \(stufe)")
            }
        }
    }

    /// Alle Stufen zusammen füllen mit ihren Lücken genau die Breite.
    func testStepsFillTheWidth() {
        for zahl in 1...Stufenwahl.hoechstens {
            let s: CGFloat = Stufenwahl.spalte(zahl, breite: 220)
            XCTAssertEqual(CGFloat(zahl) * s + CGFloat(zahl - 1) * Stufenwahl.luft, 220, accuracy: 0.01)
            XCTAssertGreaterThan(s, 10)
        }
    }

    /// Auf kleinen iPhones stehen nur ganze Zeilen unter dem Bild, der Rest hinter „Alle Preise“.
    func testSmallPhonesShowOnlyWholeRows() {
        func zahl(_ frei: CGFloat, _ zeilen: [CGFloat]) -> Int { Stufenmass.zeilenzahl(frei: frei, zeilen: zeilen, schluss: 47, hoechstens: 2) }
        XCTAssertEqual(zahl(400, [60, 60, 60]), 2)
        XCTAssertEqual(zahl(167, [60, 60]), 2)
        XCTAssertEqual(zahl(166, [60, 60]), 1)
        XCTAssertEqual(zahl(20, [60, 60]), 1, "eine bleibt immer")
        XCTAssertEqual(zahl(400, []), 0)
    }

    /// iPhone SE: Der letzte fehlende Preis nimmt den Platz der Schlusszeile ein, nie den des Bilds. Fehlen mehr, bleibt „Alle Preise“.
    func testLastRowReplacesTheClosingLine() {
        XCTAssertEqual(Stufenmass.mitLetzter(2, zeilen: [59, 60, 60], frei: 62), 3)
        XCTAssertEqual(Stufenmass.mitLetzter(2, zeilen: [59, 60, 80], frei: 62), 2, "zu hoch: lieber „Alle Preise“ als ein kleineres Bild")
        XCTAssertEqual(Stufenmass.mitLetzter(2, zeilen: [59, 60, 60, 60], frei: 62), 2)
        XCTAssertEqual(Stufenmass.mitLetzter(2, zeilen: [59, 60], frei: 62), 2)
        XCTAssertEqual(Stufenmass.mitLetzter(0, zeilen: [], frei: 62), 0)
        // Vorher zwei Zeilen und die Schlusszeile (47), jetzt drei Zeilen, 2 pt Luft und 17 pt weniger Abstand.
        func bild(_ fest: CGFloat, _ zeilen: [CGFloat]) -> CGFloat {
            Stufenmass.bild(sichtbar: 560, fest: fest, zeilen: zeilen, mindestens: 110, hoechstens: 360)
        }
        XCTAssertGreaterThanOrEqual(bild(220 - 17, [59, 60, 60, 2]), bild(220, [59, 60, 47]))
    }

    /// Die kurze Zeile unter dem Bild sagt, was der Preis enthält und von wann er ist.
    func testHitLineIsAPlainSentence() {
        let jetzt = Date()
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 70, source: .web, targetPrice: 80, now: jetzt)
        w.links = [ShopLink(urlString: "https://a.example/p", shop: "a.example", price: 70, readAt: jetzt, checkedAt: jetzt)]
        let stand = Pruefstand(wann: "Prüft beim Öffnen", zuletzt: "zuletzt 9:41")
        let zeit: String = jetzt.stempel(jetzt).replacingOccurrences(of: " ", with: "\u{00A0}")
        XCTAssertEqual(BodenZeile.kurz(w, stand, now: jetzt), T("hit.checked", zeit))
        let laeuft = Pruefstand(wann: "Wird geprüft …")
        XCTAssertEqual(BodenZeile.kurz(w, laeuft, now: jetzt), "Wird geprüft …")
        w.links[0].error = "network"
        XCTAssertEqual(BodenZeile.kurz(w, stand, now: jetzt), BodenZeile.text(stand, mitVersand: false), "gescheitert bleibt gesagt")
    }

    /// Unter dem Bild stehen nur ganze Zeilen, und das Bild wird nie zu niedrig.
    func testPictureLeavesOnlyWholeRows() {
        func bild(_ sichtbar: CGFloat, _ zeilen: [CGFloat]) -> CGFloat {
            Stufenmass.bild(sichtbar: sichtbar, fest: 200, zeilen: zeilen, mindestens: 110, hoechstens: 360)
        }
        XCTAssertEqual(bild(600, [60, 60, 60, 30]), 190)
        XCTAssertEqual(bild(500, [60, 60, 60, 30]), 120, "die letzte beginnt erst unter dem Rand")
        XCTAssertEqual(bild(900, []), 360)
        XCTAssertEqual(bild(250, [60]), 110)
    }

    /// Satz, Zeile und Tag der neuen Wache sagen in jedem Zustand nur, was stimmt.
    func testNewWatchPageSaysWhatIsTrue() {
        let jetzt = Date(), gestern = jetzt.addingTimeInterval(-86_400 * 2)
        func wache(_ preis: Double? = 120, ziel: Double? = 100) -> Watch {
            let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: preis, source: .web, targetPrice: ziel, now: gestern)
            w.targetPrice = ziel
            return w
        }
        let w = wache()
        XCTAssertEqual(Kopfsatz.text(w), T("list.head.left", 20.0.money("EUR")))
        XCTAssertFalse(Preisstand.istHeute(w, now: jetzt), "vorgestern gelesen")
        XCTAssertEqual(Wachzeile.inhalt(w, now: jetzt).unten, T("row.last", 120.0.money("EUR")))
        w.links[0].readAt = jetzt
        XCTAssertTrue(Preisstand.istHeute(w, now: jetzt), "heute mit demselben Preis bestätigt")
        XCTAssertEqual(Preisstand.wort(w, now: jetzt), T("stair.today"))
        XCTAssertEqual(Wachzeile.inhalt(w, now: jetzt).unten, T("row.today", 120.0.money("EUR")))
        XCTAssertEqual(Wachzeile.inhalt(w, now: jetzt).rechts, T("row.left", 20.0.money("EUR")))
        w.links[0].inStock = false
        XCTAssertEqual(Kopfsatz.text(w), T("status.soldOut"))
        XCTAssertTrue(Wachzeile.inhalt(w, now: jetzt).warnt)
        w.links[0].inStock = true
        w.links[0].error = "blocked"
        XCTAssertEqual(Kopfsatz.text(w), T("row.blocked"))
        XCTAssertTrue(Kopfsatz.nenntGrund(w))
        XCTAssertEqual(Kopfsatz.text(wache(90)), T("hit.titlePrice", 90.0.money("EUR")))
        XCTAssertTrue(Wachzeile.inhalt(wache(90), now: jetzt).da)
        XCTAssertEqual(Kopfsatz.text(wache(ziel: nil)), T("target.none"))
        XCTAssertEqual(Kopfsatz.text(wache(nil)), T("price.none"))
        let stand = Pruefstand(wann: "Prüft beim Öffnen", zuletzt: "zuletzt 9:41")
        XCTAssertEqual(BodenZeile.text(stand, mitVersand: false), "Prüft beim Öffnen, zuletzt\u{00A0}9:41")
        XCTAssertEqual(BodenZeile.text(stand, mitVersand: true), T("stair.withShipping") + " · prüft beim Öffnen, zuletzt\u{00A0}9:41")
    }

    /// Ein Name wird kleiner gesetzt, bevor er mitten im Wort bricht.
    func testLongWordsShrinkInsteadOfBreaking() {
        let name = "Kopfhörer mit Geräuschunterdrückung"
        XCTAssertEqual(GanzerName.groesse(name, voll: 17, platz: 340), 17)
        let klein = GanzerName.groesse(name, voll: 31, platz: 300)
        XCTAssertLessThan(klein, 31)
        XCTAssertLessThanOrEqual(GanzerName.wort(name, klein), 300.5)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false))
        XCTAssertTrue(Prefs.erased.contains(LookVariant.storageKey))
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

    // MARK: Runde 13

    /// Das Blatt „Wunschpreis“: jeder Zwischenstand beim Tippen hat einen wahren Satz und einen Knopf, der genau das tut, was er sagt.
    func testTargetSheetTellsTheTruthWhileTyping() {
        func blatt(_ text: String, bisher: Double? = 75, vorschlag: Double? = nil) -> Wunsch { Wunsch(text, heute: 76.9, bisher: bisher, vorschlag: vorschlag) }
        func satz(_ w: Wunsch) -> String? { w.satz("EUR") }
        // Darunter: rechnet mit, wie der Satz auf der Seite.
        XCTAssertEqual(satz(blatt("75")), GapLine.sentence(gap: 76.9 - 75, target: 75, currency: "EUR"))
        XCTAssertEqual(satz(blatt("7")), GapLine.sentence(gap: 76.9 - 7, target: 7, currency: "EUR"))
        // Gleich und darüber: Das Ziel ist schon erreicht, sichern geht trotzdem.
        for gleich in ["76,90", "76.9"] {
            XCTAssertEqual(blatt(gleich).stand, .gleich, gleich)
            XCTAssertEqual(satz(blatt(gleich)), T("target.same"))
        }
        guard case .darunter(let mehr) = blatt("80").stand else { return XCTFail("80 liegt über dem Preis") }
        XCTAssertEqual(mehr, 3.1, accuracy: 0.001)
        for text in ["75", "76,90", "80"] {
            XCTAssertTrue(blatt(text).gueltig, text)
            XCTAssertEqual(blatt(text).knopf, T("action.save"), text)
            XCTAssertEqual(blatt(text).ziel, PriceParser.number(text), text)
        }
        // Leer: Der Wunschpreis fällt weg, und der Knopf heißt so. Gab es keinen, gibt es nichts zu tun.
        XCTAssertEqual(satz(blatt("")), T("target.clear"))
        XCTAssertEqual(blatt(" ").knopf, T("target.remove"))
        XCTAssertTrue(blatt("").gueltig && blatt("").ziel == nil)
        XCTAssertFalse(blatt("", bisher: nil).gueltig)
        XCTAssertEqual(satz(blatt("", bisher: nil)), T("target.none"))
        // Beim Anlegen gilt leer der Vorschlag.
        XCTAssertEqual(satz(blatt("", vorschlag: 69)), T("target.suggest", 69.0.money("EUR")))
        XCTAssertEqual(blatt("", vorschlag: 69).knopf, T("target.suggest.take"))
        XCTAssertNil(blatt("", vorschlag: 69).ziel)
        // Null, Unlesbares und zu Großes lassen sich nicht sichern.
        for null in ["0", "0,", "0,00", "0,001"] {
            XCTAssertEqual(blatt(null).stand, .null, null)
            XCTAssertFalse(blatt(null).gueltig, null)
        }
        for unlesbar in [",", "abc", "99999999"] {
            XCTAssertEqual(blatt(unlesbar).stand, .unlesbar, unlesbar)
            XCTAssertFalse(blatt(unlesbar).gueltig, unlesbar)
        }
        // Ohne Preis zum Vergleichen steht nichts Falsches da.
        let ohne = Wunsch("75", heute: nil, bisher: nil)
        XCTAssertTrue(ohne.gueltig)
        XCTAssertNil(satz(ohne))
    }

    /// Was das Blatt sichert, steht danach so in der Wache, und der Satz auf der Seite sagt dasselbe.
    func testTargetSheetAndPageAgree() {
        for text in ["75", "76,90", "80", "0,5"] {
            let w = wache(1)
            w.add(price: 72, source: .web)
            w.shipping = 4.9
            let blatt = Wunsch(text, heute: w.currentTotal, bisher: w.targetPrice)
            w.targetPrice = blatt.ziel
            var erreicht = blatt.stand == .gleich
            if case .darunter = blatt.stand { erreicht = true }
            XCTAssertEqual(PriceRules.status(w) == .reached, erreicht, text)
        }
        // Beim Anlegen: eigener Betrag bleibt, leer gilt der Vorschlag.
        var f = formular(.lesbar)
        f.setzeWunsch(Wunsch("90", heute: 110, bisher: 99, vorschlag: 99).ziel.map(\.editable) ?? "")
        XCTAssertEqual(f.wache(.link).targetPrice, 90)
        f.setzeWunsch(Wunsch("", heute: 110, bisher: 90, vorschlag: 99).ziel.map(\.editable) ?? "")
        XCTAssertEqual(f.wache(.link).targetPrice, 99)
    }

    /// V1: Ohne Produktnamen heißt die Wache wie der Shop, auch wenn dessen Link wieder wegfällt; umbenennen geht, namenlos nie.
    func testWatchAlwaysHasAName() {
        var f = Eingabe()
        f.link = "www.a.example/p"
        f.price = 120.0.editable
        XCTAssertTrue(f.canSave)
        let w = f.wache(.hand)
        XCTAssertEqual(w.shop, "a.example")
        w.removeLink(w.links[0].id)
        XCTAssertNil(w.url)
        XCTAssertEqual(w.name, "a.example")
        // Schon gespeicherte Wachen ohne beides.
        let alt = Watch(title: "", shop: "", urlString: "https://b.example/p", price: 120, source: .manual)
        alt.removeLink(alt.links[0].id)
        XCTAssertEqual(alt.name, "b.example")
        alt.benenne("  Handy ")
        XCTAssertEqual(alt.name, "Handy")
        alt.benenne(" ")
        XCTAssertEqual(alt.name, "b.example", "leer: wieder der Shop")
        let laden = Watch(title: "Schuhe", shop: "", price: 50, source: .manual)
        XCTAssertFalse(laden.kannHeissen(" "))
        laden.benenne(" ")
        XCTAssertEqual(laden.name, "Schuhe")
        // Ein eigener Laden bleibt.
        f.shop = "Laden um die Ecke"
        XCTAssertEqual(f.wache(.hand).shop, "Laden um die Ecke")
    }

    /// V2: Lässt sich ein Link nicht hinzufügen, gibt es immer einen Grund, und zwar den richtigen.
    func testRejectedLinkIsExplained() {
        let w = wache(1)
        for text in ["", "kein link"] { XCTAssertEqual(w.nimmLink(text), T("add.link.missing"), text) }
        XCTAssertEqual(w.nimmLink("shop0.example/p"), T("shops.known"))
        XCTAssertEqual(w.links.count, 1)
        XCTAssertNil(w.nimmLink("shop1.example/p"))
        XCTAssertEqual(w.links.count, 2)
        let kauf = Watch.purchase(title: "Schuhe", shop: "", link: "", paid: 100, currency: "EUR", date: Date(), days: 14)
        XCTAssertEqual(kauf.nimmLink("Schuhe rot"), T("add.link.missing"))
        XCTAssertNil(kauf.nimmLink("a.example/p"))
    }

    /// V3: Ein Kauf nennt den Grund, warum die App nichts findet, für jede Antwort des Shops, bis die Frist um ist.
    func testPurchaseSaysWhyItIsNotChecked() async {
        for s in Seite.allCases {
            let w = Watch.purchase(title: "Schuhe", shop: "", link: "a.example/p", paid: 100, currency: "EUR", date: Date().addingTimeInterval(-86_400), days: 14)
            XCTAssertNil(Claim.stoerung(w, now: Date()), "noch nicht geprüft")
            await pruefe(w, [s], preis: 100, Zusteller())
            XCTAssertEqual(Claim.stoerung(w, now: Date()), soll([s]), s.rawValue)
            XCTAssertNil(Claim.stoerung(w, now: Date().addingTimeInterval(20 * 86_400)), "Frist vorbei")
        }
        let ohne = Watch.purchase(title: "Schuhe", shop: "Laden", link: "", paid: 100, currency: "EUR", date: Date(), days: 14)
        XCTAssertNil(Claim.stoerung(ohne, now: Date()), "danach fragt der Knopf")
        XCTAssertTrue(Claim.brauchtLink(ohne, now: Date()))
    }

    /// V3: „Prüft beim Öffnen“ steht über den Käufen nur, solange die App wenigstens bei einem nicht auf die Wahl der Ausführung wartet.
    func testNoCheckIsPromisedBeforeTheVariantIsChosen() async {
        func kauf(_ s: Seite?) async -> Watch {
            let w = Watch.purchase(title: "Schuhe", shop: "", link: s == nil ? "" : "a.example/p", paid: 100, currency: "EUR", date: Date(), days: 14)
            if let s { await pruefe(w, [s], preis: 100, Zusteller()) }
            return w
        }
        let wahl = await kauf(.ausfuehrungen), ohneLink = await kauf(nil)
        XCTAssertTrue(Pruefstand.wartetAufWahl([wahl]))
        XCTAssertTrue(Pruefstand.wartetAufWahl([wahl, ohneLink]))
        XCTAssertFalse(Pruefstand.wartetAufWahl([ohneLink]), "dann steht „Ohne Link nicht geprüft“ da")
        XCTAssertFalse(Pruefstand.wartetAufWahl([]))
        for s in Seite.allCases where s != .ausfuehrungen {
            let anderer = await kauf(s)
            XCTAssertFalse(Pruefstand.wartetAufWahl([anderer]), s.rawValue)
            XCTAssertFalse(Pruefstand.wartetAufWahl([wahl, anderer]), s.rawValue)
        }
        wahl.waehle("R", for: wahl.links[0].id)
        XCTAssertFalse(Pruefstand.wartetAufWahl([wahl]), "gewählt: Ab jetzt prüft die App")
    }

    /// V5: Ein Bild, das sich nicht laden lässt, hinterlässt eine Meldung und sonst alles, wie es war.
    func testUnreadablePictureIsReported() {
        for hatFormular in [false, true] {
            var f = hatFormular ? formular(.lesbar) : Eingabe()
            let vorher = f
            XCTAssertNil(f.bild(nil))
            XCTAssertEqual(f.message, T("add.failed"))
            XCTAssertTrue(f.zeigtMeldung && !f.messageIsNote && !f.hinweisErledigt)
            f.sage(vorher.message, hinweis: vorher.messageIsNote)
            XCTAssertEqual(f, vorher)
            XCTAssertEqual(f.bild(Data([1])), Data([1]))
            XCTAssertEqual(f, vorher)
        }
    }

    /// Eine gewählte Ausführung lässt sich noch ändern: Preis, Versand und Name kommen dann von der neuen, Eigenes bleibt.
    func testChosenVariantCanBeChanged() {
        var f = formular(.ausfuehrungen)
        XCTAssertNil(f.gewaehlt)
        f.angebot[0].shipping = 5
        f.waehle(f.angebot[0])
        XCTAssertEqual(f.gewaehlt?.key, "R")
        XCTAssertEqual(f.price, 79.0.editable)
        XCTAssertEqual(f.shipping, 5.0.editable)
        XCTAssertEqual(f.title, "Rot")
        f.waehle(f.angebot[1])
        XCTAssertEqual(f.gewaehlt?.key, "B")
        XCTAssertEqual(f.price, 99.0.editable)
        XCTAssertEqual(f.shipping, "")
        XCTAssertEqual(f.title, "Blau")
        XCTAssertEqual(f.wache(.link).links.first?.variantKey, "B")
        f.title = "Geschenk"
        f.shipping = 3.0.editable
        f.setzeWunsch("60")
        f.waehle(f.angebot[0])
        XCTAssertEqual(f.shipping, 3.0.editable)
        XCTAssertEqual(f.title, "Geschenk")
        XCTAssertEqual(f.target, "60")
        // Eine andere Adresse ist eine andere Ware.
        f.link = "b.example/p"
        XCTAssertNil(f.gewaehlt)
        _ = f.beginne(URL(string: "https://b.example/p")!)
        XCTAssertTrue(f.angebot.isEmpty)
    }

    /// „Bitte selbst eintragen“ verschwindet, sobald der Preis dasteht, und kommt wieder, wenn er gelöscht wird. Andere Meldungen bleiben.
    func testDoneRequestDisappears() {
        for s in [Seite.keinPreis, .gesperrt, .ab] {
            var f = formular(s)
            XCTAssertFalse(f.hinweisErledigt, s.rawValue)
            f.price = 284.0.editable
            XCTAssertTrue(f.hinweisErledigt, s.rawValue)
            XCTAssertNotNil(f.ungeprueft, "der Grund steht weiter da")
            f.price = ""
            XCTAssertFalse(f.hinweisErledigt, s.rawValue)
        }
        var offline = formular(.ohneNetz)
        offline.price = 284.0.editable
        XCTAssertFalse(offline.hinweisErledigt)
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

    // MARK: Runde 14

    /// W1: Solange keine Ausführung gewählt ist, verspricht die Zeile nirgends eine Prüfung, weder „beim Öffnen“ noch „im Hintergrund“.
    func testNoCheckLineWithoutAVariant() async {
        let w = wache(1)
        await pruefe(w, [.ausfuehrungen], Zusteller())
        for plus in [false, true] {
            for hintergrund in [false, true] {
                let zeile = Pruefstand.zeile([w], plus: plus, hintergrund: hintergrund, laeuft: false, now: Date())
                XCTAssertEqual(zeile, Pruefstand(wann: T("check.noVariant")))
                let laeuft = Pruefstand.zeile([w], plus: plus, hintergrund: hintergrund, laeuft: true, now: Date())
                XCTAssertEqual(laeuft.wann, T("detail.checking"))
            }
        }
        // Eine andere wird geprüft, oder die Ausführung ist gewählt: wieder wie immer.
        let gut = wache(1)
        await pruefe(gut, [.lesbar], Zusteller())
        XCTAssertEqual(Pruefstand.zeile([w, gut], plus: false, hintergrund: true, laeuft: false, now: Date()).wann, T("check.open"))
        w.waehle("R", for: w.links[0].id)
        XCTAssertEqual(Pruefstand.zeile([w], plus: false, hintergrund: true, laeuft: false, now: Date()).wann, T("check.open"))
    }

    /// W2: Wer den Vorschlag unverändert sichert, hat keinen eigenen Wunschpreis: Eine andere Ausführung bekommt ihren eigenen Vorschlag.
    func testSavedSuggestionFollowsTheVariant() {
        func form() -> Eingabe {
            var f = Eingabe()
            f.link = "a.example/p"
            _ = f.beginne(seite)
            let gross = PriceParser.Variant(key: "G", name: "256 GB", price: 349, currency: "EUR")
            let klein = PriceParser.Variant(key: "K", name: "128 GB", price: 289, currency: "EUR")
            f.geholt(.init(price: 289, currency: "EUR", variants: [gross, klein]))
            f.waehle(gross)
            return f
        }
        var f = form()
        let vorschlag = PriceRules.suggestedTarget(349)
        f.sichereWunsch(vorschlag)
        XCTAssertFalse(f.targetEdited)
        XCTAssertEqual(f.target, vorschlag.editable)
        f.waehle(f.angebot[1])
        XCTAssertEqual(f.target, PriceRules.suggestedTarget(289).editable)
        XCTAssertLessThan(f.wache(.link).targetPrice ?? .infinity, 289, "nicht sofort erreicht")
        // Ein eigener Betrag bleibt, auch knapp daneben; geleert gilt wieder der Vorschlag.
        for eigen in [250, vorschlag - 1] {
            f = form()
            f.sichereWunsch(eigen)
            XCTAssertTrue(f.targetEdited)
            f.waehle(f.angebot[1])
            XCTAssertEqual(f.target, eigen.editable)
            f.sichereWunsch(nil)
            XCTAssertFalse(f.targetEdited)
            XCTAssertEqual(f.target, PriceRules.suggestedTarget(289).editable)
        }
        // Ohne Preis gibt es keinen Vorschlag, der eigene Betrag gilt trotzdem.
        var leer = Eingabe()
        leer.sichereWunsch(40)
        XCTAssertEqual(leer.target, 40.0.editable)
    }

    /// W3: Rechnet der Shop anders, sagt es jeder Kauf, ob oben als Karte oder darunter als Zeile. Beide nehmen denselben Satz.
    func testEveryPurchaseNamesTheForeignCurrency() async {
        for s in Seite.allCases {
            let w = Watch.purchase(title: "Schuhe", shop: "", link: "a.example/p", paid: 100, currency: "EUR", date: Date(), days: 14)
            await pruefe(w, [s], preis: 100, Zusteller())
            let satz = T("status.currency", "CHF")
            XCTAssertEqual(Claim.waehrung(w, now: Date()), s == .fremd ? satz : nil, s.rawValue)
            XCTAssertEqual(Claim.spoken(w, now: Date()).contains(satz), s == .fremd, s.rawValue)
        }
    }

    /// W4: Ohne Auswertungsdienst wird aus einem eigenen Foto nie das Beispiel, und es zählt nicht als Gratis-Foto.
    func testPhotoWithoutServiceIsNeverAnExample() async {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoResult)
        XCTAssertTrue(core.analysis.isDemo, "im Test ist keine Adresse eingebaut")
        let vorher = core.gate.freeScansUsed
        do {
            let r = try await Auslesen.lies(Data([1]), core)
            XCTFail("Beispiel als Ergebnis: \(r)")
        } catch {
            XCTAssertEqual((error as? LocalizedError)?.errorDescription, T("add.demo"))
        }
        XCTAssertEqual(core.gate.freeScansUsed, vorher)
    }

    /// W5: Ein unlesbarer Versand nennt den Grund und ändert nichts; 0 heißt frei, leer löscht.
    func testUnreadableShippingIsExplained() {
        let w = wache(1)
        w.shipping = 4.9
        w.shippingFromShop = true
        for text in ["abc", ",", "."] {
            XCTAssertEqual(w.nimmVersand(text), T("target.unreadable"), text)
            XCTAssertEqual(w.shipping, 4.9, text)
            XCTAssertTrue(w.shippingFromShop, text)
        }
        XCTAssertNil(w.nimmVersand("3,50"))
        XCTAssertEqual(w.shipping, 3.5)
        XCTAssertFalse(w.shippingFromShop)
        XCTAssertNil(w.nimmVersand("0"))
        XCTAssertEqual(w.shipping, 0)
        XCTAssertNil(w.nimmVersand(" "))
        XCTAssertNil(w.shipping)
    }

    /// E1: Die Beschriftung im großen Bild berührt keine Stufe und die gelbe Linie nicht und bleibt im Bild, egal wie der Preis lief.
    func testStairLabelsNeverTouchTheStairs() {
        let now = Date()
        let verlaeufe: [[Double]] = [[93.9, 89.9, 86.9, 81.9, 76.9], [78.9, 81.9, 89.9, 86.9, 83.9], [80], [75.5], [120, 76, 76.5], [76, 120], [76, 140, 76],
                                     [15990, 15244.9, 13619.5]]
        for preise in verlaeufe {
            let ziel: Double = preise[0] > 1000 ? 12499 : 75
            var steps: [StairGeometry.Step] = []
            for (i, preis) in preise.enumerated() {
                let tage = Double(preise.count - i) * 4
                steps.append(.init(date: now.addingTimeInterval(-tage * 86_400), price: preis))
            }
            for (breite, hoehe, zeile, anfang, wunsch) in [(347, 190, 18, 120, 95), (329, 120, 18, 120, 95), (347, 134, 28, 200, 160)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
                let lage = TreppenLage(steps, target: ziel, size: CGSize(width: breite, height: hoehe), now: now, zeile: zeile, anfangBreit: anfang, zielBreit: wunsch)
                let was = "\(preise) \(breite)x\(hoehe)"
                guard let linie = lage.linie, let zielY = lage.ziel else { return XCTFail(was) }
                let oben = CGRect(x: 0, y: lage.anfang, width: anfang, height: zeile), unten = CGRect(x: 0, y: zielY, width: wunsch, height: zeile)
                for r in [oben, unten] {
                    XCTAssertGreaterThanOrEqual(r.minY, 0, was)
                    XCTAssertLessThanOrEqual(r.maxY, hoehe, was)
                    XCTAssertTrue(r.maxY + 3 <= linie || r.minY - 3 >= linie, was)
                    for (a, b) in zip(lage.ecken, lage.ecken.dropFirst()) {
                        let strich = CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y)).insetBy(dx: -2, dy: -2)
                        XCTAssertFalse(strich.intersects(r), was)
                    }
                }
                XCTAssertFalse(oben.intersects(unten), was)
            }
        }
        // Üblicher Fall: Der Wunschpreis steht über der Linie.
        let ueblich = TreppenLage([.init(date: now.addingTimeInterval(-86_400), price: 93.9), .init(date: now, price: 76.9)], target: 75,
                                  size: CGSize(width: 347, height: 190), now: now, zeile: 18, anfangBreit: 120, zielBreit: 95)
        XCTAssertLessThan(ueblich.ziel ?? .infinity, ueblich.linie ?? 0)
        XCTAssertEqual(ueblich.linie, 188)
    }

    /// E1: Beschriftet wird mit dem ersten Preis samt Versand, seinem Tag und dem Wunschpreis.
    func testStairLabelsNameStartAndTarget() {
        let tag = Date().addingTimeInterval(-36 * 86_400)
        let w = Watch(title: "Leuchte", shop: "x", price: 89, source: .manual, targetPrice: 75, shipping: 4.9, now: tag)
        w.add(price: 72, source: .web)
        XCTAssertEqual(w.anfangText, 93.9.money("EUR") + " · " + tag.tag)
        XCTAssertEqual(w.zielText, T("empty.yours") + " " + 75.0.money("EUR"))
        w.targetPrice = nil
        XCTAssertNil(w.zielText)
    }

    /// E4: Hat sich der Preis seit dem Kauf nicht bewegt oder kennt ihn die App nicht, zeigt das Bild nur die Frist. Sonst die Treppe.
    func testUnchangedPurchaseShowsOnlyTheDeadline() async {
        func kauf() -> Watch {
            Watch.purchase(title: "Schuhe", shop: "", link: "a.example/p", paid: 100, currency: "EUR", date: Date().addingTimeInterval(-86_400), days: 14)
        }
        for s in Seite.allCases {
            let w = kauf()
            XCTAssertTrue(Claim.nurFrist(w), "noch nicht geprüft")
            await pruefe(w, [s], preis: 100, Zusteller())
            XCTAssertTrue(Claim.nurFrist(w), s.rawValue)
        }
        for preis in [90.0, 110] {
            let w = kauf()
            await pruefe(w, [.lesbar], preis: preis, Zusteller())
            XCTAssertFalse(Claim.nurFrist(w), "\(preis)")
            // Zurück auf dem alten Preis: Es gab Bewegung, also bleibt die Treppe.
            w.add(price: 100, source: .web, at: Date().addingTimeInterval(60))
            XCTAssertFalse(Claim.nurFrist(w), "\(preis), wieder 100")
        }
        // Die Leiste liegt oben im niedrigen Bild, darunter ist Platz für die zwei Zeilen mit den Tagen.
        let m = BoughtLayout(width: 353, height: BoughtLayout.nurFrist, share: 0.9, expired: true)
        XCTAssertEqual(m.axis, 10)
        XCTAssertEqual(m.axisEnd, 346)
    }

    /// Runde 15, X1: Wechselt der Shop und mit ihm der Versand, bleiben alte Messungen, wie sie waren.
    func testEveryPriceKeepsItsShipping() async {
        let tag = Date().addingTimeInterval(-36 * 86_400)
        let w = Watch(title: "Leuchte", shop: "a.example", urlString: "https://a.example/p", price: 89, source: .web, targetPrice: 60, shipping: 4.9, now: tag)
        w.shippingFromShop = true
        w.addLink("https://b.example/p")
        let a = w.links[0].id, b = w.links[1].id, center = Zusteller()
        func lies(_ preis: Double, _ versand: Double?, _ link: UUID) async {
            _ = await WatchService.apply(.success(.init(price: preis, currency: "EUR", shipping: versand)), link: link, to: w, center: center)
        }
        func gezeigt() -> [String] { w.steps.map { $0.price.money("EUR") } }
        let start = 93.9.money("EUR") + " · " + tag.tag
        XCTAssertEqual(w.anfangText, start)
        await lies(89, 4.9, a)
        XCTAssertEqual(gezeigt(), [93.9].map { $0.money("EUR") }, "gleicher Preis, gleicher Versand: keine Stufe")
        await lies(80, nil, b)
        XCTAssertEqual(w.anfangText, start, "der Shop ohne Versand ändert den Anfang nicht")
        XCTAssertEqual(gezeigt(), [93.9, 80].map { $0.money("EUR") })
        XCTAssertEqual(w.wenigerAlsAmAnfang, T("hit.less", 13.9.money("EUR"), tag.tag))
        XCTAssertEqual(w.stats?.lowest ?? 0, 80, accuracy: 0.001)
        // Zurück zum ersten Shop: Die Messung ohne Versand bleibt ohne.
        await lies(72, 4.9, a)
        XCTAssertEqual(gezeigt(), [93.9, 80, 76.9].map { $0.money("EUR") })
        // Nur der Versand fällt weg: eine echte Stufe, und die große Zahl ist immer die letzte.
        await lies(72, 0, a)
        XCTAssertEqual(gezeigt(), [93.9, 80, 76.9, 72].map { $0.money("EUR") })
        XCTAssertEqual(w.priceText, 72.0.money("EUR"))
        XCTAssertEqual(w.sortedMarks.map(w.betrag), w.steps.map(\.price))
        // Eigener Versand gilt für alle Shops, also für jede Messung.
        XCTAssertNil(w.nimmVersand("5"))
        XCTAssertEqual(gezeigt(), [94, 85, 77, 77].map { $0.money("EUR") })
    }

    /// Runde 15, X1: Messungen aus älteren Fassungen kennen keinen Versand. Sie bleiben lesbar und behalten beim Shopwechsel ihre Zahl.
    func testOldPricesWithoutShippingStayReadable() async throws {
        let alt = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","date":0,"price":89,"source":"web"}"#
        let mark = try JSONDecoder().decode(PriceMark.self, from: Data(alt.utf8))
        XCTAssertNil(mark.shipping)
        let w = Watch(title: "Leuchte", shop: "a.example", urlString: "https://a.example/p", price: 89, source: .web, targetPrice: 60, shipping: 4.9)
        w.shippingFromShop = true
        w.marks = [mark]
        XCTAssertEqual(w.priceText, 93.9.money("EUR"), "fehlt der Versand, gilt der heutige")
        w.addLink("https://b.example/p")
        _ = await WatchService.apply(.success(.init(price: 80, currency: "EUR")), link: w.links[1].id, to: w, center: Zusteller())
        XCTAssertEqual(w.steps.map { $0.price.money("EUR") }, [93.9, 80].map { $0.money("EUR") })
        let neu = try JSONDecoder().decode(PriceMark.self, from: JSONEncoder().encode(w.sortedMarks[0]))
        XCTAssertEqual(neu.shipping, 4.9)
    }

    /// Runde 15, X2: Nach dem Ende der Rückgabe gibt es nichts mehr zu vergleichen, also auch nichts über die Währung zu sagen.
    func testCurrencyIsSilentAfterTheDeadline() async {
        let w = Watch.purchase(title: "Schuhe", shop: "", link: "a.example/p", paid: 100, currency: "EUR", date: Date(), days: 14)
        await pruefe(w, [.fremd], Zusteller())
        XCTAssertEqual(w.suggestedCurrency, "CHF")
        XCTAssertEqual(Claim.waehrung(w, now: Date()), T("status.currency", "CHF"))
        let danach = Date().addingTimeInterval(20 * 86_400)
        XCTAssertNil(Claim.waehrung(w, now: danach))
        XCTAssertFalse(Claim.spoken(w, now: danach).contains(T("status.currency", "CHF")))
    }

    /// Runde 15, X3: Was sich nicht lesen lässt, geht beim Sichern nicht still verloren.
    func testUnreadableAmountsInTheFormNameAReason() {
        var f = formular(.lesbar)
        XCTAssertNil(f.versandGrund)
        XCTAssertTrue(f.canSave)
        f.shipping = "abc"
        XCTAssertEqual(f.versandGrund, T("target.unreadable"))
        XCTAssertFalse(f.canSave)
        for gut in ["", " ", "0", "4,90"] {
            f.shipping = gut
            XCTAssertNil(f.versandGrund, gut)
            XCTAssertTrue(f.canSave, gut)
        }
        // Wunschpreis im Feld, solange kein Preis dasteht.
        var ohne = Eingabe()
        ohne.link = "a.example/p"
        ohne.setzeWunsch("abc")
        XCTAssertEqual(ohne.wunschGrund, T("target.unreadable"))
        XCTAssertFalse(ohne.canSave)
        ohne.setzeWunsch("0")
        XCTAssertEqual(ohne.wunschGrund, T("target.zero"))
        for gut in ["", "79"] {
            ohne.setzeWunsch(gut)
            XCTAssertNil(ohne.wunschGrund, gut)
            XCTAssertTrue(ohne.canSave, gut)
        }
    }

    /// Runde 15, E1: Wartet die App auf die Ausführung, sagt sie es, und die Wahl ist der eine nächste Schritt.
    func testMissingVariantIsTheNextStep() async {
        for s in Seite.allCases {
            let w = Watch.purchase(title: "Schuhe", shop: "", link: "a.example/p", paid: 100, currency: "EUR", date: Date(), days: 14)
            await pruefe(w, [s], preis: 100, Zusteller())
            XCTAssertEqual(Claim.wartetAufWahl(w, now: Date()), s == .ausfuehrungen, s.rawValue)
            XCTAssertEqual(Pruefstand.offeneWahl(w)?.id, s == .ausfuehrungen ? w.links[0].id : nil, s.rawValue)
            XCTAssertFalse(Claim.wartetAufWahl(w, now: Date().addingTimeInterval(20 * 86_400)), "Frist vorbei")
        }
        // Gibt es schon Geld zurück, ist das der Knopf.
        let billiger = Watch.purchase(title: "Schuhe", shop: "", link: "a.example/p", paid: 100, currency: "EUR", date: Date(), days: 14)
        billiger.add(price: 80, source: .manual, at: Date().addingTimeInterval(60))
        await pruefe(billiger, [.ausfuehrungen], Zusteller())
        XCTAssertTrue(Claim.lohnt(billiger, now: Date()))
        XCTAssertFalse(Claim.wartetAufWahl(billiger, now: Date()))
        // Bei mehreren Shops zählt der, der wirklich fragt.
        let zwei = wache(2)
        await pruefe(zwei, [.gesperrt, .ausfuehrungen], Zusteller())
        XCTAssertEqual(Pruefstand.offeneWahl(zwei)?.id, zwei.links[1].id)
        zwei.waehle("R", for: zwei.links[1].id)
        XCTAssertNil(Pruefstand.offeneWahl(zwei))
    }

    /// Runde 15, E2: Das Bild der Bezahlseite nimmt nur, was übrig ist.
    func testPaywallPictureNeverPushesThePrices() {
        for frei in stride(from: CGFloat(-50), through: 400, by: 7) {
            for klein in [false, true] {
                guard let hoch = Bezahlseite.bildHoehe(frei: frei, klein: klein) else {
                    XCTAssertLessThan(frei, 42)
                    continue
                }
                XCTAssertLessThanOrEqual(hoch, frei)
                XCTAssertTrue((40...(klein ? 64 : 170)).contains(hoch), "\(frei)")
            }
        }
    }

    /// Runde 15, E4: Steht ein anderer Link im Feld, gilt nichts mehr von der alten Seite. Mit dem alten Link kommt alles zurück.
    func testAnotherLinkHidesTheOldPage() {
        var f = formular(.lesbar)
        let vorher = f
        XCTAssertFalse(f.andereSeite())
        XCTAssertEqual(f.sicht(), f)
        XCTAssertFalse(f.price.isEmpty || f.target.isEmpty)
        f.link = "b.example/q"
        XCTAssertEqual(f.schritt(.link), .holen)
        let sicht = f.sicht()
        XCTAssertEqual([sicht.price, sicht.target, sicht.title], ["", "", ""])
        XCTAssertNil(sicht.totalToday)
        XCTAssertEqual(sicht.shop, "b.example")
        XCTAssertEqual([f.price, f.target], [vorher.price, vorher.target], "im Hintergrund bleibt es gemerkt")
        f.link = vorher.link
        XCTAssertEqual(f.sicht(), vorher)
        // Beim Tippen ist es vielleicht noch kein Link, gilt aber auch nicht mehr der alte.
        f.link = "b"
        XCTAssertTrue(f.sicht(tippt: true).price.isEmpty)
        // Eigene Angaben bleiben stehen.
        f = vorher
        f.price = 99.0.editable
        f.shop = "Laden um die Ecke"
        f.setzeWunsch("70")
        f.link = "b.example/q"
        let eigener = 99.0.editable
        XCTAssertEqual([f.sicht().price, f.sicht().shop, f.sicht().target], [eigener, "Laden um die Ecke", "70"])
        // „Kein Preis lesbar“ galt der alten Seite.
        var ohne = formular(.keinPreis)
        XCTAssertTrue(ohne.giltNurDort)
        ohne.sage(T("add.failed"))
        XCTAssertFalse(ohne.giltNurDort)
    }

    /// Runde 15, E5: Der Startpreis steht an der ersten Stufe, auch wenn die Treppe gleich danach steigt.
    func testStartPriceStandsAtTheFirstStep() {
        let now = Date()
        let verlaeufe: [[Double]] = [[78.9, 81.9, 89.9, 86.9, 83.9], [93.9, 89.9, 86.9, 81.9, 76.9], [80], [80, 80, 80]]
        let bilder: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [(356, 230, 18, 120, 95), (329, 150, 18, 120, 95), (356, 200, 28, 200, 160)]
        for preise in verlaeufe {
            var steps: [StairGeometry.Step] = []
            for (i, preis) in preise.enumerated() {
                let tage = Double(preise.count - i) * 7
                steps.append(.init(date: now.addingTimeInterval(-tage * 86_400), price: preis))
            }
            XCTAssertEqual(TreppenLage.steigt(steps), preise[0] == 78.9)
            for (breite, hoehe, zeile, anfang, wunsch) in bilder {
                let lage = TreppenLage(steps, target: 75, size: CGSize(width: breite, height: hoehe), now: now, zeile: zeile, anfangBreit: anfang, zielBreit: wunsch)
                let was = "\(preise) \(breite)x\(hoehe)"
                guard let stufe = lage.ecken.first?.y, let linie = lage.linie, let zielY = lage.ziel else { return XCTFail(was) }
                let oben = lage.anfang + zeile <= stufe
                let abstand: CGFloat = oben ? stufe - lage.anfang - zeile : lage.anfang - stufe
                XCTAssertEqual(abstand, TreppenLage.luft, accuracy: 0.01, was)
                XCTAssertEqual(oben, preise[0] != 78.9, was)
                let start = CGRect(x: 0, y: lage.anfang, width: anfang, height: zeile), ziel = CGRect(x: 0, y: zielY, width: wunsch, height: zeile)
                XCTAssertTrue(start.minY >= 0 && start.maxY + 3 <= linie, was)
                XCTAssertGreaterThanOrEqual(ziel.minY, start.maxY + TreppenLage.zueinander - 0.01, was)
                for (a, b) in zip(lage.ecken, lage.ecken.dropFirst()) {
                    let strich = CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y)).insetBy(dx: -2, dy: -2)
                    XCTAssertFalse(strich.intersects(start) || strich.intersects(ziel), was)
                }
            }
        }
    }

    /// Runde 16, E1: Die Leiste mit dem Zurück-Pfeil deckt immer, auch bevor der Titel darin steht. Nie liegen zwei Texte übereinander.
    func testHeaderBarAlwaysCovers() throws {
        for weg in [false, true] {
            for art in [ColorScheme.light, .dark] {
                let bild = ImageRenderer(content: Kopfleiste(titel: "Leuchte", weg: weg, immer: true).frame(width: 300).background(Color.red).environment(\.colorScheme, art))
                let cg = try XCTUnwrap(bild.cgImage)
                let ctx = try XCTUnwrap(CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
                // Ein Punkt links in der Leiste, wo der Pfeil steht.
                ctx.draw(cg, in: CGRect(x: -20, y: -cg.height / 2, width: cg.width, height: cg.height))
                let pixel = try XCTUnwrap(ctx.data).assumingMemoryBound(to: UInt8.self)
                let rot = Int(pixel[0]), gruen = Int(pixel[1])
                XCTAssertLessThan(abs(rot - gruen), 40, "Rot scheint durch: weg \(weg)")
            }
        }
        // Titel 107 bis 141, Leiste bis 110: in Ruhe nichts, angerollt eine Linie, erst ganz verdeckt der Titel.
        func stand(_ rollt: CGFloat) -> KopfStand { KopfStand(oben: 107 - rollt, unten: 141 - rollt, leiste: 110, ruhe: 107) }
        XCTAssertEqual(stand(0), KopfStand())
        XCTAssertFalse(stand(-40).gerollt)
        XCTAssertTrue(stand(10).gerollt)
        XCTAssertFalse(stand(30).titelWeg)
        XCTAssertTrue(stand(31).titelWeg && stand(900).titelWeg && stand(900).gerollt)
    }

    /// Runde 16, E3: Ohne Preis steht die offene Frage oder „Noch kein Preis“ da, nie ein Strich, auch nicht vorgelesen.
    func testNoPriceIsSaidInWords() async {
        let w = Watch(title: "Ware", shop: "", price: nil, source: .web)
        XCTAssertEqual(w.ohnePreis, T("price.none"))
        w.addLink("https://a.example/p")
        XCTAssertEqual(w.ohnePreis, T("price.none"))
        await pruefe(w, [.ausfuehrungen], Zusteller())
        XCTAssertNil(w.current)
        XCTAssertEqual(w.ohnePreis, T("variant.question"))
        XCTAssertEqual(w.spokenPrice, T("variant.question"))
        XCTAssertEqual(WatchListView.titel([w]), T("list.title.choice"))
        XCTAssertFalse(WatchListView.zeigtTipp(w), "der Tipp zu Safari hilft hier nicht")
        w.waehle("R", for: w.links[0].id)
        await pruefe(w, [.lesbar], Zusteller())
        XCTAssertNil(w.ohnePreis)
        XCTAssertEqual(w.spokenPrice, 110.0.money("EUR"))
        XCTAssertTrue(WatchListView.zeigtTipp(w))
    }

    /// Runde 16, E4: Die Frage nach der Ausführung steht einmal da, als Überschrift. Ein Fehler bleibt daneben lesbar.
    func testVariantQuestionIsAskedOnce() {
        var f = formular(.ausfuehrungen)
        XCTAssertTrue(f.fragtAusfuehrung(.link))
        XCTAssertNil(f.meldungstext(fragt: true))
        XCTAssertEqual(f.meldungstext(fragt: false), T("status.error.variants"))
        f.sage(T("status.error.network"))
        XCTAssertEqual(f.meldungstext(fragt: true), T("status.error.network"))
    }

    /// Runde 16, E6: „frei“ ist die naheliegende Eingabe für kostenlosen Versand und gilt in allen acht Sprachen als 0.
    func testFreeShippingMayBeWritten() {
        for wort in ["frei", "Frei", " FREI ", "kostenlos", "gratis", "versandkostenfrei", "umsonst", "free", "Free shipping", "gratuit", "Livraison gratuite", "offert",
                     "Envío gratis", "gratuito", "spedizione gratuita", "grátis", "Portes grátis", "kosteloos", "Gratis verzending", "za darmo", "darmowa dostawa",
                     "bezpłatna", "Bezpłatnie", "0", "0,00 €", "0 € frei"] {
            XCTAssertEqual(PriceRules.shippingValue(wort), 0, wort)
            var f = formular(.lesbar)
            f.shipping = wort
            XCTAssertNil(f.versandGrund, wort)
            XCTAssertTrue(f.canSave, wort)
            XCTAssertEqual(f.wache(.link).shipping, 0, wort)
        }
        for wort in ["abc", "nicht frei", "frei ab 50 €", "not free", "freitag"] {
            XCTAssertNil(PriceRules.shippingValue(wort), wort)
        }
        XCTAssertEqual(PriceRules.shippingValue("4,90 €"), 4.9)
        let w = wache(1)
        XCTAssertNil(w.nimmVersand("frei"))
        XCTAssertEqual(w.shipping, 0)
    }
}
