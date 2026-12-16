import SwiftUI
import PhotoCore

/// „Fahrten“ – Platz 1 „Tachokette“ (Astra, `entwuerfe/abstimmung.md` Nr. 3): Monatsreiter, Kopf mit zwei
/// Kilometer-Rollen, Liste nach Tachostand absteigend mit dem Stand als Achse links, Zweckstreifen plus Zweck als Wort,
/// Korrektur direkt unter der Fahrt, Lücke als eigene gelbe Zeile mit „Lücke prüfen“.
struct TripsView: View {
    @Environment(LogbookStore.self) private var store
    @Binding var sheet: Sheet?
    @State private var month: Date?
    @State private var path: [UUID] = []
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let vehicleID = store.activeVehicleID
        let all = store.trips.filter { $0.vehicleID == vehicleID }
        let months = monthStarts(all)
        let selected = month.flatMap { m in months.first { $0 == m } } ?? months.last ?? Self.startOfMonth(.now)
        let list = sorted(all.filter { Self.startOfMonth($0.start) == selected })
        let gaps = Rules.gaps(all, vehicleID: vehicleID)
        let shownGaps = gaps.filter { gap in list.contains { gapFollows(gap, $0) } }
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    titleRow
                        .padding(.top, 16)
                    monthTabs(months, selected: selected)
                        .padding(.top, 12)
                    header(selected, list: list, gaps: shownGaps.count)
                        .padding(.top, 24)
                        .padding(.bottom, 32)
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
                            ForEach(Array(list.enumerated()), id: \.element.id) { index, trip in
                                chainRow(trip, first: index == 0)
                                if let gap = gaps.first(where: { gapFollows($0, trip) }) {
                                    Button { sheet = .fillGap(gap.fromKm, gap.toKm) } label: {
                                        GapRow(gap: gap)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityHint(T("gap.hint"))
                                }
                            }
                            chainStart(list)
                        }
                        Text(footer(list, gaps: shownGaps))
                            .weg(.note)
                            .foregroundStyle(W.mute)
                            .padding(.top, 24)
                    }
                }
                .wegMargin()
                // Luft über der Menüleiste, damit die letzte Zeile ganz frei steht.
                .padding(.bottom, 48)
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
                HStack(spacing: 4) {
                    ForEach(months, id: \.self) { m in
                        let active = m == selected
                        Button {
                            month = m
                            Haptics.tick()
                        } label: {
                            Text(m.monthShort)
                                .weg(.label)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .foregroundStyle(active ? W.ac : W.mute)
                                .background(active ? W.acTint : Color.clear, in: Capsule(style: .continuous))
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
                .foregroundStyle(W.mute)
                .fixedSize()
            }
        }
    }

    /// Kopf: „Fahrten“ groß, rechts das Fahrzeug (bei mehreren als Auswahl).
    private var titleRow: some View {
        WegHeader(title: T("tab.trips")) {
            vehicleSwitch
        }
    }

    @ViewBuilder
    private var vehicleSwitch: some View {
        let label = Text(vehicleLine(store.activeVehicle)).weg(.body).lineLimit(1).minimumScaleFactor(0.8)
        if store.vehicles.count > 1 {
            Menu {
                Picker(T("trips.vehicle"), selection: Binding(get: { store.activeVehicleID }, set: { store.selectVehicle($0) })) {
                    ForEach(store.vehicles) { Text($0.name).tag($0.id) }
                }
            } label: {
                HStack(spacing: 4) {
                    label
                    Image(systemName: "chevron.down").font(.footnote.weight(.medium))
                }
                .foregroundStyle(W.fg)
            }
            .accessibilityLabel(T("more.vehicle.switch"))
        } else {
            label.foregroundStyle(W.fg)
        }
    }

    /// Monat links („Dezember“), rechts die Kilometer des Monats groß; darunter „1 Lücken · 4 offen“.
    private func header(_ month: Date, list: [Trip], gaps: Int) -> some View {
        let active = list.filter { !$0.deleted }
        let km = active.reduce(0.0) { $0 + $1.distance }
        let open = active.filter(\.isOpen).count
        let name = Text(month.monthName)
            .font(.system(.title3, design: .default, weight: .bold))
            .foregroundStyle(W.fg)
            .accessibilityAddTraits(.isHeader)
        let total = HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(km.kmShort).weg(.display).monospacedDigit().foregroundStyle(W.fg)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(T("unit.km")).weg(.body).foregroundStyle(W.mute)
        }
        .accessibilityElement(children: .combine)
        return VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) { name; Spacer(minLength: 8); total }
                VStack(alignment: .leading, spacing: 4) { name; total }
            }
            Text(T("trips.summary", gaps, open)).weg(.note).monospacedDigit().foregroundStyle(W.mute)
        }
    }

    private func vehicleLine(_ vehicle: Vehicle?) -> String {
        guard let vehicle else { return T("vehicle.default") }
        return [vehicle.name, vehicle.plate].filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
    }

    // MARK: Kette

    /// Eine Fahrt als Glied der Tachokette in der Randspalte (Design A1 Buchfalz): links der Tachostand, Doppelfalz,
    /// rechts „Von → Nach“ fett mit den Kilometern rechtsbündig, darunter „Datum · Zweck“, Korrektur in Kobalt darunter.
    /// Bei großer Schrift steht der Tachostand über der Fahrt (die Randspalte stapelt selbst).
    private func chainRow(_ trip: Trip, first: Bool) -> some View {
        let change = lastChange(trip)
        let large = typeSize.isAccessibilitySize
        return Button { path.append(trip.id) } label: {
            MarginRow(capStart: first, muted: trip.deleted, bottom: 28) {
                Text((trip.odoEnd ?? trip.odoStart)?.odo ?? "–")
                    .weg(.body)
                    .monospacedDigit()
                    .foregroundStyle(trip.deleted ? W.mute : W.fg)
            } content: {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        // Ortsnamen einzeilig mit Kürzung (bei Bedienungshilfen-Größen zweizeilig).
                        Text(TripText.route(trip))
                            .weg(.bodyStrong)
                            .strikethrough(trip.deleted)
                            .foregroundStyle(trip.deleted ? W.mute : W.fg)
                            .lineLimit(large ? 2 : 1)
                            .truncationMode(.tail)
                        Spacer(minLength: 8)
                        Text(trip.distance > 0 ? trip.distance.kmShort + " " + T("unit.km") : "–")
                            .weg(.body)
                            .monospacedDigit()
                            .foregroundStyle(W.fg)
                            .fixedSize()
                    }
                    Text(verbatim: "\(trip.start.dayMonth) · \(purposeLine(trip))")
                        .weg(.body)
                        .foregroundStyle(W.mute)
                        .lineLimit(large ? 3 : 1)
                        .truncationMode(.tail)
                    if !trip.deleted && (Rules.classifiedLate(trip) || (!Rules.missing(trip).isEmpty && trip.purpose != nil)) {
                        HStack(spacing: 6) { TripFlags(trip: trip) }
                    }
                    if let change {
                        correctionLine(change, trip: trip)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("trips.row.hint"))
    }

    /// Zweck als Wort plus Anlass („Geschäftlich · Kundentermin“); gelöschte Fahrten als „gelöscht“.
    private func purposeLine(_ trip: Trip) -> String {
        if trip.deleted { return T("trip.deleted") }
        let purpose = trip.purpose.map { T($0.titleKey) } ?? T("report.open")
        return [purpose, trip.reason.trimmed].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Korrektur als feine Zeile in Kobalt („29.11. · Korrektur +3 Tage“), darunter der Grund.
    /// Antippen der Fahrt öffnet den ganzen Verlauf (Fahrtdetail).
    private func correctionLine(_ entry: SealedEntry, trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(T("trips.correction", entry.date.dayMonth, Rules.delayDays(changedAt: entry.date, trip: trip)))
                .weg(.note)
                .foregroundStyle(W.ac)
            if let reason = entry.reason, !reason.trimmed.isEmpty {
                Text(reason).weg(.note).foregroundStyle(W.mute).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 2)
    }

    /// Letzte echte Änderung (nicht das bloße Einordnen).
    private func lastChange(_ trip: Trip) -> SealedEntry? {
        let classified = T("reason.classified")
        return store.history(of: trip.id).last(where: { ($0.reason ?? "") != classified })
    }

    /// Unteres Ende der Kette: kleinster Anfangsstand des Ausschnitts (mit Kilometerpfosten am Falz).
    @ViewBuilder
    private func chainStart(_ list: [Trip]) -> some View {
        if let first = list.filter({ !$0.deleted }).compactMap(\.odoStart).min() {
            MarginRow(capEnd: true, bottom: 0) {
                Text(first.odo).weg(.bodyStrong).monospacedDigit().foregroundStyle(W.fg)
            } content: {
                Text(T("trips.chain.start"))
                    .weg(.body)
                    .foregroundStyle(W.ac)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func footer(_ list: [Trip], gaps: [OdometerGap]) -> String {
        let active = list.filter { !$0.deleted }
        let km = active.reduce(0.0) { $0 + $1.distance }
        let changes = list.filter { lastChange($0) != nil }.count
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
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(W.onAc2)
                        .background(W.ac2, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                Text(T("detail.history")).weg(.label).foregroundStyle(W.mute).padding(.top, 4)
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
                        .overlay(alignment: .bottom) { WegRule() }
                    }
                }
                .padding(.horizontal, 12)
                .wegFrame()
                if !trip.deleted {
                    BlockButton(title: T("detail.change"), glyph: .pencil, outlined: true) { sheet = .edit(trip) }
                }
            }
            .padding(16)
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
