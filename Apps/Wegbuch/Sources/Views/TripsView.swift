import SwiftUI
import PhotoCore

/// „Fahrten“ (Entwurf Fahrten A1): Buch nach Monat, lückenlos, Lücken als gelbe Zeile, Korrekturen sichtbar.
struct TripsView: View {
    @Environment(LogbookStore.self) private var store
    @Binding var sheet: Sheet?

    var body: some View {
        let vehicleID = store.activeVehicleID
        let trips = store.trips.filter { $0.vehicleID == vehicleID }
        let gaps = Rules.gaps(trips, vehicleID: vehicleID)
        let months = Dictionary(grouping: trips) { Calendar.current.dateInterval(of: .month, for: $0.start)?.start ?? $0.start }
        NavigationStack {
            List {
                if store.vehicles.count > 1 {
                    Picker(T("trips.vehicle"), selection: Binding(get: { store.activeVehicleID }, set: { store.selectVehicle($0) })) {
                        ForEach(store.vehicles) { Text($0.name).tag($0.id) }
                    }
                }
                if let problem = store.chainProblem {
                    Section { Label(chainText(problem), systemImage: "exclamationmark.octagon.fill").foregroundStyle(.red) }
                }
                if trips.isEmpty {
                    EmptyStateView(systemImage: "list.bullet.rectangle", title: T("trips.empty.title"),
                                   message: T("trips.empty.message"), actionTitle: T("plus.manual")) { sheet = .newTrip }
                        .listRowBackground(Color.clear)
                }
                ForEach(months.keys.sorted(by: >), id: \.self) { month in
                    Section(month.monthYear) {
                        ForEach((months[month] ?? []).sorted { $0.startTime > $1.startTime }) { trip in
                            if let gap = gaps.first(where: { gapFollows($0, trip, in: trips) }) {
                                GapRow(gap: gap)
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                            }
                            NavigationLink(value: trip.id) {
                                TripCard(trip: trip)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("tab.trips"))
            .navigationDestination(for: UUID.self) { id in
                if let trip = store.trips.first(where: { $0.id == id }) {
                    TripDetailView(trip: trip, sheet: $sheet)
                }
            }
        }
    }

    /// Die Lücke steht über der Fahrt, die nach ihr beginnt (Liste ist neueste zuerst).
    private func gapFollows(_ gap: OdometerGap, _ trip: Trip, in trips: [Trip]) -> Bool {
        guard let start = trip.odoStart else { return false }
        return abs(start - gap.toKm) < 0.01 && !trip.deleted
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
        List {
            Section {
                KeyValueRow(T("field.date"), value: "\(trip.start.dayShort) · \(trip.start.timeShort)–\(trip.end.timeShort)")
                KeyValueRow(T("field.from"), value: trip.from.isEmpty ? "–" : trip.from)
                KeyValueRow(T("field.to"), value: trip.to.isEmpty ? "–" : trip.to)
                KeyValueRow(T("field.odoStart"), value: trip.odoStart?.odo ?? "–")
                KeyValueRow(T("field.odoEnd"), value: trip.odoEnd?.odo ?? "–")
                KeyValueRow(T("field.km"), value: trip.distance.km)
            }
            Section {
                KeyValueRow(T("field.purpose"), value: trip.purpose.map { T($0.titleKey) } ?? T("report.open"))
                if !trip.reason.isEmpty { KeyValueRow(T("field.reason"), value: trip.reason) }
                if !trip.partner.isEmpty { KeyValueRow(T("field.partner"), value: trip.partner) }
                if !trip.detour.isEmpty { KeyValueRow(T("field.detour"), value: trip.detour) }
                if !trip.note.isEmpty { KeyValueRow(T("field.note"), value: trip.note) }
                let missing = Rules.missing(trip)
                if !missing.isEmpty && !trip.deleted {
                    Label(T("trip.missing", missing.map { T($0.titleKey) }.joined(separator: ", ")), systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Palette.signalText)
                }
            }
            Section(T("detail.history")) {
                let history = store.history(of: trip.id)
                if history.isEmpty {
                    Text(T("detail.history.none")).foregroundStyle(Palette.muted)
                }
                ForEach(history) { entry in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.reason ?? "").textRole(.bodyStrong)
                        Text(T("detail.history.when", entry.date.dayShort, entry.date.timeShort,
                               Rules.delayDays(changedAt: entry.date, trip: trip)))
                            .font(.caption)
                            .foregroundStyle(Palette.muted)
                    }
                }
            }
            if !trip.deleted {
                Section {
                    Button(T("detail.change")) { sheet = .edit(trip) }
                }
            }
        }
        .navigationTitle([trip.from, trip.to].filter { !$0.isEmpty }.joined(separator: " → "))
        .navigationBarTitleDisplayMode(.inline)
    }
}
