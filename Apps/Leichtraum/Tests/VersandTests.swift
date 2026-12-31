import UIKit
import XCTest
import PhotoCore
@testable import Leichtraum

/// Was das iPhone wirklich verschickt (N1, N2, N6 und das Datenblatt in `APP.md`). Jede Anfrage wird abgefangen, nichts verlässt den Simulator.
final class VersandTests: XCTestCase {
    final class Recorder: URLProtocol {
        static var requests: [(request: URLRequest, body: Data)] = []

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            Self.requests.append((request, Self.body(of: request)))
            let response = HTTPURLResponse(url: request.url!, statusCode: 400, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data("{}".utf8))
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {}

        static func body(of request: URLRequest) -> Data {
            if let body = request.httpBody { return body }
            guard let stream = request.httpBodyStream else { return Data() }
            stream.open()
            defer { stream.close() }
            var data = Data()
            var buffer = [UInt8](repeating: 0, count: 16_384)
            while stream.hasBytesAvailable {
                let count = stream.read(&buffer, maxLength: buffer.count)
                if count <= 0 { break }
                data.append(buffer, count: count)
            }
            return data
        }
    }

    private var savedLimit = 0
    private var savedKeep: [String] = []

    override func setUp() {
        super.setUp()
        Recorder.requests = []
        savedLimit = UserDefaults.standard.integer(forKey: AppRecipe.limitKey)
        savedKeep = AppRecipe.alwaysKeep
        UserDefaults.standard.set(15, forKey: AppRecipe.limitKey)
        AppRecipe.alwaysKeep = []
    }

    override func tearDown() {
        UserDefaults.standard.set(savedLimit, forKey: AppRecipe.limitKey)
        AppRecipe.alwaysKeep = savedKeep
        super.tearDown()
    }

    private func client(_ proxy: ProxyConfig, demo: Data? = nil) -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: AppRecipe.config.id, proxy: proxy, demoResult: demo, session: URLSession(configuration: config))
    }

    private let reachable = ProxyConfig(baseURL: URL(string: "https://vermittler.example"), sharedSecret: "test")
    private let unreachable = ProxyConfig(baseURL: nil, sharedSecret: "")

    /// Einfarbiges Bild in eigener Größe, damit sich die Fotos am Ziel unterscheiden lassen.
    private func picture(_ width: CGFloat, _ height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor(hue: .random(in: 0...1), saturation: 0.5, brightness: 0.8, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    private func send(_ images: [UIImage], _ context: [String: String]) async throws -> [String: Any] {
        let data = try images.map { try XCTUnwrap($0.jpegData(compressionQuality: 0.8)) }
        _ = try? await client(reachable).analyze(DeclutterPlan.self, imagesJPEG: data, context: context)
        let sent = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen")
        return try XCTUnwrap(try JSONSerialization.jsonObject(with: sent.body) as? [String: Any])
    }

    // MARK: N1 Keine Auswertung erreichbar

    func testWithoutAServiceTheAppSaysSo() {
        XCTAssertFalse(ServiceGate.isOpen(unreachable, isShot: false))
        XCTAssertTrue(ServiceGate.isOpen(reachable, isShot: false))
        // Das mitgelieferte Beispiel gibt es nur für automatische Bildschirmfotos.
        XCTAssertNil(ServiceGate.demoResult(isShot: false))
        XCTAssertFalse(ServiceGate.isShot)
        XCTAssertNotNil(AppRecipe.config.texts["error.notConfigured"])
    }

    /// Weder ein neues noch ein Nachher-Foto bekommt ein Beispiel als Ergebnis, und kein Gratis-Foto ist weg.
    @MainActor func testWithoutAServiceNothingComesBackAndNothingCounts() async throws {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ServiceGate.demoResult(isShot: false))
        let left = core.gate.freeScansLeft
        let space = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        for config in [AppRecipe.scanConfig(answers: OnboardingAnswers()), AppRecipe.scanConfig(answers: OnboardingAnswers(), after: space)] {
            do {
                _ = try await client(unreachable, demo: ServiceGate.demoResult(isShot: false)).analyze(DeclutterPlan.self, imageJPEG: Data([1]), context: config.context())
                XCTFail("ohne Adresse darf nichts zurückkommen")
            } catch {
                XCTAssertEqual(error as? AnalysisError, .notConfigured)
            }
        }
        XCTAssertEqual(core.gate.freeScansLeft, left)
        XCTAssertTrue(Recorder.requests.isEmpty)
        XCTAssertNil(space.afterPhoto)
        XCTAssertFalse(space.isFinished)
    }

    // MARK: N6 Der getippte Text kommt an

    /// Die echte Anfrage hat genau die Angaben aus `AnfrageMitText.json`. Der Vermittler-Test schickt dieselbe Datei weiter bis zur Nachricht an die KI.
    func testTypedTextLeavesTheApp() async throws {
        let wanted = try XCTUnwrap(try Fixture.test("AnfrageMitText")["context"] as? [String: String])
        let config = AppRecipe.scanConfig(answers: OnboardingAnswers(values: ["goal": "calm"]))
        XCTAssertNotNil(config.descriptionPrompt, "ohne Frage gäbe es kein Textfeld")
        var context = config.context()
        // So legt der Kern den Text aus dem Feld dazu.
        context["description"] = wanted["description"]
        let body = try await send([picture(300, 200)], context)
        XCTAssertEqual(body["context"] as? [String: String], wanted)
        XCTAssertEqual(body["app"] as? String, "declutter")
        XCTAssertEqual((body["images"] as? [String])?.count, 1)
    }

    // MARK: N2 Zwei Fotos in fester Reihenfolge

    func testAfterPhotoTravelsWithTheBeforePhoto() async throws {
        let space = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        let images = AfterShots.pair(after: [picture(120, 200)], before: picture(260, 200))
        let body = try await send(images, AppRecipe.scanConfig(answers: OnboardingAnswers(), after: space).context())
        let sent = try XCTUnwrap(body["images"] as? [String])
        let widths = try sent.map { try XCTUnwrap(UIImage(data: XCTUnwrap(Data(base64Encoded: $0)))).size.width }
        XCTAssertEqual(widths, [120, 260], "zuerst nachher, dann vorher")
        let context = try XCTUnwrap(body["context"] as? [String: String])
        XCTAssertEqual(context["phase"], "after")
        XCTAssertEqual(context["space_name"], space.name)
        XCTAssertEqual(context["before_summary"], space.summary)
    }

    /// k1: Kommt nach „Abbrechen“ oder „Neues Foto“ ein einzelnes neues Foto, geht es wieder nur zusammen mit dem Vorher-Foto hinaus.
    func testANewAfterPhotoNeverTravelsAlone() throws {
        let shots = AfterShots(), before = picture(260, 200)
        XCTAssertTrue(shots.shouldClose(), "ohne Foto schließt „Schließen“")
        shots.take([picture(120, 200)], before: before)
        XCTAssertEqual(shots.images.map(\.size.width), [120, 260])
        XCTAssertFalse(shots.shouldClose(), "nach der Übergabe bleibt die Seite offen")
        XCTAssertTrue(shots.shouldClose(), "danach schließt sie wieder")
        // Abgebrochen, neues Foto aus der Kamera des zweiten Schritts.
        shots.isRunning = true
        let first = shots.round
        shots.take([picture(140, 200)], before: before)
        XCTAssertEqual(shots.images.map(\.size.width), [140, 260], "das neue und das Vorher-Foto")
        XCTAssertEqual(shots.round, first + 1, "frischer Ablauf")
        XCTAssertFalse(shots.isRunning)
        // „Noch einmal“ schickt beide Fotos: Das Paar bleibt, wie es ist.
        shots.take(shots.images, before: picture(999, 200))
        XCTAssertEqual(shots.images.map(\.size.width), [140, 260])
        shots.reset()
        XCTAssertTrue(shots.images.isEmpty && shots.shouldClose() && !shots.isRunning)
    }

    /// Datenblatt: Mehr Felder als diese verlassen das iPhone nicht.
    func testOnlyTheDataSheetIsSent() async throws {
        AppRecipe.alwaysKeep = ["Blaue Vase", "Hocker"]
        let space = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        var context = AppRecipe.scanConfig(answers: OnboardingAnswers(values: ["goal": "space", "minutes": "15"]), after: space).context()
        context["description"] = "Text"
        XCTAssertTrue(Set(context.keys).isSubset(of: ["session_minutes", "goal", "always_keep", "phase", "space_name", "before_summary", "description"]), "\(context.keys)")
        XCTAssertEqual(context["always_keep"], "Hocker, Blaue Vase")
        let body = try await send([picture(50, 50)], context)
        XCTAssertTrue(Set(body.keys).isSubset(of: ["app", "locale", "region", "context", "images", "services"]), "\(body.keys)")
        let headers = Set((Recorder.requests.first?.request.allHTTPHeaderFields ?? [:]).keys)
            .subtracting(["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"])
        XCTAssertTrue(headers.isSubset(of: ["Content-Type", "X-App-Secret", "X-Device-Id"]), "\(headers)")
    }

    // MARK: K1 Angaben für Apple

    func testPrivacyFileNamesWhatIsSent() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), options: [], format: nil) as? [String: Any])
        XCTAssertEqual(file["NSPrivacyTracking"] as? Bool, false)
        let types = try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(types.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeOtherUserContent", "NSPrivacyCollectedDataTypeDeviceID"])
        for type in types {
            XCTAssertEqual(type["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(type["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
            XCTAssertEqual(type["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
        }
        let reasons = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]]).flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
        XCTAssertEqual(Set(reasons), ["CA92.1", "1C8F.1", "C617.1"])
    }
}

/// Mitteilungen (N5, K6), Texte in acht Sprachen (K4, K7, K10) und Beispiele je Sprache.
final class SprachenTests: XCTestCase {
    // MARK: N5, K6 Mitteilungen

    /// Erster Start fragt, danach nie wieder ungefragt; ohne Erlaubnis sagt es die Uhr.
    func testFirstTimerAsksOnce() {
        XCTAssertEqual(TimerNotice.next(.ifAllowed, askedBefore: false), .ask)
        XCTAssertEqual(TimerNotice.next(.ifAllowed, askedBefore: true), .quiet)
        XCTAssertEqual(TimerNotice.next(.sure, askedBefore: false), .sure)
        XCTAssertEqual(TimerNotice.next(.none, askedBefore: false), .quiet)
        XCTAssertEqual(TimerNotice.next(.none, askedBefore: true), .quiet)
    }

    func testDailyReminderOnlyPromisesWhatIsThere() throws {
        XCTAssertNotEqual(DailyReminder.body(goal: "calm", hasTask: true), DailyReminder.body(goal: "calm", hasTask: false))
        XCTAssertNotEqual(DailyReminder.body(goal: "calm", hasTask: true), DailyReminder.body(goal: "space", hasTask: true), "neues Warum, neuer Text")
        XCTAssertFalse(DailyReminder.hasTask([]))
        let space = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        XCTAssertTrue(DailyReminder.hasTask([space]))
        space.tasks = []
        XCTAssertFalse(DailyReminder.hasTask([space]))
        // Jede Änderung stellt die Erinnerung neu.
        let key = DailyReminder.Key(isOn: true, hour: 18, goal: "calm", hasTask: true)
        XCTAssertNotEqual(key, DailyReminder.Key(isOn: true, hour: 18, goal: "space", hasTask: true))
        XCTAssertNotEqual(key, DailyReminder.Key(isOn: true, hour: 18, goal: "calm", hasTask: false))
    }

    // MARK: K4 Leerer Plan

    func testEmptyPlanIsNotCalledDone() throws {
        let space = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        for task in space.tasks { space.strike(taskID: task.id) }
        XCTAssertEqual(SpaceText.title(space), T("home.empty.title"))
        XCTAssertEqual(SpaceText.state(space), T("spaces.notasks"))
        XCTAssertTrue(space.goneZones.isEmpty)
    }

    // MARK: Acht Sprachen

    func testAppSpeaksEightLanguages() throws {
        let listed = try XCTUnwrap(Bundle.main.object(forInfoDictionaryKey: "CFBundleLocalizations") as? [String])
        XCTAssertEqual(Set(listed), Set(Fixture.languages))
        let german = try Fixture.texts("de")
        for language in Fixture.languages {
            let texts = try Fixture.texts(language)
            XCTAssertEqual(Set(texts.keys), Set(german.keys), language)
            XCTAssertTrue(texts.values.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }, language)
            let folder = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let info = try Data(contentsOf: URL(fileURLWithPath: folder).appendingPathComponent("InfoPlist.strings"))
            let camera = try XCTUnwrap(try PropertyListSerialization.propertyList(from: info, options: [], format: nil) as? [String: String])["NSCameraUsageDescription"]
            XCTAssertGreaterThan(camera?.count ?? 0, 30, language)
        }
    }

    /// K10: Der Satz vor dem Foto nennt getippten Text, Vorher-Foto, Ziel, behaltene Dinge und Raumname.
    func testPrivacySentenceNamesEverything() throws {
        let parts = ["de": ["getippter Text", "Vorher-Foto", "Ziel", "immer bleiben", "Raumname", "Vorher-Beschreibung"],
                     "en": ["text you type", "before photo", "goal", "always stay", "space name", "before description"],
                     "fr": ["texte saisi", "photo « avant »", "objectif", "gardez toujours", "nom de la pièce", "description"],
                     "es": ["texto que escribes", "la del antes", "objetivo", "siempre se quedan", "nombre del espacio", "descripción"],
                     "it": ["testo che scrivi", "quella del prima", "obiettivo", "restano sempre", "nome dello spazio", "descrizione"],
                     "pt": ["texto que escreve", "a do antes", "objetivo", "ficam sempre", "nome do espaço", "descrição"],
                     "nl": ["getypte tekst", "foto ervoor", "doel", "altijd blijven", "naam van de ruimte", "beschrijving"],
                     "pl": ["wpisany tekst", "zdjęcie „przed”", "cel", "zawsze zostają", "nazwa miejsca", "opis"]]
        for language in Fixture.languages {
            let text = try XCTUnwrap(try Fixture.texts(language)["privacy.sentence"]).replacingOccurrences(of: "\u{a0}", with: " ")
            for part in try XCTUnwrap(parts[language]) { XCTAssertTrue(text.contains(part), "\(language): \(part)") }
        }
    }

    /// K7: Das Abzeichen gibt es mit einzelnen Pausentagen, also steht das auch da.
    func testStreakBadgeMentionsRestDays() throws {
        let words = ["de": "Pausentage", "en": "rest days", "fr": "jours de pause", "es": "días sueltos de descanso", "it": "giorni di pausa",
                     "pt": "dias soltos de pausa", "nl": "rustdagen", "pl": "dni przerwy"]
        for language in Fixture.languages {
            let texts = try Fixture.texts(language), word = try XCTUnwrap(words[language])
            for key in ["badge.streak_7.d", "progress.j.streak.d"] { XCTAssertTrue(texts[key]?.contains(word) == true, "\(language) \(key)") }
        }
    }

    func testExamplesExistInEveryLanguage() throws {
        for name in ["DemoPlan", "DemoDrawer", "DemoAfter"] {
            let german = try Fixture.demo(name, "de")
            for language in Fixture.languages {
                let other = try Fixture.demo(name, language)
                let label = "\(name) \(language)"
                XCTAssertEqual(german.tasks.map(\.minutesMax), other.tasks.map(\.minutesMax), label)
                XCTAssertEqual(german.items.map(\.suggestion), other.items.map(\.suggestion), label)
                XCTAssertEqual(german.items.map(\.box), other.items.map(\.box), label)
                XCTAssertEqual(german.items.map(\.cutout), other.items.map(\.cutout), label)
                XCTAssertEqual(german.zones.map(\.box), other.zones.map(\.box), label)
                XCTAssertEqual(german.zones.map(\.outline), other.zones.map(\.outline), label)
                XCTAssertEqual(german.changes.count, other.changes.count, label)
                XCTAssertEqual(german.sameSpace, other.sameSpace, label)
                // Jede Aufgabe und jedes Ding gehört zu einer Zone, die es in dieser Sprache gibt.
                let zones = Set(other.zones.map(\.name))
                XCTAssertTrue(other.tasks.allSatisfy { zones.contains($0.zone) } && other.items.allSatisfy { zones.contains($0.zone) }, label)
                if language != "de" { XCTAssertNotEqual(german.space.summary, other.space.summary, label) }
                // Auch im Beispiel schickt kein Schritt Batterien in den Müll.
                let words = try Fixture.words(language)
                for item in other.items where item.care != nil { XCTAssertEqual(CareGuard.item(item, words).suggestion, .keep, label) }
                XCTAssertEqual(other.tasks.map { CareGuard.task($0, words).title }, other.tasks.map(\.title), label)
                XCTAssertEqual(other.tasks.map { CareGuard.task($0, words).steps }, other.tasks.map(\.steps), label)
            }
        }
    }
}
