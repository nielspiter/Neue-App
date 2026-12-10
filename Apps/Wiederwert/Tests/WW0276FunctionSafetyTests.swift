import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0276 (SOLL Abschnitt 3 „Sperrfehler“, Messlatte Nr. 14 und A12): „funktioniert“ bei Geräten nur mit Bestätigung
/// des Verkäufers, sonst „Funktion nicht geprüft“; fester Sicherheitshinweis bei Kindersitz und Helm.
/// Die CI läuft auf Englisch: Vergleiche nutzen `T(...)`, die Wortlaute beider Sprachen werden direkt aus den
/// .strings-Dateien gelesen.
final class WW0276FunctionSafetyTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    /// Ein Teil aus der Demo mit anderer Art, anderem Namen und anderer Beschreibung (ohne Marke, ohne Fassungen je Börse).
    private func item(category: String, title: String, description: String, hashtags: [String] = [],
                      listingTitle: String? = nil, flaws: [String] = []) throws -> ResaleAnalysis {
        var analysis = try demo()
        analysis.item.category = category
        analysis.item.title = title
        analysis.item.brand = ""
        analysis.item.material = ""
        analysis.item.size = ""
        analysis.listing.title = listingTitle ?? title
        analysis.listing.description = description
        analysis.listing.hashtags = hashtags
        analysis.listingVariants = nil
        analysis.condition.flaws = flaws
        return analysis
    }

    private func text(_ analysis: ResaleAnalysis, confirmed: Set<String> = [], platform: ListingPlatform = .vinted) -> (title: String, text: String) {
        Selling.listing(analysis, for: platform, price: nil, confirmed: confirmed, useVariant: false, signature: "")
    }

    private var untested: String { T("listing.f.functionUntested") }

    // MARK: Erkennung

    func testElectricalItemsAreDetected() throws {
        for category in ["Toaster", "Kopfhörer", "Stehlampe", "Taschenlampe", "Kaffeemaschine", "Bluetooth-Lautsprecher",
                         "Headphones", "Laptop", "Spielkonsole", "Elektrische Zahnbürste", "Wasserkocher", "Haartrockner",
                         "Akkuschrauber", "E-Bike", "Smartphone"] {
            XCTAssertTrue(Selling.isElectrical(try item(category: category, title: category, description: "")), category)
        }
        // Art leer: der Name entscheidet.
        XCTAssertTrue(Selling.isElectrical(try item(category: "", title: "Philips Toaster weiß", description: "")))
    }

    func testNonElectricalItemsAreNotDetected() throws {
        let cases: [(String, String)] = [
            ("Strickpullover", "Aran-Pullover mit Zopfmuster"), ("Laptoptasche", "Laptoptasche schwarz"),
            ("Laptop bag", "Laptop bag"), ("Handyhülle", "Handyhülle"), ("T-Shirt", "Nintendo T-Shirt"),
            ("Akkustikgitarre", "Akkustikgitarre"), ("Zahnbürste", "Zahnbürste"), ("Regenjacke", "Regenjacke blau"),
            ("Shirt", "Radiohead Shirt"), ("Kamera Tasche", "Kamera Tasche"), ("Buch", "Buch über Kameras")
        ]
        for (category, title) in cases {
            XCTAssertFalse(Selling.isElectrical(try item(category: category, title: title, description: "")), category)
        }
        XCTAssertFalse(Selling.isElectrical(try demo()), "Demo-Pullover ist kein Gerät")
    }

    func testChildSeatsAndHelmetsAreDetected() throws {
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Kindersitz", title: "Kindersitz Gruppe 1", description: "")), [.childSeat])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Babyschale", title: "Babyschale grau", description: "")), [.childSeat])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Car seat", title: "Car seat", description: "")), [.childSeat])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Fahrradhelm", title: "Fahrradhelm Kinder", description: "")), [.helmet])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Skihelm", title: "Skihelm", description: "")), [.helmet])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Bike helmet", title: "Bike helmet", description: "")), [.helmet])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Pullover", title: "Wilhelm Pullover", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Helmtasche", title: "Helmtasche", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Kindersitzbezug", title: "Kindersitzbezug", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try demo()), [])
    }

    // MARK: Gerät ohne und mit Bestätigung

    func testElectricalWithoutConfirmationDropsClaimAndAddsLine() throws {
        let toaster = try item(category: "Toaster", title: "Toaster", description: "Toaster mit zwei Schlitzen. Voll funktionsfähig und getestet. Privatverkauf.",
                               hashtags: ["toaster", "funktioniert", "küche"], listingTitle: "Toaster voll funktionsfähig",
                               flaws: ["Krümel im Inneren"])
        let listing = text(toaster)
        XCTAssertEqual(listing.title, "Toaster")
        XCTAssertTrue(listing.text.contains("Toaster mit zwei Schlitzen."), listing.text)
        XCTAssertFalse(listing.text.lowercased().contains("funktionsfähig"), listing.text)
        XCTAssertFalse(listing.text.contains("#funktioniert"), listing.text)
        XCTAssertTrue(listing.text.contains("#toaster"), listing.text)
        XCTAssertTrue(listing.text.contains(untested), listing.text)
        XCTAssertTrue(listing.text.contains("Krümel im Inneren"), "Mangel bleibt")
        XCTAssertTrue(listing.text.contains(T("listing.privateSale")) || listing.text.contains("Privatverkauf"))
        // Jede Plattform gleich.
        for platform in ListingPlatform.allCases {
            let other = text(toaster, platform: platform)
            XCTAssertTrue(other.text.contains(untested), platform.name)
            XCTAssertFalse(other.text.lowercased().contains("funktionsfähig"), platform.name)
        }
    }

    func testEnglishClaimIsDroppedToo() throws {
        let phones = try item(category: "Headphones", title: "Over-ear headphones",
                              description: "Black over-ear headphones. No scratches, works perfectly. Fully functional. Private sale.")
        let listing = text(phones)
        XCTAssertTrue(listing.text.contains("Black over-ear headphones."), listing.text)
        XCTAssertFalse(listing.text.contains("works perfectly"), listing.text)
        XCTAssertFalse(listing.text.contains("Fully functional"), listing.text)
        XCTAssertTrue(listing.text.contains(untested))
    }

    func testHonestNegativeStatementStays() throws {
        let lamp = try item(category: "Stehlampe", title: "Stehlampe",
                            description: "Stehlampe aus den 70ern. Funktioniert nicht mehr richtig. Privatverkauf.")
        let listing = text(lamp)
        XCTAssertTrue(listing.text.contains("Funktioniert nicht mehr richtig."), "Ein ehrlicher Mangel wird nie gestrichen")
        XCTAssertTrue(listing.text.contains(untested))
    }

    func testConfirmedFunctionKeepsClaimWithoutLine() throws {
        let toaster = try item(category: "Toaster", title: "Toaster", description: "Toaster mit zwei Schlitzen. Voll funktionsfähig und getestet. Privatverkauf.",
                               hashtags: ["toaster", "funktioniert"], listingTitle: "Toaster voll funktionsfähig")
        let listing = text(toaster, confirmed: [Selling.functionFactID])
        XCTAssertEqual(listing.title, "Toaster voll funktionsfähig")
        XCTAssertTrue(listing.text.contains("Voll funktionsfähig und getestet."), listing.text)
        XCTAssertTrue(listing.text.contains("#funktioniert"), listing.text)
        XCTAssertFalse(listing.text.contains(untested), listing.text)
    }

    func testFunctionFactIsOptionalAndOnlyForDevices() throws {
        let toaster = try item(category: "Toaster", title: "Toaster", description: "")
        let fact = try XCTUnwrap(Selling.factsToConfirm(toaster).first { $0.id == Selling.functionFactID })
        XCTAssertTrue(fact.isUnsure, "nur einzeln angetippt, nie über den Sammel-Knopf")
        XCTAssertFalse(Selling.requiredFacts(toaster).contains { $0.id == Selling.functionFactID })
        XCTAssertFalse(Selling.bulkConfirm(toaster, alreadyConfirmed: []).contains(Selling.functionFactID))
        XCTAssertFalse(Selling.factsToConfirm(try demo()).contains { $0.id == Selling.functionFactID })
    }

    // MARK: Nicht-Geräte unverändert

    func testNonElectricalTextIsUntouched() throws {
        let analysis = try demo()
        let plain = text(analysis)
        XCTAssertEqual(plain.text, text(analysis, confirmed: [Selling.functionFactID]).text, "Die Bestätigung ändert bei Nicht-Geräten nichts")
        XCTAssertFalse(plain.text.contains(untested))
        XCTAssertFalse(plain.text.contains(T("listing.f.safety.childSeat")))
        XCTAssertFalse(plain.text.contains(T("listing.f.safety.helmet")))
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: plain.text, analysis: analysis, confirmed: []), plain.text)

        let jacket = try item(category: "Regenjacke", title: "Regenjacke blau",
                              description: "Blaue Regenjacke mit Kapuze. Der Reißverschluss funktioniert einwandfrei. Privatverkauf.")
        let listing = text(jacket)
        XCTAssertTrue(listing.text.contains("Der Reißverschluss funktioniert einwandfrei."), listing.text)
        XCTAssertFalse(listing.text.contains(untested))
    }

    // MARK: Kindersitz und Helm

    func testChildSeatAndHelmetGetFixedNote() throws {
        let seat = try item(category: "Kindersitz", title: "Kindersitz Gruppe 1", description: "Kindersitz in Grau. Privatverkauf.")
        let seatText = text(seat).text
        XCTAssertTrue(seatText.contains(T("listing.f.safety.childSeat")), seatText)
        XCTAssertFalse(seatText.contains(T("listing.f.safety.helmet")))
        XCTAssertFalse(seatText.contains(untested), "Kindersitz ist kein Gerät")

        let helmet = try item(category: "Fahrradhelm", title: "Fahrradhelm Kinder", description: "Fahrradhelm in Blau. Privatverkauf.")
        for platform in ListingPlatform.allCases {
            let helmetText = text(helmet, platform: platform).text
            XCTAssertTrue(helmetText.contains(T("listing.f.safety.helmet")), platform.name)
            XCTAssertFalse(helmetText.contains(T("listing.f.safety.childSeat")), platform.name)
        }
        // Auch mit allen Bestätigungen bleibt der Hinweis.
        XCTAssertTrue(text(helmet, confirmed: ["kind", "condition", Selling.functionFactID]).text.contains(T("listing.f.safety.helmet")))
    }

    // MARK: Eigene Änderungen und Übergabe

    func testEnsuringAfterOwnEdits() throws {
        let toaster = try item(category: "Toaster", title: "Toaster", description: "Toaster. Privatverkauf.")
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: "Mein Toaster.", analysis: toaster, confirmed: []), "Mein Toaster.\n" + untested)
        // Eigene Aussage des Verkäufers: keine widersprüchliche Zeile dazu.
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: "Funktioniert, selbst getestet.", analysis: toaster, confirmed: []),
                       "Funktioniert, selbst getestet.")
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: "Mein Toaster.", analysis: toaster, confirmed: [Selling.functionFactID]), "Mein Toaster.")
        // Nichts doppelt: der fertige Text bleibt gleich.
        let listing = text(toaster).text
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: listing, analysis: toaster, confirmed: []), listing)
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: "x", analysis: nil, confirmed: []), "x")

        let helmet = try item(category: "Skihelm", title: "Skihelm", description: "")
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: "Mein Helm.", analysis: helmet, confirmed: []), "Mein Helm.\n" + T("listing.f.safety.helmet"))
    }

    func testHandoverKeepsLinesAfterOwnEdits() throws {
        let toaster = try item(category: "Toaster", title: "Toaster", description: "Toaster. Funktioniert super. Privatverkauf.")
        let closet = ClosetItem(analysis: toaster, photo: Data([1, 2, 3]), strategy: .fair)
        closet.confirmedFacts = ["kind", "condition"]
        for platform in ListingPlatform.allCases {
            for on in [true, false] {
                let payload = try XCTUnwrap(Selling.handoverPayload(for: closet, platform: platform, shipping: .unset, newSurface: on, signature: ""))
                XCTAssertTrue(payload.text.contains(untested), "\(platform.name) \(on)")
                XCTAssertFalse(payload.text.contains("Funktioniert super"), "\(platform.name) \(on)")
                let edited = try XCTUnwrap(Selling.handoverPayload(for: closet, platform: platform,
                                                                   edits: ["\(platform.rawValue).text": "Eigener Text."], editsOwner: closet.id,
                                                                   shipping: .unset, newSurface: on, signature: ""))
                XCTAssertTrue(edited.text.hasPrefix("Eigener Text."), edited.text)
                XCTAssertTrue(edited.text.contains(untested), "\(platform.name) \(on): Zeile fehlt nach eigener Änderung")
            }
        }
    }

    // MARK: Nachprüfung (Prüfung 37dc3ed62)

    /// Nr. 1: Verneinte Aussagen im Titel bleiben ganz.
    func testNegatedTitleIsNotMutilated() throws {
        XCTAssertEqual(Selling.removingFunctionClaims(fromTitle: "Radio funktioniert nicht"), "Radio funktioniert nicht")
        XCTAssertEqual(Selling.removingFunctionClaims(fromTitle: "Lampe nicht getestet"), "Lampe nicht getestet")
        XCTAssertEqual(Selling.removingFunctionClaims(fromTitle: "Radio voll funktionsfähig"), "Radio")
        let radio = try item(category: "Radio", title: "Radio funktioniert nicht", description: "Altes Radio. Privatverkauf.")
        XCTAssertEqual(text(radio).title, "Radio funktioniert nicht")
    }

    /// Nr. 2a: Eine Verneinung anderswo im Satz rettet keine Behauptung; nur direkt am Funktionswort zählt sie.
    func testNegationMustTouchTheClaim() {
        for claim in ["Funktioniert einwandfrei und hat keine Kratzer.", "Works perfectly with no issues.", "Läuft super, nie Probleme"] {
            XCTAssertTrue(Selling.claimsFunction(claim), claim)
        }
        for honest in ["Funktioniert nicht.", "Funktioniert leider nicht mehr.", "Nicht getestet.", "It isn't working.",
                       "Not fully functional.", "Not tested.", "Getestet und funktioniert nicht."] {
            XCTAssertFalse(Selling.claimsFunction(honest), honest)
        }
    }

    /// Nr. 2b: Eingeschränkte Aussagen sind ehrlich und bleiben. Nach „aber“ bleibt der Mangel, nur die bloße
    /// Behauptung davor fällt weg (Nachprüfung 16acf0d71 Nr. 1).
    func testLimitedStatementsStay() throws {
        for honest in ["Funktioniert nur noch auf Stufe 1.", "Funktioniert teilweise.", "Funktioniert eingeschränkt.",
                       "Only partly works.", "Funktioniert, aber nur mit Netzteil."] {
            XCTAssertFalse(Selling.claimsFunction(honest), honest)
        }
        let toaster = try item(category: "Toaster", title: "Toaster",
                               description: "Toaster in Weiß. Funktioniert, aber der Timer klemmt. Läuft einwandfrei. Privatverkauf.")
        let listing = text(toaster).text
        XCTAssertTrue(listing.contains("Toaster in Weiß. Der Timer klemmt. Privatverkauf."), listing)
        XCTAssertFalse(listing.contains("Läuft einwandfrei"), listing)
        XCTAssertTrue(listing.contains(untested), listing)
    }

    /// Nr. 2c: Typografischer Apostroph wie gerader.
    func testTypographicApostrophe() {
        XCTAssertFalse(Selling.claimsFunction("It isn\u{2019}t working."))
        XCTAssertFalse(Selling.claimsFunction("Doesn\u{2019}t work, not tested."))
        XCTAssertTrue(Selling.claimsFunction("It\u{2019}s working."))
    }

    /// Nr. 3: Fahrrad-Kindersitz ohne Autositz-Norm, Sitzerhöhung nur mit Auto-Bezug, Spielzeughelm und Helm-Zubehör ohne Hinweis.
    func testChildSeatAndHelmetEdgeCases() throws {
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Fahrradkindersitz", title: "Fahrradkindersitz hinten", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Kindersitz", title: "Fahrrad-Kindersitz hinten", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Child seat", title: "Bike child seat", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Sitzerhöhung", title: "Sitzerhöhung", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Sitzerhöhung", title: "Sitzerhöhung Auto Isofix", description: "")), [.childSeat])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Spielzeughelm", title: "Spielzeughelm Ritter", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Spielzeug", title: "Ritterhelm aus Plastik, Spielzeug", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Unterziehmütze", title: "Unterziehmütze für Skihelm", description: "")), [])
    }

    // MARK: Wortlaut beider Sprachen (direkt aus den .strings gelesen)

    private func strings(_ lang: String) throws -> Bundle {
        try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)), lang)
    }

    func testWordingInBothLanguages() throws {
        let de = try strings("de")
        let en = try strings("en")
        func value(_ bundle: Bundle, _ key: String) -> String { bundle.localizedString(forKey: key, value: "?", table: nil) }
        XCTAssertEqual(value(de, "listing.f.functionUntested"), "Funktion nicht geprüft")
        XCTAssertEqual(value(en, "listing.f.functionUntested"), "Function not tested")
        // WW-0276 (d): schlicht und sachlich, kein Rat, keine Pflicht, kein Versprechen, keine Norm-Anweisung.
        XCTAssertEqual(value(de, "listing.f.safety.childSeat"),
                       "Unfallfreiheit kann ich nicht bestätigen. Prüfzeichen und Herstelldatum stehen am Sitz.")
        XCTAssertEqual(value(de, "listing.f.safety.helmet"),
                       "Ob der Helm nie einen Sturz hatte, kann ich nicht bestätigen. Prüfzeichen und Herstelldatum stehen im Helm.")
        XCTAssertEqual(value(en, "listing.f.safety.childSeat"),
                       "I cannot confirm that the seat has never been in an accident. The approval label and production date are on the seat.")
        XCTAssertEqual(value(en, "listing.f.safety.helmet"),
                       "I cannot confirm that the helmet has never had a fall. The safety label and production date are inside the helmet.")
        let advice = ["muss", "pflicht", "garant", "sollte", "bitte", "sicherheitshinweis", "vorschrift", "must", "required",
                      "should", "guarant", "please", "safety note", "ece r", "en 10", "r129", "r44"]
        for key in ["listing.f.safety.childSeat", "listing.f.safety.helmet"] {
            for line in [value(de, key), value(en, key)] {
                for word in advice { XCTAssertFalse(line.lowercased().contains(word), line + " / " + word) }
                XCTAssertFalse(Selling.claimsFunction(line), line)
            }
        }
        XCTAssertTrue(value(de, "check.function.removed").hasPrefix("Aus dem Vorschlag entfernt: %@."))
        XCTAssertTrue(value(en, "check.function.removed").hasPrefix("Removed from the suggestion: %@."))
        XCTAssertEqual(value(de, "check.function.quote"), "\u{201E}%@\u{201C}")
        XCTAssertEqual(value(en, "check.function.quote"), "\u{201C}%@\u{201D}")
        // Die Zeile selbst ist keine Behauptung (sonst fiele sie beim Nachprüfen eigener Texte weg).
        XCTAssertFalse(Selling.claimsFunction(value(de, "listing.f.functionUntested")))
        XCTAssertFalse(Selling.claimsFunction(value(en, "listing.f.functionUntested")))
        for key in ["check.function", "check.function.value", "check.function.hint"] {
            XCTAssertNotEqual(value(de, key), "?", key)
            XCTAssertNotEqual(value(en, key), "?", key)
        }
    }

    // MARK: WW-0276 Nachprüfung (a): Tabelle DE und EN

    /// Je Satz der KI in der Beschreibung eines Geräts ohne Bestätigung: genau der erwartete Satz (leer = Satz entfällt).
    /// Regel: Kein Fall nimmt einen Mangel oder eine Einschränkung weg oder dreht die Aussage um; nur bloße Behauptungen
    /// fallen weg. Unveränderte Fälle bleiben Zeichen für Zeichen.
    private let claimTable: [(input: String, expected: String)] = [
        // Deutsch
        ("Funktioniert.", ""),
        ("Funktioniert einwandfrei.", ""),
        ("Funktioniert nicht.", "Funktioniert nicht."),
        ("Funktioniert nur mit Netzteil.", "Funktioniert nur mit Netzteil."),
        ("Funktion nicht geprüft.", "Funktion nicht geprüft."),
        ("Voll funktionsfähig.", ""),
        ("Funktioniert leider nicht mehr.", "Funktioniert leider nicht mehr."),
        ("Funktioniert seit gestern nicht mehr.", "Funktioniert seit gestern nicht mehr."),
        ("Getestet und funktioniert nicht.", "Getestet und funktioniert nicht."),
        ("Funktioniert, aber nur mit Netzteil.", "Funktioniert, aber nur mit Netzteil."),
        ("Funktioniert einwandfrei, nur leichte Gebrauchsspuren.", "Nur leichte Gebrauchsspuren."),
        ("Funktioniert tadellos, aber Gehäuse zerkratzt.", "Gehäuse zerkratzt."),
        ("Gehäuse zerkratzt, aber funktioniert einwandfrei.", "Gehäuse zerkratzt."),
        ("Funktioniert, aber der Timer klemmt.", "Der Timer klemmt."),
        ("Laptop funktioniert, Akku nicht getestet.", "Akku nicht getestet."),
        // Englisch
        ("Works.", ""),
        ("Does not work.", "Does not work."),
        ("In working condition.", ""),
        ("Not in working condition.", "Not in working condition."),
        ("Untested.", "Untested."),
        ("Fully functional.", ""),
        ("Works, but only on battery.", "Works, but only on battery."),
        ("Only used twice, works perfectly.", "Only used twice."),
        ("Works great, no scratches.", "No scratches."),
        ("Works great no scratches.", "")
    ]

    func testClaimTable() throws {
        for (input, expected) in claimTable {
            let result = Selling.removingFunctionClaims(fromSentence: input)
            XCTAssertEqual(result.text, expected, input)
            XCTAssertEqual(result.removed.isEmpty, expected == input, input)
            let toaster = try item(category: "Toaster", title: "Toaster", description: "Toaster in Weiß. " + input + " Privatverkauf.")
            let want = expected.isEmpty ? "Toaster in Weiß. Privatverkauf." : "Toaster in Weiß. " + expected + " Privatverkauf."
            XCTAssertEqual(Selling.safeDescription(toaster), want, input)
            // Mit Bestätigung bleibt der Satz der KI ganz.
            XCTAssertEqual(Selling.safeDescription(toaster, confirmed: [Selling.functionFactID]),
                           "Toaster in Weiß. " + input + " Privatverkauf.", input)
            // Kein Gerät: Satz unverändert.
            let jacket = try item(category: "Regenjacke", title: "Regenjacke", description: "Jacke in Weiß. " + input + " Privatverkauf.")
            XCTAssertEqual(Selling.safeDescription(jacket), "Jacke in Weiß. " + input + " Privatverkauf.", input)
        }
    }

    // MARK: WW-0276 Nachprüfung (b): Eigener Text bleibt unangetastet

    func testOwnTextIsNeverChanged() throws {
        let toaster = try item(category: "Toaster", title: "Toaster", description: "Toaster. Funktioniert super. Privatverkauf.")
        let own = "Mein Toaster. Funktioniert einwandfrei, selbst ausprobiert."
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: own, analysis: toaster, confirmed: []), own)
        // Eigene Sätze ohne Behauptung bleiben Zeichen für Zeichen; nur die Zeile kommt hinten dazu.
        let plain = "Mein Toaster,  zwei Schlitze!"
        XCTAssertEqual(Selling.ensuringFunctionSafety(in: plain, analysis: toaster, confirmed: []), plain + "\n" + untested)

        let ownTitle = "Toaster funktioniert gut"
        let closet = ClosetItem(analysis: toaster, photo: Data([1, 2, 3]), strategy: .fair)
        closet.confirmedFacts = ["kind", "condition"]
        for platform in ListingPlatform.allCases {
            for on in [true, false] {
                let payload = try XCTUnwrap(Selling.handoverPayload(
                    for: closet, platform: platform,
                    edits: ["\(platform.rawValue).text": own, "\(platform.rawValue).title": ownTitle], editsOwner: closet.id,
                    shipping: .unset, newSurface: on, signature: ""))
                XCTAssertEqual(payload.text, own, "\(platform.name) \(on)")
                XCTAssertEqual(payload.title, ownTitle, "\(platform.name) \(on)")
            }
        }
        // Eigener Titel am Teil (`StackItemEdit`) und als Titel im Entwurf: keine Prüfung auf „funktioniert“.
        closet.title = ownTitle
        XCTAssertEqual(StackItemEdit.customTitle(of: closet), ownTitle)
        XCTAssertEqual(Selling.safeTitle(of: closet), ownTitle)
        XCTAssertEqual(text(toaster).title, "Toaster")
        XCTAssertEqual(Selling.listing(toaster, for: .vinted, price: nil, titleOverride: ownTitle, useVariant: false, signature: "").title,
                       ownTitle)
        // Der Vorschlag der KI (auch ein früher gespeicherter mit Behauptung) ist kein eigener Titel.
        let claimed = try item(category: "Toaster", title: "Toaster voll funktionsfähig", description: "")
        let old = ClosetItem(analysis: claimed, photo: nil, strategy: .fair)
        XCTAssertEqual(old.title, "Toaster")
        old.title = "Toaster voll funktionsfähig"
        XCTAssertNil(StackItemEdit.customTitle(of: old))
        XCTAssertEqual(Selling.safeTitle(of: old), "Toaster")
    }

    // MARK: WW-0276 Nachprüfung (c): Entferntes steht sichtbar bei der Angabe „Funktion“

    func testRemovedClaimsAreListed() throws {
        let toaster = try item(category: "Toaster", title: "Toaster",
                               description: "Toaster in Weiß. Funktioniert einwandfrei, aber Gehäuse zerkratzt. Funktion nicht geprüft. Privatverkauf.",
                               hashtags: ["toaster", "funktioniert"], listingTitle: "Toaster voll funktionsfähig")
        let removed = ["Funktioniert einwandfrei", "voll funktionsfähig", "#funktioniert"]
        XCTAssertEqual(Selling.removedFunctionClaims(toaster, confirmed: []), removed)
        XCTAssertEqual(Selling.functionRemovalNote(toaster, confirmed: []),
                       T("check.function.removed", removed.map { T("check.function.quote", $0) }.joined(separator: ", ")))
        // Bestätigt: nichts entfernt, kein Hinweis.
        XCTAssertEqual(Selling.removedFunctionClaims(toaster, confirmed: [Selling.functionFactID]), [])
        XCTAssertNil(Selling.functionRemovalNote(toaster, confirmed: [Selling.functionFactID]))
        // Nur ehrliche Sätze: nichts entfernt, kein Hinweis.
        let honest = try item(category: "Toaster", title: "Toaster", description: "Funktioniert nicht. Funktion nicht geprüft. Untested.",
                              hashtags: ["toaster", "funktioniertnicht"])
        XCTAssertEqual(Selling.removedFunctionClaims(honest, confirmed: []), [])
        XCTAssertNil(Selling.functionRemovalNote(honest, confirmed: []))
        // Kein Gerät: nie ein Hinweis.
        let jacket = try item(category: "Regenjacke", title: "Regenjacke", description: "Der Reißverschluss funktioniert einwandfrei.")
        XCTAssertNil(Selling.functionRemovalNote(jacket, confirmed: []))
        // Höchstens drei Stellen.
        let many = try item(category: "Toaster", title: "Toaster",
                            description: "Funktioniert. Works perfectly. Voll funktionsfähig. In working condition.")
        XCTAssertEqual(Selling.removedFunctionClaims(many, confirmed: []).count, 3)
    }

    // MARK: WW-0276 Nachprüfung Nr. 2 und 3: Zubehör und Ausschlusswörter

    func testAccessoryAndBlockerWords() throws {
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Skihelm mit Visier", title: "Skihelm mit Visier", description: "")), [.helmet])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Helmvisier", title: "Helmvisier", description: "")), [])
        XCTAssertTrue(Selling.isElectrical(try item(category: "Kamera mit Tasche", title: "Kamera mit Tasche", description: "")))
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Kindersitz", title: "Diono Radian R120 Kindersitz", description: "")),
                       [.childSeat])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Kindersitz", title: "Kindersitz Velours grau", description: "")), [.childSeat])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Motorradhelm", title: "Toyota Racing Motorradhelm", description: "")),
                       [.helmet])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Kindersitz", title: "Kindersitz fürs Rad", description: "")), [])
        XCTAssertEqual(Selling.safetyNotes(try item(category: "Helm", title: "Toy helmet", description: "")), [])
    }
}
