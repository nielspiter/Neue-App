import PhotoCore
import SwiftUI
import UserNotifications
import XCTest
@testable import Lichtung

/// Gestaltung 28.12.2026: je Punkt eine Prüfung, die ohne die Änderung scheitert.
final class AchterDurchgangTests: XCTestCase {
    private func text(_ key: String, _ language: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
    }

    /// Fällige Erinnerungen erscheinen auch, während die App offen ist. Ohne diese Antwort zeigt iOS sie nicht.
    @MainActor func testDueReminderShowsWhileAppIsOpen() {
        let opener = NotificationOpener(store: LibraryStore(demo: true))
        let answer = #selector(UNUserNotificationCenterDelegate.userNotificationCenter(_:willPresent:withCompletionHandler:))
        XCTAssertTrue(opener.responds(to: answer))
    }

    // MARK: E1 Leere Bereiche

    @MainActor func testEmptyAreaLeadsToAnAreaWithSomethingInIt() throws {
        for area in AreaKind.allCases {
            let report = demo(without: area)
            let next = try XCTUnwrap(StartView.next(report, after: area), "\(area)")
            XCTAssertNotEqual(next.area, area)
            XCTAssertEqual(next.area, StartView.rows(report).first, "\(area): zuerst der größte")
            XCTAssertGreaterThan(report.bytes(next.area), 0, "\(area) führt zu einem Bereich ohne Betrag")
            XCTAssertEqual(next.title, T("start.review.\(next.area.rawValue)"))
            XCTAssertNotNil(StartView.size(next.area, report))
        }
        XCTAssertNil(StartView.next(LibraryReport(), after: .series), "Nirgends etwas: weiter zum Durchgang des Monats")
    }

    /// Demo mit genau einem leeren Bereich.
    private func demo(without area: AreaKind) -> LibraryReport {
        var report = DemoLibrary.report()
        switch area {
        case .series: report.series = []
        case .duplicates: report.duplicates = []
        case .oldScreenshots: report.oldScreenshots = []
        case .expired: report.expired = []
        case .videos: report.videos = []
        case .blurry: report.blurry = []
        }
        return report
    }

    /// Alles, was die App vorschlägt oder ansehen lässt.
    private func open(_ report: LibraryReport) -> Set<String> {
        var ids = Set(report.series.flatMap { $0.deletable().map(\.item.id) })
        ids.formUnion(report.duplicates.flatMap { $0.extras.map(\.id) })
        ids.formUnion(report.expired.map(\.id))
        ids.formUnion(report.oldScreenshots.map(\.id))
        ids.formUnion(report.blurry.map(\.id))
        return ids
    }

    /// Unter „bleiben“ steht nichts, was zugleich vorgeschlagen, vorgemerkt oder zu prüfen ist (Nachprüfung 28.12.2026, M1).
    @MainActor func testPhotosThatStayAreNeverProposed() throws {
        for area in AreaKind.allCases {
            let report = demo(without: area)
            for most in [8, 12] {
                let shown = StartView.newest(report, without: [], most: most)
                XCTAssertTrue(open(report).isDisjoint(with: shown.map(\.id)), "\(area)")
                XCTAssertLessThanOrEqual(shown.count, most)
                XCTAssertFalse(shown.contains(where: \.isVideo))
            }
        }
        // Frische Serie: sechs der acht neuesten Bilder, dazu ein Bild zum Prüfen.
        let photos = (0..<8).map { LibItem(id: "n\($0)", bytes: 1_000_000, date: .now, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024) }
        var fresh = LibraryReport()
        fresh.items = photos
        fresh.series = [try XCTUnwrap(PhotoSeries.make(id: "s", members: photos.prefix(6).enumerated().map { i, item in
            SeriesMember(item: item, metrics: ShotMetrics(sharpness: Double(1000 - i * 100), faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
        }))]
        let proposed = open(fresh)
        XCTAssertFalse(proposed.isEmpty)
        let shown = StartView.newest(fresh, without: ["n7"], most: 8).map(\.id)
        XCTAssertTrue(proposed.union(["n7"]).isDisjoint(with: shown))
        XCTAssertFalse(shown.isEmpty, "Das beste Bild und das freie bleiben")
        // Ist jedes neue Bild offen, bleibt nichts zu zeigen; dann entfällt der Block samt Satz.
        XCTAssertTrue(StartView.newest(fresh, without: Set(photos.map(\.id)), most: 8).isEmpty)
    }

    /// Weniger statt älterer Bilder: Was wegfällt, wird nicht aufgefüllt.
    @MainActor func testMissingPhotosAreNotFilledUp() {
        var report = LibraryReport()
        report.items = (0..<20).map { LibItem(id: "n\($0)", bytes: 1, date: .now, isVideo: false, duration: 0, pixelWidth: 1, pixelHeight: 1) }
        XCTAssertEqual(StartView.newest(report, without: [], most: 8).count, 8)
        XCTAssertEqual(StartView.newest(report, without: ["n0", "n1"], most: 8).map(\.id), ["n2", "n3", "n4", "n5"])
    }

    // MARK: S1, S2, S4

    @MainActor func testReminderIsCheckedOnEveryVisit() {
        XCTAssertTrue(MeView.isShown(tab: "me", phase: .active))
        XCTAssertFalse(MeView.isShown(tab: "start", phase: .active), "Nach einem Seitenwechsel wird neu geprüft")
        XCTAssertFalse(MeView.isShown(tab: "me", phase: .background), "Nach den iPhone-Einstellungen wird neu geprüft")
    }

    /// Bleibt nur Verschontes, ist aufgeräumt; der Bereich bleibt erreichbar.
    @MainActor func testOnlySparedCopiesMeansNothingToDo() {
        let photos = ["k0", "k1"].map { LibItem(id: $0, bytes: 1_000_000, date: .now, isVideo: false, duration: 0, pixelWidth: 1, pixelHeight: 1) }
        var report = LibraryReport()
        report.items = photos
        report.duplicates = [DuplicateGroup(items: photos)]
        XCTAssertEqual(StartView.primary(report)?.area, .duplicates)
        XCTAssertTrue(StartView.reviewed(report).isEmpty)
        report.spared = ["k1"]
        XCTAssertNil(StartView.primary(report), "Sonst stünde da „0 MB, können weg“")
        XCTAssertEqual(StartView.reviewed(report), [.duplicates])
        XCTAssertNil(StartView.next(report, after: .series))
    }

    func testHelpTextsInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            XCTAssertTrue(try text("help.pull", language).contains("FotoSaldo"), language)
            XCTAssertNotEqual(try text("help.estimate", language), "help.estimate", language)
        }
    }

    // MARK: Falsch gelesene Striche (Zufallslauf 28.12.2026)

    private func isSure(_ text: String) -> Bool {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        let taken = cal.date(from: DateComponents(year: 2026, month: 10, day: 1))!
        return ExpiryParser.evaluate(text: text, captured: taken, calendar: cal)?.isSure == true
    }

    /// „18.10.2026 –“ ist ein offenes Ende, auch wenn der Strich in der nächsten Zeile gelesen wird.
    func testOpenEndOnTheNextLineIsNotSure() {
        XCTAssertTrue(isSure("Bordkarte\nFlug OS 231\n18.10.2026"))
        for end in ["\n–", "\n– ", "\n-", "\n—", " \n – ", "\n\n–", "\n..", "\n–\nGate C36"] {
            XCTAssertFalse(isSure("Bordkarte\nFlug OS 231\n18.10.2026" + end), end)
        }
        XCTAssertFalse(isSure("Boarding pass\nFlight BA 117\n18 Oct 2026\n–"))
    }

    /// Ein Strich vor oder hinter der Strecke kann ein Pfeil gewesen sein, der etwas anderes heißt.
    func testDashOutsideTheRouteIsNotSure() {
        for route in ["- Wien nach Graz", "– Wien nach Graz", "— Wien nach Graz", "-\nWien nach Graz", "Wien nach Graz -", "Wien nach Graz\n–", "- Wien – Graz"] {
            XCTAssertFalse(isSure("Zugticket\n" + route + "\nAbfahrt 18.10.2026 08:12\nPlatz 61"), route)
        }
        XCTAssertFalse(isSure("Zugticket -\nWien nach Graz\nAbfahrt 18.10.2026 08:12\nPlatz 61"))
    }

    /// Verstandene Striche lösen keine Nachfrage aus: zwischen zwei Orten, vor der Uhrzeit, zwischen zwei Uhrzeiten.
    func testUnderstoodDashesStaySure() {
        for text in ["Zugticket\nWien – Graz\nAbfahrt 18.10.2026 08:12\nPlatz 61", "Zugticket\nWien (VIE) - Berlin (BER)\nAbfahrt 18.10.2026 08:12\nPlatz 61",
                     "Zugticket\nWien nach Graz\nAbfahrt 18.10.2026 – 08:12\nPlatz 61", "Zugticket\nWien nach Graz\nAbfahrt 18.10.2026 08:12 – 10:47\nPlatz 61",
                     "Zugticket\nWien nach Graz\nAbfahrt 18.10.2026 08:12 Uhr - 10:47 Uhr\nPlatz 61", "E-Ticket\nVorstellung 18.10.2026 20:15 Uhr\nReihe F Platz 7"] {
            XCTAssertTrue(isSure(text), text)
        }
    }

    // MARK: Verdeckte Hauptseiten

    /// Verdeckte Seiten sind für VoiceOver weg, gezeigte da. Geprüft an der echten Navigation, nicht am SwiftUI-Zusatz.
    @MainActor func testHiddenPageIsHiddenFromVoiceOver() async throws {
        func root(_ isShown: Bool) -> AnyView {
            AnyView(NavigationStack { Text("Seite").hiddenWithItsPage() }.environment(\.isPageShown, isShown))
        }
        func navigation(_ controller: UIViewController) -> UINavigationController? {
            if let found = controller as? UINavigationController { return found }
            for child in controller.children { if let found = navigation(child) { return found } }
            return nil
        }
        let host = UIHostingController(rootView: root(true))
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        for isShown in [true, false, true] {
            host.rootView = root(isShown)
            for _ in 0..<50 where navigation(host)?.view.accessibilityElementsHidden != !isShown { try await Task.sleep(nanoseconds: 100_000_000) }
            XCTAssertEqual(try XCTUnwrap(navigation(host)).view.accessibilityElementsHidden, !isShown)
        }
    }

    // MARK: R2, R3

    /// Einschalten, iOS fragt, die Rückkehr in die App prüft, erst danach steht die Erinnerung (Nachprüfung 28.12.2026, R2).
    @MainActor func testSwitchStaysOnWhileTheReminderIsBeingPlanned() async {
        let reminder = ReminderSwitch()
        var isOn = false, isPlanned = false
        func check() async { await reminder.check(isOn: isOn, show: { isOn = $0 }, isActive: { isPlanned }) }
        await reminder.set(true, show: { isOn = $0 }, plan: { _ in
            await check()
            XCTAssertTrue(isOn, "Mitten im Einschalten bleibt der Schalter ein")
            isPlanned = true
            return true
        })
        XCTAssertTrue(isOn)
        XCTAssertFalse(reminder.denied)
        // Danach wird weiter ehrlich geprüft.
        isPlanned = false
        await check()
        XCTAssertFalse(isOn)
        // Abgelehnt: aus, mit Hinweis.
        await reminder.set(true, show: { isOn = $0 }, plan: { _ in false })
        XCTAssertFalse(isOn)
        XCTAssertTrue(reminder.denied)
    }

    /// Eine Prüfung, die vor dem Einschalten begann, darf danach nichts mehr ausschalten.
    @MainActor func testLateCheckDoesNotUndoSwitchingOn() async {
        let reminder = ReminderSwitch()
        var isOn = true
        await reminder.check(isOn: true, show: { isOn = $0 }, isActive: {
            await reminder.set(true, show: { isOn = $0 }, plan: { _ in true })
            return false
        })
        XCTAssertTrue(isOn)
    }

    /// „Alle Daten löschen“ räumt die Dateien jeder früheren Fassung weg (R3).
    @MainActor func testFilesOfEveryEarlierVersionAreRemoved() throws {
        let earlier = (4..<ReadingCache.version).map { "durchsicht-v2-\($0).plist" } + ["durchsicht-v1-3.plist", "durchsicht-v1-4.plist"]
            + ["gelesen-v1.json", "gelesen-v2.json"] + (3..<ReadingCache.version).map { "gelesen-v\($0).plist" }
        for name in earlier { try Data([1]).write(to: ownFolder.appendingPathComponent(name)) }
        ReportArchive.clear(in: ownFolder)
        ReadingCache.clear(in: ownFolder)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: ownFolder.path), [])
        XCTAssertFalse(ReportArchive.old.contains(try XCTUnwrap(ReportArchive.url()).lastPathComponent), "Die gültige Datei bleibt")
        XCTAssertFalse(ReadingCache.old.contains(try XCTUnwrap(ReadingCache.url()).lastPathComponent))
    }

    // MARK: E2 Start

    @MainActor func testSelectedPartIsTallerAndNoneIsWhenNothingIsSelected() {
        XCTAssertEqual(SpaceBand.partHeight(1, selected: 1, of: 26), 26)
        XCTAssertEqual(SpaceBand.partHeight(0, selected: 1, of: 26), 18)
        XCTAssertEqual(SpaceBand.partHeight(0, selected: nil, of: 26), 26)
    }

    @MainActor func testEveryAreaKeepsItsOwnColor() {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let tones = [AreaKind.series, .duplicates, .oldScreenshots, .expired].map { UIColor(LStyle.tone($0)).resolvedColor(with: light) }
        XCTAssertEqual(Set(tones).count, 4, "Jeder Bereich hat seinen eigenen Ton, unabhängig vom Rang")
    }

    @MainActor func testSmallPhoneGetsTheLowPicture() {
        XCTAssertEqual(StartView.pictureHeight(large: false, screen: 667), 72)
        XCTAssertEqual(StartView.pictureHeight(large: false, screen: 852), 132)
        XCTAssertEqual(StartView.pictureHeight(large: true, screen: 667), 150)
    }

    // MARK: E3 Begrüßung und große Videos

    @MainActor func testSmallPhoneGetsTheShortBoardingPass() {
        XCTAssertTrue(BoardingStub.fits(84))
        XCTAssertFalse(BoardingStub.fits(120))
    }

    /// Kacheln für 353 Punkte dürfen eine Seite mit 335 nicht breiter machen.
    @MainActor func testWideTilesDoNotWidenThePage() {
        let field = FixedField(height: 100) { Color.red.frame(width: 353, height: 100) }
        let host = UIHostingController(rootView: field)
        XCTAssertEqual(host.sizeThatFits(in: CGSize(width: 335, height: 600)).width, 335, accuracy: 0.5)
    }

    // MARK: E4 Alte Screenshots

    func testOldScreenshotLinesInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let picked = String(format: try text("old.picked", language), 2, 212)
            XCTAssertTrue(picked.contains("2") && picked.contains("212"), language)
            XCTAssertLessThanOrEqual(picked.count, 26, "\(language): passt nicht neben den Befehl")
            XCTAssertLessThanOrEqual(String(format: try text("old.unreadShort", language), 71).count, 30, language)
            XCTAssertNotEqual(try text("old.readNow", language), "old.readNow")
            XCTAssertNotEqual(try text("old.empty", language), "old.empty")
        }
    }

    // MARK: E5 Bezahlseite

    @MainActor func testSmallPhoneLeavesOutOnlyThePictures() {
        XCTAssertFalse(SaldoPaywall.showsPictures(screen: 667))
        XCTAssertTrue(SaldoPaywall.showsPictures(screen: 844))
        XCTAssertEqual(SaldoPaywall.planHeight(screen: 667), 60)
        XCTAssertEqual(SaldoPaywall.planHeight(screen: 844), 66)
    }

    /// Größte Schrift: Abbuchungstag, Betrag und Verlängerung stehen in jeder Sprache fest über dem Knopf.
    func testRenewalLineNamesDayAndAmount() throws {
        let now = Date(timeIntervalSince1970: 1_798_700_000)
        let year = PaywallOffer(id: "jahr", isYearly: true, price: "19,99 €", perMonth: nil, zero: "0,00 €", trialDays: 7)
        XCTAssertTrue(year.renewal(from: now).contains(Fmt.dayMonthLong(year.chargeDay(from: now))))
        XCTAssertTrue(year.renewal(from: now).contains("19,99 €"))
        let month = PaywallOffer(id: "monat", isYearly: false, price: "3,99 €", perMonth: nil, zero: "0,00 €", trialDays: 0)
        XCTAssertTrue(month.renewal(from: now).contains(T("pay.step.today")))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let line = try text("pay.renewal", language)
            XCTAssertTrue(line.contains("%1$@") && line.contains("%2$@"), language)
        }
    }

    // MARK: E6 Serien und „i“

    @MainActor func testKeptStrokeComesFirstInTheList() {
        for series in DemoLibrary.report().series {
            let marks = series.keptFirst
            XCTAssertEqual(marks.count, series.strokes.count)
            XCTAssertEqual(marks.first, .stays, series.id)
            let stays = marks.filter { $0 == .stays }.count
            XCTAssertTrue(marks.prefix(stays).allSatisfy { $0 == .stays }, series.id)
        }
    }

    func testInfoIsShortInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let note = try text("start.saldo.note", language)
            XCTAssertLessThanOrEqual(note.filter { ".!?".contains($0) }.count, 3, language)
            for gone in ["band.note", "start.pull", "series.strokes", "old.readMore"] {
                XCTAssertEqual(try text(gone, language), gone, language)
            }
        }
    }

    // MARK: Fotos

    @MainActor func testPhotoWaitsForTheViewItIsAbout() {
        func goal(_ arguments: [String: String]) -> ShotCurtain.Goal? { ShotCurtain.goal { arguments.merging(["shotStage": "2"]) { a, _ in a }[$0] } }
        XCTAssertEqual(goal(["shotBalance": "YES"]), .balance)
        XCTAssertEqual(goal(["shotBalance": "YES", "shotDialog": "help"]), .dialog)
        XCTAssertEqual(goal(["startTab": "duplicates", "shotBottom": "YES"]), .bottom)
        XCTAssertEqual(goal(["startTab": "pass"]), .page("pass"))
        XCTAssertEqual(goal(["startTab": "pass", "shotWipe": "YES"]), .dialog)
        XCTAssertEqual(goal(["startTab": "old"]), .page("old"))
        XCTAssertEqual(goal(["shotPart": "YES"]), .limit)
        XCTAssertNil(goal([:]))
        XCTAssertNil(goal(["showPaywall": "YES", "shotBottom": "YES"]))
        XCTAssertNil(ShotCurtain.goal { ["startTab": "pass"][$0] }, "Ohne Foto-Lauf gibt es keinen Vorhang")
    }
}
