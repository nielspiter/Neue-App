import SwiftUI
import SwiftData
import PhotoCore

/// Logbuch (Entwurf A „Klappziffer-Zähler + Liste“, SOLL.md P5): Flüge, Kilometer, Stunden als Klappziffern,
/// „Einmal um die Erde“-Band, Flughäfen/Länder/Airlines, Liste der letzten Flüge, Export als Tabelle (Plus).
struct LogbookView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Query(sort: \Flight.scheduledDeparture, order: .reverse) private var flights: [Flight]
    @State private var year = Calendar.current.component(.year, from: .now)
    @State private var allYears = false
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize

    private var stats: LogbookStats { LogbookStats.make(flights, year: allYears ? nil : year, now: now) }
    private var flown: [Flight] {
        flights.filter { !$0.isSample && $0.isFlown(now: now) }
            .filter { allYears || Calendar.current.component(.year, from: $0.scheduledDeparture) == year }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) {
                        PageTitle(text: allYears ? T("log.titleAll") : T("log.title", String(year)))
                        Menu {
                            Button(T("log.all")) { allYears = true }
                            ForEach(years, id: \.self) { y in Button(String(y)) { allYears = false; year = y } }
                        } label: {
                            HStack(spacing: 4) {
                                Text(T("log.change"))
                                Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold))
                            }
                                .frame(minHeight: 44)
                                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                                .font(Typo.text(14, .semibold))
                                .foregroundStyle(Palette.accent)
                        }
                    }
                    counters
                    places
                    if flown.isEmpty {
                        Text(T("log.empty")).font(Typo.text(15)).foregroundStyle(Palette.ink).padding(.vertical, 16)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    let shown = Array(flown.prefix(30))
                    let longest = shown.compactMap(\.distanceKm).max() ?? 0
                    ForEach(shown, id: \.uuid) { strecke($0, longest: longest) }
                    exportButton.padding(.top, 16)
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { FlightDetailView(flight: f) }
            }
        }
    }

    private var years: [Int] {
        let ys = Set(flights.filter { !$0.isSample }.map { Calendar.current.component(.year, from: $0.scheduledDeparture) })
        return ys.sorted(by: >)
    }

    /// Große leichte Kilometerzahl frei auf dem Grund, darunter Flüge und Stunden als Satz, dann „Einmal um die Erde“
    /// als durchgehende Linie mit Flugzeug.
    private var counters: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                BigAmount(stats.km.whole)
                Text("km").font(Typo.light(22)).foregroundStyle(Palette.muted)
            }
            .padding(.top, 6)
            Text(T("log.summary", stats.flights, "\(stats.minutes / 60) h"))
                .font(Typo.text(15)).foregroundStyle(Palette.muted).padding(.top, 2)

            let share = min(1, stats.km / LogbookStats.earthCircumferenceKm)
            RouteTrace(share: share, ahead: true, plane: 26).padding(.top, 20)
            FlexRow {
                FieldLabel(text: T("log.earth"))
                FlexGap()
                FieldLabel(text: stats.km >= LogbookStats.earthCircumferenceKm
                           ? T("log.earthDone", (stats.km - LogbookStats.earthCircumferenceKm).whole)
                           : T("log.earthLeft", (LogbookStats.earthCircumferenceKm - stats.km).whole))
            }
            .padding(.top, 2)
        }
        .padding(.bottom, 6)
        .accessibilityElement(children: .combine)
    }

    /// Drei Zahlen nebeneinander statt drei Zeilen.
    private var places: some View {
        FlexRow(alignment: .top, spacing: 8) {
            place(stats.airports.count, T("log.airports"))
            place(stats.countries.count, T("log.countries"))
            place(stats.airlines.count, T("log.airlines"))
        }
        .padding(.top, 24).padding(.bottom, 18)
    }

    private func place(_ n: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(n)").font(Typo.light(28, .title)).foregroundStyle(Palette.ink)
            Text(label).font(Typo.text(13)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Länge der Linie im Verhältnis zum weitesten Flug; ein Rest bleibt immer sichtbar.
    static func share(_ km: Double?, longest: Double) -> Double {
        guard let km, longest > 0 else { return 0.12 }
        return min(1, max(0.12, km / longest))
    }

    /// Ein Flug: Strecke, darunter die Linie so lang wie der Flug weit war, mit Flugzeug am Ende.
    private func strecke(_ f: Flight, longest: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: f.uuid) {
                VStack(alignment: .leading, spacing: 6) {
                    FlexRow(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(f.originAirport?.city ?? f.origin) → \(f.destinationAirport?.city ?? f.destination)")
                            .font(Typo.text(17, .semibold, .headline)).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        FlexGap()
                        Text(f.distanceKm.map { $0.whole + " km" } ?? "–").font(Typo.mono(15))
                    }
                    RouteTrace(share: Self.share(f.distanceKm, longest: longest))
                }
                .foregroundStyle(Palette.ink)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            FlexRow(spacing: 8) {
                Text(f.scheduledDeparture.day(.dateTime.day().month(.abbreviated), in: f.originAirport?.timeZone) + "\u{00A0}· " + f.displayNumber)
                    .font(Typo.text(13).monospacedDigit()).foregroundStyle(Palette.muted)
                FlexGap()
                if f.rights.amount > 0, f.claimedAt == nil {
                    // Dieselbe Handlung und dasselbe Wort wie unter „Rechte“.
                    Button { nav.rightsFlight = f.uuid; nav.tab = .rights } label: {
                        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 0) {
                            Text(f.arrivalIsEstimate ? T("rights.addArrival") : T("rights.demand", Double(f.rights.amount).money())).font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent)
                            Text(T("rights.likely")).font(Typo.label).foregroundStyle(Palette.muted)
                        }
                        .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(minHeight: 32)
        }
        .padding(.top, 16).padding(.bottom, 8)
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    @ViewBuilder
    private var exportButton: some View {
        if core.purchases.hasAccess {
            ShareLink(item: LogbookStats.csv(flown), preview: SharePreview(T("log.export"))) { Text(T("log.export")) }
                .buttonStyle(BlockButtonStyle(outlined: true))
        } else {
            Button(T("log.export") + " · Plus") { Kasse.shared.offen = true }
                .buttonStyle(BlockButtonStyle(outlined: true))
        }
    }
}
