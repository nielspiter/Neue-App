import SwiftUI
import PhotoCore

/// Plan ansehen + Bewerben (Platz 1 „Aushang mit einem Satz“): große Uhrzeit, Faktentabelle, Person klein,
/// ein Satzfeld (höchstens 200 Zeichen) und ein Knopf mit Restkontingent (SOLL.md P3, V2).
struct PlanDetailView: View {
    let planID: UUID
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var showSafety = false
    @State private var showPaywall = false
    @State private var showSentences = false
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
            }
        }
        .paperBackground()
        .navigationBarTitleDisplayMode(.inline)
        .paywallCover($showPaywall)
    }

    private func content(_ plan: DatePlan) -> some View {
        let owner = dating.person(plan.ownerID)
        let mine = dating.isMine(plan)
        let application = dating.myApplication(for: plan.id)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(plan)
                VStack(alignment: .leading, spacing: 0) {
                    if let owner, !mine {
                        personBlock(owner)
                        Hair()
                    }

                    if mine {
                        Text(T("plan.mine")).font(Typo.body).foregroundStyle(Palette.sub).padding(.top, 16)
                        Button(T("plan.mine.open")) { nav.tab = .mine; dismiss() }
                            .buttonStyle(.blockOutline).padding(.top, 10)
                    } else if let application {
                        appliedBlock(application, owner: owner)
                    } else if owner != nil, !rulesAccepted {
                        HouseRulesCard().padding(.top, 16)
                    } else if let owner {
                        applyField(owner)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            if !mine, application == nil, let owner {
                sendBar(plan, owner: owner)
            }
        }
        .toolbar {
            if !mine, owner != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSafety = true } label: {
                        Label(T("safety.report"), systemImage: "flag")
                            .labelStyle(.titleAndIcon)
                            .font(Typo.text(14, .medium, .subheadline))
                    }
                    .foregroundStyle(Palette.ink)
                }
            }
        }
        .safetyDialog(isPresented: $showSafety, person: owner) { dismiss() }
    }

    /// Platz 1 „1B“ (Abstimmung v2, Claude blind 23:20): der Plan als Titel in einer getönten Fläche, darunter Uhrzeit,
    /// Stadtteil und Dauer in einer Zeile. Alternative 1A (große Uhrzeit wie früher) liegt als Bild in entwuerfe/v2/astra/screens.
    private func header(_ plan: DatePlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(plan.start.longDay, systemImage: "cup.and.saucer")
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            Text(plan.what).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            (Text(plan.start.timeText).font(Typo.text(16, .bold, .subheadline)).foregroundColor(Palette.ink)
             + Text("  ·  \(plan.district)  ·  \(Durations.text(plan.durationMinutes))")
                .font(Typo.text(15, .regular, .subheadline)).foregroundColor(Palette.sub))
                .accessibilityLabel("\(plan.start.shortDayTime), \(plan.district), \(Cities.city(plan.cityID).name)")
            Text("\(T("fact.place.value")) · \(T("fact.duration.value", Durations.text(plan.durationMinutes)))")
                .font(Typo.small).foregroundStyle(Palette.sub)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 18)
        .background(Palette.tint)
    }

    private func personBlock(_ owner: Person) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 10) {
                Silhouette(size: 40)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 4) {
                        Text("\(owner.firstName), \(owner.age)").font(Typo.text(15, .bold, .subheadline))
                        Text("· \(owner.job) · \(T(owner.intent.titleKey))").font(Typo.text(14, .regular, .subheadline))
                            .foregroundStyle(Palette.sub).lineLimit(2)
                    }
                    .foregroundStyle(Palette.ink)
                    HStack(spacing: 6) {
                        if let date = owner.verifiedAt { VerifiedMark(date: date) }
                        Button(showSentences ? T("plan.sentences.hide") : T("plan.sentences.show")) {
                            withAnimation(.easeInOut(duration: 0.2)) { showSentences.toggle() }
                        }
                        .font(Typo.text(13, .medium, .footnote))
                        .foregroundStyle(Palette.sub)
                    }
                }
            }
            if showSentences {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(owner.sentences.enumerated()), id: \.offset) { i, sentence in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(i + 1)").font(Typo.mono(13, .footnote)).foregroundStyle(Palette.sub)
                            Text(sentence).font(Typo.text(15, .regular, .body)).foregroundStyle(Palette.ink)
                        }
                    }
                }
                .padding(.leading, 50)
            }
        }
        .padding(.vertical, 12)
    }

    private func applyField(_ owner: Person) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(T("apply.label", owner.firstName)).font(Typo.text(14, .bold, .subheadline)).foregroundStyle(Palette.ink)
                Spacer()
                Text("\(text.count) / \(ApplicationText.limit)").font(Typo.mono(13, .footnote))
                    .foregroundStyle(text.count >= ApplicationText.limit ? Palette.warn : Palette.ink)
                    .accessibilityLabel(T("apply.count.a11y", text.count, ApplicationText.limit))
            }
            TextField(T("apply.placeholder"), text: $text, axis: .vertical)
                .lineLimit(3...6)
                .font(Typo.text(17, .regular, .body))
                .foregroundStyle(Palette.ink)
                .padding(12)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                .focused($focused)
                .submitLabel(.done)
                .onChange(of: text) { _, new in
                    let limited = ApplicationText.limited(new)
                    if limited != new { text = limited }
                }
            if text.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(["apply.start1", "apply.start2", "apply.start3"], id: \.self) { key in
                        WordChip(title: T(key)) {
                            text = T(key) + " "
                            focused = true
                        }
                    }
                }
            }
            if let error {
                Text(error).font(Typo.small).foregroundStyle(Palette.warn)
            }
        }
        .padding(.top, 6)
    }

    private func appliedBlock(_ application: PlanApplication, owner: Person?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Kicker(text: T("apply.sent.kicker", application.sentAt.shortDayTime))
            Text("„\(application.sentence)“").font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
            Text(statusText(application, owner: owner)).font(Typo.body).foregroundStyle(Palette.sub)
            if application.status == .accepted {
                Button(T("apply.toMeeting")) { nav.tab = .meetings; dismiss() }.buttonStyle(.block)
            }
        }
        .padding(.top, 12)
    }

    private func statusText(_ a: PlanApplication, owner: Person?) -> String {
        let name = owner?.firstName ?? ""
        switch a.status {
        case .pending: return T("apply.status.pending", name)
        case .accepted: return T("apply.status.accepted", name)
        case .declined: return T("apply.status.declined", name)
        }
    }

    private func sendBar(_ plan: DatePlan, owner: Person) -> some View {
        let left = dating.applicationsLeft(plus: plus, now: .now)
        return VStack(alignment: .leading, spacing: 6) {
            Button {
                send(plan)
            } label: {
                Text(left > 0 ? T("apply.send") : T("apply.morePlus")).frame(maxWidth: .infinity)
            }
            .buttonStyle(.block)
            .disabled(left > 0 && !ApplicationText.isValid(text))
            .opacity(left > 0 && !ApplicationText.isValid(text) ? 0.5 : 1)
            HStack(alignment: .firstTextBaseline) {
                Text(T("apply.quota.label")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                Spacer(minLength: 8)
                Text("\(left)").font(Typo.text(22, .semibold, .title3)).monospacedDigit().foregroundStyle(Palette.accent)
            }
            .accessibilityElement(children: .combine)
            Text(T("apply.note", owner.firstName)).font(Typo.small).foregroundStyle(Palette.sub)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Palette.paper)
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
        } catch {
            self.error = T("apply.error")
        }
    }
}

/// Melden oder Blockieren in höchstens zwei Tipps (Apple 1.2): Tipp 1 öffnet die Auswahl, Tipp 2 ist der Grund
/// (Melden blendet die Person zugleich aus) oder „Nur blockieren“.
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
                        dating.report(personID: person.id, reason: reason, now: .now)
                        Haptics.success()
                        onDone()
                    }
                }
                Button(T("safety.blockOnly"), role: .destructive) {
                    dating.block(personID: person.id)
                    Haptics.success()
                    onDone()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("safety.message"))
        }
    }
}

extension View {
    func safetyDialog(isPresented: Binding<Bool>, person: Person?, onDone: @escaping () -> Void) -> some View {
        modifier(SafetyDialog(isPresented: isPresented, person: person, onDone: onDone))
    }
}
