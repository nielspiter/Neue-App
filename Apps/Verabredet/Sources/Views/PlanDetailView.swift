import SwiftUI
import PhotoCore

/// Plan ansehen und anfragen (SOLL.md P3, V2): Ortsbild bis an den oberen Rand mit den zwei Kreisen, der Plan groß, darunter die Person
/// mit ihren drei Sätzen. Satzfeld (höchstens 200 Zeichen) und Knopf stehen fest am unteren Rand, bei sehr großer Schrift am Ende der
/// Seite. Der freie Platz bleibt gestrichelt, bis die Anfrage wirklich weg ist.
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
    @State private var showSentences = false
    @State private var withdrawing: PlanApplication?
    @State private var error: String?
    /// Das Bild ist nach oben weggerollt: Hinter den Knöpfen steht wieder der Seitengrund.
    @State private var covered = false
    @AppStorage(Prefs.rulesKey) private var rulesAccepted = false
    @FocusState private var focused: Bool

    private var plus: Bool { core.purchases.hasAccess }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if let plan = dating.plan(planID) {
                content(plan)
            } else {
                Txt(T("plan.gone"), .body, Palette.sub).padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .pushedPage(overPicture: !isLarge && dating.plan(planID) != nil, covered: covered) {
            if let plan = dating.plan(planID), !dating.isMine(plan), let owner = dating.person(plan.ownerID) {
                MoreMenu(onPicture: !isLarge && !covered) {
                    Button(T("safety.report.person", owner.firstName), systemImage: "flag", role: .destructive) { showSafety = true }
                }
            }
        }
        .paywallCover($showPaywall)
        .onAppear { if text.isEmpty { text = nav.applyDrafts[planID] ?? "" } }
        .onChange(of: text) { _, new in nav.applyDrafts[planID] = new.isEmpty ? nil : new }
        .sheet(isPresented: $showEdit) {
            ProfileEditView(profile: dating.me, hint: T("edit.needed"), needsIntent: true) { dating.saveBasics($0) }
        }
        .withdrawDialog($withdrawing)
    }

    private func content(_ plan: DatePlan) -> some View {
        let owner = dating.person(plan.ownerID)
        let mine = dating.isMine(plan)
        let application = mine ? nil : dating.myApplication(for: plan.id)
        let canApply = !mine && application == nil && plan.status == .open && plan.start > nav.now
        let writes = canApply && rulesAccepted && !dating.paused
        let answers = application.map { $0.status == .accepted || isWaiting($0, plan) } ?? false
        let hasFoot = !isLarge && (answers || (writes && owner != nil))
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !isLarge { picture(plan) }
                    VStack(alignment: .leading, spacing: 0) {
                        header(plan)
                        // Nach dem Anfragen zählt zuerst der Stand, dann die Person.
                        if let application { appliedBlock(application, plan: plan, owner: owner) }
                        if let owner, !mine { personBlock(owner).padding(.top, application == nil ? 20 : 28) }
                        if application == nil { middle(plan, canApply: canApply) }
                        if writes, isLarge, let owner {
                            VStack(alignment: .leading, spacing: 14) { sendBlock(plan, owner: owner) }.padding(.top, 34)
                        }
                    }
                    .padding(.horizontal, Palette.margin)
                }
                .padding(.bottom, 28)
            }
            .coordinateSpace(name: HeadPicture.space)
            .scrollDismissesKeyboard(.interactively)
            .scrollForScreenshots()
            // Das Bild reicht bis hinter Uhr und Batterie; bei sehr großer Schrift gibt es keins.
            .ignoresSafeArea(.container, edges: isLarge ? [] : .top)
            .modifier(ClearPictureTop())
            // Über dem Fuß endet der Text weich, nie mitten in einer Zeile an einer Kante.
            .overlay(alignment: .bottom) {
                if hasFoot { SoftEdge(edge: .bottom).frame(height: 28) }
            }
            if hasFoot {
                if writes, let owner {
                    BottomArea(line: false) { sendBlock(plan, owner: owner) }
                } else if let application {
                    BottomArea(line: false) { appliedButtons(application, plan: plan, owner: owner) }
                }
            }
        }
        .clearHomeBar(isLarge)
        .safetyDialog(isPresented: $showSafety, person: owner) { dismiss() }
    }

    /// Was zwischen der Person und dem Rand steht: eigener Plan, Pause oder die Hausregeln.
    @ViewBuilder
    private func middle(_ plan: DatePlan, canApply: Bool) -> some View {
        if dating.isMine(plan) {
            Txt(T("plan.mine"), .body, Palette.sub).padding(.top, 16)
            Pill(T("plan.mine.open"), .second) { nav.weekPath = []; nav.tab = .mine }.padding(.top, 14)
        } else if !canApply {
            Txt(T("plan.closed"), .body, Palette.sub).padding(.top, 20)
        } else if dating.paused {
            PausedBanner()
        } else if !rulesAccepted {
            HouseRulesCard().padding(.top, 30)
        }
    }

    /// Das Bild über die ganze Breite.
    private func picture(_ plan: DatePlan) -> some View {
        let seats = dating.seats(for: plan)
        return HeadPicture(motif: .of(plan.what), light: .of(plan.start, calendar: plan.calendar), left: seats.left, right: seats.right,
                           state: dating.state(of: plan, now: nav.now), covered: $covered)
    }

    private func header(_ plan: DatePlan) -> some View {
        let parts = PlanText.parts(plan.what)
        let seats = dating.seats(for: plan)
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge {
                DuoCircles(left: seats.left, right: seats.right, state: dating.state(of: plan, now: nav.now), size: 128).padding(.top, 6)
            }
            Txt(parts.title, .title)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 16)
            if let rest = parts.rest { Txt(rest, .note, Palette.sub).padding(.top, 2) }
            if isLarge {
                // Jede Angabe für sich: So steht nie ein „·“ allein am Ende einer Zeile.
                Txt(plan.local.weekdayStart).padding(.top, 10)
                Txt(plan.local.dayAndMonth)
                Txt(plan.local.timeText)
                Txt(plan.district, .note, Palette.sub).padding(.top, 8)
                Txt(Durations.text(plan.durationMinutes), .note, Palette.sub).padding(.top, 2)
            } else {
                Txt(plan.local.longDay + ", " + plan.local.timeText).padding(.top, 4)
                PairLine(first: plan.district, second: Durations.text(plan.durationMinutes)).padding(.top, 1)
            }
            if let note = Cities.city(plan.cityID).timeNote(at: plan.start) { Txt(note, .note, Palette.sub).padding(.top, 1) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func personBlock(_ owner: Person) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: 8) {
                Txt(owner.nameAge, .heading).accessibilityAddTraits(.isHeader)
                if !owner.isSample { PersonMark(person: owner) }
            }
            if isLarge, !showSentences {
                Pill(T("plan.sentences.show"), .second) { withAnimation { showSentences = true } }.padding(.top, 16)
            } else {
                if let prompt = ProfilePrompt(sentences: owner.sentences) {
                    PromptLines(name: owner.firstName, prompt: prompt).padding(.top, 6)
                    if !prompt.rest.isEmpty { Txt(prompt.rest).padding(.top, 8) }
                }
            }
            Txt(owner.about, .note, Palette.sub).padding(.top, 6)
            // Ehrlich, bevor man schreibt: Hier liest niemand mit. Nach dem Senden sagt es auch der Stand der Anfrage.
            if owner.isSample { Txt(T("sample.person"), .foot, Palette.sub).padding(.top, 4) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Satz und Knopf

    @ViewBuilder
    private func sendBlock(_ plan: DatePlan, owner: Person) -> some View {
        let left = dating.applicationsLeft(plus: plus, now: nav.now)
        if left > 0 {
            applyField(plan, owner: owner, left: left)
        } else if plus || !AppRecipe.sellsPlus {
            Pill(T("apply.none")) {}.disabled(true)
            FootLine(text: T("apply.none.monday"), centered: !isLarge)
        } else {
            Pill(T("apply.morePlus")) { showPaywall = true }
            FootLine(text: T("apply.none.monday"), centered: !isLarge)
        }
    }

    /// Feld und Knopf, klar getrennt: Der Knopf bleibt grau und gesperrt, bis ein Satz dasteht. Solange das Feld leer ist, stehen
    /// Satzanfänge darüber, danach, an wen der Satz geht. Die kleine Zeile unten sagt, was zuerst kommt, und mit fertigem Satz, wie viele
    /// Anfragen noch frei sind.
    private func applyField(_ plan: DatePlan, owner: Person, left: Int) -> some View {
        let ready = ApplicationText.isValid(text)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                clashNote(plan)
                if text.isEmpty { starters } else { Txt(T("apply.label", owner.firstName), .note, weight: .semibold) }
                sentenceField(owner)
                if text.count > ApplicationText.limit / 2 {
                    Txt(T("apply.count.a11y", text.count, ApplicationText.limit), .foot,
                        text.count >= ApplicationText.limit ? Palette.warn : Palette.sub)
                }
                if let error { Txt(error, .note, Palette.warn, weight: .medium) }
            }
            Pill(T("apply.send")) { send(plan) }
                .disabled(!ready)
                .accessibilityHint(ready ? "" : T("apply.first"))
                .accessibilityIdentifier("applyButton")
                .padding(.top, 14)
            FootLine(text: ready ? P("apply.left", left) : T("apply.first"), centered: !isLarge).padding(.top, 9)
        }
    }

    /// Vor der Anfrage und vor der Zusage: Zu dieser Zeit steht schon ein anderes Treffen.
    @ViewBuilder
    private func clashNote(_ plan: DatePlan) -> some View {
        if let note = dating.clashNote(for: plan, now: nav.now) {
            Txt(note, .note, weight: .medium).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func sentenceField(_ owner: Person) -> some View {
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        return TextField(T("apply.label", owner.firstName), text: $text, prompt: fieldPrompt(T("apply.prompt", owner.firstName)), axis: .vertical)
            .lineLimit(1...5)
            .fieldFont()
            .foregroundStyle(Palette.ink)
            .tint(Palette.accent)
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .frame(minHeight: 60)
            .background(Palette.paper, in: shape)
            .overlay { shape.strokeBorder(focused || !text.isEmpty ? Palette.accent : Palette.ring, lineWidth: 1.5) }
            .contentShape(shape)
            // Ein Tipp irgendwo in den Rahmen setzt den Cursor ins Feld.
            .onTapGesture { focused = true }
            .focused($focused)
            .submitLabel(.done)
            .accessibilityHint(T("apply.placeholder"))
            .accessibilityIdentifier("applyField")
            .onChange(of: text) { _, new in
                // Zeilenumbruch auf der Tastatur heißt hier „fertig“.
                if new.contains("\n") { focused = false }
                let limited = ApplicationText.limited(new)
                if limited != new { text = limited }
                error = nil
            }
    }

    /// Satzanfänge, solange das Feld leer ist: Ein Tipp schreibt den Anfang und setzt den Cursor dahinter.
    @ViewBuilder
    private var starters: some View {
        if isLarge {
            VStack(alignment: .leading, spacing: 10) { starterChips(ApplicationText.starterKeys) }
        } else {
            // Immer eine Zeile: In langen Sprachen wischt man seitlich, der Text darüber behält seinen Platz.
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) { starterChips(ApplicationText.shortStarterKeys) }.fixedSize()
            }
            .contentMargins(.horizontal, Palette.margin, for: .scrollContent)
            .padding(.horizontal, -Palette.margin)
        }
    }

    private func starterChips(_ keys: [String]) -> some View {
        ForEach(keys, id: \.self) { key in
            Chip(title: T(key) + " …") {
                text = T(key) + " "
                focused = true
            }
        }
    }

    // MARK: Schon angefragt

    private func appliedBlock(_ application: PlanApplication, plan: DatePlan, owner: Person?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Heading(T("apply.yours"))
            Txt(T("quote", application.sentence)).padding(.top, 8)
            Txt(statusText(application, plan: plan, owner: owner), .note, Palette.sub).padding(.top, 8)
            Txt(T("apply.sent.kicker", application.sentAt.shortDayTime), .foot, Palette.sub).padding(.top, 4)
            if isLarge {
                VStack(spacing: 10) { appliedButtons(application, plan: plan, owner: owner) }.padding(.top, 18)
            }
            if let error { Txt(error, .note, Palette.warn, weight: .medium).padding(.top, 10) }
        }
        .padding(.top, 24)
    }

    private func isWaiting(_ application: PlanApplication, _ plan: DatePlan) -> Bool {
        application.status == .pending && plan.start > nav.now
    }

    /// Stehen fest am unteren Rand, bei sehr großer Schrift unter dem Stand der Anfrage.
    @ViewBuilder
    private func appliedButtons(_ application: PlanApplication, plan: DatePlan, owner: Person?) -> some View {
        if application.status == .accepted {
            Pill(T("apply.toMeeting")) { nav.showMeeting(of: plan, in: dating) }
        }
        if isWaiting(application, plan) {
            let sample = owner?.isSample == true
            clashNote(plan)
            if sample {
                Pill(T("sample.acceptance")) { showSampleAcceptance(application) }
                    .accessibilityIdentifier("sampleAcceptance")
            }
            Pill(T("apply.withdraw"), sample && !isLarge ? .plain : .second, height: sample && !isLarge ? 44 : 54) { withdrawing = application }
        }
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

    // MARK: Abläufe

    private func send(_ plan: DatePlan) {
        guard ApplicationText.isValid(text) else {
            // Es fehlt noch der Satz: Cursor hinein.
            if !text.isEmpty { error = T("apply.error") }
            focused = true
            return
        }
        do {
            try dating.apply(to: plan.id, sentence: text, plus: plus, now: nav.now)
            Haptics.success()
            focused = false
            error = nil
            text = ""
        } catch DatingError.quotaReached {
            if AppRecipe.sellsPlus { showPaywall = true } else { error = T("apply.none") }
        } catch DatingError.profileIncomplete, DatingError.notAdult {
            // Der Satz bleibt stehen; nach dem Sichern reicht ein Tipp auf den Knopf.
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
            let meeting = try dating.addSampleAcceptance(applicationID: application.id, now: nav.now)
            nav.agreed = AppNav.Agreed(id: meeting.id)
        } catch {
            self.error = T("propose.error")
        }
    }
}

/// Melden oder Blockieren in höchstens drei Tipps (Apple 1.2): Menü, „melden oder blockieren“, dann der Grund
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
