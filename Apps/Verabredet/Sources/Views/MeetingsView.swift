import SwiftUI
import PhotoCore

/// Treffen (Platz 1 „Nächstes Treffen groß, Gespräch darunter“, Entwurf astra-4A): Zeit groß und leicht, Treffen-Begleiter
/// (Vertrauensperson, Rückmelde-Erinnerung) als zarte Fläche, darunter die Absprache zu genau diesem Treffen. Es öffnet sich nur mit Zusage und schließt 48 Std.
/// nach dem Termin (SOLL.md P4, V3).
struct MeetingsView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @State private var selected: UUID?

    var body: some View {
        let meetings = dating.visibleMeetings(now: .now)
        let current = meetings.first { $0.id == selected } ?? meetings.first
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let current {
                    MeetingDetail(meeting: current)
                        .id(current.id)
                } else {
                    BrandBar { EmptyView() }
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("meetings.title")).font(Typo.head(40, .largeTitle)).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                        DoubleRule()
                        Text(T("meetings.empty.title")).font(Typo.head(24)).foregroundStyle(Palette.ink)
                        Text(T("meetings.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                        Button(T("meetings.empty.action")) { nav.tab = .plans }.buttonStyle(.block)
                    }
                    .padding(.top, 22)
                }
                let others = meetings.filter { $0.id != current?.id }
                if !others.isEmpty || !dating.myPendingApplications.isEmpty {
                    Hair().padding(.top, 24)
                    Kicker(text: T("meetings.more")).padding(.top, 10)
                    ForEach(others) { m in
                        Button { selected = m.id } label: { meetingRow(m) }.buttonStyle(.plain)
                        Hair()
                    }
                    ForEach(dating.myPendingApplications) { a in
                        pendingRow(a)
                        Hair()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .paperBackground()
    }

    private func meetingRow(_ m: Meeting) -> some View {
        let plan = dating.plan(m.planID)
        let partner = dating.person(m.partnerID)
        return HStack(spacing: 8) {
            Text("\(m.start.weekdayShort) \(m.start.timeText)").font(Typo.mono(15, .body)).foregroundStyle(Palette.ink)
            Text("\(plan?.what ?? "") · \(partner?.firstName ?? "")").font(Typo.text(14, .regular, .subheadline))
                .foregroundStyle(Palette.ink).lineLimit(1)
            Spacer(minLength: 4)
            Text(m.status == .cancelled ? T("meeting.cancelled") : (ChatRule.isOpen(m, now: .now) ? T("meeting.agreed") : T("meeting.closed")))
                .font(Typo.text(12, .semibold, .caption)).foregroundStyle(m.status == .cancelled ? Palette.warn : Palette.sub)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private func pendingRow(_ a: PlanApplication) -> some View {
        let plan = dating.plan(a.planID)
        let owner = plan.flatMap { dating.person($0.ownerID) }
        return HStack(spacing: 8) {
            if let plan {
                Text("\(plan.start.weekdayShort) \(plan.start.timeText)").font(Typo.mono(15, .body)).foregroundStyle(Palette.ink)
                Text("\(plan.what) · \(owner?.firstName ?? "")").font(Typo.text(14, .regular, .subheadline))
                    .foregroundStyle(Palette.ink).lineLimit(1)
            }
            Spacer(minLength: 4)
            Label(T("meeting.waiting"), systemImage: "lock").font(Typo.text(12, .semibold, .caption)).foregroundStyle(Palette.sub)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("meeting.waiting.hint"))
    }
}

/// Ein Treffen mit Begleiter und Absprache (Grundstil „Doppelpunkt“, Entwurf astra-4A): keine Kästen, offene Linien,
/// nur der Treffen-Begleiter liegt auf einer zarten Fläche. Melden und Blockieren stehen gut lesbar unten.
struct MeetingDetail: View {
    @Environment(ActiveDatingService.self) private var dating
    let meeting: Meeting
    @State private var draft = ""
    @State private var confirmCancel = false
    @State private var showSafety = false
    @State private var checkIn = false

    private var canSend: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        let plan = dating.plan(meeting.planID)
        let partner = dating.person(meeting.partnerID)
        let open = ChatRule.isOpen(meeting, now: .now)
        return VStack(alignment: .leading, spacing: 0) {
            BrandBar {
                if meeting.status == .agreed {
                    Button(T("meeting.cancel.confirm")) { confirmCancel = true }
                        .buttonStyle(.plain)
                        .font(Typo.text(15, .medium, .subheadline))
                        .foregroundStyle(Palette.warn)
                }
            }
            if meeting.status == .cancelled {
                Kicker(text: T("meeting.kicker.cancelled"))
                    .padding(.top, 20)
            }
            timeBlock
                .padding(.top, meeting.status == .cancelled ? 4 : 22)
            Text(plan?.what ?? "").font(Typo.head(26, .title2)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 6)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    placeLine(plan)
                    Spacer(minLength: 8)
                    personLine(partner)
                }
                VStack(alignment: .leading, spacing: 6) {
                    placeLine(plan)
                    personLine(partner)
                }
            }
            .padding(.top, 8)

            if meeting.status == .agreed {
                companion(plan: plan, partner: partner)
                    .padding(.top, 22)
            }

            chat(partner: partner, open: open)
                .padding(.top, 26)

            if partner != nil {
                safetyRow
                    .padding(.top, 18)
            }
        }
        .confirmationDialog(T("meeting.cancel.title"), isPresented: $confirmCancel, titleVisibility: .visible) {
            Button(T("meeting.cancel.confirm"), role: .destructive) {
                dating.cancel(meetingID: meeting.id, now: .now)
                Reminders.cancel([CheckIn.id(for: meeting)])
                Haptics.success()
            }
            Button(T("common.back"), role: .cancel) {}
        } message: {
            Text(T("meeting.cancel.message", partner?.firstName ?? ""))
        }
        .safetyDialog(isPresented: $showSafety, person: partner) {}
        .onAppear { checkIn = Companion.isOn(meeting) }
    }

    /// Uhrzeit groß und leicht links, Wochentag und Datum rechtsbündig.
    private var timeBlock: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(meeting.start.timeText).font(Typo.mono(56, .largeTitle)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(meeting.start.weekdayLong)
                Text(meeting.start.dayMonth)
            }
            .font(Typo.text(17, .regular, .body))
            .foregroundStyle(Palette.sub)
            .multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func placeLine(_ plan: DatePlan?) -> some View {
        if let plan {
            Label("\(plan.district) · \(Durations.text(plan.durationMinutes))", systemImage: "mappin.and.ellipse")
                .font(Typo.text(15, .regular, .subheadline))
                .foregroundStyle(Palette.sub)
                .lineLimit(1)
        }
    }

    @ViewBuilder
    private func personLine(_ partner: Person?) -> some View {
        if let partner {
            HStack(spacing: 6) {
                Text("\(partner.firstName), \(partner.age)")
                    .font(Typo.text(15, .medium, .subheadline))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                if partner.verifiedAt != nil { VerifiedMark() }
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// Treffen-Begleiter: Vertrauensperson (Teilen-Menü) und Rückmelde-Erinnerung, in einfachen Worten erklärt.
    private func companion(plan: DatePlan?, partner: Person?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("meeting.companion")).font(Typo.head(17, .headline)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                ShareLink(item: Companion.shareText(meeting: meeting, plan: plan, partner: partner)) {
                    Label(T("meeting.share"), systemImage: "square.and.arrow.up")
                        .font(Typo.text(15, .semibold, .subheadline))
                        .foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.plain)
            }
            Toggle(isOn: $checkIn) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("meeting.checkin.title")).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                    Text(T("meeting.checkin", CheckIn.date(for: meeting).timeText))
                        .font(Typo.text(13, .regular, .footnote))
                        .foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(Palette.accent)
            .padding(.top, 14)
            .onChange(of: checkIn) { _, on in
                guard on != Companion.isOn(meeting) else { return }
                Task { await Companion.set(on, for: meeting, partnerName: partner?.firstName ?? "") }
            }
        }
        .padding(16)
        .background(Palette.tint, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
    }

    /// Absprache: Überschrift auf einer feinen Linie, Nachrichten ohne Blasen (eigene in Jade, eingerückt), Eingabe, Hinweis.
    private func chat(partner: Person?, open: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text(T("chat.title")).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Hair()
            }
            if meeting.messages.isEmpty {
                Text(T("chat.empty")).font(Typo.small).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }
            ForEach(meeting.messages) { message in
                messageView(message, partner: partner)
            }
            if open {
                HStack(alignment: .center, spacing: 12) {
                    TextField(T("chat.placeholder", partner?.firstName ?? ""), text: $draft, axis: .vertical)
                        .lineLimit(1...4)
                        .font(Typo.text(16, .regular, .body))
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(Palette.tint, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                        .onChange(of: draft) { _, new in if new.count > 1_000 { draft = String(new.prefix(1_000)) } }
                    Button(T("chat.send")) {
                        try? dating.send(draft, in: meeting.id, now: .now)
                        draft = ""
                    }
                    .buttonStyle(.plain)
                    .font(Typo.text(16, .semibold, .body))
                    .foregroundStyle(canSend ? Palette.accent : Palette.sub)
                    .disabled(!canSend)
                    .accessibilityLabel(T("chat.send"))
                }
                .padding(.top, 20)
                if ChatRule.canExtend(meeting, now: .now) && meeting.start < .now {
                    Button(T("chat.extend")) {
                        try? dating.requestExtension(meetingID: meeting.id, now: .now)
                    }
                    .buttonStyle(.plain)
                    .font(Typo.text(14, .medium, .footnote))
                    .foregroundStyle(Palette.accent)
                    .padding(.top, 12)
                }
                Text(T("chat.note", ChatRule.closesAt(meeting).shortDayTime))
                    .font(Typo.small).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            } else {
                Text(meeting.status == .cancelled ? T("chat.closed.cancelled") : T("chat.closed.body"))
                    .font(Typo.small).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }
        }
    }

    private func messageView(_ message: ChatMessage, partner: Person?) -> some View {
        let who = message.fromMe ? T("chat.you") : (partner?.firstName ?? "")
        let meta = who + " · " + message.sentAt.timeText
        return VStack(alignment: .leading, spacing: 3) {
            Text(meta).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
            Text(message.text).font(Typo.text(17, .regular, .body))
                .foregroundStyle(message.fromMe ? Palette.accent : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, message.fromMe ? 36 : 0)
        .padding(.top, 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(message.fromMe ? T("chat.me", message.text) : T("chat.them", partner?.firstName ?? "", message.text))
    }

    /// Melden und Blockieren: gut lesbar (Tinte, mit Zeichen), beide öffnen dieselbe Auswahl in höchstens zwei Tipps.
    private var safetyRow: some View {
        VStack(spacing: 0) {
            Hair()
            HStack {
                Button { showSafety = true } label: {
                    Label(T("safety.report"), systemImage: "flag")
                }
                Spacer(minLength: 12)
                Button { showSafety = true } label: {
                    Label(T("safety.block"), systemImage: "hand.raised")
                }
            }
            .buttonStyle(.plain)
            .font(Typo.text(15, .medium, .subheadline))
            .foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
            .padding(.top, 6)
        }
    }
}
