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

    private var stats: LogbookStats { LogbookStats.make(flights, year: allYears ? nil : year) }
    private var flown: [Flight] {
        flights.filter { !$0.isSample && $0.arrival <= .now && $0.status != .cancelled }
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
                    SectionRow(title: T("log.places"))
                    fact(T("log.airports"), stats.airports.count, strong: true)
                    fact(T("log.countries"), stats.countries.count)
                    fact(T("log.airlines"), stats.airlines.count)

                    SectionRow(title: T("log.recent"), trailing: "km")
                    if flown.isEmpty {
                        Text(T("log.empty")).font(Typo.text(15)).foregroundStyle(Palette.ink).padding(.vertical, 8)
                    }
                    ForEach(Array(flown.prefix(30).enumerated()), id: \.element.uuid) { i, f in
                        TableRow(strong: i == 0) {
                            Text(f.scheduledDeparture.day(.dateTime.day(.twoDigits).month(.twoDigits), in: f.originAirport?.timeZone))
                                .font(Typo.mono(13)).foregroundStyle(Palette.muted).frame(minWidth: 52, alignment: .leading)
                            Text("\(f.origin)–\(f.destination)").font(Typo.mono(15)).foregroundStyle(Palette.ink)
                            Text(f.displayNumber).font(Typo.text(13)).foregroundStyle(Palette.muted)
                            FlexGap()
                            if f.rights.amount > 0, f.claimedAt == nil {
                                Button(T("flights.check", f.rights.amount)) { nav.rightsFlight = f.uuid; nav.tab = .rights }
                                    .font(Typo.text(13, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 28)
                            }
                            Text(f.distanceKm.map(\.whole) ?? "–").font(Typo.mono(15)).foregroundStyle(Palette.ink)
                        }
                        .accessibilityElement(children: .contain)
                    }
                    exportButton.padding(.top, 16)
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var years: [Int] {
        let ys = Set(flights.filter { !$0.isSample }.map { Calendar.current.component(.year, from: $0.scheduledDeparture) })
        return ys.sorted(by: >)
    }

    /// Große leichte Kilometerzahl frei auf dem Grund, darunter Flüge und Stunden als Satz, dann „Einmal um die Erde“
    /// als Startbahn mit Flugzeug (Design-Abnahme D2).
    private var counters: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(stats.km.whole).font(Typo.light(56)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.5)
                Text("km").font(Typo.light(22)).foregroundStyle(Palette.muted)
            }
            .padding(.top, 6)
            Text(T("log.summary", stats.flights, "\(stats.minutes / 60) h"))
                .font(Typo.text(15)).foregroundStyle(Palette.muted).padding(.top, 2)

            let share = min(1, stats.km / LogbookStats.earthCircumferenceKm)
            FlexRow {
                FieldLabel(text: T("log.earth"))
                FlexGap()
                FieldLabel(text: stats.km >= LogbookStats.earthCircumferenceKm
                           ? T("log.earthDone", (stats.km - LogbookStats.earthCircumferenceKm).whole)
                           : T("log.earthLeft", (LogbookStats.earthCircumferenceKm - stats.km).whole))
            }
            .padding(.top, 22)
            RunwayLine(progress: share).padding(.top, 6)
        }
        .padding(.bottom, 6)
        .accessibilityElement(children: .combine)
    }

    private func fact(_ label: String, _ n: Int, strong: Bool = false) -> some View {
        TableRow(strong: strong) {
            Text(label).font(Typo.text(15)).foregroundStyle(Palette.ink)
            FlexGap()
            Text("\(n)").font(Typo.mono(15)).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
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
