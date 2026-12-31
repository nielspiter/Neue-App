import Foundation
import Observation

enum DatingError: Error, Equatable {
    case quotaReached
    case invalidSentence
    case alreadyApplied
    case ownPlan
    case planClosed
    case chatClosed
    case notFound
    case notAdult
    case planInPast
    /// Vorname oder Geburtsdatum fehlt noch.
    case profileIncomplete
    /// Steckbrief pausiert: erst fortsetzen.
    case paused
    /// Textfilter: Kontaktdaten oder Beleidigung.
    case textBlocked(TextGuard.Problem)
}

/// Was die Ansichten vom Partnersuche-Dienst brauchen. Heute erfüllt das `SampleDatingService` (Beispiel-Dienst auf dem
/// iPhone, SOLL.md Annahme A3); der echte Server (Hürde H2) bekommt eine zweite Umsetzung mit demselben Protokoll.
/// Die Ansichten nutzen `ActiveDatingService`, damit der Wechsel an genau einer Stelle passiert.
@MainActor
protocol DatingService: AnyObject {
    var meID: UUID { get }
    var me: MyProfile { get }
    var people: [Person] { get }
    var plans: [DatePlan] { get }
    var applications: [PlanApplication] { get }
    var meetings: [Meeting] { get }
    var blocked: Set<UUID> { get }
    var adviceUses: [Date] { get }
    var filter: PlanFilter { get }
    /// Pausiert: keine neuen Pläne und Anfragen, bis man fortsetzt.
    var paused: Bool { get }

    func setPaused(_ paused: Bool)
    func setFilter(_ filter: PlanFilter)
    func person(_ id: UUID) -> Person?
    func plan(_ id: UUID) -> DatePlan?

    @discardableResult
    func propose(what: String, start: Date, district: String, durationMinutes: Int, plus: Bool, now: Date) throws -> DatePlan
    func withdraw(planID: UUID)
    func removePastPlan(_ planID: UUID, now: Date)
    func apply(to planID: UUID, sentence: String, plus: Bool, now: Date) throws
    func withdrawApplication(_ applicationID: UUID)
    @discardableResult
    func accept(applicationID: UUID, now: Date) throws -> Meeting
    func decline(applicationID: UUID)
    /// „Nein, danke“ zurücknehmen, solange der Plan noch offen ist und in der Zukunft liegt.
    func undoDecline(applicationID: UUID, now: Date)
    func send(_ text: String, in meetingID: UUID, now: Date) throws
    func requestExtension(meetingID: UUID, now: Date) throws
    func cancel(meetingID: UUID, now: Date)
    func report(personID: UUID, reason: ReportReason, now: Date)
    func block(personID: UUID)
    func unblock(personID: UUID)
    func saveProfile(_ profile: MyProfile)
    func saveBasics(_ edited: MyProfile)
    func noteAdviceUse(_ date: Date)
    func record(_ output: CheckOutput, mode: AppRecipe.CheckMode, checked: [String], now: Date)
    func deleteAll(now: Date)
}

/// Heute aktiver Dienst (Wechsel zum Server später nur hier).
typealias ActiveDatingService = SampleDatingService

/// Ableitungen, die für jeden Dienst gleich sind.
extension DatingService {
    func isMine(_ plan: DatePlan) -> Bool { plan.ownerID == meID }

    /// Pläne anderer in der eigenen Stadt für die nächsten Tage, ohne Blockierte, nach Beginn sortiert: alle offenen und
    /// die, auf denen ich eine Zusage habe. `filtered` wendet den eigenen Filter an; eigene Zusagen bleiben immer sichtbar.
    func weekPlans(now: Date, cityID: String, filtered: Bool = true) -> [DatePlan] {
        plans.filter { p in
            guard p.ownerID != meID, p.start > now, p.cityID == cityID, !blocked.contains(p.ownerID) else { return false }
            if p.status == .agreed { return meeting(for: p.id)?.status == .agreed }
            guard p.status == .open else { return false }
            guard filtered, let owner = person(p.ownerID) else { return true }
            return filter.matches(p, owner: owner)
        }
        .sorted { $0.start < $1.start }
    }

    /// Meine eigenen Pläne in dieser Stadt, die noch kommen: Sie stehen in der Woche zwischen den anderen. Der Filter gilt für sie nicht.
    func ownWeekPlans(now: Date, cityID: String) -> [DatePlan] {
        myPlans.filter { $0.start > now && $0.cityID == cityID && state(of: $0, now: now) != .closed }
    }

    /// Wer zu einem eigenen Plan noch auf Antwort wartet, in der Reihenfolge der Anfragen.
    func waitingApplicants(for planID: UUID) -> [Person] {
        incoming(for: planID).filter { $0.status == .pending }.compactMap { person($0.applicantID) }
    }

    /// Offene Pläne, die nur wegen des Filters fehlen.
    func hiddenByFilter(now: Date, cityID: String) -> Int {
        weekPlans(now: now, cityID: cityID, filtered: false).count - weekPlans(now: now, cityID: cityID).count
    }

    func meeting(for planID: UUID) -> Meeting? { meetings.last { $0.planID == planID } }

    /// Kalender der eigenen Stadt: Woche, schnelle Zeiten und Auswahl beim Vorschlagen.
    var cityCalendar: Calendar { Cities.city(me.cityID).calendar }

    /// Ein Treffen gilt in der Zeitzone der Stadt seines Plans.
    func calendar(of meeting: Meeting) -> Calendar { plan(meeting.planID)?.calendar ?? cityCalendar }

    func local(_ meeting: Meeting) -> LocalDate { meeting.start.at(calendar(of: meeting)) }

    /// Schon zugesagtes Treffen, das in die Zeit dieses Plans fällt.
    func clash(with plan: DatePlan) -> Meeting? {
        meetings.first { other in
            guard other.status == .agreed, other.planID != plan.id, !blocked.contains(other.partnerID) else { return false }
            let length = self.plan(other.planID)?.durationMinutes ?? 120
            return Overlap.overlaps(plan.time, DateInterval(start: other.start, duration: TimeInterval(length * 60)))
        }
    }

    /// „Zu dieser Zeit steht schon ein Treffen: Flohmarkt mit Mara, Samstag, 11:00.“
    func clashNote(for plan: DatePlan, now: Date) -> String? {
        guard let other = clash(with: plan) else { return nil }
        return T("clash.note", self.plan(other.planID).map { PlanText.title($0.what) } ?? "", person(other.partnerID)?.firstName ?? "",
                 PlanText.when(other.start, now: now, calendar: calendar(of: other)))
    }

    func state(of plan: DatePlan) -> PlanState { state(of: plan, now: .now) }

    /// Stand eines Plans für die zwei Kreise. Nach dem Termin ist kein Platz mehr frei.
    func state(of plan: DatePlan, now: Date) -> PlanState {
        guard plan.start > now else { return .closed }
        let meeting = meeting(for: plan.id)
        guard isMine(plan) else { return .of(application: myApplication(for: plan.id), meeting: meeting) }
        if let meeting { return meeting.status == .agreed ? .agreed : .closed }
        if plan.status == .withdrawn { return .closed }
        return incoming(for: plan.id).contains { $0.status == .pending } ? .applied : .free
    }

    var myPlans: [DatePlan] {
        plans.filter { $0.ownerID == meID && $0.status != .withdrawn }.sorted { $0.start < $1.start }
    }

    /// Eigene Pläne zum Anzeigen: kommende zuerst, vergangene darunter (der letzte zuerst).
    func myPlans(now: Date) -> [DatePlan] {
        let all: [DatePlan] = myPlans
        return all.filter { $0.start > now } + all.filter { $0.start <= now }.reversed()
    }

    /// Zahl am Reiter „Anfragen“: Anfragen an mich, die noch beantwortet werden können.
    func waitingApplicationCount(now: Date) -> Int {
        myPlans.filter { $0.status == .open && $0.start > now }.reduce(0) { sum, plan in
            sum + incoming(for: plan.id).filter { $0.status == .pending }.count
        }
    }

    func openPlanCount(now: Date) -> Int {
        plans.filter { $0.ownerID == meID && $0.status == .open && $0.start > now }.count
    }

    func incoming(for planID: UUID) -> [PlanApplication] {
        applications.filter { $0.planID == planID && $0.status != .withdrawn && !blocked.contains($0.applicantID) }.sorted { $0.sentAt < $1.sentAt }
    }

    func myApplication(for planID: UUID) -> PlanApplication? {
        applications.first { $0.planID == planID && $0.applicantID == meID }
    }

    var mySentDates: [Date] {
        applications.filter { $0.applicantID == meID }.map(\.sentAt)
    }

    func applicationsLeft(plus: Bool, now: Date) -> Int {
        Quota.applicationsLeft(sent: mySentDates, now: now, plus: plus)
    }

    func plansLeft(plus: Bool, now: Date) -> Int {
        Quota.plansLeft(openPlans: openPlanCount(now: now), plus: plus)
    }

    /// Eigene Anfragen für die Seite „Anfragen“, neueste zuerst. Zugesagtes steht unter „Treffen“.
    func sentRequests() -> [PlanApplication] {
        applications.filter { a in
            a.applicantID == meID && a.status != .accepted
                && (plan(a.planID).map { !blocked.contains($0.ownerID) } ?? false)
        }
        .sorted { $0.sentAt > $1.sentAt }
    }

    /// Mein erstes Profilfoto: füllt meinen Kreis, sobald es da ist.
    var myPhoto: String? { me.photoFiles.first }

    var myPendingApplications: [PlanApplication] { myPendingApplications(now: .now) }

    /// Eigene Anfragen, die noch auf Antwort warten. Nach dem Termin wartet nichts mehr; dann steht
    /// die Anfrage nur noch unter „Anfragen“ als „vorbei“.
    func myPendingApplications(now: Date) -> [PlanApplication] {
        applications.filter { a in
            a.applicantID == meID && a.status == .pending
                && (plan(a.planID).map { $0.start > now && !blocked.contains($0.ownerID) } ?? false)
        }
    }

    /// Treffen ohne Blockierte, nächstes zuerst; vergangene, deren Gespräch zu ist, ans Ende.
    func visibleMeetings(now: Date) -> [Meeting] {
        let list = meetings.filter { !blocked.contains($0.partnerID) }
        let upcoming = list.filter { ChatRule.isOpen($0, now: now) }.sorted { $0.start < $1.start }
        let rest = list.filter { !ChatRule.isOpen($0, now: now) }.sorted { $0.start > $1.start }
        return upcoming + rest
    }
}

/// Beispiel-Dienst auf dem iPhone: erfundene Personen und Pläne aus Wien und Berlin, damit alle Abläufe ohne Server
/// ausprobierbar sind. Gespeichert als JSON in „Application Support“ (nur dieses iPhone). Nichts geht hinaus.
/// Eigenes beginnt immer leer: Anfragen, Zusagen und Antworten von Beispielpersonen entstehen nur, wenn man
/// ausdrücklich auf „Beispiel … ansehen“ tippt.
@MainActor
@Observable
final class SampleDatingService: DatingService {
    struct Snapshot: Codable, Equatable {
        /// 2 = ohne vorbelegte eigene Einträge.
        static let currentVersion = 2

        var version = Snapshot.currentVersion
        var me = MyProfile()
        var people: [Person] = []
        var plans: [DatePlan] = []
        var applications: [PlanApplication] = []
        var meetings: [Meeting] = []
        var blocked: [UUID] = []
        var reports: [SafetyReport] = []
        var adviceUses: [Date] = []
        var filter = PlanFilter()
        var paused = false

        init() {}

        /// Ältere Fassungen kennen manche Felder nicht: Fehlendes bekommt den Anfangswert, statt alles zu verwerfen.
        /// Die Personen kommen immer aus dem Beispiel-Dienst der laufenden Fassung.
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
            me = try c.decode(MyProfile.self, forKey: .me)
            plans = try c.decodeIfPresent([DatePlan].self, forKey: .plans) ?? []
            applications = try c.decodeIfPresent([PlanApplication].self, forKey: .applications) ?? []
            meetings = try c.decodeIfPresent([Meeting].self, forKey: .meetings) ?? []
            blocked = try c.decodeIfPresent([UUID].self, forKey: .blocked) ?? []
            reports = try c.decodeIfPresent([SafetyReport].self, forKey: .reports) ?? []
            adviceUses = try c.decodeIfPresent([Date].self, forKey: .adviceUses) ?? []
            filter = (try? c.decodeIfPresent(PlanFilter.self, forKey: .filter)) ?? PlanFilter()
            paused = try c.decodeIfPresent(Bool.self, forKey: .paused) ?? false
        }
    }

    nonisolated static let myID = UUID(uuidString: "00000000-0000-4000-8000-0000000000AA")!
    let meID: UUID = SampleDatingService.myID
    fileprivate(set) var snapshot: Snapshot
    private let storeURL: URL?

    var me: MyProfile { snapshot.me }
    var people: [Person] { snapshot.people }
    var plans: [DatePlan] { snapshot.plans }
    var applications: [PlanApplication] { snapshot.applications }
    var meetings: [Meeting] { snapshot.meetings }
    var blocked: Set<UUID> { Set(snapshot.blocked) }
    var adviceUses: [Date] { snapshot.adviceUses }
    var reports: [SafetyReport] { snapshot.reports }
    var filter: PlanFilter { snapshot.filter }
    var paused: Bool { snapshot.paused }
    /// `true`, wenn die gespeicherten Daten nicht lesbar waren und beiseitegelegt wurden (Hinweis im Profil).
    private(set) var recoveredFromDamage = false
    /// Das letzte Speichern ist gescheitert, etwa weil das iPhone voll ist (`SaveNotice`).
    private(set) var saveFailed = false
    /// Die Datei ist da, lässt sich aber nicht lesen (iPhone nach dem Einschalten noch gesperrt) oder nicht beiseitelegen.
    /// Dann wird nichts darüber geschrieben, bis `refresh` sie lesen konnte.
    @ObservationIgnored private var isLocked = false

    /// - Parameter storeURL: `nil` = nur im Speicher (Tests).
    init(storeURL: URL?, now: Date = .now) {
        let me = SampleDatingService.myID
        var initial = Snapshot()
        let stored = Self.read(storeURL)
        if case .saved(let saved) = stored { initial = saved }
        SampleContent.prepare(&initial, meID: me, now: now)
        self.storeURL = storeURL
        self.snapshot = initial
        self.recoveredFromDamage = stored.isDamaged
        self.isLocked = stored.isLocked
        if !isLocked { save() }
    }

    private enum Stored {
        case none, damaged, locked
        case saved(Snapshot)

        var isDamaged: Bool { if case .damaged = self { return true } else { return false } }
        var isLocked: Bool { if case .locked = self { return true } else { return false } }
    }

    private static func read(_ url: URL?) -> Stored {
        guard let url, FileManager.default.fileExists(atPath: url.path) else { return .none }
        guard let data = try? Data(contentsOf: url) else { return .locked }
        if let saved = try? JSONDecoder().decode(Snapshot.self, from: data) { return .saved(saved) }
        // Nie still überschreiben: die unlesbare Datei bleibt daneben liegen, bis alles gelöscht wird.
        let backup = backupURL(for: url)
        try? FileManager.default.removeItem(at: backup)
        do { try FileManager.default.moveItem(at: url, to: backup) } catch { return .locked }
        LocalOnly.exclude(backup)
        return .damaged
    }

    /// Beim Öffnen der App: War die Datei beim Start gesperrt, jetzt lesen.
    private func loadIfLocked() {
        guard isLocked else { return }
        let stored = Self.read(storeURL)
        guard !stored.isLocked else { return }
        isLocked = false
        if case .saved(let saved) = stored { snapshot = saved }
        if stored.isDamaged { recoveredFromDamage = true }
        save()
    }

    static func backupURL(for url: URL) -> URL { url.deletingPathExtension().appendingPathExtension("unlesbar.json") }

    /// Bei der Rückkehr in die App und nach einem Sprachwechsel: Sind die Beispiel-Pläne einer Stadt vorbei, kommt eine neue
    /// Woche dazu; die Texte der Beispiel-Personen stehen in der gewählten Sprache.
    func refresh(now: Date) {
        loadIfLocked()
        var copy = snapshot
        SampleContent.prepare(&copy, meID: meID, now: now)
        guard copy != snapshot else { return }
        snapshot = copy
        save()
    }

    static func live() -> SampleDatingService {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        return SampleDatingService(storeURL: dir.appendingPathComponent("verabredet-sample.json"))
    }

    fileprivate func save() {
        guard let storeURL else { return }
        guard !isLocked else {
            if !saveFailed { saveFailed = true }
            return
        }
        var failed = false
        do {
            try JSONEncoder().encode(snapshot).write(to: storeURL, options: .atomic)
            // Nach jedem Schreiben neu: Die Datei wird dabei ersetzt.
            LocalOnly.exclude(storeURL)
        } catch {
            failed = true
        }
        if saveFailed != failed { saveFailed = failed }
    }

    func saveAgain() { save() }

    func person(_ id: UUID) -> Person? { snapshot.people.first { $0.id == id } }
    func plan(_ id: UUID) -> DatePlan? { snapshot.plans.first { $0.id == id } }

    func setPaused(_ paused: Bool) {
        snapshot.paused = paused
        save()
    }

    func setFilter(_ filter: PlanFilter) {
        snapshot.filter = filter
        save()
    }

    /// Vorname, Volljährigkeit und was man sucht sind Pflicht, bevor etwas ausgehängt oder geschickt wird.
    private func requireReady(now: Date) throws {
        guard !snapshot.paused else { throw DatingError.paused }
        try requireAdult(now: now)
        guard snapshot.me.canMeet(now: now) else { throw DatingError.profileIncomplete }
    }

    /// Genaues Geburtsdatum und 18 am heutigen Tag, auch für Zusage und Gespräch.
    private func requireAdult(now: Date) throws {
        if let birth = snapshot.me.birthDate, !AgeRule.isAdult(birthDate: birth, now: now) { throw DatingError.notAdult }
        guard snapshot.me.isReady(now: now) else { throw DatingError.profileIncomplete }
    }

    @discardableResult
    func propose(what: String, start: Date, district: String, durationMinutes: Int = 120, plus: Bool, now: Date) throws -> DatePlan {
        let title = what.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { throw DatingError.invalidSentence }
        guard start > now else { throw DatingError.planInPast }
        if let problem = TextGuard.problem(in: title) { throw DatingError.textBlocked(problem) }
        try requireReady(now: now)
        guard plansLeft(plus: plus, now: now) > 0 else { throw DatingError.quotaReached }
        let plan = DatePlan(id: UUID(), ownerID: meID, what: String(title.prefix(90)), start: start, cityID: snapshot.me.cityID,
                            district: district, durationMinutes: durationMinutes, createdAt: now, status: .open)
        snapshot.plans.append(plan)
        save()
        return plan
    }

    func withdraw(planID: UUID) {
        guard let i = snapshot.plans.firstIndex(where: { $0.id == planID && $0.ownerID == meID }) else { return }
        snapshot.plans[i].status = .withdrawn
        for j in snapshot.applications.indices where snapshot.applications[j].planID == planID && snapshot.applications[j].status == .pending {
            snapshot.applications[j].status = .declined
        }
        save()
    }

    /// Vergangenen eigenen Plan aus der Liste nehmen. Gab es dazu ein Treffen, bleibt der Plan für dessen Anzeige gespeichert.
    func removePastPlan(_ planID: UUID, now: Date) {
        guard let plan = plan(planID), plan.ownerID == meID, plan.start <= now else { return }
        if snapshot.meetings.contains(where: { $0.planID == planID }) {
            withdraw(planID: planID)
        } else {
            snapshot.plans.removeAll { $0.id == planID }
            snapshot.applications.removeAll { $0.planID == planID }
            save()
        }
    }

    /// Eigene Anfrage zurückziehen, solange sie offen ist. Sie zählt weiter für die Woche (sonst wäre die Grenze wirkungslos).
    func withdrawApplication(_ applicationID: UUID) {
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID && $0.applicantID == meID }),
              snapshot.applications[i].status == .pending else { return }
        snapshot.applications[i].status = .withdrawn
        save()
    }

    func apply(to planID: UUID, sentence: String, plus: Bool, now: Date) throws {
        guard let plan = plan(planID) else { throw DatingError.notFound }
        guard plan.ownerID != meID else { throw DatingError.ownPlan }
        guard plan.status == .open, plan.start > now else { throw DatingError.planClosed }
        guard myApplication(for: planID) == nil else { throw DatingError.alreadyApplied }
        guard ApplicationText.isValid(sentence) else { throw DatingError.invalidSentence }
        if let problem = TextGuard.problem(in: sentence) { throw DatingError.textBlocked(problem) }
        try requireReady(now: now)
        guard applicationsLeft(plus: plus, now: now) > 0 else { throw DatingError.quotaReached }
        snapshot.applications.append(PlanApplication(id: UUID(), planID: planID, applicantID: meID,
                                                     sentence: ApplicationText.clean(sentence), sentAt: now, status: .pending))
        save()
    }

    @discardableResult
    func accept(applicationID: UUID, now: Date) throws -> Meeting {
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID }),
              let p = snapshot.plans.firstIndex(where: { $0.id == snapshot.applications[i].planID }) else { throw DatingError.notFound }
        guard snapshot.plans[p].ownerID == meID, snapshot.applications[i].status == .pending else { throw DatingError.notFound }
        guard snapshot.plans[p].status == .open, snapshot.plans[p].start > now else { throw DatingError.planClosed }
        try requireAdult(now: now)
        snapshot.applications[i].status = .accepted
        // Ein Plan, ein Treffen: alle anderen offenen Anfragen sind damit abgelehnt.
        for j in snapshot.applications.indices where j != i && snapshot.applications[j].planID == snapshot.plans[p].id
            && snapshot.applications[j].status == .pending {
            snapshot.applications[j].status = .declined
        }
        snapshot.plans[p].status = .agreed
        let meeting = Meeting(id: UUID(), planID: snapshot.plans[p].id, partnerID: snapshot.applications[i].applicantID,
                              start: snapshot.plans[p].start, status: .agreed, cancelledAt: nil,
                              extensionByMe: false, extensionByPartner: false, messages: [])
        snapshot.meetings.append(meeting)
        save()
        return meeting
    }

    func decline(applicationID: UUID) {
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID }),
              snapshot.applications[i].status == .pending else { return }
        snapshot.applications[i].status = .declined
        save()
    }

    func undoDecline(applicationID: UUID, now: Date) {
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID }),
              snapshot.applications[i].status == .declined,
              let plan = plan(snapshot.applications[i].planID),
              plan.ownerID == meID, plan.status == .open, plan.start > now else { return }
        snapshot.applications[i].status = .pending
        save()
    }

    func send(_ text: String, in meetingID: UUID, now: Date) throws {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }) else { throw DatingError.notFound }
        guard ChatRule.isOpen(snapshot.meetings[i], now: now) else { throw DatingError.chatClosed }
        try requireAdult(now: now)
        if let problem = TextGuard.problem(in: clean, allowsContact: true) { throw DatingError.textBlocked(problem) }
        snapshot.meetings[i].messages.append(ChatMessage(id: UUID(), fromMe: true, text: String(clean.prefix(1_000)), sentAt: now))
        save()
    }

    /// Beispielpersonen stimmen einer Verlängerung immer zu; das steht am Knopf. Mit dem Server entscheidet die Person selbst.
    func requestExtension(meetingID: UUID, now: Date) throws {
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }) else { throw DatingError.notFound }
        guard ChatRule.isOpen(snapshot.meetings[i], now: now) else { throw DatingError.chatClosed }
        snapshot.meetings[i].extensionByMe = true
        if person(snapshot.meetings[i].partnerID)?.isSample == true { snapshot.meetings[i].extensionByPartner = true }
        save()
    }

    func cancel(meetingID: UUID, now: Date) {
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }) else { return }
        close(meetingAt: i, now: now)
        save()
    }

    private func close(meetingAt i: Int, now: Date) {
        guard snapshot.meetings[i].status == .agreed else { return }
        snapshot.meetings[i].status = .cancelled
        snapshot.meetings[i].cancelledAt = now
        // Ein eigener Plan ohne Treffen ist erledigt, sonst stünde unter „Anfragen“ weiter „Treffen steht“.
        if let p = snapshot.plans.firstIndex(where: { $0.id == snapshot.meetings[i].planID && $0.ownerID == meID }) {
            snapshot.plans[p].status = .withdrawn
        }
    }

    /// Melden blendet die Person sofort aus (wie Blockieren); die Meldung bleibt im Beispiel-Dienst nur auf dem iPhone.
    func report(personID: UUID, reason: ReportReason, now: Date) {
        snapshot.reports.append(SafetyReport(personID: personID, reason: reason, at: now))
        block(personID: personID)
    }

    func block(personID: UUID) {
        guard personID != meID, !snapshot.blocked.contains(personID) else { save(); return }
        snapshot.blocked.append(personID)
        // Offene Treffen mit dieser Person enden.
        for i in snapshot.meetings.indices where snapshot.meetings[i].partnerID == personID { close(meetingAt: i, now: .now) }
        save()
    }

    func unblock(personID: UUID) {
        snapshot.blocked.removeAll { $0 == personID }
        save()
    }

    /// Vorname, Beruf und Sätze mit Kontaktdaten, Adresse oder Beleidigungen werden nie gesichert: Es bleibt der letzte passende Stand.
    func saveProfile(_ profile: MyProfile) {
        let old = snapshot.me.sentences
        var new = profile
        for i in new.sentences.indices where TextGuard.problem(in: new.sentences[i]) != nil {
            new.sentences[i] = old.indices.contains(i) && TextGuard.problem(in: old[i]) == nil ? old[i] : ""
        }
        if TextGuard.problem(in: new.firstName) != nil { new.firstName = snapshot.me.firstName }
        if TextGuard.problem(in: new.job) != nil { new.job = snapshot.me.job }
        // Nur ein neues Datum anfassen: Sonst könnte es auf Reisen Tag um Tag wandern.
        if new.birthDate != snapshot.me.birthDate { new.birthDate = new.birthDate.map { AgeRule.fixedDay($0) } }
        snapshot.me = new
        save()
    }

    /// Von der Seite „Bearbeiten“: alle Angaben, aber nie Fotos, Echtheit oder Foto-Rat.
    func saveBasics(_ edited: MyProfile) { saveProfile(snapshot.me.withBasics(of: edited)) }

    func noteAdviceUse(_ date: Date) {
        snapshot.adviceUses.append(date)
        save()
    }

    /// Echtes Ergebnis der Foto-KI merken. Unbrauchbare Fotos kosten keinen Foto-Rat, und ein unbrauchbares Selfie sagt nichts
    /// über die Person: Dann bleibt eine frühere Prüfung, wie sie war.
    func record(_ output: CheckOutput, mode: AppRecipe.CheckMode, checked: [String], now: Date) {
        guard snapshot.me.isReady(now: now) else { return }
        switch mode {
        case .verify:
            guard output.canCompare || snapshot.me.verification == nil else { return }
            snapshot.me.verification = Verification.make(from: output, isDemo: false, checked: checked,
                                                         allPhotos: snapshot.me.photoFiles, now: now)
        case .advice:
            guard output.usable, !output.photoAdvice.isEmpty else { return }
            snapshot.adviceUses.append(now)
            snapshot.me.advice = output.photoAdvice.compactMap { item in
                guard checked.indices.contains(item.photo - 1) else { return nil }
                return StoredAdvice(photoFile: checked[item.photo - 1], kind: item.kind, advice: item.advice, because: item.because)
            }
        }
        save()
    }

    /// Alles Eigene löschen; übrig bleibt nur die Beispiel-Woche (eigene Fotos löscht `PhotoStore`).
    func deleteAll(now: Date) {
        var fresh = Snapshot()
        SampleContent.prepare(&fresh, meID: meID, now: now)
        snapshot = fresh
        recoveredFromDamage = false
        isLocked = false
        if let storeURL { try? FileManager.default.removeItem(at: Self.backupURL(for: storeURL)) }
        save()
    }

    func dismissDamageNotice() { recoveredFromDamage = false }

    /// Stadt und „Wen möchten Sie treffen?“ aus dem Fragebogen übernehmen.
    func applyOnboarding(cityID: String?, seeking: String? = nil) {
        if let cityID, Cities.all.contains(where: { $0.id == cityID }) { snapshot.me.cityID = cityID }
        // Frühere Fassungen speicherten vor der Antwort schon „ernst gemeint“. Im leeren Steckbrief gilt das nicht als gewählt.
        // „offen“ war nie vorgegeben, und selbst Gewähltes bleibt (`intentChosen`, dann ist der Steckbrief nicht mehr leer).
        if snapshot.me.isUntouched && snapshot.me.intent == .serious { snapshot.me.intent = nil }
        if let seeking, let value = Seeking(rawValue: seeking) { snapshot.filter.seeking = value }
        save()
    }
}

// MARK: Beispiele auf ausdrücklichen Tipp (entfällt mit dem Server)

extension SampleDatingService {
    /// Zwei Beispiel-Anfragen zu einem eigenen offenen Plan (nur einmal je Plan). `false`: Es ist keine passende
    /// Beispiel-Person übrig, weil alle blockiert sind.
    @discardableResult
    func addSampleApplications(planID: UUID, now: Date) -> Bool {
        guard let plan = plan(planID), plan.ownerID == meID, plan.status == .open, plan.start > now,
              !snapshot.applications.contains(where: { $0.planID == planID }) else { return true }
        let applicants = SampleContent.applicants(cityID: plan.cityID, seeking: filter.seeking, blocked: blocked)
        guard !applicants.isEmpty else { return false }
        for (person, sentence) in applicants {
            snapshot.applications.append(PlanApplication(id: UUID(), planID: planID, applicantID: person, sentence: sentence,
                                                         sentAt: now, status: .pending))
        }
        save()
        return true
    }

    /// Beispiel-Zusage zu einer eigenen offenen Anfrage.
    @discardableResult
    func addSampleAcceptance(applicationID: UUID, now: Date) throws -> Meeting {
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID && $0.applicantID == meID }),
              snapshot.applications[i].status == .pending,
              let p = snapshot.plans.firstIndex(where: { $0.id == snapshot.applications[i].planID }),
              person(snapshot.plans[p].ownerID)?.isSample == true else { throw DatingError.notFound }
        guard snapshot.plans[p].status == .open, snapshot.plans[p].start > now else { throw DatingError.planClosed }
        try requireAdult(now: now)
        snapshot.applications[i].status = .accepted
        snapshot.plans[p].status = .agreed
        let meeting = Meeting(id: UUID(), planID: snapshot.plans[p].id, partnerID: snapshot.plans[p].ownerID,
                              start: snapshot.plans[p].start, status: .agreed, cancelledAt: nil,
                              extensionByMe: false, extensionByPartner: false, messages: [])
        snapshot.meetings.append(meeting)
        save()
        return meeting
    }

    /// Eine Beispiel-Antwort im Gespräch (höchstens eine je Treffen).
    func addSampleReply(meetingID: UUID, now: Date) {
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }), ChatRule.isOpen(snapshot.meetings[i], now: now),
              person(snapshot.meetings[i].partnerID)?.isSample == true,
              !snapshot.meetings[i].messages.contains(where: { !$0.fromMe }) else { return }
        snapshot.meetings[i].messages.append(ChatMessage(id: UUID(), fromMe: false, text: T("sample.reply"), sentAt: now))
        save()
    }

    #if DEBUG
    /// Nur für Bildschirmfotos (`-seedDemo YES`): Steckbrief, eigener Plan mit Anfragen, Treffen mit Gespräch.
    /// Ersetzt immer alles, was vorher da war.
    func seedForScreenshots(now: Date, withMeeting: Bool = true, withApplication: Bool = false) {
        deleteAll(now: now)
        SampleContent.seedScreenshots(into: &snapshot, meID: meID, now: now, withMeeting: withMeeting, withApplication: withApplication)
        save()
    }
    #endif
}
