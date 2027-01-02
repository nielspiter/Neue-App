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

    /// Die Orte folgen der Runde; ihre Zahlen ergeben zusammen die Zahl im Titel, auch mit „Weitere Orte“.
    func testPlacesAddUpToTheRound() {
        let szenen = (0..<6).map { n in ort("Ort \(n)", (0...n).map { wort("w\(n)-\($0)", x: 0.5, y: 0.5) }) }
        let runde: [WordCard] = [szenen[2].words[0], szenen[0].words[0], szenen[2].words[1]]
        let orte = HeuteAuswahl.orte(runde, in: szenen)
        XCTAssertEqual(orte.map(\.titel), ["Ort 2", "Ort 0"])
        XCTAssertEqual(orte.map(\.woerter.count), [2, 1])

        let vier = HeuteAuswahl.gekuerzt(HeuteAuswahl.orte(szenen.prefix(4).flatMap(\.words), in: szenen), alle: false)
        XCTAssertEqual(vier.sichtbar.count, 4)
        XCTAssertEqual(vier.rest, 0)

        let alle = HeuteAuswahl.orte(szenen.flatMap(\.words), in: szenen)
        let kurz = HeuteAuswahl.gekuerzt(alle, alle: false)
        XCTAssertEqual(kurz.sichtbar.count, 3)
        XCTAssertEqual(kurz.sichtbar.reduce(0) { $0 + $1.woerter.count } + kurz.rest, 21)
        XCTAssertEqual(HeuteAuswahl.gekuerzt(alle, alle: true).sichtbar.count, 6)
        XCTAssertEqual(HeuteAuswahl.gekuerzt(alle, alle: true).rest, 0)
    }

    /// Wie im Entwurf: rechts unter dem Halsband, neben Gesicht und Anhänger.
    /// Die Dauer folgt der Wortzahl, der Knopf sagt „alle“, die Orte stehen in einer Zeile.
    func testRoundSaysWhatItPractises() throws {
        XCTAssertEqual([1, 3, 8, 12].map { Tagesziel.minuten(woerter: $0) }, [1, 2, 5, 8])
        XCTAssertNotEqual(T("today.round.all"), T("today.round.start"))
        let ordner = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/Views")
        let heute = try String(contentsOf: ordner.appendingPathComponent("TodayView.swift"), encoding: .utf8)
        XCTAssertTrue(heute.contains("HeuteAuswahl.orte(stand.runde, in: probe.szenen).count > 1"))
        let fragen = try String(contentsOf: ordner.appendingPathComponent("HeuteFragen.swift"), encoding: .utf8)
        XCTAssertTrue(fragen.contains("ScrollView(.horizontal, showsIndicators: false)"))
        XCTAssertFalse(fragen.contains("FlowLayout("), "eine zweite Zeile nähme dem Foto Höhe")
    }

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

    func testTextsExist() {
        XCTAssertNotEqual(T("today.question"), "today.question")
        XCTAssertNotEqual(T("today.places.more"), "today.places.more")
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
