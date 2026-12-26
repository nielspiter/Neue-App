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

    @State private var total: Int = 15 * 60
    @State private var endDate: Date?
    @State private var pausedLeft: Int?
    @State private var checked: Set<Int> = []
    @State private var timeIsUp = false
    @State private var finished = false
    @State private var reader = StepReader()
    @State private var confirmClose = false

    private var reminderID: String { "leichtraum.timer" }
    private var isRunning: Bool { endDate != nil && !finished }

    var body: some View {
        ScrollView {
            if finished { doneView } else { block }
        }
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .leichtPage()
        .bottomArea { controls }
        .onAppear(perform: prepare)
        .onDisappear { reader.stop() }
        .confirmationDialog(T("timer.close.confirm"), isPresented: $confirmClose, titleVisibility: .visible) {
            Button(T("timer.close.stop"), role: .destructive) { close() }
            Button(T("timer.close.stay"), role: .cancel) {}
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            RoundButton(symbol: "xmark", label: T("common.close")) { if isRunning { confirmClose = true } else { close() } }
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
        return pausedLeft == nil ? T("timer.hint") : T("timer.paused")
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
            Text(space.nextTask == nil ? T("timer.done.after") : T("timer.done.sub"))
                .font(.body).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let next = space.nextTask {
                ValueRow(title: next.title, detail: T("next.label"), value: nil, symbol: nil).padding(.top, 12)
            }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 16)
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
                    Button(T("timer.notyet")) { noteSession(); close() }.buttonStyle(.soft)
                } else {
                    Button(pausedLeft == nil ? T("timer.pause") : T("timer.resume")) { togglePause() }.buttonStyle(.soft)
                }
                Button(T("timer.finish")) { complete() }.buttonStyle(.yellow)
            }
        }
    }

    private func prepare() {
        total = max(1, min(task.timerMinutes, AppRecipe.sessionMinutes)) * 60
        #if DEBUG
        // Nur für Bildschirmfotos: Uhr steht bei 6:24, der erste Schritt ist abgehakt.
        if UserDefaults.standard.bool(forKey: "shotRunning") {
            endDate = .now.addingTimeInterval(384)
            checked = [0]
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

    private func close() {
        Reminders.cancel([reminderID])
        reader.stop()
        dismiss()
    }

    private func start() {
        Haptics.tap()
        let end = Date.now.addingTimeInterval(TimeInterval(total))
        endDate = end
        Task { await Reminders.scheduleOnce(id: reminderID, at: end, title: "Leichtraum", body: T("timer.rem")) }
    }

    private func togglePause() {
        Haptics.tap()
        if let left = pausedLeft {
            let end = Date.now.addingTimeInterval(TimeInterval(left))
            endDate = end
            pausedLeft = nil
            Task { await Reminders.scheduleOnce(id: reminderID, at: end, title: "Leichtraum", body: T("timer.rem")) }
        } else {
            pausedLeft = secondsLeft(at: .now)
            Reminders.cancel([reminderID])
        }
    }

    /// Die gelaufene Zeit zählt, auch wenn die Aufgabe noch nicht fertig ist.
    private func noteSession() {
        let spent = total - secondsLeft(at: .now)
        let minutes = max(1, Int((Double(spent) / 60).rounded()))
        context.insert(FocusSession(minutes: minutes, spaceName: space.name, taskTitle: task.title))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }

    /// Aufgabe geschafft. Ohne Uhr („Schon erledigt“) zählt keine Zeit.
    private func complete(countsAsSession: Bool = true) {
        guard !finished else { return }
        Reminders.cancel([reminderID])
        reader.stop()
        if countsAsSession { noteSession() }
        if !task.isDone { markDone() }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        Haptics.success()
        withAnimation(.easeInOut(duration: 0.3)) { finished = true }
    }

    private func markDone() {
        space.tasks = space.tasks.map { var item = $0; if item.id == task.id { item.isDone = true }; return item }
    }
}
