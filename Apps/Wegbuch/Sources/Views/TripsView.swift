import SwiftUI
import PhotoCore

/// „Fahrten“ – Platz 1 „Tacho-Kette mit Lücke“ (`entwuerfe/bilder/fahrten-2.jpg`): Monatsreiter, Kopf mit zwei
/// Kilometer-Rollen, Liste nach Tachostand absteigend mit Zweckstreifen, Lücken als gelbe Zeile, Änderungen sichtbar.
struct TripsView: View {
    @Environment(LogbookStore.self) private var store
    @Binding var sheet: Sheet?
    @State private var month: Date?
    @State private var path: [UUID] = []

    var body: some View {
        let vehicleID = store.activeVehicleID
        let all = store.trips.filter { $0.vehicleID == vehicleID }
        let months = monthStarts(all)
        let selected = month.flatMap { m in months.first { $0 == m } } ?? months.last ?? Self.startOfMonth(.now)
        let list = sorted(all.filter { Self.startOfMonth($0.start) == selected })
        let gaps = Rules.gaps(all, vehicleID: vehicleID)
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    monthTabs(months, selected: selected)
                        .padding(.top, 8)
                    header(selected, list: list)
                        .padding(.top, 12)
                        .padding(.bottom, 10)
                    if let problem = store.chainProblem {
                        Text(chainText(problem))
                            .weg(.bodyStrong)
                            .foregroundStyle(W.danger)
                            .padding(.bottom, 8)
                    }
                    if list.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            WegRule(thick: true)
                            Text(T("trips.empty.message")).weg(.body).foregroundStyle(W.fg)
                            BlockButton(title: T("plus.manual"), glyph: .pencil, outlined: true) { sheet = .newTrip }
                        }
                    } else {
                        VStack(spacing: 0) {
                            ForEach(list) { trip in
                                chainRow(trip)
                                if let gap = gaps.first(where: { gapFollows($0, trip) }) {
                                    Button { sheet = .fillGap(gap.fromKm, gap.toKm) } label: { GapRow(gap: gap) }
                                        .buttonStyle(.plain)
                                        .accessibilityHint(T("gap.hint"))
                                }
                            }
                        }
                        .overlay { Rectangle().strokeBorder(W.line, lineWidth: W.hairline) }
                        Text(footer(list, gaps: gaps.filter { gap in list.contains { gapFollows(gap, $0) } }))
                            .weg(.note)
                            .foregroundStyle(W.mute)
                            .padding(.top, 10)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 24)
            }
            .wegScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.trips"))
            .navigationDestination(for: UUID.self) { id in
                if let trip = store.trips.first(where: { $0.id == id }) {
                    TripDetailView(trip: trip, sheet: $sheet)
                }
            }
        }
    }

    // MARK: Kopf

    private func monthTabs(_ months: [Date], selected: Date) -> some View {
        HStack(alignment: .center, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(months, id: \.self) { m in
                        let active = m == selected
                        Button {
                            month = m
                            Haptics.tick()
                        } label: {
                            VStack(spacing: 4) {
                                Text(m.monthShort).weg(.label)
                                Rectangle().fill(active ? W.ac : Color.clear).frame(height: 4)
                            }
                            .foregroundStyle(active ? W.fg : W.mute)
                            .fixedSize()
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(m.monthYear)
                        .accessibilityAddTraits(active ? [.isSelected] : [])
                    }
                }
            }
            .defaultScrollAnchor(.trailing)
            if store.chainProblem == nil {
                HStack(spacing: 4) {
                    WegIcon(kind: .lock, size: 13, lineWidth: 1.6)
                    Text(T("trips.chain.ok")).weg(.note)
                }
                .foregroundStyle(W.fg)
                .fixedSize()
            }
        }
    }

    private func header(_ month: Date, list: [Trip]) -> some View {
        let vehicle = store.activeVehicle
        let startOdo = list.filter { !$0.deleted }.compactMap(\.odoStart).min()
        let nowOdo = store.suggestedOdoStart(vehicleID: store.activeVehicleID)
        let title = VStack(alignment: .leading, spacing: 2) {
            Text(month.monthName).weg(.hero).foregroundStyle(W.fg)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 6) {
                Text(vehicleLine(vehicle)).weg(.note).foregroundStyle(W.mute)
                if store.vehicles.count > 1 {
                    Menu {
                        Picker(T("trips.vehicle"), selection: Binding(get: { store.activeVehicleID }, set: { store.selectVehicle($0) })) {
                            ForEach(store.vehicles) { Text($0.name).tag($0.id) }
                        }
                    } label: {
                        Text(T("more.vehicle.switch")).weg(.noteStrong).underline().foregroundStyle(W.fg)
                    }
                }
            }
        }
        let rolls = VStack(alignment: .trailing, spacing: 4) {
            rollLine(T("trips.odo.start", month.dayMonth), startOdo)
            rollLine(T("trips.odo.now"), nowOdo)
        }
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .top) { title; Spacer(minLength: 8); rolls }
            VStack(alignment: .leading, spacing: 10) { title; rolls }
        }
    }

    private func rollLine(_ label: String, _ value: Double?) -> some View {
        HStack(spacing: 6) {
            Text(label).weg(.note).foregroundStyle(W.mute)
            KmRoll(value: value, compact: true)
        }
    }

    private func vehicleLine(_ vehicle: Vehicle?) -> String {
        guard let vehicle else { return T("vehicle.default") }
        return [vehicle.name, vehicle.plate].filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
    }

    // MARK: Kette

    private func chainRow(_ trip: Trip) -> some View {
        let change = changeNote(trip)
        return Button { path.append(trip.id) } label: {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(trip.odoEnd?.odo ?? "–").weg(.cellFigure).monospacedDigit()
                        Text(trip.start.dayMonth).weg(.note).foregroundStyle(W.mute)
                    }
                    .foregroundStyle(W.fg)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .frame(width: 104, alignment: .leading)
                    PurposeFill(purpose: trip.deleted ? Purpose?.some(.privat) : trip.purpose)
                        .frame(width: 6)
                        .frame(maxHeight: .infinity)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(TripText.route(trip))
                            .weg(.bodyStrong)
                            .strikethrough(trip.deleted)
                            .foregroundStyle(W.fg)
                            .lineLimit(2)
                        if let change {
                            HStack(spacing: 4) {
                                WegIcon(kind: .pencil, size: 12, lineWidth: 1.4)
                                Text(change).weg(.note)
                            }
                            .foregroundStyle(W.fg)
                        }
                        HStack(spacing: 6) { TripFlags(trip: trip) }
                    }
                    .padding(.vertical, 10)
                    .padding(.leading, 12)
                    Spacer(minLength: 8)
                    Text(trip.distance > 0 ? trip.distance.kmShort : "–")
                        .weg(.cellFigure)
                        .monospacedDigit()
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
        .accessibilityHint(T("trips.row.hint"))
    }

    /// „geändert +3 Tage · Zweck ergänzt“: nur echte Änderungen (nicht das bloße Einordnen) und späte Einordnung.
    private func changeNote(_ trip: Trip) -> String? {
        let history = store.history(of: trip.id)
        let classified = T("reason.classified")
        if let last = history.last(where: { ($0.reason ?? "") != classified }) {
            return T("trips.changed", Rules.delayDays(changedAt: last.date, trip: trip), last.reason ?? "")
        }
        return nil
    }

    private func footer(_ list: [Trip], gaps: [OdometerGap]) -> String {
        let active = list.filter { !$0.deleted }
        let km = active.reduce(0.0) { $0 + $1.distance }
        let changes = list.filter { changeNote($0) != nil }.count
        return T("trips.footer", km.kmShort, active.count, gaps.count, changes)
    }

    /// Liste nach Tachostand absteigend; Fahrten ohne Stand nach Datum dahinter.
    private func sorted(_ trips: [Trip]) -> [Trip] {
        trips.sorted { a, b in
            switch (a.odoEnd ?? a.odoStart, b.odoEnd ?? b.odoStart) {
            case let (x?, y?): return x == y ? a.startTime > b.startTime : x > y
            case (.some, .none): return true
            case (.none, .some): return false
            case (.none, .none): return a.startTime > b.startTime
            }
        }
    }

    /// Die Lücke steht unter der Fahrt, die nach ihr beginnt (Liste ist höchster Stand zuerst).
    private func gapFollows(_ gap: OdometerGap, _ trip: Trip) -> Bool {
        guard let start = trip.odoStart else { return false }
        return abs(start - gap.toKm) < 0.01 && !trip.deleted
    }

    private func monthStarts(_ trips: [Trip]) -> [Date] {
        var set = Set(trips.map { Self.startOfMonth($0.start) })
        set.insert(Self.startOfMonth(.now))
        return set.sorted()
    }

    static func startOfMonth(_ date: Date) -> Date {
        Calendar.current.dateInterval(of: .month, for: date)?.start ?? date
    }

    private func chainText(_ problem: SealedChain.Problem) -> String {
        if case .broken(let line) = problem { return T("chain.broken", line + 1) }
        return T("error.chain")
    }
}

/// Fahrtdetail mit allen Angaben und dem Änderungsverlauf (in der App, nicht nur im PDF).
struct TripDetailView: View {
    @Environment(LogbookStore.self) private var store
    let trip: Trip
    @Binding var sheet: Sheet?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(TripText.route(trip)).weg(.screenTitle).foregroundStyle(W.fg)
                    .strikethrough(trip.deleted)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    line(T("field.date"), TripText.when(trip))
                    line(T("field.from"), trip.from.isEmpty ? "–" : trip.from)
                    line(T("field.to"), trip.to.isEmpty ? "–" : trip.to)
                    line(T("field.odoStart"), trip.odoStart?.odo ?? "–")
                    line(T("field.odoEnd"), trip.odoEnd?.odo ?? "–")
                    let byLocation = trip.origin == .automatic && (trip.odoStart == nil || trip.odoEnd == nil)
                    line(byLocation ? T("field.km.gps") : T("field.km"), trip.distance.km, last: trip.origin != .automatic)
                    if trip.origin == .automatic { line(T("field.origin"), T("trip.origin.auto"), last: true) }
                }
                .padding(.horizontal, 12)
                .wegFrame()
                VStack(spacing: 0) {
                    line(T("field.purpose"), trip.purpose.map { T($0.titleKey) } ?? T("report.open"),
                         last: trip.reason.isEmpty && trip.partner.isEmpty && trip.detour.isEmpty && trip.note.isEmpty)
                    if !trip.reason.isEmpty { line(T("field.reason"), trip.reason) }
                    if !trip.partner.isEmpty { line(T("field.partner"), trip.partner) }
                    if !trip.detour.isEmpty { line(T("field.detour"), trip.detour) }
                    if !trip.note.isEmpty { line(T("field.note"), trip.note, last: true) }
                }
                .padding(.horizontal, 12)
                .wegFrame()
                let missing = Rules.missing(trip)
                if !missing.isEmpty && !trip.deleted {
                    Text(T("trip.missing", missing.map { T($0.titleKey) }.joined(separator: ", ")))
                        .weg(.noteStrong)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(W.onAc2)
                        .background(W.ac2)
                }
                Text(T("detail.history")).weg(.label).foregroundStyle(W.fg).padding(.top, 4)
                VStack(alignment: .leading, spacing: 0) {
                    let history = store.history(of: trip.id)
                    if history.isEmpty {
                        Text(T("detail.history.none")).weg(.body).foregroundStyle(W.mute).padding(.vertical, 10)
                    }
                    ForEach(history) { entry in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.reason ?? "").weg(.bodyStrong).foregroundStyle(W.fg)
                            Text(T("detail.history.when", entry.date.dayShort, entry.date.timeShort,
                                   Rules.delayDays(changedAt: entry.date, trip: trip)))
                                .weg(.note)
                                .foregroundStyle(W.mute)
                        }
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .overlay(alignment: .bottom) { WegRule(dashed: true) }
                    }
                }
                .padding(.horizontal, 12)
                .wegFrame(dashed: true)
                if !trip.deleted {
                    BlockButton(title: T("detail.change"), glyph: .pencil, outlined: true) { sheet = .edit(trip) }
                }
            }
            .padding(12)
        }
        .wegScreen()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(TripText.route(trip))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func line(_ key: String, _ value: String, last: Bool = false) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(key).weg(.note).foregroundStyle(W.mute)
                Spacer(minLength: 8)
                Text(value).weg(.bodyStrong).monospacedDigit().foregroundStyle(W.fg).multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 9)
            if !last { WegRule() }
        }
        .accessibilityElement(children: .combine)
    }
}
