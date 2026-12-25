import SwiftUI
import PhotoCore

/// „Fahrten“: der Monat als Band aller Kilometer, darunter die Kette der Stände. Jede Fahrt hängt zwischen zwei Ständen;
/// wo Kilometer fehlen, bleibt die Kette sichtbar offen und lässt sich mit einem Tipp schließen.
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
        let gaps = Rules.gaps(all, vehicleID: vehicleID).filter { gap in list.contains { $0.id == gap.beforeTripID } }
        let conflicts = Rules.odoConflicts(all, vehicleID: vehicleID)
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PeriodTabs(labels: months.map { $0.monthTab }, selected: months.firstIndex(of: selected) ?? 0,
                               fromEnd: true) { month = months[$0] }
                    Text(selected.monthTitle).weg(.screenTitle).foregroundStyle(W.fg)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 10)
                    vehicleSwitch
                    monthBand(list, gaps: gaps)
                        .padding(.top, 14)
                    if let problem = store.chainProblem {
                        Text(chainText(problem)).weg(.bodyStrong).foregroundStyle(W.danger)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 14)
                    }
                    if list.isEmpty {
                        empty.padding(.top, 28)
                    } else {
                        chain(Rules.chainItems(list, gaps: gaps), conflicts: conflicts)
                            .padding(.top, 26)
                    }
                }
                .wegMargin()
                .padding(.top, 8)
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

    // MARK: Kopf

    @ViewBuilder
    private var vehicleSwitch: some View {
        let label = Text(vehicleLine(store.activeVehicle)).weg(.body).multilineTextAlignment(.leading)
        if store.vehicles.count > 1 {
            Menu {
                Picker(T("trips.vehicle"), selection: Binding(get: { store.activeVehicleID }, set: { store.selectVehicle($0) })) {
                    ForEach(store.vehicles) { Text($0.name).tag($0.id) }
                }
            } label: {
                HStack(spacing: 6) {
                    label
                    Image(systemName: "chevron.down").font(.system(.footnote, weight: .bold))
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

    private func vehicleLine(_ vehicle: Vehicle?) -> String {
        guard let vehicle else { return T("vehicle.default") }
        return [vehicle.name, vehicle.plate].filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
    }

    /// Alle Kilometer des Monats: Stand am Anfang, Band, Stand am Ende, darunter der Satz „44 km eingeordnet, 51 km offen“.
    private func monthBand(_ list: [Trip], gaps: [OdometerGap]) -> some View {
        let active = list.filter { !$0.deleted }
        let openKm: Double = active.filter(\.isOpen).reduce(0) { $0 + $1.distance }
        let km: Double = active.reduce(0) { $0 + $1.distance }
        let starts: [Double] = active.compactMap(\.odoStart) + gaps.map(\.fromKm)
        let ends: [Double] = active.compactMap { $0.odoEnd ?? $0.odoStart }
        return VStack(alignment: .leading, spacing: 8) {
            if let first = starts.min(), let last = ends.max() {
                HStack {
                    StandWindow(value: first)
                    Spacer(minLength: 8)
                    StandWindow(value: last)
                }
            }
            KilometerBand(parts: Rules.band(active, gaps: gaps))
            if !active.isEmpty {
                Text(T("trips.split", (km - openKm).kmShort, openKm.kmShort)).weg(.note).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !gaps.isEmpty {
                WegWarning(TN("trips.gaps", gaps.count))
            }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            TripPicture(start: store.suggestedOdoStart(vehicleID: store.activeVehicleID), end: nil, purpose: nil)
            Text(T("trips.empty.message")).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Button { sheet = .newTrip } label: { Text(T("plus.manual")) }
                .buttonStyle(WegButtonStyle(kind: .frame))
        }
    }

    // MARK: Kette

    /// Breite der Spur, in der Stände und Strecke untereinander stehen.
    private var trackWidth: CGFloat { typeSize.isAccessibilitySize ? 14 : 66 }

    private func chain(_ items: [ChainItem], conflicts: Set<UUID>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                switch item {
                case .stand(let value):
                    StandWindow(value: value).frame(minWidth: trackWidth)
                case .trip(let trip):
                    tripRow(trip, conflict: conflicts.contains(trip.id))
                case .gap(let gap):
                    gapRow(gap)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func tripRow(_ trip: Trip, conflict: Bool) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
        return Button { path.append(trip.id) } label: {
            HStack(alignment: .top, spacing: 12) {
                PurposeLine(purpose: trip.purpose, thickness: 8, vertical: true, deleted: trip.deleted)
                    .frame(width: trackWidth)
                    .frame(maxHeight: .infinity)
                layout {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(TripText.route(trip)).weg(.bodyStrong).foregroundStyle(trip.deleted ? W.mute : W.fg)
                            .strikethrough(trip.deleted)
                        Text(verbatim: "\(trip.start.dayShort) · \(purposeLine(trip))").weg(.note).foregroundStyle(W.mute)
                        TripFlags(trip: trip, conflict: conflict)
                        if let change = lastChange(trip) {
                            Text(ChangeText.when(change.date, trip: trip)).weg(.note).foregroundStyle(W.mute)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text(TripText.km(trip)).weg(.cellFigure).foregroundStyle(trip.deleted ? W.mute : W.fg)
                        .fixedSize()
                }
                .multilineTextAlignment(.leading)
                .padding(.vertical, 12)
            }
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("trips.row.hint"))
    }

    /// Fehlende Kilometer: leeres, umrandetes Stück in der Kette, daneben „13 km fehlen“ und der Weg, sie nachzutragen.
    private func gapRow(_ gap: OdometerGap) -> some View {
        Button { sheet = .fillGap(gap.fromKm, gap.toKm) } label: {
            HStack(alignment: .top, spacing: 12) {
                Rectangle().strokeBorder(W.stroke, lineWidth: 1.5)
                    .frame(width: 10)
                    .frame(width: trackWidth)
                    .frame(maxHeight: .infinity)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    WegWarning(T("gap.missing", gap.km.kmShort))
                    Text(T("gap.add")).weg(.bodyStrong).underline().foregroundStyle(W.fg)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("gap.hint"))
    }

    /// Zweck als Wort plus Anlass („Geschäftlich · Kundentermin“); gelöschte Fahrten als „gelöscht“.
    private func purposeLine(_ trip: Trip) -> String {
        if trip.deleted { return T("trip.deleted") }
        let purpose = trip.purpose.map { T($0.titleKey) } ?? T("report.open")
        return [purpose, trip.reason.trimmed].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Letzte echte Änderung (nicht das bloße Einordnen).
    private func lastChange(_ trip: Trip) -> SealedEntry? {
        let classified = T("reason.classified")
        return store.history(of: trip.id).last(where: { ($0.reason ?? "") != classified })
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

/// Eine Fahrt groß: ihr Bild zwischen den Ständen, alle Angaben und der Verlauf ihrer Änderungen.
struct TripDetailView: View {
    @Environment(LogbookStore.self) private var store
    let tripID: UUID
    @Binding var sheet: Sheet?

    var body: some View {
        if let trip = store.trips.first(where: { $0.id == tripID }) { content(trip) }
    }

    private func content(_ trip: Trip) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(TripText.route(trip)).weg(.screenTitle).foregroundStyle(trip.deleted ? W.mute : W.fg)
                    .strikethrough(trip.deleted)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(TripText.when(trip)).weg(.body).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                TripPicture(trip, big: true)
                    .opacity(trip.deleted ? 0.5 : 1)
                    .padding(.top, 18)
                facts(trip)
                    .padding(.top, 16)
                history(trip)
                    .padding(.top, 28)
                if !trip.deleted {
                    Button { sheet = .edit(trip) } label: {
                        Text(trip.isOpen ? T("editor.title.classify") : T("detail.change"))
                    }
                    .buttonStyle(WegButtonStyle(kind: trip.isOpen ? .main : .frame))
                    .padding(.top, 24)
                }
            }
            .wegMargin()
            .padding(.top, 8)
            .padding(.bottom, 48)
        }
        .wegScreen()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func facts(_ trip: Trip) -> some View {
        let missing: [MissingField] = trip.purpose == nil ? [] : Rules.missing(trip)
        let byLocation: Bool = trip.origin == .automatic && (trip.odoStart == nil || trip.odoEnd == nil)
        VStack(alignment: .leading, spacing: 0) {
            if !missing.isEmpty && !trip.deleted {
                WegWarning(T("trip.missing", missing.map { T($0.titleKey) }.joined(separator: ", ")))
                    .padding(.vertical, 8)
            }
            WegLine(byLocation ? T("field.km.gps") : T("field.km"), TripText.km(trip))
            WegLine(T("field.purpose"), trip.deleted ? T("trip.deleted") : trip.purpose.map { T($0.titleKey) } ?? T("report.open"))
            Group {
                if !trip.reason.isEmpty { WegLine(T("field.reason"), trip.reason) }
                if !trip.partner.isEmpty { WegLine(T("field.partner"), trip.partner) }
                if !trip.detour.isEmpty { WegLine(T("field.detour"), trip.detour) }
                if !trip.note.isEmpty { WegLine(T("field.note"), trip.note) }
            }
            if store.vehicles.count > 1 { WegLine(T("trips.vehicle"), store.vehicle(trip.vehicleID)?.name ?? "–") }
            if trip.origin == .automatic { WegLine(T("field.origin"), T("trip.origin.auto")) }
        }
    }

    private func history(_ trip: Trip) -> some View {
        let lines: [ChangeLine] = store.changeLines(of: trip.id)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("detail.history")).weg(.section).foregroundStyle(W.fg)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
            if lines.isEmpty {
                Text(T("detail.history.none")).weg(.body).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            ForEach(lines) { item in changeRow(item, trip: trip) }
        }
    }

    /// Eine Korrektur: Grund, Zeitpunkt und jede geänderte Angabe mit altem (durchgestrichen) und neuem Wert.
    private func changeRow(_ item: ChangeLine, trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.entry.reason ?? "").weg(.bodyStrong).foregroundStyle(W.fg)
            ForEach(item.changes) { change in
                let spoken: String = T(change.titleKey) + ": " + change.old + " → " + change.new
                let old = Text(change.old).strikethrough().foregroundColor(W.mute)
                let new = Text(verbatim: "  " + change.new).foregroundColor(W.fg)
                let title = Text(T(change.titleKey) + ": ").foregroundColor(W.mute)
                (title + old + new).weg(.body).monospacedDigit()
                    .accessibilityLabel(spoken)
            }
            Text(ChangeText.when(item.entry.date, trip: trip) + " · " + item.entry.date.timeShort).weg(.note)
                .foregroundStyle(W.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { WegRule() }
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
