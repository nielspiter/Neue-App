import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Fundwert

/// Nachprüfung vom 28.12.2026: keine Beispiele als eigenes Ergebnis, Klärung vor dem Verkauf, offene Stücke beim Aufteilen, genaue Beträge.
@MainActor
final class NachpruefungTests: XCTestCase {
    private lazy var container: ModelContainer = {
        // swiftlint:disable:next force_try
        try! ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()
    private let suite = "nachpruefung"
    private lazy var leer: UserDefaults = UserDefaults(suiteName: suite)!

    override func tearDown() async throws {
        leer.removePersistentDomain(forName: suite)
        UserDefaults.standard.removeObject(forKey: FundLanguage.key)
        _ = AppRecipe.makeCore()
    }

    private func use(_ language: String) { UserDefaults.standard.set(language, forKey: FundLanguage.key) }

    private func demo(_ low: Double = 0, _ high: Double = 0, currency: String = "EUR", confidence: String = "medium") throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        var analysis = try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
        if high > 0 {
            analysis.value = PriceEstimate(low: low, typical: (low + high) / 2, high: high, currency: currency)
            analysis.valueConfidence = confidence
        }
        return analysis
    }

    private func furniture() throws -> FurnitureAppraisal {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPiece", withExtension: "json"))
        return try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: url))
    }

    /// Ein Stück ohne besondere Merkmale.
    private func plain(_ title: String, category: String = "other", material: String = "") throws -> AntiqueAnalysis {
        var analysis = try demo(40, 60)
        analysis.object = ObjectFacts(title: title, category: category, material: material, maker: "", style: "", origin: "")
        analysis.marks = []
        analysis.condition.summary = ""
        return analysis
    }

    private func makeFind(_ analysis: AntiqueAnalysis, title: String? = nil, photo: Data? = nil) -> Find {
        let find = Find(analysis: analysis, photo: photo)
        if let title { find.title = title }
        container.mainContext.insert(find)
        return find
    }

    // MARK: Weniger Antippen am Stand, schon erfasstes Stück

    /// Am Stand wird das erste Foto gleich ausgewertet; mit Marke erst nach dem zweiten. Sonst entscheidet weiter der Mensch.
    func testFleaMarketAnalysesTheFirstPhotoUnlessTheMarkIsWanted() {
        let answers = OnboardingAnswers()
        XCTAssertTrue(AppRecipe.scanConfig(answers: answers, askingPrice: 45).autoAnalyzeAfterFirstShot)
        let withMark = AppRecipe.scanConfig(answers: answers, askingPrice: 45, withMark: true)
        XCTAssertFalse(withMark.autoAnalyzeAfterFirstShot)
        XCTAssertEqual(withMark.extraShots.count, 1, "nach dem zweiten Foto geht es von selbst weiter")
        XCTAssertFalse(AppRecipe.scanConfig(answers: answers).autoAnalyzeAfterFirstShot)
        XCTAssertFalse(AppRecipe.scanConfig(answers: answers, markLookup: true).autoAnalyzeAfterFirstShot)
    }

    private func photo(_ name: String) throws -> UIImage { try XCTUnwrap(ScreenshotSupport.demoPhoto(name).flatMap(UIImage.init(data:))) }

    /// Ausschnitt in Anteilen, wie eine leicht versetzte oder nähere zweite Aufnahme.
    private func part(_ image: UIImage, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat) throws -> Data {
        let source = try XCTUnwrap(image.cgImage)
        let width = CGFloat(source.width), height = CGFloat(source.height)
        let cut = try XCTUnwrap(source.cropping(to: CGRect(x: x * width, y: y * height, width: size * width, height: size * height)))
        return try XCTUnwrap(UIImage(cgImage: cut).jpegData(compressionQuality: 0.7))
    }

    func testSamePieceIsRecognisedAgainWithItsOldValue() throws {
        let vase = try photo("demo-vase"), analysis = try plain("Alte Vase", category: "glass")
        let find = makeFind(analysis, photo: try part(vase, 0, 0, 0.94))
        let candidates = Bekannt.kandidaten([find], fuer: analysis)
        XCTAssertEqual(Bekannt.suche(try part(vase, 0, 0, 0.94), in: candidates), find.id, "dasselbe Foto")
        XCTAssertEqual(Bekannt.suche(try part(vase, 0.04, 0.03, 0.94), in: candidates), find.id, "leicht verschoben")
        XCTAssertEqual(Bekannt.suche(try part(vase, 0.05, 0.05, 0.9), in: candidates), find.id, "etwas näher")
        XCTAssertFalse(Stueckwert.von(find).text.isEmpty)
    }

    func testOtherPiecesAreNotMistakenForAKnownOne() throws {
        let names = ["demo-vase", "demo-krug", "demo-lampe", "demo-uhr", "demo-kamera", "demo-stuhl", "demo-auto"]
        let photos = try names.map { try part(photo($0), 0, 0, 1) }
        for (index, own) in photos.enumerated() {
            let others = photos.enumerated().filter { $0.offset != index }.map { Bekannt.Kandidat(id: UUID(), foto: $0.element) }
            XCTAssertNil(Bekannt.suche(own, in: others), names[index])
        }
    }

    /// Andere Art, unpassender Wert oder nur ein Beispiel: wird gar nicht erst verglichen.
    func testOnlyMatchingOwnPiecesAreCompared() throws {
        let picture = try part(photo("demo-vase"), 0, 0, 1), analysis = try plain("Vase", category: "glass")
        XCTAssertTrue(Bekannt.kandidaten([makeFind(try plain("Uhr", category: "clock_watch"), photo: picture)], fuer: analysis).isEmpty)
        var valuable = analysis
        valuable.value = PriceEstimate(low: 900, typical: 1_000, high: 1_200, currency: "EUR")
        XCTAssertTrue(Bekannt.kandidaten([makeFind(valuable, photo: picture)], fuer: analysis).isEmpty)
        let example = makeFind(analysis, photo: picture)
        example.beispiel = true
        XCTAssertTrue(Bekannt.kandidaten([example], fuer: analysis).isEmpty)
    }

    // MARK: N1 Beispiel nie als eigenes Ergebnis

    func testWithoutTheServiceThereIsNoExampleResult() {
        XCTAssertNil(Beispiel.daten("DemoFind", defaults: leer))
        XCTAssertNil(Beispiel.daten("DemoPiece", defaults: leer))
        XCTAssertFalse(AppRecipe.makeCore(defaults: leer).analysis.isDemo, "sonst wird das Beispiel als eigenes Ergebnis gesichert")
        XCTAssertFalse(FurnitureRecipe.makeCore(defaults: leer).analysis.isDemo)
        for option in FundLanguage.options {
            use(option.id)
            let text = T("core.error.notConfigured")
            XCTAssertFalse(text.isEmpty || text == "core.error.notConfigured", option.id)
        }
    }

    func testAnalysisWithoutAddressFailsInsteadOfInventing() async {
        let client = AnalysisClient(appID: "antique", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Beispiel.daten("DemoFind", defaults: leer))
        do {
            _ = try await client.analyze(AntiqueAnalysis.self, imagesJPEG: [Data([1])], context: [:])
            XCTFail("ohne Adresse darf kein Ergebnis kommen")
        } catch {}
    }

    func testSavedExamplesAreMarkedInEveryLanguageAndCountNowhere() throws {
        let context = container.mainContext
        XCTAssertGreaterThan(Beispiel.kennungen.count, 40)
        var finds: [Find] = [], pieces: [Piece] = []
        for option in FundLanguage.options {
            use(option.id)
            let one = try XCTUnwrap(FundLanguage.resource("DemoFind", "json")), two = try XCTUnwrap(FundLanguage.resource("DemoPiece", "json"))
            finds.append(makeFind(try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: one))))
            let piece = Piece(analysis: try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: two)), photo: nil, photoCount: 1)
            context.insert(piece)
            pieces.append(piece)
        }
        // Dasselbe Porzellan mit eigener Begründung ist eine echte Einschätzung.
        var real = try demo(100, 200)
        real.valueBasis = "Vergleichbare Kannen brachten bei Auktionen ähnliche Beträge."
        let own = makeFind(real)
        XCTAssertEqual(Beispiel.markiere(context: context, defaults: leer), finds.count + pieces.count)
        XCTAssertTrue(finds.allSatisfy(\.beispiel) && pieces.allSatisfy(\.beispiel))
        XCTAssertFalse(own.beispiel)

        use("de")
        let sum = Valuation.totals(of: finds + [own])
        XCTAssertEqual(sum.count, 1)
        XCTAssertEqual(sum.exampleCount, finds.count)
        XCTAssertEqual(sum.high, 200)
        XCTAssertEqual(Selling.summary(of: pieces).example, pieces.count)
        XCTAssertEqual(Selling.summary(of: pieces).count, 0)
        XCTAssertEqual(Teilung.items(finds: finds + [own], pieces: pieces).map(\.id), [own.id])
        XCTAssertNil(Valuation.priceCall(for: finds[0]))
        XCTAssertEqual(Valuation.valueLine(for: finds[0]), T("export.example"))
        XCTAssertEqual(Valuation.rowValue(finds[0]).note, T("row.example"))
        XCTAssertNil(Valuation.nextUp(finds))
        let row = Valuation.csv(of: [finds[0]]).components(separatedBy: "\n")[1]
        XCTAssertTrue(row.contains(T("export.example")) && !row.contains(Money.plain(finds[0].analysis!.value.normalized.high)), row)
    }

    func testARealAssessmentReplacesTheExample() throws {
        let find = makeFind(try demo())
        find.beispiel = true
        find.apply(try demo(100, 200))
        XCTAssertFalse(find.beispiel)
        XCTAssertEqual(Valuation.totals(of: [find]).count, 1)
    }

    // MARK: N2 Datenschutz-Angaben der App

    func testPrivacyFileNamesBothReasonsAndTheDeviceID() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        var reasons: [String: [String]] = [:]
        for type in types {
            reasons[type["NSPrivacyAccessedAPIType"] as? String ?? ""] = type["NSPrivacyAccessedAPITypeReasons"] as? [String]
        }
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
        let data = try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]]).compactMap { $0["NSPrivacyCollectedDataType"] as? String }
        XCTAssertEqual(Set(data), ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID",
                                   "NSPrivacyCollectedDataTypeOtherUserContent"], "eigene Angaben und Fragen werden gesendet")
        for entry in try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]]) {
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        }
    }

    // MARK: N3 Vor dem Verkauf klären

    func testProtectedPiecesWeaponsAndSymbolsAreFoundInAllLanguages() throws {
        let cases: [(String, Klaerung)] = [
            ("Elfenbeinschnitzerei um 1900", .species), ("Carved ivory figure", .species), ("Figurine en ivoire", .species),
            ("Figura de marfil", .species), ("Statuetta in avorio", .species), ("Estatueta de marfim", .species),
            ("Ivoren beeld, ivoor", .species), ("Figurka, kość słoniowa", .species), ("Dose aus Schildpatt", .species),
            ("Peigne en écaille de tortue", .species), ("Brazilian rosewood box", .species),
            ("Offizierssäbel, Säbel mit Scheide", .weapon), ("Jagdgewehr", .weapon), ("Old bayonet", .weapon), ("Épée d'officier", .weapon),
            ("Pistola antigua", .weapon), ("Fucile da caccia", .weapon), ("Espingarda antiga", .weapon), ("Zwaard met schede", .weapon),
            ("Szabla oficerska", .weapon),
            ("Abzeichen mit Hakenkreuz", .symbol), ("Medal with swastika", .symbol), ("Insigne à croix gammée", .symbol),
            ("Insignia con esvástica", .symbol), ("Medaglia con svastica", .symbol), ("Emblema com suástica", .symbol),
            ("Speld met hakenkruis", .symbol), ("Odznaka ze swastyką", .symbol)
        ]
        for (title, expected) in cases {
            XCTAssertEqual(Klaerung.fuer(try plain(title)), [expected], title)
        }
    }

    func testOrdinaryPiecesStayFree() throws {
        for title in ["Elfenbeinfarbene Vase", "Vase, ivory coloured glaze", "Service couleur ivoire", "Vaso color avorio", "Jarrón color marfil",
                      "Büchse aus Blech", "Bras et armes de chaise", "Armadio in noce", "Armario de roble", "Spanische Nazionale-Flasche", "Granatbrosche",
                      "Karabinerhaken", "Schildkröte aus Bronze"] {
            XCTAssertEqual(Klaerung.fuer(try plain(title)), [], title)
        }
        XCTAssertEqual(Klaerung.fuer(try demo()), [], "Meissen mit gekreuzten Schwertern ist keine Waffe")
        XCTAssertEqual(Klaerung.fuer(try furniture()), [])
        XCTAssertEqual(Klaerung.fuer(try plain("Schlachtengemälde mit Schwert", category: "painting")), [], "nur dargestellt")
    }

    func testNothingIsSoldBeforeItIsCleared() throws {
        use("de")
        var ivory = try plain("Elfenbeinfigur")
        ivory.selling.note = "Gut im Auktionshaus zu verkaufen."
        XCTAssertEqual(Valuation.sellText(ivory), T("clear.lead"))
        XCTAssertEqual(Valuation.listingText(for: ivory), T("clear.lead"))
        XCTAssertEqual(Valuation.auctionInquiry(for: ivory), T("clear.lead"))
        XCTAssertEqual(Valuation.priceCall(for: ivory, price: 5), .unclear, "kein Kaufrat")
        // Auch die eigene Angabe und das Feld der KI zählen.
        let box = makeFind(try plain("Dose"))
        XCTAssertEqual(Klaerung.fuer(box), [])
        box.ownerFacts = "Einlagen aus Elfenbein"
        XCTAssertEqual(Klaerung.fuer(box), [.species])
        XCTAssertTrue(BerichtSeiten.facts(box).contains { $0.label == T("clear.title") })
        var flagged = try plain("Dose")
        flagged.clarify = ["banned_symbol", "etwas Neues"]
        XCTAssertEqual(Klaerung.fuer(flagged), [.symbol])
        var chest = try furniture()
        chest.clarify = ["protected_species"]
        XCTAssertEqual(Selling.listingText(chest, measurements: Measurements(width: 0, height: 0, depth: 0), ownMaker: "", ownNote: ""), T("clear.lead"))
    }

    func testTheHintNeverClaimsWhatIsAllowed() {
        let claims = ["ist erlaubt", "ist verboten", "is allowed", "is forbidden", "is illegal", "est interdit", "está prohibid", "è vietat", "is verboden", "jest zakazan"]
        for option in FundLanguage.options {
            use(option.id)
            let texts = Klaerung.allCases.map(\.text) + [T("clear.lead"), T("clear.flea"), T("clear.always")] + AntiqueGuide.clear.sections.prefix(4).map { $0.1 }
            XCTAssertEqual(AntiqueGuide.clear.sections.count, 5)
            for text in texts {
                XCTAssertFalse(text.isEmpty || text.hasPrefix("clear.") || text.hasPrefix("guide."), option.id)
                for claim in claims { XCTAssertFalse(text.localizedCaseInsensitiveContains(claim), "\(option.id): \(text)") }
            }
        }
        XCTAssertTrue(AntiqueGuide.all.contains(.clear))
    }

    // MARK: 28.12., zweite Runde

    /// Die 24 Beispiele, die Liste und KI vorher übersehen haben, und Entsprechungen in anderen Sprachen.
    func testOverlookedPiecesNowGetTheHint() throws {
        let cases: [(String, Klaerung)] = [
            ("Ozelot-Pelzmantel", .species), ("Leopardenfell", .species), ("Leopard skin rug", .species), ("Handtasche aus Krokodilleder", .species),
            ("Kette aus roter Koralle", .species), ("Schildkrötenpanzer", .species), ("Pottwalzahn mit Gravur", .species), ("Caixa em tartaruga", .species),
            ("Pájaro disecado", .species), ("Uccello impagliato", .species), ("Opgezette vogel", .species), ("Wypchany ptak", .species),
            ("Pássaro embalsamado", .species), ("Crocodile leather handbag", .species), ("Collier de corail rouge", .species),
            ("Römische Fibel", .culture), ("Römische Öllampe", .culture), ("Etruskische Vase", .culture), ("Uschebti", .culture), ("Amphore", .culture),
            ("Römische Münze", .culture), ("Russische Ikone", .culture), ("Roman coin", .culture), ("Monnaie romaine", .culture),
            ("Moneda romana", .culture), ("Moneta romana", .culture), ("Romeinse munt", .culture), ("Moneta rzymska", .culture),
            ("Moeda romana", .culture), ("Icône russe", .culture),
            ("Granathülse", .weapon), ("Obus gravé", .weapon), ("Jachtgeweer", .weapon), ("Eisernes Kreuz 1939", .symbol),
            // Die neun aus der Prüfung nach Runde 2 und Entsprechungen.
            ("Vorderlader", .weapon), ("Hirschfänger", .weapon), ("Samurai katana", .weapon), ("Stahlhelm mit SS-Emblem", .symbol),
            ("Stuffed pheasant", .species), ("Manteau de fourrure en léopard", .species), ("Bontjas van luipaard", .species),
            ("Abrigo de piel de jaguar", .species), ("Casaco de pele de onça", .species), ("Casaco de pele de jaguar", .species),
            ("Römische Lampe, Stil Empire", .culture)
        ]
        for (title, expected) in cases {
            XCTAssertEqual(Klaerung.fuer(try plain(title)), [expected], title)
        }
        // Eine Ikone ist oft als Gemälde eingeordnet.
        XCTAssertEqual(Klaerung.fuer(try plain("Ikone", category: "painting")), [.culture])
        var flagged = try plain("Dose")
        flagged.clarify = ["cultural_property"]
        XCTAssertEqual(Klaerung.fuer(flagged), [.culture])
    }

    func testFalseAlarmsAreGone() throws {
        for title in ["Kaffeekanne mit Pistolengriff", "Gewehrschrank", "Griff in Elfenbeinoptik", "Dose, Schildpatt-Imitat", "Faux ivory box",
                      "Schildpattkatze", "Fusil à aiguiser", "Spielzeuggewehr", "Keramische schildpad", "Zwaardlelies, schilderij",
                      "Kein Elfenbein", "Griff aus Bein, kein Elfenbein", "Not ivory", "Elfenbeinfarbene Vase", "Degenknauf-Lampe",
                      "Römisches Glas, Murano-Stil", "Roman policier", "Designikone der 60er", "Bronze-Lampe im römischen Stil", "Lampe de style romain", "Lampada in stile romano",
                      "Roman style lamp", "Vase im etruskischen Stil", "Ikone der Popkultur", "Fusil jouet en bois", "Fusil d'enfant", "Silbermünze 1974"] {
            XCTAssertEqual(Klaerung.fuer(try plain(title)), [], title)
        }
        // Die Beispielstücke bleiben in allen Sprachen ohne Hinweis.
        for option in FundLanguage.options {
            for (name, isFurniture) in [("DemoFind", false), ("DemoPiece", true)] {
                guard let url = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: nil, localization: option.id) else { continue }
                let data = try Data(contentsOf: url)
                let hits = isFurniture ? Klaerung.fuer(try JSONDecoder().decode(FurnitureAppraisal.self, from: data))
                    : Klaerung.fuer(try JSONDecoder().decode(AntiqueAnalysis.self, from: data))
                XCTAssertEqual(hits, [], name + " " + option.id)
            }
        }
        // Verneint wird nur das direkt genannte Material.
        XCTAssertEqual(Klaerung.fuer(try plain("Kein Kunststoff, echtes Elfenbein")), [.species])
        XCTAssertEqual(Klaerung.fuer(try plain("Elfenbein, kein Imitat")), [.species])
    }

    /// Auch ohne Treffer steht der Satz an jedem Verkaufsweg; er ist in allen acht Sprachen da und führt zum Leitfaden.
    func testAPieceWithoutAnyHitStillShowsTheFixedSentence() throws {
        var texts = Set<String>()
        for option in FundLanguage.options {
            use(option.id)
            let text = T("clear.always")
            XCTAssertGreaterThan(text.count, 60, option.id)
            XCTAssertNotEqual(text, "clear.always")
            texts.insert(text)
            for key in ["clear.no", "clear.asked", "clear.undo", "clear.lifted.no", "clear.lifted.asked", "clear.sell.open"] { XCTAssertNotEqual(T(key), key, option.id) }
        }
        XCTAssertEqual(texts.count, 8)
        XCTAssertEqual(Klaerung.fuer(try plain("Vase")), [])
    }

    func testTheFixedSentenceIsDrawn() {
        let renderer = ImageRenderer(content: VerkaufHinweis().frame(width: 320))
        XCTAssertGreaterThan(renderer.uiImage?.size.height ?? 0, 60)
    }

    func testTheOwnerCanLiftTheHintAndTakeItBack() throws {
        use("de")
        var ivory = try plain("Elfenbeinfigur")
        ivory.clarify = ["protected_species"]
        ivory.selling.bestChannel = "keep"
        ivory.selling.note = ""
        ivory.appraisal.recommended = false
        let find = makeFind(ivory)
        XCTAssertEqual(Klaerung.fuer(find), [.species])
        XCTAssertEqual(Valuation.listingText(for: ivory, klaerung: Klaerung.fuer(find)), T("clear.lead"))
        for antwort in [Klaerung.Antwort.nein, .gefragt] {
            find.klaerungRaw = Klaerung.freigabe(antwort, Klaerung.gefunden(find))
            XCTAssertEqual(Klaerung.fuer(find), [])
            XCTAssertEqual(Klaerung.gefunden(find).map(\.art), [.species], "der Hinweis bleibt klein stehen")
            XCTAssertEqual(Klaerung.antwort(find.klaerungRaw), antwort)
            let text = Valuation.listingText(for: ivory, klaerung: Klaerung.fuer(find))
            XCTAssertTrue(text.contains("Elfenbeinfigur"), text)
            XCTAssertFalse(text.contains(T("clear.lead")))
            XCTAssertTrue(Valuation.auctionInquiry(for: ivory, klaerung: []).contains("Elfenbeinfigur"))
            XCTAssertTrue(BerichtSeiten.facts(find).contains { $0.value == antwort.text }, "im Bericht steht die eigene Angabe")
        }
        // Die KI nennt bei einem Hinweis keinen Weg: daraus wird kein „behalten“.
        XCTAssertTrue(Valuation.ohneVerkaufsweg(ivory))
        XCTAssertTrue(Valuation.sellText(ivory, klaerung: []).hasPrefix(T("clear.sell.open")))
        // Eine neue Gruppe ist nicht mit aufgehoben.
        find.ownerFacts = "mit Hakenkreuz"
        XCTAssertEqual(Klaerung.fuer(find), [.symbol])
        find.ownerFacts = ""
        // Die Antwort bleibt in der Sicherung erhalten.
        let entry = try XCTUnwrap(Backup.decode(Backup.encode([find])).finds.first)
        XCTAssertEqual(entry.klaerungRaw, find.klaerungRaw)
        find.klaerungRaw = ""
        XCTAssertEqual(Klaerung.fuer(find), [.species], "zurückgenommen")
    }

    /// Meldet die KI die Gruppe erst mit der Antwort auf eine Frage, steht der Hinweis danach am Stück.
    func testAnAnswerBringsTheHintToThePiece() throws {
        use("de")
        let find = makeFind(try plain("Stab"))
        XCTAssertEqual(Klaerung.fuer(find), [])
        var reply = try plain("Stab")
        reply.answer = "Frage vor einem Verkauf bei der zuständigen Behörde nach."
        reply.selling.note = "nicht übernehmen"
        Klaerung.ergaenze(find, aus: reply)
        XCTAssertEqual(Klaerung.fuer(find), [], "ohne Meldung bleibt alles")
        reply.clarify = ["weapon", "etwas Neues"]
        Klaerung.ergaenze(find, aus: reply)
        XCTAssertEqual(Klaerung.fuer(find), [.weapon])
        XCTAssertNotEqual(find.analysis?.selling.note, "nicht übernehmen", "die Einschätzung selbst bleibt")
        XCTAssertEqual(Valuation.listingText(for: try XCTUnwrap(find.analysis), klaerung: Klaerung.fuer(find)), T("clear.lead"))
        // Aufgehoben bleibt aufgehoben, wenn die nächste Antwort nur dasselbe meldet.
        find.klaerungRaw = Klaerung.freigabe(.gefragt, Klaerung.gefunden(find))
        Klaerung.ergaenze(find, aus: reply)
        XCTAssertEqual(Klaerung.fuer(find), [])
        reply.clarify = ["weapon", "protected_species"]
        Klaerung.ergaenze(find, aus: reply)
        XCTAssertEqual(Klaerung.fuer(find), [.species])
    }

    func testALiftedHintReturnsWithNewEvidenceForTheSameGroup() throws {
        let find = makeFind(try plain("Kamm aus Schildpatt"))
        let lifted = Klaerung.freigabe(.nein, Klaerung.gefunden(find))
        find.klaerungRaw = lifted
        find.notes = "steht im Flur"
        XCTAssertEqual(Klaerung.fuer(find), [], "andere Notizen ändern nichts")
        find.notes = "Griff aus Elfenbein"
        XCTAssertEqual(Klaerung.fuer(find), [.species], "neuer Beleg")
        find.notes = ""
        find.ownerFacts = "doch echtes Schildpatt"
        XCTAssertEqual(Klaerung.fuer(find), [.species], "dasselbe Wort noch einmal")
        find.ownerFacts = ""
        XCTAssertEqual(Klaerung.fuer(find), [])
        // Eine neue Einschätzung meldet die Gruppe noch einmal: Die alte Antwort gilt dafür nicht mehr.
        var again = try plain("Kamm aus Schildpatt")
        again.clarify = ["protected_species"]
        find.apply(again)
        XCTAssertEqual(Klaerung.fuer(find), [.species])
        find.klaerungRaw = Klaerung.freigabe(.nein, Klaerung.gefunden(find))
        XCTAssertEqual(Klaerung.fuer(find), [])
        find.apply(again)
        XCTAssertEqual(Klaerung.fuer(find), [.species], "auch wenn die KI sie schon vorher gemeldet hatte")
        // Beim Möbel zählt der Name nach dem Sichern nicht doppelt.
        var chest = try furniture()
        chest.piece.title = "Kommode mit Elfenbein"
        let piece = Piece(analysis: chest, photo: nil, photoCount: 1)
        container.mainContext.insert(piece)
        piece.klaerungRaw = Klaerung.freigabe(.nein, Klaerung.gefunden(chest))
        XCTAssertEqual(Klaerung.fuer(piece), [])
        piece.ownNote = "Knöpfe aus Elfenbein"
        XCTAssertEqual(Klaerung.fuer(piece), [.species])
    }

    func testTheFurnitureListingComesBackToo() throws {
        use("de")
        var chest = try furniture()
        chest.clarify = ["protected_species"]
        chest.listing.title = ""
        chest.listing.description = ""
        let piece = Piece(analysis: chest, photo: nil, photoCount: 1)
        container.mainContext.insert(piece)
        XCTAssertEqual(Klaerung.fuer(piece), [.species])
        piece.klaerungRaw = Klaerung.freigabe(.nein, Klaerung.gefunden(piece))
        let text = Selling.listingText(chest, measurements: piece.measurements, ownMaker: "", ownNote: "", klaerung: Klaerung.fuer(piece))
        XCTAssertTrue(text.contains(chest.piece.title), text)
        let entry = try XCTUnwrap(Backup.decode(Backup.encode([], pieces: [piece])).pieces?.first)
        XCTAssertEqual(entry.klaerungRaw, piece.klaerungRaw)
    }

    func testNoAuctionHouseWhileSomethingIsOpen() throws {
        var ivory = try plain("Elfenbeinfigur")
        ivory.appraisal.recommended = true
        XCTAssertTrue(Valuation.appraisalAdvised(ivory))
        XCTAssertFalse(Valuation.nenntGutachter(ivory, klaerung: Klaerung.fuer(ivory)))
        XCTAssertTrue(Valuation.nenntGutachter(ivory, klaerung: []))
    }

    func testTheFurnitureExampleHasNoCurrencyInTheTable() throws {
        let piece = Piece(analysis: try furniture(), photo: nil, photoCount: 1)
        container.mainContext.insert(piece)
        let currency = "\"" + (try XCTUnwrap(piece.analysis)).value.asIs.currency + "\""
        XCTAssertTrue(Selling.exportCSV([piece]).contains(currency))
        piece.beispiel = true
        XCTAssertFalse(Selling.exportCSV([piece]).contains(currency))
    }

    // MARK: N4 Aufteilen mit offenen Stücken

    private let anna = Teilung.Person(id: "A", name: "Anna", weight: 1)
    private let bernd = Teilung.Person(id: "B", name: "Bernd", weight: 1)

    private func item(_ title: String, _ value: Double?, _ heir: String, foreign: String = "") -> Teilung.Item {
        let estimate = value.map { PriceEstimate(low: $0, typical: $0, high: $0, currency: "EUR") }
        return Teilung.Item(id: UUID(), title: title, value: estimate, heir: heir, wishes: [], fremdeWaehrung: foreign)
    }

    func testAnUnclearPaintingKeepsTheSplitOpen() {
        use("de")
        let items = [item("Vase", 200, "A"), item("Uhr", 200, "B"), item("Gemälde", nil, "B")]
        let text = Teilung.text(items, [anna, bernd], currency: "EUR")
        XCTAssertTrue(text.contains("Gemälde: noch ohne Wert, bei Bernd"), text)
        XCTAssertFalse(text.contains(T("split.even")), text)
        XCTAssertTrue(text.contains(T("split.wait")), "ohne Wert gibt es noch keinen Ausgleich: " + text)
        XCTAssertFalse(Teilung.isComplete(items, [anna, bernd]))
        XCTAssertEqual(Teilung.evenText(Array(items.prefix(2)), [anna, bernd]), T("split.even"))
        XCTAssertEqual(Teilung.evenText([items[0], items[1], item("Teller", 20, "")], [anna, bernd]), T("split.even.open"), "noch nicht zugeteilt")
    }

    func testOnlyOpenPiecesMeanUnknownAndNotZero() {
        use("de")
        let items = [item("Vase", 200, "A"), item("Gemälde", nil, "B")]
        XCTAssertEqual(Teilung.lines(items, [anna, bernd]).last?.openCount, 1)
        let text = Teilung.text(items, [anna, bernd], currency: "EUR")
        XCTAssertTrue(text.contains(T("split.value.missing")), text)
        XCTAssertNil(text.range(of: "(^|[^0-9.,])0\\s*€", options: .regularExpression), text)
    }

    func testForeignCurrencyHasItsOwnReason() throws {
        use("de")
        let euro = makeFind(try demo(100, 200)), second = makeFind(try demo(100, 200)), franc = makeFind(try demo(100, 200, currency: "CHF"))
        let items = Teilung.items(finds: [euro, second, franc], pieces: [])
        let foreign = try XCTUnwrap(items.first { $0.id == franc.id })
        XCTAssertEqual(foreign.offen, T("split.foreign", "CHF"))
        XCTAssertNil(items[0].offen)
        XCTAssertEqual(item("Gemälde", nil, "").offen, T("split.value.missing"))
        let text = Teilung.text([item("Vase", 200, "A"), item("Kreuz", nil, "B", foreign: "CHF")], [anna, bernd], currency: "EUR")
        XCTAssertTrue(text.contains("Kreuz: in anderer Währung (CHF), bei Bernd"), text)
    }

    func testTheSettlementSaysItIsRounded() {
        use("de")
        let text = Teilung.text([item("Vase", 300, "A"), item("Uhr", 100, "B")], [anna, bernd], currency: "CHF")
        XCTAssertTrue(text.contains(Teilung.roundedText(currency: "CHF")), text)
        XCTAssertTrue(Teilung.roundedText(currency: "CHF").contains("CHF"))
    }

    // MARK: Beträge

    func testCentsSurviveInEveryLanguage() {
        for option in FundLanguage.options {
            use(option.id)
            for value in [0.5, 1, 12.5, 12.05, 1234.56, 12500, 1_250_000.5] {
                let typed = Money.plain(value)
                XCTAssertEqual(SoldItems.parse(typed), value, accuracy: 0.001, "\(option.id): \(typed)")
            }
            XCTAssertEqual(Money.plain(1250), "1250")
            let exact = Money.span(PriceEstimate(low: 12.5, typical: 12.5, high: 12.5, currency: "CHF"))
            XCTAssertTrue(exact.contains("12,50") || exact.contains("12.50"), exact)
            XCTAssertTrue(exact.contains("CHF"), exact)
        }
        use("de")
        XCTAssertEqual(Money.plain(12.5), "12,50")
        XCTAssertFalse(Geld.format(40).contains(","), Geld.format(40))
    }

    func testMixedCollectionNamesCurrenciesAndMissingTotals() throws {
        use("de")
        let euro = makeFind(try demo(100, 200)), second = makeFind(try demo(100, 200)), franc = makeFind(try demo(100, 200, currency: "CHF"))
        let unclear = makeFind(try demo(100, 200, confidence: "low"))
        let sum = Valuation.totals(of: [euro, second, franc])
        XCTAssertEqual(sum.missingCount, 1)
        let lines = Valuation.sumLines(sum)
        XCTAssertTrue(lines.contains { $0.contains("CHF") }, lines.joined(separator: "\n"))
        let csv = Valuation.csv(of: [euro, franc]).components(separatedBy: "\n")
        XCTAssertTrue(csv[0].contains("\"Währung\""))
        XCTAssertTrue(csv[1].contains("\"EUR\"") && csv[2].contains("\"CHF\""))
        XCTAssertEqual(csv[0].components(separatedBy: ";").count, csv[1].components(separatedBy: "\";\"").count)
        XCTAssertTrue(Valuation.isValueUnclear(try demo(100, 200, confidence: "low")))
        let empty = Valuation.sumLines(Valuation.totals(of: [unclear]))
        XCTAssertEqual(empty.first, T("inventory.nototal"))
        XCTAssertFalse(empty.joined().contains("0 €"))
    }

    // MARK: Kleine Punkte

    func testSilverAndJewelryAskForWeightWithoutANumber() throws {
        for option in FundLanguage.options {
            use(option.id)
            let hint = try XCTUnwrap(Valuation.metalHint(try plain("Löffel", category: "silver_metal")))
            XCTAssertNil(hint.rangeOfCharacter(from: .decimalDigits), "keine erfundene Zahl")
            XCTAssertNotNil(Valuation.metalHint(try plain("Ring", category: "jewelry")))
            XCTAssertNil(Valuation.metalHint(try plain("Vase", category: "glass")))
        }
    }

    func testSmallAmountsHaveTheirOwnSteps() {
        XCTAssertEqual([0.5, 1, 2, 3, 4, 5].map { Valuation.step($0, up: true) }, [1, 1, 2, 3, 5, 5])
        XCTAssertEqual([1, 2.5, 4, 5].map { Valuation.step($0, up: false) }, [1, 2, 3, 5])
        for asking in [0.5, 1, 1.5, 2, 3, 4, 4.5] {
            let bid = Valuation.offer(asking: asking, value: PriceEstimate(low: 1, typical: 3, high: 5, currency: "EUR"))
            XCTAssertLessThanOrEqual(bid, asking, "\(asking)")
        }
    }

    func testTheOwnLookedUpValueDecidesTheBid() throws {
        var analysis = try plain("Vase")
        analysis.value = PriceEstimate(low: 90, typical: 120, high: 150, currency: "EUR")
        let guess = Valuation.fleaOffer(for: analysis, asking: 100, call: .worth)
        let own = Valuation.fleaOffer(for: analysis, asking: 100, call: .worth, checkedValue: 65)
        XCTAssertEqual(own, 65)
        XCTAssertNotEqual(guess, own)
        XCTAssertTrue(Valuation.fleaDeal(for: analysis, asking: 100, call: .worth, checkedValue: 65).contains("65"))
    }

    func testAllPhotosAreKeptAndSent() throws {
        let main = Data([1]), mark = Data([2]), base = Data([3]), extra = Data([4])
        let find = makeFind(try demo(), photo: main)
        find.morePhotos = [mark, base]
        XCTAssertEqual(find.sendefotos, [main, mark, base])
        find.evidence = ["maker_mark": extra]
        XCTAssertEqual(find.sendefotos, [main, extra, mark, base])
        find.evidence = ["maker_mark": extra, "wear": extra]
        XCTAssertEqual(find.sendefotos.count, 4, "der Dienst nimmt höchstens vier")
        XCTAssertEqual(BerichtSeiten.weitereFotos(find).flatMap { $0 }.count, 4)
        let piece = Piece(analysis: try furniture(), photo: main, photoCount: 2)
        container.mainContext.insert(piece)
        piece.morePhotos = [mark]
        let file = try Backup.decode(Backup.encode([find], pieces: [piece]))
        let other = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(other)
        XCTAssertEqual(Backup.restore(file, existing: [], into: context), 2)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Find>()).first?.morePhotos, [mark, base])
        XCTAssertEqual(try context.fetch(FetchDescriptor<Piece>()).first?.morePhotos, [mark])
    }

    func testABrokenEntryIsNamedAndTheRestSurvives() throws {
        use("de")
        let good = makeFind(try demo()), bad = makeFind(try demo())
        let piece = Piece(analysis: try furniture(), photo: nil, photoCount: 1)
        container.mainContext.insert(piece)
        piece.decision = .sell
        let listed = Date(timeIntervalSince1970: 1_800_000_000)
        piece.listedAt = listed
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: Backup.encode([good, bad], pieces: [piece])) as? [String: Any])
        var list = try XCTUnwrap(json["finds"] as? [[String: Any]])
        list[1]["id"] = "kaputt"
        json["finds"] = list
        // Beschädigte Personen zählen ebenso.
        json["heirs"] = [["id": "kaputt"]]
        let file = try Backup.decode(JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(file.unlesbar, 2)
        let other = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let result = Backup.spieleEin(file, existing: [], into: ModelContext(other), now: listed)
        XCTAssertEqual(result.neu, 2)
        XCTAssertEqual(result.unlesbar, 2)
        XCTAssertTrue(result.meldung.contains(TZ("backup.unreadable", 2, 2)), result.meldung)
        // Die Erinnerung ans Inserat steckt nicht in der Datei und muss neu gesetzt werden.
        XCTAssertEqual(result.erinnerungen.map(\.id), ["listed-" + piece.id.uuidString])
        XCTAssertGreaterThan(try XCTUnwrap(result.erinnerungen.first?.am), listed)
        XCTAssertNil(Backup.erinnerung(piece, now: listed.addingTimeInterval(12 * 86_400)), "vorbei")
    }

    func testFurnitureUsesTheSameSteps() throws {
        var analysis = try furniture()
        analysis.value.asIs = PriceEstimate(low: 63, typical: 97, high: 171, currency: "EUR")
        analysis.channels[0].low = 63
        analysis.channels[0].typical = 97
        analysis.channels[0].high = 171
        let steady = Valuation.stabilized(analysis)
        XCTAssertEqual(steady.value.asIs.low, 60)
        XCTAssertEqual(steady.value.asIs.high, 200)
        XCTAssertEqual(steady.channels[0].low, 60)
        XCTAssertEqual(steady.channels[0].high, 200)
        XCTAssertEqual(Valuation.stabilized(steady), steady, "zweimal ändert nichts")
        let piece = Piece(analysis: analysis, photo: nil, photoCount: 1)
        container.mainContext.insert(piece)
        XCTAssertEqual(piece.effectiveAnalysis?.value.asIs.high, 200)
    }

    /// Ersatz für den am 26.12. entfernten Test: Auf jedem Preisteil, auch schmal oder ganz am Rand, bleibt das Stück sichtbar und wird nie größer.
    func testPieceNeverVanishesOnNarrowRanges() {
        for von in stride(from: 0.0, through: 0.95, by: 0.05) {
            for breite in [0.0, 0.01, 0.05, 0.2, 1] {
                let teil = Preisteil(von: von, bis: min(von + breite, 1))
                let faktor = StueckAufBrett.faktor(teil, stueck: 122, platz: 353)
                XCTAssertGreaterThanOrEqual(faktor, StueckAufBrett.kleinstes)
                XCTAssertLessThanOrEqual(faktor, 1)
            }
        }
    }
}
