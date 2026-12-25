import SwiftUI
import PhotoCore

/// Startseite. Oben das Zählwerk mit dem Stand des Buchs auf farbiger Fläche: Gelb heißt, es fehlt noch etwas, Blau,
/// dass alles im Buch steht. Darunter die dringendste Fahrt, mit einem Tipp eingeordnet, dann die übrigen offenen.
/// Unten der eine kräftige Knopf: Fahrt starten oder beenden.
struct InboxView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(AutoTracker.self) private var tracker
    @Binding var sheet: Sheet?
    /// Springt zu „Mehr“ (Schalter „Fahrten automatisch erkennen“).
    var openMore: () -> Void = {}
    /// Springt zu „Fahrten“ (Lücken).
    var openTrips: () -> Void = {}
    @State private var explainDeadline = false
    @AppStorage("wb.swipeHintSeen") private var swipeHintSeen = false
    /// Frage „Vor Ablauf der Frist erinnern?“ wurde beantwortet.
    @AppStorage("wb.reminderAsked") private var reminderAsked = false
    @AppStorage(DeadlineReminders.key) private var remindersOn = true
    @State private var canAskReminder = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Liest den Tageszähler: Bei Tageswechsel rechnen Fristen und Datum neu.
        let _ = store.dayStamp
        let open = store.openTrips
        let state = InboxState(store: store, open: open)
        NavigationStack {
            list(open, state: state)
                .listStyle(.plain)
                .listSectionSpacing(0)
                .scrollContentBackground(.hidden)
                .environment(\.defaultMinListRowHeight, 1)
                .background {
                    // Beim Ziehen nach unten bleibt die Kopffläche geschlossen.
                    VStack(spacing: 0) {
                        state.tone.fill.frame(height: 260)
                        W.bg
                    }
                    .ignoresSafeArea()
                }
                .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
                .wegStatusBar(state.tone.fill)
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.inbox"))
                .task(id: store.dayStamp) { await checkReminderPermission() }
                .sheet(isPresented: $explainDeadline) {
                    DeadlineSheet(open: open)
                        .presentationDetents([.medium, .large])
                }
        }
    }

    private func list(_ open: [Trip], state: InboxState) -> some View {
        let incomplete = store.incompleteTrips
        return List {
            head(state, open: open)
                .listRowInsets(EdgeInsets(top: 0, leading: W.margin, bottom: 0, trailing: W.margin))
                .listRowBackground(state.tone.fill)
                .listRowSeparator(.hidden)
            Group {
                if let problem = problemText {
                    Text(problem).weg(.bodyStrong).foregroundStyle(W.danger)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 18)
                }
                if let first = open.first {
                    urgentTrip(first)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) { trailingSwipes(first) }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) { leadingSwipes(first) }
                    ForEach(open.dropFirst()) { trip in
                        openRow(trip)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) { trailingSwipes(trip) }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) { leadingSwipes(trip) }
                    }
                    confirmRow(open)
                } else if incomplete.isEmpty {
                    if state.hasGaps {
                        WegTextButton(title: T("gap.check"), action: openTrips).padding(.top, 14)
                    }
                    quiet
                }
                if !incomplete.isEmpty {
                    if !open.isEmpty {
                        Text(TN("inbox.incomplete.title", incomplete.count)).weg(.section).foregroundStyle(W.fg)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, 22)
                    }
                    ForEach(incomplete) { trip in incompleteRow(trip) }
                }
                if asksForReminder { reminderQuestion }
                if showsAutoStatus(openCount: open.count) { autoStatus.padding(.top, 14) }
                Color.clear.frame(height: 24)
            }
            .listRowInsets(EdgeInsets(top: 0, leading: W.margin, bottom: 0, trailing: W.margin))
            .listRowBackground(W.bg)
            .listRowSeparator(.hidden)
        }
    }

    // MARK: Kopf

    private func head(_ state: InboxState, open: [Trip]) -> some View {
        let tone = state.tone
        return VStack(alignment: .leading, spacing: 0) {
            Text(state.title).weg(.screenTitle).foregroundStyle(tone.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let line = state.line {
                if state.showsDeadline {
                    Button { explainDeadline = true } label: {
                        Text(line).weg(.body).underline().foregroundStyle(tone.note)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minHeight: 44, alignment: .topLeading)
                            .padding(.top, 4)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("inbox.deadline.title"))
                } else {
                    Text(line).weg(.body).foregroundStyle(tone.note)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                        .padding(.bottom, 16)
                }
            }
            Button { sheet = .odometer } label: {
                VStack(spacing: 8) {
                    OdoCounter(value: state.stand)
                    Text(state.stand == nil ? T("odo.header.none") : vehicleLine).weg(.note)
                        .foregroundStyle(tone.note)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("plus.odometer.sub"))
            .padding(.top, state.line == nil ? 18 : 0)
        }
        .padding(.top, 10)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var vehicleLine: String {
        [store.drivingVehicle?.name ?? "", store.drivingVehicle?.plate ?? ""]
            .filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
    }

    // MARK: Offene Fahrten

    /// Die Fahrt mit der nächsten Frist: Bild, Strecke und die drei Zwecke zum Antippen.
    private func urgentTrip(_ trip: Trip) -> some View {
        let suggestion = store.suggestion(for: trip)
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return VStack(alignment: .leading, spacing: 0) {
            Button { sheet = .edit(trip) } label: {
                VStack(alignment: .leading, spacing: 9) {
                    TripPicture(trip)
                    layout {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(TripText.route(trip)).weg(.rowTitle).foregroundStyle(W.fg)
                            Text(TripText.when(trip)).weg(.note).foregroundStyle(W.mute)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(TripText.km(trip)).weg(.figure).foregroundStyle(W.fg)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("inbox.row.hint"))
            PurposePicker(highlighted: suggestion.purpose) { pick($0, for: trip) }
                .padding(.top, 14)
            Text(T("inbox.suggestion", BasisText.short(store.suggestionBasis(for: trip)))).weg(.note)
                .foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                .padding(.bottom, 16)
        }
        .padding(.top, 20)
        .overlay(alignment: .bottom) { WegRule() }
    }

    /// Jede weitere offene Fahrt als Zeile; Tippen öffnet das Einordnen.
    private func openRow(_ trip: Trip) -> some View {
        let days = Rules.daysLeft(trip, now: .now)
        let guess: String = T("inbox.ask", T(store.suggestion(for: trip).purpose.titleKey))
        return Button { sheet = .edit(trip) } label: {
            HStack(alignment: .center, spacing: 10) {
                rowWords(trip, detail: trip.start.dayShort + " · " + guess, note: days <= 1 ? DueText.short(days) : nil)
                WegChevron()
            }
            .padding(.vertical, 12)
            .overlay(alignment: .bottom) { WegRule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("inbox.row.hint"))
    }

    private func rowWords(_ trip: Trip, detail: String, note: String?) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        return layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(TripText.route(trip)).weg(.bodyStrong).foregroundStyle(W.fg)
                Text(detail).weg(.note).foregroundStyle(W.mute)
                if let note { WegWarning(note) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(TripText.km(trip)).weg(.cellFigure).foregroundStyle(W.fg)
        }
    }

    /// „2 vollständige bestätigen“ mit Rückgängig, nur wenn es welche gibt. Darunter bis zum ersten Mal der Wisch-Hinweis.
    private func confirmRow(_ open: [Trip]) -> some View {
        let ready = store.confirmable.ready.count
        return VStack(alignment: .leading, spacing: 0) {
            if ready > 0 {
                WegTextButton(title: ready == open.count
                              ? (ready == 1 ? T("inbox.confirmOne") : T("inbox.confirmAll", ready))
                              : T("inbox.confirmReady", ready)) {
                    // Ins Buch erst nach 5 Sekunden (`LogbookStore.stageConfirmAll`).
                    if store.stageConfirmAll().staged > 0 { Haptics.success() }
                }
            }
            if !swipeHintSeen {
                Text(T("classify.swipeHint")).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func trailingSwipes(_ trip: Trip) -> some View {
        Button { classify(trip, .privat) } label: { Text(T("purpose.privat")) }.tint(W.mute)
        Button { classify(trip, .commute) } label: { Text(T("purpose.commute")) }.tint(Color(hex: 0x355B94))
    }

    private func leadingSwipes(_ trip: Trip) -> some View {
        Button { classify(trip, .business) } label: { Text(T("purpose.business")) }.tint(Color(hex: 0x1450A0))
    }

    /// Eingeordnet, aber noch nicht vollständig: Tippen öffnet die fehlenden Angaben.
    private func incompleteRow(_ trip: Trip) -> some View {
        let missing: String = Rules.missing(trip).map { T($0.titleKey) }.joined(separator: ", ")
        let purpose: String = trip.purpose.map { T($0.titleKey) } ?? ""
        return Button { sheet = .complete(trip) } label: {
            HStack(alignment: .center, spacing: 10) {
                rowWords(trip, detail: trip.start.dayShort + " · " + purpose, note: T("trip.missing", missing))
                WegChevron()
            }
            .padding(.vertical, 12)
            .overlay(alignment: .bottom) { WegRule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Nichts offen

    /// Letzte Fahrt im Buch bzw. das Bild der ersten, noch leeren Fahrt.
    @ViewBuilder
    private var quiet: some View {
        let last = store.trips.filter { !$0.deleted && $0.vehicleID == store.drivingVehicleID }
            .max { $0.startTime < $1.startTime }
        VStack(alignment: .leading, spacing: 10) {
            if let last {
                Text(T("inbox.last")).weg(.section).foregroundStyle(W.fg)
                    .accessibilityAddTraits(.isHeader)
                TripPicture(last)
                rowWords(last, detail: last.start.dayShort + " · " + (last.purpose.map { T($0.titleKey) } ?? T("report.open")),
                         note: nil)
            } else {
                let stand = store.suggestedOdoStart(vehicleID: store.drivingVehicleID)
                TripPicture(start: stand, end: nil, purpose: nil)
                Text(stand.map { T("inbox.first.text", $0.odo) } ?? T("inbox.empty.message")).weg(.body)
                    .foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 24)
    }

    // MARK: Hinweise

    private var problemText: String? {
        switch store.fileState {
        case .locked: return T("error.locked")
        case .damaged: return T("error.damaged")
        case .ready: break
        }
        if store.chainProblem != nil { return T("error.chain") }
        return store.lastError
    }

    private var asksForReminder: Bool {
        canAskReminder && remindersOn && !reminderAsked && !store.trips.isEmpty
    }

    /// Erst fragen, wenn es etwas zu erinnern gibt. Danach kommt die Systemabfrage von iOS.
    private var reminderQuestion: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("reminder.ask.title")).weg(.bodyStrong).foregroundStyle(W.fg)
            Text(T("reminder.ask.text")).weg(.note).foregroundStyle(W.mute)
            FlowLayout(spacing: 24) {
                WegTextButton(title: T("reminder.ask.yes")) {
                    Task {
                        let allowed = await Reminders.requestPermission()
                        reminderAsked = true
                        if allowed { store.planReminders() }
                    }
                }
                WegTextButton(title: T("auto.explain.later")) { reminderAsked = true }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 22)
    }

    private func checkReminderPermission() async {
        let promise: Reminders.Promise = await Reminders.promise()
        if case .ifAllowed = promise { canAskReminder = true } else { canAskReminder = false }
    }

    private var autoState: AutoLine {
        Rules.autoLine(enabled: tracker.enabled, isOn: tracker.isOn, driving: tracker.isDriving, trips: store.trips)
    }

    /// Automatik-Zeile: bei leerem Eingang immer, sonst nur bei fehlendem Standort oder laufender Erkennung.
    private func showsAutoStatus(openCount: Int) -> Bool {
        if openCount == 0 { return true }
        switch autoState {
        case .blocked, .driving: return true
        default: return false
        }
    }

    /// „Automatik an · zuletzt 08:41“ bzw. „aus · einschalten“; Tippen führt zu Mehr.
    private var autoStatus: some View {
        let state: AutoLine = autoState
        let text: String
        let dot: Color
        switch state {
        case .off:
            text = T("inbox.auto.off"); dot = W.line
        case .blocked:
            text = T("inbox.auto.blocked"); dot = W.ac2
        case .driving:
            text = T("inbox.auto.driving"); dot = W.ac
        case .on(let last):
            dot = W.ac
            if let last {
                let date = Date(timeIntervalSince1970: last)
                let when: String = Calendar.current.isDateInToday(date) ? date.timeShort : date.dayShort + " · " + date.timeShort
                text = T("inbox.auto.last", when)
            } else {
                text = T("inbox.auto.none")
            }
        }
        return Button { openMore() } label: {
            HStack(spacing: 8) {
                Circle().fill(dot).frame(width: 9, height: 9)
                Text(text).weg(.note).monospacedDigit().foregroundStyle(W.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                WegChevron()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Unten

    private var bottomBar: some View {
        VStack(spacing: 8) {
            if !store.pending.isEmpty {
                UndoBar(count: store.pending.count) {
                    if store.undoPending() > 0 { Haptics.tap() }
                }
                .id(store.pending.since ?? 0)
            }
            Button { sheet = .record } label: {
                Text(store.running == nil ? T("plus.record") : T("plus.record.stop"))
            }
            .buttonStyle(WegButtonStyle())
        }
        .wegMargin()
        .padding(.top, 4)
        .padding(.bottom, 12)
        .background(W.bg)
        // Zeilen laufen weich aus, statt mit harter Kante über dem Knopf hervorzuschauen.
        .wegTopFade()
    }

    // MARK: Einordnen

    /// Zweck angetippt: vollständig sofort einordnen (mit Rückgängig), sonst das Blatt mit dem, was noch fehlt.
    private func pick(_ purpose: Purpose, for trip: Trip) {
        let next = Rules.applying(purpose, suggestion: store.suggestion(for: trip), to: trip)
        if Rules.missing(next).isEmpty && !Rules.odometerProblem(next) {
            store.stageClassify(trip, as: purpose)
            Haptics.success()
        } else {
            sheet = .classify(trip, purpose)
        }
    }

    /// Wisch: sofort aus dem Eingang, ins Buch erst nach 5 Sekunden (bis dahin „Rückgängig“).
    private func classify(_ trip: Trip, _ purpose: Purpose) {
        store.stageClassify(trip, as: purpose)
        Haptics.tick()
        swipeHintSeen = true
    }

    struct WeekDay: Equatable {
        let date: Date
        /// Offene Fahrten dieses Tages; ältere zählen zum ersten Tag.
        var count = 0
        /// Frist endet hier als Nächstes und ist knapp (höchstens 2 Tage).
        var urgent = false
    }

    /// Sieben Tage, älteste links.
    static func weekDays(_ open: [Trip], today: Date, calendar cal: Calendar = .current) -> [WeekDay] {
        var days: [WeekDay] = (0..<7).map { WeekDay(date: cal.date(byAdding: .day, value: $0 - 6, to: today) ?? today) }
        var urgentIndex: Int?
        var urgentDays = Int.max
        for trip in open {
            let ago: Int = cal.dateComponents([.day], from: cal.startOfDay(for: trip.end), to: today).day ?? 0
            let index: Int = min(max(6 - ago, 0), 6)
            days[index].count += 1
            let left = Rules.daysLeft(trip, now: today, calendar: cal)
            if left <= 2 && left < urgentDays {
                urgentDays = left
                urgentIndex = index
            }
        }
        if let urgentIndex { days[urgentIndex].urgent = true }
        return days
    }
}

/// Was der Kopf der Startseite sagt. Reihenfolge: laufende Fahrt, offene Fahrten, fehlende Angaben, Lücken im Monat, fertig.
@MainActor
struct InboxState {
    let title: String
    let line: String?
    let tone: PanelTone
    let showsDeadline: Bool
    /// Nichts offen, aber im laufenden Monat fehlen Kilometer.
    let hasGaps: Bool
    let stand: Double?

    init(store: LogbookStore, open: [Trip], now: Date = .now) {
        let vehicleID = store.drivingVehicleID
        stand = store.suggestedOdoStart(vehicleID: vehicleID)
        let incomplete = store.incompleteTrips.count
        let mine = store.trips.filter { !$0.deleted && $0.vehicleID == vehicleID }
        let gaps = Rules.gaps(mine, vehicleID: vehicleID, startingInMonthOf: now).count
        var deadline = false
        var gapsFirst = false
        if let running = store.running {
            title = T("inbox.head.running", running.start.timeShort)
            line = open.isEmpty ? nil : TN("inbox.head.open", open.count)
            tone = .missing
        } else if let first = open.first {
            title = TN("inbox.head.open", open.count)
            line = T("inbox.head.due", Rules.deadline(of: first).dayMonthName) + " · " + DueText.word(Rules.daysLeft(first, now: now))
            tone = .missing
            deadline = true
        } else if incomplete > 0 {
            title = TN("inbox.incomplete.title", incomplete)
            line = nil
            tone = .missing
        } else if gaps > 0 {
            title = TN("trips.gaps", gaps)
            line = T("inbox.head.gaps")
            tone = .missing
            gapsFirst = true
        } else if mine.isEmpty {
            title = T("inbox.head.first")
            line = nil
            tone = .missing
        } else {
            title = T("inbox.head.done")
            line = T("inbox.head.done.sub")
            tone = .done
        }
        showsDeadline = deadline
        hasGaps = gapsFirst
    }
}

extension Rules {
    /// Lücken, nach denen im Monat von `date` weitergefahren wurde (ältere mahnt die Startseite nicht mehr an).
    static func gaps(_ trips: [Trip], vehicleID: String, startingInMonthOf date: Date,
                     calendar: Calendar = .current) -> [OdometerGap] {
        let current = Set(trips.filter { calendar.isDate($0.start, equalTo: date, toGranularity: .month) }.map(\.id))
        return gaps(trips, vehicleID: vehicleID).filter { current.contains($0.beforeTripID) }
    }
}

/// Erklärung der 7-Tage-Frist: die letzten sieben Tage mit den offenen Fahrten, darunter der Text.
struct DeadlineSheet: View {
    let open: [Trip]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                WegCloseButton { dismiss() }
                Text(T("inbox.deadline.title")).weg(.screenTitle).foregroundStyle(W.fg)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if !typeSize.isAccessibilitySize { weekStrip }
                Text(T("inbox.deadline.explain")).weg(.body).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .wegMargin()
            .padding(.vertical, 12)
        }
        .wegScreen()
    }

    /// Ein Fenster je Tag (heute rechts), Zahl = offene Fahrten; gelb, was bald abläuft.
    private var weekStrip: some View {
        let days = InboxView.weekDays(open, today: Calendar.current.startOfDay(for: .now))
        return HStack(spacing: 6) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in cell(day) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("inbox.week.a11y", days.filter { $0.count > 0 }.count))
    }

    private func cell(_ day: InboxView.WeekDay) -> some View {
        let fill: Color = day.count == 0 ? W.soft : (day.urgent ? W.ac2 : W.drum)
        let ink: Color = day.urgent ? W.onAc2 : Color.white
        return VStack(spacing: 4) {
            Text(verbatim: day.count == 0 ? " " : String(day.count)).weg(.figure).foregroundStyle(ink)
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(fill, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
            Text(day.date.formatted(.dateTime.weekday(.short).locale(WegLanguage.locale))).weg(.small)
            Text(day.date.formatted(.dateTime.day().locale(WegLanguage.locale))).weg(.small)
        }
        .foregroundStyle(W.mute)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}

/// Begründung eines Vorschlags in Worten.
enum BasisText {
    /// Kurz für die Liste („gespeicherter Ort“, „in der Arbeitszeit“).
    static func short(_ basis: SuggestionBasis) -> String {
        switch basis {
        case .place: return T("basis.place.short")
        case .homeWork: return T("basis.homeWork.short")
        case .earlierTrip: return T("basis.earlier.short")
        case .inWorkHours: return T("basis.inHours.short")
        case .outsideWorkHours: return T("basis.outHours.short")
        case .noWorkHours: return T("basis.none.short")
        }
    }

    /// Ganzer Satz für „weil: …“ beim Einordnen.
    static func long(_ basis: SuggestionBasis) -> String {
        switch basis {
        case .place(let name): return T("basis.place", name)
        case .homeWork: return T("basis.homeWork")
        case .earlierTrip(let to): return T("basis.earlier", to)
        case .inWorkHours(let a, let b): return T("basis.inHours", a, b)
        case .outsideWorkHours(let a, let b): return T("basis.outHours", a, b)
        case .noWorkHours: return T("basis.none")
        }
    }
}

extension LogbookStore {
    func suggestionBasis(for trip: Trip) -> SuggestionBasis {
        Rules.suggestionBasis(for: trip, history: trips, places: places, workHours: workHours)
    }
}
