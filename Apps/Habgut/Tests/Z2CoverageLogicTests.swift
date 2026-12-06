import XCTest
import SwiftData
import PhotoCore
@testable import Habgut

/// Paket DA-0017: Tests für Logik-Dateien ohne bisherigen Test (L10n, Recipe, Lock).
final class Z2CoverageLogicTests: XCTestCase {
    private let badgeKey = "z2coverage.badges"

    @MainActor
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Room.self, Item.self, ItemPhoto.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// Setzt einen UserDefaults-Wert und stellt ihn am Testende wieder her.
    private func preserve(_ keys: [String]) {
        let defaults = UserDefaults.standard
        let saved = keys.map { ($0, defaults.object(forKey: $0)) }
        addTeardownBlock {
            for (key, value) in saved {
                if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
            }
        }
    }

    // MARK: L10n.swift

    func testTranslationLookupAndFormat() {
        XCTAssertNotEqual(T("lock.title"), "lock.title", "Schlüssel muss übersetzt sein")
        XCTAssertFalse(T("lock.title").isEmpty)
        XCTAssertEqual(T("lock.title.gibt.es.nicht"), "lock.title.gibt.es.nicht", "Unbekannter Schlüssel bleibt sichtbar")
        let withArg = T("scan.title.room", "Küche")
        XCTAssertTrue(withArg.contains("Küche"), withArg)
        XCTAssertFalse(withArg.contains("%@"), withArg)
    }

    func testNumberFormatting() {
        func digits(_ text: String) -> String { text.filter(\.isNumber) }
        XCTAssertEqual(digits((2_450.0).whole), "2450")
        XCTAssertEqual(digits((1_234.4).whole), "1234")
        XCTAssertEqual(digits((1_234.6).whole), "1235")
        XCTAssertEqual(digits((0.0).whole), "0")
        XCTAssertEqual(digits((72.5).oneDecimal), "725")
        XCTAssertEqual(digits((72.0).oneDecimal), "720", "Eine Nachkommastelle bleibt auch bei ganzen Zahlen")
    }

    // MARK: Recipe.swift

    func testRecipeConfig() {
        XCTAssertEqual(AppRecipe.appID, "inventory")
        XCTAssertEqual(AppRecipe.config.id, AppRecipe.appID)
        XCTAssertEqual(AppRecipe.config.displayName, "Habgut")
        XCTAssertEqual(AppRecipe.config.freeScans, 5)
        XCTAssertNil(AppRecipe.config.subscriptions.weeklyID, "Kein Wochenabo")
        XCTAssertNotNil(AppRecipe.config.subscriptions.monthlyID)
        XCTAssertFalse(AppRecipe.config.subscriptions.yearlyID.isEmpty)
        XCTAssertNil(AppRecipe.config.minimumAge)
        XCTAssertFalse(AppRecipe.config.showsEatingDisorderHelp)
        XCTAssertFalse(AppRecipe.config.showsMedicalDisclaimer)
        XCTAssertNotNil(AppRecipe.config.legal.support)
    }

    func testPaywallContentIsComplete() {
        XCTAssertFalse(AppRecipe.paywall.headline.isEmpty)
        XCTAssertEqual(AppRecipe.paywall.benefits.count, 5)
        XCTAssertEqual(Set(AppRecipe.paywall.benefits.map(\.id)).count, 5, "Jeder Vorteil hat einen eigenen Text")
        for benefit in AppRecipe.paywall.benefits {
            XCTAssertFalse(benefit.text.isEmpty)
            XCTAssertFalse(benefit.text.hasPrefix("paywall."), "Text ist nicht übersetzt: \(benefit.text)")
        }
    }

    func testBadgesAreUniqueAndTranslated() {
        let ids = AppRecipe.badges.map(\.id)
        XCTAssertEqual(ids.count, 8)
        XCTAssertEqual(Set(ids).count, ids.count)
        for badge in AppRecipe.badges {
            XCTAssertNotEqual(badge.title, "badge.\(badge.id)")
            XCTAssertNotEqual(badge.detail, "badge.\(badge.id).d")
            XCTAssertFalse(badge.systemImage.isEmpty)
        }
    }

    func testQuestionnaireStructure() {
        let questions = AppRecipe.questions
        XCTAssertEqual(questions.map(\.id), ["welcome", "rooms", "insured"])
        if case .multiChoice(let options) = questions[1].kind {
            XCTAssertEqual(options.map(\.id), [RoomKind.living, .kitchen, .bedroom, .kids, .bathroom, .office, .hallway, .basement, .garage].map(\.rawValue))
        } else {
            XCTFail("Räume sind eine Mehrfachauswahl")
        }
        if case .number(_, let range, _, let defaultValue) = questions[2].kind {
            XCTAssertEqual(range.lowerBound, 0)
            XCTAssertEqual(defaultValue(OnboardingAnswers()), 0, "Kein Vorschlag: 0 heißt weiß ich nicht")
        } else {
            XCTFail("Versicherungssumme ist eine Zahl")
        }
    }

    @MainActor
    func testScanConfigWithoutAndWithRoom() throws {
        let plain = AppRecipe.scanConfig(room: nil)
        XCTAssertEqual(plain.title, T("scan.title"))
        XCTAssertEqual(plain.tips.count, 3)
        XCTAssertEqual(plain.analyzingSteps.count, 4)
        XCTAssertEqual(plain.extraShots.count, 2)
        XCTAssertNil(plain.context()["room"])
        XCTAssertNil(plain.context()["known_items"])

        let context = ModelContext(try container())
        let kitchen = Room(kind: .kitchen, name: "Küche unten")
        context.insert(kitchen)
        let pot = Item(name: "Topf", category: .kitchenware)
        context.insert(pot)
        pot.room = kitchen
        let scan = AppRecipe.scanConfig(room: kitchen)
        XCTAssertEqual(scan.title, T("scan.title.room", "Küche unten"))
        XCTAssertEqual(scan.context()["room"], "kitchen")
        XCTAssertEqual(scan.context()["known_items"], "Topf")
    }

    func testContextIsEmptyAndPersonalDataFree() {
        XCTAssertTrue(AppRecipe.context(answers: OnboardingAnswers(values: ["insured": "50000"])).isEmpty)
    }

    func testHouseholdAdoptAndChosenRooms() {
        preserve([Household.areaKey, Household.insuredKey])
        Household.area = 0
        Household.insured = 0
        Household.adopt(OnboardingAnswers(values: ["insured": "45000", "area": "78"]))
        XCTAssertEqual(Household.insured, 45_000)
        XCTAssertEqual(Household.area, 78)
        // Ohne Antwort bleibt der alte Wert stehen.
        Household.adopt(OnboardingAnswers())
        XCTAssertEqual(Household.insured, 45_000)

        XCTAssertEqual(Household.chosenRooms(OnboardingAnswers()), [.living, .kitchen, .bedroom])
        XCTAssertEqual(Household.chosenRooms(OnboardingAnswers(values: ["rooms": ""])), [.living, .kitchen, .bedroom])
        XCTAssertEqual(Household.chosenRooms(OnboardingAnswers(values: ["rooms": "office,garage"])), [.office, .garage])
        XCTAssertEqual(Household.chosenRooms(OnboardingAnswers(values: ["rooms": "office,unbekannt"])), [.office])
        XCTAssertEqual(Household.chosenRooms(OnboardingAnswers(values: ["rooms": "unbekannt"])), [.living, .kitchen, .bedroom])
    }

    @MainActor
    func testAchievements() throws {
        let store = BadgeStore(badges: AppRecipe.badges, storageKey: badgeKey)
        store.reset()
        addTeardownBlock { UserDefaults.standard.removeObject(forKey: self.badgeKey) }

        // Leere Räume: nichts freigeschaltet.
        let context = ModelContext(try container())
        let living = Room(kind: .living)
        let kitchen = Room(kind: .kitchen)
        let office = Room(kind: .office)
        for room in [living, kitchen, office] { context.insert(room) }
        Achievements.evaluate(rooms: [living, kitchen, office], badges: store)
        XCTAssertTrue(store.unlocked.isEmpty)

        // Ein Eintrag: erster Raum.
        func add(_ name: String, _ category: ItemCategory, to room: Room, receipt: Bool = false) -> Item {
            let item = Item(name: name, category: category)
            context.insert(item)
            item.room = room
            if receipt { item.receipt = Data([1]) }
            return item
        }
        _ = add("Sofa", .furniture, to: living)
        Achievements.evaluate(rooms: [living, kitchen, office], badges: store)
        XCTAssertTrue(store.isUnlocked("first_room"))
        XCTAssertFalse(store.isUnlocked("ten_items"))
        XCTAssertFalse(store.isUnlocked("first_receipt"))
        XCTAssertFalse(store.isUnlocked("three_rooms"))

        // Zehn Einträge in drei Räumen, fünf davon mit Beleg, Ring mit Beleg ist Wertsache mit Beleg.
        _ = add("Ring", .jewelryWatches, to: living, receipt: true)
        _ = add("Tisch", .furniture, to: living)
        _ = add("Lampe", .decor, to: living)
        _ = add("Topf", .kitchenware, to: kitchen, receipt: true)
        _ = add("Pfanne", .kitchenware, to: kitchen)
        _ = add("Herd", .appliance, to: kitchen, receipt: true)
        _ = add("Laptop", .electronics, to: office, receipt: true)
        _ = add("Stuhl", .furniture, to: office, receipt: true)
        _ = add("Regal", .furniture, to: office)
        Achievements.evaluate(rooms: [living, kitchen, office], badges: store)
        XCTAssertTrue(store.isUnlocked("ten_items"))
        XCTAssertTrue(store.isUnlocked("first_receipt"))
        XCTAssertTrue(store.isUnlocked("three_rooms"))
        XCTAssertTrue(store.isUnlocked("valuables"))
        XCTAssertTrue(store.isUnlocked("half_receipts"))
        // Diese Abzeichen werden an anderer Stelle vergeben, nicht hier.
        XCTAssertFalse(store.isUnlocked("checked"))
        XCTAssertFalse(store.isUnlocked("exported"))
    }

    // MARK: Lock.swift

    @MainActor
    func testAppLockInitialState() {
        preserve([AppLock.key, "seedDemo"])
        let defaults = UserDefaults.standard
        XCTAssertEqual(AppLock.key, "habgut.lockEnabled")

        defaults.set(false, forKey: AppLock.key)
        defaults.set(false, forKey: "seedDemo")
        let off = AppLock()
        XCTAssertFalse(off.isEnabled)
        XCTAssertFalse(off.isLocked)
        off.lockIfEnabled()
        XCTAssertFalse(off.isLocked, "Ausgeschaltete Sperre sperrt nie")

        defaults.set(true, forKey: AppLock.key)
        let on = AppLock()
        XCTAssertTrue(on.isEnabled)
        XCTAssertTrue(on.isLocked, "Eingeschaltet: beim Start gesperrt")

        // Demo-Modus für Screenshots startet entsperrt, die Sperre bleibt aber eingeschaltet.
        defaults.set(true, forKey: "seedDemo")
        let demo = AppLock()
        XCTAssertTrue(demo.isEnabled)
        XCTAssertFalse(demo.isLocked)
        demo.lockIfEnabled()
        XCTAssertTrue(demo.isLocked)
    }

    @MainActor
    func testAppLockCanBeSwitchedOffWithoutPrompt() async {
        preserve([AppLock.key, "seedDemo"])
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: AppLock.key)
        defaults.set(false, forKey: "seedDemo")
        let lock = AppLock()
        await lock.setEnabled(false)
        XCTAssertFalse(lock.isEnabled)
        XCTAssertFalse(defaults.bool(forKey: AppLock.key))
    }
}
