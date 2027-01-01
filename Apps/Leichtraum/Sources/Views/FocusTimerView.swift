import AudioToolbox
import SwiftUI
import SwiftData
import PhotoCore

/// Ein Block: die Zone, die Uhr, die Schritte. Die Uhr entscheidet nicht, ob die Aufgabe geschafft ist.
struct FocusTimerView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dismiss) private var dismiss

    let space: Space
    let task: PlanTask
    /// Gesetzt = dieser Block lief schon, als die App beendet wurde.
    var run: TimerRun?

    @State private var total: Int = 15 * 60
    @State private var endDate: Date?
    @State private var pausedLeft: Int?
    @State private var checked: Set<Int> = []
    @State private var timeIsUp = false
    @State private var finished = false
    @State private var reader = StepReader()
    @State private var confirmClose = false
    @State private var saveFailed = false
    /// Die Zeit dieses Blocks ist schon eingetragen, auch wenn das Sichern nicht geklappt hat: Sie zählt nie doppelt.
    @State private var isNoted = false
    /// Beim ersten Start die Frage nach der Mitteilung.
    @State private var asksForNotice = false
    /// Mitteilungen sind aus: Das steht dann in der Uhr.
    @State private var isQuiet = false
    /// Das einmalige Angebot der täglichen Erinnerung auf der Seite „Geschafft“.
    @State private var offer: Offer = .none
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @AppStorage(DailyReminder.onKey) private var reminder = false
    @AppStorage(DailyReminder.hourKey) private var reminderHour = 18

    private enum Offer { case none, open, on, denied }

    nonisolated static let reminderID = "leichtraum.timer"
    private var isRunning: Bool { endDate != nil && !finished }

    var body: some View {
        ScrollView {
            if finished {
                doneView
            } else if timeIsUp, LookVariant.shown(lookRaw) == .bold {
                TimeUpPage(space: space, task: task, checked: checked.count)
            } else {
                block
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .leichtPage()
        .bottomArea { controls }
        .saveAlert($saveFailed)
        .onAppear(perform: prepare)
        .onDisappear { reader.stop() }
        .confirmationDialog(T("timer.close.confirm"), isPresented: $confirmClose, titleVisibility: .visible) {
            Button(T("timer.close.stop"), role: .destructive) { close() }
            Button(T("timer.close.stay"), role: .cancel) {}
        }
        .alert(T("timer.ask.title"), isPresented: $asksForNotice) {
            Button(T("timer.ask.yes")) { answer(true) }
            Button(T("timer.ask.no"), role: .cancel) { answer(false) }
        } message: { Text(T("timer.ask.body")) }
    }

    private var header: some View {
        HStack(spacing: 8) {
            RoundButton(symbol: "xmark", label: T("common.close")) { leave() }
            Text(task.zone.isEmpty ? space.name : task.zone)
                .font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            if finished {
                Color.clear.frame(width: 44, height: 44)
            } else {
                RoundButton(symbol: "speaker.wave.2", label: T("timer.read")) {
                    Haptics.tap()
                    reader.read(title: task.title, steps: task.steps)
                }
            }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 8)
        .background(Style.page, ignoresSafeAreaEdges: .top)
    }

    private var block: some View {
        VStack(alignment: .leading, spacing: 0) {
            // In größter Schrift gehört der Platz der Aufgabe und dem nächsten Schritt.
            if !typeSize.isAccessibilitySize, let image = PhotoStore.image(space.beforePhoto) {
                FocusPhoto(image: image, box: space.zones.first { $0.name == task.zone }?.box,
                           veils: space.goneAreas.filter { $0.name != task.zone }.map(\.closed),
                           tidy: space.tidy(showing: task.zone), height: 206)
            }
            VStack(alignment: .leading, spacing: 0) {
                clock.padding(.top, 8)
                // In größter Schrift kommt zuerst die Aufgabe, der Hinweis steht darunter.
                if !typeSize.isAccessibilitySize { hintText }
                SectionTitle(task.title).padding(.top, typeSize.isAccessibilitySize ? 0 : 20)
                steps.padding(.top, 4)
                if let care = task.care, !task.steps.contains(care.note) {
                    Text(care.note).font(.body).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                }
                if typeSize.isAccessibilitySize { hintText.padding(.top, 20) }
            }
            .padding(.horizontal, Style.gutter)
        }
        .padding(.bottom, 28)
    }

    private var hintText: some View {
        Text(hint).font(.body).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true)
    }

    private var hint: String {
        if timeIsUp { return T("timer.up") }
        if pausedLeft != nil { return T("timer.paused") }
        return isQuiet ? T("timer.quiet") : T("timer.hint")
    }

    private var clock: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let left = secondsLeft(at: timeline.date)
            Text(left.clock)
                .font(.system(size: 112, weight: .light))
                .tracking(-5)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(Style.ink)
                .padding(.leading, -5)
                .accessibilityLabel(T("timer.left.a11y", left / 60, left % 60))
                .onChange(of: left) { _, value in
                    if value == 0 && isRunning && !timeIsUp {
                        Haptics.success()
                        // Bei offener App zeigt das iPhone keine Mitteilung, darum ein leiser Ton (stumm, wenn das iPhone stumm ist).
                        AudioServicesPlaySystemSound(1057)
                        timeIsUp = true
                    }
                }
        }
    }

    private var steps: some View {
        VStack(spacing: 0) {
            ForEach(Array(task.steps.enumerated()), id: \.offset) { index, step in
                let isOn = checked.contains(index)
                if index > 0 { Hairline() }
                Button {
                    Haptics.tick()
                    if isOn { checked.remove(index) } else { checked.insert(index) }
                    keepRun()
                } label: {
                    HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: 12) {
                        CheckCircle(isOn: isOn).padding(.top, typeSize.isAccessibilitySize ? 16 : 0)
                        Text(step).font(.body).foregroundStyle(isOn ? Style.mute : Style.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 6)
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    /// Nach „Geschafft“: was als Nächstes kommt.
    private var doneView: some View {
        VStack(alignment: .leading, spacing: 10) {
            PageTitle(text: space.goneZones.contains(task.zone) ? T("after.finished", task.zone) : T("timer.done.title"))
            Text(space.nextTask != nil ? T("timer.done.sub") : T(space.isFinished ? "timer.done.all" : "timer.done.after"))
                .font(.body).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let next = space.nextTask {
                ValueRow(title: next.title, detail: T("next.label"), value: nil, symbol: nil).padding(.top, 12)
            }
            if offer != .none { reminderOffer.padding(.top, 28) }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 16)
        .padding(.bottom, 28)
    }

    @ViewBuilder private var reminderOffer: some View {
        switch offer {
        case .none: EmptyView()
        case .open:
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(T("rem.offer.title"))
                Text(T("rem.offer.sub", HourText.clock(reminderHour))).font(.body).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                let pair = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                pair {
                    Button(T("rem.offer.no")) { withAnimation(.easeInOut(duration: 0.2)) { offer = .none } }.buttonStyle(.soft)
                    Button(T("rem.offer.yes")) { acceptReminder() }.buttonStyle(.soft)
                }
                .padding(.top, 4)
            }
        case .on: offerNote(T("profile.reminder.at", HourText.clock(reminderHour)))
        case .denied: offerNote(T("rem.denied"))
        }
    }

    private func offerNote(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var controls: some View {
        if finished {
            Button(T("timer.close")) { dismiss() }.buttonStyle(.yellow)
        } else if endDate == nil {
            Button(typeSize.isAccessibilitySize ? T("home.start.short", total / 60) : startText(total / 60)) { start() }.buttonStyle(.yellow)
            Button(T("timer.skip")) { complete(countsAsSession: false) }
                .font(.body.weight(.semibold)).foregroundStyle(Style.ink).frame(minHeight: 44)
        } else if typeSize.isAccessibilitySize, !timeIsUp {
            // In größter Schrift nur eine Reihe, sonst verdeckten zwei Knöpfe die Schritte.
            HStack(spacing: 10) {
                Button(action: togglePause) {
                    Image(systemName: pausedLeft == nil ? "pause.fill" : "play.fill")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(Style.ink)
                        .frame(width: 80, height: 80)
                        .background(Style.soft, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(pausedLeft == nil ? T("timer.pause") : T("timer.resume"))
                Button(T("timer.finish")) { complete() }.buttonStyle(.yellow)
            }
        } else {
            let pair = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            pair {
                if timeIsUp {
                    Button(T("timer.notyet")) { leave() }.buttonStyle(.soft)
                } else {
                    Button(pausedLeft == nil ? T("timer.pause") : T("timer.resume")) { togglePause() }.buttonStyle(.soft)
                }
                Button(T("timer.finish")) { complete() }.buttonStyle(.yellow)
            }
        }
    }

    private func prepare() {
        total = AppRecipe.blockMinutes(task) * 60
        if let run, endDate == nil {
            total = run.total
            endDate = run.end
            pausedLeft = run.pausedLeft
            checked = Set(run.checked)
            timeIsUp = run.left(at: .now) == 0
            Task { isQuiet = await Reminders.promise() != .sure }
        }
        #if DEBUG
        // Nur für Bildschirmfotos: Uhr steht bei 6:24, der erste Schritt ist abgehakt.
        if UserDefaults.standard.bool(forKey: "shotRunning") {
            endDate = .now.addingTimeInterval(384)
            checked = [0]
        }
        // `-shotTimeUp YES`: Die Zeit ist um, zwei Schritte sind abgehakt.
        if UserDefaults.standard.bool(forKey: "shotTimeUp") {
            endDate = .now
            checked = [0, 1]
            timeIsUp = true
        }
        #endif
    }

    private func secondsLeft(at now: Date) -> Int {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotRunning") { return 384 }
        #endif
        if let pausedLeft { return pausedLeft }
        guard let endDate else { return total }
        return max(0, Int(endDate.timeIntervalSince(now).rounded(.up)))
    }

    /// Schließen: Ist die Zeit schon um, zählt sie; läuft sie noch, fragt die App.
    private func leave() {
        if timeIsUp, !finished {
            // Geht das Sichern nicht, bleibt die Seite offen und sagt es; ein zweites Schließen geht.
            if !isNoted, !noteSession() { return }
            close()
        } else if isRunning {
            confirmClose = true
        } else {
            close()
        }
    }

    private func close() {
        TimerRun.clear()
        Reminders.cancel([Self.reminderID])
        reader.stop()
        dismiss()
    }

    private func start() {
        Haptics.tap()
        Task { @MainActor in
            let asked = UserDefaults.standard.bool(forKey: TimerNotice.askedKey)
            switch TimerNotice.next(await Reminders.promise(), askedBefore: asked) {
            case .ask: asksForNotice = true
            case .sure: begin(quiet: false)
            case .quiet: begin(quiet: true)
            }
        }
    }

    /// Antwort auf unsere Frage. Erst bei „Ja“ fragt das iPhone selbst.
    private func answer(_ wants: Bool) {
        UserDefaults.standard.set(true, forKey: TimerNotice.askedKey)
        Task { @MainActor in
            let allowed = wants ? await Reminders.requestPermission() : false
            begin(quiet: !allowed)
        }
    }

    private func begin(quiet: Bool) {
        guard endDate == nil else { return }
        isQuiet = quiet
        let end = Date.now.addingTimeInterval(TimeInterval(total))
        endDate = end
        keepRun()
        remind(at: end)
    }

    private func remind(at end: Date) {
        Task { await Reminders.scheduleOnce(id: Self.reminderID, at: end, title: "Leichtraum", body: T("timer.rem")) }
    }

    /// Stand sichern, damit der Block weitergeht, wenn das iPhone die App zwischendurch beendet.
    private func keepRun() {
        guard let endDate, !finished else { return }
        var run = TimerRun(space: space, task: task, total: total, end: endDate)
        run.pausedLeft = pausedLeft
        run.checked = checked.sorted()
        run.save()
    }

    private func togglePause() {
        Haptics.tap()
        if let left = pausedLeft {
            let end = Date.now.addingTimeInterval(TimeInterval(left))
            endDate = end
            pausedLeft = nil
            remind(at: end)
        } else {
            pausedLeft = secondsLeft(at: .now)
            Reminders.cancel([Self.reminderID])
        }
        keepRun()
    }

    /// Die gelaufene Zeit zählt, auch wenn die Aufgabe noch nicht fertig ist.
    @discardableResult
    private func noteSession() -> Bool {
        let minutes = TimerRun.minutes(total: total, left: secondsLeft(at: .now))
        let day = TimerRun.day(end: endDate, isPaused: pausedLeft != nil)
        context.insert(FocusSession(date: day, minutes: minutes, spaceName: space.name, taskTitle: task.title))
        let isKept = context.keep()
        if !isKept { saveFailed = true }
        isNoted = true
        Achievements.evaluate(context: context, badges: badges)
        return isKept
    }

    /// Aufgabe geschafft. Ohne Uhr („Schon erledigt“) zählt keine Zeit.
    private func complete(countsAsSession: Bool = true) {
        guard !finished else { return }
        TimerRun.clear()
        Reminders.cancel([Self.reminderID])
        reader.stop()
        if countsAsSession, !isNoted { noteSession() }
        if !task.isDone { markDone() }
        if !context.keep() { saveFailed = true }
        Achievements.evaluate(context: context, badges: badges)
        Haptics.success()
        withAnimation(.easeInOut(duration: 0.3)) { finished = true }
        Task { @MainActor in await offerReminder(ranClock: countsAsSession) }
    }

    private func offerReminder(ranClock: Bool) async {
        let before = UserDefaults.standard.bool(forKey: DailyReminder.offeredKey)
        guard DailyReminder.offers(isOn: reminder, offeredBefore: before, ranClock: ranClock, promise: await Reminders.promise()) else { return }
        // Gezeigt zählt als angeboten: Auch wer nur schließt, wird nicht noch einmal gefragt.
        UserDefaults.standard.set(true, forKey: DailyReminder.offeredKey)
        withAnimation(.easeInOut(duration: 0.2)) { offer = .open }
    }

    /// Erst bei „Ja“ fragt das iPhone selbst. „An“ steht da nur, wenn die Mitteilung wirklich geplant ist.
    private func acceptReminder() {
        Task { @MainActor in
            guard await Reminders.requestPermission() else { offer = .denied; return }
            let spaces = (try? context.fetch(FetchDescriptor<Space>())) ?? []
            await DailyReminder.sync(DailyReminder.Key(isOn: true, hour: reminderHour, goal: OnboardingStore.load()["goal"],
                                                       hasTask: DailyReminder.hasTask(spaces)))
            reminder = true
            offer = .on
        }
    }

    private func markDone() {
        space.setDone(taskID: task.id, true)
    }
}
