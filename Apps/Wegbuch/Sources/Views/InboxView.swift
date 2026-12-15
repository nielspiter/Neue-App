import SwiftUI
import PhotoCore

/// Startseite „Eingang“ – Aufbau aus Platz 1 „Fristen-Tafel mit Leitpfosten“, Aussehen nach Design-Standard:
/// Kopf mit der nächsten Frist groß und leicht in Worten (Gelb nur als kleine Marke), Leitpfosten-Streifen des Monats,
/// Fristliste (Frist links), Wisch zum Einordnen, „Alle … bestätigen“ unten als Pille. Läuft eine Fahrt, steht oben
/// eine helle schwebende Pille.
struct InboxView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(AutoTracker.self) private var tracker
    @Binding var sheet: Sheet?
    /// Springt zu „Mehr“ (Schalter „Fahrten automatisch erkennen“).
    var openMore: () -> Void = {}
    @State private var confirmedCount: Int?
    @State private var explainDeadline = false
    @AppStorage("wb.swipeHintSeen") private var swipeHintSeen = false

    var body: some View {
        let open = store.openTrips
        let month = monthTrips
        NavigationStack {
            List {
                Group {
                    if let running = store.running {
                        runningBand(running)
                            .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 0, trailing: 12))
                    }
                    sign(open)
                        .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                    monthBlock(month)
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 10, trailing: 12))
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

                if open.isEmpty {
                    emptyRow
                        .listRowInsets(EdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    WegRule(thick: true)
                        .listRowInsets(EdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    ForEach(Array(open.enumerated()), id: \.element.id) { index, trip in
                        row(trip, index: index)
                            .listRowInsets(EdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button { classify(trip, .privat) } label: { Text(T("purpose.privat")) }
                                    .tint(W.pv)
                                Button { classify(trip, .commute) } label: { Text(T("purpose.commute")) }
                                    .tint(W.mute)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button { classify(trip, .business) } label: { Text(T("purpose.business")) }
                                    .tint(W.ac)
                            }
                    }
                }
                if let error = store.lastError {
                    Text(error)
                        .weg(.bodyStrong)
                        .foregroundStyle(W.danger)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 1)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) {
                    if !store.pending.isEmpty { undoBar }
                    if !open.isEmpty { bottomBar(open) }
                }
            }
            .wegScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.inbox"))
            .alert(T("inbox.deadline.title"), isPresented: $explainDeadline) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("inbox.deadline.explain"))
            }
        }
    }

    // MARK: Kopf

    /// „Fahrt läuft seit …“ als helle, schwebende Pille mit feiner Linie und leichtem Schatten.
    private func runningBand(_ running: Trip) -> some View {
        let shape = Capsule(style: .continuous)
        return Button { sheet = .record } label: {
            HStack(spacing: 8) {
                Circle().fill(W.ac).frame(width: 8, height: 8)
                Text(T("inbox.running.band", running.start.timeShort)).weg(.noteStrong).foregroundStyle(W.fg)
                Spacer(minLength: 8)
                Text(T("inbox.running.end")).weg(.noteStrong).foregroundStyle(W.ac)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(W.card, in: shape)
            .overlay(shape.strokeBorder(W.line, lineWidth: W.hairline))
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("inbox.running", running.start.timeShort))
    }

    /// Kopf: Titel, darunter die nächste Frist groß und leicht in Worten („noch 3 Tage“), darunter die Summe offener Fahrten.
    /// Gelb nur als kleine Marke, wenn die Frist morgen oder früher endet.
    private func sign(_ open: [Trip]) -> some View {
        let km = open.reduce(0.0) { $0 + $1.distance }
        let line: String = {
            if open.isEmpty {
                if let count = confirmedCount, count > 0 { return T("inbox.confirmed", count) }
                return T("inbox.empty.title")
            }
            return open.count == 1 ? T("inbox.sign.one", km.kmShort) : T("inbox.sign.many", open.count, km.kmShort)
        }()
        let nextDays: Int? = open.map { Rules.daysLeft($0, now: .now) }.min()
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("tab.inbox")).weg(.screenTitle).foregroundStyle(W.fg)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                deadlineButton(nextDays)
            }
            if let nextDays {
                Text(DueText.cell(nextDays))
                    .weg(.display)
                    .foregroundStyle(W.fg)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .padding(.top, 4)
            }
            Text(line).weg(.body).monospacedDigit().foregroundStyle(W.mute)
            autoStatus
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Kleine Statuszeile „Automatik an · zuletzt 08:41“ bzw. „aus · einschalten“; Tippen führt zu Mehr.
    private var autoStatus: some View {
        let state: AutoLine = Rules.autoLine(enabled: tracker.enabled, isOn: tracker.isOn,
                                             driving: tracker.isDriving, trips: store.trips)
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
            HStack(spacing: 6) {
                Circle().fill(dot).frame(width: 7, height: 7)
                Text(text).weg(.note).monospacedDigit().foregroundStyle(W.mute)
                    .lineLimit(1).minimumScaleFactor(0.8)
                WegIcon(kind: .arrowRight, size: 12).foregroundStyle(W.mute)
            }
            .frame(minHeight: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// „7-Tage-Frist“ als ruhiger Hinweis; bei knapper Frist mit kleinem gelben Punkt. Öffnet die Erklärung.
    private func deadlineButton(_ nextDays: Int?) -> some View {
        let urgent: Bool = (nextDays ?? Int.max) <= 1
        return Button { explainDeadline = true } label: {
            HStack(spacing: 6) {
                if urgent {
                    Circle().fill(W.ac2).frame(width: 8, height: 8)
                }
                Text(T("inbox.deadline.short")).weg(.noteStrong)
                WegIcon(kind: .arrowRight, size: 14)
            }
            .foregroundStyle(W.mute)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(W.card, in: Capsule(style: .continuous))
            .overlay(Capsule(style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("inbox.deadline.title"))
    }

    /// Fahrten des aktiven Fahrzeugs im laufenden Monat, älteste zuerst (je Fahrt ein Leitpfosten).
    private var monthTrips: [Trip] {
        let now = Date()
        return store.trips
            .filter { !$0.deleted && $0.vehicleID == store.activeVehicleID
                && Calendar.current.isDate($0.start, equalTo: now, toGranularity: .month) }
            .sorted { $0.startTime < $1.startTime }
    }

    private func monthBlock(_ month: [Trip]) -> some View {
        let km = month.reduce(0.0) { $0 + $1.distance }
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("inbox.month", Date().monthName, month.count)).weg(.label).foregroundStyle(W.mute)
                Spacer(minLength: 8)
                Text(T("inbox.month.km", km.kmShort)).weg(.label).monospacedDigit().foregroundStyle(W.fg)
            }
            if month.isEmpty {
                Text(T("inbox.month.none")).weg(.note).foregroundStyle(W.mute)
            } else {
                PostStrip(trips: month)
                PurposeLegend(withOpen: true, note: T("strip.note"))
            }
        }
    }

    // MARK: Liste

    private func row(_ trip: Trip, index: Int) -> some View {
        let days = Rules.daysLeft(trip, now: .now)
        let suggestion = store.suggestion(for: trip)
        let basis = store.suggestionBasis(for: trip)
        return Button { sheet = .edit(trip) } label: {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    DueCell(days: days, highlighted: index == 0 || days <= 1)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(trip.origin == .automatic ? TripText.when(trip) + " · " + T("trip.origin.auto") : TripText.when(trip))
                            .weg(.note).foregroundStyle(W.mute)
                        Text(TripText.destination(trip)).weg(.rowTitle).foregroundStyle(W.fg)
                            .lineLimit(2)
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            PurposeMark(purpose: suggestion.purpose)
                            Text("· " + BasisText.short(basis)).weg(.note).foregroundStyle(W.mute).lineLimit(2)
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.leading, 12)
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(trip.distance > 0 ? trip.distance.kmShort : "–").weg(.figure).monospacedDigit()
                        Text(T("unit.km")).weg(.note).foregroundStyle(W.mute)
                    }
                    .foregroundStyle(W.fg)
                    .padding(.vertical, 10)
                    .padding(.trailing, 12)
                }
                .fixedSize(horizontal: false, vertical: true)
                WegRule()
            }
            .background(W.card)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("inbox.row.hint"))
    }

    private var emptyRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            WegRule(thick: true)
            Text(T("inbox.empty.message")).weg(.body).foregroundStyle(W.fg)
            Button { sheet = .newTrip } label: {
                HStack(spacing: 8) {
                    WegIcon(kind: .pencil, size: 18)
                    Text(T("plus.manual")).weg(.button)
                }
            }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
        }
        .padding(.vertical, 6)
    }

    private func bottomBar(_ open: [Trip]) -> some View {
        VStack(spacing: 8) {
            if !swipeHintSeen {
                HStack {
                    Text(T("inbox.swipe.right")).weg(.note)
                    Spacer(minLength: 8)
                    Text(T("inbox.swipe.left")).weg(.note).multilineTextAlignment(.trailing)
                }
                .foregroundStyle(W.mute)
            }
            let split = store.confirmable
            let ready = split.ready.count
            let waiting = split.incomplete.count
            Button {
                // Mit „Rückgängig“: ins Buch erst nach 5 Sekunden (`LogbookStore.stageConfirmAll`).
                let result = store.stageConfirmAll()
                confirmedCount = result.staged
                if result.staged > 0 { Haptics.success() }
            } label: {
                HStack(spacing: 10) {
                    WegIcon(kind: .check, size: 18)
                    Text(confirmTitle(ready: ready, open: open.count))
                        .weg(.button)
                        .multilineTextAlignment(.center)
                }
            }
            .buttonStyle(WegButtonStyle(kind: .block))
            .disabled(ready == 0)
            .opacity(ready == 0 ? 0.45 : 1)
            if waiting > 0 {
                Text(waiting == 1 ? T("inbox.needsInfo.one") : T("inbox.needsInfo.many", waiting))
                    .weg(.note)
                    .foregroundStyle(W.mute)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(W.bg)
    }

    /// „Alle 3 bestätigen“, wenn alles vollständig ist; sonst „2 vollständige bestätigen“; ohne vollständige Fahrt aus.
    private func confirmTitle(ready: Int, open: Int) -> String {
        if ready == 0 { return T("inbox.confirmNone") }
        if ready == open { return open == 1 ? T("inbox.confirmOne") : T("inbox.confirmAll", open) }
        return T("inbox.confirmReady", ready)
    }

    /// Wisch: sofort aus dem Eingang, ins Buch erst nach 5 Sekunden (bis dahin „Rückgängig“).
    private func classify(_ trip: Trip, _ purpose: Purpose) {
        store.stageClassify(trip, as: purpose)
        Haptics.tick()
        swipeHintSeen = true
    }

    /// „3 eingeordnet · Rückgängig“; neue Einordnung = neue Leiste mit voller Frist.
    private var undoBar: some View {
        UndoBar(count: store.pending.count) {
            if store.undoPending() > 0 {
                Haptics.tap()
                confirmedCount = nil
            }
        }
        .id(store.pending.since ?? 0)
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .background(W.bg)
        .transition(.move(edge: .bottom).combined(with: .opacity))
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
