import SwiftUI
import PhotoCore

/// Meine Pläne: eigene Vorschläge mit eingegangenen Bewerbungen (ein Satz je Person), Annehmen oder Ablehnen.
/// Annehmen macht daraus ein Treffen mit Gespräch (SOLL.md P4); alle anderen Bewerbungen bekommen eine Absage.
struct MyPlansView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @State private var withdrawPlan: DatePlan?
    @State private var safetyPerson: Person?
    @State private var showSafety = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("mine.title")).font(Typo.head(40, .largeTitle)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Text(T("propose.left", dating.plansLeft(plus: core.purchases.hasAccess, now: .now),
                           Quota.maxPlans(plus: core.purchases.hasAccess)))
                        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                }
                .padding(.top, 12)
                DoubleRule().padding(.vertical, 8)
                if dating.myPlans.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("mine.empty.title")).font(Typo.head(24)).foregroundStyle(Palette.ink)
                        Text(T("mine.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                        Button(T("tab.propose")) { nav.showPropose = true }.buttonStyle(.block)
                    }
                    .padding(.vertical, 16)
                } else {
                    ForEach(dating.myPlans) { plan in
                        planBlock(plan)
                        Hair(color: Palette.ink).padding(.vertical, 6)
                    }
                }
            }
            .padding(.horizontal, 16)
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

    private func planBlock(_ plan: DatePlan) -> some View {
        let incoming = dating.incoming(for: plan.id)
        let pending = incoming.filter { $0.status == .pending }
        let past = plan.start <= .now
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(plan.start.weekdayShort).font(Typo.head(22)).foregroundStyle(Palette.ink)
                    Text(plan.start.dayNumber).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
                }
                .frame(width: 40, alignment: .leading)
                Text(plan.start.timeText).font(Typo.mono(22, .title2)).foregroundStyle(Palette.ink).fixedSize()
                VStack(alignment: .leading, spacing: 4) {
                    Text(plan.what).font(Typo.text(17, .bold, .headline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(plan.district) · \(statusText(plan, pending: pending.count, past: past))")
                        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(plan.status == .agreed ? Palette.accent : Palette.sub)
                }
            }
            if plan.status == .open && !past {
                if incoming.isEmpty {
                    Text(T("mine.noApplications")).font(Typo.small).foregroundStyle(Palette.sub).padding(.leading, 50)
                }
                ForEach(incoming) { application in
                    applicationRow(application)
                }
                Button(T("mine.withdraw")) { withdrawPlan = plan }
                    .font(Typo.text(14, .medium, .subheadline))
                    .foregroundStyle(Palette.sub)
                    .padding(.leading, 50)
                    .padding(.top, 4)
            } else if plan.status == .agreed {
                Button(T("apply.toMeeting")) { nav.tab = .meetings }
                    .buttonStyle(.blockOutline)
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 6)
    }

    private func statusText(_ plan: DatePlan, pending: Int, past: Bool) -> String {
        if plan.status == .agreed { return T("mine.status.agreed") }
        if past { return T("mine.status.past") }
        return T("mine.status.open", pending)
    }

    @ViewBuilder
    private func applicationRow(_ application: PlanApplication) -> some View {
        if let person = dating.person(application.applicantID) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    PersonLine(person: person, detail: person.job)
                    Spacer(minLength: 4)
                    Button {
                        safetyPerson = person
                        showSafety = true
                    } label: {
                        Image(systemName: "flag").font(.system(size: 14))
                            .frame(width: 36, height: 36)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Palette.sub)
                    .accessibilityLabel(T("safety.report.person", person.firstName))
                }
                Text("„\(application.sentence)“").font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                switch application.status {
                case .pending:
                    HStack(spacing: 8) {
                        Button(T("mine.accept")) { accept(application) }.buttonStyle(.block)
                        Button(T("mine.decline")) {
                            dating.decline(applicationID: application.id)
                            Haptics.tick()
                        }
                        .buttonStyle(.blockOutline)
                    }
                case .accepted:
                    Label(T("mine.accepted"), systemImage: "checkmark").font(Typo.text(14, .bold, .subheadline)).foregroundStyle(Palette.accent)
                case .declined:
                    Text(T("mine.declined")).font(Typo.small).foregroundStyle(Palette.sub)
                }
            }
            .padding(12)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
            .padding(.leading, 50)
        }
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
