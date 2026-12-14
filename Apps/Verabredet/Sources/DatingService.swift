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

    func person(_ id: UUID) -> Person?
    func plan(_ id: UUID) -> DatePlan?

    @discardableResult
    func propose(what: String, start: Date, district: String, plus: Bool, now: Date) throws -> DatePlan
    func withdraw(planID: UUID)
    func apply(to planID: UUID, sentence: String, plus: Bool, now: Date) throws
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
    func deleteAll(now: Date)
}

/// Heute aktiver Dienst (Wechsel zum Server später nur hier).
typealias ActiveDatingService = SampleDatingService

/// Ableitungen, die für jeden Dienst gleich sind.
extension DatingService {
    func isMine(_ plan: DatePlan) -> Bool { plan.ownerID == meID }

    /// Pläne anderer in der eigenen Stadt, noch offen und in der Zukunft, ohne Blockierte. Nach Beginn sortiert.
    func weekPlans(now: Date, cityID: String) -> [DatePlan] {
        plans.filter { p in
            p.ownerID != meID && p.status == .open && p.start > now && p.cityID == cityID && !blocked.contains(p.ownerID)
        }
        .sorted { $0.start < $1.start }
    }

    var myPlans: [DatePlan] {
        plans.filter { $0.ownerID == meID && $0.status != .withdrawn }.sorted { $0.start < $1.start }
    }

    func openPlanCount(now: Date) -> Int {
        plans.filter { $0.ownerID == meID && $0.status == .open && $0.start > now }.count
    }

    func incoming(for planID: UUID) -> [PlanApplication] {
        applications.filter { $0.planID == planID && !blocked.contains($0.applicantID) }.sorted { $0.sentAt < $1.sentAt }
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

/// Beispiel-Dienst auf dem iPhone: echte Beispielinhalte aus Wien und Berlin, damit alle Abläufe ohne Server testbar sind.
/// Gespeichert als JSON in „Application Support“ (nur dieses iPhone). Nichts geht hinaus.
@MainActor
@Observable
final class SampleDatingService: DatingService {
    struct Snapshot: Codable, Equatable {
        var me = MyProfile()
        var people: [Person] = []
        var plans: [DatePlan] = []
        var applications: [PlanApplication] = []
        var meetings: [Meeting] = []
        var blocked: [UUID] = []
        var reports: [SafetyReport] = []
        var adviceUses: [Date] = []
    }

    nonisolated static let myID = UUID(uuidString: "00000000-0000-4000-8000-0000000000AA")!
    let meID: UUID = SampleDatingService.myID
    private(set) var snapshot: Snapshot
    private let storeURL: URL?

    var me: MyProfile { snapshot.me }
    var people: [Person] { snapshot.people }
    var plans: [DatePlan] { snapshot.plans }
    var applications: [PlanApplication] { snapshot.applications }
    var meetings: [Meeting] { snapshot.meetings }
    var blocked: Set<UUID> { Set(snapshot.blocked) }
    var adviceUses: [Date] { snapshot.adviceUses }
    var reports: [SafetyReport] { snapshot.reports }

    /// - Parameter storeURL: `nil` = nur im Speicher (Tests).
    init(storeURL: URL?, now: Date = .now) {
        let me = SampleDatingService.myID
        var initial: Snapshot
        if let storeURL, let data = try? Data(contentsOf: storeURL),
           let saved = try? JSONDecoder().decode(Snapshot.self, from: data) {
            initial = saved
        } else {
            initial = Snapshot()
            SampleContent.seed(into: &initial, meID: me, now: now)
        }
        // Sind alle Beispiel-Pläne vorbei, kommt eine neue Woche dazu (der Beispiel-Dienst soll nie leer sein).
        if !initial.plans.contains(where: { $0.ownerID != me && $0.start > now && $0.status == .open }) {
            SampleContent.addWeek(into: &initial, meID: me, now: now)
        }
        self.storeURL = storeURL
        self.snapshot = initial
        save()
    }

    static func live() -> SampleDatingService {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        return SampleDatingService(storeURL: dir.appendingPathComponent("verabredet-sample.json"))
    }

    private func save() {
        guard let storeURL, let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: storeURL, options: .atomic)
    }

    func person(_ id: UUID) -> Person? { snapshot.people.first { $0.id == id } }
    func plan(_ id: UUID) -> DatePlan? { snapshot.plans.first { $0.id == id } }

    @discardableResult
    func propose(what: String, start: Date, district: String, plus: Bool, now: Date) throws -> DatePlan {
        let title = what.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { throw DatingError.invalidSentence }
        guard start > now else { throw DatingError.planInPast }
        guard plansLeft(plus: plus, now: now) > 0 else { throw DatingError.quotaReached }
        let plan = DatePlan(id: UUID(), ownerID: meID, what: String(title.prefix(90)), start: start, cityID: snapshot.me.cityID,
                            district: district, durationMinutes: 120, createdAt: now, status: .open)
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

    func apply(to planID: UUID, sentence: String, plus: Bool, now: Date) throws {
        guard let plan = plan(planID) else { throw DatingError.notFound }
        guard plan.ownerID != meID else { throw DatingError.ownPlan }
        guard plan.status == .open, plan.start > now else { throw DatingError.planClosed }
        guard myApplication(for: planID) == nil else { throw DatingError.alreadyApplied }
        guard ApplicationText.isValid(sentence) else { throw DatingError.invalidSentence }
        guard applicationsLeft(plus: plus, now: now) > 0 else { throw DatingError.quotaReached }
        snapshot.applications.append(PlanApplication(id: UUID(), planID: planID, applicantID: meID,
                                                     sentence: ApplicationText.clean(sentence), sentAt: now, status: .pending))
        save()
    }

    @discardableResult
    func accept(applicationID: UUID, now: Date) throws -> Meeting {
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID }),
              let p = snapshot.plans.firstIndex(where: { $0.id == snapshot.applications[i].planID }) else { throw DatingError.notFound }
        guard snapshot.plans[p].ownerID == meID else { throw DatingError.notFound }
        guard snapshot.plans[p].status == .open, snapshot.plans[p].start > now else { throw DatingError.planClosed }
        snapshot.applications[i].status = .accepted
        // Ein Plan, ein Treffen: alle anderen Bewerbungen bekommen eine freundliche Absage.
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
        guard let i = snapshot.applications.firstIndex(where: { $0.id == applicationID }) else { return }
        snapshot.applications[i].status = .declined
        save()
    }

    func send(_ text: String, in meetingID: UUID, now: Date) throws {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }) else { throw DatingError.notFound }
        guard ChatRule.isOpen(snapshot.meetings[i], now: now) else { throw DatingError.chatClosed }
        snapshot.meetings[i].messages.append(ChatMessage(id: UUID(), fromMe: true, text: String(clean.prefix(1_000)), sentAt: now))
        save()
    }

    /// Im Beispiel-Dienst stimmt die andere Person einer Verlängerung immer zu (später entscheidet sie selbst).
    func requestExtension(meetingID: UUID, now: Date) throws {
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }) else { throw DatingError.notFound }
        guard ChatRule.isOpen(snapshot.meetings[i], now: now) else { throw DatingError.chatClosed }
        snapshot.meetings[i].extensionByMe = true
        snapshot.meetings[i].extensionByPartner = true
        save()
    }

    func cancel(meetingID: UUID, now: Date) {
        guard let i = snapshot.meetings.firstIndex(where: { $0.id == meetingID }) else { return }
        snapshot.meetings[i].status = .cancelled
        snapshot.meetings[i].cancelledAt = now
        save()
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
        for i in snapshot.meetings.indices where snapshot.meetings[i].partnerID == personID && snapshot.meetings[i].status == .agreed {
            snapshot.meetings[i].status = .cancelled
            snapshot.meetings[i].cancelledAt = .now
        }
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

    /// Alles löschen und den Beispiel-Dienst neu beginnen (eigene Fotos löscht `PhotoStore`).
    func deleteAll(now: Date) {
        snapshot = Snapshot()
        SampleContent.seed(into: &snapshot, meID: meID, now: now)
        save()
    }

    /// Eigenen Steckbrief mit Beispielwerten füllen (nur für Bildschirmfotos, `-seedDemo YES`).
    func seedDemoProfile(now: Date) {
        guard snapshot.me.firstName.isEmpty else { return }
        snapshot.me.firstName = "Daniel"
        snapshot.me.birthDate = Calendar.current.date(byAdding: .year, value: -37, to: now)
        snapshot.me.job = "Koch"
        snapshot.me.sentences = [
            "Ich koche sonntags für zu viele Leute.",
            "Am liebsten gehe ich durch Märkte und Antiquariate.",
            "Ich suche etwas Ernstes, aber ohne Eile."
        ]
        snapshot.me.verification = Verification.make(confirmed: true, isDemo: true, now: now)
        save()
    }

    /// Stadt und Absicht aus dem Fragebogen übernehmen.
    func applyOnboarding(cityID: String?, intent: String?) {
        if let cityID, Cities.all.contains(where: { $0.id == cityID }) { snapshot.me.cityID = cityID }
        if let intent, let value = Intent(rawValue: intent) { snapshot.me.intent = value }
        save()
    }
}
