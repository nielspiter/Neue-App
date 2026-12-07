import XCTest
import SwiftData
import UIKit
@testable import Wiederwert

/// WW-0071: Einstell-Assistent Etappe 1b. Je Börse Felder in der Reihenfolge des Formulars, Auswahlfelder in den Wörtern
/// der Börse (unbelegt: Text von Wiederwert unverändert), großer Knopf „kopieren und öffnen“, bei Kleinanzeigen nur die
/// Beschreibung, Zwischenablage nur auf diesem Gerät mit Ablauf, Häkchen „eingestellt“ bleibt nach Neustart.
/// Fester Zeitpunkt und feste Zeitzone (Europe/Berlin), nie `Date()`.
final class WW0071BoerseAssistantTests: XCTestCase {
    private static let berlin = TimeZone(identifier: "Europe/Berlin")!

    /// 7.12.2026, 13:00 Uhr in Berlin.
    private static var fixedNow: Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = berlin
        return calendar.date(from: DateComponents(year: 2026, month: 12, day: 7, hour: 13, minute: 0))!
    }

    private func facts(category: String? = "Damen > Kleidung > Pullover") -> BoerseItemFacts {
        BoerseItemFacts(title: "Aran-Pullover grün", description: "Klassischer Aran-Pullover.\nZustand: Sehr gut",
                        conditionGrade: "very_good", conditionText: "Sehr gut (App)", categoryPath: category,
                        brand: "Lindholm Strick", size: "M", price: 30, priceKind: .negotiable, ships: true,
                        parcel: "Päckchen S", zip: "10115")
    }

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    // MARK: Reihenfolge und Wörter je Börse (Daten)

    func testVintedReihenfolgeUndWoerter() {
        let steps = BoerseAssistant.steps(for: .vinted, facts: facts())
        XCTAssertEqual(steps.map(\.field), [.title, .description, .category, .brand, .size, .condition, .price, .parcelSize],
                       "Formular-Reihenfolge von Vinted; Fotos und Farbe ohne Zeile")
        let condition = steps.first { $0.field == .condition }
        XCTAssertEqual(condition?.value, "Sehr gut")
        XCTAssertEqual(condition?.source, .boerseWord)
        XCTAssertEqual(steps.first { $0.field == .price }?.value, "30", "nur die Zahl")
        XCTAssertEqual(steps.first { $0.field == .parcelSize }?.source, .appText, "Paketgrößen-Wörter von Vinted unbelegt")
        XCTAssertEqual(BoerseAssistant.copySteps(steps).map(\.field), [.title, .description, .brand, .size, .price])
        XCTAssertNil(steps.first { $0.field == .priceKind }, "Vinted hat kein Feld Preisart")
    }

    func testKleinanzeigenNurBeschreibungKopieren() {
        let steps = BoerseAssistant.steps(for: .kleinanzeigen, facts: facts())
        XCTAssertEqual(steps.map(\.field), [.category, .price, .priceKind, .description, .condition, .shipping, .location])
        XCTAssertFalse(steps.contains { $0.field == .title }, "Den Titel setzt die Kleinanzeigen-KI")
        XCTAssertEqual(BoerseAssistant.copySteps(steps).map(\.field), [.description])
        XCTAssertEqual(steps.first { $0.field == .priceKind }?.value, "VB")
        XCTAssertEqual(steps.first { $0.field == .priceKind }?.source, .boerseWord)
        XCTAssertEqual(steps.first { $0.field == .shipping }?.value, "Versand möglich")
        XCTAssertEqual(steps.first { $0.field == .condition }?.value, "Sehr gut")
        for field in BoerseField.allCases {
            XCTAssertEqual(BoerseAssistant.copies(field, on: .kleinanzeigen), field == .description, field.rawValue)
        }
    }

    func testWillhabenUnbelegtZeigtWiederwertText() {
        let steps = BoerseAssistant.steps(for: .willhaben, facts: facts(category: nil))
        XCTAssertEqual(steps.map(\.field), [.title, .condition, .description, .price, .shipping, .location])
        let condition = steps.first { $0.field == .condition }
        XCTAssertEqual(condition?.value, "Sehr gut (App)", "kein erfundenes Börsen-Wort")
        XCTAssertEqual(condition?.source, .appText)
        XCTAssertEqual(steps.first { $0.field == .shipping }?.source, .appText)
        XCTAssertTrue(steps.allSatisfy { $0.source == .appText }, "willhaben hat keine belegten Wörter")
    }

    func testEbayUnbelegtZeigtWiederwertText() {
        let steps = BoerseAssistant.steps(for: .ebay, facts: facts(category: nil))
        XCTAssertEqual(steps.map(\.field), [.title, .condition, .brand, .size, .description, .price, .shipping])
        XCTAssertEqual(steps.first { $0.field == .condition }?.source, .appText)
        XCTAssertEqual(steps.first { $0.field == .condition }?.value, "Sehr gut (App)")
        XCTAssertEqual(BoerseAssistant.copySteps(steps).map(\.field), [.title, .brand, .size, .description, .price])
    }

    func testStufeOhneBoersenWortBleibtAppText() {
        var f = facts()
        f.conditionGrade = "poor"
        f.conditionText = "Stark getragen"
        let condition = BoerseAssistant.steps(for: .vinted, facts: f).first { $0.field == .condition }
        XCTAssertEqual(condition?.value, "Stark getragen")
        XCTAssertEqual(condition?.source, .appText)
    }

    func testLeereAngabenErgebenKeineZeile() {
        var f = facts(category: nil)
        f.brand = ""; f.size = ""; f.price = nil; f.priceKind = nil; f.ships = nil; f.parcel = nil; f.zip = ""
        for boerse in Boerse.all {
            let fields = BoerseAssistant.steps(for: boerse, facts: f).map(\.field)
            XCTAssertTrue(Set(fields).isSubset(of: [.title, .description, .condition]), "\(boerse.id): \(fields)")
            XCTAssertTrue(fields.contains(.description), "Beschreibung gibt es immer: \(boerse.id)")
        }
    }

    func testReihenfolgeFolgtDemDatenmodell() {
        for boerse in Boerse.all {
            let fields = BoerseAssistant.steps(for: boerse, facts: facts()).map(\.field)
            let order = boerse.fields.filter { fields.contains($0) }
            XCTAssertEqual(fields, order, "\(boerse.id)")
        }
    }

    func testPreisNurAlsZahl() {
        XCTAssertEqual(BoerseAssistant.priceCopyText(30), "30")
        XCTAssertEqual(BoerseAssistant.priceCopyText(12.5), "12,50")
        XCTAssertEqual(BoerseAssistant.priceCopyText(9.99), "9,99")
        XCTAssertEqual(BoerseAssistant.priceCopyText(1250), "1250")
    }

    // MARK: Der große Knopf

    func testGrosserKnopfFeldFuerFeld() {
        let steps = BoerseAssistant.steps(for: .vinted, facts: facts())
        let copy = BoerseAssistant.copySteps(steps)
        XCTAssertEqual(BoerseAssistant.mainAction(steps: steps, next: 0, listed: false), .copyAndOpen(copy[0], first: true))
        XCTAssertEqual(copy[0].field, .title, "zuerst „Titel kopieren und Vinted öffnen“")
        XCTAssertEqual(BoerseAssistant.mainAction(steps: steps, next: 1, listed: false), .copyAndOpen(copy[1], first: false))
        XCTAssertEqual(copy[1].field, .description, "nach der Rückkehr die Beschreibung")
        XCTAssertEqual(BoerseAssistant.mainAction(steps: steps, next: copy.count, listed: false), .markListed)
        XCTAssertEqual(BoerseAssistant.mainAction(steps: steps, next: 0, listed: true), .done)
        for action in [BoerseAssistant.MainAction.copyAndOpen(copy[0], first: true), .copyAndOpen(copy[1], first: false),
                       .markListed, .done] {
            XCTAssertTrue(BoerseAssistant.mainTitle(action, boerse: .vinted).contains("Vinted"))
        }
    }

    func testKleinanzeigenErsterKnopfIstBeschreibung() {
        let steps = BoerseAssistant.steps(for: .kleinanzeigen, facts: facts())
        guard case .copyAndOpen(let step, true) = BoerseAssistant.mainAction(steps: steps, next: 0, listed: false) else {
            return XCTFail("erster Knopf fehlt")
        }
        XCTAssertEqual(step.field, .description)
        XCTAssertEqual(BoerseAssistant.mainAction(steps: steps, next: 1, listed: false), .markListed)
    }

    // MARK: Aus einem echten Teil

    func testAngabenAusDemTeilMitZustandUndMassen() throws {
        let analysis = try demo()
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        item.askingPrice = 30
        item.priceOrigin = PriceOrigin.own.rawValue
        item.stage = .priced
        item.lengthCm = 60
        let setup = BoerseSetup(chosen: [.kleinanzeigen, .vinted, .willhaben], zip: "10115", ships: true, negotiable: true)
        let dims = try XCTUnwrap(ItemDimensions.line(of: item))

        let ka = try XCTUnwrap(BoerseAssistant.facts(for: item, boerse: .kleinanzeigen, setup: setup, showPrice: true,
                                                     confirmed: item.confirmedFacts, shipping: .unset, newSurface: true))
        XCTAssertTrue(ka.description.contains(dims), "Maße in der Beschreibung")
        XCTAssertTrue(ka.description.contains(analysis.condition.title), "Zustand in der Beschreibung")
        XCTAssertEqual(ka.priceKind, .negotiable, "VB aus der Einrichtung, weil am Teil keine Preisart gewählt ist")
        XCTAssertEqual(ka.zip, "10115")
        let kaSteps = BoerseAssistant.steps(for: .kleinanzeigen, facts: ka)
        XCTAssertEqual(kaSteps.first { $0.field == .priceKind }?.value, "VB")
        XCTAssertEqual(kaSteps.first { $0.field == .condition }?.value, "Sehr gut", "Demo-Teil ist „very_good“")

        let vinted = try XCTUnwrap(BoerseAssistant.facts(for: item, boerse: .vinted, setup: setup, showPrice: true,
                                                         confirmed: item.confirmedFacts, shipping: .unset, newSurface: true))
        let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, showPrice: true,
                                                            confirmed: item.confirmedFacts, shipping: .unset, newSurface: true))
        XCTAssertEqual(vinted.title, payload.title, "derselbe Text wie bei der Übergabe")
        XCTAssertEqual(vinted.description, payload.text)

        let willhaben = try XCTUnwrap(BoerseAssistant.facts(for: item, boerse: .willhaben, setup: setup, showPrice: true,
                                                            confirmed: item.confirmedFacts, shipping: .unset, newSurface: true))
        XCTAssertNil(willhaben.categoryPath, "kein Kategoriepfad einer anderen Börse")
        XCTAssertFalse(willhaben.title.isEmpty)
        XCTAssertTrue(willhaben.description.contains(dims))
        XCTAssertFalse(willhaben.description.contains("#"), "keine Vinted-Suchwörter")

        let noPrice = try XCTUnwrap(BoerseAssistant.facts(for: item, boerse: .vinted, setup: setup, showPrice: false,
                                                          confirmed: item.confirmedFacts, shipping: .unset, newSurface: true))
        XCTAssertNil(noPrice.price)
        XCTAssertNil(noPrice.priceKind, "ohne eigenen Preis keine Preisart aus der Einrichtung")
    }

    // MARK: Zwischenablage

    func testZwischenablageNurAufDiesemGeraetMitAblauf() {
        let options = BoerseClipboard.options(now: Self.fixedNow)
        XCTAssertEqual(options[.localOnly] as? Bool, true)
        let expiry = options[.expirationDate] as? Date
        XCTAssertEqual(expiry, Self.fixedNow.addingTimeInterval(600))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = Self.berlin
        XCTAssertEqual(expiry.map { calendar.component(.hour, from: $0) }, 13)
        XCTAssertEqual(expiry.map { calendar.component(.minute, from: $0) }, 10)
        XCTAssertEqual(BoerseClipboard.lifetime, 600)
        XCTAssertEqual(options.count, 2)
        let items = BoerseClipboard.items("Titel")
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.count, 1, "nur reiner Text")
        XCTAssertEqual(items.first?.values.first as? String, "Titel")
    }

    func testMerkzettelPasstZurUebergabe() {
        let id = UUID()
        for platform in ListingPlatform.allCases {
            let boerse = Boerse.find(Boerse.ID(rawValue: platform.rawValue)!)
            XCTAssertEqual(boerse.clipboardOwner(itemID: id), Selling.clipboardOwner(itemID: id, platform: platform))
        }
        let note = ClipboardNote(owner: Boerse.vinted.clipboardOwner(itemID: id), changeCount: 5)
        XCTAssertTrue(Selling.clipboardIsStale(note: note, currentOwner: Boerse.willhaben.clipboardOwner(itemID: id), changeCount: 5))
        XCTAssertFalse(Selling.clipboardIsStale(note: note, currentOwner: Boerse.vinted.clipboardOwner(itemID: id), changeCount: 5))
    }

    // MARK: Börse öffnen

    func testOeffnenErstAppDannSafari() async {
        var calls: [(URL, Bool)] = []
        let app = await PlatformOpening.open(boerse: Boerse.vinted) { url, appOnly in calls.append((url, appOnly)); return appOnly }
        XCTAssertEqual(app, .app)
        XCTAssertEqual(calls.first?.0, Boerse.vinted.appLink)
        XCTAssertEqual(calls.first?.1, true)

        calls = []
        let web = await PlatformOpening.open(boerse: Boerse.kleinanzeigen) { url, appOnly in calls.append((url, appOnly)); return !appOnly }
        XCTAssertEqual(web, .web)
        XCTAssertEqual(calls.count, 2)
        XCTAssertNotNil(Boerse.kleinanzeigen.appStoreLink, "Hinweis auf den App Store möglich")

        calls = []
        let failed = await PlatformOpening.open(boerse: Boerse.willhaben) { url, appOnly in calls.append((url, appOnly)); return false }
        XCTAssertEqual(failed, .failed)
        XCTAssertEqual(calls.count, 2, "willhaben: App-Link und Startseite sind dieselbe Adresse")
    }

    @MainActor
    func testFotoAnschlussIstOhneWW0072Leer() {
        XCTAssertNil(BoersePhotoHook.prepare)
    }

    // MARK: Häkchen „eingestellt“

    func testHaekchenText() {
        XCTAssertEqual(BoerseListed.ids("willhaben,unbekannt,vinted,vinted"), [.vinted, .willhaben])
        XCTAssertEqual(BoerseListed.setting("", .ebay, listed: true), "ebay")
        XCTAssertEqual(BoerseListed.setting("ebay", .kleinanzeigen, listed: true), "kleinanzeigen,ebay")
        XCTAssertEqual(BoerseListed.setting("kleinanzeigen,ebay", .kleinanzeigen, listed: false), "ebay")
        XCTAssertEqual(BoerseListed.setting("ebay", .ebay, listed: true), "ebay", "keine Doppelten")
    }

    func testHaekchenBleibtNachNeustart() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("WW0071-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("Teile.store")
        let analysis = try demo()
        var id = UUID()
        try autoreleasepool {
            let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
            id = item.id
            XCTAssertEqual(item.listedBoersen, [], "neu: nirgends eingestellt")
            item.listedBoersen = [.willhaben, .vinted]
            context.insert(item)
            try context.save()
        }
        // „Neustart“: dieselbe Datei mit einem neuen Speicher öffnen.
        try autoreleasepool {
            let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(url: url))
            let items = try ModelContext(container).fetch(FetchDescriptor<ClosetItem>())
            let item = try XCTUnwrap(items.first { $0.id == id })
            XCTAssertEqual(item.listedBoersen, [.vinted, .willhaben])
            XCTAssertTrue(item.isListed(on: .vinted))
            XCTAssertFalse(item.isListed(on: .ebay))
        }
    }
}
