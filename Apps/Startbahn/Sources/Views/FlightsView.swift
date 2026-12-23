import SwiftUI
import SwiftData
import PhotoCore

/// Nur für Bildschirmfotos in der CI: `-shotRest 3` zeigt den Start so, als wären es noch drei Stunden bis zum Abflug.
enum ShotTime {
    static func now(_ real: Date, before departure: Date) -> Date {
        #if DEBUG
        let hours = UserDefaults.standard.double(forKey: "shotRest")
        if hours > 0 { return departure.addingTimeInterval(-hours * 3600) }
        #endif
        return real
    }
}

/// Start (Design-Abnahme D1): Abflugzeit 72 pt mit Restzeit, Gate rechts, Startbahn, Bordkarte, Umstieg, danach die weiteren Flüge.
/// Vergangene Flüge stehen im Logbuch.
struct FlightsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Flight.scheduledDeparture) private var flights: [Flight]
    @State private var path: [UUID] = []
    @Environment(\.dynamicTypeSize) private var typeSize

    private var upcoming: [Flight] { flights.filter { $0.isUpcoming() } }
    /// Annulliert, aber der geplante Tag ist noch nicht vorbei: Der Weg zum Geld steht dann oben.
    private var cancelled: [Flight] { flights.filter { !$0.isSample && $0.isCancelled && $0.scheduledArrival > .now } }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
            if upcoming.isEmpty { leer } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if flights.contains(where: \.isSample) { sampleNote }
                    if nav.remindersDenied { reminderNote }
                    cancelledNotes
                    if let next = upcoming.first {
                        if StartVariant.boardFirst {
                            // Alternative B (BEGRUENDUNG.md, Start): Abflugtafel zuerst, ohne große Zeit und Bordkarte.
                            PageTitle(text: T("flights.board"))
                        } else {
                            hero(next)
                        }
                        // Der nächste Flug steht schon oben, hier kommt nur, was danach folgt.
                        let rest = StartVariant.boardFirst ? upcoming : Array(upcoming.dropFirst())
                        if !rest.isEmpty {
                            if !StartVariant.boardFirst { SectionRow(title: T("flights.after")).padding(.top, 12) }
                            ForEach(Array(rest.enumerated()), id: \.element.uuid) { i, f in
                                NavigationLink(value: f.uuid) { boardRow(f, strong: i == 0) }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { FlightDetailView(flight: f) }
            }
        }
        .task {
            // Nur für Bildschirmfotos in der CI (`-openNext YES`): nächsten Flug gleich im Detail öffnen.
            guard UserDefaults.standard.bool(forKey: "openNext"), path.isEmpty else { return }
            // Auf langsamen Rechnern kommen die Beispielflüge später an.
            for _ in 0..<20 where path.isEmpty {
                try? await Task.sleep(nanoseconds: 300_000_000)
                if let next = upcoming.first { path = [next.uuid] }
            }
        }
    }

    /// Noch kein Flug: eine leere Bordkarte, ein Satz, zwei Wege.
    private var leer: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("flights.empty.title"))
                cancelledNotes
                if !typeSize.isAccessibilitySize { EmptyPass().padding(.top, 14) }
                Text(T("flights.empty.text")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 20)
                VStack(spacing: 4) {
                    Button(T("scan.button")) { nav.scan = true; nav.tab = .add }
                        .buttonStyle(BlockButtonStyle())
                        .accessibilityIdentifier("emptyScan")
                    Button(T("add.manual")) { nav.tab = .add }
                        .buttonStyle(BlockButtonStyle(outlined: true))
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, 28)
            }
            .padding(.horizontal, 18).padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var cancelledNotes: some View {
        ForEach(cancelled, id: \.uuid) { f in
            Button {
                nav.rightsFlight = f.uuid
                nav.tab = .rights
            } label: {
                FlexRow(spacing: 10) {
                    Text(T("flights.cancelled", f.displayNumber)).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                    FlexGap()
                    Text(T("flights.claim")).font(Typo.text(14, .semibold)).foregroundStyle(Palette.accent)
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .frame(minHeight: 48)
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
    }

    /// Solange Beispiele gezeigt werden: klar sagen und mit einem Tipp entfernen.
    private var sampleNote: some View {
        FlexRow(spacing: 10) {
            Text(T("sample.note")).font(Typo.text(14)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            Button(T("sample.remove")) { DemoData.removeSamples(from: context) }
                .font(Typo.text(14, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                .accessibilityIdentifier("removeSample")
        }
        .padding(.horizontal, 12).padding(.vertical, 4)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.top, 8)
    }

    private var reminderNote: some View {
        FlexRow(spacing: 10) {
            Text(T("remind.denied")).font(Typo.text(14)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            FlexGap()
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
        // Jede Minute neu, damit Restzeit und Flugzeug stimmen.
        TimelineView(.everyMinute) { tick in
            let now = ShotTime.now(tick.date, before: f.departure)
            VStack(alignment: .leading, spacing: 8) {
                PageTitle(text: f.departure > now
                          ? f.departure.departureTitle(from: now, city: f.originAirport?.city ?? f.origin, in: tz)
                          : T("detail.route", f.originAirport?.city ?? f.origin, f.destinationAirport?.city ?? f.destination), size: 30)
                    .padding(.bottom, -8)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .lastTextBaseline, spacing: 12) {
                        bigTime(f, tz)
                        Spacer(minLength: 8)
                        gate(f, .trailing)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        bigTime(f, tz)
                        gate(f, .leading)
                    }
                }
                DepartureRunway(flight: f, now: now)
                // Über einen Tag vorher sagt schon der Titel, wann es losgeht.
                if f.departure.timeIntervalSince(now) <= 86_400 { rest(f, now: now, tz: tz).padding(.top, 8) }
            }
        }
        NavigationLink(value: f.uuid) {
            FlightPass(number: f.number, from: f.origin, to: f.destination, dep: f.departure, arr: f.arrival,
                       stubTop: (T("detail.seat"), f.seat.isEmpty ? "–" : f.seat),
                       stubBottom: f.terminal.isEmpty ? nil : (T("detail.terminal"), f.terminal))
        }
        .buttonStyle(.plain)
        .padding(.top, 18)

        if upcoming.count > 1, let c = Plan.connection(from: upcoming[0], to: upcoming[1]) {
            ConnectionStrip(title: T("conn.title", Airports.find(c.airport)?.city ?? c.airport), connection: c,
                            arrival: upcoming[0].arrival, departure: upcoming[1].departure, timeZone: Airports.find(c.airport)?.timeZone)
                .padding(.top, 32)
        }
    }

    private func rest(_ f: Flight, now: Date, tz: TimeZone?) -> some View {
        Text(f.departure > now ? f.departure.countdown(from: now, in: tz) : T("flights.underway"))
            .font(Typo.text(22, .semibold, .title2).monospacedDigit()).foregroundStyle(Palette.ink)
    }

    private func bigTime(_ f: Flight, _ tz: TimeZone?) -> some View {
        FlapText(text: f.departure.clock(in: tz), size: 45, warn: f.departureDelayMinutes >= 15)
    }

    @ViewBuilder
    private func gate(_ f: Flight, _ kante: HorizontalAlignment) -> some View {
        if !f.gate.isEmpty {
            VStack(alignment: kante, spacing: 0) {
                Text(T("detail.gate")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                Text(f.gate).font(Typo.light(28, .title)).foregroundStyle(Palette.ink).lineLimit(1)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func boardRow(_ f: Flight, strong: Bool) -> some View {
        TableRow(strong: strong) {
            Text(f.departure.clock(in: f.originAirport?.timeZone)).font(Typo.mono(15)).frame(minWidth: 52, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(f.destinationAirport?.city ?? f.destination).font(Typo.text(16, .bold, .headline))
                Text(f.displayNumber + " · " + f.departure.shortDay(in: f.originAirport?.timeZone)).font(Typo.mono(13, .caption)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if f.departureDelayMinutes >= 15 {
                FlapText(text: "+" + f.departureDelayMinutes.hoursMinutes, size: 14, warn: true)
            } else if f.isSample {
                SampleTag()
            }
        }
        .foregroundStyle(Palette.ink)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

}

/// Vorbereitete Alternative für den Start (ENTSCHEIDUNGSWEG Nr. 10): `startVariant = board` zeigt die Abflugtafel zuerst
/// (Entwurf B), Standard ist Entwurf A (große Abflugzeit + Bordkarte + Umstieg). Umschalten per Startargument `-startVariant board`.
enum StartVariant {
    static var boardFirst: Bool { UserDefaults.standard.string(forKey: "startVariant") == "board" }
}
