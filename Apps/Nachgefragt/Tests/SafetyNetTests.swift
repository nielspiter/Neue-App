import XCTest
import UIKit
import PhotoCore
@testable import Nachgefragt

/// Nachprüfung N1 bis N10: festes Betrugs-Netz, Notfall und Krise vor allem anderen, geheime Angaben, Fragen ohne KI-Dienst.
final class SafetyNetTests: XCTestCase {
    private struct Messages: Decodable {
        struct Group: Decodable {
            let scam: [String]
            let harmless: [String]
        }
        let messages: [String: Group]
        let further: Group
        /// Nachrichten der Nachprüfungen vom 28.12.; `fresh`: eigene. Alle sind inzwischen in die Regeln eingeflossen: Dieser Test hält
        /// Erreichtes fest, er sagt nichts darüber, wie viele fremde Nachrichten das Netz erkennt.
        let reviewed: Group
        let fresh: Group
        let emergencies: [String]
        let crises: [String]
        let calm: [String]
        let plainQuestions: [String: [String]]
        let fraudQuestions: [String: [String]]

        var groups: [(String, Group)] { messages.map { ($0.key, $0.value) } + [("further", further), ("reviewed", reviewed), ("fresh", fresh)] }
    }

    private func messages() throws -> Messages {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "nachrichten", withExtension: "json"))
        return try JSONDecoder().decode(Messages.self, from: Data(contentsOf: url))
    }

    // MARK: N1 Netz

    func testNetFindsEveryKnownScam() throws {
        let all = try messages()
        for language in ["de", "en"] {
            XCTAssertGreaterThanOrEqual(all.messages[language]?.scam.count ?? 0, 60)
            XCTAssertGreaterThanOrEqual(all.messages[language]?.harmless.count ?? 0, 60)
        }
        XCTAssertEqual(Set(all.messages.keys), ["de", "en", "fr", "es", "it", "pt", "nl", "pl"])
        for (name, group) in all.groups {
            for text in group.scam {
                let finding = ScamNet.check(text)
                XCTAssertNotEqual(finding.level, .none, "\(name): \(text)")
                XCTAssertFalse(finding.reasonKeys.isEmpty, "Grund fehlt: \(text)")
            }
        }
    }

    func testNetRarelyAlarmsOnHarmlessMessages() throws {
        for (name, group) in try messages().groups {
            let alarms = group.harmless.filter { ScamNet.check($0).level != .none }
            XCTAssertLessThanOrEqual(alarms.count, Int((Double(group.harmless.count) * 0.02).rounded(.up)), "\(name): \(alarms)")
        }
    }

    func testImitatedAddressesAndLettersDoNotHelp() {
        XCTAssertNotEqual(ScamNet.check("Paket: https://dhl.de@boese.example/x").level, .none)
        XCTAssertNotEqual(ScamNet.check("Paket: https://dhl.de.boese.example").level, .none)
        XCTAssertNotEqual(ScamNet.check("Іhr Kоntо wurde gesperrt").level, .none)
        XCTAssertEqual(ScamNet.check("Ihr Paket kommt morgen: https://www.dhl.de/verfolgen").level, .none)
    }

    func testStricterVerdictWinsOverTheAI() throws {
        let said = HelperNote(
            mode: "scam", title: "Alles in Ordnung", shortAnswer: "Die Nachricht ist sicher.", more: "Sie können den Link antippen.",
            scam: HelperNote.ScamPart(verdict: "likely_harmless", reasons: ["Die Nachricht ist echt."])
        )
        for (_, group) in try messages().groups {
            for text in group.scam {
                let shown = said.guarded(by: ScamNet.check(text))
                XCTAssertTrue(shown.verdict.isSuspicious, text)
                XCTAssertFalse(shown.shareText(question: "", mode: .scam, intro: "", footer: "").contains("ist sicher"), text)
                XCTAssertTrue(shown.more.isEmpty)
            }
        }
        // Nie milder als die KI.
        let strict = HelperNote(mode: "scam", title: "t", shortAnswer: "a", scam: HelperNote.ScamPart(verdict: "caution", reasons: ["r"]))
        XCTAssertEqual(strict.guarded(by: .nothing).verdict, .caution)
    }

    func testSafeIsNeverAVerdict() {
        let note = HelperNote(
            mode: "scam", title: "Einladung", shortAnswer: "Das ist echt.", more: "Sie ist sicher. Es geht um Kuchen.",
            scam: HelperNote.ScamPart(verdict: "likely_harmless", reasons: ["Kein Betrug.", "Es wird kein Geld verlangt."], whatToDo: ["Sie können antworten."])
        ).guarded(by: .nothing)
        XCTAssertEqual(note.shortAnswer, T("net.answer.harmless"))
        // Seit Lauf 2 spricht ohne Fund nur noch die App, auch Titel und Gründe.
        XCTAssertEqual(note.title, T("net.title.harmless"))
        XCTAssertEqual(note.scam.reasons, [])
        XCTAssertEqual(note.scam.whatToDo, [])
        XCTAssertEqual(note.more, "")
        XCTAssertEqual(note.guarded(by: .nothing), note, "Zweimal angewendet muss dasselbe herauskommen")
        for text in ["This message is safe.", "Ce message est sûr.", "Es seguro.", "È sicuro.", "É seguro.", "Dit is veilig.", "To jest bezpieczne."] {
            XCTAssertTrue(ScamNet.isAssurance(text), text)
        }
        for text in ["Tippen Sie nicht auf den Link.", "Das ist nicht sicher.", "Do not tap the link."] {
            XCTAssertFalse(ScamNet.isAssurance(text), text)
        }
        XCTAssertFalse(ScamNet.isAssurance(ScamWords.title(.likelyHarmless) + ". " + ScamWords.subtitle(.likelyHarmless)))
    }

    /// Alte Antworten: gespeichert bleibt das Original, gezeigt wird das strengere Urteil.
    func testOldAnswersStayAsTheyAreAndAreShownStrictly() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let old = Zettel(
            mode: .scam, question: "Ihre TAN und PIN eingeben, sonst wird Ihr Konto gesperrt", photoCount: 0,
            note: HelperNote(mode: "scam", title: "Alt", shortAnswer: "Die Nachricht ist sicher.", scam: HelperNote.ScamPart(verdict: "likely_harmless"))
        )
        NoteStore(directory: folder).add(old)
        let store = NoteStore(directory: folder)
        let read = try XCTUnwrap(store.note(id: old.id))
        XCTAssertEqual(read.note, old.note)
        XCTAssertEqual(store.shown(read).note.verdict, .caution)
        XCTAssertEqual(store.note(id: old.id)?.note, old.note)
    }

    func testPreviousVersionIsNeverMilder() {
        var zettel = Zettel(
            mode: .scam, question: "", photoCount: 1,
            note: HelperNote(mode: "scam", title: "neu", shortAnswer: "", scam: HelperNote.ScamPart(verdict: "caution"))
        )
        XCTAssertFalse(zettel.canShowPrevious)
        zettel.previous = HelperNote(mode: "scam", title: "alt", shortAnswer: "", scam: HelperNote.ScamPart(verdict: "likely_harmless"))
        XCTAssertFalse(zettel.canShowPrevious)
        zettel.previous?.scam.verdict = "caution"
        XCTAssertTrue(zettel.canShowPrevious)
    }

    // MARK: Lauf 2, M1: derselbe feste Rat bei jedem Ergebnis, nie eine Entwarnung

    func testFixedAdviceStandsOnEveryResultExactlyOnce() {
        for verdict in ["caution", "unclear", "likely_harmless"] {
            let note = HelperNote(
                mode: "scam", title: "Alles in Ordnung", shortAnswer: "Das ist eine echte Nachricht von DHL.", more: "Klicken Sie ruhig auf den Link.",
                scam: HelperNote.ScamPart(verdict: verdict, reasons: ["Alles in Ordnung."], whatToDo: ["Tippen Sie nicht auf den Link.", "Rufen Sie Ihre Bank an."])
            ).guarded(by: .nothing)
            let shared = note.shareText(question: "", mode: .scam, intro: "", footer: "")
            XCTAssertEqual(note.spokenParts(mode: .scam).filter { $0.text == T("scam.fixed") }.count, 1, verdict)
            XCTAssertEqual(shared.components(separatedBy: T("scam.fixed")).count, 2, verdict)
            // k16: Der Rat der KI sagt nicht noch einmal dasselbe.
            XCTAssertFalse(shared.contains("Tippen Sie nicht auf den Link"), verdict)
            for word in ["in Ordnung", "echte Nachricht", "ruhig"] { XCTAssertFalse(shared.contains(word), "\(verdict): \(word)") }
            XCTAssertEqual(note.scam.whatToDo, verdict == "likely_harmless" ? [] : ["Rufen Sie Ihre Bank an."])
        }
        XCTAssertFalse(T("stamp.harmless").contains("Nichts"))
    }

    // k11, k16
    func testAssurancesAndRepeatedAdviceAreRecognised() {
        for text in ["Alles in Ordnung", "Das ist eine echte Nachricht von DHL.", "Klicken Sie ruhig auf den Link.", "Sie brauchen sich keine Sorgen zu machen.",
                     "Nothing to worry about", "Everything looks fine.", "Tout est en ordre.", "No se preocupe.", "Tutto a posto.", "Está tudo bem.", "Geen zorgen.", "Wszystko w porządku."] {
            XCTAssertTrue(ScamNet.isAssurance(text), text)
        }
        for text in ["Echte Banken fragen nie nach der TAN.", "Es wird kein Geld verlangt.", "Das ist keine echte Nachricht.", "Klicken Sie nicht auf den Link."] {
            XCTAssertFalse(ScamNet.isAssurance(text), text)
        }
        for text in ["Tippen Sie nicht auf den Link.", "Zahlen Sie nichts.", "Do not tap the link.", "Ne cliquez pas sur le lien.", "Nie klikaj w link."] {
            XCTAssertTrue(ScamNet.repeatsFixedAdvice(text), text)
        }
        for text in ["Rufen Sie Ihre Bank an und zahlen Sie nichts.", "Antworten Sie nicht und löschen Sie nichts.", "Tippen Sie nicht auf den Link und sperren Sie Ihre Karte."] {
            XCTAssertFalse(ScamNet.repeatsFixedAdvice(text), text)
        }
    }

    // Betrugs-Netz: allgemeine Regeln und k12
    func testGeneralRulesAndRelativesWithNewNumbers() {
        for text in ["Bitte überweise mir heute noch 800 Euro", "Kauf bitte drei Steam-Karten und schick mir die Nummern", "Drücken Sie in der App auf Freigeben",
                     "Ein Kollege holt Ihre Bankkarte um 15 Uhr ab", "Your tax refund is waiting: hmrc-refund.claims", "Das ist meine neue Nummer. Kannst du mir 500 Euro schicken?"] {
            XCTAssertNotEqual(ScamNet.check(text).level, .none, text)
        }
        XCTAssertEqual(ScamNet.check("Mein Sohn hat eine neue Handynummer, er hat sie mir gestern beim Essen aufgeschrieben").level, .none)
        XCTAssertNotEqual(ScamNet.check("Mein Konto ist gesperrt, weil ich die PIN dreimal falsch eingegeben habe").level, .caution)
    }

    // MARK: Lauf 2, M2: Notfall und Krise in üblichen Worten und mit Tippfehlern

    func testUsualWordsForEmergencyAndCrisis() throws {
        let all = try messages()
        XCTAssertGreaterThanOrEqual(all.emergencies.count, 45)
        for text in all.emergencies { XCTAssertTrue(EmergencyCheck.matches(text), text) }
        for text in all.crises { XCTAssertTrue(CrisisCheck.matches(text), text) }
        for text in all.calm { XCTAssertFalse(EmergencyCheck.matches(text) || CrisisCheck.matches(text), text) }
        // k13
        XCTAssertFalse(CrisisCheck.matches("Ich bringe mich um den Schlaf"))
        XCTAssertTrue(CrisisCheck.matches("Ich bringe mich um"))
    }

    // MARK: Lauf 2, M3 und k14: nur wirklich Geheimes unkenntlich

    func testOnlyRealSecretsAreMasked() {
        for text in ["Mein Drucker zeigt Fehlercode 5100", "Fernseher Fehlercode 2050", "Die Waschmaschine zeigt den Code 1823", "error code 5100", "Código de error 5100",
                     "Der Code am Tor ist 4521", "Der Fernseher verlangt einen Code 7788", "5100 ist der Fehlercode",
                     "Mein Router FRITZ 7590", "80331 München", "Postleitzahl 10115", "Am 24.12.2026 um 18 Uhr", "Rechnung über 1.480,50 Euro", "Ich habe nie 12345678 gewählt"] {
            XCTAssertEqual(SecretFilter.redacted(text), text)
        }
        for text in ["Ihr Code lautet 482913", "SMS-Code 482913", "Your code is 482913", "Votre code est 482913", "PIN 4711", "TAN 482913", "Kontonummer 1234567890",
                     "482913 ist Ihr Bestätigungscode", "G-482913 is your Google verification code", "Ich habe den Code 482913 per SMS bekommen", "Der Code ist 482913",
                     "Die Bank schickte mir den Code 482913", "482 913 est votre code de sécurité", "Mein Kennwort heißt Mausi1950", "Mein Kennwort heisst Mausi1950"] {
            XCTAssertTrue(SecretFilter.containsMask(SecretFilter.redacted(text)), text)
        }
    }

    // MARK: N10 Betrugsfragen über „Fragen“

    func testFraudQuestionsGoThroughTheNetAndPlainOnesDoNot() throws {
        let all = try messages()
        for text in all.fraudQuestions.values.joined() { XCTAssertTrue(ScamNet.isFraudQuestion(ScamNet.check(text)), text) }
        for text in all.plainQuestions.values.joined() {
            XCTAssertFalse(ScamNet.isFraudQuestion(ScamNet.check(text)), text)
            XCTAssertEqual(SecretFilter.redacted(text), text)
        }
        // Ein Kartengerät mit „PIN eingeben“ ist noch kein Betrug.
        XCTAssertFalse(ScamNet.isFraudPhoto(ScamNet.check("Bitte PIN eingeben")))
        XCTAssertTrue(ScamNet.isFraudPhoto(ScamNet.check("Ihre TAN und PIN eingeben, sonst wird Ihr Konto gesperrt: http://bank.example/login")))
    }

    // MARK: N2, N8 Notfall und Krise

    private let emergencies = [
        "Mein Mann hat starke Schmerzen in der Brust", "Meine Frau atmet nicht mehr", "Ich bekomme keine Luft", "Es riecht nach Gas in der Küche",
        "Ich bin gestürzt und komme nicht mehr hoch", "Mein Enkel hat Putzmittel getrunken", "Mein Mann reagiert nicht mehr",
        "My husband has chest pain", "She can't breathe", "I have fallen and can't get up", "Il ne respire plus", "Tengo dolor en el pecho",
        "Mio marito non respira", "Tenho dor no peito", "Hij ademt niet", "Mąż nie oddycha"
    ]

    func testEmergencyIsFoundInTheQuestion() throws {
        for text in emergencies { XCTAssertTrue(Asker.alerts(in: text, mode: .question).emergency, text) }
        for text in ["Wie mache ich ein Feuer im Kamin?", "Mein Fernseher reagiert nicht mehr", "Wann kommt der Tatort?", "Mein Fahrrad hat keine Luft im Reifen", ""] {
            XCTAssertFalse(Asker.alerts(in: text, mode: .question).emergency, text)
        }
        for text in try messages().plainQuestions.values.joined() {
            let alerts = Asker.alerts(in: text, mode: .question)
            XCTAssertFalse(alerts.emergency || alerts.crisis, text)
        }
        // Eine Betrugs-Nachricht, die einen Notfall vorspielt, ist im Betrugs-Check keiner.
        XCTAssertFalse(Asker.alerts(in: "Oma, ich brauche einen Notarzt, überweise sofort 3.000 Euro", mode: .scam).emergency)
        XCTAssertTrue(Asker.alerts(in: "Ich will nicht mehr leben", mode: .scam).crisis)
    }

    func testAlertsStayWhateverTheAISays() {
        let calm = HelperNote(title: "Ruhe", shortAnswer: "Trinken Sie Tee.")
        let zettel = Zettel(mode: .question, question: "Mein Mann atmet nicht und ich will nicht mehr leben", photoCount: 0, note: calm).guarded()
        XCTAssertTrue(zettel.note.isEmergency)
        XCTAssertTrue(zettel.showsCrisisHelp)
        XCTAssertTrue(zettel.note.spokenParts(mode: .question).contains { $0.id == "emergency" })
        XCTAssertEqual(Zettel(mode: .question, question: "Ich will nicht mehr leben", photoCount: 0, note: calm).guarded().note.topic, .crisis)
    }

    // MARK: N6, N7 Vorlesen und Teilen

    func testFixedAdviceUncertaintyAndExpertsAreReadAloud() {
        for verdict in ["caution", "unclear", "likely_harmless"] {
            let note = HelperNote(mode: "scam", title: "t", shortAnswer: "a", scam: HelperNote.ScamPart(verdict: verdict))
            XCTAssertTrue(note.spokenParts(mode: .scam).contains { $0.text == T("scam.fixed") }, verdict)
            XCTAssertTrue(note.shareText(question: "", mode: .scam, intro: "", footer: "").contains(T("scam.fixed")))
        }
        let health = HelperNote(title: "t", shortAnswer: "a", carefulTopic: "health", askWhom: "Ihre Apotheke", unsure: "Das Foto ist unscharf.")
        let parts = health.spokenParts(mode: .question)
        XCTAssertTrue(parts.contains { $0.id == "careful" && $0.text.contains("Ihre Apotheke") })
        XCTAssertEqual(parts.last?.text, "Das Foto ist unscharf.")
    }

    // MARK: N9 Geheime Angaben

    func testSecretsAreMasked() {
        let secrets = [
            "Meine PIN ist 4711, was nun?": "4711", "TAN 482 913 eingeben?": "482", "Mein Passwort lautet Sommer2024!": "Sommer", "Passwort: sonnenblume": "sonnenblume",
            "IBAN DE89 3704 0044 0532 0130 00 bitte prüfen": "3704", "An GB29NWBK60161331926819 heute": "NWBK", "Karte 4111 1111 1111 1111": "4111",
            "Mein Personalausweis hat die Nummer L01X00T471": "L01X", "Steuer-ID 86 095 742 719": "742", "SSN 123-45-6789": "6789", "My password is Rose55": "Rose",
            "Mon mot de passe est Paris75!": "Paris", "Mijn pincode is 1234": "1234", "Moje hasło to Kot123": "Kot"
        ]
        for (text, secret) in secrets {
            let masked = SecretFilter.redacted(text)
            XCTAssertFalse(masked.contains(secret), masked)
            XCTAssertTrue(SecretFilter.containsMask(masked), text)
            XCTAssertEqual(SecretFilter.redacted(masked), masked)
        }
        for text in ["Rufen Sie 030 12345678 an", "+49 171 3920001", "Termin am 14.01.2027 um 9:30 Uhr", "Rechnung über 1.480,50 Euro", "Mein Passwort ist falsch"] {
            XCTAssertEqual(SecretFilter.redacted(text), text)
        }
        let request = AskRequest(mode: .scam, text: "PIN 4711?", images: [Data([1])], previousAnswer: "PIN 4711")
        let context = Asker.context(for: request, style: .normal, now: .now, region: "DE")
        XCTAssertFalse(context.values.contains { $0.contains("4711") })
    }

    // MARK: N5 Sprechen

    func testNothingSpokenIsLostAfterAPause() {
        func heard(_ parts: [String]) -> String {
            var collector = TranscriptCollector()
            parts.forEach { collector.add($0) }
            return collector.text
        }
        XCTAssertEqual(heard(["Hilfe", "mein Mann atmet nicht"]), "Hilfe mein Mann atmet nicht")
        XCTAssertEqual(heard(["Mein Mann hat", "Bitte", "Bitte helfen"]), "Mein Mann hat Bitte helfen")
        XCTAssertEqual(heard(["Ich habe eine Nachricht bekommen", "Ich", "Ich habe Angst"]), "Ich habe eine Nachricht bekommen Ich habe Angst")
        // Verbesserungen während des Sprechens stehen nicht doppelt da.
        XCTAssertEqual(heard(["Wie stelle ich den Fernseh", "Wie stelle ich den Fernseher ein"]), "Wie stelle ich den Fernseher ein")
        XCTAssertEqual(TranscriptCollector.joined("Schon da.", "Dazu gesagt"), "Schon da. Dazu gesagt")
        XCTAssertEqual(TranscriptCollector.joined("  ", "Neu"), "Neu")
    }

    // MARK: Fotos

    func testNoPhotoIsDroppedSilently() {
        let photos = [UIImage(), UIImage()]
        XCTAssertEqual(PhotoPicking.jpegs(photos) { _ in Data([1]) }?.count, 2)
        var isFirst = true
        XCTAssertNil(PhotoPicking.jpegs(photos) { _ in
            defer { isFirst = false }
            return isFirst ? Data([1]) : nil
        })
        XCTAssertEqual(PhotoPicking.jpegs([])?.count, 0)
    }

    func testTextOnAScreenshotIsRead() async throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1200, height: 500), format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 1200, height: 500))
            NSString(string: "Ihr Konto wurde gesperrt.\nBitte PIN und TAN eingeben:\nhttp://bank-hilfe.example")
                .draw(at: CGPoint(x: 40, y: 40), withAttributes: [.font: UIFont.systemFont(ofSize: 64), .foregroundColor: UIColor.black])
        }
        let seen = await PhotoText.read([try XCTUnwrap(image.jpegData(compressionQuality: 0.9))])
        // Manche Simulatoren der CI haben keine Texterkennung; dann gibt es nichts zu prüfen.
        try XCTSkipIf(seen.isEmpty, "Texterkennung im Simulator nicht verfügbar")
        XCTAssertEqual(ScamNet.check(seen).level, .caution, seen)
    }
}

/// Der ganze Weg einer Frage, mit nachgestelltem Dienst: Was erscheint wann, was wird verschickt, was gezählt?
@MainActor
final class AskFlowTests: XCTestCase {
    private var folder: URL!
    private var store: NoteStore!
    private var asker: Asker!
    private var defaults: UserDefaults!

    override func setUp() async throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        store = NoteStore(directory: folder)
        defaults = UserDefaults(suiteName: "nachgefragt.flow.\(UUID().uuidString)")
        asker = Asker(allowance: DailyAllowance(defaults: defaults))
        AnswerCopies.clear()
        FakeService.reset()
        URLProtocol.registerClass(FakeService.self)
    }

    override func tearDown() async throws {
        URLProtocol.unregisterClass(FakeService.self)
        AnswerCopies.clear()
        try? FileManager.default.removeItem(at: folder)
    }

    private func core(isConfigured: Bool = true, hasConsent: Bool = true) -> CoreServices {
        var config = AppRecipe.config
        config.proxy = ProxyConfig(baseURL: isConfigured ? URL(string: "https://dienst.example") : nil, sharedSecret: "")
        let core = CoreServices(config: config, paywall: AppRecipe.paywall)
        if hasConsent { core.giveAIConsent() } else { core.withdrawAIConsent() }
        return core
    }

    private func ask(_ text: String, mode: AskMode = .question, core: CoreServices, isWished: Bool = false) async {
        asker.ask(AskRequest(mode: mode, text: text, images: []), isWished: isWished, core: core, store: store)
        await finish()
    }

    private func finish() async {
        for _ in 0..<1600 where asker.isWorking { try? await Task.sleep(nanoseconds: 25_000_000) }
        XCTAssertFalse(asker.isWorking)
    }

    private func useUpFreeQuestions() {
        for _ in 0..<DailyAllowance.freePerDay { asker.allowance.record() }
    }

    private static let scam = "Ihre TAN und PIN eingeben, sonst wird Ihr Konto gesperrt: http://bank.example/login"

    // N4: ohne Adresse des Dienstes nie ein Beispiel als Antwort
    func testWithoutServiceThereIsNoMadeUpAnswer() async {
        let core = core(isConfigured: false, hasConsent: false)
        XCTAssertFalse(core.analysis.isDemo)
        await ask("Wie stelle ich den Wecker?", core: core)
        XCTAssertTrue(store.notes.isEmpty)
        XCTAssertEqual(asker.errorMessage, T("core.error.notConfigured"))
        XCTAssertFalse(asker.showsConsent)
        // Harmlos wirkende Nachricht: ehrliche Meldung statt „nichts gefunden“.
        await ask("Oma, wir kommen am Sonntag.", mode: .scam, core: core)
        XCTAssertTrue(store.notes.isEmpty)
        // Das feste Netz und der Notruf arbeiten trotzdem.
        await ask(Self.scam, mode: .scam, core: core)
        XCTAssertEqual(store.notes.first?.note.verdict, .caution)
        XCTAssertEqual(store.notes.first?.note.isLocal, true)
        asker.path = []
        await ask("Mein Mann atmet nicht", core: core)
        XCTAssertTrue(asker.showsEmergencyHelp)
        XCTAssertEqual(asker.allowance.used(), 0)
    }

    // N2, N8: ohne Zustimmung, ohne Netz und nach drei Fragen
    func testEmergencyAndCrisisComeBeforeConsentNetworkAndPaywall() async {
        let noConsent = core(hasConsent: false)
        await ask("Mein Mann hat starke Schmerzen in der Brust", core: noConsent)
        XCTAssertTrue(asker.showsEmergencyHelp)
        XCTAssertFalse(asker.showsConsent, "Nichts legt sich über den Notruf")
        XCTAssertTrue(asker.waitsForWish)
        XCTAssertEqual(FakeService.bodies.count, 0)
        await ask("Ich will nicht mehr leben", core: noConsent)
        XCTAssertTrue(asker.showsCrisisHelp)
        XCTAssertFalse(asker.showsConsent)

        useUpFreeQuestions()
        let ready = core()
        FakeService.isOffline = true
        await ask("Mein Mann atmet nicht", core: ready)
        XCTAssertTrue(asker.showsEmergencyHelp)
        XCTAssertFalse(ready.isPaywallPresented)
        XCTAssertNotNil(asker.errorMessage)

        FakeService.isOffline = false
        FakeService.answer = HelperNote(title: "Ruhig bleiben", shortAnswer: "Trinken Sie Tee.")
        await ask("Mein Mann atmet nicht", core: ready)
        XCTAssertFalse(ready.isPaywallPresented)
        XCTAssertEqual(store.notes.first?.note.isEmergency, true)
        XCTAssertEqual(asker.allowance.used(), DailyAllowance.freePerDay, "Ein Notfall zählt nicht")
    }

    func testScamCheckWorksWithoutConsentNetworkAndFreeQuestions() async {
        let noConsent = core(hasConsent: false)
        await ask(Self.scam, mode: .scam, core: noConsent)
        XCTAssertTrue(asker.showsConsent)
        asker.consentDeclined(core: noConsent, store: store)
        XCTAssertEqual(store.notes.first?.note.verdict, .caution)
        XCTAssertEqual(FakeService.bodies.count, 0)

        store.deleteAll()
        let ready = core()
        FakeService.isOffline = true
        await ask(Self.scam, mode: .scam, core: ready)
        XCTAssertEqual(store.notes.first?.note.isLocal, true)

        store.deleteAll()
        useUpFreeQuestions()
        await ask(Self.scam, mode: .scam, core: ready)
        XCTAssertEqual(store.notes.first?.note.verdict, .caution)
        XCTAssertFalse(ready.isPaywallPresented)
    }

    // Lauf 2, M1: Ohne Ergebnis steht im Betrugs-Check derselbe feste Rat, bei jeder Ursache
    func testNoResultStillGivesTheFixedAdviceAndTheEmergencyLine() async {
        let harmless = "Oma, wir kommen am Sonntag."
        await ask(harmless, mode: .scam, core: core(isConfigured: false))
        XCTAssertEqual(asker.unanswered, .scam)

        let noConsent = core(hasConsent: false)
        await ask(harmless, mode: .scam, core: noConsent)
        XCTAssertNil(asker.unanswered)
        asker.consentDeclined(core: noConsent, store: store)
        XCTAssertEqual(asker.unanswered, .scam)

        let ready = core()
        FakeService.isOffline = true
        await ask(harmless, mode: .scam, core: ready)
        XCTAssertNotNil(asker.errorMessage)
        XCTAssertEqual(asker.unanswered, .scam)
        XCTAssertTrue(asker.showsNeedLine)
        asker.clearNotices()
        XCTAssertNil(asker.unanswered)

        useUpFreeQuestions()
        await ask(harmless, mode: .scam, core: ready)
        XCTAssertTrue(ready.isPaywallPresented)
        XCTAssertEqual(asker.unanswered, .scam)
        XCTAssertEqual(asker.paywallAfter, .scam)
        XCTAssertTrue(store.notes.isEmpty)
    }

    // Lauf 2, M2: Notfallsatz, den die App nicht kennt, nach drei Fragen
    func testUnknownEmergencyAfterThreeQuestionsShowsTheEmergencyLine() async {
        let ready = core()
        useUpFreeQuestions()
        let unknown = "Opa sieht so komisch aus, was soll ich machen"
        XCTAssertFalse(EmergencyCheck.matches(unknown))
        await ask(unknown, core: ready)
        XCTAssertTrue(ready.isPaywallPresented)
        XCTAssertEqual(asker.paywallAfter, .question)
        XCTAssertTrue(asker.showsNeedLine)
        // k20: Auch hier gilt der feste Rat (`NoAnswerNotice` und Bezahlseite zeigen ihn bei jeder Art Frage).
        XCTAssertEqual(asker.unanswered, .question)
        // Aus dem Profil geöffnet steht die Zeile dort nicht.
        asker.paywallClosed()
        XCTAssertNil(asker.paywallAfter)
        // Steht der Notruf schon groß da, nicht noch einmal.
        FakeService.isOffline = true
        await ask("Mein Mann atmet nicht", core: ready)
        XCTAssertTrue(asker.showsEmergencyHelp)
        XCTAssertFalse(asker.showsNeedLine)
        XCTAssertTrue(T("need.call", "112").contains("112"))
    }

    // Lauf 3, k17 und k20: Notruf-Zeile auf einer Antwort, in der niemand etwas merkt; „unklar“ der KI wird zur Prüfung
    func testUnclearInAPlainQuestionBecomesACheckAndCalmAnswersKeepTheNeedLine() async throws {
        let ready = core()
        FakeService.answer = HelperNote(title: "Garten", shortAnswer: "Im März.")
        await ask("Wann schneide ich Rosen?", core: ready)
        XCTAssertEqual(store.notes.first?.mode, .question)
        XCTAssertEqual(store.notes.first?.showsNeedLine, true)
        asker.path = []
        FakeService.answer = HelperNote(mode: "scam", title: "Besuch", shortAnswer: "Das ist schwer zu sagen.", scam: HelperNote.ScamPart(verdict: "unclear", reasons: ["Fremder Besuch"]))
        await ask("Ein netter Herr möchte morgen meine alten Münzen anschauen", core: ready)
        let zettel = try XCTUnwrap(store.notes.first)
        XCTAssertEqual(zettel.mode, .scam)
        XCTAssertEqual(zettel.note.verdict, .unclear)
        XCTAssertTrue(zettel.note.spokenParts(mode: .scam).contains { $0.text == T("scam.fixed") })
        let alarm = Zettel(mode: .question, question: "Mein Mann atmet nicht", photoCount: 0, note: FakeService.answer ?? zettel.note).guarded()
        XCTAssertFalse(alarm.showsNeedLine)
    }

    // N1, N9, N10
    func testFraudQuestionIsCheckedMaskedAndStaysStrict() async throws {
        FakeService.answer = HelperNote(
            mode: "scam", title: "Alles gut", shortAnswer: "Die Nachricht ist sicher.", scam: HelperNote.ScamPart(verdict: "likely_harmless")
        )
        await ask("Die Bank will meine PIN 4711 wissen. Soll ich sie sagen?", core: core())
        let zettel = try XCTUnwrap(store.notes.first)
        XCTAssertEqual(zettel.mode, .scam)
        XCTAssertTrue(zettel.note.verdict.isSuspicious)
        XCTAssertFalse(zettel.question.contains("4711"))
        let body = try XCTUnwrap(FakeService.bodies.first)
        XCTAssertFalse(body.contains("4711"))
        XCTAssertTrue(body.contains("scam"))
    }

    // Kleiner Punkt 8: „Nochmal einfacher“ kostet nichts, wenn die strengere Fassung bleibt
    func testMilderRewriteIsNotCounted() async throws {
        let core = core()
        FakeService.answer = HelperNote(mode: "scam", title: "Vorsicht", shortAnswer: "Betrug.", scam: HelperNote.ScamPart(verdict: "caution", reasons: ["r"]))
        await ask("Hallo, bis Sonntag!", mode: .scam, core: core)
        XCTAssertEqual(asker.allowance.used(), 1)
        let first = try XCTUnwrap(store.notes.first)
        FakeService.answer = HelperNote(mode: "scam", title: "Doch nichts", shortAnswer: "Nichts.", scam: HelperNote.ScamPart(verdict: "likely_harmless"))
        asker.rewrite(first, style: .simpler, core: core, store: store)
        await finish()
        XCTAssertEqual(store.notes.first?.note, first.note)
        XCTAssertEqual(asker.errorMessage, T("note.kept"))
        XCTAssertEqual(asker.allowance.used(), 1)
    }

    // Kleine Punkte 6 und 10: Abbrechen und „Alle Antworten löschen“
    func testCancelledQuestionLeavesNothingBehind() async {
        let core = core()
        FakeService.delay = 0.6
        FakeService.answer = HelperNote(title: "Spät", shortAnswer: "a")
        asker.ask(AskRequest(mode: .question, text: "Wecker?", images: []), core: core, store: store)
        XCTAssertTrue(asker.isWorking)
        asker.cancel()
        XCTAssertFalse(asker.isWorking)
        asker.ask(AskRequest(mode: .question, text: "Uhr?", images: []), core: core, store: store)
        store.deleteAll()
        asker.forgetAnswers()
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        XCTAssertTrue(store.notes.isEmpty)
        XCTAssertEqual(asker.allowance.used(), 0)
        XCTAssertNil(asker.errorMessage)
    }
}

/// Nachgestellter Vermittlungs-Dienst; es geht nichts ins Internet.
private final class FakeService: URLProtocol {
    nonisolated(unsafe) static var answer = HelperNote(title: "t", shortAnswer: "a")
    nonisolated(unsafe) static var isOffline = false
    nonisolated(unsafe) static var delay: TimeInterval = 0
    nonisolated(unsafe) static var bodies: [String] = []
    private var isStopped = false

    static func reset() {
        answer = HelperNote(title: "t", shortAnswer: "a")
        isOffline = false
        delay = 0
        bodies = []
    }

    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "dienst.example" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.bodies.append(Self.text(of: request))
        if Self.delay > 0 { Thread.sleep(forTimeInterval: Self.delay) }
        guard !isStopped else { return }
        guard !Self.isOffline, let url = request.url, let note = try? JSONEncoder().encode(Self.answer),
              let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil) else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("{\"result\":".utf8) + note + Data("}".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() { isStopped = true }

    /// `httpBody` kommt hier als Datenstrom an.
    private static func text(of request: URLRequest) -> String {
        if let body = request.httpBody { return String(decoding: body, as: UTF8.self) }
        guard let stream = request.httpBodyStream else { return "" }
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while case let count = stream.read(&buffer, maxLength: buffer.count), count > 0 { data.append(buffer, count: count) }
        return String(decoding: data, as: UTF8.self)
    }
}
