import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Fundwert

/// Gestaltung vom 28.12.2026: Preisspanne je Sprache, erstes Bild des Ergebnisses, Zustimmung, Stand, Aufteilen mit fehlendem Wert.
@MainActor
final class GestaltungTests: XCTestCase {
    private lazy var container: ModelContainer = {
        // swiftlint:disable:next force_try
        try! ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: FundLanguage.key)
    }

    private func use(_ language: String) { UserDefaults.standard.set(language, forKey: FundLanguage.key) }

    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(FundLanguage.resource("DemoFind", "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    private func furniture() throws -> FurnitureAppraisal {
        let url = try XCTUnwrap(FundLanguage.resource("DemoPiece", "json"))
        return try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: url))
    }

    /// Alle Leerzeichen gleich; das System mischt geschützte und schmale.
    private func glatt(_ text: String) -> String {
        String(text.map { $0.isWhitespace ? " " : $0 })
    }

    // MARK: Preisspanne

    /// Gegen das System geprüft, nicht gegen eine eigene Vorstellung: Was dort vor dem Betrag steht, steht einmal vorn, was dahinter steht,
    /// einmal hinten.
    func testTheRangeFollowsTheSystemInEveryLanguage() {
        for option in FundLanguage.options {
            use(option.id)
            for currency in ["EUR", "USD", "CHF", "PLN", "GBP"] {
                let formatter = NumberFormatter()
                formatter.numberStyle = .currency
                formatter.locale = FundLanguage.locale(option.id)
                formatter.currencyCode = currency
                formatter.maximumFractionDigits = 0
                formatter.minimumFractionDigits = 0
                for (low, high) in [(150.0, 400.0), (420, 1090), (12500, 20000)] {
                    let einzeln = [low, high].map { glatt(formatter.string(from: NSNumber(value: $0)) ?? "") }
                    let vorn = String(einzeln[0].prefix { !$0.isNumber })
                    let hinten = String(einzeln[1].reversed().prefix { !$0.isNumber }.reversed())
                    let soll = vorn + einzeln[0].dropFirst(vorn.count).dropLast(hinten.count) + "–" + einzeln[1].dropFirst(vorn.count)
                    let ist = Geld.range(PriceEstimate(low: low, typical: low, high: high, currency: currency))
                    XCTAssertEqual(glatt(ist), soll, "\(option.id) \(currency)")
                }
            }
        }
    }

    func testTheRangeInPlainSight() {
        let klein = PriceEstimate(low: 150, typical: 250, high: 400, currency: "EUR")
        for (language, soll) in [("de", "150–400 €"), ("en", "€150–400"), ("nl", "€ 150–400"), ("fr", "150–400 €"), ("pl", "150–400 €"), ("es", "150–400 €"), ("it", "150–400 €"), ("pt", "150–400 €")] {
            use(language)
            XCTAssertEqual(glatt(Geld.range(klein)), soll, language)
            XCTAssertEqual(Money.span(klein), Geld.range(klein), language)
        }
        use("en")
        XCTAssertEqual(Geld.range(PriceEstimate(low: 420, typical: 700, high: 1090, currency: "EUR")), "€420–1,090")
    }

    // MARK: Klärung

    /// „Habe nachgefragt“: Dasselbe Wort in der Notiz oder im neuen Namen ist erledigt, ein anderes nicht.
    func testAnAnsweredWordDoesNotBringTheHintBack() throws {
        var analysis = try demo()
        analysis.object = ObjectFacts(title: "Elfenbeinfigur", category: "other", material: "", maker: "", style: "", origin: "")
        analysis.marks = []
        analysis.condition.summary = ""
        let find = Find(analysis: analysis, photo: nil)
        container.mainContext.insert(find)
        XCTAssertEqual(Klaerung.fuer(find), [.species])
        find.klaerungRaw = Klaerung.freigabe(.gefragt, Klaerung.gefunden(find))
        find.notes = "Elfenbein laut Behörde ok"
        XCTAssertEqual(Klaerung.fuer(find), [])
        find.title = "Omas Elfenbeinfigur"
        XCTAssertEqual(Klaerung.fuer(find), [])
        find.notes = "Griff aus Schildpatt"
        XCTAssertEqual(Klaerung.fuer(find), [.species], "davon war nicht die Rede")
    }

    func testDutchAnimalsNeedAFur() throws {
        for (title, soll) in [("Bronzen beeld van luipaard", [Klaerung]()), ("Motorkapmascotte van Jaguar", []), ("Bontjas van luipaard", [.species]),
                              ("Jas van jaguar", [.species]), ("Vel van luipaard", [.species])] {
            var analysis = try demo()
            analysis.object = ObjectFacts(title: title, category: "other", material: "", maker: "", style: "", origin: "")
            analysis.marks = []
            analysis.condition.summary = ""
            XCTAssertEqual(Klaerung.fuer(analysis), soll, title)
        }
    }

    // MARK: Ergebnis und Stand

    private func hoehe(_ view: some View, breite: CGFloat) -> CGFloat {
        UIHostingController(rootView: view.environment(\.dynamicTypeSize, .large).frame(width: breite))
            .sizeThatFits(in: CGSize(width: breite, height: 5000)).height
    }

    /// Bildschirm 402 × 874: Statusleiste 62, Kopf 53, Fuß mit Knopf 108, dazu 12 pt Luft.
    private let frei: CGFloat = 874 - 62 - 53 - 108 - 12

    func testReproductionAndSellingFitTheFirstScreen() throws {
        let breite = 402 - 2 * Inv.edge
        for option in FundLanguage.options {
            use(option.id)
            let analysis = try demo()
            let wert = Wertblock(analysis: analysis, foto: StueckFoto(beispiel: .vase), titel: analysis.object.title,
                                 stage: .constant(Valuation.conditionStage(analysis.condition)), zeigtSchaeden: false) { EmptyView() }
            let zeilen = VStack(spacing: 0) {
                InvAbschnitt(title: T("flea.repro.medium"), dot: Inv.warn) { EmptyView() }
                InvAbschnitt(title: T("short.sell")) { EmptyView() }
            }
            let gesamt = hoehe(wert, breite: breite) + 12 + hoehe(zeilen, breite: breite)
            XCTAssertLessThanOrEqual(gesamt, frei, option.id)
        }
    }

    /// Der Hinweis steht zugeklappt ganz da und sagt weiter, dass vor dem Verkauf zu fragen ist.
    func testTheHintFitsTheFirstScreen() throws {
        let breite = 402 - 2 * Inv.edge
        for option in FundLanguage.options {
            use(option.id)
            let analysis = try demo()
            let wert = Wertblock(analysis: analysis, foto: StueckFoto(beispiel: .vase), titel: analysis.object.title,
                                 stage: .constant(Valuation.conditionStage(analysis.condition)), zeigtSchaeden: false) { EmptyView() }
            let hinweis = KlaerungBlock(gefunden: [Klaerung.Befund(art: .species)], freigabe: .constant(""), startsOpen: false)
            XCTAssertLessThanOrEqual(hoehe(wert, breite: breite) + 12 + hoehe(hinweis, breite: breite), frei, option.id)
        }
    }

    func testTheHintAndItsLinkAppearTogether() {
        let einheit = CGRect(x: 0, y: 640, width: 370, height: 130)
        XCTAssertEqual(FindDetailView.zeileDa(einheit, bis: 760, kopf: .infinity), 0, "der Satz wäre angeschnitten")
        XCTAssertEqual(FindDetailView.zeileDa(einheit, bis: 770, kopf: .infinity), 1)
    }

    func testTheStallAdviceIsThreeLines() throws {
        let breite = 402 - 2 * Inv.edge
        for option in FundLanguage.options {
            use(option.id)
            var analysis = try demo()
            analysis.value = PriceEstimate(low: 1200, typical: 1500, high: 2000, currency: "EUR")
            let item = try XCTUnwrap(analysis.checklist.first)
            let text = Valuation.fleaSatz(for: analysis, asking: 1090, call: .worthIfGenuine, pruefung: item)
            for (zeile, groesse) in [(text.satz, 15.0), (text.klein, 13.0)] {
                XCTAssertFalse(zeile.isEmpty, option.id)
                let weite = (zeile as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: groesse)]).width
                XCTAssertLessThanOrEqual(weite, breite, "\(option.id): \(zeile)")
            }
        }
    }

    func testCheckRowsFitOneScreen() throws {
        let breite = 402 - 2 * Inv.edge
        for option in FundLanguage.options {
            use(option.id)
            let analysis = try demo()
            let find = Find(analysis: analysis, photo: nil)
            container.mainContext.insert(find)
            for item in analysis.checklist {
                XCTAssertLessThanOrEqual(hoehe(CheckRow(item: item, find: find, onChange: {}), breite: breite), 110, "\(option.id): \(item.title)")
            }
        }
    }

    // MARK: Zustimmung

    func testConsentStaysComplete() {
        for option in FundLanguage.options {
            use(option.id)
            let absaetze = ZustimmungView.absaetze("OpenAI")
            XCTAssertEqual(absaetze.count, 3)
            XCTAssertTrue(absaetze[0].titel.contains("OpenAI"), option.id)
            XCTAssertTrue(absaetze[1].satz.contains("OpenAI"), option.id)
            // Vermittlungs-Dienst und Widerruf stehen weiter da.
            XCTAssertTrue(ZustimmungView.einzelheiten.contains("Cloudflare"), option.id)
            XCTAssertTrue(ZustimmungView.einzelheiten.contains(T("core.consent.control.detail")), option.id)
            let alles = absaetze.map { $0.titel + $0.satz }.joined() + ZustimmungView.einzelheiten
            XCTAssertFalse(alles.contains("%@") || alles.contains("core.consent"), option.id)
        }
    }

    // MARK: Aufteilen

    private let anna = Teilung.Person(id: "A", name: "Anna", weight: 1)
    private let bernd = Teilung.Person(id: "B", name: "Bernd", weight: 1)

    private func item(_ title: String, _ value: Double?, _ heir: String, foreign: String = "") -> Teilung.Item {
        let estimate = value.map { PriceEstimate(low: $0, typical: $0, high: $0, currency: "EUR") }
        return Teilung.Item(id: UUID(), title: title, value: estimate, heir: heir, wishes: [], fremdeWaehrung: foreign)
    }

    func testNoSettlementBeforeEveryValueIsThere() {
        for option in FundLanguage.options {
            use(option.id)
            let offen = [item("Vase", 300, "A"), item("Bild", nil, "B")]
            XCTAssertEqual(Teilung.ohneWert(offen, [anna, bernd]).map(\.title), ["Bild"])
            let text = Teilung.text(offen, [anna, bernd], currency: "EUR")
            XCTAssertTrue(text.contains(T("split.wait")) && text.contains(T("split.value.missing")), text)
            XCTAssertFalse(text.contains(Teilung.roundedText(currency: "EUR")), "kein Ausgleichsbetrag: " + text)
            let fertig = [item("Vase", 300, "A"), item("Bild", 100, "B")]
            XCTAssertTrue(Teilung.ohneWert(fertig, [anna, bernd]).isEmpty)
            XCTAssertTrue(Teilung.text(fertig, [anna, bernd], currency: "EUR").contains(Teilung.roundedText(currency: "EUR")))
        }
        // Nicht zugeteilt oder in anderer Währung sperrt nichts.
        XCTAssertTrue(Teilung.ohneWert([item("Bild", nil, ""), item("Kreuz", nil, "B", foreign: "CHF")], [anna, bernd]).isEmpty)
    }

    func testAMissingValueIsNamedAndTheShareIsStillShown() throws {
        use("de")
        let lines = Teilung.lines([item("Vase", 300, "A"), item("Bild", nil, "B")], [anna, bernd])
        let line = try XCTUnwrap(lines.last)
        XCTAssertEqual(line.missingCount, 1)
        XCTAssertEqual(Teilung.fairText(line, currency: "EUR"), T("split.fair.open", Geld.grob(line.target, currency: "EUR")))
    }

    func testTheShelfShowsTheEnteredFurnitureValue() throws {
        var chest = try furniture()
        chest.valueConfidence = "low"
        let piece = Piece(analysis: chest, photo: nil, photoCount: 1)
        container.mainContext.insert(piece)
        XCTAssertTrue(Stueckwert.von(piece).unklar)
        piece.checkedValue = 240
        XCTAssertEqual(Stueckwert.von(piece).spanne?.high, 240)
        XCTAssertTrue(Stueckwert.von(piece).eigen)
    }

    func testAFurnitureValueCanBeEntered() throws {
        use("de")
        var chest = try furniture()
        chest.valueConfidence = "low"
        let piece = Piece(analysis: chest, photo: nil, photoCount: 1)
        container.mainContext.insert(piece)
        XCTAssertNil(Teilung.item(piece).value)
        XCTAssertTrue(Teilung.item(piece).wertFehlt)
        piece.checkedValue = 240
        XCTAssertEqual(Teilung.item(piece).value?.typical, 240)
        let entry = try XCTUnwrap(Backup.decode(Backup.encode([], pieces: [piece])).pieces?.first)
        XCTAssertEqual(entry.checkedValue, 240)
        piece.checkedValue = 0
        XCTAssertNil(Teilung.item(piece).value, "gelöscht gilt wieder die Schätzung")
    }

    // MARK: Leiste

    /// Die leere Kapsel über der Leiste war die Systemleiste von `TabView`: Im Hauptbereich darf keine `UITabBar` mehr liegen.
    func testTheMainAreaHasNoSystemTabBar() throws {
        let core = AppRecipe.makeCore()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = UIHostingController(rootView: RootView(tab: .constant("collection")).environment(core)
            .environment(BadgeStore(badges: AppRecipe.badges)).modelContainer(container))
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        func leisten(_ view: UIView) -> Int { (view is UITabBar ? 1 : 0) + view.subviews.map(leisten).reduce(0, +) }
        XCTAssertEqual(leisten(window), 0)
        XCTAssertEqual(Set(RootView.reiter).count, 4)
        window.isHidden = true
    }
}
