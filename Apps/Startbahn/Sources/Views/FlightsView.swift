import SwiftUI
import SwiftData
import PhotoCore

/// Start (Design-Abnahme D1): Abflugzeit 72 pt mit Restzeit, Gate rechts, Startbahn, Bordkarte, Umstieg, danach die kommenden Flüge.
/// Vergangene Flüge stehen im Logbuch.
struct FlightsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Flight.scheduledDeparture) private var flights: [Flight]
    @State private var path: [UUID] = []

    private var upcoming: [Flight] { flights.filter { $0.isUpcoming() } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if flights.contains(where: \.isSample) { sampleNote }
                    if nav.remindersDenied { reminderNote }
                    if let next = upcoming.first {
                        if StartVariant.boardFirst {
                            // Alternative B (BEGRUENDUNG.md, Start): Abflugtafel zuerst, ohne große Zeit und Bordkarte.
                            HStack {
                                PageTitle(text: T("flights.board"))
                                SourceTag(source: next.source)
                            }
                        } else {
                            hero(next)
                        }
                    } else {
                        PageTitle(text: T("flights.empty.title"))
                        Text(T("flights.empty.text")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        Button(T("add.title")) { nav.tab = .add }
                            .buttonStyle(BlockButtonStyle()).padding(.top, 16)
                        if flights.isEmpty {
                            Button(T("sample.show")) { DemoData.seed(into: context) }
                                .buttonStyle(BlockButtonStyle(outlined: true)).padding(.top, 4)
                                .accessibilityIdentifier("showSample")
                        }
                    }

                    if !upcoming.isEmpty {
                        if !StartVariant.boardFirst { SectionRow(title: T("flights.board"), trailing: "\(upcoming.count)") }
                        ForEach(Array(upcoming.enumerated()), id: \.element.uuid) { i, f in
                            NavigationLink(value: f.uuid) { boardRow(f, strong: i == 0) }.buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { FlightDetailView(flight: f) }
            }
        }
        .task {
            // Nur für Bildschirmfotos in der CI (`-openNext YES`): nächsten Flug gleich im Detail öffnen.
            guard UserDefaults.standard.bool(forKey: "openNext"), path.isEmpty else { return }
            try? await Task.sleep(nanoseconds: 300_000_000)
            if let next = upcoming.first { path = [next.uuid] }
        }
    }

    /// Solange Beispiele gezeigt werden: klar sagen und mit einem Tipp entfernen.
    private var sampleNote: some View {
        HStack(spacing: 10) {
            Text(T("sample.note")).font(Typo.text(14)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Button(T("sample.remove")) { DemoData.removeSamples(from: context) }
                .font(Typo.text(14, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                .accessibilityIdentifier("removeSample")
        }
        .padding(.horizontal, 12).padding(.vertical, 4)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.top, 8)
    }

    private var reminderNote: some View {
        HStack(spacing: 10) {
            Text(T("remind.denied")).font(Typo.text(14)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Button(T("remind.settings")) {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
            .font(Typo.text(14, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
        }
        .padding(.horizontal, 12).padding(.vertical, 4)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.top, 8)
    }

    @ViewBuilder
    private func hero(_ f: Flight) -> some View {
        let tz = f.originAirport?.timeZone
        HStack {
            PageTitle(text: T("flights.next"))
            SourceTag(source: f.source)
        }
        // Jede Minute neu, damit Restzeit und Flugzeug stimmen.
        TimelineView(.everyMinute) { tick in
            VStack(alignment: .leading, spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        bigTime(f, tz)
                        Spacer(minLength: 8)
                        gate(f)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        bigTime(f, tz)
                        gate(f)
                    }
                }
                Text(whenAndWhere(f, now: tick.date))
                    .font(Typo.text(15)).foregroundStyle(Palette.muted)
                RunwayLine(progress: progress(f, now: tick.date))
                    .padding(.top, 4)
            }
        }
        NavigationLink(value: f.uuid) {
            FlightPass(number: f.number, from: f.origin, to: f.destination, dep: f.departure, arr: f.arrival,
                       aircraft: f.aircraft,
                       stubTop: (T("detail.seat"), f.seat.isEmpty ? "–" : f.seat),
                       stubBottom: f.terminal.isEmpty ? nil : (T("detail.terminal"), f.terminal))
        }
        .buttonStyle(.plain)
        .padding(.top, 12)

        if upcoming.count > 1, let c = Plan.connection(from: upcoming[0], to: upcoming[1]) {
            SectionRow(title: T("conn.title", Airports.find(c.airport)?.city ?? c.airport), trailing: c.gapMinutes.hoursMinutes)
            ConnectionStrip(connection: c, arrival: upcoming[0].arrival, departure: upcoming[1].departure,
                            timeZone: Airports.find(c.airport)?.timeZone)
        }
    }

    private func bigTime(_ f: Flight, _ tz: TimeZone?) -> some View {
        FlapText(text: f.departure.clock(in: tz), size: 45, warn: f.departureDelayMinutes >= 15)
    }

    @ViewBuilder
    private func gate(_ f: Flight) -> some View {
        if !f.gate.isEmpty {
            VStack(alignment: .trailing, spacing: 0) {
                Text(T("detail.gate")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                Text(f.gate).font(Typo.light(28, .title)).foregroundStyle(Palette.ink).lineLimit(1)
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// „in 21 Std. · Morgen · Wien“.
    private func whenAndWhere(_ f: Flight, now: Date) -> String {
        let place: String = f.originAirport?.city ?? f.origin
        return [countdown(f, now: now), dayWord(f.departure), place].joined(separator: " · ")
    }

    private func progress(_ f: Flight, now: Date) -> Double {
        if f.departure > now { return RunwayLine.untilDeparture(f.departure, now: now) }
        return RunwayLine.enRoute(departure: f.departure, arrival: f.arrival, now: now)
    }

    /// „in 21 Std.“; nach der eingetragenen Abflugzeit „laut Plan unterwegs“ (die App weiß es nicht besser).
    private func countdown(_ f: Flight, now: Date) -> String {
        f.departure > now ? f.departure.until(from: now) : T("flights.underway")
    }

    private func boardRow(_ f: Flight, strong: Bool) -> some View {
        TableRow(strong: strong) {
            Text(f.departure.clock(in: f.originAirport?.timeZone)).font(Typo.mono(15)).frame(width: 52, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(f.destinationAirport?.city ?? f.destination).font(Typo.text(16, .bold, .headline))
                Text(f.displayNumber + " · " + f.departure.shortDay).font(Typo.mono(13, .caption)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if f.departureDelayMinutes >= 15 {
                FlapText(text: "+" + f.departureDelayMinutes.hoursMinutes, size: 14, warn: true)
            } else {
                SourceTag(source: f.source)
            }
        }
        .foregroundStyle(Palette.ink)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func dayWord(_ d: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(d) { return T("day.today") }
        if cal.isDateInTomorrow(d) { return T("day.tomorrow") }
        return d.shortDay
    }
}

/// Vorbereitete Alternative für den Start (ENTSCHEIDUNGSWEG Nr. 10): `startVariant = board` zeigt die Abflugtafel zuerst
/// (Entwurf B), Standard ist Entwurf A (große Abflugzeit + Bordkarte + Umstieg). Umschalten per Startargument `-startVariant board`.
enum StartVariant {
    static var boardFirst: Bool { UserDefaults.standard.string(forKey: "startVariant") == "board" }
}
