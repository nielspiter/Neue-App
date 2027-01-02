import PhotoCore
import UIKit
import XCTest
@testable import Wortfang

/// „Heute“ in der neuen Gestaltung: Reihenfolge der Wörter, Orte mit ihrer Zahl, Platz der Frage neben dem Ding.
@MainActor
final class HeuteFragenTests: XCTestCase {
    private func wort(_ lemma: String, x: Double? = nil, y: Double? = nil) -> WordCard {
        WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "", exampleTranslation: "", translation: lemma,
                 confidence: "high", needsReview: false, due: Date(), px: x, py: y)
    }

    private func leererStand(_ runde: [WordCard]) -> Tagesstand {
        Tagesstand(runde: runde, fehlt: Set(runde.map(\.id)), genug: true, fertig: runde.isEmpty, gemacht: 0, ziel: 1, warten: 0, morgen: 2, woche: 5)
    }

    func testWordsWithoutAThingComeLast() {
        let runde = [wort("domani"), wort("mela", x: 0.5, y: 0.5), wort("grazie"), wort("pane", x: 0.2, y: 0.2)]
        let geordnet = HeuteAuswahl.geordnet(runde) { $0.lage != nil }
        XCTAssertEqual(geordnet.map(\.lemma), ["mela", "pane", "domani", "grazie"])
    }

    private func ort(_ titel: String, _ words: [WordCard]) -> SceneEntry {
        SceneEntry(title: titel, language: "it", date: Date(), photoFile: nil, starterID: nil, symbol: "photo", words: words)
    }

    /// Die Orte stehen immer in der Reihenfolge der Fotos; ihre Zahlen ergeben zusammen die Zahl im Titel, auch mit „Weitere Orte“.
    func testPlacesAddUpToTheRound() {
        let szenen = (0..<6).map { n in ort("Ort \(n)", (0...n).map { wort("w\(n)-\($0)", x: 0.5, y: 0.5) }) }
        let runde: [WordCard] = [szenen[2].words[0], szenen[0].words[0], szenen[2].words[1]]
        let orte = HeuteAuswahl.orte(runde, in: szenen)
        XCTAssertEqual(orte.map(\.titel), ["Ort 0", "Ort 2"])
        XCTAssertEqual(orte.map(\.woerter.count), [1, 2])
        let fertig = HeuteAuswahl.orte([0, 2].map { GeuebtesFoto(szene: szenen[$0], geuebt: Set(szenen[$0].words.map(\.id))) })
        XCTAssertEqual(fertig.map(\.id), orte.map(\.id), "nach der Runde dieselbe Reihenfolge")

        let vier = HeuteAuswahl.gekuerzt(HeuteAuswahl.orte(szenen.prefix(4).flatMap(\.words), in: szenen), alle: false)
        XCTAssertEqual(vier.sichtbar.count, 4)
        XCTAssertEqual(vier.rest, 0)

        let alle = HeuteAuswahl.orte(szenen.flatMap(\.words), in: szenen)
        let kurz = HeuteAuswahl.gekuerzt(alle, alle: false)
        XCTAssertEqual(kurz.sichtbar.count, 3)
        XCTAssertEqual(kurz.sichtbar.reduce(0) { $0 + $1.woerter.count } + kurz.rest, 21)
        XCTAssertEqual(HeuteAuswahl.gekuerzt(alle, alle: true).sichtbar.count, 6)
        XCTAssertEqual(HeuteAuswahl.gekuerzt(alle, alle: true).rest, 0)
        // Der gezeigte Ort ist nie hinter „Weitere Orte“ versteckt.
        XCTAssertEqual(HeuteAuswahl.gekuerzt(alle, alle: false, gezeigt: szenen[1].id).sichtbar.count, 3)
        XCTAssertEqual(HeuteAuswahl.gekuerzt(alle, alle: false, gezeigt: szenen[5].id).sichtbar.count, 6)
    }

    /// Die Dauer folgt der Wortzahl, der Knopf nennt die Auswahl, die Orte stehen in einer Zeile.
    func testRoundSaysWhatItPractises() throws {
        XCTAssertEqual([1, 3, 8, 12].map { Tagesziel.minuten(woerter: $0) }, [1, 2, 5, 8])
        XCTAssertTrue(TN("today.round.all", 8).contains("8"), "der Knopf nennt dieselbe Zahl wie der Satz")
        let ordner = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/Views")
        let heute = try String(contentsOf: ordner.appendingPathComponent("TodayView.swift"), encoding: .utf8)
        XCTAssertTrue(heute.contains("HeuteAuswahl.teil(orte, ort: ort)"))
        XCTAssertTrue(TN("today.round.some", 3).contains("3"))
        XCTAssertNotEqual(TN("today.round.some", 3), TN("today.round.all", 3), "ein Ort heißt nicht „alle“")
        let fragen = try String(contentsOf: ordner.appendingPathComponent("HeuteFragen.swift"), encoding: .utf8)
        XCTAssertTrue(fragen.contains("ScrollView(.horizontal, showsIndicators: false)"))
        XCTAssertFalse(fragen.contains("FlowLayout("), "eine zweite Zeile nähme dem Foto Höhe")
    }

    /// „Alle“ übt die ganze Runde, ein Ort nur seine Wörter; ein Ort ohne offene Wörter fällt auf „Alle“ zurück.
    func testChosenPlaceDecidesTheRound() {
        let park = ort("Park", [wort("naso", x: 0.5, y: 0.5), wort("erba", x: 0.2, y: 0.8)])
        let markt = ort("Markt", [wort("mela", x: 0.5, y: 0.5)])
        let runde: [WordCard] = [park.words[1], markt.words[0], park.words[0]]
        let orte = HeuteAuswahl.orte(runde, in: [park, markt])
        XCTAssertEqual(HeuteAuswahl.teil(orte, ort: nil), [])
        XCTAssertEqual(HeuteAuswahl.teil(orte, ort: park.id), [park.words[1].id, park.words[0].id])
        XCTAssertEqual(HeuteAuswahl.teil(orte, ort: UUID()), [])
        XCTAssertEqual(HeuteAuswahl.teil(Array(orte.prefix(1)), ort: park.id), [], "ein einziger Ort ist die ganze Runde")
        XCTAssertEqual(RundenPlan.teil(runde, nur: [markt.words[0].id]).map(\.lemma), ["mela"])
        XCTAssertEqual(RundenPlan.teil(runde, nur: []).count, 3)
        XCTAssertEqual(RundenPlan.teil(runde, nur: [UUID()]).count, 3)
    }

    /// Nach einem Ort fehlt heute genau der Rest; geschafft und gezählt ist der Tag erst mit dem letzten Ort.
    func testOnePlaceLeavesTheRestForToday() {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let store = WortSpeicher(folder: ordner)
        let jetzt = Date()
        store.addScene(title: "Park", language: "it", words: (0..<3).map { wort("p\($0)", x: 0.5, y: 0.5) }, image: nil, now: jetzt)
        store.addScene(title: "Markt", language: "it", words: (0..<5).map { wort("m\($0)", x: 0.5, y: 0.5) }, image: nil, now: jetzt)
        let runde = store.stand(language: "it", minuten: 5, now: jetzt).runde
        XCTAssertEqual(runde.count, 8)
        let orte = HeuteAuswahl.orte(runde, in: store.sceneList(language: "it"))
        let teil = RundenPlan.teil(runde, nur: HeuteAuswahl.teil(orte, ort: orte.first?.id))
        XCTAssertLessThan(teil.count, 8)
        store.beginneRunde(runde.map(\.id), language: "it", now: jetzt)
        for word in teil { store.answer(word.id, correct: true, now: jetzt) }
        let danach = store.stand(language: "it", minuten: 5, now: jetzt)
        XCTAssertFalse(danach.fertig)
        XCTAssertEqual(danach.zahl, 8 - teil.count)
        XCTAssertTrue(danach.fehlt.isDisjoint(with: Set(teil.map(\.id))))
        XCTAssertEqual(store.roundsToday(language: "it", now: jetzt), 0)
        store.beginneRunde(danach.runde.map(\.id), language: "it", now: jetzt)
        for word in danach.runde { store.answer(word.id, correct: true, now: jetzt) }
        store.finishRound(language: "it", now: jetzt)
        XCTAssertTrue(store.stand(language: "it", minuten: 5, now: jetzt).fertig)
        XCTAssertEqual(store.roundsToday(language: "it", now: jetzt), 1)
    }

    /// Wie im Entwurf: rechts unter dem Halsband, neben Gesicht und Anhänger.
    func testQuestionStandsBelowTheCollar() throws {
        let rahmen = CGSize(width: 420, height: 533)
        let feld = Bildfeld.feld(bild: CGSize(width: 716, height: 884), rahmen: rahmen, mitte: CGPoint(x: 0.56, y: 0.349))
        let punkt = FragePlatz.punkt(CGPoint(x: 0.56, y: 0.349), in: feld, rahmen: rahmen)
        let ding = FragePlatz.ding(punkt, umfang: CGSize(width: 0.24, height: 0.085), feld: feld)
        let hund = try XCTUnwrap(BeispielSzenen.szene("hund"))
        let frei = hund.freieStellen.map { Bildfeld.flaeche($0, in: feld) }
        let platz = FragePlatz.platz(punkt: punkt, ding: ding, schild: CGSize(width: 166, height: 46), rahmen: rahmen, frei: frei, andere: [])
        XCTAssertEqual(platz.minY, punkt.y + 48, accuracy: 0.5)
        XCTAssertGreaterThan(platz.minX, punkt.x)
        XCTAssertFalse(frei.contains { Schilder.stoesst($0, platz) })
    }

    /// Auch am äußersten Rand steht das Schild ganz im Foto und nie auf dem Punkt.
    func testQuestionStaysInsideThePhoto() {
        let stellen: [CGFloat] = [0, 0.02, 0.3, 0.5, 0.7, 0.98, 1]
        for hoehe in [CGFloat(240), 260, 388, 533] {
            let rahmen = CGSize(width: 375, height: hoehe)
            let feld = CGRect(origin: .zero, size: rahmen)
            let innen = feld.insetBy(dx: FragePlatz.rand - 0.5, dy: FragePlatz.rand - 0.5)
            for x in stellen {
                for y in stellen {
                    let punkt = FragePlatz.punkt(CGPoint(x: x, y: y), in: feld, rahmen: rahmen)
                    let ding = FragePlatz.ding(punkt, umfang: CGSize(width: 0.2, height: 0.2), feld: feld)
                    let platz = FragePlatz.platz(punkt: punkt, ding: ding, schild: CGSize(width: 230, height: 52), rahmen: rahmen, frei: [], andere: [])
                    XCTAssertTrue(innen.contains(platz), "\(x) \(y) \(hoehe)")
                    let kreis = CGRect(x: punkt.x - 10, y: punkt.y - 10, width: 20, height: 20)
                    XCTAssertFalse(Schilder.stoesst(kreis, platz), "\(x) \(y) \(hoehe)")
                }
            }
        }
    }

    /// Lange Fragen brechen um, statt über das Foto hinauszuragen; kein einzelnes Wort ist breiter als das Schild.
    func testLongQuestionFits() {
        let text = T("today.question.word", "die Geschwindigkeitsbegrenzung")
        let kurz = FragePlatz.mass(T("today.question"), schrift: 19, breite: 375)
        let schrift = FragePlatz.schrift(text, wunsch: 24, breite: 375)
        let lang = FragePlatz.mass(text, schrift: schrift, breite: 375)
        let font = UIFont.systemFont(ofSize: schrift, weight: .semibold)
        for wort in text.split(separator: " ") {
            let weite = (String(wort) as NSString).size(withAttributes: [.font: font]).width
            XCTAssertLessThanOrEqual(weite, lang.width - 2 * FragePlatz.innen)
        }
        XCTAssertEqual(kurz.height, 46, accuracy: 1)
        XCTAssertLessThanOrEqual(lang.width, 375 - 2 * FragePlatz.rand + 0.01)
        XCTAssertGreaterThan(lang.height, kurz.height)
    }

    // MARK: Foto unter der Uhr

    private struct Geraet {
        let rahmen: CGSize
        let uhr: CGFloat
    }

    /// iPhone SE, 15, Air, 16 Pro Max.
    private let geraete: [Geraet] = [
        Geraet(rahmen: CGSize(width: 375, height: 417), uhr: 20), Geraet(rahmen: CGSize(width: 375, height: 451), uhr: 20),
        Geraet(rahmen: CGSize(width: 393, height: 550), uhr: 59), Geraet(rahmen: CGSize(width: 420, height: 620), uhr: 68),
        Geraet(rahmen: CGSize(width: 440, height: 660), uhr: 62)
    ]
    private let bedeckt: CGFloat = 26

    /// Das Foto reicht immer bis an beide Seiten und an die weiße Fläche; oben fehlt höchstens der Streifen hinter der Uhr.
    func testPhotoCoversThePage() {
        let bilder: [CGSize] = [CGSize(width: 716, height: 884), CGSize(width: 1200, height: 1600), CGSize(width: 1365, height: 1024),
                                CGSize(width: 900, height: 2000), CGSize(width: 800, height: 800)]
        let punkte: [CGPoint?] = [nil, CGPoint(x: 0.02, y: 0.03), CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.97, y: 0.98)]
        for geraet in geraete {
            for bild in bilder {
                for oben in [CGFloat(0), 0.01, 0.1, 0.4, 1] {
                    for punkt in punkte {
                        let feld = HeuteFeld.feld(bild: bild, rahmen: geraet.rahmen, uhr: geraet.uhr, bedeckt: bedeckt, oben: oben, unten: 0.95, gefragt: punkt)
                        let wo = "\(geraet.rahmen) \(bild) \(oben)"
                        XCTAssertLessThanOrEqual(feld.minX, 0.01, wo)
                        XCTAssertGreaterThanOrEqual(feld.maxX, geraet.rahmen.width - 0.01, wo)
                        XCTAssertGreaterThanOrEqual(feld.maxY, geraet.rahmen.height - bedeckt - 0.01, wo)
                        XCTAssertLessThanOrEqual(feld.minY, geraet.uhr + 40.01, wo)
                        XCTAssertEqual(feld.width / feld.height, bild.width / bild.height, accuracy: 0.001, wo)
                    }
                }
            }
        }
    }

    /// Der Hund hat oben kaum Luft: Sein Kopf steht trotzdem ganz unter Uhr und Insel, das gefragte Halsband im freien Teil.
    func testDogStaysBelowTheClock() throws {
        let hund = try XCTUnwrap(BeispielSzenen.szene("hund"))
        let kopf = try XCTUnwrap(hund.freieStellen.first)
        let dinge: [CGRect] = hund.woerter.map { CGRect(x: $0.x - $0.w / 2, y: $0.y - $0.h / 2, width: $0.w, height: $0.h) }
        let oben = HeuteFeld.oben(frei: hund.freieStellen, dinge: dinge)
        let unten = HeuteFeld.unten(frei: hund.freieStellen, dinge: dinge)
        let halsband = CGPoint(x: 0.56, y: 0.349)
        for geraet in geraete {
            for gefragt in [halsband, nil] {
                let feld = HeuteFeld.feld(bild: CGSize(width: 716, height: 884), rahmen: geraet.rahmen, uhr: geraet.uhr, bedeckt: bedeckt, oben: oben,
                                          unten: unten, gefragt: gefragt)
                XCTAssertGreaterThanOrEqual(Bildfeld.flaeche(kopf, in: feld).minY, geraet.uhr + HeuteFeld.luftOben - 0.5)
                let punkt = Bildfeld.punkt(halsband, in: feld)
                XCTAssertLessThan(punkt.y, geraet.rahmen.height - bedeckt - 60)
            }
        }
    }

    /// Auf hohen iPhones sind die Pfoten zu sehen: Die weiße Fläche verdeckt höchstens den letzten Rand des Fotos.
    func testDogKeepsItsPaws() {
        for (rahmen, uhr) in [(CGSize(width: 420, height: 612), CGFloat(68)), (CGSize(width: 402, height: 580), CGFloat(62))] {
            let feld = HeuteFeld.feld(bild: CGSize(width: 716, height: 884), rahmen: rahmen, uhr: uhr, bedeckt: bedeckt, oben: 0.01, unten: 0.9525,
                                      gefragt: CGPoint(x: 0.56, y: 0.349))
            XCTAssertLessThanOrEqual(feld.minY + 0.98 * feld.height, rahmen.height - bedeckt)
        }
    }

    /// Dunkles Foto: kein Verlauf. Helles Foto: genug für die weiße Uhr, und nie mehr als nötig.
    func testClockShadeFollowsThePhoto() {
        XCTAssertEqual(UhrSchatten.staerke(hell: 0.3), 0)
        XCTAssertEqual(UhrSchatten.staerke(hell: 1), 0.57, accuracy: 0.001)
        XCTAssertEqual(UhrSchatten.reihen(feld: CGRect(x: 0, y: 70, width: 400, height: 500), uhr: 60), 1)
        XCTAssertEqual(UhrSchatten.reihen(feld: CGRect(x: 0, y: 0, width: 400, height: 480), uhr: 60), 3)
        XCTAssertEqual(UhrSchatten.reihen(feld: .zero, uhr: 60), 1)
        let art = UIGraphicsImageRendererFormat()
        art.scale = 1
        let bild = UIGraphicsImageRenderer(size: CGSize(width: 80, height: 240), format: art).image { kontext in
            UIColor.white.setFill()
            kontext.fill(CGRect(x: 0, y: 0, width: 80, height: 120))
            UIColor.black.setFill()
            kontext.fill(CGRect(x: 0, y: 120, width: 80, height: 120))
        }
        let werte = UhrSchatten.helligkeit(bild)
        XCTAssertEqual(werte.count, UhrSchatten.spalten * UhrSchatten.zeilen)
        XCTAssertGreaterThan(werte.first ?? 0, 0.9, "oben im Foto zuerst")
        XCTAssertLessThan(werte.last ?? 1, 0.1)
    }

    /// Genug Luft über dem Motiv: kein Streifen. Himmel und Decke ragen aus dem Foto und erzwingen keinen.
    func testStripOnlyWhenNeeded() {
        XCTAssertEqual(HeuteFeld.streifen(ganz: 295, hoehe: 569, uhr: 59, oben: 0.3), 0)
        XCTAssertGreaterThan(HeuteFeld.streifen(ganz: 485, hoehe: 569, uhr: 59, oben: 0.01), 59)
        let himmel = CGRect(x: 0, y: 0, width: 1, height: 0.3)
        XCTAssertEqual(HeuteFeld.oben(frei: [], dinge: [himmel]), 0.18, accuracy: 0.001)
        XCTAssertEqual(HeuteFeld.oben(frei: [CGRect(x: 0.3, y: 0.01, width: 0.3, height: 0.2)], dinge: [himmel]), 0.01, accuracy: 0.001)
    }

    /// Auf kleinen Dingen ist der rote Punkt kleiner, aber immer zu sehen.
    func testDotLeavesSmallThingsVisible() {
        XCTAssertEqual(FragePlatz.kreis(CGRect(x: 0, y: 0, width: 31, height: 26)), 13, accuracy: 0.01)
        XCTAssertEqual(FragePlatz.kreis(CGRect(x: 0, y: 0, width: 200, height: 300)), 20, accuracy: 0.01)
    }

    /// Für heute geschafft: je Foto ein Ort mit der Zahl seiner geübten Wörter.
    func testFinishedPhotosBecomePlaces() {
        let park = ort("Park", [wort("naso", x: 0.5, y: 0.5), wort("erba", x: 0.2, y: 0.8)])
        let markt = ort("Markt", [wort("mela", x: 0.5, y: 0.5)])
        let orte = HeuteAuswahl.orte([GeuebtesFoto(szene: park, geuebt: [park.words[1].id]), GeuebtesFoto(szene: markt, geuebt: [markt.words[0].id])])
        XCTAssertEqual(orte.map(\.titel), ["Park", "Markt"])
        XCTAssertEqual(orte.map { $0.woerter.map(\.lemma) }, [["erba"], ["mela"]])
    }

    func testTextsExist() {
        XCTAssertNotEqual(T("today.question"), "today.question")
        XCTAssertNotEqual(T("today.places.more"), "today.places.more")
        XCTAssertNotEqual(T("today.places.all"), "today.places.all")
        XCTAssertTrue(T("today.question.word", "morgen").contains("morgen"))
    }

    #if DEBUG
    func testScreenshotStates() {
        let words = (0..<14).map { wort("w\($0)", x: 0.5, y: 0.1 + Double($0) * 0.06) } + [wort("domani")]
        let szene = SceneEntry(title: "A", language: "it", date: Date(), photoFile: nil, starterID: nil, symbol: "photo", words: words)
        let stand = leererStand(Array(words.prefix(8)))
        XCTAssertEqual(HeuteProbe.fuer("", [szene], stand).stand.zahl, 8)
        XCTAssertEqual(HeuteProbe.fuer("eins", [szene], stand).stand.zahl, 1)
        XCTAssertEqual(HeuteProbe.fuer("viele", [szene], stand).stand.zahl, 12)
        XCTAssertTrue(HeuteProbe.fuer("nichts", [szene], stand).stand.fertig)
        XCTAssertTrue(HeuteProbe.fuer("leer", [szene], stand).szenen.isEmpty)
        XCTAssertEqual(HeuteProbe.fuer("ohneding", [szene], stand).vorgabe, words[14].id)
        XCTAssertEqual(HeuteProbe.fuer("rand", [szene], stand).vorgabe, words[0].id)
    }
    #endif
}
