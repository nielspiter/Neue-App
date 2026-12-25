import XCTest
@testable import Wiederwert

/// WW-0252–0254 (erste fünf Minuten, Koordination 10.12. 08:24): Börsen aus dem Fragebogen, Mediathek aus der Kamera,
/// ehrliches „geschafft“. Alles nur im neuen Ablauf.
final class WW0252FirstMinutesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    func testBoersenAusDemFragebogen() {
        XCTAssertEqual(BoerseSetup.fresh(country: .de, answered: ["vinted"]).chosen, [.vinted])
        XCTAssertEqual(BoerseSetup.fresh(country: .de, answered: ["none"]).chosen, BoerseSetup.fresh(country: .de).chosen,
                       "„keine“: Vorauswahl des Landes")
        XCTAssertEqual(BoerseSetup.fresh(country: .de, answered: []).chosen, [.kleinanzeigen, .vinted, .ebay], "übersprungen")
        XCTAssertEqual(BoerseSetup.fresh(country: .at, answered: ["kleinanzeigen", "vinted"]).chosen, [.vinted],
                       "nur Börsen des Landes")
        XCTAssertEqual(BoerseSetup.fresh(country: .ch, answered: ["kleinanzeigen"]).chosen, BoerseSetup.fresh(country: .ch).chosen)
        let name = "WW0252-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        XCTAssertEqual(BoerseSetup.answeredMarkets(defaults: defaults, newFlow: false), [], "ab Werk unverändert")
    }

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testUebergebenNurWennWirklichUebergeben() throws {
        let a = try item(), b = try item()
        a.setDraft(BoerseDraft(), on: .vinted, now: now)
        b.setDraft(BoerseDraft(), on: .vinted, now: now)
        let queue = [BoardCell(itemID: a.id, boerse: .vinted), BoardCell(itemID: b.id, boerse: .vinted)]
        XCTAssertEqual(AdQueue.handOverEnd(queue: queue, items: [a, b]), T("handover.queue.finishedNone"))
        a.recordHandedOver(.vinted, now: now)
        XCTAssertEqual(AdQueue.handOverEnd(queue: queue, items: [a, b]), T("handover.queue.finishedSome", 1, 2))
        b.recordHandedOver(.vinted, now: now)
        XCTAssertEqual(AdQueue.handOverEnd(queue: queue, items: [a, b]), T("handover.queue.finished"))
    }

    func testTexteUndQuelltext() throws {
        XCTAssertNotEqual(PhotoSequence.End.freeUsed(remaining: 2).text, PhotoSequence.End.stopped(remaining: 2).text,
                          "an der Gratis-Grenze der echte Grund")
        for key in ["photoStack.seq.free", "handover.queue.finishedNone", "handover.queue.finishedSome", "result.putAway.done",
                    "assign.done"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let root = try? String(contentsOf: app.appendingPathComponent("Sources/Views/RootView.swift"), encoding: .utf8),
              let result = try? String(contentsOf: app.appendingPathComponent("Sources/Views/ItemResultView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(root.contains("guard NewFlow.isOn, scanPreset.isEmpty else { return base }"), "Mediathek nur im neuen Ablauf")
        XCTAssertTrue(root.contains("if pendingCap == nil, !pendingPay, !photoStack.isEmpty || endedNow {"), "Ende der Reihe sichtbar")
        XCTAssertTrue(root.contains(": core.gate.freeScansLeft + core.gate.paidScansLeft"), "auch ohne Abo vorher sagen")
        XCTAssertEqual(result.components(separatedBy: "if NewFlow.isOn { Announce.sayAfterTransition(T(\"result.putAway.done\")) }")
            .count - 1, 2, "„Abgelegt“ an beiden Ablegen-Knöpfen, nur im neuen Ablauf")
    }

    /// Preis (Koordination 08:35, Fall a): Ein selbst eingegebener oder bestätigter Preis geht in jede Anzeige; ein nur
    /// vorgewählter (Orientierung) nicht – dort bleibt „Fehlt“ (Fall b, Entscheidung des Inhabers 4.11).
    func testEigenerPreisGehtInJedeAnzeige() throws {
        let setup = BoerseSetup(chosen: [.kleinanzeigen, .vinted], zip: "10115", ships: true, negotiable: true)
        let prefs = BoerseDefaults(shippingRaw: ShippingChoice.both.rawValue, carrier: "", zip: "10115", negotiable: true,
                                   signature: "")
        let thing = try item()
        thing.askingPrice = 35
        for origin in [PriceOrigin.own, .chosen, .lastSale] {
            thing.priceOrigin = origin.rawValue
            for id in [Boerse.ID.kleinanzeigen, .vinted] {
                let steps = BoerseDrafts.proposal(for: thing, boerse: Boerse.find(id), setup: setup, preferences: prefs,
                                                  showPrice: true, confirmed: [], newSurface: true)
                XCTAssertTrue(steps.contains { $0.field == .price }, "\(origin) \(id): eigener Preis fehlt")
            }
        }
        thing.priceOrigin = PriceOrigin.orientation.rawValue
        let steps = BoerseDrafts.proposal(for: thing, boerse: Boerse.find(.vinted), setup: setup, preferences: prefs,
                                          showPrice: true, confirmed: [], newSurface: true)
        XCTAssertFalse(steps.contains { $0.field == .price }, "nur vorgewählt: bleibt „Fehlt“")
    }

    /// Ehrlich an der Gratis-Grenze: Der Grund „aufgebraucht“ kommt nur, wenn nichts mehr ausgewertet werden darf.
    func testGratisGrenzeMitEchtemGrund() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let root = try? String(contentsOf: app.appendingPathComponent("Sources/Views/RootView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(root.contains("if case .stopped(let remaining) = end, !core.gate.canScan { return .freeUsed(remaining: remaining) }"))
        XCTAssertFalse(T("photoStack.seq.free").contains("Netz"))
    }

    /// WW-0255: Im neuen Ablauf geht der eigene Preis auch mit ausgeschalteter Preisorientierung in die Anzeige; ab Werk nicht.
    func testEigenerPreisUnabhaengigVomSchalter() throws {
        let setup = BoerseSetup(chosen: [.vinted], zip: "", ships: true, negotiable: nil)
        let prefs = BoerseDefaults(shippingRaw: ShippingChoice.both.rawValue, carrier: "", zip: "", negotiable: nil, signature: "")
        let thing = try item()
        thing.askingPrice = 35
        thing.priceOrigin = PriceOrigin.own.rawValue
        func hasPrice(newFlow: Bool) -> Bool {
            BoerseDrafts.proposal(for: thing, boerse: Boerse.find(.vinted), setup: setup, preferences: prefs, showPrice: false,
                                  confirmed: [], newSurface: true, newFlow: newFlow).contains { $0.field == .price }
        }
        XCTAssertTrue(hasPrice(newFlow: true), "neuer Ablauf: eigener Preis geht immer mit")
        XCTAssertFalse(hasPrice(newFlow: false), "ab Werk unverändert")
        thing.priceOrigin = PriceOrigin.orientation.rawValue
        XCTAssertFalse(hasPrice(newFlow: true), "nur vorgewählt: nie")
    }

    /// Prüfung M: Im neuen Ablauf mit ausgeschalteter Preisorientierung gilt die selbst gewählte Preisart (kein „VB“ aus der
    /// Einrichtung über einen gewählten Festpreis).
    func testPreisartBleibtEigene() throws {
        let setup = BoerseSetup(chosen: [.kleinanzeigen], zip: "", ships: true, negotiable: true)
        let thing = try item()
        thing.askingPrice = 35
        thing.priceOrigin = PriceOrigin.own.rawValue
        thing.priceKind = .fixed
        let facts = try XCTUnwrap(BoerseAssistant.facts(for: thing, boerse: Boerse.find(.kleinanzeigen), setup: setup,
                                                        showPrice: false, confirmed: [], shipping: .unset, newSurface: true,
                                                        newFlow: true))
        XCTAssertEqual(facts.price, 35)
        XCTAssertEqual(facts.priceKind, .fixed)
    }
}
