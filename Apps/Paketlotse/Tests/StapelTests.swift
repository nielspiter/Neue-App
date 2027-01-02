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

    private func stapel(_ liste: [Shipment]) -> [StapelPaket] { Stapel.pakete(liste) }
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

    /// Zuerst das Thema des Kopfs, danach dieselbe Folge wie auf dem bisherigen Start; nichts fehlt, nichts steht doppelt.
    func testOrderFollowsTheStart() {
        let heute = sendung("Schuhe", .outForDelivery), jacke = abholung("Jacke", frist: 6), kaffee = abholung("Kaffee", frist: 8)
        let bett = sendung("Bett", .problem), morgen = sendung("Buch", .inTransit, erwartet: 1), kabel = sendung("Kabel")
        let alle = [kabel, morgen, bett, kaffee, jacke, heute]
        XCTAssertEqual(Stapel.reihenfolge(alle), [heute, jacke, kaffee, bett, morgen, kabel])
        let pakete = stapel(alle)
        XCTAssertEqual(pakete.map(\.rolle), [.oben, .abholung, .zeile, .weitere([kaffee, morgen, kabel])])
        XCTAssertEqual(pakete.compactMap(\.sendung), [heute, jacke, bett])
        XCTAssertEqual(Set(pakete.map(\.id)).count, pakete.count)
    }

    /// Der Entwurf: eins heute, eine Abholung, drei weitere.
    func testNormalDay() {
        let schuhe = sendung("Schuhe", .outForDelivery), jacke = abholung("Jacke", frist: 6)
        let buch = sendung("Buch", .inTransit, erwartet: 1), lampe = sendung("Lampe", .inTransit, erwartet: 5), kabel = sendung("Kabel")
        XCTAssertEqual(stapel([kabel, lampe, buch, jacke, schuhe]).map(\.rolle), [.oben, .abholung, .weitere([buch, lampe, kabel])])
        XCTAssertEqual(Stapel.hinweis([buch, lampe, kabel]).rechts, Lage(text: "nächstes morgen"))
        XCTAssertEqual(Stapel.hinweis([lampe, kabel]).rechts, Lage(text: "nächstes " + day(5).shortDay))
        XCTAssertNil(Stapel.hinweis([kabel]).rechts, "kein Tag bekannt")
        // Ein einzelnes liegt selbst da, nie „1 weiteres“.
        XCTAssertEqual(stapel([kabel, jacke, schuhe]).map(\.rolle), [.oben, .abholung, .zeile])
        XCTAssertEqual(stapel([schuhe]).map(\.rolle), [.oben])
    }

    /// Wie viele Pakete es auch sind: Keins fehlt, und mehr Schichten als vorgesehen gibt es nicht.
    func testManyParcelsLoseNothing() {
        var alle: [Shipment] = []
        for i in 0..<4 { alle.append(sendung("Heute \(i)", .outForDelivery, seit: i + 1)) }
        for i in 0..<3 { alle.append(abholung("Holen \(i)", frist: i + 3)) }
        for i in 0..<3 { alle.append(sendung("Klären \(i)", .delayed, seit: i + 1)) }
        for i in 0..<5 { alle.append(sendung("Weg \(i)", .inTransit, erwartet: i + 1)) }
        for liste in [alle, Array(alle.dropFirst(4)), Array(alle.dropFirst(7)), Array(alle.dropFirst(10))] {
            for plaetze in 1...4 {
                let pakete = Stapel.pakete(liste, plaetze: plaetze)
                var ids: [UUID] = pakete.compactMap { $0.sendung?.uuid }
                if case .weitere(let rest)? = pakete.last?.rolle { ids += rest.map(\.uuid) }
                XCTAssertEqual(ids.count, liste.count)
                XCTAssertEqual(Set(ids), Set(liste.map(\.uuid)))
                XCTAssertLessThanOrEqual(pakete.count - 1, plaetze)
            }
        }
    }

    /// Was zu klären ist, verschwindet nie wortlos in „weitere Pakete“.
    func testHiddenProblemsAreNamed() {
        let bett = sendung("Bett", .problem), spiel = sendung("Spiel", .delayed), jacke = abholung("Jacke", frist: 4), kabel = sendung("Kabel")
        let worte = Stapel.hinweis([jacke, bett, spiel, kabel])
        XCTAssertEqual(worte.rechts, Lage(text: "2 zu klären", ton: .warnt))
        XCTAssertEqual(worte.unter, "1 abholbereit")
        XCTAssertEqual(Stapel.hinweis([jacke, kabel]).rechts, Lage(text: "1 abholbereit"))
    }

    func testSeveralToday() {
        let a = sendung("A", .outForDelivery, seit: 3), b = sendung("B", .outForDelivery, seit: 2), c = sendung("C", erwartet: 0, seit: 1)
        XCTAssertEqual(stapel([b, a]).compactMap(\.sendung), [a, b])
        XCTAssertEqual(stapel([b, a]).map(\.rolle), [.oben, .zeile])
        XCTAssertEqual(titel([a, b]).vorlesen, "Heute kommen 2 Pakete")
        XCTAssertEqual(titel([a]).vorlesen, "Heute kommt 1 Paket")
        XCTAssertEqual(titel([a]).text, "Heute kommt 1\u{00A0}Paket", "Zahl und Wort bleiben zusammen")
        // Nur erwartet: Die App behauptet nicht, dass es kommt.
        XCTAssertEqual(titel([c]).vorlesen, "Heute: 1 Paket")
        XCTAssertEqual(titel([a, c]).vorlesen, "Heute: 2 Pakete")
    }

    /// Unter einer großen Abholung liegt eine Schicht weniger, die nächste Abholung behält ihre eigene.
    func testPickupOnTop() {
        let a = abholung("A", frist: 2), b = abholung("B", frist: 5), c = abholung("C", frist: nil), rest = sendung("Kabel")
        let pakete = stapel([rest, c, b, a])
        XCTAssertEqual(pakete.map(\.rolle), [.oben, .abholung, .weitere([c, rest])])
        XCTAssertEqual(pakete.first?.sendung, a)
        XCTAssertEqual(titel([a, rest]).text, "A abholen")
    }

    func testOpenOnlyAndEmpty() {
        let neu = sendung("Neu", seit: 0), lampe = sendung("Lampe", .inTransit, erwartet: 5), buch = sendung("Buch", .inTransit, erwartet: 1)
        XCTAssertEqual(Stapel.reihenfolge([neu, lampe, buch]), [buch, lampe, neu], "die nächste zuoberst, „Neu“ zuunterst")
        XCTAssertEqual(stapel([neu, lampe, buch]).map(\.rolle), [.oben, .weitere([lampe, neu])])
        XCTAssertEqual(titel([neu, lampe, buch]).vorlesen, "3 Pakete offen")
        XCTAssertTrue(stapel([]).isEmpty)
        XCTAssertEqual(titel([]).text, "Nichts unterwegs")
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

    /// „noch 6 Tage“ hat sechs Felder: morgen bis zum letzten Abholtag. Am letzten Tag bleibt er allein stehen.
    func testTapeShowsAsManyDaysAsTheText() throws {
        for tage in 1...13 {
            let band = try XCTUnwrap(FristBand.make(bis: day(tage))).verbleibend
            XCTAssertEqual(band.tage.count, tage)
            XCTAssertEqual(Frist(day(tage)), .laeuft(tage))
            XCTAssertTrue(Calendar.current.isDate(try XCTUnwrap(band.tage.first), inSameDayAs: day(1)))
            XCTAssertTrue(Calendar.current.isDate(try XCTUnwrap(band.tage.last), inSameDayAs: day(tage)))
        }
        let heute = try XCTUnwrap(FristBand.make(bis: day(0))).verbleibend
        XCTAssertEqual(heute.tage.count, 1)
        XCTAssertEqual(Frist(day(0)), .letzterTag)
    }

    /// Am Ende des Bands steht immer der letzte Abholtag, „heute“ links; kein Wort berührt ein anderes.
    func testWordsUnderTheTape() {
        let kurz: [CGFloat] = [36, 18, 20, 16, 16, 18, 38]
        XCTAssertEqual(StapelRechnung.tagWorte(breiten: kurz, feld: 44), [0, 1, 2, 3, 4, 5, 6])
        // Französisch: „aujourd’hui“ und „jusqu’au ven.“ brauchen mehr als ein Feld.
        let lang: [CGFloat] = [68, 26, 26, 26, 26, 26, 82]
        XCTAssertEqual(StapelRechnung.tagWorte(breiten: lang, feld: 44), [0, 2, 3, 4, 6])
        XCTAssertEqual(StapelRechnung.tagWorte(breiten: [68, 82], feld: 44), [1], "zwei Felder: nur der letzte Tag")
        XCTAssertEqual(StapelRechnung.tagWorte(breiten: [36], feld: 44), [0])
        XCTAssertEqual(StapelRechnung.tagWorte(breiten: [], feld: 44), [])
    }

    func testStackFillsTheScreen() throws {
        let hoehe = try XCTUnwrap(StapelRechnung.fuellung(beginn: 120, leiste: 740))
        XCTAssertEqual(hoehe, 604)
        XCTAssertEqual(StapelRechnung.luft(oben: 120 + hoehe - 22, hoehe: 22, leiste: 740), 0, "„Zugestellt“ bleibt ganz über der Leiste")
        XCTAssertNil(StapelRechnung.fuellung(beginn: 120, leiste: .infinity), "noch nicht gemessen")
    }

    /// Alarmfarbe erst bei höchstens zwei Tagen.
    func testAlarmColourOnlyWhenItHurries() {
        XCTAssertFalse(Frist(day(6)).knapp)
        XCTAssertFalse(Frist(day(3)).knapp)
        for tage in 0...2 { XCTAssertTrue(Frist(day(tage)).knapp, "\(tage)") }
    }

    func testTopLineNamesStateAndCarrier() {
        XCTAssertEqual(sendung("Schuhe", .outForDelivery).stapelStand(), "mit UPS")
        XCTAssertEqual(sendung("", .outForDelivery).stapelStand(), "", "ohne Namen heißt das Paket schon wie der Dienst")
        XCTAssertEqual(sendung("Schuhe", erwartet: 0).stapelStand(), "Erwartet heute · UPS")
        XCTAssertEqual(sendung("Buch", .inTransit, erwartet: 1).stapelStand(), "Erwartet morgen · UPS")
    }

    /// Verspätung: Die Überschrift sagt rot, was ist und seit wann, das Paket nennt Namen und Dienst.
    func testDelayIsTheHeadline() {
        let bett = sendung("Bett", .delayed)
        XCTAssertEqual(titel([bett]).ton, .warnt)
        XCTAssertEqual(titel([bett]).vorlesen, "Verzögert seit " + day(-1).shortDay)
        XCTAssertEqual(bett.stapelStand(), "mit UPS")
        XCTAssertEqual(titel([sendung("Schuhe", .outForDelivery)]).ton, .normal)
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

    /// Ein Zeichen ist hier so breit wie die Schrift groß ist.
    func testNameKeepsWholeWords() {
        typealias Stufe = StapelRechnung.NamenStufe
        let stufen = [Stufe(groesse: 40, zeilen: 1), Stufe(groesse: 20, zeilen: 2)]
        func breite(_ t: String, _ g: CGFloat) -> CGFloat { CGFloat(t.count) * g }
        func stufe(_ name: String) -> Stufe? { StapelRechnung.namenStufe(name, stufen, platz: 200, breite: breite) }
        XCTAssertEqual(stufe("Lampe"), stufen[0])
        XCTAssertEqual(stufe("Bücher für Lena"), stufen[1])
        XCTAssertEqual(stufe("Reifen-Taschen"), stufen[1], "nach dem Bindestrich darf es umbrechen")
        XCTAssertNil(stufe("Weihnachtsgeschenk"), "das Wort braucht einen Trennstrich")
        XCTAssertNil(stufe("Bücher für Lena und für Tante Inge"), "drei Zeilen")
        XCTAssertEqual(StapelRechnung.zeilen("eins zwei drei", platz: 90) { CGFloat($0.count) * 10 }, 2)
    }
}
