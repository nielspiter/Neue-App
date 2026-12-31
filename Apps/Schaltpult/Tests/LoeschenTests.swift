import PhotoCore
import Security
import SwiftUI
import XCTest
@testable import Schaltpult

/// Was „Alle Daten löschen“ wirklich vom iPhone nimmt.
@MainActor
final class LoeschenTests: XCTestCase {
    /// Q6: „Alle Daten löschen“ nimmt Sprache, zufällige Kennung und den Ausweis für Google TV mit.
    func testAllesLoeschen() {
        let d = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        for k in LocalData.keys { d.set("x", forKey: k) }
        XCTAssertTrue(LocalData.keys.contains(AppLang.key))
        // Ohne Signatur hat der Testlauf manchmal keinen Schlüsselbund: Dann bleibt die Prüfung der Einträge aus.
        let alt = DeviceID.value, hatSchluesselbund = SecItemCopyMatching(LocalData.abuseID as CFDictionary, nil) == errSecSuccess
        let ausweis = (try? ATVIdentity.get()) != nil
        LocalData.erase(d)
        for k in LocalData.keys { XCTAssertNil(d.object(forKey: k), k) }
        XCTAssertEqual(SecItemCopyMatching(LocalData.abuseID as CFDictionary, nil) == errSecSuccess, false)
        if hatSchluesselbund { XCTAssertNotEqual(DeviceID.value, alt, "beim nächsten Foto entsteht eine neue Kennung") }
        XCTAssertFalse(ATVIdentity.exists)
        if ausweis { XCTAssertNotNil(try? ATVIdentity.get(), "ein neuer Ausweis lässt sich anlegen") }
        LocalData.erase(d)
        XCTAssertTrue(Set(["core.positiveMoments", "core.reviewAskedVersion", "core.firstOfferShown", "core.recipe." + AppRecipe.appID]).isSubset(of: LocalData.keys))
        print("Schlüsselbund im Test: Kennung \(hatSchluesselbund), Ausweis \(ausweis)")
    }

    /// R5: Auch Kopplungs-Schlüssel aus einer früheren Installation gehen mit, deren Fernseher in keiner Liste mehr stehen.
    func testLoeschenNimmtVerwaisteSchluessel() throws {
        let alt = TVDevice(name: "von früher", brand: .lg, host: "192.0.2.9")
        PairingStore.save("k", for: alt)
        try XCTSkipIf(PairingStore.secret(for: alt) == nil, "Dieser Testlauf hat keinen Schlüsselbund")
        LocalData.erase(UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        XCTAssertNil(PairingStore.secret(for: alt))
    }

    /// R4: Nach dem Löschen steht keine alte Trefferliste mehr da, und die Suche kann von selbst neu beginnen.
    func testNachDemLoeschenBeginntDieSucheNeu() {
        let d = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        let s = TVStore(defaults: d), n = AppNav(), c = Connector(store: s, nav: n) { false }
        let tv = FoundTV(host: "192.0.2.7", brand: .sony, name: "Küche", model: "")
        s.add(TVDevice(name: "Bad", brand: .roku, host: "192.0.2.8"))
        c.phase = .found
        c.found = [tv]
        c.start(tv)
        XCTAssertEqual(c.step, .code(tv))
        c.move = .init(old: s.devices[0], tv: tv)
        n.path = [.devices, .me]
        n.expectedBrand = .sony
        LocalData.wipe(store: s, nav: n, connector: c, defaults: d)
        XCTAssertEqual(c.phase, .idle, "nur aus der Ruhe sucht die Seite von selbst")
        XCTAssertEqual(c.found, [])
        XCTAssertNil(c.step)
        XCTAssertNil(c.move)
        XCTAssertEqual(s.devices, [])
        XCTAssertEqual(n.path, [])
        XCTAssertNil(n.expectedBrand)
        XCTAssertNil(d.object(forKey: TVStore.key))
        c.phase = .nothing
        LocalData.wipe(store: s, nav: n, connector: c, defaults: d)
        XCTAssertEqual(c.phase, .idle)
    }

    /// R8: Nach dem Sprachwechsel spricht auch der Kern (Kamera, Fehler) die gewählte Sprache, ohne Neustart.
    func testKernSprichtDieGewaehlteSprache() {
        let vorher = UserDefaults.standard.string(forKey: AppLang.key)
        defer {
            if let vorher { UserDefaults.standard.set(vorher, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
            _ = AppRecipe.services()
        }
        var stand: [String: [String]] = [:]
        // Alle eigenen Sätze und einer, den der Kern selbst mitbringt.
        let keys = AppRecipe.coreTexts + ["capture.library"]
        for code in ["de", "fr", "pl"] {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            _ = AppRecipe.services()
            stand[code] = keys.map { CoreText.current($0) }
            XCTAssertEqual(CoreText.current("capture.denied"), T("core.capture.denied"))
        }
        for i in keys.indices { XCTAssertEqual(Set(stand.values.map { $0[i] }).count, 3, keys[i]) }
    }
}

/// U2: Ein Bild aus der Mediathek lädt vielleicht erst aus iCloud.
@MainActor
final class MediathekTests: XCTestCase {
    /// Hält das Bild zurück, bis der Test es freigibt.
    private actor Wolke {
        private var offen = false
        private var wartende: [CheckedContinuation<Void, Never>] = []
        func bild(_ data: Data?) async -> Data? {
            if !offen { await withCheckedContinuation { wartende.append($0) } }
            return data
        }
        func freigeben() { offen = true; wartende.forEach { $0.resume() }; wartende = [] }
    }

    private func foto(_ breite: CGFloat) -> Data? {
        let form = UIGraphicsImageRendererFormat()
        form.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: breite, height: 40), format: form).jpegData(withCompressionQuality: 0.8) { c in
            UIColor.gray.setFill(); c.fill(CGRect(x: 0, y: 0, width: breite, height: 40))
        }
    }

    private func warte(_ bedingung: () -> Bool, line: UInt = #line) async throws {
        for _ in 0..<200 { if bedingung() { return }; try await Task.sleep(nanoseconds: 50_000_000) }
        XCTFail("Bedingung nicht erfüllt", line: line)
    }

    func testLadenIstZuSehenUndKommtGenauEinmalAn() async throws {
        let pick = LabelPick(), wolke = Wolke(), data = foto(60)
        var bilder: [UIImage?] = []
        XCTAssertFalse(pick.isLoading)
        pick.load({ await wolke.bild(data) }) { bilder.append($0) }
        XCTAssertTrue(pick.isLoading, "sofort: Zeichen im Rahmen, Auslöser gesperrt")
        await wolke.freigeben()
        try await warte { !pick.isLoading }
        XCTAssertEqual(bilder.count, 1)
        XCTAssertNotNil(bilder[0])
        // Nicht zu laden: Der Satz erscheint, und der Auslöser ist wieder frei.
        pick.load({ nil }) { bilder.append($0) }
        try await warte { !pick.isLoading }
        XCTAssertEqual(bilder.count, 2)
        XCTAssertNil(bilder[1])
    }

    /// Kamera zu oder „Abbrechen“: Das späte Bild wird verworfen. Es startet keine Auswertung und kostet keine Prüfung.
    func testSpaetesBildErsetztNichts() async throws {
        let pick = LabelPick(), wolke = Wolke(), data = foto(60)
        var bilder = 0
        pick.load({ await wolke.bild(data) }) { _ in bilder += 1 }
        try await Task.sleep(nanoseconds: 100_000_000)
        pick.cancel()
        XCTAssertFalse(pick.isLoading)
        await wolke.freigeben()
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(bilder, 0)
    }

    /// Ein zweites Bild gewählt, während das erste noch lädt: Nur das zweite zählt.
    func testNurDasNeuesteBildZaehlt() async throws {
        let pick = LabelPick(), langsam = Wolke(), erstes = foto(60), zweites = foto(120)
        var breiten: [CGFloat] = []
        pick.load({ await langsam.bild(erstes) }) { breiten.append($0?.size.width ?? 0) }
        try await Task.sleep(nanoseconds: 100_000_000)
        pick.load({ zweites }) { breiten.append($0?.size.width ?? 0) }
        try await warte { !pick.isLoading }
        await langsam.freigeben()
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(breiten.count, 1)
        XCTAssertEqual(breiten.first ?? 0, 120, accuracy: 1)
    }
}

/// Runde 10, 1: Zapuno hat eine eigene Kamera, ausgewertet und gezählt wird weiter im Kern. Der ganze Weg vom Foto bis zum Ergebnis.
@MainActor
final class SchildAblaufTests: XCTestCase {
    /// Nachgebauter Dienst: antwortet mit dem mitgelieferten Ergebnis, nichts geht hinaus.
    private final class Dienst: URLProtocol {
        static let adresse = URL(string: "https://dienst.invalid")!
        static var antwort = Data()
        static var fragen = 0
        override class func canInit(with request: URLRequest) -> Bool { request.url?.host == adresse.host }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            Self.fragen += 1
            guard let url = request.url, let r = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil) else { return }
            client?.urlProtocol(self, didReceive: r, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Self.antwort)
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {}
    }

    /// Das Schild mit einer Kennung in der Ecke: ein Foto, das noch nie ausgewertet wurde. Der Kern merkt sich das Ergebnis je Foto
    /// 14 Tage und fragt für dasselbe Foto nicht noch einmal; ein zweiter Test mit demselben Bild bekäme die Antwort des ersten.
    private func neuesFoto() -> UIImage {
        let schild = ShotLabelPage.photo, form = UIGraphicsImageRendererFormat()
        form.scale = 1
        return UIGraphicsImageRenderer(size: schild.size, format: form).image { _ in
            schild.draw(at: .zero)
            let schrift: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 40), .foregroundColor: UIColor.black, .backgroundColor: UIColor.white]
            (UUID().uuidString as NSString).draw(at: CGPoint(x: 20, y: 20), withAttributes: schrift)
        }
    }

    /// Zeigt die Seite mit einem schon aufgenommenen Foto. `dienst`: Adresse der Auswertung; nil: Es gibt keine.
    private func seite(beispiel: Data?, dienst: URL?) throws -> (UIWindow, CoreServices) {
        var config = AppRecipe.config
        config.proxy = ProxyConfig(baseURL: dienst, sharedSecret: "")
        let core = CoreServices(config: config, paywall: AppRecipe.paywall, demoResult: beispiel)
        core.giveAIConsent()
        let store = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!), nav = AppNav()
        let connector = Connector(store: store, nav: nav) { false }
        nav.path = [.label]
        let view = LabelScanView(photo: neuesFoto()).environment(core).environment(store).environment(nav).environment(connector)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        return (window, core)
    }

    func testFotoWirdAusgewertetUndGezaehlt() async throws {
        let pfad = try XCTUnwrap(Bundle.main.url(forResource: "DemoLabel", withExtension: "json"))
        Dienst.antwort = Data("{\"result\":".utf8) + (try Data(contentsOf: pfad)) + Data("}".utf8)
        URLProtocol.registerClass(Dienst.self)
        let (window, core) = try seite(beispiel: Data(contentsOf: pfad), dienst: Dienst.adresse)
        XCTAssertFalse(core.analysis.isDemo)
        defer { window.isHidden = true; core.withdrawAIConsent(); URLProtocol.unregisterClass(Dienst.self) }
        let vorher = core.gate.freeScansLeft
        try XCTSkipIf(vorher == 0, "In diesem Simulator sind die Gratis-Prüfungen schon verbraucht")
        for _ in 0..<200 where core.gate.freeScansLeft == vorher { try await Task.sleep(nanoseconds: 100_000_000) }
        XCTAssertEqual(core.gate.freeScansLeft, vorher - 1, "genau eine Gratis-Prüfung")
        try await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertEqual(core.gate.freeScansLeft, vorher - 1, "und nicht noch einmal")
    }

    /// X2: Der Dienst antwortet, konnte aber nichts lesen: Das heißt „Nicht erkannt“ und kostet keine Gratis-Prüfung.
    func testUnlesbaresSchildKostetNichts() async throws {
        Dienst.antwort = Data("{\"result\":".utf8) + (try JSONEncoder().encode(Guide.LabelResult.blank)) + Data("}".utf8)
        Dienst.fragen = 0
        URLProtocol.registerClass(Dienst.self)
        let (window, core) = try seite(beispiel: nil, dienst: Dienst.adresse)
        defer { window.isHidden = true; core.withdrawAIConsent(); URLProtocol.unregisterClass(Dienst.self) }
        let vorher = core.gate.freeScansLeft
        try XCTSkipIf(vorher == 0, "In diesem Simulator sind die Gratis-Prüfungen schon verbraucht")
        for _ in 0..<200 where Dienst.fragen == 0 { try await Task.sleep(nanoseconds: 100_000_000) }
        XCTAssertGreaterThan(Dienst.fragen, 0, "wirklich ausgewertet")
        try await Task.sleep(nanoseconds: 2_000_000_000)
        // Eine Antwort, die sich nicht lesen lässt, fragt der Kern nach 0,8 s noch einmal an; dann wäre auch ohne die Regel nichts gezählt.
        XCTAssertEqual(Dienst.fragen, 1, "die erste Antwort kam als Ergebnis an")
        XCTAssertEqual(core.gate.freeScansLeft, vorher)
    }

    /// X2: „Wahrscheinlich“ steht nur da, wo Marke oder Modell wirklich gelesen ist; genau dann zählt das Foto.
    func testUrteilNurWennGelesen() throws {
        let gut = try XCTUnwrap(Guide.LabelResult.example)
        XCTAssertTrue(gut.isRead)
        XCTAssertEqual(gut.verdict, .yes)
        func mit(_ aendern: (inout Guide.LabelResult) -> Void) -> Guide.LabelResult { var r = gut; aendern(&r); return r }
        let nichts: [Guide.LabelResult] = [
            .blank, mit { $0.found = "other" }, mit { $0.confidence = 0.34 },
            // Sicher, aber ohne Marke und Modell.
            mit { $0.brand = "unknown"; $0.model = ""; $0.platform = "unknown" }, mit { $0.brand = "other"; $0.model = " "; $0.platform = "none" }
        ]
        for r in nichts {
            XCTAssertFalse(r.isRead)
            XCTAssertEqual(r.verdict, .unread)
        }
        let unsicher = mit { $0.confidence = 0.5 }, nurModell = mit { $0.brand = "other"; $0.platform = "unknown" }, nurMarke = mit { $0.model = "" }
        XCTAssertEqual(unsicher.verdict, .unsure)
        XCTAssertEqual(nurModell.verdict, .unsure, "ohne Marke weiß Zapuno nicht, ob er passt")
        XCTAssertNil(nurModell.searchBrand)
        XCTAssertEqual(nurModell.brandName, "", "nie „Other“ als Marke")
        // Z2: „Passt“ nur mit Modell vom Schild oder aus dem Menü. Die alte Fernbedienung sagt nicht, welcher Fernseher es ist.
        for r in [nurMarke, mit { $0.model = " " }, mit { $0.found = "remote" }, mit { $0.found = "remote"; $0.model = "" }] {
            XCTAssertEqual(r.verdict, .unsure)
            XCTAssertEqual(r.searchBrand, .lg)
        }
        XCTAssertEqual(mit { $0.found = "tv_screen" }.verdict, .yes)
        // E3: „Passt“ nur, wenn System und Steuerung im WLAN feststehen; „Passt nicht“ nur, wenn das sicher ist.
        for r in [mit { $0.wifi_control = "maybe" }, mit { $0.wifi_control = "unknown" }, mit { $0.platform = "unknown" }, mit { $0.confidence = 0.59 }] {
            XCTAssertEqual(r.verdict, .unsure)
            XCTAssertEqual(r.searchBrand, .lg, "suchen lohnt sich trotzdem")
        }
        // Fire TV gibt es von anderen Marken, nicht von LG; NetCast baute LG bis 2015.
        for (marke, system, jahr, wlan) in [("lg", "netcast", 2012, "maybe"), ("panasonic", "fire_tv", 2023, "maybe"), ("lg", "none", 2008, "unlikely")] {
            let fremd = mit { $0.brand = marke; $0.platform = system; $0.year = jahr; $0.wifi_control = wlan }
            XCTAssertEqual(fremd.verdict, .no, system)
            XCTAssertNil(fremd.searchBrand, system)
            XCTAssertEqual(mit { $0.brand = marke; $0.platform = system; $0.year = jahr; $0.wifi_control = "unlikely" }.verdict, .no, system)
            let offen = mit { $0.platform = system; $0.confidence = 0.5 }
            XCTAssertEqual(offen.verdict, .unsure, system)
            XCTAssertEqual(offen.searchBrand, .lg, "wer es nicht weiß, sucht nach der gelesenen Marke")
        }
        XCTAssertEqual(mit { $0.platform = "netcast"; $0.year = 2013 }.verdict, .no, "LG vor webOS, am Schild gelesen")
        XCTAssertEqual(mit { $0.platform = "unknown"; $0.wifi_control = "unlikely" }.verdict, .no)
        // A1: „Passt nicht“ nur mit Modell vom Schild oder aus dem Menü und ohne Widerspruch. Sonst: suchen.
        for (system, wlan) in [("none", "unlikely"), ("none", "maybe"), ("netcast", "likely"), ("netcast", "unlikely"), ("fire_tv", "maybe"), ("unknown", "unlikely")] {
            for r in [mit { $0.found = "remote"; $0.platform = system; $0.wifi_control = wlan }, mit { $0.model = ""; $0.platform = system; $0.wifi_control = wlan }] {
                XCTAssertEqual(r.verdict, .unsure, "\(system) \(wlan)")
                XCTAssertEqual(r.searchBrand, .lg, "\(system) \(wlan)")
            }
        }
        for (system, wlan) in [("tizen", "unlikely"), ("webos", "unlikely"), ("roku_os", "unlikely"), ("none", "likely")] {
            let r = mit { $0.platform = system; $0.wifi_control = wlan }
            XCTAssertEqual(r.verdict, .unsure, "\(system) \(wlan)")
            XCTAssertNotNil(r.searchBrand, "\(system) \(wlan)")
        }
        let fremdeMarke = mit { $0.found = "remote"; $0.brand = "panasonic"; $0.platform = "none"; $0.wifi_control = "unlikely" }
        XCTAssertEqual(fremdeMarke.verdict, .unsure)
        XCTAssertTrue(fremdeMarke.searchesAll)
        // A3: Samsung bis 2015 spricht ein anderes Verfahren.
        for (jahr, urteil) in [(2015, .unsure), (2014, .unsure), (2016, .yes), (2023, .yes), (0, .yes)] as [(Int, Guide.Verdict)] {
            let r = mit { $0.brand = "samsung"; $0.model = "UE48J6250"; $0.platform = "tizen"; $0.year = jahr }
            XCTAssertEqual(r.verdict, urteil, "\(jahr)")
            XCTAssertEqual(r.searchBrand, .samsung)
        }
        // B2: Bis 2015 gab es bei LG neben webOS noch NetCast, das Zapuno nicht steuert.
        for (jahr, urteil) in [(2012, .unsure), (2014, .unsure), (2015, .unsure), (2016, .yes), (0, .yes)] as [(Int, Guide.Verdict)] {
            let r = mit { $0.model = "42LF5800"; $0.year = jahr }
            XCTAssertEqual(r.verdict, urteil, "\(jahr)")
            XCTAssertEqual(r.searchBrand, .lg)
        }
        // B3: Widersprüche: NetCast nach 2015, das System einer anderen Marke, kein System und doch „vielleicht“. Gesucht wird die Marke vom Schild.
        for (marke, system, jahr, wlan) in [("lg", "netcast", 2019, "unlikely"), ("samsung", "webos", 2021, "likely"), ("samsung", "google_tv", 2021, "likely"), ("lg", "tizen", 2021, "likely"),
                                            ("sony", "webos", 2021, "likely"), ("philips", "tizen", 2021, "likely"), ("lg", "fire_tv", 2021, "unlikely"), ("lg", "none", 2012, "maybe")] {
            let r = mit { $0.brand = marke; $0.platform = system; $0.year = jahr; $0.wifi_control = wlan }
            XCTAssertEqual(r.verdict, .unsure, "\(marke) \(system)")
            XCTAssertEqual(r.searchBrand, TVBrand(rawValue: marke), "\(marke) \(system)")
        }
        // Kein Widerspruch: Diese Paare gibt es.
        for (marke, system) in [("samsung", "tizen"), ("lg", "webos"), ("sony", "google_tv"), ("sony", "android_tv"), ("philips", "google_tv"), ("philips", "roku_os"), ("tcl", "roku_os")] {
            XCTAssertEqual(mit { $0.brand = marke; $0.platform = system }.verdict, .yes, "\(marke) \(system)")
        }
        // B4: Unter dem Urteil steht die Marke vom Schild; der Steuerweg zählt nur für die Suche.
        for (marke, system, name, suche) in [("tcl", "google_tv", "TCL", .androidTV), ("philips", "google_tv", "Philips", .androidTV), ("hisense", "roku_os", "Hisense", .roku),
                                             ("lg", "webos", "LG", .lg), ("sony", "google_tv", "Sony", .sony)] as [(String, String, String, TVBrand)] {
            let r = mit { $0.brand = marke; $0.platform = system }
            XCTAssertEqual(r.brandName, name)
            XCTAssertEqual(r.searchBrand, suche, name)
        }
        for marke in ["other", "unknown", ""] {
            XCTAssertEqual(mit { $0.brand = marke; $0.platform = "unknown" }.brandName, "", "nie „\(marke)“ als Marke")
            XCTAssertEqual(mit { $0.brand = marke; $0.platform = "roku_os" }.brandName, "Roku", "ohne lesbare Marke der Steuerweg")
        }
        // Z1: „saphi“ und „vidaa“ schließt der Dienst nur aus der Marke. Ältere Philips steuert Zapuno, manche Hisense haben Google TV.
        func philips(_ jahr: Int, _ woher: String) -> Guide.LabelResult {
            mit { $0.brand = "philips"; $0.model = "42PFL6008S"; $0.platform = "saphi"; $0.confidence = 0.9; $0.year = jahr; $0.year_basis = woher }
        }
        for r in [philips(2013, "model_code"), philips(2015, "printed_date"), philips(0, "unknown"), philips(2019, "guess")] {
            XCTAssertEqual(r.verdict, .unsure, "\(r.year)")
            XCTAssertEqual(r.searchBrand, .philips)
            XCTAssertEqual(LabelResultView.unsureKey(r), "label.fit.unsure.sub")
        }
        for jahr in [2016, 2019] {
            XCTAssertEqual(philips(jahr, "model_code").verdict, .no)
            XCTAssertNil(philips(jahr, "model_code").searchBrand)
        }
        // Z6: Marke sicher gelesen, aber kein eigener Weg dorthin: suchen, ohne feste Marke. Der Satz widerspricht nicht dem Namen darüber.
        for (marke, system) in [("hisense", "vidaa"), ("other", "vidaa"), ("panasonic", "unknown"), ("tcl", "unknown")] {
            let r = mit { $0.brand = marke; $0.platform = system; $0.confidence = 0.9 }
            XCTAssertEqual(r.verdict, .unsure, marke)
            XCTAssertNil(r.searchBrand, marke)
            XCTAssertTrue(r.searchesAll, marke)
            XCTAssertEqual(LabelResultView.unsureKey(r), "label.fit.unsure.sub", marke)
        }
        for r in [nurModell, mit { $0.brand = "panasonic"; $0.platform = "unknown"; $0.confidence = 0.5 }] {
            XCTAssertFalse(r.searchesAll)
            XCTAssertEqual(LabelResultView.unsureKey(r), "label.fit.unsure.pick")
        }
        for (seite, urteil) in [("fits", .yes), ("unsure", .unsure), ("nofit", .no), ("unread", .unread), ("search", .unsure)] as [(String, Guide.Verdict)] {
            XCTAssertEqual(ShotLabelPage.result(seite).verdict, urteil, seite)
        }
        for r in [unsicher, nurModell, nurMarke] { XCTAssertTrue(r.isRead) }
        for code in AppLang.codes {
            let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            let titel = Guide.Verdict.allCases.map { t($0.titleKey) }
            XCTAssertFalse(titel.contains("FEHLT"), code)
            XCTAssertEqual(Set(titel).count, titel.count, code)
            for v in [Guide.Verdict.yes, .no] { XCTAssertTrue(t(v.titleKey).contains("Zapuno"), code) }
            // Kein Wort reißt, auch auf 320 pt und bei größter Schrift.
            for (s, v) in zip(titel, Guide.Verdict.allCases) { for w in [CGFloat(320), 375, 440] { for groesse in [CGFloat(28), 44] {
                let marke = v == .yes || v == .no, punkte = LabelResultView.headlinePoints(s, groesse, screen: w, marked: marke)
                XCTAssertGreaterThanOrEqual(punkte, 24, "\(code) \(w) „\(s)“")
                for wort in s.split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(wort, punkte), w - 48 - (marke ? 46 : 0) + 0.5, "\(code) „\(wort)“") }
            } } }
            XCTAssertTrue(t("label.year").contains("%@"), code)
        }
        XCTAssertNotEqual(CoreText.current("failure.notCounted"), "failure.notCounted")
    }

    /// Der Kern liest das Alter gemerkter Ergebnisse aus dem Zeitstempel der Datei: Apple verlangt dafür einen Grund im Datenblatt.
    func testDatenblattNenntDateiZeitstempel() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let blatt = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let arten = try XCTUnwrap(blatt["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func gruende(_ art: String) -> [String]? { arten.first { $0["NSPrivacyAccessedAPIType"] as? String == art }?["NSPrivacyAccessedAPITypeReasons"] as? [String] }
        XCTAssertEqual(gruende("NSPrivacyAccessedAPICategoryFileTimestamp"), ["C617.1"])
        XCTAssertEqual(gruende("NSPrivacyAccessedAPICategoryUserDefaults"), ["CA92.1", "1C8F.1"])
    }

    /// Y3: Nichts erkannt, aber der Dienst nennt einen Grund: Der heißt nicht „Woran erkannt“. Dafür steht da, warum es nicht ging.
    func testNichtErkanntSagtNichtWoran() throws {
        let gut = try XCTUnwrap(Guide.LabelResult.example)
        var r = gut
        r.confidence = 0.2; r.reasons = ["Die Schrift ist unscharf."]
        XCTAssertEqual(r.verdict, .unread)
        XCTAssertEqual(LabelResultView.whyKey(r.verdict), "label.seen")
        XCTAssertEqual(LabelResultView.whyKey(gut.verdict), "label.why")
        // Kleines iPhone, größte Schrift: zuerst das Urteil, das Foto darunter.
        XCTAssertTrue(LabelResultView.endsWithPhoto(isLow: true, large: true))
        for (niedrig, gross) in [(true, false), (false, true), (false, false)] { XCTAssertFalse(LabelResultView.endsWithPhoto(isLow: niedrig, large: gross)) }
        XCTAssertFalse(Guide.LabelResult.blank.reasons.isEmpty, "das Muster zeigt den echten Fall")
        XCTAssertNil(r.searchBrand)
        var saetze: Set<String> = []
        for wieder in ["none", "closer", "less_glare", "whole_label", "other_side"] { r.retake = wieder; saetze.insert(r.unreadKey) }
        r.found = "other"
        saetze.insert(r.unreadKey)
        XCTAssertEqual(saetze.count, 5)
        for code in AppLang.codes {
            let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            for k in saetze.union(["label.seen", "label.pickBrand", "label.fit.no.sub", "label.fit.unsure.sub", "label.fit.unsure.pick"]) { XCTAssertNotEqual(t(k), "FEHLT", "\(code) \(k)") }
            XCTAssertNotEqual(t("label.seen"), t("label.why"), code)
        }
        XCTAssertEqual(BrandPick.brands, TVBrand.allCases.filter { $0 != .androidTV && $0 != .demo }, "Google TV steht als eigene Zeile darunter")
    }

    func testGescheitertKostetNichts() async throws {
        let (window, core) = try seite(beispiel: nil, dienst: nil)
        defer { window.isHidden = true; core.withdrawAIConsent() }
        let vorher = core.gate.freeScansLeft
        try await Task.sleep(nanoseconds: 3_000_000_000)
        XCTAssertEqual(core.gate.freeScansLeft, vorher)
    }

    /// Runde 13, 3: Ohne Dienst gibt der Kern für jedes Foto das Beispiel zurück. Ein eigenes Foto läuft darum nicht durch ihn: Es wird nichts
    /// gezählt, und kein fremder Fernseher erscheint als Ergebnis.
    func testEigenesFotoWirdNieZumBeispiel() async throws {
        let pfad = try XCTUnwrap(Bundle.main.url(forResource: "DemoLabel", withExtension: "json"))
        let (window, core) = try seite(beispiel: Data(contentsOf: pfad), dienst: nil)
        defer { window.isHidden = true; core.withdrawAIConsent() }
        XCTAssertTrue(core.analysis.isDemo)
        let vorher = core.gate.freeScansLeft
        try await Task.sleep(nanoseconds: 4_000_000_000)
        XCTAssertEqual(core.gate.freeScansLeft, vorher)
        // Das Beispiel gibt es nur auf Wunsch und mit eigenen Gründen in jeder Sprache.
        XCTAssertEqual(Guide.LabelResult.example?.model, "OLED65C36LC")
        for code in AppLang.codes {
            let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
            for k in ["label.off.title", "label.off", "label.example", "me.demo", "devices.demo.name"] + Guide.LabelResult.exampleReasons {
                let s = b.localizedString(forKey: k, value: "FEHLT", table: nil)
                XCTAssertNotEqual(s, "FEHLT", "\(code) \(k)")
                for werkstatt in ["eingerichtet", "set up", "configur", "ingesteld", "skonfigur"] { XCTAssertFalse(s.contains(werkstatt), "\(code) \(k)") }
            }
        }
    }
}
