import SwiftUI
import UIKit
import PhotoCore

/// Treffen (Verabredet-D5): das nächste Treffen groß mit Ortsbild, das Eingabefeld fest über der Menüleiste, darunter „Jemandem Bescheid geben“, die Rückmelde-Erinnerung und die
/// Absprache zu genau diesem Treffen. Selten Gebrauchtes (Absagen, Melden, Blockieren) steht im Drei-Punkte-Menü. Das
/// Gespräch öffnet sich nur mit Zusage und schließt 48 Std. nach dem Termin (SOLL.md P4, V3).
struct MeetingsView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @State private var selected: UUID?

    var body: some View {
        let now = nav.now
        let meetings = dating.visibleMeetings(now: now)
        let waiting = dating.myPendingApplications(now: now)
        let current = meetings.first { $0.id == selected } ?? meetings.first
        let others = meetings.filter { $0.id != current?.id }
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Color.clear.frame(height: 1).id("top")
                    if let current {
                        MeetingDetail(meeting: current)
                            .id(current.id)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(T("meetings.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                                .accessibilityAddTraits(.isHeader)
                            MoodPicture(motif: .cafe, light: .night).padding(.top, 4).padding(.bottom, 8)
                            Text(T("meetings.empty.title")).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                            Text(T("meetings.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true)
                            Button(T("meetings.empty.action")) { nav.tab = .plans }.buttonStyle(.block)
                        }
                        .padding(.top, 12)
                    }
                    if !others.isEmpty || !waiting.isEmpty {
                        SectionLine(text: T("meetings.more")).padding(.top, 32)
                        ForEach(others) { m in
                            Button {
                                selected = m.id
                                withAnimation { proxy.scrollTo("top", anchor: .top) }
                            } label: {
                                line(plan: dating.plan(m.planID), start: m.start, person: dating.person(m.partnerID),
                                     colors: meetingColors(m),
                                     status: m.status == .cancelled ? T("meeting.cancelled")
                                        : (m.start > now ? T("meeting.agreed") : T("meeting.closed")),
                                     state: m.status == .agreed && m.start > now ? .agreed : .closed)
                            }
                            .buttonStyle(.plain)
                            Hair()
                        }
                        ForEach(waiting) { a in
                            if let plan = dating.plan(a.planID) {
                                Button { nav.open(planID: plan.id) } label: {
                                    line(plan: plan, start: plan.start, person: dating.person(plan.ownerID),
                                         colors: dating.colors(for: plan),
                                         status: T("meeting.waiting"), state: .applied)
                                }
                                .buttonStyle(.plain)
                                Hair()
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let current, ChatRule.isOpen(current, now: now) {
                    ChatBar(meeting: current) {
                        // Beim Schreiben und nach dem Senden steht die letzte Nachricht über dem Feld.
                        withAnimation { proxy.scrollTo("chatEnd", anchor: .bottom) }
                    }
                    .id(current.id)
                }
            }
        }
        .clearStatusBar()
        .paperBackground()
    }

    private func meetingColors(_ meeting: Meeting) -> DuoColors {
        dating.plan(meeting.planID).map { dating.colors(for: $0) } ?? DuoColors(host: PersonTint.color(meeting.partnerID))
    }

    private func line(plan: DatePlan?, start: Date, person: Person?, colors: DuoColors, status: String, state: PlanState) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(plan?.what ?? T("meetings.title")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            Text([person?.nameAge, start.shortDayTime].compactMap { $0 }.joined(separator: " · "))
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            StateLabel(state: state, colors: colors, text: status).padding(.top, 3)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Ein Treffen mit Begleiter und Absprache: keine Kästen, offene Linien.
struct MeetingDetail: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.scenePhase) private var scenePhase
    let meeting: Meeting
    @State private var confirmCancel = false
    @State private var showSafety = false
    @State private var checkIn = false
    @State private var checkInBusy = false
    @State private var checkInNote: Companion.Outcome?

    var body: some View {
        let plan = dating.plan(meeting.planID)
        let partner = dating.person(meeting.partnerID)
        let now = nav.now
        let open = ChatRule.isOpen(meeting, now: now)
        let state: PlanState = meeting.status == .agreed && meeting.start > now ? .agreed : .closed
        let colors = plan.map { dating.colors(for: $0) } ?? DuoColors(host: PersonTint.color(meeting.partnerID))
        let status = meeting.status == .cancelled ? T("meeting.cancelled") : (meeting.start > now ? T("meeting.agreed") : T("meeting.closed"))
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                Text(T("meetings.title")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if let partner {
                    MoreMenu {
                        if meeting.status == .agreed, meeting.start > now {
                            Button(T("meeting.cancel.confirm"), systemImage: "xmark.circle", role: .destructive) { confirmCancel = true }
                        }
                        Button(T("safety.report.person", partner.firstName), systemImage: "flag", role: .destructive) { showSafety = true }
                    }
                    .padding(.trailing, -10)
                }
            }
            .padding(.top, 6)
            // Auch nach dem Treffen bleibt das Bild, wie es war; nur eine Absage nimmt die zweite Figur weg.
            PlanPicture(what: plan?.what ?? "", start: meeting.start, state: meeting.status == .agreed ? .agreed : .closed, colors: colors)
                .padding(.top, 4)
            DateStateLine(date: meeting.start.longDay, state: state, colors: colors, text: status).padding(.top, 14)
            Text(plan?.what ?? "").font(Typo.head(24, .title2)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 5)
            if let plan {
                Text(PlanText.line(plan, person: partner))
                    .font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            if partner?.isSample == true { NoteLine(text: T("sample.meeting")).padding(.top, 8) }

            if meeting.status == .agreed {
                companion(plan: plan, partner: partner).padding(.top, 16)
            }
            chat(partner: partner, open: open).padding(.top, 24)
        }
        .confirmationDialog(T("meeting.cancel.title"), isPresented: $confirmCancel, titleVisibility: .visible) {
            Button(T("meeting.cancel.confirm"), role: .destructive) {
                Companion.forget([meeting])
                dating.cancel(meetingID: meeting.id, now: .now)
                Haptics.success()
            }
            Button(T("common.back"), role: .cancel) {}
        } message: {
            Text(partner?.isSample == true ? T("meeting.cancel.sample") : T("meeting.cancel.message", partner?.firstName ?? ""))
        }
        .safetyDialog(isPresented: $showSafety, person: partner) {}
        .task { await syncCheckIn() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await syncCheckIn() } }
        }
    }

    /// Schalter = was das iPhone wirklich geplant hat (Mitteilungen können jederzeit entzogen werden).
    private func syncCheckIn() async {
        guard !checkInBusy else { return }
        checkIn = await Companion.isScheduled(meeting)
        if checkIn { checkInNote = nil }
    }

    /// Vertrauensperson (Teilen-Menü) und Rückmelde-Erinnerung als offene Zeilen.
    private func companion(plan: DatePlan?, partner: Person?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Hair()
            ShareLink(item: Companion.shareText(meeting: meeting, plan: plan, partner: partner)) {
                HStack(spacing: 12) {
                    Image(systemName: "square.and.arrow.up").font(.system(size: 17, weight: .medium)).frame(width: 24)
                    Text(T("meeting.share")).font(Typo.text(17, .medium, .body))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if CheckIn.shouldSchedule(meeting, now: .now) {
                Hair()
                Toggle(isOn: Binding(get: { checkIn }, set: { setCheckIn($0) })) {
                    HStack(spacing: 12) {
                        Image(systemName: "bell").font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.ink).frame(width: 24)
                        Text(T("meeting.checkin", CheckIn.date(for: meeting).timeText)).font(Typo.text(17, .regular, .body))
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .tint(Palette.accent)
                .disabled(checkInBusy)
                .frame(minHeight: 52)
            }
            if checkInNote == .denied {
                NoteLine(text: T("meeting.checkin.denied"))
                Button(T("common.openSettings")) { SystemSettings.open() }
                    .buttonStyle(.plain)
                    .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
            } else if checkInNote == .tooLate {
                NoteLine(text: T("meeting.checkin.late")).padding(.bottom, 12)
            }
            Hair()
        }
    }

    private func setCheckIn(_ on: Bool) {
        checkInBusy = true
        checkIn = on
        Task { @MainActor in
            let outcome = await Companion.set(on, for: meeting)
            checkIn = outcome == .on
            checkInNote = outcome == .denied || outcome == .tooLate ? outcome : nil
            checkInBusy = false
        }
    }

    /// Absprache: Nachrichten ohne Blasen (eigene in Grün, eingerückt), Hinweis. Das Eingabefeld ist `ChatBar`.
    private func chat(partner: Person?, open: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("chat.title")).font(Typo.head(20, .title3)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            if meeting.messages.isEmpty, open {
                NoteLine(text: T("chat.empty")).padding(.top, 14)
            }
            ForEach(meeting.messages) { message in
                messageView(message, partner: partner)
            }
            Color.clear.frame(height: 1).id("chatEnd")
            if open {
                if partner?.isSample == true, !meeting.messages.contains(where: { !$0.fromMe }) {
                    textButton(T("sample.replyButton")) { dating.addSampleReply(meetingID: meeting.id, now: .now) }
                }
                if ChatRule.canExtend(meeting, now: .now) && meeting.start < .now {
                    textButton(partner?.isSample == true ? T("chat.extend.sample") : T("chat.extend")) {
                        try? dating.requestExtension(meetingID: meeting.id, now: .now)
                    }
                }
                NoteLine(text: T("chat.note", ChatRule.hours(meeting), ChatRule.closesAt(meeting).shortDayTime)).padding(.top, 10)
            } else {
                NoteLine(text: meeting.status == .cancelled ? T("chat.closed.cancelled") : T("chat.closed.body", ChatRule.hours(meeting))).padding(.top, 14)
            }
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }

    private func messageView(_ message: ChatMessage, partner: Person?) -> some View {
        let who = message.fromMe ? T("chat.you") : (partner?.firstName ?? "")
        return VStack(alignment: .leading, spacing: 3) {
            Text(who + " · " + message.sentAt.timeText).font(Typo.small).foregroundStyle(Palette.sub)
            Text(message.text).font(Typo.text(17, .regular, .body))
                .foregroundStyle(message.fromMe ? Palette.accent : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, message.fromMe ? 36 : 0)
        .padding(.top, 16)
        .accessibilityElement(children: .combine)
    }
}

/// Eingabefeld fest über der Menüleiste, solange das Gespräch offen ist.
struct ChatBar: View {
    @Environment(ActiveDatingService.self) private var dating
    let meeting: Meeting
    let onActivity: () -> Void
    @FocusState private var focused: Bool
    @State private var draft = ""
    @State private var chatError: String?

    private var canSend: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let chatError {
                Text(chatError).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .bottom, spacing: 10) {
                TextField(T("chat.placeholder", dating.person(meeting.partnerID)?.firstName ?? ""), text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .font(Typo.text(16, .regular, .body))
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                    .focused($focused)
                    .onChange(of: focused) { _, on in
                        guard on else { return }
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 350_000_000)
                            onActivity()
                        }
                    }
                    .onChange(of: draft) { _, new in
                        if new.count > 1_000 { draft = String(new.prefix(1_000)) }
                        chatError = nil
                    }
                Button(action: send) {
                    Image(systemName: "arrow.up").font(.system(size: 17, weight: .bold))
                        .foregroundStyle(canSend ? Palette.onAccent : Palette.sub)
                        .frame(width: 44, height: 44)
                        .background(canSend ? Palette.accent : Palette.tint, in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(!canSend)
                .accessibilityLabel(T("chat.send"))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Palette.paper)
        .overlay(alignment: .top) { Hair() }
    }

    private func send() {
        do {
            try dating.send(draft, in: meeting.id, now: .now)
            draft = ""
            chatError = nil
            Task { @MainActor in onActivity() }
        } catch DatingError.textBlocked(let problem) {
            chatError = T(problem.messageKey)
        } catch {
            // Der Text bleibt stehen, damit nichts verloren geht.
            chatError = T("chat.error")
        }
    }
}

/// Öffnet die Seite dieser App in den iPhone-Einstellungen (Mitteilungen, Kamera).
enum SystemSettings {
    @MainActor
    static func open() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
