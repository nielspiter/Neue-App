import SwiftUI
import PhotoCore

/// „Fahrten“: Monatsreiter, Monatskarte mit den Kilometern groß und dem Satz „44 km eingeordnet, 51 km offen“, darunter
/// alle Fahrten des Monats in einer weißen Karte. Links am Rand läuft das kleine Zählwerk mit, wo Kilometer fehlen
/// stehen leere gelbe Felder. Start und Ziel stehen in zwei Zeilen, nichts wird gekürzt.
struct TripsView: View {
    @Environment(LogbookStore.self) private var store
    @Binding var sheet: Sheet?
    @State private var month: Date?
    @State private var path: [UUID] = []
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Tageswechsel: neuer Monat, neue Fristen.
        let _ = store.dayStamp
        let vehicleID = store.activeVehicleID
        let all = store.trips.filter { $0.vehicleID == vehicleID }
        let months = monthStarts(all)
        let selected = month.flatMap { m in months.first { $0 == m } } ?? months.last ?? Self.startOfMonth(.now)
        let list = sorted(all.filter { Self.startOfMonth($0.start) == selected })
        let gaps = Rules.gaps(all, vehicleID: vehicleID)
        let shownGaps = gaps.filter { gap in list.contains { $0.id == gap.beforeTripID } }
        let conflicts = Rules.odoConflicts(all, vehicleID: vehicleID)
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    titleRow
                        .padding(.top, 16)
                    monthTabs(months, selected: selected)
                        .padding(.top, 12)
                    header(selected, list: list, gaps: shownGaps.count)
                        .padding(.top, 16)
                        .padding(.bottom, W.cardGap)
                    if let problem = store.chainProblem {
                        Text(chainText(problem))
                            .weg(.bodyStrong)
                            .foregroundStyle(W.danger)
                            .padding(.bottom, 12)
                    }
                    if list.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text(T("trips.empty.message")).weg(.body).foregroundStyle(W.fg)
                                .fixedSize(horizontal: false, vertical: true)
                            BlockButton(title: T("plus.manual"), glyph: .pencil, outlined: true) { sheet = .newTrip }
                        }
                        .wegCard()
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(list.enumerated()), id: \.element.id) { index, trip in
                                if index > 0 { divider }
                                chainRow(trip, conflict: conflicts.contains(trip.id))
                                if let gap = gaps.first(where: { $0.beforeTripID == trip.id }) {
                                    divider
                                    Button { sheet = .fillGap(gap.fromKm, gap.toKm) } label: {
                                        GapRow(gap: gap)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityHint(T("gap.hint"))
                                }
                            }
                            chainStart(list)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .wegFrame()
                        Text(T("trips.footer"))
                            .weg(.note)
                            .foregroundStyle(W.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 4)
                            .padding(.top, 16)
                    }
                }
                .wegMargin()
                // Luft über der Menüleiste, damit die letzte Zeile ganz frei steht.
                .padding(.bottom, 48)
            }
            .wegScreen()
            .wegStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.trips"))
            .navigationDestination(for: UUID.self) { id in
                TripDetailView(tripID: id, sheet: $sheet)
            }
        }
    }

    /// Feine Trennlinie in der Karte, links eingerückt.
    private var divider: some View {
        WegRule().padding(.leading, 18)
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
                            Text(m.monthTab)
                                .weg(.label)
                                .fontWeight(active ? .semibold : .medium)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .foregroundStyle(active ? W.ac : W.mute)
                                .background(active ? W.acTint : Color.clear, in: Capsule(style: .continuous))
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                                .fixedSize()
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(m.monthYear)
                        .accessibilityAddTraits(active ? [.isSelected] : [])
                    }
                }
            }
            .defaultScrollAnchor(.trailing)
            if store.chainProblem == nil && !typeSize.isAccessibilitySize {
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
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                screenTitle.fixedSize()
                Spacer(minLength: 8)
                vehicleSwitch.fixedSize()
            }
            VStack(alignment: .leading, spacing: 6) {
                screenTitle
                vehicleSwitch
            }
        }
    }

    private var screenTitle: some View {
        Text(T("tab.trips")).weg(.screenTitle).foregroundStyle(W.fg)
            .minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var vehicleSwitch: some View {
        let label = Text(vehicleLine(store.activeVehicle)).weg(.note).multilineTextAlignment(.leading)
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
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(T("more.vehicle.switch"))
        } else {
            label.foregroundStyle(W.mute)
        }
    }

    /// Monatskarte: Monat klein oben, alle Kilometer des Monats groß, darunter wie viele davon eingeordnet sind.
    private func header(_ month: Date, list: [Trip], gaps: Int) -> some View {
        let active = list.filter { !$0.deleted }
        let km = active.reduce(0.0) { $0 + $1.distance }
        let openTrips = active.filter(\.isOpen)
        let openKm = openTrips.reduce(0.0) { $0 + $1.distance }
        return VStack(alignment: .leading, spacing: 4) {
            Text(month.monthName)
                .font(.system(.headline, design: .default, weight: .semibold))
                .foregroundStyle(W.fg)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(km.kmShort).weg(.display).foregroundStyle(W.fg)
                    .lineLimit(1).minimumScaleFactor(0.6)
                Text(T("unit.km")).weg(.body).foregroundStyle(W.mute)
            }
            .accessibilityElement(children: .combine)
            if !active.isEmpty {
                Text(openTrips.isEmpty ? T("inbox.empty.title") : T("trips.split", (km - openKm).kmShort, openKm.kmShort))
                    .weg(.body).monospacedDigit().foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if gaps > 0 {
                Text(TN("trips.gaps", gaps)).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .wegCard()
    }

    private func vehicleLine(_ vehicle: Vehicle?) -> String {
        guard let vehicle else { return T("vehicle.default") }
        return [vehicle.name, vehicle.plate].filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
    }

    // MARK: Kette

    /// Bei sehr großer Schrift auch das Zählwerk größer.
    private var counterSize: OdoCounter.Size { typeSize.isAccessibilitySize ? .medium : .small }

    /// Eine Fahrt als Zeile: links das Zählwerk mit dem Stand am Ende der Fahrt und die Kilometer, rechts Start,
    /// Ziel, „Datum · Zweck“ und Vermerke. Bei sehr großer Schrift untereinander.
    private func chainRow(_ trip: Trip, conflict: Bool) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        return Button { path.append(trip.id) } label: {
            layout {
                VStack(alignment: .leading, spacing: 5) {
                    OdoCounter(value: trip.odoEnd ?? trip.odoStart, size: counterSize)
                    Text(trip.distance > 0 ? trip.distance.kmShort + " " + T("unit.km") : "–")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(trip.deleted ? W.mute : W.fg)
                }
                .opacity(trip.deleted ? 0.55 : 1)
                VStack(alignment: .leading, spacing: 3) {
                    RouteLines(trip: trip)
                    Text(verbatim: "\(trip.start.dayMonth) · \(purposeLine(trip))")
                        .weg(.note)
                        .foregroundStyle(W.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    TripFlags(trip: trip, conflict: conflict, showsDeleted: false)
                    if let change = lastChange(trip) {
                        correctionLine(change, trip: trip)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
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

    /// Korrektur als ruhige Zeile („Geändert am 29.11., 3 Tage nach der Fahrt“), darunter der Grund.
    /// Antippen der Fahrt öffnet den ganzen Verlauf (Fahrtdetail).
    private func correctionLine(_ entry: SealedEntry, trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(ChangeText.when(entry.date, trip: trip))
                .weg(.note)
                .foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            if let reason = entry.reason, !reason.trimmed.isEmpty {
                Text(reason).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 2)
    }

    /// Letzte echte Änderung (nicht das bloße Einordnen).
    private func lastChange(_ trip: Trip) -> SealedEntry? {
        let classified = T("reason.classified")
        return store.history(of: trip.id).last(where: { ($0.reason ?? "") != classified })
    }

    /// Unteres Ende der Kette als letzte, ruhige Zeile der Karte: „Anfangsstand dieses Monats“ und der kleinste Stand.
    @ViewBuilder
    private func chainStart(_ list: [Trip]) -> some View {
        if let first = list.filter({ !$0.deleted }).compactMap(\.odoStart).min() {
            divider
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("trips.chain.start"))
                    .weg(.note)
                    .foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                OdoCounter(value: first, size: counterSize)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .accessibilityElement(children: .combine)
        }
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
    let tripID: UUID
    @Binding var sheet: Sheet?

    var body: some View {
        if let trip = store.trips.first(where: { $0.id == tripID }) { content(trip) }
    }

    private func content(_ trip: Trip) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(TripText.route(trip)).font(.system(.title2, design: .default, weight: .semibold)).foregroundStyle(W.fg)
                    .strikethrough(trip.deleted)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    line(T("field.date"), TripText.when(trip))
                    if store.vehicles.count > 1 {
                        line(T("trips.vehicle"), store.vehicle(trip.vehicleID)?.name ?? "–")
                    }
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
                    let lines: [ChangeLine] = store.changeLines(of: trip.id)
                    if lines.isEmpty {
                        Text(T("detail.history.none")).weg(.body).foregroundStyle(W.mute).padding(.vertical, 10)
                    }
                    ForEach(lines) { item in
                        changeRow(item, trip: trip, last: item.id == lines.last?.id)
                    }
                }
                .padding(.horizontal, 12)
                .wegFrame()
                if !trip.deleted {
                    BlockButton(title: trip.isOpen ? T("editor.title.classify") : T("detail.change"), glyph: .pencil, outlined: true) { sheet = .edit(trip) }
                }
            }
            .padding(16)
        }
        .wegScreen()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(trip.start.dayShort)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Eine Korrektur: Grund, Zeitpunkt und jede geänderte Angabe mit altem und neuem Wert.
    private func changeRow(_ item: ChangeLine, trip: Trip, last: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.entry.reason ?? "").weg(.bodyStrong).foregroundStyle(W.fg)
            Text(ChangeText.when(item.entry.date, trip: trip) + " · " + item.entry.date.timeShort)
                .weg(.note)
                .foregroundStyle(W.mute)
            ForEach(item.changes) { change in
                Text(verbatim: "\(T(change.titleKey)): \(change.old) → \(change.new)")
                    .weg(.note).monospacedDigit().foregroundStyle(W.fg)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { if !last { WegRule() } }
        .accessibilityElement(children: .combine)
    }

    /// Bezeichnung und Wert nebeneinander; passt das nicht, untereinander.
    private func line(_ key: String, _ value: String, last: Bool = false) -> some View {
        let label = Text(key).weg(.note).foregroundStyle(W.mute)
        let shown = Text(value).weg(.bodyStrong).monospacedDigit().foregroundStyle(W.fg)
        return VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    label.fixedSize()
                    Spacer(minLength: 8)
                    shown.fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    label
                    shown.multilineTextAlignment(.leading)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 9)
            if !last { WegRule() }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// „Geändert am 29.11., 3 Tage nach der Fahrt“.
enum ChangeText {
    static func when(_ date: Date, trip: Trip) -> String {
        let days = Rules.delayDays(changedAt: date, trip: trip)
        if days == 0 { return T("change.sameDay", date.dayMonth) }
        return TN("change.later", days, date.dayMonth)
    }
}
