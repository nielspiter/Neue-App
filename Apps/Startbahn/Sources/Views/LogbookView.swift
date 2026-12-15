import SwiftUI
import SwiftData
import PhotoCore

/// Logbuch (Entwurf A „Klappziffer-Zähler + Liste“, SOLL.md P5): Flüge, Kilometer, Stunden als Klappziffern,
/// „Einmal um die Erde“-Band, Flughäfen/Länder/Airlines, Liste der letzten Flüge, Export als Tabelle (Plus).
struct LogbookView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Flight.scheduledDeparture, order: .reverse) private var flights: [Flight]
    @State private var year = Calendar.current.component(.year, from: .now)
    @State private var allYears = false

    private var stats: LogbookStats { LogbookStats.make(flights, year: allYears ? nil : year) }
    private var flown: [Flight] {
        flights.filter { $0.arrival <= .now && $0.status != .cancelled }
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
                            Label(T("log.change"), systemImage: "chevron.down")
                                .labelStyle(.titleAndIcon)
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
                            Text(f.scheduledDeparture.formatted(.dateTime.day(.twoDigits).month(.twoDigits).locale(AppLang.locale)))
                                .font(Typo.mono(13)).foregroundStyle(Palette.muted).frame(width: 52, alignment: .leading)
                            Text("\(f.origin)–\(f.destination)").font(Typo.mono(15)).foregroundStyle(Palette.ink)
                            Text(f.displayNumber).font(Typo.text(12)).foregroundStyle(Palette.muted)
                            Spacer()
                            Text(f.distanceKm.map(\.whole) ?? "–").font(Typo.mono(14)).foregroundStyle(Palette.ink)
                        }
                        .accessibilityElement(children: .combine)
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
        let ys = Set(flights.map { Calendar.current.component(.year, from: $0.scheduledDeparture) })
        return ys.sorted(by: >)
    }

    /// Große leichte Kilometerzahl frei auf dem Grund, darunter Flüge und Stunden als Satz, dann „Einmal um die Erde“
    /// als feine Linie mit einem Strich je Flug (Blindprüfung 15.12.: kein Zahlenkasten).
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
            HStack {
                FieldLabel(text: T("log.earth"))
                Spacer()
                FieldLabel(text: stats.km >= LogbookStats.earthCircumferenceKm
                           ? T("log.earthDone", (stats.km - LogbookStats.earthCircumferenceKm).whole)
                           : T("log.earthLeft", (LogbookStats.earthCircumferenceKm - stats.km).whole))
            }
            .padding(.top, 22)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.hair).frame(height: 3)
                    Capsule().fill(Palette.accent).frame(width: max(4, geo.size.width * share), height: 3)
                    ForEach(Array(flightMarks.enumerated()), id: \.offset) { _, x in
                        Rectangle().fill(Palette.ink).frame(width: 1.5, height: 11)
                            .offset(x: min(geo.size.width - 1, geo.size.width * x))
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 12)
            .padding(.top, 6)
        }
        .padding(.bottom, 6)
        .accessibilityElement(children: .combine)
    }

    /// Lage jedes Flugs auf der Erdumrundung (aufsummierte Kilometer, Anteil 0…1).
    private var flightMarks: [Double] {
        var sum = 0.0
        return flown.reversed().compactMap { f in
            guard let km = f.distanceKm else { return nil }
            sum += km
            return min(1, sum / LogbookStats.earthCircumferenceKm)
        }
    }

    private func fact(_ label: String, _ n: Int, strong: Bool = false) -> some View {
        TableRow(strong: strong) {
            Text(label).font(Typo.text(15)).foregroundStyle(Palette.ink)
            Spacer()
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
            Button(T("log.export") + " · Plus") { core.isPaywallPresented = true }
                .buttonStyle(BlockButtonStyle(outlined: true))
        }
    }
}
