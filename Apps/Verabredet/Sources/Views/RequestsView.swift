import SwiftUI
import PhotoCore

/// Anfragen (SOLL.md P4): oben mein Plan und wer mitkommen möchte, darunter meine eigenen Anfragen. „Ja, mit Nina“ macht daraus ein
/// Treffen und sagt allen anderen ab; das steht dabei. Zugesagtes steht nur unter „Treffen“. Ohne echte Mitglieder kommen
/// Anfragen nur auf ausdrücklichen Tipp „Beispiel … ansehen“.
struct RequestsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @State private var withdrawPlan: DatePlan?
    @State private var withdrawApplication: PlanApplication?
    @State private var shownPerson: Person?
    @State private var safetyPerson: Person?
    @State private var showSafety = false

    var body: some View {
        let plans = dating.myPlans(now: nav.now)
        let sent = dating.sentRequests()
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("tab.mine")) {
                    if hasMenu(plans, sent) { menu(plans, sent).padding(.trailing, -10) }
                }
                PausedBanner()
                if plans.isEmpty, sent.isEmpty {
                    NoRequests()
                } else {
                    if !plans.isEmpty {
                        Heading(P("mine.yours", plans.count)).padding(.top, 6)
                        ForEach(plans) { plan in
                            OwnPlanBlock(plan: plan) { shownPerson = $0 }
                                .padding(.top, plan.id == plans.first?.id ? 10 : 30)
                        }
                    }
                    if !sent.isEmpty { sentBlock(sent).padding(.top, plans.isEmpty ? 6 : 24) }
                    if plans.isEmpty {
                        Pill(T("meetings.empty.propose"), .second) { nav.showPropose = true }.padding(.top, 24)
                    }
                }
            }
            .padding(.horizontal, Palette.margin)
            .padding(.bottom, 24)
        }
        .scrollForScreenshots()
        .clearStatusBar()
        .paperBackground()
        .confirmationDialog(T("mine.withdraw.title"), isPresented: Binding(get: { withdrawPlan != nil }, set: { if !$0 { withdrawPlan = nil } }),
                            titleVisibility: .visible) {
            Button(T("mine.withdraw"), role: .destructive) {
                if let plan = withdrawPlan { dating.withdraw(planID: plan.id) }
                withdrawPlan = nil
            }
            Button(T("common.cancel"), role: .cancel) { withdrawPlan = nil }
        } message: {
            Text(T("mine.withdraw.message"))
        }
        .withdrawDialog($withdrawApplication)
        .safetyDialog(isPresented: $showSafety, person: safetyPerson) { safetyPerson = nil }
        .sheet(item: $shownPerson) { person in
            PersonSheet(person: person).environment(dating)
        }
    }

    // MARK: Drei-Punkte-Menü

    private func applicants(_ plans: [DatePlan]) -> [Person] {
        plans.flatMap { dating.incoming(for: $0.id) }.compactMap { dating.person($0.applicantID) }
    }

    private func canWithdraw(_ application: PlanApplication) -> Bool {
        application.status == .pending && (dating.plan(application.planID).map { $0.start > nav.now } ?? false)
    }

    private func hasMenu(_ plans: [DatePlan], _ sent: [PlanApplication]) -> Bool {
        plans.contains { $0.status == .open || $0.start <= nav.now } || sent.contains(where: canWithdraw) || !applicants(plans).isEmpty
    }

    private func menu(_ plans: [DatePlan], _ sent: [PlanApplication]) -> some View {
        MoreMenu {
            ForEach(plans) { plan in
                if plan.start <= nav.now {
                    Button(T("mine.remove") + ": " + PlanText.title(plan.what), systemImage: "trash", role: .destructive) {
                        withAnimation { dating.removePastPlan(plan.id, now: nav.now) }
                    }
                } else if plan.status == .open {
                    Button(T("mine.withdraw") + ": " + PlanText.title(plan.what), systemImage: "trash", role: .destructive) { withdrawPlan = plan }
                }
            }
            ForEach(sent.filter(canWithdraw)) { application in
                Button(T("apply.withdraw") + ": " + title(of: application), systemImage: "arrow.uturn.backward", role: .destructive) {
                    withdrawApplication = application
                }
            }
            ForEach(applicants(plans)) { person in
                Button(T("safety.report.person", person.firstName), systemImage: "flag", role: .destructive) {
                    safetyPerson = person
                    showSafety = true
                }
            }
        }
    }

    private func title(of application: PlanApplication) -> String {
        dating.plan(application.planID).map { PlanText.title($0.what) } ?? ""
    }

    // MARK: Meine Anfragen

    private func sentBlock(_ sent: [PlanApplication]) -> some View {
        let plus = core.purchases.hasAccess
        let most = Quota.maxApplications(plus: plus)
        let used = most - dating.applicationsLeft(plus: plus, now: nav.now)
        let samples = sent.contains { a in dating.plan(a.planID).flatMap { dating.person($0.ownerID) }?.isSample == true }
        return VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: 8) {
                Txt(P("mine.sent.title", sent.count), .heading).accessibilityAddTraits(.isHeader)
                if samples { Mark(text: P("sample.mark", sent.count)).padding(.top, 2) }
            }
            ForEach(sent) { application in
                if let plan = dating.plan(application.planID) {
                    if application.id != sent.first?.id { Hair() }
                    sentRow(application, plan: plan)
                }
            }
            FootLine(text: T("mine.quota", used, most)).padding(.top, 4)
        }
    }

    private func sentRow(_ application: PlanApplication, plan: DatePlan) -> some View {
        let seats = dating.seats(for: plan)
        return Button { nav.open(planID: plan.id) } label: {
            DuoRow(left: seats.left, right: seats.right, state: dating.state(of: plan, now: nav.now),
                   when: PlanText.day(plan.start, now: nav.now) + ", " + plan.start.timeText,
                   title: PlanText.title(plan.what), line: status(application, plan: plan))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("plan.open.hint"))
    }

    private func status(_ application: PlanApplication, plan: DatePlan) -> String {
        let name = dating.person(plan.ownerID)?.firstName ?? ""
        switch application.status {
        case .pending: return plan.start > nav.now ? T("mine.sent.pending", name) : T("mine.sent.past")
        case .accepted: return T("state.agreed")
        case .declined: return T("mine.sent.declined", name)
        case .withdrawn: return T("mine.sent.withdrawn")
        }
    }
}

/// Ein eigener Plan: kleine Zeile mit Bild, darunter wer mitkommen möchte.
private struct OwnPlanBlock: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: DatePlan
    let onPerson: (Person) -> Void
    /// Für diesen Plan ist keine passende Beispiel-Person übrig (alle blockiert).
    @State private var noSamples = false
    @State private var error: String?

    private var past: Bool { plan.start <= nav.now }

    var body: some View {
        let incoming = dating.incoming(for: plan.id)
        VStack(alignment: .leading, spacing: 0) {
            planRow
            if plan.status == .agreed {
                Pill(T("apply.toMeeting"), .second) { nav.tab = .meetings }.padding(.top, 16)
            } else if plan.status == .open, !past {
                if incoming.isEmpty { waiting.padding(.top, 14) } else { requests(incoming).padding(.top, 22) }
            }
            if let error { Txt(error, .note, Palette.warn, weight: .medium).padding(.top, 10) }
        }
    }

    private var planRow: some View {
        HStack(alignment: .center, spacing: 14) {
            if !typeSize.isAccessibilitySize {
                PlaceScene(motif: .of(plan.what), light: .of(plan.start), focusX: 0.72)
                    .frame(width: 121, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: Palette.smallPictureRadius, style: .continuous))
                    .opacity(past ? 0.55 : 1)
            }
            VStack(alignment: .leading, spacing: 1) {
                Txt(PlanText.day(plan.start, now: nav.now) + ", " + plan.start.timeText, .note, Palette.sub)
                Txt(PlanText.title(plan.what), .body, weight: .semibold, inset: typeSize.isAccessibilitySize ? 40 : 175)
                Txt(past ? T("mine.sent.past") : plan.district + " · " + Durations.text(plan.durationMinutes), .note, Palette.sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private var waiting: some View {
        VStack(alignment: .leading, spacing: 12) {
            Txt(T("mine.noApplications"), .note, Palette.sub)
            Pill(T("sample.applications"), .second) {
                noSamples = !withAnimation { dating.addSampleApplications(planID: plan.id, now: nav.now) }
            }
            .accessibilityIdentifier("sampleApplications")
            if noSamples { Txt(T("sample.applications.none"), .note, Palette.sub) }
        }
    }

    private func requests(_ incoming: [PlanApplication]) -> some View {
        let pending = incoming.filter { $0.status == .pending }
        return VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: 8) {
                Txt(headline(pending), .heading).accessibilityAddTraits(.isHeader)
                Mark(text: P("sample.mark", incoming.count)).padding(.top, 2)
            }
            if pending.count > 1 { Txt(T("mine.accept.note"), .note, Palette.sub).padding(.top, 4) }
            ForEach(incoming) { application in
                if let person = dating.person(application.applicantID) {
                    if application.id != incoming.first?.id {
                        Hair().padding(.leading, typeSize.isAccessibilitySize ? 0 : 86)
                    }
                    RequestBlock(application: application, person: person, onPerson: onPerson) { accept(application) }
                }
            }
        }
    }

    /// „Zwei möchten mitkommen“, „Nina möchte mitkommen“
    private func headline(_ pending: [PlanApplication]) -> String {
        switch pending.count {
        case 0: return T("mine.joining.none")
        case 1: return T("mine.joining.single", dating.person(pending[0].applicantID)?.firstName ?? "")
        case 2: return T("mine.joining.two")
        default: return T("mine.joining.many", pending.count)
        }
    }

    private func accept(_ application: PlanApplication) {
        do {
            try dating.accept(applicationID: application.id, now: nav.now)
            Haptics.success()
            nav.tab = .meetings
        } catch {
            self.error = T("propose.error")
        }
    }
}

/// Eine Anfrage an mich: Porträt (Tipp zeigt die drei Sätze), der Satz, Ja oder Nein.
private struct RequestBlock: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(\.dynamicTypeSize) private var typeSize
    let application: PlanApplication
    let person: Person
    let onPerson: (Person) -> Void
    let onAccept: () -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        layout {
            Button { onPerson(person) } label: {
                Portrait(person: person, size: typeSize.isAccessibilitySize ? 96 : 72).contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("person.open.a11y", person.firstName))
            VStack(alignment: .leading, spacing: 2) {
                VStack(alignment: .leading, spacing: 2) {
                    name
                    Txt(T("quote", application.sentence))
                }
                .accessibilityElement(children: .combine)
                answer.padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
    }

    private var name: some View {
        FlowLayout(spacing: 0) {
            Txt(person.nameAge, .body, weight: .semibold)
            Txt(" · " + person.job, .note, Palette.sub).padding(.top, 2)
        }
    }

    @ViewBuilder
    private var answer: some View {
        if application.status == .pending {
            // Passt „Ja, mit Nina“ nicht in eine Zeile, stehen die Knöpfe untereinander.
            if typeSize.isAccessibilitySize {
                VStack(spacing: 10) { yes; no }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { oneLine(yes); oneLine(no) }
                    VStack(spacing: 8) { yes; no }
                }
            }
        } else {
            Txt(T(application.status == .accepted ? "state.agreed" : "mine.declined"), .note, Palette.sub)
        }
    }

    /// Meldet als Mindestbreite die ganze Zeile, damit `ViewThatFits` richtig wählt.
    private func oneLine<Content: View>(_ button: Content) -> some View {
        button.lineLimit(1).frame(minWidth: 112)
    }

    private var yes: some View {
        Pill(T("mine.accept", person.firstName), small: true, action: onAccept)
    }

    private var no: some View {
        Pill(T("mine.decline"), .second, small: true) {
            withAnimation { dating.decline(applicationID: application.id) }
            Haptics.tick()
        }
    }
}

/// Eine Person, die mitkommen möchte: Porträt, Beruf und die drei Sätze. Unten Melden oder Blockieren.
struct PersonSheet: View {
    @Environment(\.dismiss) private var dismiss
    let person: Person
    @State private var showSafety = false

    var body: some View {
        VStack(spacing: 0) {
            SheetTop { dismiss() }.padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Portrait(person: person, size: 128)
                    HStack(spacing: 8) {
                        Txt(person.nameAge, .title).accessibilityAddTraits(.isHeader)
                        PersonMark(person: person)
                    }
                    .padding(.top, 18)
                    Txt(person.about, .note, Palette.sub).padding(.top, 3)
                    Txt(SentenceText.paragraph(person.sentences)).padding(.top, 14)
                    Button { showSafety = true } label: {
                        ListRow(title: T("safety.report.person", person.firstName), symbol: nil, color: Palette.warn)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 26)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
                .padding(.bottom, 24)
            }
        }
        .paperBackground()
        .safetyDialog(isPresented: $showSafety, person: person) { dismiss() }
    }
}

/// Noch kein eigener Plan und keine Anfrage.
private struct NoRequests: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            DuoPicture(motif: .park, light: .day, left: .me, right: .nobody, state: .free, height: 200, spoken: false)
            Txt(T("mine.empty.title"), .heading).padding(.top, 20).accessibilityAddTraits(.isHeader)
            Txt(T("mine.empty.body")).padding(.top, 6)
            Pill(T("propose.create")) { nav.showPropose = true }.padding(.top, 26)
            Pill(T("meetings.empty.action"), .second) { nav.tab = .plans }.padding(.top, 10)
        }
        .padding(.top, 6)
    }
}
