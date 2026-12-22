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
    /// Pausiert: keine neuen Pläne und Bewerbungen, bis man fortsetzt.
    var paused: Bool { get }

    func setPaused(_ paused: Bool)
    func setFilter(_ filter: PlanFilter)
    func person(_ id: UUID) -> Person?
    func plan(_ id: UUID) -> DatePlan?

    @discardableResult
    func propose(what: String, start: Date, district: String, durationMinutes: Int, plus: Bool, now: Date) throws -> DatePlan
    func withdraw(planID: UUID)
    func apply(to planID: UUID, sentence: String, plus: Bool, now: Date) throws
    func withdrawApplication(_ applicationID: UUID)
    @discardableResult
    func accept(applicationID: UUID, now: Date) throws -> Meeting
    func decline(applicationID: UUID)
    func send(_ text: String, in meetingID: UUID, now: Date) throws
    func requestExtension(meetingID: UUID, now: Date) throws
    func cancel(meetingID: UUID, now: Date)
    func report(personID: UUID, reason: ReportReason, now: Date)
    func block(personID: UUID)
    func unblock(personID: UUID)
    func saveProfile(_ profile: MyProfile)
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

    func meeting(for planID: UUID) -> Meeting? { meetings.last { $0.planID == planID } }

    /// Stand eines Plans für die zwei Kreise.
    func state(of plan: DatePlan) -> PlanState {
        let meeting = meeting(for: plan.id)
        guard isMine(plan) else { return .of(application: myApplication(for: plan.id), meeting: meeting) }
        if let meeting { return meeting.status == .agreed ? .agreed : .closed }
        if plan.status == .withdrawn { return .closed }
        return incoming(for: plan.id).contains { $0.status == .pending } ? .applied : .free
    }

    var myPlans: [DatePlan] {
        plans.filter { $0.ownerID == meID && $0.status != .withdrawn }.sorted { $0.start < $1.start }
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

    /// Eigene Bewerbungen, die noch auf Antwort warten (für „Treffen“ unten).
    var myPendingApplications: [PlanApplication] {
        applications.filter { a in
            a.applicantID == meID && a.status == .pending && (plan(a.planID).map { !blocked.contains($0.ownerID) } ?? false)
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
/// Eigenes beginnt immer leer: Bewerbungen, Zusagen und Antworten von Beispielpersonen entstehen nur, wenn man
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

    /// - Parameter storeURL: `nil` = nur im Speicher (Tests).
    init(storeURL: URL?, now: Date = .now) {
        let me = SampleDatingService.myID
        var initial = Snapshot()
        var damaged = false
        if let storeURL, FileManager.default.fileExists(atPath: storeURL.path) {
            if let data = try? Data(contentsOf: storeURL), let saved = try? JSONDecoder().decode(Snapshot.self, from: data) {
                initial = saved
            } else {
                // Nie still überschreiben: die unlesbare Datei bleibt daneben liegen, bis alles gelöscht wird.
                damaged = true
                let backup = Self.backupURL(for: storeURL)
                try? FileManager.default.removeItem(at: backup)
                try? FileManager.default.moveItem(at: storeURL, to: backup)
            }
        }
        SampleContent.prepare(&initial, meID: me, now: now)
        self.storeURL = storeURL
        self.snapshot = initial
        self.recoveredFromDamage = damaged
        save()
    }

    static func backupURL(for url: URL) -> URL { url.deletingPathExtension().appendingPathExtension("unlesbar.json") }

    /// Bei der Rückkehr in die App: Sind die Beispiel-Pläne einer Stadt vorbei, kommt eine neue Woche dazu.
    func refresh(now: Date) {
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
        guard let storeURL, let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: storeURL, options: .atomic)
    }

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

    /// Vorname und Volljährigkeit sind Pflicht, bevor etwas ausgehängt oder geschickt wird.
    private func requireReady(now: Date) throws {
        guard !snapshot.paused else { throw DatingError.paused }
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

    /// Eigene Bewerbung zurückziehen, solange sie offen ist. Sie zählt weiter für die Woche (sonst wäre die Grenze wirkungslos).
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
        snapshot.applications[i].status = .accepted
        // Ein Plan, ein Treffen: alle anderen offenen Bewerbungen sind damit abgelehnt.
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

    func send(_ text: String, in meetingID: UUID, now: Date) throws {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }) else { throw DatingError.notFound }
        guard ChatRule.isOpen(snapshot.meetings[i], now: now) else { throw DatingError.chatClosed }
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
        // Ein eigener Plan ohne Treffen ist erledigt, sonst stünde unter „Meine Pläne“ weiter „Treffen steht“.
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

    func saveProfile(_ profile: MyProfile) {
        snapshot.me = profile
        save()
    }

    func noteAdviceUse(_ date: Date) {
        snapshot.adviceUses.append(date)
        save()
    }

    /// Echtes Ergebnis der Foto-KI merken. Unbrauchbare Fotos kosten keinen Foto-Rat.
    func record(_ output: CheckOutput, mode: AppRecipe.CheckMode, checked: [String], now: Date) {
        switch mode {
        case .verify:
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
        if let storeURL { try? FileManager.default.removeItem(at: Self.backupURL(for: storeURL)) }
        save()
    }

    func dismissDamageNotice() { recoveredFromDamage = false }

    /// Stadt, Absicht und „Wen möchten Sie treffen?“ aus dem Fragebogen übernehmen.
    func applyOnboarding(cityID: String?, intent: String?, seeking: String? = nil) {
        if let cityID, Cities.all.contains(where: { $0.id == cityID }) { snapshot.me.cityID = cityID }
        if let intent, let value = Intent(rawValue: intent) { snapshot.me.intent = value }
        if let seeking, let value = Seeking(rawValue: seeking) { snapshot.filter.seeking = value }
        save()
    }
}

// MARK: Beispiele auf ausdrücklichen Tipp (entfällt mit dem Server)

extension SampleDatingService {
    /// Zwei Beispiel-Bewerbungen auf einen eigenen offenen Plan (nur einmal je Plan).
    func addSampleApplications(planID: UUID, now: Date) {
        guard let plan = plan(planID), plan.ownerID == meID, plan.status == .open, plan.start > now,
              !snapshot.applications.contains(where: { $0.planID == planID }) else { return }
        for (person, sentence) in SampleContent.applicants(cityID: plan.cityID, seeking: filter.seeking) where !blocked.contains(person) {
            snapshot.applications.append(PlanApplication(id: UUID(), planID: planID, applicantID: person, sentence: sentence,
                                                         sentAt: now, status: .pending))
        }
        save()
    }

    /// Beispiel-Zusage zu einer eigenen offenen Bewerbung.
    @discardableResult
    func addSampleAcceptance(applicationID: UUID, now: Date) throws -> Meeting {
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID && $0.applicantID == meID }),
              snapshot.applications[i].status == .pending,
              let p = snapshot.plans.firstIndex(where: { $0.id == snapshot.applications[i].planID }),
              person(snapshot.plans[p].ownerID)?.isSample == true else { throw DatingError.notFound }
        guard snapshot.plans[p].status == .open, snapshot.plans[p].start > now else { throw DatingError.planClosed }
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
    /// Nur für Bildschirmfotos (`-seedDemo YES`): Steckbrief, eigener Plan mit Bewerbungen, Treffen mit Gespräch.
    func seedForScreenshots(now: Date) {
        deleteAll(now: now)
        SampleContent.seedScreenshots(into: &snapshot, meID: meID, now: now)
        save()
    }
    #endif
}
