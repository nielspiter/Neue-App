import SwiftUI
import SwiftData
import PhotoCore

/// Logbuch (SOLL.md P5): Kilometer groß, die laufende Runde um die Erde, Flughäfen/Länder/Airlines, Liste der letzten Flüge, Export als
/// Tabelle (Plus).
struct LogbookView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Query(sort: \Flight.scheduledDeparture, order: .reverse) private var flights: [Flight]
    @State private var year = Calendar.app.component(.year, from: .now)
    @State private var allYears = false
    /// So viele Flüge zeigt die Liste; „Mehr“ zeigt die nächsten.
    @State private var limit = Self.page
    static let page = 30
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize

    private var stats: LogbookStats { LogbookStats.make(flights, year: allYears ? nil : year, now: now) }
    private var flown: [Flight] {
        Plan.flown(flights, now: now)
            .filter { allYears || Calendar.app.component(.year, from: $0.scheduledDeparture) == year }
    }

    /// Niemand weiß, ob man darin saß: Sie stehen dabei, zählen aber erst mit der Antwort.
    private var unsure: Set<UUID> { Set(Plan.unsure(flights, now: now).map(\.uuid)) }
    private func listed(_ open: Set<UUID>) -> [Flight] {
        let known = Set(flown.map(\.uuid))
        return flights.filter { known.contains($0.uuid) || open.contains($0.uuid) && (allYears || Calendar.app.component(.year, from: $0.scheduledDeparture) == year) }
    }

    var body: some View {
        let open = unsure, listed = self.listed(open)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    counters
                    if listed.isEmpty {
                        Text(T("log.empty")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                        Button(T("log.addPast")) { nav.past = true; nav.tab = .add }
                            .buttonStyle(BlockButtonStyle()).padding(.top, 24).accessibilityIdentifier("addPast")
                    } else {
                        places.padding(.top, 24)
                        let shown = Array(listed.prefix(limit))
                        let trips = Trips(flights)
                        VStack(spacing: 0) {
                            ForEach(shown, id: \.uuid) { entry($0, claim: trips.claim(of: $0), isOpen: open.contains($0.uuid)) }
                            Line()
                        }
                        .padding(.top, 24)
                        if listed.count > limit {
                            Button(T("action.more")) { limit += Self.page }
                                .buttonStyle(LinkStyle()).accessibilityIdentifier("logMore")
                        }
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
    private var hasFlown: Bool { !Plan.flown(flights, now: now).isEmpty || !unsure.isEmpty }

    private var years: [Int] {
        let ys = Set(flights.filter { !$0.isSample }.map { Calendar.app.component(.year, from: $0.scheduledDeparture) })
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
            Text(flown.isEmpty ? T("log.empty.sub") : T(stats.flights == 1 ? "log.summary.one" : "log.summary", stats.flights, "\(stats.minutes / 60)\u{00A0}h")).schrift(.t15).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Große leichte Kilometerzahl, darunter die laufende Runde um die Erde als Bild und in Worten.
    private var counters: some View {
        let lap = EarthLap(km: stats.km)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                BigAmount(stats.km.whole)
                Text(verbatim: "km").schrift(.light22).foregroundStyle(Palette.muted)
            }
            .padding(.top, 4)
            EarthRunway(share: lap.share).padding(.top, 12).padding(.bottom, 12)
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
            layout {
                Text(T("log.earth", lap.number)).schrift(.t13)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Text(T("log.earthLeft", lap.leftKm.whole)).schrift(.t13)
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
            place(stats.countries.count, T(stats.countries.count == 1 ? "log.countries.one" : "log.countries"))
            place(stats.airlines.count, T(stats.airlines.count == 1 ? "log.airlines.one" : "log.airlines"))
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

    /// Ein Flug: Strecke und Kilometer, darunter Tag und Nummer. Offen, ob man darin saß: statt der Kilometer der Weg zur Frage.
    private func entry(_ f: Flight, claim: Claim, isOpen: Bool) -> some View {
        let stack = typeSize.isAccessibilitySize
        let ends = stack ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        let day = f.scheduledDeparture.day(.dateTime.day().month(.abbreviated), in: f.originAirport?.timeZone) + " · " + f.displayNumber.unbroken
        return VStack(spacing: 0) {
            Line()
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink(value: f.uuid) {
                    ends {
                        HStack(spacing: 6) {
                            Text(f.route).schrift(.t17b).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                            Arrow()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(isOpen ? "–" : f.distanceKm.map { $0.whole + "\u{00A0}km" } ?? "–").schrift(.t15b).lineLimit(1).fixedSize()
                    }
                    .foregroundStyle(Palette.ink)
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel([f.route, isOpen ? "" : f.distanceKm.map { $0.whole + " km" } ?? "", day].filter { !$0.isEmpty }.joined(separator: ", "))
                }
                .buttonStyle(.plain)
                ends {
                    Text(day).schrift(.t15).foregroundStyle(Palette.muted).frame(maxWidth: .infinity, alignment: .leading).accessibilityHidden(true)
                    // Bei mehreren Flügen nur an dem, mit dem man ankam.
                    if isOpen {
                        NavigationLink(value: f.uuid) { Text(T("rights.flewAsk")) }
                            .buttonStyle(LinkStyle(schrift: .t15b, reach: true)).fixedSize().accessibilityIdentifier("askFlew")
                    } else if claim.rights.amount > 0, claim.claimedAt == nil, claim.arriving.uuid == f.uuid {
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
