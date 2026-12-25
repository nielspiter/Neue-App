import SwiftUI
import SwiftData
import PhotoCore

/// Logbuch (SOLL.md P5): Kilometer groß, „Einmal um die Erde“ als Linie, Flughäfen/Länder/Airlines, Liste der letzten Flüge, Export als
/// Tabelle (Plus).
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
        Plan.flown(flights, now: now)
            .filter { allYears || Calendar.current.component(.year, from: $0.scheduledDeparture) == year }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    counters
                    if flown.isEmpty {
                        Text(T("log.empty")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                        Button(T("log.addPast")) { nav.past = true; nav.tab = .add }
                            .buttonStyle(BlockButtonStyle()).padding(.top, 24).accessibilityIdentifier("addPast")
                    } else {
                        places.padding(.top, 24)
                        let shown = Array(flown.prefix(30))
                        let longest = shown.compactMap(\.distanceKm).max() ?? 0
                        let days = Timeline(flights)
                        VStack(spacing: 0) {
                            ForEach(shown, id: \.uuid) { entry($0, claim: Claim.of($0, in: days.around($0)), longest: longest) }
                            Line()
                        }
                        .padding(.top, 24)
                        exportButton.padding(.top, 4)
                    }
                }
                .titlePlace().rand().padding(.bottom, 16)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .statusGround()
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { FlightDetailView(flight: f) }
            }
        }
    }

    /// Ohne einen einzigen geflogenen Flug gibt es kein Jahr zu wählen.
    private var hasFlown: Bool { !Plan.flown(flights, now: now).isEmpty }

    private var years: [Int] {
        let ys = Set(flights.filter { !$0.isSample }.map { Calendar.current.component(.year, from: $0.scheduledDeparture) })
        return ys.sorted(by: >)
    }

    /// Titel mit Jahr, rechts die Wahl des Jahres.
    private var head: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return VStack(alignment: .leading, spacing: 2) {
            layout {
                PageTitle(text: allYears ? T("log.titleAll") : T("log.title", String(year)))
                if hasFlown {
                    Menu {
                        Button(T("log.all")) { allYears = true }
                        ForEach(years, id: \.self) { y in Button(String(y)) { allYears = false; year = y } }
                    } label: {
                        ChoiceLabel(text: T("log.change"), schrift: .t17b).frame(minHeight: 44).contentShape(Rectangle()).padding(.vertical, -5)
                    }
                    .accessibilityIdentifier("logYear")
                }
            }
            Text(flown.isEmpty ? T("log.empty.sub") : T("log.summary", stats.flights, "\(stats.minutes / 60)\u{00A0}h")).schrift(.t15).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Große leichte Kilometerzahl, darunter „Einmal um die Erde“ als durchgehende Linie mit Flugzeug.
    private var counters: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                BigAmount(stats.km.whole)
                Text(verbatim: "km").schrift(.light22).foregroundStyle(Palette.muted)
            }
            .padding(.top, 4)
            RouteTrace(share: min(1, stats.km / LogbookStats.earthCircumferenceKm)).frame(height: 32).padding(.top, 12)
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
            layout {
                Text(T("log.earth")).schrift(.t13)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Text(stats.km >= LogbookStats.earthCircumferenceKm ? T("log.earthDone", (stats.km - LogbookStats.earthCircumferenceKm).whole)
                                                                  : T("log.earthLeft", (LogbookStats.earthCircumferenceKm - stats.km).whole)).schrift(.t13)
            }
            .foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }

    /// Drei Zahlen nebeneinander statt drei Zeilen.
    private var places: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        return layout {
            place(stats.airports.count, T("log.airports"))
            place(stats.countries.count, T("log.countries"))
            place(stats.airlines.count, T("log.airlines"))
        }
    }

    private func place(_ n: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(n)").schrift(.light(28, 34)).foregroundStyle(Palette.ink)
            Text(label).schrift(.t13).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Länge der Linie im Verhältnis zum weitesten Flug; ein Rest bleibt immer sichtbar.
    static func share(_ km: Double?, longest: Double) -> Double {
        guard let km, longest > 0 else { return 0.12 }
        return min(1, max(0.12, km / longest))
    }

    /// Ein Flug, immer gleich hoch: Strecke und Kilometer, darunter die Linie so lang, wie der Flug weit war, dann Tag und Nummer.
    private func entry(_ f: Flight, claim: Claim, longest: Double) -> some View {
        let stack = typeSize.isAccessibilitySize
        let ends = stack ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        let day = f.scheduledDeparture.day(.dateTime.day().month(.abbreviated), in: f.originAirport?.timeZone) + " · " + f.displayNumber.unbroken
        return VStack(spacing: 0) {
            Line()
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink(value: f.uuid) {
                    VStack(alignment: .leading, spacing: 4) {
                        ends {
                            HStack(spacing: 6) {
                                Text(f.route).schrift(.t17b).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                                Arrow()
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Text(f.distanceKm.map { $0.whole + "\u{00A0}km" } ?? "–").schrift(.t15b).lineLimit(1).fixedSize()
                        }
                        .foregroundStyle(Palette.ink)
                        RouteTrace(share: Self.share(f.distanceKm, longest: longest), toScale: true).frame(height: 22)
                    }
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel([f.route, f.distanceKm.map { $0.whole + " km" } ?? "", day].filter { !$0.isEmpty }.joined(separator: ", "))
                }
                .buttonStyle(.plain)
                ends {
                    Text(day).schrift(.t15).foregroundStyle(Palette.muted).frame(maxWidth: .infinity, alignment: .leading).accessibilityHidden(true)
                    // Bei einer Reise in einer Buchung nur am letzten Flug.
                    if claim.rights.amount > 0, claim.claimedAt == nil, claim.booking == .alone || claim.arriving.uuid == f.uuid {
                        // Dieselbe Handlung und dasselbe Wort wie unter „Rechte“; die Fläche ragt über die Zeile hinaus und dehnt nichts.
                        Button(claim.awaitsArrival ? T("rights.addArrival") : T("rights.demand", Double(claim.rights.amount).money())) {
                            nav.rightsFlight = f.uuid
                            nav.tab = .rights
                        }
                        .buttonStyle(LinkStyle(schrift: .t15b, reach: true)).fixedSize()
                        .accessibilityHint(T("rights.likely"))
                    }
                }
            }
            .padding(.vertical, 14)
        }
    }

    @ViewBuilder
    private var exportButton: some View {
        if core.purchases.hasAccess {
            ShareLink(item: LogbookStats.csv(flown), preview: SharePreview(T("log.export"))) { Text(T("log.export")) }
                .buttonStyle(BlockButtonStyle(outlined: true))
        } else {
            Button(T("log.export") + " · Plus") { Kasse.shared.open() }
                .buttonStyle(BlockButtonStyle(outlined: true))
        }
    }
}
