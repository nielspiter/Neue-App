import SwiftUI
import PhotoCore

/// Meine Pläne (Platz 1 „3B“, Abstimmung v2, Claude blind 21:20): je eigener Plan oben eine getönte Fläche mit leichter
/// großer Uhrzeit, darunter die Bewerbungen als Reiter (eine Person nach der anderen, ihr Satz groß als Zitat), „Ablehnen“
/// als Text und „Annehmen“ als volle Fläche. Annehmen macht daraus ein Treffen (SOLL.md P4); die anderen bekommen eine
/// freundliche Absage (steht unter dem Knopf). Unten „Meine Bewerbungen“ mit Status. Alternative 3A (Karten untereinander)
/// liegt als Bild in entwuerfe/v2/astra/screens.
struct MyPlansView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @State private var withdrawPlan: DatePlan?
    @State private var safetyPerson: Person?
    @State private var showSafety = false
    @State private var selected: [UUID: UUID] = [:]
    @State private var sentencesFor: UUID?

    private var sentApplications: [PlanApplication] {
        dating.applications.filter { a in
            a.applicantID == dating.meID && (dating.plan(a.planID).map { !dating.blocked.contains($0.ownerID) } ?? false)
        }
        .sorted { $0.sentAt > $1.sentAt }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("mine.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Text(T("propose.left", dating.plansLeft(plus: core.purchases.hasAccess, now: .now),
                           Quota.maxPlans(plus: core.purchases.hasAccess)))
                        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 12)
                if dating.myPlans.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("mine.empty.title")).font(Typo.head(24)).foregroundStyle(Palette.ink)
                        Text(T("mine.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                        Button(T("tab.propose")) { nav.showPropose = true }.buttonStyle(.block)
                    }
                    .padding(16)
                } else {
                    ForEach(dating.myPlans) { plan in
                        planBlock(plan).padding(.bottom, 18)
                    }
                }
                if !sentApplications.isEmpty {
                    sectionLabel(T("mine.sent.title"))
                    ForEach(sentApplications) { application in
                        sentRow(application)
                        Hair().padding(.horizontal, 16)
                    }
                }
            }
            .padding(.bottom, 24)
        }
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
        .safetyDialog(isPresented: $showSafety, person: safetyPerson) { safetyPerson = nil }
    }

    private func sectionLabel(_ text: String) -> some View {
        HStack(spacing: 10) {
            Text(text).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.sub).fixedSize()
            Hair()
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .accessibilityAddTraits(.isHeader)
    }

    private func planBlock(_ plan: DatePlan) -> some View {
        let incoming = dating.incoming(for: plan.id)
        let pending = incoming.filter { $0.status == .pending }
        let past = plan.start <= .now
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 14) {
                Text(plan.start.timeText).font(Typo.text(38, .light, .largeTitle)).monospacedDigit()
                    .foregroundStyle(Palette.ink).fixedSize()
                VStack(alignment: .leading, spacing: 3) {
                    Text(plan.what).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(plan.start.longDay) · \(plan.district)")
                        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                    Text(statusText(plan, pending: pending.count, past: past))
                        .font(Typo.text(13, .semibold, .footnote)).foregroundStyle(plan.status == .agreed ? Palette.accent : Palette.sub)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.tint)
            .accessibilityElement(children: .combine)

            Group {
                if plan.status == .open && !past {
                    if incoming.isEmpty {
                        Text(T("mine.noApplications")).font(Typo.small).foregroundStyle(Palette.sub)
                    } else {
                        applicants(plan, incoming)
                    }
                    Button(T("mine.withdraw")) { withdrawPlan = plan }
                        .font(Typo.text(14, .medium, .subheadline))
                        .foregroundStyle(Palette.sub)
                } else if plan.status == .agreed {
                    Button(T("apply.toMeeting")) { nav.tab = .meetings }.buttonStyle(.blockOutline)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    @ViewBuilder
    private func applicants(_ plan: DatePlan, _ incoming: [PlanApplication]) -> some View {
        let current = incoming.first { $0.id == selected[plan.id] } ?? incoming.first { $0.status == .pending } ?? incoming[0]
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Text(T("mine.applications.count", incoming.count)).font(Typo.text(14, .semibold, .subheadline))
                    .foregroundStyle(Palette.sub).fixedSize()
                Hair()
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(incoming) { application in
                        if let person = dating.person(application.applicantID) {
                            let on = application.id == current.id
                            Button {
                                withAnimation(.easeInOut(duration: 0.15)) { selected[plan.id] = application.id }
                            } label: {
                                Text("\(person.firstName), \(person.age)")
                                    .font(Typo.text(15, on ? .semibold : .regular, .subheadline))
                                    .foregroundStyle(on ? Palette.accent : Palette.sub)
                                    .fixedSize()
                                    .padding(.bottom, 8)
                                    .overlay(alignment: .bottom) {
                                        Rectangle().fill(on ? Palette.accent : Color.clear).frame(height: 2)
                                    }
                                    .frame(minHeight: 44)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                }
            }
            Hair()
            if let person = dating.person(current.applicantID) {
                applicationDetail(current, person: person)
            }
        }
    }

    @ViewBuilder
    private func applicationDetail(_ application: PlanApplication, person: Person) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if person.verifiedAt != nil { VerifiedMark() } else {
                    Text(person.job).font(Typo.small).foregroundStyle(Palette.sub)
                }
                Spacer()
                Menu {
                    Button(sentencesFor == person.id ? T("plan.sentences.hide") : T("plan.sentences.show")) {
                        withAnimation { sentencesFor = sentencesFor == person.id ? nil : person.id }
                    }
                    Button(T("safety.report.person", person.firstName), role: .destructive) {
                        safetyPerson = person
                        showSafety = true
                    }
                } label: {
                    Text(T("mine.more")).font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.sub)
                        .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                }
            }
            Text("„\(application.sentence)“").font(Typo.text(24, .regular, .title2)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if sentencesFor == person.id {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(person.sentences.enumerated()), id: \.offset) { i, sentence in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(i + 1)").font(Typo.mono(13, .footnote)).foregroundStyle(Palette.sub)
                            Text(sentence).font(Typo.text(15, .regular, .body)).foregroundStyle(Palette.ink)
                        }
                    }
                }
            }
            switch application.status {
            case .pending:
                HStack {
                    Button(T("mine.decline")) {
                        dating.decline(applicationID: application.id)
                        Haptics.tick()
                    }
                    .font(Typo.text(16, .regular, .body))
                    .foregroundStyle(Palette.sub)
                    .frame(minHeight: 44)
                    Spacer()
                    Button(T("mine.accept")) { accept(application) }
                        .buttonStyle(.block)
                        .fixedSize()
                }
                Text(T("mine.accept.note")).font(Typo.small).foregroundStyle(Palette.sub)
            case .accepted:
                Label(T("mine.accepted"), systemImage: "checkmark").font(Typo.text(14, .bold, .subheadline)).foregroundStyle(Palette.accent)
            case .declined:
                Text(T("mine.declined")).font(Typo.small).foregroundStyle(Palette.sub)
            }
        }
    }

    @ViewBuilder
    private func sentRow(_ application: PlanApplication) -> some View {
        if let plan = dating.plan(application.planID) {
            let owner = dating.person(plan.ownerID)
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(plan.what).font(Typo.text(16, .semibold, .body)).foregroundStyle(Palette.ink)
                    Text("\(plan.start.shortDayTime) · \(plan.district)\(owner.map { " · \($0.firstName)" } ?? "")")
                        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                }
                Spacer(minLength: 8)
                Text(sentStatus(application.status)).font(Typo.text(13, .medium, .footnote))
                    .foregroundStyle(application.status == .declined ? Palette.sub : Palette.accent)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .accessibilityElement(children: .combine)
        }
    }

    private func sentStatus(_ status: ApplicationStatus) -> String {
        switch status {
        case .pending: return T("mine.sent.pending")
        case .accepted: return T("mine.accepted")
        case .declined: return T("mine.declined")
        }
    }

    private func statusText(_ plan: DatePlan, pending: Int, past: Bool) -> String {
        if plan.status == .agreed { return T("mine.status.agreed") }
        if past { return T("mine.status.past") }
        return T("mine.status.open", pending)
    }

    private func accept(_ application: PlanApplication) {
        do {
            try dating.accept(applicationID: application.id, now: .now)
            Haptics.success()
            core.notePositiveMoment()
            nav.tab = .meetings
        } catch {
            Haptics.warning()
        }
    }
}
