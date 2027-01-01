import SwiftUI
import UIKit
import PhotoCore

/// Treffen: das nächste Treffen groß mit Tag und Uhrzeit in der Überschrift, darunter die letzte Nachricht und „Mara schreiben“ (der Verlauf
/// hat eine eigene Seite), dann der Satz zur Sicherheit mit „Jemandem Bescheid geben“ und der Rückmelde-Erinnerung. Am Tag des Treffens
/// steht dieser Block direkt unter dem Treffen, dazu die Restzeit. Absagen und Melden stehen im Drei-Punkte-Menü. Ein Gespräch gibt es nur
/// mit Zusage; es schließt 48 Std. nach dem Termin (SOLL.md P4, V3).
struct MeetingsView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav

    var body: some View {
        @Bindable var nav = nav
        let meetings = dating.visibleMeetings(now: nav.now)
        let current = meetings.first { $0.id == nav.shownMeeting } ?? meetings.first
        NavigationStack(path: $nav.meetPath) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Color.clear.frame(height: 0).id("top")
                        SaveNotice()
                        if let current {
                            MeetingDetail(meeting: current).id(current.id)
                            others(meetings.filter { $0.id != current.id }) { id in
                                nav.shownMeeting = id
                                withAnimation { proxy.scrollTo("top", anchor: .top) }
                            }
                        } else {
                            NoMeetings()
                        }
                    }
                    .padding(.horizontal, Palette.margin)
                    .padding(.bottom, 24)
                }
                .scrollForScreenshots()
            }
            .clearStatusBar()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in ChatView(meetingID: id) }
        }
        .tint(Palette.ink)
        // Beim nächsten Besuch steht wieder das nächste Treffen oben.
        .onDisappear { nav.shownMeeting = nil }
    }

    @ViewBuilder
    private func others(_ list: [Meeting], open: @escaping (UUID) -> Void) -> some View {
        if !list.isEmpty {
            Heading(T("meetings.more")).padding(.top, 30)
            ForEach(list) { meeting in
                Button { open(meeting.id) } label: { row(meeting) }.buttonStyle(.plain)
            }
        }
    }

    private func row(_ meeting: Meeting) -> some View {
        let plan = dating.plan(meeting.planID)
        let person = dating.person(meeting.partnerID)
        let status = MeetingText.status(meeting, now: nav.now)
        let calendar = dating.calendar(of: meeting)
        return DuoRow(motif: .of(plan?.what ?? ""), light: .of(meeting.start, calendar: calendar), front: person.map(Seat.person) ?? .nobody,
                      second: .seat(meeting.status == .agreed ? .agreed : .closed),
                      when: PlanText.when(meeting.start, now: nav.now, calendar: calendar),
                      status: status, title: plan.map { PlanText.title($0.what) } ?? T("tab.meetings"),
                      line: person.map { T("week.with", $0.nameAge) } ?? "")
    }
}

enum MeetingText {
    static func status(_ meeting: Meeting, now: Date) -> String {
        if meeting.status == .cancelled { return T("meeting.cancelled") }
        return meeting.start > now ? T("state.agreed") : T("mine.sent.past")
    }

    /// „Samstag mit Mara“, weiter weg oder vorbei „30. Jan. mit Mara“
    static func title(_ meeting: Meeting, name: String, now: Date, calendar: Calendar) -> String {
        let local = meeting.start.at(calendar)
        let day = PlanText.isThisWeek(meeting.start, now: now, calendar: calendar) ? local.weekdayStart : local.dayMonth
        return T("meeting.title", day, name)
    }

    /// „Samstag 11:00 mit Mara“, am Tag selbst „Heute 11:00 mit Mara“. Bricht die Zeile um, bleibt „mit Mara“ zusammen.
    static func titleWithTime(_ meeting: Meeting, name: String, now: Date, calendar: Calendar) -> String {
        let text = T("meeting.title", PlanText.dayTime(meeting.start, now: now, calendar: calendar), name)
        guard !name.isEmpty else { return text }
        return text.replacingOccurrences(of: " " + name, with: "\u{00A0}" + name)
    }

    /// „Das Treffen mit Mara ist abgesagt“; ohne bekannte Person „Das Treffen ist abgesagt“.
    static func cancelledTitle(name: String?) -> String {
        guard let name, !name.isEmpty else { return T("meeting.off.title.short") }
        return T("meeting.off.title", name)
    }

    /// Was verabredet war: „Samstag 11:00, Flohmarkt am Naschmarkt“
    static func was(_ meeting: Meeting, what: String?, now: Date, calendar: Calendar) -> String {
        let day = PlanText.dayTime(meeting.start, now: now, calendar: calendar)
        let title = PlanText.title(what ?? "")
        return title.isEmpty ? day : day + ", " + title
    }

    /// Das zugesagte Treffen ist heute (in der Stadt des Treffens) und noch nicht vorbei: Dann zählt zuerst, dass jemand Bescheid weiß.
    static func isMeetingDay(_ meeting: Meeting, now: Date, calendar: Calendar) -> Bool {
        meeting.status == .agreed && calendar.isDate(meeting.start, inSameDayAs: now) && CheckIn.shouldSchedule(meeting, now: now)
    }

    /// „Noch 1 Std. 19 Min.“, auf die nächste Minute aufgerundet; ab dem Beginn nichts mehr.
    static func remaining(until start: Date, now: Date) -> String? {
        let seconds = start.timeIntervalSince(now)
        guard seconds > 0 else { return nil }
        let minutes = Int((seconds / 60).rounded(.up))
        var parts: [String] = []
        if minutes >= 60 { parts.append(T("duration.hours", minutes / 60)) }
        if minutes % 60 > 0 { parts.append(T("duration.minutes", minutes % 60)) }
        return T("meeting.left", parts.joined(separator: " "))
    }

    /// „gestern 18:24“, älter „Mo., 11. Jan., 18:24“
    static func stamp(_ date: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        calendar.isDate(date, inSameDayAs: now) || calendar.isDate(date, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: now) ?? now)
            ? date.at(calendar).relativeDay(to: now) + " " + date.at(calendar).timeText : date.at(calendar).shortDayTime
    }
}

/// Noch kein Treffen.
private struct NoMeetings: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("tab.meetings"))
            DuoPicture(motif: .cafe, light: .dusk, left: .me, right: .nobody, state: .free, height: 200, spoken: false)
                .padding(.top, 6)
            Txt(T("meetings.empty.title"), .heading).padding(.top, 20).accessibilityAddTraits(.isHeader)
            Txt(T("meetings.empty.body")).padding(.top, 6)
            Pill(T("meetings.empty.action")) { nav.tab = .plans }.padding(.top, 26)
            Pill(T("meetings.empty.propose"), .second) { nav.showPropose = true }.padding(.top, 10)
        }
    }
}

/// Ein Treffen mit Begleiter.
struct MeetingDetail: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    let meeting: Meeting
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var confirmCancel = false
    @State private var showSafety = false
    @State private var checkIn = false
    @State private var checkInBusy = false
    @State private var checkInNote: Companion.Outcome?

    private var partner: Person? { dating.person(meeting.partnerID) }
    private var plan: DatePlan? { dating.plan(meeting.planID) }

    var body: some View {
        let partner = self.partner
        let isToday = MeetingText.isMeetingDay(meeting, now: nav.now, calendar: dating.calendar(of: meeting))
        VStack(alignment: .leading, spacing: 0) {
            if meeting.status == .cancelled, LookVariant.shown(lookRaw) == .bold {
                cancelled(partner)
            } else {
                PageTitle(text: MeetingText.titleWithTime(meeting, name: partner?.firstName ?? "", now: nav.now, calendar: dating.calendar(of: meeting))) {
                    if let partner { menu(partner) }
                }
                if partner?.isSample == true { Txt(T("sample.meeting"), .note).padding(.top, 2) }
                if isToday { countdown }
                facts(partner)
                if isToday { todayCompanion(partner).padding(.top, 16) }
                if ChatRule.isOpen(meeting, now: nav.now) {
                    if let last = meeting.messages.last {
                        lastMessage(last, partner).padding(.top, 16)
                    } else {
                        Txt(T("chat.empty"), .note, Palette.sub).padding(.top, 14)
                    }
                    Pill(T("chat.write", partner?.firstName ?? "")) { nav.meetPath = [meeting.id] }
                        .accessibilityIdentifier("openChat")
                        .padding(.top, 16)
                        .padding(.bottom, 10)
                } else {
                    Hair().padding(.top, 14)
                    chatRow(partner)
                }
                if meeting.status == .agreed, !isToday { companion(partner) }
            }
        }
        .confirmationDialog(T("meeting.cancel.title"), isPresented: $confirmCancel, titleVisibility: .visible) {
            Button(T("meeting.cancel.confirm"), role: .destructive) {
                Companion.forget([meeting])
                dating.cancel(meetingID: meeting.id, now: nav.now)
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

    /// Abgesagt (neue Gestaltung): Das steht als Erstes in der Überschrift, der alte Termin nur noch durchgestrichen. Dann, wie es weitergeht.
    @ViewBuilder
    private func cancelled(_ partner: Person?) -> some View {
        let calendar = dating.calendar(of: meeting)
        let was = MeetingText.was(meeting, what: plan?.what, now: nav.now, calendar: calendar)
        PageTitle(text: MeetingText.cancelledTitle(name: partner?.firstName)) {
            if let partner { menu(partner) }
        }
        if partner?.isSample == true { Txt(T("sample.meeting"), .note).padding(.top, 2) }
        // Auf dem kleinen iPhone niedriger, damit „Pläne ansehen“ im ersten Bild steht.
        DuoPicture(motif: .of(plan?.what ?? ""), light: .of(meeting.start, calendar: calendar), left: partner.map(Seat.person) ?? .nobody, right: .me,
                   state: .closed, height: Typo.screenHeight < 700 ? 128 : 186, onPicture: true)
            .padding(.top, 10)
        Txt(was, .body, Palette.sub)
            .strikethrough(true)
            .accessibilityLabel(T("meeting.cancelled") + ": " + was)
            .padding(.top, 14)
        Txt(T("meeting.off.body")).padding(.top, 6)
        Pill(T("meetings.empty.action")) { nav.tab = .plans }.padding(.top, 20)
        Pill(T("meetings.empty.propose"), .second) { nav.showPropose = true }.padding(.top, 10).padding(.bottom, 12)
        if meeting.start > nav.now {
            ShareLink(item: Companion.cancelText(meeting: meeting, plan: plan, partner: partner)) {
                ListRow(title: T("meeting.off.tell"), detail: T("meeting.off.tell.detail"), icon: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
        }
        chatRow(partner)
    }

    /// Absagen steht zuerst; davor kommt immer eine Rückfrage.
    private func menu(_ partner: Person) -> some View {
        MoreMenu {
            if meeting.status == .agreed, meeting.start > nav.now {
                Button(T("meeting.cancel.confirm"), systemImage: "calendar.badge.minus", role: .destructive) { confirmCancel = true }
            }
            Button(T("safety.report.person", partner.firstName), systemImage: "flag", role: .destructive) { showSafety = true }
        }
    }

    /// Restzeit am Tag des Treffens; läuft von selbst weiter.
    private var countdown: some View {
        TimelineView(.periodic(from: .now, by: 30)) { _ in
            if let left = MeetingText.remaining(until: meeting.start, now: nav.clock()) {
                Txt(left, .lead, Palette.accent, weight: .semibold).padding(.top, 6)
            }
        }
    }

    /// Bild, Titel, Ort und Dauer. Tag und Uhrzeit stehen in der Überschrift.
    @ViewBuilder
    private func facts(_ partner: Person?) -> some View {
        let parts = PlanText.parts(plan?.what ?? "")
        // Auch nach dem Treffen bleiben beide Kreise voll; nur eine Absage nimmt den zweiten weg.
        DuoPicture(motif: .of(plan?.what ?? ""), light: .of(meeting.start, calendar: dating.calendar(of: meeting)), left: partner.map(Seat.person) ?? .nobody, right: .me,
                   state: meeting.status == .agreed ? .agreed : .closed, height: 186, onPicture: true)
            .padding(.top, 10)
        Txt(parts.title, .plan).padding(.top, 14).accessibilityAddTraits(.isHeader)
        if let plan {
            if typeSize.isAccessibilitySize {
                if let rest = parts.rest { Txt(rest, .note, Palette.sub).padding(.top, 1) }
                Txt(plan.district, .note, Palette.sub).padding(.top, 6)
                Txt(Durations.text(plan.durationMinutes), .note, Palette.sub).padding(.top, 2)
            } else {
                whereLine(plan, rest: parts.rest).padding(.top, 1)
            }
            if let note = Cities.city(plan.cityID).timeNote(at: meeting.start) { Txt(note, .note, Palette.sub).padding(.top, 1) }
        }
        if meeting.status == .cancelled || meeting.start <= nav.now {
            Txt(MeetingText.status(meeting, now: nav.now), .note, weight: .semibold).padding(.top, 6)
        }
    }

    /// Was danach kommt, Ort und Dauer in einer Zeile: „danach Melange · Wieden, 2 Std.“
    private func whereLine(_ plan: DatePlan, rest: String?) -> some View {
        let length = Durations.text(plan.durationMinutes)
        guard let rest else { return PairLine(first: plan.district, second: length) }
        return PairLine(first: rest, second: plan.district + ", " + length)
    }

    /// Die letzte Nachricht in Ruhe zum Lesen. Ein Tipp öffnet wie der Knopf darunter das ganze Gespräch.
    private func lastMessage(_ message: ChatMessage, _ partner: Person?) -> some View {
        let who = message.fromMe ? T("chat.you") : partner?.firstName ?? ""
        return Button { nav.meetPath = [meeting.id] } label: {
            VStack(alignment: .leading, spacing: 2) {
                Txt(who + ", " + MeetingText.stamp(message.sentAt, now: nav.now), .note, Palette.sub, inset: 72)
                Txt(message.text, .lead, inset: 72)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(message.fromMe ? Palette.soft : Palette.card, in: RoundedRectangle(cornerRadius: Palette.cardRadius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("chat.title"))
    }

    /// „Gespräch zum Treffen“ zum Nachlesen, wenn es geschlossen ist.
    private func chatRow(_ partner: Person?) -> some View {
        let last = meeting.messages.last.map { ($0.fromMe ? T("chat.you") : partner?.firstName ?? "") + ": " + $0.text }
        return Button { nav.meetPath = [meeting.id] } label: {
            ListRow(title: T("chat.title"), detail: last, icon: "bubble.left")
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("openChat")
    }

    /// Am Tag des Treffens auf eigener Fläche, damit der Block nicht überlesen wird.
    private func todayCompanion(_ partner: Person?) -> some View {
        VStack(alignment: .leading, spacing: 0) { companion(partner) }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.soft, in: RoundedRectangle(cornerRadius: Palette.cardRadius, style: .continuous))
    }

    /// Satz zur Sicherheit, dazu gleich die Vertrauensperson (Teilen-Menü) und die Rückmelde-Erinnerung.
    @ViewBuilder
    private func companion(_ partner: Person?) -> some View {
        if meeting.start > nav.now { Txt(T("safety.first"), .note, inset: 72).padding(.top, 8).padding(.bottom, 2) }
        ShareLink(item: Companion.shareText(meeting: meeting, plan: plan, partner: partner)) {
            ListRow(title: T("meeting.share"), icon: "square.and.arrow.up")
        }
        .buttonStyle(.plain)
        if CheckIn.shouldSchedule(meeting, now: nav.now) {
            SwitchRow(title: T("meeting.checkin", CheckIn.date(for: meeting).at(dating.calendar(of: meeting)).timeText), icon: "bell",
                      isOn: Binding(get: { checkIn }, set: { setCheckIn($0) }))
                .disabled(checkInBusy)
        }
        if checkInNote == .denied {
            Txt(T("meeting.checkin.denied"), .note, Palette.sub).padding(.top, 10)
            LinkButton(T("common.openSettings")) { SystemSettings.open() }
        } else if checkInNote == .tooLate {
            Txt(T("meeting.checkin.late"), .note, Palette.sub).padding(.top, 10)
        }
    }

    /// Schalter = was das iPhone wirklich geplant hat (Mitteilungen können jederzeit entzogen werden).
    private func syncCheckIn() async {
        guard !checkInBusy else { return }
        checkIn = await Companion.isScheduled(meeting)
        if checkIn { checkInNote = nil }
    }

    private func setCheckIn(_ on: Bool) {
        checkInBusy = true
        checkIn = on
        Task { @MainActor in
            let outcome = await Companion.set(on, for: meeting, calendar: dating.calendar(of: meeting))
            checkIn = outcome == .on
            checkInNote = outcome == .denied || outcome == .tooLate ? outcome : nil
            checkInBusy = false
        }
    }
}

// MARK: Gespräch

/// Das Gespräch zu einem Treffen, auf eigener Seite: oben das Ortsbild mit beiden Personen und dem Termin, dann die Blasen, unten das
/// Feld. Bei sehr großer Schrift ein Kopf ohne Bild.
struct ChatView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let meetingID: UUID
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showSafety = false
    /// Das Bild ist weggerollt: Hinter den Knöpfen steht wieder der Seitengrund.
    @State private var covered = false
    /// Das Verlängern ging nicht, etwa weil das Gespräch gerade geschlossen hat.
    @State private var extendFailed = false

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if let meeting {
                content(meeting)
            } else {
                Color.clear
            }
        }
        .pushedPage(overPicture: !big && meeting != nil, covered: covered) {
            if let partner = meeting.flatMap({ dating.person($0.partnerID) }) {
                MoreMenu(onPicture: !big && !covered) {
                    Button(T("safety.report.person", partner.firstName), systemImage: "flag", role: .destructive) { showSafety = true }
                }
            }
        }
    }

    private var meeting: Meeting? { dating.meetings.first { $0.id == meetingID } }

    private func content(_ meeting: Meeting) -> some View {
        let partner = dating.person(meeting.partnerID)
        let open = ChatRule.isOpen(meeting, now: nav.now)
        return ScrollViewReader { proxy in
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if !big { picture(meeting, partner: partner) }
                        VStack(alignment: .leading, spacing: 0) {
                            if big { head(meeting, partner: partner) } else { facts(meeting, partner: partner) }
                            thread(meeting, partner: partner)
                            // Ohne Platz auf dem iPhone steht die Nachricht hier, ist aber nicht gesichert.
                            SaveNotice()
                            ending(meeting, partner: partner, open: open)
                            Color.clear.frame(height: 1).id("chatEnd")
                        }
                        .padding(.horizontal, Palette.margin)
                    }
                    .padding(.bottom, 12)
                }
                .coordinateSpace(name: HeadPicture.space)
                .scrollDismissesKeyboard(.interactively)
                .ignoresSafeArea(.container, edges: big ? [] : .top)
                .modifier(ClearPictureTop())
                if open {
                    ChatBar(meeting: meeting) {
                        // Beim Schreiben und nach dem Senden steht die letzte Nachricht über dem Feld.
                        withAnimation { proxy.scrollTo("chatEnd", anchor: .bottom) }
                    }
                }
            }
            // Ein kurzes Gespräch öffnet mit Bild und Termin, ein längeres bei der letzten Nachricht.
            .onAppear { if big || meeting.messages.count > 3 { proxy.scrollTo("chatEnd", anchor: .bottom) } }
        }
        .safetyDialog(isPresented: $showSafety, person: partner) { nav.meetPath = [] }
    }

    private func thread(_ meeting: Meeting, partner: Person?) -> some View {
        ForEach(Array(meeting.messages.enumerated()), id: \.element.id) { index, message in
            if showsStamp(meeting.messages, index) { stamp(message, partner: partner) }
            bubble(message, partner: partner)
        }
    }

    private func picture(_ meeting: Meeting, partner: Person?) -> some View {
        HeadPicture(motif: .of(dating.plan(meeting.planID)?.what ?? ""), light: .of(meeting.start, calendar: dating.calendar(of: meeting)),
                    left: partner.map(Seat.person) ?? .nobody, right: .me, state: meeting.status == .agreed ? .agreed : .closed,
                    covered: $covered)
    }

    /// „Samstag mit Mara“, darunter was, wann und wo.
    private func facts(_ meeting: Meeting, partner: Person?) -> some View {
        let plan = dating.plan(meeting.planID)
        let what = plan.map { PlanText.title($0.what) }
        return VStack(alignment: .leading, spacing: 0) {
            Txt(MeetingText.title(meeting, name: partner?.firstName ?? "", now: nav.now, calendar: dating.calendar(of: meeting)), .title)
                .accessibilityAddTraits(.isHeader)
            Txt([what, dating.local(meeting).timeText].compactMap { $0 }.joined(separator: ", ")).padding(.top, 3)
            if let plan { PairLine(first: plan.district, second: Durations.text(plan.durationMinutes)).padding(.top, 1) }
            if partner?.isSample == true { SampleMark().padding(.top, 7) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 14)
    }

    private func head(_ meeting: Meeting, partner: Person?) -> some View {
        let plan = dating.plan(meeting.planID)
        let when = PlanText.when(meeting.start, now: nav.now, calendar: dating.calendar(of: meeting))
        return HStack(alignment: .center, spacing: 14) {
            DuoCircles(left: partner.map(Seat.person) ?? .nobody, right: .me, state: meeting.status == .agreed ? .agreed : .closed, size: 64)
            VStack(alignment: .leading, spacing: 1) {
                Txt(partner?.firstName ?? "", .heading, inset: 170).accessibilityAddTraits(.isHeader)
                Txt([when, plan.map { PlanText.title($0.what) }].compactMap { $0 }.joined(separator: ", "), .note, Palette.sub, inset: 170)
                if partner?.isSample == true { SampleMark().padding(.top, 5) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
    }

    /// Name und Zeit stehen über der ersten Nachricht und nach jeder längeren Pause.
    private func showsStamp(_ messages: [ChatMessage], _ index: Int) -> Bool {
        guard index > 0 else { return true }
        return messages[index].sentAt.timeIntervalSince(messages[index - 1].sentAt) > 3_600
    }

    private func who(_ message: ChatMessage, _ partner: Person?) -> String { message.fromMe ? T("chat.you") : partner?.firstName ?? "" }

    private func stamp(_ message: ChatMessage, partner: Person?) -> some View {
        Txt(who(message, partner) + ", " + MeetingText.stamp(message.sentAt, now: nav.now), .foot, Palette.sub)
            .frame(maxWidth: .infinity, alignment: message.fromMe ? .trailing : .leading)
            .padding(.top, 18)
            .padding(.bottom, -2)
            .accessibilityHidden(true)
    }

    private func bubble(_ message: ChatMessage, partner: Person?) -> some View {
        ChatBubble(text: message.text, fromMe: message.fromMe)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(who(message, partner) + ", " + MeetingText.stamp(message.sentAt, now: nav.now) + ": " + message.text)
    }

    /// Nach der letzten Nachricht: Beispiel-Antwort, Verlängern und wann das Gespräch schließt.
    @ViewBuilder
    private func ending(_ meeting: Meeting, partner: Person?, open: Bool) -> some View {
        let sample = partner?.isSample == true
        if open {
            if meeting.messages.isEmpty { Txt(T("chat.empty"), .note, Palette.sub).padding(.top, 14) }
            if sample, !meeting.messages.contains(where: { !$0.fromMe }) {
                LinkButton(T("sample.replyButton")) { dating.addSampleReply(meetingID: meeting.id, now: nav.now) }.padding(.top, 6)
            }
            if ChatRule.canExtend(meeting, now: nav.now), meeting.start < nav.now {
                LinkButton(sample ? T("chat.extend.sample") : T("chat.extend")) {
                    do {
                        try dating.requestExtension(meetingID: meeting.id, now: nav.now)
                        extendFailed = false
                    } catch {
                        extendFailed = true
                    }
                }
                .padding(.top, 6)
                if extendFailed { Txt(T("propose.error"), .note, Palette.warn, weight: .medium) }
            }
            FootLine(text: T("chat.note", ChatRule.hours(meeting), ChatRule.closesAt(meeting).at(dating.calendar(of: meeting)).shortDayTime)).padding(.top, 18)
        } else {
            Txt(meeting.status == .cancelled ? T("chat.closed.cancelled") : T("chat.closed.body", ChatRule.hours(meeting)), .note, Palette.sub)
                .padding(.top, 18)
        }
    }
}

/// Eine Nachricht: links die andere Person auf Grau, rechts die eigene auf Hellgrün.
struct ChatBubble: View {
    let text: String
    let fromMe: Bool

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 20, bottomLeadingRadius: fromMe ? 20 : 6,
                                           bottomTrailingRadius: fromMe ? 6 : 20, topTrailingRadius: 20, style: .continuous)
        Txt(text, .body, inset: 110)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .background(fromMe ? Palette.soft : Palette.card, in: shape)
            .frame(maxWidth: 290, alignment: fromMe ? .trailing : .leading)
            .frame(maxWidth: .infinity, alignment: fromMe ? .trailing : .leading)
            .padding(.top, 8)
    }
}

/// Eingabefeld fest am unteren Rand, solange das Gespräch offen ist.
struct ChatBar: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let meeting: Meeting
    let onActivity: () -> Void
    @FocusState private var focused: Bool
    @State private var chatError: String?
    /// Für das Gespräch fehlt Vorname oder Geburtsdatum.
    @State private var showEdit = false

    /// Der angefangene Text bleibt je Gespräch stehen, auch nach „Zurück“ (nur im Arbeitsspeicher).
    private var draft: String { nav.chatDrafts[meeting.id] ?? "" }
    private var draftBinding: Binding<String> {
        Binding(get: { nav.chatDrafts[meeting.id] ?? "" }, set: { nav.chatDrafts[meeting.id] = $0 })
    }

    private var canSend: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        let hint = T("chat.placeholder", dating.person(meeting.partnerID)?.firstName ?? "")
        VStack(alignment: .leading, spacing: 8) {
            if let chatError { Txt(chatError, .note, Palette.warn, weight: .medium) }
            HStack(alignment: .bottom, spacing: 10) {
                TextField(hint, text: draftBinding, prompt: fieldPrompt(hint), axis: .vertical)
                    .lineLimit(1...4)
                    .modifier(FieldBox(height: 44))
                    .focused($focused)
                    .onChange(of: focused) { _, on in
                        guard on else { return }
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 350_000_000)
                            onActivity()
                        }
                    }
                    .onChange(of: draft) { _, new in
                        if new.count > 1_000 { nav.chatDrafts[meeting.id] = String(new.prefix(1_000)) }
                        chatError = nil
                    }
                Button(action: send) {
                    RoundSymbol(symbol: "arrow.up", active: canSend, muted: !canSend)
                }
                .buttonStyle(.plain)
                .disabled(!canSend)
                .accessibilityLabel(T("chat.send"))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, Palette.margin)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .background(Palette.paper)
        .overlay(alignment: .top) { Hair() }
        .sheet(isPresented: $showEdit) {
            ProfileEditView(profile: dating.me, hint: T("edit.needed")) { dating.saveBasics($0) }
        }
    }

    private func send() {
        do {
            try dating.send(draft, in: meeting.id, now: nav.now)
            nav.chatDrafts[meeting.id] = nil
            chatError = nil
            Task { @MainActor in onActivity() }
        } catch DatingError.textBlocked(let problem) {
            chatError = T(problem.messageKey)
        } catch DatingError.profileIncomplete, DatingError.notAdult {
            focused = false
            showEdit = true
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
