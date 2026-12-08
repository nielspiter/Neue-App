import XCTest
@testable import Wiederwert

/// WW-0070: Einstell-Assistent Etappe 1a. Börsen nach Land vorausgewählt, einmal PLZ, Versand und VB fragen, alles nur
/// lokal gespeichert und nach einem Neustart wieder da. Dazu das gemeinsame Datenmodell „Börse“ für WW-0071.
/// Ohne Uhrzeit: Diese Regeln hängen von keinem Zeitpunkt ab (kein `Date()`).
final class WW0070BoerseSetupTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "WW0070-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    // MARK: Vorauswahl je Land

    func testVorauswahlDeutschland() {
        XCTAssertEqual(Boerse.preselected(for: .de), [.kleinanzeigen, .vinted, .ebay])
        XCTAssertEqual(BoerseSetup.fresh(country: .de).chosen, [.kleinanzeigen, .vinted, .ebay])
    }

    func testVorauswahlOesterreich() {
        XCTAssertEqual(Boerse.preselected(for: .at), [.willhaben, .vinted, .ebay])
        XCTAssertEqual(BoerseSetup.fresh(country: .at).chosen, [.vinted, .ebay, .willhaben], "gespeichert in fester Reihenfolge")
    }

    func testVorauswahlSchweiz() {
        XCTAssertEqual(Boerse.preselected(for: .ch), [.ricardo, .tutti, .vinted])
        XCTAssertEqual(Set(BoerseSetup.fresh(country: .ch).chosen), [.ricardo, .tutti, .vinted])
    }

    func testLandAusRegion() {
        XCTAssertEqual(BoerseCountry.from(region: "DE"), .de)
        XCTAssertEqual(BoerseCountry.from(region: "AT"), .at)
        XCTAssertEqual(BoerseCountry.from(region: "CH"), .ch)
        XCTAssertNil(BoerseCountry.from(region: "FR"))
        XCTAssertNil(BoerseCountry.from(region: nil))
    }

    func testAuswahlZeigtZuerstDieBoersenDesLandes() {
        for country in BoerseCountry.allCases {
            let offered = Boerse.offered(for: country).map(\.id)
            XCTAssertEqual(Array(offered.prefix(3)), Boerse.preselected(for: country), country.rawValue)
            XCTAssertEqual(Set(offered), Set(Boerse.ID.allCases), "alle Börsen wählbar: \(country.rawValue)")
            XCTAssertEqual(offered.count, Boerse.ID.allCases.count)
        }
    }

    func testVorausgewaehlteBoersenGibtEsInDemLand() {
        for country in BoerseCountry.allCases {
            for id in Boerse.preselected(for: country) {
                XCTAssertTrue(Boerse.find(id).countries.contains(country), "\(id) in \(country)")
            }
        }
    }

    // MARK: Höchstens ca. 5 Tipper

    func testEinrichtungInHoechstensFuenfTippern() {
        // Börsen sind vorausgewählt (0 Tipper); dann PLZ-Feld, Versand, VB, „Fertig“ auf einem Bildschirm.
        XCTAssertLessThanOrEqual(BoerseSetup.Step.allCases.count, 5)
        for country in BoerseCountry.allCases {
            XCTAssertTrue(BoerseSetup.fresh(country: country).canFinish, "„Fertig“ geht sofort: \(country)")
        }
    }

    // MARK: Speichern, Neustart

    func testVorDemErstenSpeichernWirdGefragt() {
        XCTAssertFalse(BoerseSetup.isDone(defaults: defaults))
        // WW-0163: erst beim dritten Weitergeben.
        BoerseSetup.noteHandover(defaults: defaults)
        BoerseSetup.noteHandover(defaults: defaults)
        XCTAssertTrue(BoerseSetup.needsSetup(surfaceOn: true, defaults: defaults))
        XCTAssertEqual(BoerseSetup.load(defaults: defaults, country: .at), BoerseSetup.fresh(country: .at))
    }

    func testAlteOberflaecheFragtNie() {
        XCTAssertFalse(BoerseSetup.needsSetup(surfaceOn: false, defaults: defaults))
    }

    func testAuswahlUndAngabenBleibenNachNeustart() throws {
        var setup = BoerseSetup.fresh(country: .de)
        setup.toggle(.ebay)
        setup.toggle(.willhaben)
        setup.zip = "10115"
        setup.ships = true
        setup.negotiable = true
        setup.save(defaults: defaults)

        // Neustart: neuer Zugriff auf denselben Speicher, anderes Land des Geräts ändert nichts am Gespeicherten.
        let again = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        XCTAssertTrue(BoerseSetup.isDone(defaults: again))
        XCTAssertFalse(BoerseSetup.needsSetup(surfaceOn: true, defaults: again))
        let loaded = BoerseSetup.load(defaults: again, country: .ch)
        XCTAssertEqual(loaded.chosen, [.kleinanzeigen, .vinted, .willhaben])
        XCTAssertEqual(loaded.zip, "10115")
        XCTAssertEqual(loaded.ships, true)
        XCTAssertEqual(loaded.negotiable, true)
        XCTAssertEqual(loaded.boersen.map(\.name), ["Kleinanzeigen", "Vinted", "willhaben"])
    }

    func testOffeneAntwortenBleibenOffen() {
        var setup = BoerseSetup.fresh(country: .ch)
        setup.negotiable = false
        setup.save(defaults: defaults)
        var loaded = BoerseSetup.load(defaults: defaults)
        XCTAssertNil(loaded.ships)
        XCTAssertEqual(loaded.negotiable, false)
        XCTAssertEqual(loaded.zip, "")
        loaded.negotiable = nil
        loaded.save(defaults: defaults)
        XCTAssertNil(BoerseSetup.load(defaults: defaults).negotiable)
    }

    func testVersandGehtInDieVorhandeneVersandart() {
        var setup = BoerseSetup.fresh(country: .de)
        setup.ships = false
        setup.save(defaults: defaults)
        XCTAssertEqual(defaults.string(forKey: Selling.shippingKey), ShippingChoice.pickup.rawValue)
        setup.ships = true
        setup.save(defaults: defaults)
        XCTAssertEqual(defaults.string(forKey: Selling.shippingKey), ShippingChoice.both.rawValue)
        // Im Profil gewählte Versandart ergibt die Antwort vor.
        defaults.set(ShippingChoice.ship.rawValue, forKey: Selling.shippingKey)
        XCTAssertEqual(BoerseSetup.load(defaults: defaults).ships, true)
    }

    func testVersandRegeln() {
        XCTAssertEqual(BoerseSetup.shippingChoice(ships: true, current: .ship), .ship, "„Nur Versand“ bleibt")
        XCTAssertEqual(BoerseSetup.shippingChoice(ships: true, current: .unset), .both)
        XCTAssertEqual(BoerseSetup.shippingChoice(ships: true, current: .pickup), .both)
        XCTAssertEqual(BoerseSetup.shippingChoice(ships: false, current: .both), .pickup)
        XCTAssertEqual(BoerseSetup.shippingChoice(ships: nil, current: .ship), .ship, "offen ändert nichts")
        XCTAssertNil(BoerseSetup.ships(from: .unset))
        XCTAssertEqual(BoerseSetup.ships(from: .both), true)
        XCTAssertEqual(BoerseSetup.ships(from: .pickup), false)
    }

    func testAlleDatenLoeschenVergisstDieEinrichtung() {
        var setup = BoerseSetup.fresh(country: .de)
        setup.zip = "80331"
        setup.save(defaults: defaults)
        BoerseSetup.reset(defaults: defaults)
        XCTAssertFalse(BoerseSetup.isDone(defaults: defaults))
        XCTAssertNil(defaults.string(forKey: BoerseSetup.zipKey))
        XCTAssertNil(defaults.string(forKey: BoerseSetup.chosenKey))
    }

    // MARK: Regeln der Einrichtung

    func testAbwaehlenUndFertig() {
        var setup = BoerseSetup.fresh(country: .de)
        setup.toggle(.kleinanzeigen)
        setup.toggle(.vinted)
        XCTAssertTrue(setup.canFinish)
        setup.toggle(.ebay)
        XCTAssertEqual(setup.chosen, [])
        XCTAssertFalse(setup.canFinish, "ohne Börse kein „Fertig“")
        setup.toggle(.tutti)
        setup.toggle(.vinted)
        XCTAssertEqual(setup.chosen, [.vinted, .tutti], "Reihenfolge wie Boerse.all")
    }

    func testPostleitzahlNurZiffern() {
        XCTAssertEqual(BoerseSetup.cleanZip(" 10115 "), "10115")
        XCTAssertEqual(BoerseSetup.cleanZip("A-1010"), "1010")
        XCTAssertEqual(BoerseSetup.cleanZip("8001 Zürich"), "8001")
        XCTAssertEqual(BoerseSetup.cleanZip("1234567"), "12345")
        XCTAssertEqual(BoerseSetup.cleanZip("١٢٣"), "", "nur lateinische Ziffern")
    }

    // MARK: Datenmodell „Börse“ (Grundlage WW-0071)

    func testSechsBoersenMitNamenLandUndLinks() {
        XCTAssertEqual(Boerse.all.map(\.id), Boerse.ID.allCases)
        for boerse in Boerse.all {
            XCTAssertFalse(boerse.name.isEmpty)
            XCTAssertFalse(boerse.countries.isEmpty, boerse.name)
            XCTAssertEqual(boerse.fields.first, .photos, "Fotos zuerst: \(boerse.name)")
            XCTAssertTrue(boerse.fields.contains(.title) && boerse.fields.contains(.description) && boerse.fields.contains(.price),
                          boerse.name)
            XCTAssertEqual(Set(boerse.fields).count, boerse.fields.count, "kein Feld doppelt: \(boerse.name)")
            XCTAssertEqual(boerse.appLink.scheme, "https", boerse.name)
            XCTAssertEqual(boerse.webLink.scheme, "https", boerse.name)
            XCTAssertNil(boerse.appLink.query, "keine Daten im Link: \(boerse.name)")
        }
    }

    func testVorhandenePlattformenWerdenWiederverwendet() {
        XCTAssertEqual(Boerse.vinted.platform, .vinted)
        XCTAssertEqual(Boerse.kleinanzeigen.platform, .kleinanzeigen)
        XCTAssertEqual(Boerse.ebay.platform, .ebay)
        XCTAssertNil(Boerse.willhaben.platform)
        for platform in ListingPlatform.allCases {
            let boerse = Boerse.all.first { $0.platform == platform }
            XCTAssertEqual(boerse?.appLink, platform.sellURL, platform.rawValue)
        }
    }

    func testBelegteWoerterUndKeineErfundenen() {
        // Kleinanzeigen: VB, Festpreis, Zu verschenken belegt (Bauplan, Offene Punkte Nr. 3).
        let ka = Boerse.kleinanzeigen.words
        XCTAssertEqual(ka.priceWord(.negotiable), "VB")
        XCTAssertEqual(ka.priceWord(.fixed), "Festpreis")
        XCTAssertEqual(ka.priceWord(.giveaway), "Zu verschenken")
        XCTAssertFalse(Boerse.kleinanzeigen.unverified.contains(.priceWords))
        // Vinted: „Sehr gut“ belegt; VB bei Vinted nicht belegt, also kein Wort.
        XCTAssertEqual(Boerse.vinted.words.conditionWord(grade: "very_good"), "Sehr gut")
        XCTAssertNil(Boerse.vinted.words.priceWord(.negotiable))
        // Ohne Beleg keine Wörter: eBay, willhaben, Ricardo, tutti.
        for boerse in [Boerse.ebay, .willhaben, .ricardo, .tutti] {
            XCTAssertEqual(boerse.words, BoerseWords(), boerse.name)
            XCTAssertTrue(boerse.unverified.isSuperset(of: [.conditionWords, .shippingWords, .priceWords, .fieldOrder]), boerse.name)
        }
        // Wo Wörter gesetzt, aber nicht belegt sind, ist das vermerkt.
        for boerse in Boerse.all where !boerse.words.condition.isEmpty && boerse.id != .vinted {
            XCTAssertTrue(boerse.unverified.contains(.conditionWords), boerse.name)
        }
        XCTAssertNil(Boerse.kleinanzeigen.words.conditionWord(grade: "poor"), "kein sicheres Gegenstück")
        XCTAssertEqual(Boerse.kleinanzeigen.words.shippingWord(ships: false), "Nur Abholung")
        XCTAssertNil(Boerse.kleinanzeigen.words.shippingWord(ships: nil))
    }

    // MARK: Texte

    func testTexteInBeidenSprachen() {
        let keys = ["profile.boersen", "profile.boersen.none", "boerse.setup.title", "boerse.setup.lead", "boerse.setup.none",
                    "boerse.setup.once", "boerse.setup.zip", "boerse.setup.zip.placeholder", "boerse.setup.shipping",
                    "boerse.setup.ship.yes", "boerse.setup.ship.no", "boerse.setup.price", "boerse.setup.vb.yes",
                    "boerse.setup.vb.no", "boerse.setup.privacy", "boerse.setup.finish",
                    "boerse.country.de", "boerse.country.at", "boerse.country.ch"]
        let appURL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for key in keys {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
        for lang in ["de", "en"] {
            let path = appURL.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings").path
            let text = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
            for key in keys {
                XCTAssertTrue(text.contains("\"\(key)\" ="), "\(lang): \(key) fehlt")
            }
        }
    }

    func testDatenschutzSatzEhrlich() {
        let text = T("boerse.setup.privacy")
        for phrase in ["nur auf dem iPhone", "nur auf diesem iPhone", "only on your iPhone", "only on this iPhone", "saved only"] {
            XCTAssertFalse(text.contains(phrase), phrase)
        }
        XCTAssertEqual(T("boerse.setup.lead").components(separatedBy: "%@").count - 1, 1)
    }
}
