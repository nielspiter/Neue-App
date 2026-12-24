import SwiftUI
import SwiftData
import PhotoCore

/// Nur für Bildschirmfotos in der CI: `-shotRest 3` zeigt die App so, als wären es noch drei Stunden bis zum Abflug,
/// `-shotAir 0.5` eine halbe Stunde nach dem Abflug.
enum ShotTime {
    /// Automatisches Foto: Bewegungen zeigen sofort ihr Ende.
    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    /// Das Foto soll ein Blatt oder einen Fall zeigen (`-shotEdit YES`, `-shotManual YES`, `-shotCase …`). Bis es offen ist, bleibt die Seite leer, damit kein Foto ohne es entsteht.
    static var wantsSheet: Bool {
        let d = UserDefaults.standard
        return isShot && (d.bool(forKey: "shotEdit") || d.bool(forKey: "shotManual") || d.string(forKey: "shotCase") != nil)
    }

    static func now(_ real: Date, before departure: Date) -> Date {
        #if DEBUG
        let hours = UserDefaults.standard.double(forKey: "shotRest"), air = UserDefaults.standard.double(forKey: "shotAir")
        if hours > 0 { return departure.addingTimeInterval(-hours * 3600) }
        if air > 0 { return departure.addingTimeInterval(air * 3600) }
        #endif
        return real
    }
}

/// Start: Titel und größte Zahl meinen immer das nächste Ereignis (`TravelDay`). Darunter die Bahn, eine Zeile zum Flug, der Umstieg
/// und die weiteren Flüge. Vergangene Flüge stehen im Logbuch.
struct FlightsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Flight.scheduledDeparture) private var flights: [Flight]
    @State private var path: [UUID] = []
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.jetzt) private var clock
    @State private var completing: Flight?
    @State private var gone: Flight?

    private var big: Bool { typeSize.isAccessibilitySize }
    private var upcoming: [Flight] { flights.filter { $0.isUpcoming(now: clock) } }
    /// Annulliert, aber der geplante Tag ist noch nicht vorbei: Der Weg zum Geld steht dann oben.
    private var cancelled: [Flight] { flights.filter { !$0.isSample && $0.isCancelled && $0.scheduledArrival > clock } }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
            if upcoming.isEmpty { leer } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if flights.contains(where: \.isSample) { sampleNote }
                    if nav.remindersDenied { reminderNote }
                    cancelledNotes
                    if let first = upcoming.first { hero(first) }
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { FlightDetailView(flight: f) }
            }
            .sheet(item: $completing) { f in FlightEditView(flight: f, start: Self.shotStart) { gone = f }.onAppear { nav.sheetSeen = true } }
            .task {
                // Nur für Bildschirmfotos (`-shotEdit YES`): das Blatt „Ändern“ des nächsten Flugs.
                guard ShotTime.isShot, UserDefaults.standard.bool(forKey: "shotEdit") else { return }
                for _ in 0..<12 where !nav.sheetSeen {
                    try? await Task.sleep(for: .milliseconds(500))
                    completing = upcoming.first
                    try? await Task.sleep(for: .milliseconds(1200))
                    if !nav.sheetSeen { completing = nil }
                }
            }
            .onChange(of: completing == nil) { _, closed in
                // Im Blatt gelöscht: erst das Blatt schließen, dann den Flug entfernen.
                guard closed, let f = gone else { return }
                gone = nil
                context.delete(f)
                try? context.save()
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

    /// Nur für Bildschirmfotos (`-shotEditAt what`): das Blatt bei den Rechten.
    private static var shotStart: FlightEditView.Start {
        ShotTime.isShot && UserDefaults.standard.string(forKey: "shotEditAt") == "what" ? .what : .top
    }

    /// Noch kein Flug: eine leere Bordkarte, ein Satz, zwei Wege.
    private var leer: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("flights.empty.title"))
                cancelledNotes
                EmptyPass().padding(.top, 10)
                Text(T("flights.empty.text")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.top, big ? 12 : 24)
                VStack(spacing: big ? 0 : 8) {
                    Button(T("scan.button")) { nav.scan = true; nav.tab = .add }
                        .buttonStyle(BlockButtonStyle())
                        .accessibilityIdentifier("emptyScan")
                    Button(T("add.manual")) { nav.tab = .add }
                        .buttonStyle(BlockButtonStyle(outlined: true))
                }
                .padding(.top, big ? 16 : 28)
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

    /// Alles zum nächsten Flug und was danach kommt.
    @ViewBuilder
    private func hero(_ f: Flight) -> some View {
        let now = ShotTime.now(clock, before: f.departure)
        let day = TravelDay(f)
        let next = day.next(now)
        let second = upcoming.count > 1 ? upcoming[1] : nil
        let link = second.flatMap { Plan.connection(from: f, to: $0) }
        head(f, day: day, next: next, now: now)
        DepartureRunway(day: day, now: now, zone: f.originAirport?.timeZone, ends: Self.ends(f)).padding(.top, 12)
        if big { bigTimes(f, day: day, next: next, now: now) }
        flightLine(f, connected: link != nil, inAir: day.inAir(now)).padding(.top, big ? 16 : 32)
        if f.seat.isEmpty, f.leaveAt == nil, f.boardingAt == nil, !f.isSample {
            Button { completing = f } label: {
                Text(T("flights.complete")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.accent)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 16)
            .accessibilityIdentifier("completeFlight")
        }
        if let link, let second {
            ConnectionStrip(title: T("conn.title", Airports.find(link.airport)?.city ?? link.airport), connection: link,
                            arrival: f.arrival, next: second, timeZone: Airports.find(link.airport)?.timeZone)
                .padding(.top, 32)
        }
        // Der Anschlussflug steht schon im Umstieg.
        ForEach(upcoming.dropFirst(link == nil ? 1 : 2), id: \.uuid) { later($0) }
    }

    /// Zeile, Titel und größte Zahl: ein Ereignis, für VoiceOver ein Element.
    private func head(_ f: Flight, day: TravelDay, next: TravelDay.Next, now: Date) -> some View {
        let inAir = next.kind == .arrival
        let zone = inAir ? f.destinationAirport?.timeZone : f.originAirport?.timeZone
        let origin = f.originAirport?.city ?? f.origin, destination = f.destinationAirport?.city ?? f.destination
        let line = inAir ? T("hero.to", destination) + (big ? "" : "\u{00A0}· " + T("flights.underway"))
            : big ? f.departure.departureTitle(from: now, city: origin, in: zone) : f.departure.departureLine(from: now, city: origin, in: zone)
        let title = next.title(from: now, in: zone), time = next.at.clock(in: zone)
        return VStack(alignment: .leading, spacing: 0) {
            Text(line).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .lineLimit(big ? 2 : 1).minimumScaleFactor(0.8).padding(.top, 6)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Typo.head(30)).tracking(-0.3).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                HStack(alignment: .bottom, spacing: 8) {
                    BigTime(text: time)
                    Spacer(minLength: 0)
                    if !inAir, !big { place(f) }
                }
            }
            // Titel und Zahl wechseln gemeinsam.
            .id(next.kind)
            .transition(.opacity)
        }
        .animation(ShotTime.isShot ? nil : .easeInOut(duration: 0.4), value: next.kind)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([line, f.departure.day(.dateTime.weekday(.wide).day().month(.wide), in: zone), title, time,
                             inAir ? "" : placeText(f)].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityAddTraits(.isHeader)
    }

    private func placeText(_ f: Flight) -> String {
        [f.terminal.isEmpty ? "" : T("detail.terminal") + " " + f.terminal, f.gate.isEmpty ? "" : T("detail.gate") + " " + f.gate]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Rechts neben der Zeit: „Terminal 3 · Gate“ über „F 27“; ohne Gate „Terminal“ über „3“; ohne beides nichts.
    @ViewBuilder private func place(_ f: Flight) -> some View {
        if !f.gate.isEmpty || !f.terminal.isEmpty {
            let gate = !f.gate.isEmpty
            VStack(alignment: .trailing, spacing: 0) {
                Text(gate ? (f.terminal.isEmpty ? "" : T("detail.terminal") + " " + f.terminal + "\u{00A0}· ") + T("detail.gate") : T("detail.terminal"))
                    .font(Typo.text(13, .regular, .caption)).foregroundStyle(Palette.muted)
                Text(gate ? f.gate : f.terminal).font(Typo.light(28, .title)).foregroundStyle(Palette.ink)
            }
            .lineLimit(1).fixedSize()
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.bottom, 8)
        }
    }

    /// Sehr große Schrift: Was sonst unter der Bahn und neben der Zahl steht, als eigene Zeilen.
    private func bigTimes(_ f: Flight, day: TravelDay, next: TravelDay.Next, now: Date) -> some View {
        let zone = f.originAirport?.timeZone
        let stops = day.inAir(now) ? [] : day.stops.filter { $0.kind != next.kind && now < $0.at }
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(stops, id: \.kind) { Text(DepartureRunway.word($0.kind) + " " + $0.at.clock(in: zone)) }
            if next.kind != .departure, next.kind != .arrival { Text(T("detail.departure") + " " + f.departure.clock(in: zone)) }
            if next.kind != .arrival, !f.terminal.isEmpty { Text(T("detail.terminal") + " " + f.terminal).padding(.top, 16) }
            if next.kind != .arrival, !f.gate.isEmpty { Text(T("detail.gate") + " " + f.gate) }
        }
        .font(Typo.text(17)).foregroundStyle(Palette.ink)
        .padding(.top, 8)
    }

    /// Beide Enden der Strecke mit ihrer Ortszeit.
    static func ends(_ f: Flight) -> (from: DepartureRunway.End, to: DepartureRunway.End) {
        (from: DepartureRunway.End(code: f.origin, clock: f.departure.clock(in: f.originAirport?.timeZone)),
         to: DepartureRunway.End(code: f.destination, clock: f.arrival.clock(in: f.destinationAirport?.timeZone)))
    }

    /// „VIE → FRA“ mit Sitz, darunter Nummer und Dauer. Ohne Umstieg steht hier auch die Ankunft.
    /// In der Luft nennt die Strecke darüber schon Kürzel und Zeiten: Dann bleiben Nummer, Dauer und Sitz in einer Zeile.
    private func flightLine(_ f: Flight, connected: Bool, inAir: Bool) -> some View {
        NavigationLink(value: f.uuid) {
            VStack(alignment: .leading, spacing: 4) {
                FlexRow(alignment: .firstTextBaseline, spacing: 8) {
                    if inAir, !big {
                        DotText(Self.detailParts(f, connected: true)).font(Typo.text(17))
                    } else {
                        Text(f.origin + " → " + f.destination).font(Typo.light(22, .title2))
                    }
                    FlexGap()
                    if !f.seat.isEmpty { Text(T("seat.value", f.seat)).font(Typo.text(17)) }
                }
                .foregroundStyle(Palette.ink)
                if !inAir || big {
                    DotText(Self.detailParts(f, connected: connected)).font(Typo.label).foregroundStyle(Palette.muted)
                }
            }
            .frame(maxWidth: .infinity, minHeight: inAir && !big ? 44 : 56, alignment: .topLeading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("nextFlight")
    }

    /// Verspätet oder vorverlegt: „geplant 06:50“.
    static func planned(_ f: Flight) -> String? {
        abs(f.departureDelayMinutes) >= 15 ? T("detail.planned", f.scheduledDeparture.clock(in: f.originAirport?.timeZone)) : nil
    }

    /// „OS 88 · 8 h 45 min · Ankunft 09:25 am Mi. 30. Dez.“
    static func details(_ f: Flight, connected: Bool) -> String { detailParts(f, connected: connected).joined(separator: " · ") }

    static func detailParts(_ f: Flight, connected: Bool) -> [String] {
        var parts = [f.displayNumber, Int(f.arrival.timeIntervalSince(f.departure) / 60).hoursMinutes]
        if !connected {
            let a = f.originAirport?.timeZone, b = f.destinationAirport?.timeZone
            let sameDay = f.departure.day(.dateTime.year().month().day(), in: a) == f.arrival.day(.dateTime.year().month().day(), in: b)
            let time = f.arrival.clock(in: b)
            parts.append(sameDay ? T("detail.arrival") + " " + time : T("flights.arrivalOn", time, f.arrival.shortDay(in: b)))
        }
        if let planned = planned(f) { parts.append(planned) }
        return parts
    }

    /// Weiterer Flug: Strecke, darunter Tag, Zeit und Nummer.
    private func later(_ f: Flight) -> some View {
        let zone = f.originAirport?.timeZone
        let line = [f.departure.shortDay(in: zone), f.departure.clock(in: zone), f.displayNumber,
                    Self.planned(f) ?? "", f.isSample ? T("sample.tag") : ""]
        return NavigationLink(value: f.uuid) {
            VStack(alignment: .leading, spacing: 4) {
                Text(f.route).font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
                DotText(line).font(Typo.label.monospacedDigit()).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .padding(.top, 28)
    }
}
