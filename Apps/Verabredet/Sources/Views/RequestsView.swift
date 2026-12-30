import SwiftUI
import PhotoCore

/// Anfragen (SOLL.md P4): oben mein Plan und wer mitkommen möchte, zwei nebeneinander, darunter meine eigenen Anfragen. „Ja, mit Nina“
/// macht daraus ein Treffen und sagt allen anderen ab; das steht dabei, und davor kommt eine Rückfrage (`ConfirmYes`). Zugesagtes steht nur unter „Treffen“. Ohne echte Mitglieder kommen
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
                    if hasMenu(plans, sent) { menu(plans, sent) }
                }
                // Einmal für die ganze Seite, wie in der Woche.
                if showsSamples(plans, sent) { Txt(T("week.samples"), .foot, Palette.sub) }
                SaveNotice()
                PausedBanner()
                if plans.isEmpty, sent.isEmpty {
                    NoRequests()
                } else {
                    if !plans.isEmpty {
                        ForEach(plans) { plan in
                            OwnPlanBlock(plan: plan) { shownPerson = $0 }
                                .padding(.top, plan.id == plans.first?.id ? 16 : 34)
                        }
                    }
                    if !sent.isEmpty { sentBlock(sent).padding(.top, plans.isEmpty ? 18 : 30) }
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

    private func showsSamples(_ plans: [DatePlan], _ sent: [PlanApplication]) -> Bool {
        let owners = sent.compactMap { dating.plan($0.planID) }.compactMap { dating.person($0.ownerID) }
        return (applicants(plans) + owners).contains { $0.isSample }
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
        return VStack(alignment: .leading, spacing: 0) {
            Heading(P("mine.sent.title", sent.count))
            ForEach(sent) { application in
                if let plan = dating.plan(application.planID) {
                    sentRow(application, plan: plan)
                }
            }
            FootLine(text: T("mine.quota", used, most)).padding(.top, 4)
        }
    }

    private func sentRow(_ application: PlanApplication, plan: DatePlan) -> some View {
        Button { nav.open(planID: plan.id) } label: {
            DuoRow(plan: plan, front: dating.person(plan.ownerID).map(Seat.person) ?? .nobody,
                   second: .seat(dating.state(of: plan, now: nav.now)), when: PlanText.when(plan, now: nav.now),
                   line: status(application, plan: plan))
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
    /// Für die Zusage fehlt Vorname oder Geburtsdatum.
    @State private var showEdit = false
    /// Ja getippt, während noch andere warten: erst die Rückfrage.
    @State private var asking: ConfirmYes.Question?

    private var past: Bool { plan.start <= nav.now }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let incoming = dating.incoming(for: plan.id)
        VStack(alignment: .leading, spacing: 0) {
            planRow
            if plan.status == .agreed {
                Pill(T("apply.toMeeting"), .second) { nav.showMeeting(of: plan, in: dating) }.padding(.top, 16)
            } else if plan.status == .open, !past {
                if incoming.isEmpty { waiting.padding(.top, 14) } else { requests(incoming).padding(.top, 24) }
            }
            if let error { Txt(error, .note, Palette.warn, weight: .medium).padding(.top, 10) }
        }
        .background {
            Color.clear.sheet(isPresented: $showEdit) {
                ProfileEditView(profile: dating.me, hint: T("edit.needed")) { dating.saveBasics($0) }
            }
        }
        .sheet(item: $asking) { question in
            ConfirmYes(question: question) { accept(question.applicationID) }
        }
        #if DEBUG
        // Bildschirmfoto der Rückfrage (`-shotConfirm YES`).
        .onAppear {
            guard UserDefaults.standard.bool(forKey: "shotConfirm"), let first = incoming.first(where: { $0.status == .pending }) else { return }
            answerYes(first)
        }
        #endif
    }

    private var planRow: some View {
        HStack(alignment: .center, spacing: 14) {
            if !big {
                PlaceScene(motif: .of(plan.what), light: .of(plan.start, calendar: plan.calendar), crop: .small, full: plan.status == .agreed)
                    .frame(width: 104, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: Palette.smallPictureRadius, style: .continuous))
                    .opacity(past ? 0.55 : 1)
            }
            VStack(alignment: .leading, spacing: 1) {
                if big {
                    Txt(T("mine.yours"), .note, Palette.sub)
                    Txt(PlanText.when(plan, now: nav.now), .note, Palette.sub)
                } else {
                    Txt(T("mine.yours") + ", " + PlanText.when(plan, now: nav.now), .note, Palette.sub)
                }
                Txt(PlanText.title(plan.what), .body, weight: .semibold, inset: big ? 40 : 158)
                if past {
                    Txt(T("mine.sent.past"), .note, Palette.sub)
                } else if big {
                    Txt(plan.district, .note, Palette.sub)
                    Txt(Durations.text(plan.durationMinutes), .note, Palette.sub)
                } else {
                    PairLine(first: plan.district, second: Durations.text(plan.durationMinutes))
                }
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
        let pending = dating.waitingApplicants(for: plan.id)
        let shown = incoming.filter { dating.person($0.applicantID) != nil }
        return VStack(alignment: .leading, spacing: 0) {
            Txt(pending.isEmpty ? T("mine.joining.none") : Joining.line(pending), .plan)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            if pending.count > 1 {
                FootLine(text: T(pending.count == 2 ? "mine.accept.note.two" : "mine.accept.note")).padding(.top, 4)
            }
            people(shown).padding(.top, 16)
        }
    }

    /// Zwei Personen stehen nebeneinander, gleich groß. Mehr wischt man seitlich; eine allein und bei sehr großer Schrift alle
    /// untereinander.
    @ViewBuilder
    private func people(_ list: [PlanApplication]) -> some View {
        if big || list.count == 1 {
            VStack(alignment: .leading, spacing: 30) {
                ForEach(list) { block($0, wide: true) }
            }
        } else if list.count == 2 {
            HStack(alignment: .top, spacing: 16) {
                ForEach(list) { block($0, wide: false).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top) }
            }
            .fixedSize(horizontal: false, vertical: true)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 16) {
                    ForEach(list) { block($0, wide: false).frame(width: 160).frame(maxHeight: .infinity, alignment: .top) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .contentMargins(.horizontal, Palette.margin, for: .scrollContent)
            .padding(.horizontal, -Palette.margin)
        }
    }

    @ViewBuilder
    private func block(_ application: PlanApplication, wide: Bool) -> some View {
        if let person = dating.person(application.applicantID) {
            RequestBlock(application: application, person: person, wide: wide, onPerson: onPerson) { answerYes(application) }
        }
    }

    /// Warten noch andere, bekommt mindestens eine Person eine Absage, und steht zu dieser Zeit schon ein Treffen, wären es zwei: Dann fragt
    /// die App nach. Sonst zählt der Tipp sofort.
    private func answerYes(_ application: PlanApplication) {
        let waiting = dating.waitingApplicants(for: plan.id)
        let others = waiting.filter { $0.id != application.applicantID }
        let clash = dating.clashNote(for: plan, now: nav.now)
        guard !others.isEmpty || clash != nil, let person = dating.person(application.applicantID) else { return accept(application.id) }
        Haptics.tap()
        asking = ConfirmYes.Question(applicationID: application.id, name: person.firstName, others: others.map(\.firstName), clash: clash)
    }

    private func accept(_ applicationID: UUID) {
        do {
            let meeting = try dating.accept(applicationID: applicationID, now: nav.now)
            nav.agreed = AppNav.Agreed(id: meeting.id)
            error = nil
        } catch DatingError.profileIncomplete, DatingError.notAdult {
            showEdit = true
        } catch {
            self.error = T("propose.error")
        }
    }
}

/// Rückfrage vor einer Zusage, die anderen absagt oder zu einem anderen Treffen dazukommt: Sie nennt, wer eine Absage bekommt, dass es
/// dabei bleibt und was zu dieser Zeit schon feststeht.
struct ConfirmYes: View {
    struct Question: Identifiable, Equatable {
        let applicationID: UUID
        let name: String
        let others: [String]
        /// Schon zugesagtes Treffen zur gleichen Zeit.
        var clash: String?
        var id: UUID { applicationID }

        /// „Lukas bekommt dann eine Absage. Das lässt sich nicht zurücknehmen.“
        var text: String {
            let noes = others.isEmpty ? nil : others.count == 1 ? T("confirm.yes.named", others[0]) : T("confirm.yes.many", others.count)
            return [clash, noes].compactMap { $0 }.joined(separator: " ")
        }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let question: Question
    let onYes: () -> Void
    @State private var confirmed = false
    /// Gemessene Höhe des Inhalts: Das Blatt endet unter dem zweiten Knopf, ohne leere Fläche.
    @State private var height: CGFloat = 300

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Txt(T("confirm.yes.title", question.name), .title).accessibilityAddTraits(.isHeader)
                Txt(question.text).padding(.top, 7)
                Pill(T("mine.accept", question.name)) {
                    confirmed = true
                    dismiss()
                }
                .accessibilityIdentifier("confirmYes")
                .padding(.top, 26)
                Pill(T("confirm.yes.back"), .second) { dismiss() }.padding(.top, 10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
            .padding(.top, 34)
            .padding(.bottom, 16)
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, new in height = new.rounded(.up) }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .paperBackground()
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height)])
        .presentationDragIndicator(.visible)
        // Erst wenn das Blatt zu ist, öffnet sich die Seite der Zusage: Zwei Blätter zugleich zeigt iOS nicht.
        .onDisappear { if confirmed { onYes() } }
    }
}

/// Eine Anfrage an mich: Porträt mit „Mehr über Nina“ (Tipp zeigt die drei Sätze), Name, Beruf und Absicht, der Satz, Ja oder Nein.
private struct RequestBlock: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let application: PlanApplication
    let person: Person
    /// Über die ganze Breite: Das Porträt steht neben dem Text. Sonst eine Spalte mit großem Porträt.
    let wide: Bool
    let onPerson: (Person) -> Void
    let onAccept: () -> Void

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        if wide, !big {
            HStack(alignment: .top, spacing: 16) {
                portrait(112)
                VStack(alignment: .leading, spacing: 0) {
                    about
                    answer.padding(.top, 14)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                if big {
                    portrait(128)
                } else {
                    portrait(132)
                }
                about.padding(.top, 10)
                // In zwei Spalten stehen die Knöpfe auf einer Höhe, auch wenn ein Satz kürzer ist.
                if !big { Spacer(minLength: 0) }
                answer.padding(.top, 14)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func portrait(_ size: CGFloat) -> some View {
        Button { onPerson(person) } label: {
            VStack(alignment: .leading, spacing: 8) {
                Portrait(person: person, size: size)
                more(size)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("person.open.a11y", person.firstName))
    }

    /// „Mehr über Nina“ unter dem Porträt: So sieht man, dass sich beides antippen lässt.
    private func more(_ size: CGFloat) -> some View {
        let beside = wide && !big
        let taken = beside ? Typo.screenWidth - size : inset
        return HStack(alignment: .firstTextBaseline, spacing: 4) {
            Txt(T("person.more", person.firstName), .note, Palette.accent, weight: .semibold, inset: taken + 16)
                .multilineTextAlignment(.leading)
            Image(systemName: "chevron.right").font(.system(size: big ? 20 : 11, weight: .semibold)).foregroundStyle(Palette.accent)
        }
        .frame(maxWidth: beside ? size : nil, alignment: .leading)
    }

    /// Was neben oder außerhalb der Spalte liegt: So bricht auch bei größerer Schrift kein Wort mitten durch.
    private var inset: CGFloat { big ? 40 : wide ? 168 : Typo.screenWidth - 160 }

    private var about: some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(person.nameAge, .heading, inset: inset)
            // Beruf und Absicht, wie im Steckbrief.
            Txt(person.about, .note, Palette.sub, inset: inset)
            Txt(T("quote", application.sentence), inset: inset).padding(.top, 8)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var answer: some View {
        if application.status == .pending {
            VStack(spacing: big ? 10 : 2) {
                Pill(T("mine.accept", person.firstName), height: 48, action: onAccept)
                    .accessibilityIdentifier("acceptButton")
                Pill(T("mine.decline"), big ? .second : .plain, height: 44) {
                    withAnimation { dating.decline(applicationID: application.id) }
                    Haptics.tick()
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                Txt(T(application.status == .accepted ? "state.agreed" : "mine.declined"), .note, Palette.sub)
                // Solange der Plan offen ist, lässt sich ein „Nein“ zurücknehmen.
                if application.status == .declined {
                    LinkButton(T("undo")) {
                        withAnimation { dating.undoDecline(applicationID: application.id, now: nav.now) }
                        Haptics.tick()
                    }
                    .accessibilityIdentifier("undoDecline")
                }
            }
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
                    Portrait(person: person, size: 168)
                    FlowLayout(spacing: 8) {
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
