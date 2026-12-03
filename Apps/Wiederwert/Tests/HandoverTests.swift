import XCTest
import PhotoCore
@testable import Wiederwert

/// Zusatzpunkte des Urteils: W-12 (kein Feld vom vorigen Teil), W-13 (in Wiederwert fertig, Angabe bei der Plattform
/// ergänzen), W-14 (gescheiterte Auswertung zählt nicht und hinterlässt nichts).
final class HandoverTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    /// Ein zweites, ganz anderes Teil: braune Schnürschuhe ohne Marke.
    private func shoes() throws -> ResaleAnalysis {
        var analysis = try demo()
        analysis.item.title = "Braune Schnürschuhe"
        analysis.item.brand = ""
        analysis.item.category = "Halbschuhe"
        analysis.item.color = "Braun"
        analysis.listing.title = "Braune Schnürschuhe"
        analysis.listing.description = "Braune Schnürschuhe. Gepflegt, Absätze kaum abgelaufen."
        analysis.listing.hashtags = []
        analysis.condition.flaws = ["Leichte Gehspuren an der Sohle"]
        analysis.condition.summary = "Gepflegt, Absätze kaum abgelaufen."
        analysis.evidence = FactEvidence(kind: "Form und Schnürung", brand: nil, size: nil, material: nil, model: nil)
        analysis.itemGroup = "sneakers_shoes"
        return analysis
    }

    private func item(_ analysis: ResaleAnalysis, photo: [UInt8], price: Double = 0, origin: PriceOrigin = .none,
                      market: ListingPlatform = .vinted, ready: Bool = true) -> ClosetItem {
        let item = ClosetItem(analysis: analysis, photo: Data(photo), strategy: .fair)
        item.marketplace = market.rawValue
        item.askingPrice = price
        item.priceOrigin = origin.rawValue
        if price > 0 { item.stage = .priced }
        if ready { item.listingReadyAt = .now }
        return item
    }

    // MARK: W-12

    /// Zwei Teile nacheinander, je Plattform: Der Teilen-Inhalt des zweiten enthält nichts vom ersten
    /// (Titel, Beschreibung, Mangel, Preis, Foto), auch nicht über eigene Textänderungen am ersten Teil.
    func testHandoverPayloadIsBuiltFromOneItemOnly() throws {
        let first = item(try demo(), photo: [1, 2, 3], price: 37, origin: .own)
        let second = item(try shoes(), photo: [9, 8, 7])
        let firstOnly = ["Lindholm", "Aran", "Zopfmuster", "Knötchen", Money.format(37, currency: "EUR"), "MEIN ALTER TITEL", "MEIN ALTER TEXT"]
        for platform in ListingPlatform.allCases {
            // Eigene Änderungen am ersten Teil, so wie sie in der Ansicht liegen bleiben könnten.
            let edits = ["\(platform.rawValue).title": "MEIN ALTER TITEL", "\(platform.rawValue).text": "MEIN ALTER TEXT"]
            let a = try XCTUnwrap(Selling.handoverPayload(for: first, platform: platform, edits: edits, editsOwner: first.id, shipping: .unset))
            XCTAssertEqual(a.title, "MEIN ALTER TITEL", "eigene Änderungen gelten am eigenen Teil")
            XCTAssertEqual(a.photo, Data([1, 2, 3]))

            let b = try XCTUnwrap(Selling.handoverPayload(for: second, platform: platform, edits: edits, editsOwner: first.id, shipping: .unset))
            XCTAssertEqual(b.itemID, second.id)
            XCTAssertEqual(b.platform, platform)
            XCTAssertEqual(b.photo, Data([9, 8, 7]), "Foto des zweiten Teils, nicht des ersten")
            XCTAssertTrue(b.title.contains("Schnürschuhe"), b.title)
            XCTAssertTrue(b.text.contains("Gehspuren"), "der Mangel des zweiten Teils bleibt: \(b.text)")
            for word in firstOnly {
                XCTAssertFalse(b.shareText.contains(word), "\(platform.name): „\(word)“ stammt vom vorigen Teil")
            }
            XCTAssertNotEqual(a.owner, b.owner)
            XCTAssertTrue(b.gaps.contains(.price), "ohne Preis übergeben: Preis wird benannt, nicht vom vorigen Teil übernommen")

            // Der Preis des ersten Teils steht in seinem Inserat, nie im zweiten.
            let plain = try XCTUnwrap(Selling.handoverPayload(for: first, platform: platform, shipping: .unset))
            XCTAssertTrue(plain.text.contains(Money.format(37, currency: "EUR")), plain.text)
            XCTAssertFalse(plain.title.contains("MEIN ALTER"), "ohne Besitzer keine Änderungen")
            XCTAssertFalse(plain.gaps.contains(.price))
        }
        // Je Plattform ein eigener Besitzer: Ein für Vinted kopierter Text gilt nicht für eBay.
        XCTAssertNotEqual(Selling.clipboardOwner(itemID: first.id, platform: .vinted), Selling.clipboardOwner(itemID: first.id, platform: .ebay))
    }

    /// Die Zwischenablage wird beim Öffnen eines anderen Teils oder beim Plattformwechsel nicht mit alten Daten
    /// weiterverwendet: Liegt noch der eigene Text des vorigen Teils darin, wird sie geleert.
    func testClipboardOfPreviousItemIsNotReused() {
        let a = UUID(), b = UUID()
        let ownerA = Selling.clipboardOwner(itemID: a, platform: .vinted)
        let note = ClipboardNote(owner: ownerA, changeCount: 12)
        // Dasselbe Teil, dieselbe Plattform: bleibt.
        XCTAssertFalse(Selling.clipboardIsStale(note: note, currentOwner: ownerA, changeCount: 12))
        // Anderes Teil: leeren.
        XCTAssertTrue(Selling.clipboardIsStale(note: note, currentOwner: Selling.clipboardOwner(itemID: b, platform: .vinted), changeCount: 12))
        // Dasselbe Teil, andere Plattform: der Text passt nicht mehr, leeren.
        XCTAssertTrue(Selling.clipboardIsStale(note: note, currentOwner: Selling.clipboardOwner(itemID: a, platform: .kleinanzeigen), changeCount: 12))
        // Inzwischen hat der Verkäufer anderswo etwas kopiert: nicht anfassen.
        XCTAssertFalse(Selling.clipboardIsStale(note: note, currentOwner: Selling.clipboardOwner(itemID: b, platform: .vinted), changeCount: 13))
        // Wiederwert hat noch nichts kopiert: nicht anfassen.
        XCTAssertFalse(Selling.clipboardIsStale(note: nil, currentOwner: ownerA, changeCount: 12))
    }

    // MARK: W-13

    func testMissingPlatformFieldsAreNamedNotInvented() {
        XCTAssertEqual(Selling.platformGaps(platform: .vinted, hasPrice: false, needsSize: true, hasSize: false), [.price, .size])
        XCTAssertEqual(Selling.platformGaps(platform: .vinted, hasPrice: true, needsSize: true, hasSize: false), [.size])
        XCTAssertEqual(Selling.platformGaps(platform: .ebay, hasPrice: false, needsSize: true, hasSize: true), [.price])
        XCTAssertEqual(Selling.platformGaps(platform: .vinted, hasPrice: true, needsSize: true, hasSize: true), [])
        XCTAssertEqual(Selling.platformGaps(platform: .vinted, hasPrice: true, needsSize: false, hasSize: false), [], "Tasche: keine Größe nötig")
        XCTAssertEqual(Selling.platformGaps(platform: .kleinanzeigen, hasPrice: true, needsSize: true, hasSize: false), [], "dort ist die Größe freiwillig")
        XCTAssertEqual(Selling.gapText([.price, .size]), "\(T("gap.price")) \(T("gap.and")) \(T("gap.size"))")
        // Reine Regel: nur nach der Übergabe, nie zurück zu „Angaben prüfen“, nie von selbst online.
        XCTAssertEqual(Selling.nextTask(stage: .priced, listingReadyAt: .now, factsConfirmed: true, priceOpen: false, platformGaps: true), .completeAtPlatform)
        XCTAssertEqual(Selling.nextTask(stage: .priced, listingReadyAt: .now, factsConfirmed: true, priceOpen: false, platformGaps: false), .putOnline)
        XCTAssertEqual(Selling.nextTask(stage: .valued, listingReadyAt: nil, factsConfirmed: true, priceOpen: false, platformGaps: true), .handOver)
        XCTAssertEqual(Selling.nextTask(stage: .valued, listingReadyAt: nil, factsConfirmed: false, priceOpen: false, platformGaps: true), .checkFacts)
        XCTAssertEqual(Selling.nextTask(stage: .listed, listingReadyAt: .now, factsConfirmed: true, priceOpen: false, platformGaps: true), .enterSale)
        XCTAssertTrue(StackTask.completeAtPlatform.needsYou)
    }

    /// Ein Teil, das bewusst ohne Preis übergeben wurde, steht im Zustand „In Wiederwert fertig, Preis bei Vinted ergänzen“:
    /// nicht in „Angaben prüfen“, nicht als vollständige Übergabe, und online erst nach der Bestätigung des Verkäufers.
    func testItemWithoutPriceWaitsAtPlatformUntilSellerConfirmsOnline() throws {
        var sized = try shoes()
        sized.item.size = "42"
        sized.evidence?.size = "Sohle innen"
        let noPrice = item(sized, photo: [1])
        XCTAssertEqual(noPrice.priceOrigin, PriceOrigin.none.rawValue)
        XCTAssertEqual(Selling.platformGaps(of: noPrice), [.price])
        XCTAssertEqual(Selling.stackStatus(of: noPrice), .ready, "nicht zurück unter „Angaben prüfen“")
        XCTAssertEqual(Selling.nextTask(of: noPrice), .completeAtPlatform)
        XCTAssertTrue(Selling.awaitsPlatform(noPrice))
        XCTAssertFalse(Selling.handoverComplete(noPrice), "die Übergabe zählt nicht als vollständig")
        XCTAssertTrue(Selling.isOpenInStack(noPrice), "Nr. 37: bleibt überall offen")
        let title = try XCTUnwrap(Selling.taskTitle(of: noPrice))
        XCTAssertEqual(title, T("stack.task.completeAtPlatform.named", T("gap.price"), "Vinted"))
        XCTAssertTrue(title.contains("Vinted") && title.contains(T("gap.price")), title)
        XCTAssertFalse(title.contains("€"), "benannt, nicht erfunden: keine Zahl in der Aufgabe")
        XCTAssertEqual(Selling.platformStateText(of: noPrice), T("stack.state.atPlatform", T("gap.price"), "Vinted"))
        XCTAssertEqual(Selling.needingYou([noPrice]).map(\.id), [noPrice.id], "zählt bei „… brauchen dich“ mit")
        XCTAssertNotEqual(noPrice.stage, .listed, "ohne Bestätigung nie online")
        XCTAssertNil(noPrice.listedAt)

        // Fehlende Größe bei Kleidung: wird ebenfalls benannt, ohne dass eine Größe dazukommt.
        let noSize = item(try shoes(), photo: [2], price: 30, origin: .own)
        XCTAssertEqual(Selling.platformGaps(of: noSize), [.size])
        XCTAssertEqual(Selling.taskTitle(of: noSize), T("stack.task.completeAtPlatform.named", T("gap.size"), "Vinted"))
        let handedOver = try XCTUnwrap(Selling.handoverPayload(for: noSize, platform: .vinted, shipping: .unset))
        XCTAssertFalse(handedOver.isComplete)
        XCTAssertFalse(handedOver.text.contains(T("check.size") + ":"), "keine erfundene Größe im Text: \(handedOver.text)")
        XCTAssertEqual(Selling.platformGaps(of: noSize, platform: .kleinanzeigen), [])
        // Eine Tasche braucht keine Größe.
        var bag = try shoes()
        bag.itemGroup = "bag"
        XCTAssertFalse(Selling.needsSize(bag))
        XCTAssertTrue(Selling.needsSize(try demo()), "ältere Antwort ohne Gruppe: Strickpullover ist Kleidung")

        // Vollständig: Preis vom Verkäufer und belegte Größe. Dann bleibt nur „Online stellen“.
        let complete = item(sized, photo: [3], price: 30, origin: .own)
        XCTAssertEqual(Selling.platformGaps(of: complete), [])
        XCTAssertEqual(Selling.nextTask(of: complete), .putOnline)
        XCTAssertTrue(Selling.handoverComplete(complete))
        XCTAssertFalse(Selling.isOpenInStack(complete))
        XCTAssertNil(Selling.platformStateText(of: complete))

        // Noch nicht übergeben: erst übergeben, der Zustand beginnt danach.
        let fresh = item(sized, photo: [4], ready: false)
        fresh.confirmedFacts = Set(Selling.requiredFacts(sized).map(\.id))
        XCTAssertEqual(Selling.nextTask(of: fresh), .handOver)
        XCTAssertFalse(Selling.handoverComplete(fresh))

        // Abschnitte der Liste: erst „In Wiederwert fertig, bei der Plattform ergänzen“, dann „Inserat fertig“.
        let sections = Selling.stackSections([complete, noPrice, noSize])
        XCTAssertEqual(sections.map(\.atPlatform), [true, false])
        XCTAssertEqual(Set(sections[0].items.map(\.id)), [noPrice.id, noSize.id])
        XCTAssertEqual(sections[1].items.map(\.id), [complete.id])
        XCTAssertEqual(sections[0].title, T("stack.section.atPlatform"))
        XCTAssertEqual(Set(sections.map(\.id)).count, sections.count)

        // Erst die Bestätigung des Verkäufers („Ja, ist online“) beendet den Zustand.
        noPrice.stage = .listed
        noPrice.listedAt = .now
        XCTAssertEqual(Selling.stackStatus(of: noPrice), .online)
        XCTAssertEqual(Selling.nextTask(of: noPrice), .enterSale)
        XCTAssertFalse(Selling.awaitsPlatform(noPrice))
    }

    // MARK: W-14

    /// Kein brauchbares Ergebnis: kein Gratis-Teil, nichts zum Ablegen, statt der Ergebnisseite ein klarer Hinweis.
    func testUnusableAnalysisCountsNothingAndStoresNothing() throws {
        let good = try demo()
        XCTAssertEqual(Selling.scanVerdict(good), .usable)
        XCTAssertTrue(Selling.countsAsFreeItem(good, isDemo: false))
        XCTAssertTrue(Selling.mayStore(good))
        XCTAssertNil(ScanFailure.rejection(good, noItemBody: "x"))
        // Beispiel-Ergebnis (Auswertung nicht eingerichtet) verbraucht kein Gratis-Teil.
        XCTAssertFalse(Selling.countsAsFreeItem(good, isDemo: true))

        var nothing = good
        nothing.isFashionItem = false
        XCTAssertEqual(Selling.scanVerdict(nothing), .notSellable)
        XCTAssertFalse(Selling.countsAsFreeItem(nothing, isDemo: false))
        XCTAssertFalse(Selling.mayStore(nothing))
        XCTAssertEqual(ScanFailure.rejection(nothing, noItemBody: "x")?.title, T("result.none.title"))

        // Die Antwort kam an, ist aber leer: kein scheinbar fertiger Entwurf.
        var empty = good
        empty.item.title = ""
        empty.item.category = ""
        empty.listing.title = " "
        empty.listing.description = ""
        XCTAssertEqual(Selling.scanVerdict(empty), .incomplete)
        XCTAssertFalse(Selling.countsAsFreeItem(empty, isDemo: false))
        XCTAssertFalse(Selling.mayStore(empty))
        let rejection = try XCTUnwrap(ScanFailure.rejection(empty, noItemBody: "x"))
        XCTAssertEqual(rejection.title, T("scan.incomplete.title"))
        XCTAssertEqual(rejection.tip, T("scan.incomplete.body"))
        // Die Wortlaute der Fehlerseite des Kerns sind gesetzt (kein Gratis-Teil, „Noch einmal“).
        XCTAssertEqual(AppRecipe.config.texts["failure.notCounted"], T("core.failure.notCounted"))
        XCTAssertEqual(AppRecipe.config.texts["common.retry"], T("core.common.retry"))
    }

    // MARK: Datenzusage (B-3)

    /// Die Zustimmungs-Seite nennt in den Worten der App, was an wen geht, und die eBay-Suche getrennt.
    /// Platzhalter müssen zum Kern passen (%@ = Name des KI-Dienstes).
    func testConsentTextsNameWhatGoesWhere() {
        let texts = AppRecipe.config.texts
        for key in ["consent.what.title", "consent.what.lead", "consent.who.title", "consent.who.lead", "consent.stays.title",
                    "consent.stays.lead", "consent.details.text", "consent.fine", "settings.privacy.title", "settings.privacy.body"] {
            let own = texts[key] ?? ""
            XCTAssertFalse(own.isEmpty || own.hasPrefix("core."), "Text fehlt: \(key)")
            let expected = ["consent.who.title", "consent.who.lead", "settings.privacy.body"].contains(key) ? 1 : 0
            XCTAssertEqual(own.components(separatedBy: "%@").count - 1, expected, "Platzhalter wie im Kern: \(key)")
            XCTAssertFalse(own.contains("%d") || own.contains("$"), key)
        }
        XCTAssertTrue(T("consent.note.ebay").contains("eBay"))
        XCTAssertEqual(AppRecipe.scanConfig(answers: OnboardingStore.load()).consentNote, T("consent.note.ebay"))
    }
}
