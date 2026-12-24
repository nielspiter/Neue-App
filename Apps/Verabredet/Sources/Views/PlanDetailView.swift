import SwiftUI
import PhotoCore

/// Plan ansehen + Bewerben (Platz 1 „Aushang mit einem Satz“): der Plan groß, die Person klein darunter, ein Satzfeld
/// (höchstens 200 Zeichen) und ein Knopf mit Restkontingent (SOLL.md P3, V2).
struct PlanDetailView: View {
    let planID: UUID
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var text = ""
    @State private var showSafety = false
    @State private var showPaywall = false
    @State private var showEdit = false
    @State private var withdrawing: PlanApplication?
    @State private var error: String?
    @AppStorage(Prefs.rulesKey) private var rulesAccepted = false
    @FocusState private var focused: Bool

    private var plus: Bool { core.purchases.hasAccess }

    var body: some View {
        Group {
            if let plan = dating.plan(planID) {
                content(plan)
            } else {
                Text(T("plan.gone")).font(Typo.body).foregroundStyle(Palette.sub).padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .paperBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.paper, for: .navigationBar)
        .paywallCover($showPaywall)
        .sheet(isPresented: $showEdit) {
            ProfileEditView(profile: dating.me, hint: T("edit.needed")) { dating.saveBasics($0) }
        }
        .withdrawDialog($withdrawing)
    }

    private func content(_ plan: DatePlan) -> some View {
        let owner = dating.person(plan.ownerID)
        let mine = dating.isMine(plan)
        let application = dating.myApplication(for: plan.id)
        let canApply = !mine && application == nil && plan.status == .open && plan.start > nav.now
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(plan)
                if let owner, !mine {
                    Hair().padding(.top, 20)
                    personBlock(owner)
                    Hair()
                }
                if mine {
                    Text(T("plan.mine")).font(Typo.body).foregroundStyle(Palette.sub).padding(.top, 16)
                    Button(T("plan.mine.open")) { nav.weekPath = []; nav.tab = .mine }
                        .buttonStyle(.blockOutline).padding(.top, 10)
                } else if let application {
                    appliedBlock(application, plan: plan, owner: owner)
                } else if !canApply {
                    Text(T("plan.closed")).font(Typo.body).foregroundStyle(Palette.sub).padding(.top, 16)
                } else if dating.paused {
                    PausedBanner()
                } else if !rulesAccepted {
                    HouseRulesCard().padding(.top, 20)
                } else if let owner {
                    applyField(owner).padding(.top, 18)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if canApply, rulesAccepted, !dating.paused, let owner {
                sendBar(plan, owner: owner)
            }
        }
        .toolbar {
            if !mine, let owner {
                ToolbarItem(placement: .topBarTrailing) {
                    MoreMenu {
                        Button(T("safety.report.person", owner.firstName), systemImage: "flag", role: .destructive) { showSafety = true }
                    }
                }
            }
        }
        .safetyDialog(isPresented: $showSafety, person: owner) { dismiss() }
    }

    private func header(_ plan: DatePlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                Text("\(plan.start.longDay), \(plan.start.timeText)")
                    .font(Typo.text(16, .medium, .subheadline)).foregroundStyle(Palette.accent)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                StateDots(state: dating.state(of: plan, now: nav.now))
            }
            Text(plan.what).font(Typo.head(32, .largeTitle)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text("\(plan.district), \(Cities.city(plan.cityID).name) · \(Durations.text(plan.durationMinutes))")
                .font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
            NoteLine(text: T("fact.place.value"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private func personBlock(_ owner: Person) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                InitialCircle(name: owner.firstName, size: 48)
                VStack(alignment: .leading, spacing: 5) {
                    Text(owner.nameAge).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(owner.job) · \(T(owner.intent.titleKey))").font(Typo.text(15, .regular, .subheadline))
                        .foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                    if typeSize.isAccessibilitySize { PersonMark(person: owner) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize { PersonMark(person: owner) }
            }
            SentenceList(sentences: owner.sentences)
            if owner.isSample { NoteLine(text: T("sample.person.note", owner.firstName)) }
        }
        .padding(.vertical, 18)
    }

    private func applyField(_ owner: Person) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("apply.label", owner.firstName)).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            TextField(T("apply.placeholder"), text: $text, axis: .vertical)
                .lineLimit(3...6)
                .font(Typo.text(17, .regular, .body))
                .foregroundStyle(Palette.ink)
                .padding(14)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
                    .stroke(focused ? Palette.accent : Palette.hair, lineWidth: 1))
                .focused($focused)
                .submitLabel(.done)
                .onChange(of: text) { _, new in
                    // Zeilenumbruch auf der Tastatur heißt hier „fertig“.
                    if new.contains("\n") { focused = false }
                    let limited = ApplicationText.limited(new)
                    if limited != new { text = limited }
                    error = nil
                }
            Text(T("apply.count.a11y", text.count, ApplicationText.limit)).font(Typo.small)
                .foregroundStyle(text.count >= ApplicationText.limit ? Palette.warn : Palette.sub)
            if text.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(ApplicationText.starterKeys, id: \.self) { key in
                        WordChip(title: T(key) + " …") {
                            text = T(key) + " "
                            focused = true
                        }
                    }
                }
            }
            if let error {
                Text(error).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func appliedBlock(_ application: PlanApplication, plan: DatePlan, owner: Person?) -> some View {
        let waiting = application.status == .pending && plan.start > nav.now
        return VStack(alignment: .leading, spacing: 14) {
            Text(T("apply.sent.kicker", application.sentAt.shortDayTime))
                .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.sub)
            Text("„\(application.sentence)“").font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(statusText(application, plan: plan, owner: owner)).font(Typo.body).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
            if application.status == .accepted {
                Button(T("apply.toMeeting")) { nav.weekPath = []; nav.tab = .meetings }.buttonStyle(.block)
            }
            if waiting {
                if owner?.isSample == true {
                    Button(T("sample.acceptance")) { showSampleAcceptance(application) }
                        .buttonStyle(.block)
                        .accessibilityIdentifier("sampleAcceptance")
                }
                Button(T("apply.withdraw")) { withdrawing = application }.buttonStyle(.blockOutline)
            }
            if let error { Text(error).font(Typo.small).foregroundStyle(Palette.warn) }
        }
        .padding(.top, 18)
    }

    private func statusText(_ a: PlanApplication, plan: DatePlan, owner: Person?) -> String {
        let name = owner?.firstName ?? ""
        switch a.status {
        case .pending:
            if plan.start <= nav.now { return T("apply.status.past") }
            return owner?.isSample == true ? T("apply.status.sample", name) : T("apply.status.pending", name)
        case .accepted:
            if dating.meeting(for: plan.id)?.status == .cancelled { return T("chat.closed.cancelled") }
            return owner?.isSample == true ? T("apply.status.sampleAccepted", name) : T("apply.status.accepted", name)
        case .declined: return T("apply.status.declined", name)
        case .withdrawn: return T("apply.status.withdrawn")
        }
    }

    private func sendBar(_ plan: DatePlan, owner: Person) -> some View {
        let left = dating.applicationsLeft(plus: plus, now: nav.now)
        let ready = ApplicationText.isValid(text)
        return VStack(alignment: .leading, spacing: 8) {
            Group {
                if left > 0 {
                    Button(T("apply.send")) { send(plan) }.disabled(!ready).opacity(ready ? 1 : 0.5)
                } else if plus {
                    Button(T("apply.none")) {}.disabled(true).opacity(0.5)
                } else {
                    Button(T("apply.morePlus")) { showPaywall = true }
                }
            }
            .buttonStyle(.block)
            NoteLine(text: T("stamp.a11y", left))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Palette.paper)
        .overlay(alignment: .top) { Hair() }
    }

    private func send(_ plan: DatePlan) {
        do {
            try dating.apply(to: plan.id, sentence: text, plus: plus, now: .now)
            Haptics.success()
            focused = false
            error = nil
            text = ""
        } catch DatingError.quotaReached {
            showPaywall = true
        } catch DatingError.profileIncomplete, DatingError.notAdult {
            // Der Satz bleibt stehen; nach dem Sichern reicht ein Tipp auf „Bewerbung senden“.
            focused = false
            showEdit = true
        } catch DatingError.textBlocked(let problem) {
            Haptics.warning()
            self.error = T(problem.messageKey)
        } catch {
            Haptics.warning()
            self.error = T("apply.error")
        }
    }

    private func showSampleAcceptance(_ application: PlanApplication) {
        do {
            try dating.addSampleAcceptance(applicationID: application.id, now: .now)
            Haptics.success()
        } catch {
            self.error = T("propose.error")
        }
    }
}

/// Melden oder Blockieren in höchstens zwei Tipps (Apple 1.2): Tipp 1 öffnet die Auswahl, Tipp 2 ist der Grund
/// (Melden blendet die Person zugleich aus) oder „Nur blockieren“. Geplante Erinnerungen dieser Treffen fallen mit weg.
struct SafetyDialog: ViewModifier {
    @Environment(ActiveDatingService.self) private var dating
    @Binding var isPresented: Bool
    let person: Person?
    let onDone: () -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(T("safety.title", person?.firstName ?? ""), isPresented: $isPresented, titleVisibility: .visible) {
            if let person {
                ForEach(ReportReason.allCases) { reason in
                    Button(T(reason.titleKey), role: .destructive) {
                        finish(person) { dating.report(personID: person.id, reason: reason, now: .now) }
                    }
                }
                Button(T("safety.blockOnly"), role: .destructive) {
                    finish(person) { dating.block(personID: person.id) }
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("safety.message"))
        }
    }

    private func finish(_ person: Person, _ action: () -> Void) {
        Companion.forget(dating.meetings.filter { $0.partnerID == person.id })
        action()
        Haptics.success()
        onDone()
    }
}

extension View {
    func safetyDialog(isPresented: Binding<Bool>, person: Person?, onDone: @escaping () -> Void) -> some View {
        modifier(SafetyDialog(isPresented: isPresented, person: person, onDone: onDone))
    }
}
