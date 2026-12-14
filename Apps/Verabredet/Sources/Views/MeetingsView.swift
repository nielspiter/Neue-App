import SwiftUI
import PhotoCore

/// Treffen (Platz 1 „Nächstes Treffen groß, Gespräch darunter“): Zeit groß, Knopfleiste Vertrauensperson · Absagen · Melden,
/// Rückmelde-Erinnerung, darunter das Gespräch zu genau diesem Treffen. Es öffnet sich nur mit Zusage und schließt 48 Std.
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
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("meetings.title")).font(Typo.head(40, .largeTitle)).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                        DoubleRule()
                        Text(T("meetings.empty.title")).font(Typo.head(24)).foregroundStyle(Palette.ink)
                        Text(T("meetings.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                        Button(T("meetings.empty.action")) { nav.tab = .plans }.buttonStyle(.block)
                    }
                    .padding(.top, 12)
                }
                let others = meetings.filter { $0.id != current?.id }
                if !others.isEmpty || !dating.myPendingApplications.isEmpty {
                    Hair(color: Palette.ink).padding(.top, 18)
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

/// Ein Treffen mit Begleiter und Gespräch.
struct MeetingDetail: View {
    @Environment(ActiveDatingService.self) private var dating
    let meeting: Meeting
    @State private var draft = ""
    @State private var confirmCancel = false
    @State private var showSafety = false
    @State private var checkIn = false

    var body: some View {
        let plan = dating.plan(meeting.planID)
        let partner = dating.person(meeting.partnerID)
        let open = ChatRule.isOpen(meeting, now: .now)
        return VStack(alignment: .leading, spacing: 0) {
            Kicker(text: meeting.status == .cancelled ? T("meeting.kicker.cancelled") : T("meeting.kicker"))
                .padding(.top, 12)
            HStack(alignment: .center, spacing: 12) {
                Text(meeting.start.timeText).font(Typo.mono(56, .largeTitle)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                VStack(alignment: .leading, spacing: 0) {
                    Text(meeting.start.weekdayLong).font(Typo.head(24))
                    Text(meeting.start.dayMonth).font(Typo.head(24))
                }
                .foregroundStyle(Palette.ink)
            }
            .accessibilityElement(children: .combine)
            Text(plan?.what ?? "").font(Typo.head(26, .title2)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let partner {
                HStack(spacing: 8) {
                    Silhouette(size: 22)
                    Text(T("meeting.with", partner.firstName, partner.age)).font(Typo.text(14, .regular, .subheadline))
                    if partner.verifiedAt != nil { VerifiedMark() }
                    Text("· \(plan?.district ?? "")").font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .foregroundStyle(Palette.ink)
                .padding(.top, 6)
            }

            if meeting.status == .agreed {
                actions(plan: plan, partner: partner)
                    .padding(.top, 12)
                checkInRow(partner: partner)
            }

            chat(partner: partner, open: open)
                .padding(.top, 14)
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

    /// Knopfleiste; bei großer Schrift oder langen Sprachen untereinander (Prüfer-Vorschlag).
    private func actions(plan: DatePlan?, partner: Person?) -> some View {
        let share = ShareLink(item: Companion.shareText(meeting: meeting, plan: plan, partner: partner)) {
            Label(T("meeting.share"), systemImage: "square.and.arrow.up")
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Palette.onAccent)
                .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        }
        let cancel = Button { confirmCancel = true } label: {
            Label(T("meeting.cancel"), systemImage: "xmark").frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Palette.ink)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        }
        let report = Button { showSafety = true } label: {
            Label(T("safety.report"), systemImage: "flag").frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Palette.ink)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        }
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) { share; cancel; report }
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 6) { share; HStack(spacing: 6) { cancel; report } }
            VStack(spacing: 6) { share; cancel; report }
        }
        .font(Typo.text(14, .bold, .subheadline))
        .labelStyle(.titleAndIcon)
        .buttonStyle(.plain)
    }

    private func checkInRow(partner: Person?) -> some View {
        Toggle(isOn: $checkIn) {
            Label(T("meeting.checkin", CheckIn.date(for: meeting).timeText), systemImage: "bell")
                .font(Typo.text(13, .regular, .footnote))
                .foregroundStyle(Palette.sub)
        }
        .tint(Palette.accent)
        .padding(.top, 8)
        .onChange(of: checkIn) { _, on in
            guard on != Companion.isOn(meeting) else { return }
            Task { await Companion.set(on, for: meeting, partnerName: partner?.firstName ?? "") }
        }
    }

    private func chat(partner: Person?, open: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label(T("chat.title"), systemImage: "bubble.left").font(Typo.text(14, .bold, .subheadline))
                Spacer()
                Text(open ? T("chat.closes", ChatRule.closesAt(meeting).shortDayTime) : T("chat.closed"))
                    .font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
            }
            .foregroundStyle(Palette.ink)
            .padding(12)
            Hair()
            VStack(alignment: .leading, spacing: 8) {
                if meeting.messages.isEmpty {
                    Text(T("chat.empty")).font(Typo.small).foregroundStyle(Palette.sub)
                }
                ForEach(meeting.messages) { message in
                    HStack {
                        if message.fromMe { Spacer(minLength: 40) }
                        Text(message.text)
                            .font(Typo.text(15, .regular, .body))
                            .foregroundStyle(Palette.ink)
                            .padding(10)
                            .background(message.fromMe ? Palette.tint : Palette.paper, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                            .accessibilityLabel(message.fromMe ? T("chat.me", message.text) : T("chat.them", partner?.firstName ?? "", message.text))
                        if !message.fromMe { Spacer(minLength: 40) }
                    }
                }
            }
            .padding(12)
            Hair()
            if open {
                HStack(spacing: 8) {
                    TextField(T("chat.placeholder", partner?.firstName ?? ""), text: $draft, axis: .vertical)
                        .lineLimit(1...4)
                        .font(Typo.text(15, .regular, .body))
                        .onChange(of: draft) { _, new in if new.count > 1_000 { draft = String(new.prefix(1_000)) } }
                    Button {
                        try? dating.send(draft, in: meeting.id, now: .now)
                        draft = ""
                    } label: {
                        Image(systemName: "arrow.up").font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Palette.onAccent)
                            .frame(width: 40, height: 40)
                            .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel(T("chat.send"))
                }
                .padding(12)
                if ChatRule.canExtend(meeting, now: .now) && meeting.start < .now {
                    Button(T("chat.extend")) {
                        try? dating.requestExtension(meetingID: meeting.id, now: .now)
                    }
                    .font(Typo.text(13, .medium, .footnote))
                    .foregroundStyle(Palette.accent)
                    .padding([.horizontal, .bottom], 12)
                }
            } else {
                Text(meeting.status == .cancelled ? T("chat.closed.cancelled") : T("chat.closed.body"))
                    .font(Typo.small).foregroundStyle(Palette.sub)
                    .padding(12)
            }
        }
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
    }
}
