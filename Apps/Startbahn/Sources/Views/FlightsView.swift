import SwiftUI
import SwiftData
import PhotoCore

/// Start (Entwurf A Runde 2 „Nächster Abflug als große Zeit + Bordkarte“): Abflugzeit groß und leicht, darunter die Bordkarte
/// und der Umsteige-Zeitstreifen, danach die Abflugtafel der kommenden und die vergangenen Flüge. Keine Karte.
struct FlightsView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \Flight.scheduledDeparture) private var flights: [Flight]
    @State private var path: [UUID] = []

    private var upcoming: [Flight] { flights.filter { $0.isUpcoming() } }
    private var past: [Flight] { flights.filter { !$0.isUpcoming() }.reversed() }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let next = upcoming.first {
                        if StartVariant.boardFirst {
                            // Alternative B (BEGRUENDUNG.md, Start): Abflugtafel zuerst, ohne große Zeit und Bordkarte.
                            HStack {
                                PageTitle(text: T("flights.board"))
                                if next.isSample { SampleTag() }
                            }
                        } else {
                            hero(next)
                        }
                    } else {
                        PageTitle(text: T("flights.empty.title"))
                        Text(T("flights.empty.text")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        Button(T("add.title")) { nav.tab = .add }
                            .buttonStyle(BlockButtonStyle()).padding(.top, 16)
                    }

                    if !upcoming.isEmpty {
                        if !StartVariant.boardFirst { SectionRow(title: T("flights.board"), trailing: "\(upcoming.count)") }
                        ForEach(Array(upcoming.enumerated()), id: \.element.uuid) { i, f in
                            NavigationLink(value: f.uuid) { boardRow(f, strong: i == 0) }.buttonStyle(.plain)
                        }
                    }
                    if !past.isEmpty {
                        SectionRow(title: T("flights.past"), trailing: "\(past.count)")
                        ForEach(Array(past.prefix(8).enumerated()), id: \.element.uuid) { i, f in
                            NavigationLink(value: f.uuid) { pastRow(f, strong: i == 0) }.buttonStyle(.plain)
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

    @ViewBuilder
    private func hero(_ f: Flight) -> some View {
        let tz = f.originAirport?.timeZone
        HStack {
            PageTitle(text: T("flights.next"))
            if f.isSample { SampleTag() }
        }
        HStack(alignment: .bottom, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                FlapText(text: f.departure.clock(in: tz), size: 30, warn: f.departureDelayMinutes >= 15)
                FieldLabel(text: dayWord(f.departure) + " · " + (f.originAirport?.city ?? f.origin))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                FieldLabel(text: T("detail.gate"))
                Text(f.gate.isEmpty ? "–" : f.gate).font(Typo.mono(17)).foregroundStyle(Palette.ink)
            }
        }
        NavigationLink(value: f.uuid) {
            FlightPass(number: f.number, from: f.origin, to: f.destination, dep: f.departure, arr: f.arrival,
                       aircraft: f.aircraft,
                       stubTop: (T("detail.seat"), f.seat.isEmpty ? "–" : f.seat),
                       stubBottom: (T("detail.terminal"), f.terminal.isEmpty ? "–" : f.terminal))
        }
        .buttonStyle(.plain)
        .padding(.top, 16)

        if upcoming.count > 1, let c = Plan.connection(from: upcoming[0], to: upcoming[1]) {
            SectionRow(title: T("conn.title", Airports.find(c.airport)?.city ?? c.airport), trailing: c.gapMinutes.hoursMinutes)
            ConnectionStrip(connection: c, arrival: upcoming[0].arrival, departure: upcoming[1].departure,
                            timeZone: Airports.find(c.airport)?.timeZone)
        }
    }

    private func boardRow(_ f: Flight, strong: Bool) -> some View {
        TableRow(strong: strong) {
            Text(f.departure.clock(in: f.originAirport?.timeZone)).font(Typo.mono(15)).frame(width: 52, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(f.destinationAirport?.city ?? f.destination).font(Typo.text(16, .bold, .headline))
                Text(f.displayNumber + " · " + f.departure.shortDay).font(Typo.mono(12, .caption)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            FlapText(text: f.departureDelayMinutes >= 15 ? "+" + f.departureDelayMinutes.hoursMinutes : T(f.status.titleKey), size: 14,
                     warn: f.departureDelayMinutes >= 15 || f.status == .cancelled)
        }
        .foregroundStyle(Palette.ink)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func pastRow(_ f: Flight, strong: Bool) -> some View {
        let r = f.rights
        return TableRow(strong: strong) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(f.originAirport?.city ?? f.origin) → \(f.destinationAirport?.city ?? f.destination)")
                    .font(Typo.text(15, .bold, .headline))
                Text(f.displayNumber + " · " + f.scheduledDeparture.shortDay + lateText(f))
                    .font(Typo.mono(12, .caption)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if r.amount > 0, f.claimedAt == nil {
                Stamp(text: T("flights.check", r.amount), money: true)
            }
        }
        .foregroundStyle(Palette.ink)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func lateText(_ f: Flight) -> String {
        if f.status == .cancelled { return " · " + T("status.cancelled") }
        return f.arrivalDelayMinutes >= 15 ? " · +" + f.arrivalDelayMinutes.hoursMinutes : ""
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
