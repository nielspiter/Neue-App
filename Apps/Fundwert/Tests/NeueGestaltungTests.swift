import SwiftUI
import XCTest
import PhotoCore
@testable import Fundwert

/// Neue Gestaltung (`LookVariant.bold`): der Umschalter, das Brett als Preis und der Hinweis auf das fehlende Foto.
@MainActor
final class NeueGestaltungTests: XCTestCase {
    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(Loeschen.ownKeys.contains(LookVariant.storageKey))
    }

    // MARK: Das Brett ist der Preis

    /// Das Stück bekommt allen Platz, den Kopf und Zeilen übrig lassen; das erste Bild ist genau voll. Ist es eng, rollt die Seite.
    func testPieceGetsTheRemainingSpace() {
        XCTAssertEqual(Brettaufteilung.buehne(ausschnitt: 620, kopf: 120, zeilen: 150), 350)
        XCTAssertEqual(Brettaufteilung.buehne(ausschnitt: 400, kopf: 160, zeilen: 200), Brettaufteilung.mindestens)
        XCTAssertEqual(Brettbuehne.stueckhoehe(platz: 2000, tiefe: 36, kante: 14), Brettbuehne.hoechstens)
        XCTAssertGreaterThan(Brettbuehne.stueckhoehe(platz: 0, tiefe: 36, kante: 14), 0)
    }

    /// Auf dem kleinsten iPhone bleibt das Stück in jeder Sprache groß, obwohl alle ersten Zeilen ganz zu sehen sind.
    func testFirstScreenOnTheSmallestPhone() throws {
        let vorher = UserDefaults.standard.string(forKey: FundLanguage.key)
        defer { UserDefaults.standard.set(vorher, forKey: FundLanguage.key) }
        let breite: CGFloat = Bildschirm.klein.width - 2 * Inv.edge
        // Statusleiste 20, Kopf 53, Fuß mit zweizeiligem Hinweis und Knopf 122.
        let ausschnitt: CGFloat = Bildschirm.klein.height - 20 - 53 - 122
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            let analysis = try demo()
            let eigene: String = Valuation.conditionStage(analysis.condition)
            let kopf: CGFloat = hoehe(Brettkopf(analysis: analysis, stage: eigene), breite)
            let zeilen = VStack(spacing: 0) {
                Brettskala(analysis: analysis, stage: eigene)
                Blaulegende(sicherheit: .medium).padding(.top, 6)
                Zustandstitel(wieFoto: true).padding(.top, 6)
                Zustandsschalter(stufen: Valuation.stufen(analysis), eigene: eigene, auswahl: .constant(eigene)).padding(.top, 6)
                InvAbschnitt(title: T("flea.repro.medium"), dot: Inv.warn) { EmptyView() }
            }
            let rest: CGFloat = hoehe(zeilen, breite) + 26
            XCTAssertGreaterThanOrEqual(ausschnitt - kopf - rest, Brettaufteilung.mindestens, option.id)
        }
    }

    /// Das Blau ist in jeder Sprache erklärt, für jede Sicherheit mit eigenen Worten; ohne Angabe gilt der Wert als unsicher.
    func testBlueIsExplainedWithItsCertainty() {
        let vorher = UserDefaults.standard.string(forKey: FundLanguage.key)
        defer { UserDefaults.standard.set(vorher, forKey: FundLanguage.key) }
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            let saetze: [String] = [Certainty.high, .medium, .low].map { Blaulegende.satz($0) }
            XCTAssertEqual(Set(saetze).count, 3, option.id)
            XCTAssertFalse(saetze.contains { $0.hasPrefix("scale.note") }, option.id)
        }
        XCTAssertEqual(Certainty(nil), .low)
    }

    /// Die beiden Antworten passen auf dem kleinsten iPhone einzeilig nebeneinander oder stehen untereinander, nie höher.
    func testAnswersStayOnOneLine() {
        let paar = Antwortpaar(nein: {}, gefragt: {})
        XCTAssertEqual(hoehe(paar, 600), 46, accuracy: 0.5)
        XCTAssertLessThanOrEqual(hoehe(paar, 311), 100.5)
    }

    /// Beim Umschalten springt nichts: Kopf und Skala sind für jeden Zustand gleich hoch.
    func testSwitchingKeepsTheLayout() throws {
        let analysis = try demo()
        for breite in [335, 380] as [CGFloat] {
            let koepfe: [CGFloat] = Valuation.stages.map { hoehe(Brettkopf(analysis: analysis, stage: $0), breite) }
            XCTAssertEqual(Set(koepfe).count, 1, "\(breite)")
            let skalen: [CGFloat] = Valuation.stages.map { hoehe(Brettskala(analysis: analysis, stage: $0), breite) }
            XCTAssertEqual(Set(skalen).count, 1, "\(breite)")
        }
    }

    /// Ist etwas mit einer Behörde zu klären, steht kein Preis da: Der Kopf bleibt gleich hoch, das Brett bleibt ohne blauen Teil, und die Seite
    /// sagt in jeder Sprache, was bis dahin fehlt.
    func testNoPriceWhileSomethingIsToBeCleared() throws {
        let analysis = try demo()
        let eigene: String = Valuation.conditionStage(analysis.condition)
        for breite in [335, 380] as [CGFloat] {
            let sonst: CGFloat = hoehe(Brettkopf(analysis: analysis, stage: eigene), breite)
            XCTAssertEqual(hoehe(Brettkopf(analysis: analysis, stage: eigene, erstKlaeren: true), breite), sonst, accuracy: 0.5, "\(breite)")
        }
        let buehne = Brettbuehne(foto: StueckFoto(image: UIImage()), analysis: analysis, stage: eigene, erstKlaeren: true)
        XCTAssertNil(buehne.teil)
        XCTAssertNotNil(Brettbuehne(foto: StueckFoto(image: UIImage()), analysis: analysis, stage: eigene).teil)
        let vorher = UserDefaults.standard.string(forKey: FundLanguage.key)
        defer { UserDefaults.standard.set(vorher, forKey: FundLanguage.key) }
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            XCTAssertEqual(KlaerungBlock.bitte.count, 2, option.id)
            XCTAssertTrue(T("clear.lead").hasPrefix(KlaerungBlock.bitte[0]), option.id)
            XCTAssertEqual(KlaerungBlock.bitte[1], T("clear.until"), option.id)
            XCTAssertNotEqual(T("clear.price"), "clear.price", option.id)
            XCTAssertFalse(T("clear.price").contains { $0.isNumber }, option.id)
        }
    }

    /// In größter Schrift gilt dieselbe Aufteilung, nur mit kleinerem Stück.
    func testLargestTypeAllowsASmallerPiece() {
        XCTAssertLessThan(Brettaufteilung.mindestensGross, Brettaufteilung.mindestens)
        XCTAssertEqual(Brettaufteilung.buehne(ausschnitt: 460, kopf: 180, zeilen: 200, mindestens: Brettaufteilung.mindestensGross), 110)
    }

    private func hoehe(_ view: some View, _ breite: CGFloat) -> CGFloat {
        UIHostingController(rootView: view.environment(\.dynamicTypeSize, .large).frame(width: breite))
            .sizeThatFits(in: CGSize(width: breite, height: 5000)).height
    }

    /// Ohne Spannen je Zustand gibt es nur den Zustand vom Foto, also keinen Schalter und keine erfundene Zahl.
    func testNoSwitchWithoutValuesPerCondition() throws {
        var analysis = try demo()
        XCTAssertEqual(Valuation.stufen(analysis).count, 3)
        analysis.valueByCondition = nil
        XCTAssertEqual(Valuation.stufen(analysis).count, 1)
        XCTAssertEqual(Valuation.range(for: analysis, stage: "very_good"), analysis.value.normalized)
    }

    /// Zahl und blauer Teil kommen aus derselben Spanne, und das Blau wandert von schlecht nach gut.
    func testBlueMovesWithTheCondition() throws {
        let analysis = try demo()
        let skala = Preisskala.zustaende(analysis)
        let teile: [Preisteil] = Valuation.stages.compactMap { skala.teil(Valuation.range(for: analysis, stage: $0)) }
        XCTAssertEqual(teile.count, 3)
        XCTAssertLessThan(teile[0].mitte, teile[1].mitte)
        XCTAssertLessThan(teile[1].mitte, teile[2].mitte)
        XCTAssertEqual(teile[1].von, 0.25, accuracy: 0.001)
    }

    /// Kleinster und größter Preis stehen in jedem Zustand unter dem Brett, nie übereinander und nie über den Rand hinaus.
    func testBothEndsOfTheRangeAreLabelled() throws {
        let analysis = try demo()
        let skala = Preisskala.zustaende(analysis)
        for breite in [335, 380] as [CGFloat] {
            for stage in Valuation.stages {
                let teil = try XCTUnwrap(skala.teil(Valuation.range(for: analysis, stage: stage)))
                let ort = Kantenpreise.orte(von: teil.von, bis: teil.bis, breite: breite, klein: 46, gross: 46)
                XCTAssertGreaterThanOrEqual(ort.klein, 0, stage)
                XCTAssertGreaterThanOrEqual(ort.gross, ort.klein + 46 + Kantenpreise.luft - 0.01, stage)
                XCTAssertLessThanOrEqual(ort.gross + 46, breite + 0.01, stage)
            }
        }
    }

    /// Die Striche stehen bündig unter den Enden des Blaus, die Zahlen mittig darunter.
    func testTicksJoinTheBlueAndItsPrices() {
        let rand = CGRect(x: 0, y: 0, width: 380, height: 11)
        let striche = Kantenstriche(von: 0.25, bis: 2.0 / 3).path(in: rand).boundingRect
        let blau = Preisteil.kanten(von: 0.25, bis: 2.0 / 3, breite: 380)
        XCTAssertEqual(striche.minX, blau.links, accuracy: 0.01)
        XCTAssertEqual(striche.maxX, blau.rechts, accuracy: 0.01)
        let ort = Kantenpreise.orte(von: 0.25, bis: 2.0 / 3, breite: 380, klein: 60, gross: 60)
        XCTAssertEqual(ort.klein + 30, blau.links, accuracy: 0.01)
        XCTAssertEqual(ort.gross + 30, blau.rechts, accuracy: 0.01)
    }

    /// Der Hinweis zur Behörde ist gegliedert, aber Wort für Wort derselbe.
    func testClearingHintKeepsEveryWord() throws {
        for option in FundLanguage.options {
            let path = try XCTUnwrap(Bundle.main.path(forResource: option.id, ofType: "lproj"), option.id)
            let text: String = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "clear.lead", value: nil, table: nil)
            XCTAssertEqual(KlaerungBlock.saetze(text).count, 2, option.id)
            XCTAssertEqual(KlaerungBlock.saetze(text).joined(separator: " "), text, option.id)
        }
    }

    func testScaleWordStaysOnTheBoard() {
        XCTAssertEqual(Spannenzeile.wort(mitte: 0.5, breite: 380, wort: 100), 140)
        XCTAssertEqual(Spannenzeile.wort(mitte: 0.05, breite: 380, wort: 100), 0)
        XCTAssertEqual(Spannenzeile.wort(mitte: 0.95, breite: 380, wort: 100), 280)
    }

    func testSwitchFillsTheRowAndBreaksOnlyAtSpaces() {
        XCTAssertEqual(Schalterreihe.breiten([100, 60, 50], breite: 300), [130, 90, 80])
        XCTAssertEqual(Schalterreihe.breiten([200, 200], breite: 300), [200, 200])
        XCTAssertEqual(Schalterreihe.breiten([], breite: 300), [])
        XCTAssertEqual(Zustandsschalter.umbrochen("stark beschädigt"), "stark\nbeschädigt")
        XCTAssertEqual(Zustandsschalter.umbrochen("gut"), "gut")
    }

    /// Auf einer schmalen Spanne wird das Stück weniger klein als bisher.
    func testPieceStaysLargerOnANarrowRange() {
        let schmal = Preisteil(von: 0.1, bis: 0.15)
        let neu: CGFloat = StueckAufBrett.faktor(schmal, stueck: 130, platz: 350, kleinste: Brettbuehne.kleinstes)
        XCTAssertEqual(neu, Brettbuehne.kleinstes)
        XCTAssertGreaterThan(neu, StueckAufBrett.faktor(schmal, stueck: 130, platz: 350))
    }

    /// Fehlt die Marke, sagt der Hinweis, dass sie gesucht wird, und nicht nur, wo.
    func testPhotoHintNamesTheMark() throws {
        let analysis = try demo()
        let mark = try XCTUnwrap(analysis.checklist.first { $0.id == "maker_mark" })
        let hint = Valuation.recommendation(for: analysis, asking: 0)
        XCTAssertEqual(hint, .takePhoto(mark.place, mark: true))
        XCTAssertEqual(hint.title, T("rec.photo.maker", mark.place))
        XCTAssertNotEqual(hint.title, T("rec.photo", mark.place))
    }

    /// Die Zeile in der neuen Gestaltung: kurzer Titel, darunter nur der Ort bis zum ersten Komma; vorgelesen wird der ganze.
    func testPhotoRowIsShort() throws {
        let wunsch = Valuation.fotowunsch(for: try demo())
        XCTAssertEqual(wunsch.titel, T("rec.photo.row.maker_mark"))
        XCTAssertEqual(wunsch.ort, "Unterseite des Fußes")
        XCTAssertTrue(wunsch.ganzerOrt.hasPrefix("Unterseite des Fußes, "))
    }

    func testPhotoRowNamesWhatIsMissing() throws {
        var item = try XCTUnwrap(demo().checklist.first)
        for id in ["maker_mark", "signature", "hallmark"] {
            item.id = id
            XCTAssertEqual(Valuation.fotowunsch(item).titel, T("rec.photo.row.\(id)"))
            XCTAssertNotEqual(Valuation.fotowunsch(item).titel, "rec.photo.row.\(id)", "Text fehlt")
        }
        item.id = "wear"
        XCTAssertEqual(Valuation.fotowunsch(item).titel, T("rec.photo.row.other"))
        item.place = ""
        XCTAssertEqual(Valuation.fotowunsch(item).ort, item.title, "ohne Ort nennt der Titel der Prüfung, worum es geht")
        item.id = "signature"
        XCTAssertEqual(Valuation.fotowunsch(item).ort, "")
    }

    /// Anderes bleibt beim allgemeinen Hinweis; ohne Ort nennt der Titel der Prüfung schon die Marke.
    func testOtherPhotosAreNotCalledMarks() throws {
        var item = try XCTUnwrap(demo().checklist.first)
        item.id = "wear"
        XCTAssertEqual(Valuation.fotohinweis(item), .takePhoto(item.place))
        item.id = "signature"
        XCTAssertEqual(Valuation.fotohinweis(item), .takePhoto(item.place, mark: true))
        item.place = ""
        XCTAssertEqual(Valuation.fotohinweis(item), .takePhoto(item.title))
    }

    // MARK: Seiten, auf denen noch etwas fehlt

    /// Die Überschrift nennt das fehlende Foto, die Zeile den Ort, und der Grund behauptet nur, was bekannt ist.
    func testOpenResultNamesTheMissingPhoto() throws {
        var analysis = try demo()
        analysis.identification = Identification(confidence: Certainty.low.rawValue, reason: "")
        let offen = OffenesErgebnis(analysis)
        XCTAssertEqual(offen.titel, T("open.title.maker_mark"))
        XCTAssertEqual(offen.grund, T("open.why.unsure"))
        XCTAssertEqual(offen.foto, Valuation.fotowunsch(for: analysis))

        analysis.identification = Identification(confidence: Certainty.high.rawValue, reason: "")
        XCTAssertEqual(OffenesErgebnis(analysis).grund, T("open.why.value"), "gut erkannt, nur ohne Preis")
    }

    func testOpenResultWithoutChecklistStillNamesAPlace() throws {
        var analysis = try demo()
        analysis.checklist = []
        let offen = OffenesErgebnis(analysis)
        XCTAssertEqual(offen.titel, T("open.title.other"))
        XCTAssertEqual(offen.foto.ort, T("open.place"))
    }

    func testOpenResultFitsEveryScreen() {
        XCTAssertEqual(OffenerKopf.hoehe(bildschirm: 667), 130)
        for schirm in [812, 852, 912, 956] as [CGFloat] {
            let hoehe: CGFloat = OffenerKopf.hoehe(bildschirm: schirm)
            XCTAssertGreaterThanOrEqual(hoehe, 180, "\(schirm)")
            XCTAssertLessThanOrEqual(hoehe, 300, "\(schirm)")
        }
    }

    /// Einzahl, Mehrzahl und leer; wo die Namen bleiben, steht immer dabei.
    func testEmptySplitCountsThePieces() {
        for anzahl in [0, 1, 6] {
            XCTAssertTrue(TeilungAnfang.satz(anzahl: anzahl).hasSuffix(T("split.names.private")), "\(anzahl)")
        }
        XCTAssertTrue(TeilungAnfang.satz(anzahl: 0).hasPrefix(T("split.empty")))
        XCTAssertTrue(TeilungAnfang.satz(anzahl: 1).hasPrefix(TZ("split.open.count", 1, 1)))
        XCTAssertTrue(TeilungAnfang.satz(anzahl: 6).contains("6"))
        XCTAssertNotEqual(TZ("split.open.count", 1, 1), "split.open.count.one", "Text fehlt")
    }
}
