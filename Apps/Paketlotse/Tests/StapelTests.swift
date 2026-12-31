import XCTest
@testable import Paketlotse

/// Neue Gestaltung des Starts (`LookVariant.bold`): der Schalter, die Reihenfolge im Stapel und seine Worte.
@MainActor
final class StapelTests: XCTestCase {
    private var sprache: String?

    override func setUp() async throws {
        sprache = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    override func tearDown() async throws { UserDefaults.standard.set(sprache, forKey: AppLang.key) }

    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func sendung(_ name: String, _ stand: ShipmentStatus = .added, erwartet: Int? = nil, seit: Int = 1) -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: name, createdAt: day(-seit))
        if stand != .added { s.record(stand, at: stand == .outForDelivery ? .now : day(-seit)) }
        s.expectedDate = erwartet.map { day($0) }
        return s
    }

    private func abholung(_ name: String, frist: Int?, code: String = "482913") -> Shipment {
        let s = sendung(name, .pickupReady)
        s.pickupCode = code
        s.pickupDeadline = frist.map { day($0) }
        return s
    }

    private func stapel(_ liste: [Shipment]) -> [StapelPaket] { StartInhalt.make(open: liste).stapel() }
    private func titel(_ liste: [Shipment]) -> StapelTitel { StapelTitel(StartInhalt.make(open: liste).kopf) }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let suite = "test.look.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        store.set("bold", forKey: LookVariant.storageKey)
        Ledger.resetSettings(store)
        XCTAssertNil(store.object(forKey: LookVariant.storageKey))
    }

    /// Oben liegt das Thema des Kopfs, danach dieselbe Folge wie auf dem bisherigen Start; nichts fehlt, nichts liegt doppelt.
    func testOrderFollowsTheStart() {
        let heute = sendung("Schuhe", .outForDelivery), jacke = abholung("Jacke", frist: 6), kaffee = abholung("Kaffee", frist: 8)
        let bett = sendung("Bett", .problem), morgen = sendung("Buch", .inTransit, erwartet: 1), kabel = sendung("Kabel")
        let pakete = stapel([kabel, morgen, bett, kaffee, jacke, heute])
        XCTAssertEqual(pakete.map(\.rolle), [.oben, .abholung, .weitere(1), .zeile, .zeile, .zeile])
        XCTAssertEqual(pakete.compactMap(\.sendung), [heute, jacke, bett, morgen, kabel])
        XCTAssertEqual(Set(pakete.map(\.id)).count, pakete.count)
    }

    func testSeveralToday() {
        let a = sendung("A", .outForDelivery, seit: 3), b = sendung("B", erwartet: 0, seit: 2)
        let pakete = stapel([b, a])
        XCTAssertEqual(pakete.compactMap(\.sendung), [a, b])
        XCTAssertEqual(pakete.map(\.rolle), [.oben, .zeile])
        XCTAssertEqual(titel([a, b]).text, "Heute: 2 Pakete")
        XCTAssertFalse(titel([a, b]).nenntOberstes)
        XCTAssertEqual(titel([a]).text, "Heute: A")
        XCTAssertTrue(titel([a]).nenntOberstes)
    }

    func testPickupOnTopKeepsOnlyOneCode() {
        let a = abholung("A", frist: 2), b = abholung("B", frist: 5), c = abholung("C", frist: nil), rest = sendung("Kabel")
        let pakete = stapel([rest, c, b, a])
        XCTAssertEqual(pakete.map(\.rolle), [.oben, .weitere(2), .zeile])
        XCTAssertEqual(pakete.first?.sendung, a)
    }

    func testOpenOnlyAndEmpty() {
        let neu = sendung("Neu", seit: 0), lampe = sendung("Lampe", .inTransit, erwartet: 5), buch = sendung("Buch", .inTransit, erwartet: 1)
        let pakete = stapel([neu, lampe, buch])
        XCTAssertEqual(pakete.compactMap(\.sendung), [buch, lampe, neu], "die nächste zuoberst, „Neu“ zuunterst")
        XCTAssertFalse(titel([neu, lampe, buch]).nenntOberstes)
        XCTAssertTrue(stapel([]).isEmpty)
    }

    /// Farbe in der Überschrift nur, wenn es eilt; das Band sagt dann nur noch den Tag.
    func testHurryIsSaidOnce() {
        let ruhig = abholung("Jacke", frist: 6)
        XCTAssertNil(titel([ruhig]).zweite)
        XCTAssertEqual(ruhig.stapelFrist(oben: true)?.stark, "noch 6 Tage")
        let heute = abholung("Jacke", frist: 0)
        XCTAssertEqual(titel([heute]).zweite, Lage(text: "Heute letzter Tag", ton: .knapp))
        XCTAssertEqual(heute.stapelFrist(oben: true)?.text, T("ticket.until", day(0).shortDay))
        XCTAssertEqual(heute.stapelFrist(oben: false)?.text, "heute letzter Tag")
        XCTAssertEqual(abholung("Jacke", frist: 1).stapelEile()?.text, "Noch bis morgen")
        XCTAssertEqual(abholung("Jacke", frist: 2).stapelEile()?.text, "Noch 2 Tage")
        let vorbei = abholung("Jacke", frist: -1)
        XCTAssertEqual(vorbei.stapelEile()?.ton, .warnt)
        XCTAssertNil(vorbei.stapelFrist(oben: true))
        XCTAssertNil(abholung("Jacke", frist: nil).stapelEile())
    }

    func testTopLineNamesStateAndCarrier() {
        let heute = sendung("Schuhe", .outForDelivery)
        XCTAssertEqual(heute.stapelStand().stark, "Kommt heute")
        XCTAssertEqual(heute.stapelStand().rest, " · UPS")
        XCTAssertEqual(sendung("", .outForDelivery).stapelStand().rest, "", "ohne Namen heißt das Paket schon wie der Dienst")
        let bett = sendung("Bett", .problem)
        XCTAssertEqual(bett.stapelStand().stark, "UPS")
        XCTAssertEqual(titel([bett]).zweite?.ton, .warnt)
        XCTAssertEqual(sendung("", .delayed).stapelStand().stark, "Verzögert")
    }

    /// Ist ein Liefertag bekannt, steht er da und nicht „Unterwegs“.
    func testKnownDayReplacesOnTheWay() {
        XCTAssertEqual(sendung("Lampe", .inTransit, erwartet: 5).wann().text, day(5).shortDay)
        XCTAssertEqual(sendung("Lampe", .inTransit, erwartet: 1).wann().text, "Morgen")
        XCTAssertEqual(sendung("Lampe", .inTransit).wann().text, "Unterwegs")
    }

    /// „Zugestellt“ liegt ganz über der Leiste oder ganz darunter.
    func testArchiveRowIsNeverCut() {
        for oben in stride(from: CGFloat(500), through: 700, by: 1) {
            let luft = StapelRechnung.luft(oben: oben, hoehe: 22, leiste: 599)
            let beginn = oben + luft
            XCTAssertTrue(beginn + 22 <= 599 || beginn >= 599, "\(oben)")
        }
        XCTAssertEqual(StapelRechnung.luft(oben: 500, hoehe: 22, leiste: 599), 0)
        XCTAssertEqual(StapelRechnung.luft(oben: 500, hoehe: 22, leiste: .infinity), 0, "noch nicht gemessen")
    }

    func testCodeSize() {
        XCTAssertEqual(StapelRechnung.codeGroesse(breiteBei100: 200, platz: 312, bis: 76), 76)
        XCTAssertEqual(StapelRechnung.codeGroesse(breiteBei100: 600, platz: 300, bis: 76), 50)
        XCTAssertNil(StapelRechnung.codeGroesse(breiteBei100: 1_200, platz: 300, bis: 76), "bricht um")
        XCTAssertNil(StapelRechnung.codeGroesse(breiteBei100: 0, platz: 300, bis: 76))
    }
}
