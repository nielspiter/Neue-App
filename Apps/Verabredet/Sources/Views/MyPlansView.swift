import SwiftUI
import PhotoCore

/// Meine Pläne (Verabredet-D4): je eigener Plan ein Ortsbild mit Titel und Stand, darunter die Bewerbungen – Kreis, Name und Beruf,
/// der Satz groß, „Ablehnen“ und „Annehmen“ gleich breit. Annehmen macht daraus ein Treffen (SOLL.md P4). Unten die eigenen
/// Bewerbungen mit Stand. Ohne echte Mitglieder kommen Bewerbungen nur auf ausdrücklichen Tipp „Beispiel … ansehen“.
struct MyPlansView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @State private var withdrawPlan: DatePlan?
    @State private var withdrawApplication: PlanApplication?
    @State private var safetyPerson: Person?
    @State private var showSafety = false
    @State private var sentencesFor: UUID?
    @State private var error: String?
    /// Eigener Plan, für den keine passende Beispiel-Person übrig ist (alle blockiert).
    @State private var noSamplesFor: UUID?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var sentApplications: [PlanApplication] {
        dating.applications.filter { a in
            a.applicantID == dating.meID && (dating.plan(a.planID).map { !dating.blocked.contains($0.ownerID) } ?? false)
        }
        .sorted { $0.sentAt > $1.sentAt }
    }

    var body: some View {
        let plus = core.purchases.hasAccess
        let myPlans = dating.myPlans(now: nav.now)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("mine.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 12)
                Text(T("propose.left", dating.plansLeft(plus: plus, now: nav.now), Quota.maxPlans(plus: plus)))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .padding(.top, 4)
                PausedBanner()
                if myPlans.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        MoodPicture(motif: .park, light: .day).padding(.bottom, 8)
                        Text(T("mine.empty.title")).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                        Text(T("mine.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("propose.create")) { nav.showPropose = true }.buttonStyle(.block)
                    }
                    .padding(.top, 16)
                } else {
                    ForEach(myPlans) { plan in
                        planBlock(plan).padding(.top, plan.id == myPlans.first?.id ? 16 : 36)
                    }
                }
                if let error {
                    Text(error).font(Typo.small).foregroundStyle(Palette.warn).padding(.top, 12)
                }
                if !sentApplications.isEmpty {
                    SectionLine(text: T("mine.sent.title")).padding(.top, 32)
                    ForEach(sentApplications) { application in
                        sentRow(application)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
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
    }

    private func planBlock(_ plan: DatePlan) -> some View {
        let incoming = dating.incoming(for: plan.id)
        let pending = incoming.filter { $0.status == .pending }.count
        let past = plan.start <= nav.now
        let state = dating.state(of: plan, now: nav.now)
        let colors = dating.colors(for: plan)
        return VStack(alignment: .leading, spacing: 0) {
            PlanPicture(what: plan.what, start: plan.start, state: state, colors: colors)
                .opacity(past ? 0.55 : 1)
            DateStateLine(date: plan.start.longDay, state: state, colors: colors, text: statusText(plan, pending: pending, past: past))
                .padding(.top, 14)
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(plan.what).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(plan.district) · \(Durations.text(plan.durationMinutes))")
                        .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                if past {
                    MoreMenu {
                        Button(T("mine.remove"), systemImage: "trash", role: .destructive) {
                            withAnimation { dating.removePastPlan(plan.id, now: nav.now) }
                        }
                    }
                    .padding(.trailing, -10)
                } else if plan.status == .open {
                    MoreMenu {
                        Button(T("mine.withdraw"), systemImage: "trash", role: .destructive) { withdrawPlan = plan }
                    }
                    .padding(.trailing, -10)
                }
            }
            .padding(.top, 5)
            .padding(.bottom, 16)
            Hair()
            if plan.status == .open && !past {
                if incoming.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        NoteLine(text: T("mine.noApplications"))
                        Button(T("sample.applications")) {
                            let found = withAnimation { dating.addSampleApplications(planID: plan.id, now: .now) }
                            noSamplesFor = found ? nil : plan.id
                        }
                        .buttonStyle(.blockOutline)
                        .accessibilityIdentifier("sampleApplications")
                        if noSamplesFor == plan.id { NoteLine(text: T("sample.applications.none")) }
                    }
                    .padding(.top, 14)
                } else {
                    ForEach(incoming) { application in
                        if let person = dating.person(application.applicantID) {
                            applicationBlock(application, person: person)
                            Hair()
                        }
                    }
                    if pending > 0 { NoteLine(text: T("mine.accept.note")).padding(.top, 12) }
                }
            } else if plan.status == .agreed {
                Button(T("apply.toMeeting")) { nav.tab = .meetings }.buttonStyle(.blockOutline).padding(.top, 14)
            }
        }
    }

    private func applicationBlock(_ application: PlanApplication, person: Person) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                InitialCircle(person: person, size: 48)
                VStack(alignment: .leading, spacing: 3) {
                    Text(person.nameAge).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                    Text(person.job).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    if let date = person.verifiedAt { VerifiedMark(date: date) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                MoreMenu {
                    Button(sentencesFor == application.id ? T("plan.sentences.hide") : T("plan.sentences.show"), systemImage: "text.quote") {
                        withAnimation { sentencesFor = sentencesFor == application.id ? nil : application.id }
                    }
                    Button(T("safety.report.person", person.firstName), systemImage: "flag", role: .destructive) {
                        safetyPerson = person
                        showSafety = true
                    }
                }
                .padding(.trailing, -10)
            }
            Text("„\(application.sentence)“").font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if sentencesFor == application.id { SentenceList(sentences: person.sentences) }
            switch application.status {
            case .pending:
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
                layout {
                    Button(T("mine.decline")) {
                        withAnimation { dating.decline(applicationID: application.id) }
                        Haptics.tick()
                    }
                    .buttonStyle(.blockOutline)
                    Button(T("mine.accept")) { accept(application) }
                        .buttonStyle(.block)
                }
            case .accepted:
                Label(T("mine.accepted"), systemImage: "checkmark").font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
            case .declined, .withdrawn:
                Text(T("mine.declined")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
        }
        .padding(.vertical, 18)
    }

    @ViewBuilder
    private func sentRow(_ application: PlanApplication) -> some View {
        if let plan = dating.plan(application.planID) {
            HStack(alignment: .top, spacing: 12) {
                Button { nav.open(planID: plan.id) } label: {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(plan.what).font(Typo.text(17, .medium, .headline)).foregroundStyle(Palette.ink)
                                .multilineTextAlignment(.leading)
                            Text([dating.person(plan.ownerID)?.nameAge, plan.start.shortDayTime].compactMap { $0 }.joined(separator: " · "))
                                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                                .multilineTextAlignment(.leading)
                            StateLabel(state: dating.state(of: plan, now: nav.now), colors: dating.colors(for: plan),
                                       text: sentStatus(application, plan: plan))
                                .padding(.top, 3)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if !typeSize.isAccessibilitySize {
                            PlaceScene(motif: .of(plan.what), light: .of(plan.start), state: dating.state(of: plan, now: nav.now),
                                       colors: dating.colors(for: plan))
                                .frame(width: 76, height: 76)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("plan.open.hint"))
                if application.status == .pending, plan.start > nav.now {
                    MoreMenu {
                        Button(T("apply.withdraw"), systemImage: "arrow.uturn.backward", role: .destructive) { withdrawApplication = application }
                    }
                    .padding(.top, -10)
                    .padding(.trailing, -10)
                }
            }
            .padding(.vertical, 14)
            Hair()
        }
    }

    private func sentStatus(_ application: PlanApplication, plan: DatePlan) -> String {
        switch application.status {
        case .pending: return plan.start > nav.now ? T("mine.sent.pending") : T("mine.status.past")
        case .accepted: return dating.meeting(for: plan.id)?.status == .cancelled ? T("meeting.cancelled") : T("mine.sent.accepted")
        case .declined: return T("mine.declined")
        case .withdrawn: return T("mine.sent.withdrawn")
        }
    }

    private func statusText(_ plan: DatePlan, pending: Int, past: Bool) -> String {
        if past { return T("mine.status.past") }
        if plan.status == .agreed { return T("mine.status.agreed") }
        return pending > 0 ? T("mine.applications.count", pending) : T("state.free")
    }

    private func accept(_ application: PlanApplication) {
        do {
            try dating.accept(applicationID: application.id, now: .now)
            Haptics.success()
            error = nil
            nav.tab = .meetings
        } catch {
            Haptics.warning()
            self.error = T("propose.error")
        }
    }
}

/// Die drei Sätze „So bin ich“.
struct SentenceList: View {
    let sentences: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(sentences.enumerated()), id: \.offset) { _, sentence in
                if !sentence.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text(sentence).font(Typo.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Rückfrage „Bewerbung zurückziehen?“ (Meine Pläne und Plan-Seite).
struct WithdrawDialog: ViewModifier {
    @Environment(ActiveDatingService.self) private var dating
    @Binding var application: PlanApplication?

    func body(content: Content) -> some View {
        content.confirmationDialog(T("apply.withdraw.title"),
                                   isPresented: Binding(get: { application != nil }, set: { if !$0 { application = nil } }),
                                   titleVisibility: .visible) {
            Button(T("apply.withdraw"), role: .destructive) {
                if let application { dating.withdrawApplication(application.id) }
                application = nil
                Haptics.success()
            }
            Button(T("common.cancel"), role: .cancel) { application = nil }
        } message: {
            Text(T("apply.withdraw.message"))
        }
    }
}

extension View {
    func withdrawDialog(_ application: Binding<PlanApplication?>) -> some View {
        modifier(WithdrawDialog(application: application))
    }
}
