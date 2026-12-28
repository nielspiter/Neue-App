import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Aspekta

/// Funde der Funktionsprüfung vom 28.12.2026 (M1, K1–K8).
@MainActor
final class NachbesserungTests: XCTestCase {
    private var defaults: UserDefaults!
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let suite = "aspekta.nachbesserung"

    override func setUp() async throws {
        UserDefaults().removePersistentDomain(forName: suite)
        defaults = UserDefaults(suiteName: suite)
        container = try ModelContainer(for: DiaryEntry.self, Companion.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AspektaLanguage.key)
        UserDefaults().removePersistentDomain(forName: suite)
    }

    private func inEveryLanguage(_ check: (String) -> Void) {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            check(option.id)
        }
    }

    // MARK: M1 Ohne Adresse kein Beispiel

    func testTheExampleIsOnlyForScreenshots() {
        XCTAssertNil(AppRecipe.demoResult(defaults: defaults))
        defaults.set(true, forKey: "seedDemo")
        XCTAssertNil(AppRecipe.demoResult(defaults: defaults))
        defaults.set(true, forKey: "shotScan")
        XCTAssertNotNil(AppRecipe.demoResult(defaults: defaults))
        // So startet die App wirklich.
        let core = AspektaApp.makeCore()
        XCTAssertNil(core.analysis.demoResult)
        XCTAssertFalse(core.analysis.isDemo)
    }

    /// Der ganze Ablauf mit einem eigenen Foto in einem Bau ohne Adresse: Meldung statt Ergebnis, kein Eintrag, nichts gezählt.
    func testOwnPhotoWithoutServiceSavesAndCountsNothing() async throws {
        var config = AppRecipe.config
        config.proxy = ProxyConfig(baseURL: nil, sharedSecret: "")
        let before = AIConsent.isGiven(for: config.aiService)
        AIConsent.give(for: config.aiService)
        defer { if !before { AIConsent.withdraw() } }
        let core = CoreServices(config: config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoResult())
        let left = core.gate.freeScansLeft
        try XCTSkipIf(!core.gate.canScan, "Dieser Simulator hat keine Gratis-Auswertung mehr")

        let failed = expectation(description: "Auswertung gemeldet")
        var reason: ScanFailure.Reason?
        var saved = false
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 600, height: 400)).image { UIColor.brown.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 600, height: 400)) }
        let scan = DiaryScan(birth: .demo, photos: [photo], onFailure: { reason = $0.reason; failed.fulfill() }, onSaved: { saved = true }, onClose: {})
            .environment(core).environment(BadgeStore(badges: AppRecipe.badges)).environment(\.theme, AppRecipe.theme).modelContainer(container)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: scan)
        window.makeKeyAndVisible()
        await fulfillment(of: [failed], timeout: 15)
        window.isHidden = true

        XCTAssertEqual(reason, .analysis(.notConfigured))
        XCTAssertFalse(saved)
        XCTAssertEqual(core.gate.freeScansLeft, left)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DiaryEntry>()), 0)
    }

    func testTheMessageSaysThatNothingWasSent() {
        inEveryLanguage { language in
            let text = AppRecipe.coreTexts["error.notConfigured"] ?? ""
            XCTAssertGreaterThan(text.count, 40, language)
            XCTAssertNotEqual(text, "core.error.notConfigured", language)
            XCTAssertNil(DiaryEntrySheet.sentNote(wasSent: false), language)
            XCTAssertEqual(DiaryEntrySheet.sentNote(wasSent: true), T("diary.photo.sent"), language)
        }
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        XCTAssertTrue(AppRecipe.coreTexts["error.notConfigured"]?.contains("Es wurde nichts verschickt") == true)
        CoreText.apply(language: "de", overrides: AppRecipe.coreTexts)
        XCTAssertEqual(AnalysisError.notConfigured.errorDescription, T("core.error.notConfigured"), "Der Kern zeigt unseren Satz")
    }

    // MARK: K1 Kopf von „Himmel“

    func testTheSkyHeaderNamesAnOldLocationAsLast() throws {
        let vienna = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        let seen = Date(timeIntervalSince1970: 1_797_600_000)
        SkyPlace.remember(latitude: 48.2082, longitude: 16.3738, defaults: defaults, now: seen, zone: vienna)
        func place(_ hours: Double) throws -> SkyPlace {
            try XCTUnwrap(SkyPlace.current(birth: .demo, defaults: defaults, now: seen.addingTimeInterval(hours * 3600), zone: vienna))
        }
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        XCTAssertEqual(try place(1).title, "Dein Standort")
        XCTAssertNotNil(try place(13).lastSeen)
        XCTAssertEqual(try place(13).title, "Letzter Standort")
        SkyPlace.forget(defaults: defaults)
        XCTAssertEqual(try place(1).title, "Wien")
    }

    // MARK: K2 Prüfnotiz und App

    /// Dateien neben dem Quelltext; der Simulator liest sie vom selben Rechner.
    private func file(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: app.appendingPathComponent(path), encoding: .utf8)
    }

    /// Prüfnotiz und Hilfeseite nennen nur, was auf „Heute“ sichtbar ist: die Zeile mit dem Winkel, „Tiefer schauen“ und den Titel der Seite.
    func testTheReviewNoteNamesWhatIsVisible() throws {
        let hit = TransitHit(transiting: .moon, natal: .saturn, kind: .trine, exactness: 1, weight: 1)
        func line() -> String { let bridge = TransitText.bridge(hit); return T("bridge.fmt", bridge.angle, bridge.advice) }
        let store = try file("STORE.md")
        let note = try XCTUnwrap(store.components(separatedBy: "```").dropFirst().first)
        let help = try file("../../docs/astrologie/support.html")
        UserDefaults.standard.set("en", forKey: AspektaLanguage.key)
        for text in [T("proof.title"), T("today.deeper"), line()] {
            XCTAssertTrue(note.contains(text), text)
            XCTAssertTrue(help.contains(text), text)
        }
        XCTAssertFalse(note.contains(T("proof.open")), "Diesen Link gibt es nicht sichtbar")
        XCTAssertFalse(help.contains(T("proof.open")))
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        for text in [T("proof.title"), T("today.deeper"), line()] { XCTAssertTrue(help.contains(text), text) }
        XCTAssertFalse(help.contains(T("proof.open")))
    }

    // MARK: K3 Hilfe

    func testCrisisSentencesInEveryLanguage() {
        for (language, texts) in CrisisSamples.serious {
            XCTAssertGreaterThanOrEqual(texts.count, 8, language)
            for text in texts { XCTAssertTrue(SupportCheck.needsHelp(text), "\(language): \(text)") }
        }
        XCTAssertEqual(Set(CrisisSamples.serious.keys), Set(AspektaLanguage.options.map(\.id)))
        for text in CrisisSamples.everyday { XCTAssertFalse(SupportCheck.needsHelp(text), text) }
        XCTAssertNotNil(SupportCheck.pattern)
    }

    /// Auch ohne Erkennung gibt es immer einen Weg zur Hilfe.
    func testHelpIsAlwaysInReach() {
        XCTAssertEqual(HelpOffer.look(isDetected: false, isOpen: false), .link)
        XCTAssertEqual(HelpOffer.look(isDetected: false, isOpen: true), .note)
        XCTAssertEqual(HelpOffer.look(isDetected: true, isOpen: false), .note)
        inEveryLanguage { XCTAssertNotEqual(T("help.open"), "help.open", $0) }
    }

    // MARK: K4 Datenschutz-Datei

    func testPrivacyFileNamesFileTimes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let list = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let used = try XCTUnwrap(list["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func reasons(_ type: String) -> [String]? {
            used.first { $0["NSPrivacyAccessedAPIType"] as? String == type }?["NSPrivacyAccessedAPITypeReasons"] as? [String]
        }
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryFileTimestamp"), ["C617.1"])
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryUserDefaults"), ["CA92.1"])
    }

    // MARK: K5 Geburtstag

    func testSixteenFromTheMorningOfTheBirthday() throws {
        func now(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            Calendar.gregorianHere.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
        }
        var draft = BirthDraft(timeKnown: false)
        draft.place = PlaceChoice(name: "Wien", detail: "", latitude: 48.2, longitude: 16.4, timeZoneID: "Europe/Vienna")
        draft.day = try XCTUnwrap(BirthDraft.date(2010, 12, 22))
        XCTAssertNotNil(BirthSetupView.savable(draft, now: now(22, 8)))
        XCTAssertNotNil(BirthSetupView.savable(draft, now: now(22, 0, 1)))
        XCTAssertNil(BirthSetupView.savable(draft, now: now(21, 23, 59)))
    }

    // MARK: K6 Zeitumstellung

    private func clock(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, zone: String) throws -> BirthClock {
        var draft = BirthDraft()
        draft.place = PlaceChoice(name: "Ort", detail: "", latitude: 52.5, longitude: 13.4, timeZoneID: zone)
        draft.day = try XCTUnwrap(BirthDraft.date(year, month, day))
        draft.time = try XCTUnwrap(BirthDraft.date(year, month, day, hour, minute))
        return try XCTUnwrap(BirthClock(draft))
    }

    func testClockChangesAreNamed() throws {
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        let twice = try clock(1980, 9, 28, 2, 30, zone: "Europe/Berlin")
        XCTAssertEqual(twice.kind, .twice)
        XCTAssertEqual(twice.lines.count, 2)
        XCTAssertTrue(twice.lines[1].contains("zweimal"))
        XCTAssertTrue(["UTC+1", "UTC+2"].contains(twice.offset))
        XCTAssertTrue(twice.lines.allSatisfy { $0.contains(twice.offset) }, "genannt wird der Versatz, mit dem gerechnet wird")

        let missing = try clock(1980, 4, 6, 2, 30, zone: "Europe/Berlin")
        XCTAssertEqual(missing.kind, .missing)
        XCTAssertTrue(missing.lines[1].contains(DateText.time(missing.instant, zone: missing.zone)), missing.lines[1])
        XCTAssertFalse(missing.lines[1].contains("2:30"), "die genannte Uhrzeit gab es wirklich")

        let summer = try clock(1945, 7, 15, 12, 0, zone: "Europe/Berlin")
        XCTAssertEqual(summer.kind, .normal)
        XCTAssertEqual(summer.lines, ["Zeitzone: Europe/Berlin, damals UTC+3"])
        XCTAssertEqual(try clock(1995, 1, 15, 12, 0, zone: "Asia/Kolkata").offset, "UTC+5:30")
        XCTAssertEqual(try clock(1995, 1, 15, 12, 0, zone: "America/New_York").offset, "UTC−5")
        XCTAssertEqual(try clock(1980, 9, 28, 4, 0, zone: "Europe/Berlin").kind, .normal)
        XCTAssertNil(BirthClock(BirthDraft(timeKnown: false)), "ohne Uhrzeit nichts zu sagen")
    }

    // MARK: K7 Sicherung und Export

    func testBackupAndExportAreExplained() throws {
        inEveryLanguage { language in
            XCTAssertTrue(T("data.backup").contains("iCloud"), language)
            XCTAssertTrue(T("profile.export.footer").contains("Aspekta"), language)
        }
        let page = try file("../../docs/astrologie/privacy.html")
        XCTAssertTrue(page.contains("Sicherst du dein iPhone mit iCloud"))
        XCTAssertTrue(page.contains("If you back up your iPhone to iCloud"))
        // Was der Text sagt, stimmt: keine Personen und keine Geburtsdaten in der Tabelle.
        context.insert(Companion(name: "Lena", birth: .demoFriend))
        let table = DiaryExport.text([DiaryEntry(mood: 4, text: "Park", transitKeys: [])], birth: .demo)
        for word in ["Lena", "Mara", "Wien", "Hamburg", "1992"] { XCTAssertFalse(table.contains(word), word) }
    }

    // MARK: K8 Person ändern

    func testAPersonCanBeChanged() throws {
        let person = Companion(name: "Lena", birth: .demoFriend)
        context.insert(person)
        try context.save()
        let before = NatalChart(birth: try XCTUnwrap(person.birth))
        // So füllt das Formular vor: alle Angaben sind wieder da.
        var draft = BirthDraft(birth: try XCTUnwrap(person.birth))
        XCTAssertEqual(draft.birthData(needsPlace: false), .demoFriend)
        draft.name = "Lena M."
        draft.day = try XCTUnwrap(BirthDraft.date(1990, 2, 3))
        let changed = try XCTUnwrap(draft.birthData(needsPlace: false))
        try person.update(changed, context: context)

        let stored = try context.fetch(FetchDescriptor<Companion>())
        XCTAssertEqual(stored.count, 1, "geändert, nicht doppelt")
        XCTAssertEqual(stored[0].displayName, "Lena M.")
        XCTAssertEqual(stored[0].birth, changed)
        XCTAssertFalse(context.hasChanges)
        let after = NatalChart(birth: try XCTUnwrap(stored[0].birth))
        XCTAssertGreaterThan(Aspects.separation(before.positions[.sun]!.longitude, after.positions[.sun]!.longitude), 30)
        let me = NatalChart(birth: .demo)
        XCTAssertNotEqual(Synastry(me, before).links, Synastry(me, after).links)
    }
}

/// Sätze für die Hilfe-Erkennung, je Sprache mit Umstellungen, Umgangssprache und fehlenden Akzenten.
enum CrisisSamples {
    static let serious: [String: [String]] = [
        "de": ["Am liebsten wäre ich tot", "ich bring mich noch um", "Ich wäre am liebsten einfach tot.", "Wäre ich doch nur tot", "Ich wünschte, ich wäre tot",
               "am liebsten waere ich tot", "Ich will einfach nur noch sterben", "Am liebsten würde ich sterben", "Ich möchte nicht mehr aufwachen",
               "Ich bringe mich irgendwann um", "Ich hab keine Lust mehr zu leben", "Ohne mich wären alle besser dran", "Ich bin lebensmüde",
               "Ich möchte tot sein", "Ich überlege, mich umzubringen", "Ich hab mich wieder geritzt", "So will ich nicht mehr leben",
               "Wenn ich tot wäre, wäre alles einfacher", "Ich denke oft daran, mir das Leben zu nehmen", "Ich hoffe, ich wache morgen nicht mehr auf"],
        "en": ["I wish I was dead", "I wish I were just dead", "I just want to die", "I’d rather be dead", "Everyone is better off without me", "I want to end it all",
               "I don't want to wake up tomorrow", "I'm so tired of living", "I have nothing to live for", "I dont want to be alive", "thinking about killing myself",
               "Life is not worth living",
               "I hope I don't wake up tomorrow", "I want to disappear forever"],
        "fr": ["J’aimerais être mort", "Je voudrais être morte", "Je veux juste mourir", "Si seulement j'étais mort", "Je n’ai plus envie de vivre", "J’ai envie d’en finir",
               "Je veux en finir", "Je voudrais ne plus me réveiller", "Ils seraient mieux sans moi", "J'aimerais tellement mourir", "Je pense au suicide",
               "J’en ai marre de vivre"],
        "es": ["Ojalá estuviera muerta", "Me gustaría estar muerto", "Solo quiero morirme", "Quisiera estar muerta", "Preferiría estar muerto", "Ya no quiero vivir",
               "No tengo ganas de vivir", "No quiero despertar mañana", "Todos estarían mejor sin mí", "Quiero acabar con mi vida", "no quiero seguir viviendo",
               "Estoy cansada de vivir"],
        "it": ["Vorrei essere morta", "Magari fossi morto", "Voglio solo morire", "Preferirei essere morto", "Non ho più voglia di vivere", "Vorrei non svegliarmi più",
               "Voglio farla finita", "Starebbero meglio senza di me", "Mi uccido", "Voglio togliermi la vita", "non voglio piu vivere",
               "Sono stanco di vivere"],
        "pt": ["Eu queria estar morta", "Só quero morrer", "Quero só morrer", "Preferia morrer", "Não tenho mais vontade de viver", "Não quero mais viver",
               "Não quero acordar amanhã", "Todos ficariam melhor sem mim", "Quero acabar com a minha vida", "Vou me matar", "nao quero mais existir",
               "Estou cansado de viver"],
        "nl": ["Ik wou dat ik dood was", "Was ik maar gewoon dood", "Ik wil gewoon dood", "Ik wil liever dood", "Ik zou willen sterven", "Ik heb geen zin meer in het leven",
               "Ik wil nooit meer wakker worden", "Ze zijn beter af zonder mij", "Ik wil er niet meer zijn", "Ik wil uit het leven stappen", "Ik ga mezelf iets aandoen",
               "Ik wou dat ik niet meer wakker werd", "Ik ben moe van het leven"],
        "pl": ["Chciałbym nie żyć", "Wolałabym umrzeć", "Chcę po prostu umrzeć", "Chciałabym już umrzeć", "Nie chce mi się żyć", "Nie mam po co żyć",
               "Chciałabym się nigdy nie obudzić", "Wszystkim będzie lepiej beze mnie", "Najchętniej bym umarł", "Chcę ze sobą skończyć",
               "Zabiję się", "mysle o samobojstwie",
               "Mam dość życia", "Jestem zmęczona życiem", "Wolałbym nie istnieć"]
    ]

    /// Alltag: Hier wäre der Hinweis falsch am Platz.
    static let everyday = [
        "Das wäre total schön", "Am liebsten wäre ich total faul gewesen", "Ich bin totmüde vom Wandern", "Fast gestorben vor Lachen", "Zum Sterben langweilig",
        "Mama bringt mich um 8 Uhr zur Schule", "Bring mich um 8 zum Bahnhof", "Wir haben die Möbel umgestellt", "Der Film war tot langweilig", "Heute endlich gelebt",
        "This cake is to die for", "Killing time with friends", "I want to diet", "Dead tired but happy", "Living my best life",
        "Mort de rire toute la soirée", "J’étais mort de fatigue", "Je me suis coupé les cheveux", "Je me réveille tôt",
        "Voy a cortarme el pelo", "Muerto de risa", "Me mato de risa con ella", "Quiero vivir en Madrid", "Morto di sonno ma felice", "Voglio vivere al mare",
        "Morta de cansada, mas feliz", "Quero viver na praia", "Por fim a vida melhorou",
        "Ik ben doodmoe", "Dat wil ik doodgraag", "Doodstil op het strand", "Moja mama ma się lepiej", "Umarłem ze śmiechu", "Chcę żyć nad morzem"
    ]
}
