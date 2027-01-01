import Combine
import SwiftUI
import UIKit
import UserNotifications
import PhotoCore

@main
struct VerabredetApp: App {
    @State private var core: CoreServices
    @State private var dating = ActiveDatingService.live()
    /// Liegt hier und nicht im Hauptbereich, damit ein Sprachwechsel nicht auf den ersten Reiter zurückspringt.
    @State private var nav = AppNav()
    @Environment(\.scenePhase) private var scenePhase
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    init() {
        #if DEBUG
        // Bildschirmfotos entstehen auf Rechnern in anderen Zeitzonen: Dort gilt die Uhr der Beispiel-Stadt.
        if UserDefaults.standard.bool(forKey: "seedDemo") || UserDefaults.standard.bool(forKey: "shotEmpty") {
            setenv("TZ", Cities.vienna.zoneID, 1)
            NSTimeZone.resetSystemTimeZone()
        }
        #endif
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        LocalOnly.excludeResults()
        _core = State(initialValue: Self.makeCore())
    }

    /// Kern-Dienste in der gewählten App-Sprache (Texte, Bezahlseite, Beispiel-Ergebnis).
    @MainActor
    private static func makeCore() -> CoreServices {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoCheck.data())
        // `-showPaywall YES` (Bildschirmfotos) öffnet die eigene Plus-Seite, siehe `RootView`.
        core.isPaywallPresented = false
        return core
    }

    var body: some Scene {
        WindowGroup {
            WelcomeGate {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { answers in
                        dating.applyOnboarding(cityID: answers["city"], seeking: answers["seeking"])
                    },
                    plan: { _, next in Color.clear.onAppear(perform: next) },
                    main: { AgeDoor { RootView() } }
                )
            }
            .environment(core)
            .environment(dating)
            .environment(nav)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                core = Self.makeCore()
                dating.refresh(now: nav.now)
                Companion.followLanguage(dating.meetings, calendar: dating.calendar(of:))
            }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                dayMayHaveChanged()
                LocalOnly.excludeResults()
                core.paywall = AppRecipe.paywall
                Companion.followLanguage(dating.meetings, calendar: dating.calendar(of:))
            }
            .onReceive(Self.dayChanges) { _ in dayMayHaveChanged() }
        }
    }

    /// Mitternacht, Zeitumstellung oder neue Zeitzone, während die App offen ist.
    private static let dayChanges = NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
        .merge(with: NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification))
        .receive(on: DispatchQueue.main)

    /// Neue Beispiel-Woche, falls die alte vorbei ist, und alle Ansichten mit dem heutigen Tag neu rechnen.
    private func dayMayHaveChanged() {
        nav.tick()
        dating.refresh(now: nav.now)
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die Erinnerung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let appearanceKey = "verabredet.appearance"
    static let checkInKey = "verabredet.checkins"
    static let rulesKey = "verabredet.rulesAccepted"
    /// Die Erklärung der zwei Kreise war schon einmal offen.
    static let circlesKey = "verabredet.circlesSeen"
    /// Die erste Seite vor den Fragen ist gelesen (`Welcome`).
    static let welcomeKey = "verabredet.welcomeSeen"
    /// Sprache, in der die geplanten Erinnerungen geschrieben sind.
    static let checkInLanguageKey = "verabredet.checkins.language"
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case plans, mine, meetings, me }
    var tab: Tab = .plans
    var showPropose = false
    var showFilter = false
    var showPlus = false
    /// Erklärung der zwei Kreise und der Beispiel-Personen: einmal beim ersten Öffnen, danach über die Marke „Beispiel-Personen“.
    var showCircles = false
    /// Seiten über der Woche: die Liste aller Pläne (neue Fassung) und ein offener Plan.
    enum WeekRoute: Hashable { case all, plan(UUID) }
    var weekPath: [WeekRoute] = []
    /// Ein Plan ist offen. Er nimmt die ganze Seite ein, die Liste nicht.
    var showsPlan: Bool {
        if case .plan? = weekPath.last { return true }
        return false
    }
    /// Gerade zugesagt: Die zwei Kreise rücken einmal groß zusammen (`AgreedView`).
    struct Agreed: Identifiable, Equatable { let id: UUID }
    var agreed: Agreed?
    /// Welches Treffen der Reiter „Treffen“ groß zeigt; `nil` = das nächste.
    var shownMeeting: UUID?
    /// Offenes Gespräch (Kennung des Treffens).
    var meetPath: [UUID] = []
    /// Angefangene, noch nicht gesendete Texte. Nur im Arbeitsspeicher: je Gespräch, je Plan und der eigene Vorschlag.
    var chatDrafts: [UUID: String] = [:]
    var applyDrafts: [UUID: String] = [:]
    var proposeDraft = ""
    /// Seiten über „Ich“. Ein Pfad statt `navigationDestination(isPresented:)`: War der Bool beim ersten Zeichnen schon wahr,
    /// zeichnete sich die Seite bei etwa jedem zweiten Start endlos neu.
    enum MeRoute: Hashable { case settings, blocked, datasheet, consent, cancel }
    var mePath: [MeRoute] = []
    /// Einstellungen im Reiter „Ich“ offen.
    var showSettings: Bool {
        get { mePath.contains(.settings) }
        set { mePath = newValue ? [.settings] : [] }
    }

    /// Uhr der Ansichten (in Tests gestellt).
    @ObservationIgnored var clock: () -> Date = { Date.now }
    private(set) var lastTick = Date.now

    /// Jetzt. Wer es im Aufbau einer Ansicht liest, wird bei `tick()` neu gezeichnet: So stimmen Woche, freie Anfragen und
    /// Listen auch, wenn die App über Mitternacht offen blieb.
    var now: Date {
        _ = lastTick
        return clock()
    }

    func tick() { lastTick = clock() }

    /// Nach „Alle Daten löschen“: wieder am Anfang.
    func reset() {
        tab = .plans
        weekPath = []
        meetPath = []
        chatDrafts = [:]
        applyDrafts = [:]
        proposeDraft = ""
        agreed = nil
        shownMeeting = nil
        showSettings = false
        showFilter = false
        showPropose = false
        showPlus = false
        showCircles = false
    }

    /// Das Treffen zu einem Plan im Reiter „Treffen“ zeigen.
    func showMeeting(of plan: DatePlan, in dating: ActiveDatingService) {
        showMeeting(dating.meeting(for: plan.id)?.id)
    }

    func showMeeting(_ id: UUID?) {
        weekPath = []
        meetPath = []
        shownMeeting = id
        tab = .meetings
        agreed = nil
    }

    /// Gleich in das Gespräch zu einem Treffen.
    func write(to meetingID: UUID) {
        showMeeting(meetingID)
        meetPath = [meetingID]
    }

    /// Plan der Woche öffnen, von jedem Reiter aus. Aus der Liste geöffnet, führt „Zurück“ wieder in die Liste.
    func open(planID: UUID) {
        let fromList = tab == .plans && weekPath.first == .all
        tab = .plans
        weekPath = fromList ? [.all, .plan(planID)] : [.plan(planID)]
    }
}

/// Was nur auf diesem iPhone liegen soll, geht auch nicht in die iCloud-Sicherung.
enum LocalOnly {
    static func exclude(_ url: URL) {
        var url = url
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? url.setResourceValues(values)
    }

    /// Ergebnisse der Foto-KI, die der Kern je Foto merkt.
    static func excludeResults() {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        let folder = base.appendingPathComponent("PhotoCoreResults", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        exclude(folder)
    }
}

/// Eigene Profilfotos: JPEG-Dateien in „Application Support/Profilfotos“ (nur dieses iPhone, ohne iCloud-Sicherung).
enum PhotoStore {
    static var folder: URL {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                 appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        let dir = base.appendingPathComponent("Profilfotos", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        LocalOnly.exclude(dir)
        return dir
    }

    /// Speichert ein Foto verkleinert (längste Seite 1600 px) und gibt den Dateinamen zurück.
    static func save(_ data: Data) -> String? {
        guard let image = UIImage(data: data) else { return nil }
        let scaled = downscale(image, maxSide: 1_600)
        guard let jpeg = scaled.jpegData(compressionQuality: 0.85) else { return nil }
        let name = UUID().uuidString + ".jpg"
        do {
            try jpeg.write(to: folder.appendingPathComponent(name), options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    /// Zuletzt gezeigte Fotos, damit nicht jede Zeichnung neu von der Platte liest.
    private static let cache = NSCache<NSString, UIImage>()

    static func load(_ name: String) -> UIImage? {
        if let image = cache.object(forKey: name as NSString) { return image }
        guard let image = UIImage(contentsOfFile: folder.appendingPathComponent(name).path) else { return nil }
        cache.setObject(image, forKey: name as NSString)
        return image
    }

    /// Inhalt der Datei, damit ein gerade gelöschtes Foto zurückgeholt werden kann (nur im Arbeitsspeicher).
    static func data(_ name: String) -> Data? { try? Data(contentsOf: folder.appendingPathComponent(name)) }

    static func restore(_ data: Data, as name: String) -> Bool {
        do {
            try data.write(to: folder.appendingPathComponent(name), options: .atomic)
            return true
        } catch {
            return false
        }
    }

    static func delete(_ name: String) {
        cache.removeObject(forKey: name as NSString)
        try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
    }

    /// `false`: Es liegen noch Fotos auf dem iPhone. `target` nur für Tests.
    @discardableResult
    static func deleteAll(in target: URL? = nil) -> Bool {
        cache.removeAllObjects()
        // Einmal lesen: `folder` legt den Ordner beim Lesen neu an.
        let target = target ?? folder
        try? FileManager.default.removeItem(at: target)
        return !FileManager.default.fileExists(atPath: target.path)
    }

    static func downscale(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let side = max(image.size.width, image.size.height)
        guard side > maxSide else { return image }
        let factor = maxSide / side
        let size = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

/// Treffen-Begleiter: Rückmelde-Erinnerung je Treffen (an/aus nur auf dem iPhone) und Text zum Teilen.
enum Companion {
    enum Outcome: Equatable {
        case on, off
        /// Mitteilungen sind nicht erlaubt: Es ist nichts geplant.
        case denied
        /// Der Zeitpunkt ist vorbei oder das Treffen abgesagt.
        case tooLate
    }

    private static var ids: [String] {
        get { UserDefaults.standard.stringArray(forKey: Prefs.checkInKey) ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: Prefs.checkInKey) }
    }

    /// Reine Regel (getestet): „an“ heißt immer, dass wirklich etwas geplant ist.
    static func outcome(wantsOn: Bool, meeting: Meeting, now: Date, allowed: Bool) -> Outcome {
        guard wantsOn else { return .off }
        guard CheckIn.shouldSchedule(meeting, now: now) else { return .tooLate }
        return allowed ? .on : .denied
    }

    @MainActor
    static func set(_ on: Bool, for meeting: Meeting, calendar: Calendar) async -> Outcome {
        forget([meeting])
        guard on else { return .off }
        guard CheckIn.shouldSchedule(meeting, now: .now) else { return .tooLate }
        let result = outcome(wantsOn: true, meeting: meeting, now: .now, allowed: await Reminders.requestPermission())
        guard result == .on else { return result }
        await schedule(meeting, calendar: calendar)
        guard await isScheduled(meeting) else { return .denied }
        ids.append(meeting.id.uuidString)
        UserDefaults.standard.set(AppLang.current, forKey: Prefs.checkInLanguageKey)
        return .on
    }

    /// Plant die Mitteilung in der Zeitzone der Stadt (der Kern kennt nur die des iPhones). Ohne Namen: Sie steht auf dem Sperrbildschirm.
    private static func schedule(_ meeting: Meeting, calendar: Calendar) async {
        guard CheckIn.date(for: meeting) > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = T("checkin.title")
        content.body = T("checkin.body")
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: CheckIn.components(for: meeting, calendar: calendar), repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: CheckIn.id(for: meeting), content: content, trigger: trigger))
    }

    /// Reine Regel (getestet): welche Treffen eine schon geplante Erinnerung haben, die neu geschrieben werden muss.
    static func toRewrite(_ meetings: [Meeting], scheduled: Set<String>, savedLanguage: String?, language: String, now: Date) -> [Meeting] {
        guard savedLanguage != language else { return [] }
        return meetings.filter { scheduled.contains(CheckIn.id(for: $0)) && CheckIn.shouldSchedule($0, now: now) }
    }

    /// Nach einem Sprachwechsel: Geplante Erinnerungen bekommen den Text der neuen Sprache (gleiche Kennung ersetzt die alte).
    @MainActor
    static func followLanguage(_ meetings: [Meeting], calendar: @escaping @MainActor (Meeting) -> Calendar) {
        let language = AppLang.current
        let saved = UserDefaults.standard.string(forKey: Prefs.checkInLanguageKey)
        guard saved != language else { return }
        UserDefaults.standard.set(language, forKey: Prefs.checkInLanguageKey)
        guard !meetings.isEmpty else { return }
        Task { @MainActor in
            let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
            let scheduled = Set(pending.map(\.identifier))
            for meeting in toRewrite(meetings, scheduled: scheduled, savedLanguage: saved, language: language, now: .now) {
                await schedule(meeting, calendar: calendar(meeting))
            }
        }
    }

    /// Fragt das iPhone, statt sich auf den gemerkten Schalter zu verlassen (Erlaubnis kann später entzogen werden).
    static func isScheduled(_ meeting: Meeting) async -> Bool {
        guard await Reminders.isAuthorized() else { return false }
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        return pending.contains { $0.identifier == CheckIn.id(for: meeting) }
    }

    /// Absagen, Blockieren, Löschen: geplante Erinnerungen dieser Treffen entfernen.
    static func forget(_ meetings: [Meeting]) {
        guard !meetings.isEmpty else { return }
        Reminders.cancel(meetings.map(CheckIn.id(for:)))
        let gone = Set(meetings.map(\.id.uuidString))
        ids.removeAll { gone.contains($0) }
    }

    /// Nachricht an die Vertrauensperson (über das Teilen-Menü, ohne Konto der Vertrauensperson). Plan, Stadtteil, Zeit,
    /// Vorname und Alter, die Rückmeldezeit. Den Standort fragt die App nie ab. Bei einer Beispielperson
    /// steht vorn, dass es kein echtes Treffen ist.
    static func shareText(meeting: Meeting, plan: DatePlan?, partner: Person?) -> String {
        let name = partner.map { "\($0.firstName) (\($0.age))" } ?? "–"
        let what = plan?.what ?? ""
        let calendar = plan?.calendar ?? .current
        let place = plan.map { "\($0.district), \(Cities.city($0.cityID).name)" } ?? ""
        let text = T("share.text", name, meeting.start.at(calendar).shortDayTime, what, place,
                     CheckIn.date(for: meeting).at(calendar).timeText)
        return partner?.isSample == true ? T("share.sample") + " " + text : text
    }

    /// Dieselbe Vertrauensperson erfährt, dass das Treffen nicht stattfindet. Verschickt wird nur über das Teilen-Menü.
    static func cancelText(meeting: Meeting, plan: DatePlan?, partner: Person?) -> String {
        let when = meeting.start.at(plan?.calendar ?? .current).shortDayTime
        let text = partner.map { T("share.cancelled", $0.firstName, when) } ?? T("share.cancelled.short", when)
        return partner?.isSample == true ? T("share.sample") + " " + text : text
    }
}

/// Beispiel-Ergebnis der Foto-KI, solange der Vermittlungs-Dienst nicht eingerichtet ist: in der Sprache der App.
enum DemoCheck {
    static var output: CheckOutput {
        CheckOutput(
            mode: "verify", usable: true,
            verification: .init(status: "confirmed", confidence: .high, compared: [
                .init(photo: 1, match: "same_person", reason: T("demo.reason.same")),
                .init(photo: 2, match: "not_compared", reason: T("demo.reason.small"))
            ], strongFilter: false, lightOk: true, retakeTip: ""),
            photoAdvice: [
                .init(photo: 1, kind: "ok", advice: T("demo.advice.ok"), because: T("demo.advice.ok.why")),
                .init(photo: 2, kind: "other", advice: T("demo.advice.small"), because: T("demo.advice.small.why"))
            ],
            note: ""
        )
    }

    static func data() -> Data? { try? JSONEncoder().encode(output) }
}
