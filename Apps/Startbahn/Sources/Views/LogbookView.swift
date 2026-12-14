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
                        } label: { FieldLabel(text: T("log.change")) }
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

    private var counters: some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top) { counterItems }
                VStack(alignment: .leading, spacing: 10) { counterItems }
            }
            let share = min(1, stats.km / LogbookStats.earthCircumferenceKm)
            FieldLabel(text: T("log.earth")).padding(.top, 14)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Palette.ink)
                    Rectangle().fill(Palette.paper.opacity(0.6)).frame(height: 2).padding(.horizontal, 6)
                    Rectangle().fill(Palette.signal).frame(width: geo.size.width * share)
                }
            }
            .frame(height: 22)
            .clipShape(RoundedRectangle(cornerRadius: Palette.radius))
            HStack {
                FieldLabel(text: "0 km")
                Spacer()
                FieldLabel(text: stats.km >= LogbookStats.earthCircumferenceKm
                           ? T("log.earthDone", (stats.km - LogbookStats.earthCircumferenceKm).whole)
                           : T("log.earthLeft", (LogbookStats.earthCircumferenceKm - stats.km).whole))
            }
            .padding(.top, 4)
        }
        .padding(12)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(Palette.ink, lineWidth: Palette.rule))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var counterItems: some View {
        counter(T("log.flights"), "\(stats.flights)")
        Spacer(minLength: 8)
        counter(T("log.km"), String(Int(stats.km.rounded())))
        Spacer(minLength: 8)
        counter(T("log.hours"), "\(stats.minutes / 60)H")
    }

    private func counter(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(text: label)
            FlapText(text: value, size: 18)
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
