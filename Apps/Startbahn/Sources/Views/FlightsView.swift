import SwiftUI
import SwiftData
import PhotoCore

/// Start: Titel und größte Zahl meinen immer das nächste Ereignis (`TravelDay`). Darunter die Bahn, der Flug, der Umstieg und die weiteren
/// Flüge. Ist der nächste Flug annulliert oder am Ziel gelandet, hat die Seite genau dieses Thema (`StartPage`). Die neue Gestaltung zeigt
/// dasselbe als senkrechte Bahn (`DayRunway`).
struct FlightsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Flight.scheduledDeparture) private var flights: [Flight]
    @State private var path: [UUID] = []
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.jetzt) private var now
    @State private var editing: Edit?
    @State private var steps: Steps?
    @State private var guide: Plan.Connection?
    @State private var gone: Flight?
    @State private var instead: Instead?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Ein Blatt „Ändern“ und wo es aufgeht.
    struct Edit: Identifiable {
        let flight: Flight
        let start: FlightEditView.Start
        var id: UUID { flight.uuid }
    }

    struct Steps: Identifiable {
        let reason: NextSteps.Reason
        let first: Flight
        let next: Flight
        var id: UUID { next.uuid }
    }

    /// Neuer Flug statt des verpassten Anschlusses.
    struct Instead: Identifiable {
        let draft: FlightDraft
        let missed: Flight
        var id: UUID { missed.uuid }
    }

    private var big: Bool { typeSize.isAccessibilitySize }
    private var bold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Nebenzeilen: in der neuen Gestaltung dunkler.
    private var side: Color { bold ? Palette.side : Palette.muted }
    private var upcoming: [Flight] { StartPage.upcoming(flights, now: now) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { page }
                    .titlePlace().rand().padding(.bottom, 24)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .scrollBounceBehavior(.basedOnSize)
            .shotBottom()
            .statusGround()
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { FlightDetailView(flight: f).onAppear { nav.sheetSeen = true } }
            }
            .sheet(item: $editing) { e in FlightEditView(flight: e.flight, start: e.start) { gone = e.flight }.onAppear { nav.sheetSeen = true } }
            .sheet(item: $steps) { s in
                NextStepsView(reason: s.reason, first: s.first, next: s.next) { openRights(s.first) }.onAppear { nav.sheetSeen = true }
            }
            .sheet(item: $instead) { x in
                ManualFlightView(draft: x.draft, step: nil, showsNumber: true) { new in
                    NextSteps.replace(x.missed, with: new, flights: flights, context: context)
                }
                .onAppear { nav.sheetSeen = true }
            }
            .sheet(item: $guide) { GuideSheet(connection: $0).onAppear { nav.sheetSeen = true } }
            .onChange(of: editing == nil) { _, closed in
                // Im Blatt gelöscht: erst das Blatt schließen, dann den Flug entfernen.
                guard closed, let f = gone else { return }
                gone = nil
                if let removal = Removal.remove(f, from: flights, context: context) { nav.removal = removal }
            }
        }
        #if DEBUG
        .task { await openShot() }
        #endif
    }

    @ViewBuilder private var page: some View {
        switch StartPage.of(flights, now: now) {
        case .empty: empty
        case .cancelled(let f): cancelled(f)
        case .landed(let f):
            if bold { dayLanded(f) } else { landed(f) }
        case .stranded(let f, let next):
            if bold { lost(f, next: next) } else { stranded(f, next: next) }
        case .next(let f):
            if bold { day(f) } else { hero(f) }
        }
    }

    private func openRights(_ f: Flight) {
        nav.rightsFlight = f.uuid
        nav.tab = .rights
    }

    // MARK: Kein Flug

    /// Eine leere Bordkarte, ein Satz, zwei Wege.
    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: T("flights.empty.title"), sub: T("flights.empty.text"), schrift: .t17)
            // Bei größter Schrift bleibt es bei der flachen Karte, damit beide Knöpfe ohne Rollen da sind.
            if bold, !big { DayRunway(parts: [DayPlan.blank], now: now).padding(.top, 20) } else { EmptyPass().padding(.top, 24) }
            Button(T("scan.button")) { nav.scan = true; nav.tab = .add }
                .buttonStyle(BlockButtonStyle()).padding(.top, 24)
                .accessibilityIdentifier("emptyScan")
            Button(T("add.manual")) { nav.tab = .add }
                .buttonStyle(BlockButtonStyle(outlined: true, follows: true)).padding(.top, big ? 0 : 4)
        }
    }

    // MARK: Nächster Flug

    /// Alles zum nächsten Flug und was danach kommt.
    @ViewBuilder private func hero(_ f: Flight) -> some View {
        let day = TravelDay(f)
        let next = day.next(now)
        let second = upcoming.first { $0.uuid != f.uuid }
        let link = second.flatMap { Plan.connection(from: f, to: $0) }
        let line = HeadLine.of(f, link: link, flights: flights, now: now)
        let inAir = day.inAir(now)
        head(f, day: day, next: next, line: line)
        DepartureRunway(flight: f, now: now, ends: Self.ends(f, now: now), onlyAhead: link?.buffer == .gone).padding(.top, 12)
        // Gelandet und wenig Zeit: Wohin, steht vor allem anderen.
        hurry(f)
        // Zu kurz oder weg: Was jetzt zu tun ist, steht direkt unter der Bahn, die Flugdaten danach.
        if let link, let second, link.buffer.isAlarm { strip(link, f, second).padding(.top, 24) }
        flightLine(f, connected: link != nil || inAir, delay: delayTitle(f, inAir: inAir)).padding(.top, link?.buffer.isAlarm == true ? 24 : 16)
        if f.seat.isEmpty, f.leaveAt == nil, f.boardingAt == nil, !f.isSample, !inAir {
            Button(T("flights.complete")) { editing = Edit(flight: f, start: .top) }
                .buttonStyle(LinkStyle()).accessibilityIdentifier("completeFlight")
        }
        if let link, let second, !link.buffer.isAlarm { strip(link, f, second).padding(.top, 24) }
        // Der Anschlussflug steht schon im Umstieg.
        let rest = others(after: f, without: link == nil ? nil : second)
        list(rest, first: {
            if let feeder = StartPage.perhapsMissed(f, in: flights, now: now) ?? (inAir ? Plan.risk(for: f, in: flights) : nil) { missedRow(feeder, f) }
            if let feeder = StartPage.feeder(of: f, in: flights, now: now) { landedRow(feeder) }
        }, alone: f)
            .padding(.top, link == nil || link?.buffer.isAlarm == true ? 16 : 24)
        foot
    }

    @ViewBuilder private func hurry(_ f: Flight) -> some View {
        if let rush = StartPage.rush(f, in: flights, now: now) {
            VStack(alignment: .leading, spacing: 2) {
                Text(rush.go).schrift(.urgent).foregroundStyle(Palette.danger).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Text(rush.left).schrift(.t15).foregroundStyle(Palette.ink)
            }
            .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("rush")
        }
    }

    private func strip(_ link: Plan.Connection, _ f: Flight, _ second: Flight) -> some View {
        ConnectionStrip(connection: link, first: f, next: second, now: now, onGuide: { guide = link }) {
            steps = Steps(reason: link.buffer == .gone ? .gone : .short, first: f, next: second)
        }
    }

    /// „Verspätung eintragen“ ab einem Tag vorher bis zum Abflug; ist ein neuer Abflug eingetragen, „ändern“.
    private func delayTitle(_ f: Flight, inAir: Bool) -> String? {
        guard !f.isSample, !inAir, f.departure.timeIntervalSince(now) <= 86_400 else { return nil }
        return T(f.estimatedDeparture == nil ? "flights.delay.add" : "flights.delay.edit")
    }

    /// Titel, Unterzeile, größte Zahl: ein Ereignis, für VoiceOver ein Element.
    private func head(_ f: Flight, day: TravelDay, next: TravelDay.Next, line: HeadLine) -> some View {
        let inAir = next.kind == .arrival
        let zone = inAir ? f.destinationAirport?.timeZone : f.originAirport?.timeZone
        let title = next.title(from: now, in: zone), time = next.at.clock(in: zone)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: title)
                HeadLineText(line: line).padding(.top, 2)
                HStack(alignment: .bottom, spacing: 8) {
                    BigTime(text: time)
                    Spacer(minLength: 0)
                    if !inAir, !big { place(f) }
                }
                .padding(.top, 4)
            }
            // Titel und Zahl wechseln gemeinsam.
            .id(next.kind)
            .transition(.opacity)
        }
        .animation(Moving.animation(.easeInOut(duration: 0.4), reduced: false), value: next.kind)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([title, line.spoken, f.departure.day(.dateTime.weekday(.wide).day().month(.wide), in: zone), time,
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
                Text(gate ? (f.terminal.isEmpty ? "" : T("detail.terminal") + " " + f.terminal + " · ") + T("detail.gate") : T("detail.terminal"))
                    .schrift(.t13).foregroundStyle(Palette.muted)
                Text(gate ? f.gate : f.terminal).schrift(.light(28, 32)).foregroundStyle(Palette.ink)
            }
            .lineLimit(1).fixedSize()
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.bottom, 9)
        }
    }

    /// Beide Enden der Strecke mit ihrer Ortszeit; der Tag steht dabei, wo er sonst fehlt.
    static func ends(_ f: Flight, now: Date) -> (from: DepartureRunway.End, to: DepartureRunway.End) {
        let a = f.originAirport?.timeZone, b = f.destinationAirport?.timeZone
        // Gelandet: Der Tag steht schon unter dem Titel.
        let flying = now < f.arrival
        return (from: DepartureRunway.End(code: f.origin, clock: flying ? f.departure.clock(in: a, unless: now) : f.departure.clock(in: a)),
                to: DepartureRunway.End(code: f.destination, clock: flying && f.arrivalNeedsDay ? f.arrival.weekdayClock(in: b) : f.arrival.clock(in: b)))
    }

    /// „Wien → Frankfurt“ öffnet den Flug, rechts die eine Handlung, darunter Kürzel, Nummer, Sitz und Dauer, ohne Umstieg auch die Ankunft.
    /// Passt beides nicht nebeneinander, steht die Handlung für sich darunter; Orte werden nie gekürzt.
    @ViewBuilder private func flightLine(_ f: Flight, connected: Bool, delay: String?) -> some View {
        let all = Self.detailParts(f, connected: connected, seat: true), parts = [f.origin + "\u{2013}" + f.destination] + all
        if big {
            // Nummer und Sitz, dann die Zeiten: Kürzel, Terminal und Gate stehen schon darüber. So bleibt der Umstieg ohne Rollen zu sehen.
            let first = f.seat.isEmpty ? 1 : 2
            VStack(alignment: .leading, spacing: 0) {
                openFlight(f, parts: parts, fits: false)
                Group {
                    DotText(Array(all.prefix(first)))
                    DotText(Array(all.dropFirst(first)))
                }
                .schrift(.t15).foregroundStyle(Palette.muted).accessibilityHidden(true)
                delayLink(f, delay)
            }
        } else {
            let detail = DotText(parts).schrift(.t15).foregroundStyle(Palette.muted).padding(.top, -4).accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 12) {
                        openFlight(f, parts: parts, fits: true)
                        Spacer(minLength: 0)
                        delayLink(f, delay)
                    }
                    // Die Angaben entscheiden nicht mit, ob beides nebeneinander passt: Sie dürfen umbrechen.
                    detail.frame(idealWidth: 0, maxWidth: .infinity, alignment: .leading)
                }
                VStack(alignment: .leading, spacing: 0) {
                    openFlight(f, parts: parts, fits: false)
                    detail
                    delayLink(f, delay)
                }
            }
        }
    }

    /// `fits`: in einer Zeile, sonst darf ein langer Ort umbrechen.
    private func openFlight(_ f: Flight, parts: [String], fits: Bool) -> some View {
        NavigationLink(value: f.uuid) {
            HStack(spacing: 6) {
                Text(f.townRoute).schrift(.light22).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                    .lineLimit(fits ? 1 : nil).fixedSize(horizontal: fits, vertical: true)
                Arrow()
            }
            .frame(minHeight: 44).contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(([f.route] + parts).joined(separator: ", "))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("nextFlight")
    }

    @ViewBuilder private func delayLink(_ f: Flight, _ title: String?) -> some View {
        if let title {
            Button(title) { editing = Edit(flight: f, start: .top) }
                .buttonStyle(LinkStyle(schrift: .t15b)).accessibilityIdentifier("enterDelay")
        }
    }

    /// Verspätet oder vorverlegt: „geplant 06:50“, an einem anderen Tag als der neue Abflug mit Wochentag.
    static func planned(_ f: Flight) -> String? {
        guard abs(f.departureDelayMinutes) >= 15 else { return nil }
        return T("detail.planned", f.scheduledDeparture.clock(in: f.originAirport?.timeZone, unless: f.departure))
    }

    /// „OS 88 · Sitz 14A · 8 h 45 min · Ankunft 09:25 am Do. 31. Dez.“
    static func detailParts(_ f: Flight, connected: Bool, seat: Bool = false) -> [String] {
        var parts = [f.displayNumber.unbroken, seat && !f.seat.isEmpty ? T("seat.value", f.seat.unbroken) : "", Int(f.arrival.timeIntervalSince(f.departure) / 60).hoursMinutes, planned(f) ?? ""]
        if !connected {
            let zone = f.destinationAirport?.timeZone, time = f.arrival.clock(in: zone)
            if f.arrivalIsEstimate { parts.append(T("conn.estimated") + " " + (f.arrivalNeedsDay ? f.arrival.weekdayClock(in: zone) : time)) } else {
                parts.append(f.arrivalNeedsDay ? T("flights.arrivalOn", time, f.arrival.shortDay(in: zone)) : T("detail.arrival") + " " + time)
            }
        }
        return parts.filter { !$0.isEmpty }
    }

    // MARK: Neue Gestaltung: der Reisetag als senkrechte Bahn

    /// Titel und Gate, die Bahn mit allen Zeiten und Umstiegen, darunter die eine Handlung. Sitz und Nummer stehen in der ersten Zeile, Flugzeit
    /// und alles Weitere auf der Seite des Flugs, einen Tipp auf die Bahn entfernt.
    @ViewBuilder private func day(_ f: Flight) -> some View {
        let transfers = DayPlan.chain(from: f, upcoming: upcoming)
        let alarm = transfers.first { $0.link.buffer.isAlarm }
        let inAir = TravelDay(f).inAir(now)
        // Zwei Umstiege: enger, damit „Verspätung eintragen“ ganz über der Menüleiste steht.
        let long = transfers.count > 1 && !big
        DayHead.of(f, flights: flights, now: now)
        // Vor den Zeiten, damit niemand sie für Live-Daten hält.
        if !f.isSample {
            Text(T("day.source")).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
        }
        hurry(f)
        // Bei größter Schrift steht vor der langen Bahn, was los und was zu tun ist.
        if big, let alarm {
            Text(DayPlan.words(alarm, now: now).title).schrift(.event).foregroundStyle(Palette.danger).fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 12)
            stepsButton(alarm).padding(.top, 12)
        }
        DayRunway(parts: DayPlan.parts(f, transfers: transfers, now: now), now: now,
                  share: RouteTrace.enRoute(departure: f.departure, arrival: f.arrival, now: now)) { guide = $0 }
            .padding(.top, Screen.isSmall || long ? 6 : 20)
        if !big, let alarm { stepsButton(alarm).padding(.top, Screen.isSmall ? 8 : 16) }
        changes(f, delay: delayTitle(f, inAir: inAir), completes: f.seat.isEmpty && f.leaveAt == nil && f.boardingAt == nil && !f.isSample && !inAir)
            .padding(.top, long ? 2 : alarm == nil || big ? 8 : Screen.isSmall ? 12 : 20)
        dayList(f, transfers: transfers, inAir: inAir)
        // Woher die Zeiten kommen, steht schon oben.
        if flights.contains(where: \.isSample) || nav.remindersDenied { foot }
    }

    private func stepsButton(_ t: DayTransfer) -> some View {
        Button(T(big ? "conn.stepsShort" : "conn.steps")) {
            steps = Steps(reason: t.link.buffer == .gone ? .gone : .short, first: t.first, next: t.next)
        }
        .buttonStyle(BlockButtonStyle(low: true, dark: true)).accessibilityIdentifier("nextSteps")
    }

    /// Schluss der Bahn, unter einer Linie: womit man die Zeiten ändert oder ergänzt.
    @ViewBuilder private func changes(_ f: Flight, delay: String?, completes: Bool) -> some View {
        if !f.isSample, delay != nil || completes {
            VStack(alignment: .leading, spacing: 0) {
                Line()
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 24) { changeLinks(f, delay: delay, completes: completes) }
                    VStack(alignment: .leading, spacing: 0) { changeLinks(f, delay: delay, completes: completes) }
                }
                .padding(.vertical, 4)
            }
        }
    }

    @ViewBuilder private func changeLinks(_ f: Flight, delay: String?, completes: Bool) -> some View {
        delayLink(f, delay)
        if completes {
            Button(T("flights.complete")) { editing = Edit(flight: f, start: .top) }
                .buttonStyle(LinkStyle(schrift: .t15b)).accessibilityIdentifier("completeFlight")
        }
    }

    /// Was nicht auf der Bahn steht: offene Fragen, spätere Flüge unter „Danach“, sonst der Weg zu den Rechten.
    private func dayList(_ f: Flight, transfers: [DayTransfer], inAir: Bool) -> some View {
        let rest: [Flight] = others(besides: [f.uuid] + transfers.map { $0.next.uuid })
        let missed: Flight? = StartPage.perhapsMissed(f, in: flights, now: now) ?? (inAir ? Plan.risk(for: f, in: flights) : nil)
        let feeder: Flight? = StartPage.feeder(of: f, in: flights, now: now)
        return VStack(spacing: 0) {
            if let missed { missedRow(missed, f) }
            if let feeder { landedRow(feeder) }
            if !rest.isEmpty { laterTitle }
            ForEach(rest, id: \.uuid) { other in row(other, line: other.uuid != rest.first?.uuid) }
            if rest.isEmpty, !f.isSample { FlightRightsRow(flight: f, tone: Palette.side) }
        }
        .padding(.top, Screen.isSmall ? 0 : 12)
    }

    /// Linie und „Danach“ über den späteren Flügen. Rückt an die erste Zeile, die oben selbst Luft hat.
    private var laterTitle: some View {
        VStack(alignment: .leading, spacing: 0) {
            Line()
            Text(T("day.after")).schrift(.t13b).foregroundStyle(Palette.side).padding(.top, 12).accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, -10)
    }

    /// Am Ziel: das Flugzeug steht am Ende der Bahn, die große Zahl ist die Ankunft laut Plan.
    @ViewBuilder private func dayLanded(_ f: Flight) -> some View {
        TitleBlock(title: T("flights.landed.title"), sub: T("flights.landed.in", f.destinationAirport?.city ?? f.destination) + " · " + f.arrival.shortDay(in: f.destinationAirport?.timeZone))
        DayRunway(parts: DayPlan.parts(f, transfers: [], now: now), now: now, share: 1).padding(.top, 16)
        Text(T("flights.landed.ask")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
        Button(T("rights.addArrival")) { editing = Edit(flight: f, start: .arrival) }.buttonStyle(BlockButtonStyle()).padding(.top, 16)
            .accessibilityIdentifier("addArrival")
        let rest = others(after: f, without: nil)
        if !rest.isEmpty {
            VStack(spacing: 0) { ForEach(rest, id: \.uuid) { other in row(other, line: other.uuid != rest.first?.uuid) } }.padding(.top, 8)
        }
        foot
    }

    // MARK: Annulliert, nicht mitgenommen

    /// Der nächste Flug fällt aus oder ging ohne einen: was ist, was zusteht, wie es weitergeht.
    @ViewBuilder private func cancelled(_ f: Flight) -> some View {
        let zone = f.originAirport?.timeZone, city = f.originAirport?.city ?? f.origin
        let near = f.scheduledDeparture.daysAhead(of: now, in: zone) <= 1
        let day = near ? f.scheduledDeparture.departureTitle(from: now, city: city, in: zone) : f.scheduledDeparture.departureLine(from: now, city: city, in: zone)
        let off = f.isCancelled, sub = day + " · " + T("detail.planned", f.scheduledDeparture.clock(in: zone))
        TitleBlock(title: off ? T("flights.cancelled", f.displayNumber) : T("disruption.deniedBoarding"), sub: off ? sub : f.displayNumber.unbroken + " · " + sub)
        // Gesperrt ist die Bahn nur, wenn der Flug ausfällt; ohne einen flog er trotzdem.
        if bold { DayRunway(parts: [DayPlan.grounded(f)], now: now).padding(.top, 16) } else if off { ClosedRunway().padding(.top, 24) }
        Text(T(off ? "flights.cancelled.text" : "flights.denied.text")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
        Button(T("flights.claim")) { openRights(f) }.buttonStyle(BlockButtonStyle()).padding(.top, 16).accessibilityIdentifier("checkRights")
        Button(T("flights.cancelled.new")) { nav.tab = .add }.buttonStyle(BlockButtonStyle(outlined: true, follows: true)).accessibilityIdentifier("replacement")
        let rest = others(after: f, without: nil)
        if !rest.isEmpty {
            SectionTitle(text: T("flights.nextUp"))
            VStack(spacing: 0) {
                ForEach(rest, id: \.uuid) { row($0) }
                Line()
            }
        }
        foot
    }

    // MARK: Gelandet

    /// Am Ziel: Die eine Angabe, die noch fehlt, ist die echte Ankunft.
    @ViewBuilder private func landed(_ f: Flight) -> some View {
        let zone = f.destinationAirport?.timeZone
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: T("flights.landed.title"), sub: T("flights.landed.in", f.destinationAirport?.city ?? f.destination) + " · " + f.arrival.shortDay(in: zone))
            BigTime(text: f.arrival.clock(in: zone)).padding(.top, 4)
        }
        .accessibilityElement(children: .combine)
        DepartureRunway(flight: f, now: now, ends: Self.ends(f, now: now)).padding(.top, 12)
        flightLine(f, connected: true, delay: nil).padding(.top, 16)
        Text(T("flights.landed.ask")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
        Button(T("rights.addArrival")) { editing = Edit(flight: f, start: .arrival) }.buttonStyle(BlockButtonStyle()).padding(.top, 16)
            .accessibilityIdentifier("addArrival")
        let rest = others(after: f, without: nil)
        if !rest.isEmpty {
            VStack(spacing: 0) {
                ForEach(rest, id: \.uuid) { row($0) }
                Line()
            }
            .padding(.top, 24)
        }
        foot
    }

    // MARK: Gelandet, Anschluss weg

    /// Am Umsteigeort, und der Anschluss ging laut Plan schon: wie es weitergeht, dann die Ankunft. Nie steht da, man sitze im Anschluss.
    @ViewBuilder private func stranded(_ f: Flight, next: Flight) -> some View {
        let zone = f.destinationAirport?.timeZone
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: T(f.actualArrival == nil ? "flights.landed.title" : "edit.arrived"),
                       sub: T("flights.landed.in", f.destinationAirport?.city ?? f.destination) + " · " + f.arrival.shortDay(in: zone))
            BigTime(text: f.arrival.clock(in: zone)).padding(.top, 4)
        }
        .accessibilityElement(children: .combine)
        DepartureRunway(flight: f, now: now, ends: Self.ends(f, now: now)).padding(.top, 12)
        strip(Plan.lostConnection(from: f, to: next), f, next).padding(.top, 24)
        if f.actualArrival == nil, !f.isSample {
            Button(T("rights.addArrival")) { editing = Edit(flight: f, start: .arrival) }.buttonStyle(BlockButtonStyle(outlined: true, follows: true)).padding(.top, big ? 0 : 4)
                .accessibilityIdentifier("addArrival")
        }
        flightLine(f, connected: true, delay: nil).padding(.top, 16)
        list(others(after: f, without: next), first: { EmptyView() }, alone: f).padding(.top, 16)
        foot
    }

    /// Neue Gestaltung: zuerst, was los ist, dann die drei Schritte. Die Flüge und die offene Frage nach der Ankunft folgen darunter.
    @ViewBuilder private func lost(_ f: Flight, next: Flight) -> some View {
        let zone = next.originAirport?.timeZone
        TitleBlock(title: T("conn.goneLanded", next.displayNumber.unbroken),
                   sub: T("conn.title", next.originAirport?.city ?? next.origin) + " · " + f.arrival.shortDay(in: zone))
            .accessibilityElement(children: .combine)
        LostLinkPicture(link: LostLink(first: f, next: next)).padding(.top, 20)
        LostSteps(first: f, next: next, onNew: { instead = Instead(draft: FlightDraft(instead: next, after: f), missed: next) }, onRights: { openRights(f) })
            .padding(.top, Screen.isSmall ? 18 : 26)
        VStack(spacing: 0) {
            landedRow(f)
            ForEach([f, next], id: \.uuid) { lostRow($0) }
            ForEach(others(after: f, without: next), id: \.uuid) { row($0) }
            Line()
        }
        Note(text: T("steps.rebookText") + " " + T("steps.unknown", next.displayNumber.unbroken))
        foot
    }

    /// Die beiden Flüge des Umstiegs, zum Öffnen.
    private func lostRow(_ f: Flight) -> some View {
        NavigationLink(value: f.uuid) {
            Row { NameText(name: f.route, parts: [f.displayNumber.unbroken, f.departure.clock(in: f.originAirport?.timeZone), f.sampleMark]) } value: { Arrow() }
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
    }

    /// Am Umsteigeort: die offene Frage zum ersten Flug, bis sie beantwortet ist.
    @ViewBuilder private func landedRow(_ f: Flight) -> some View {
        if f.actualArrival == nil, !f.isSample {
            let ask = T("flights.landed.rowAsk")
            Button { editing = Edit(flight: f, start: .arrival) } label: {
                Row(stacks: true) {
                    NameText(name: T("flights.landed.row", f.displayNumber.unbroken, f.arrival.clock(in: f.destinationAirport?.timeZone)), parts: [ask], tone: side)
                } value: {
                    Text(T("action.enter")).schrift(.t15b).foregroundStyle(Palette.accent).fixedSize()
                }
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("landedArrival")
        }
    }

    /// Zu wenig Zeit am Umsteigeort: Ob der Anschluss weg ist, sagt der Nutzer; dahinter stehen die nächsten Schritte.
    private func missedRow(_ first: Flight, _ next: Flight) -> some View {
        Button { steps = Steps(reason: first.isGrounded ? .cancelled : .short, first: first, next: next) } label: {
            Row { NameText(name: T("conn.missedAsk"), parts: [next.displayNumber.unbroken, T("steps.new")], tone: side) } value: { Arrow() }
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("perhapsMissed")
    }

    // MARK: Weitere Flüge

    /// Alle übrigen, auch die ohne einen gingen, in der Reihenfolge ihres Tages.
    private func others(after f: Flight, without connection: Flight?) -> [Flight] {
        others(besides: [f.uuid] + (connection.map { [$0.uuid] } ?? []))
    }

    private func others(besides known: [UUID]) -> [Flight] {
        (upcoming + StartPage.grounded(flights, now: now)).filter { !known.contains($0.uuid) }.sorted { $0.departure < $1.departure }
    }

    /// Weitere Flüge; gibt es keinen und auch keinen Umstieg, steht hier der Weg zu den Rechten dieses Flugs.
    @ViewBuilder private func list<First: View>(_ rest: [Flight], @ViewBuilder first: () -> First, alone f: Flight) -> some View {
        VStack(spacing: 0) {
            first()
            ForEach(rest, id: \.uuid) { row($0) }
            if rest.isEmpty, !f.isSample { FlightRightsRow(flight: f) }
            Line()
        }
    }

    /// Weiterer Flug: Strecke, darunter Tag, Zeit und Nummer. Ging der Zubringer ohne einen, steht das hier mit dem Weg zu den nächsten Schritten.
    @ViewBuilder private func row(_ f: Flight, line: Bool = true) -> some View {
        let zone = f.originAirport?.timeZone
        let parts = [f.departure.shortDay(in: zone), f.departure.clock(in: zone), f.displayNumber.unbroken, Self.planned(f) ?? "", f.sampleMark]
        if f.isGrounded {
            Button { openRights(f) } label: {
                Row {
                    VStack(alignment: .leading, spacing: 4) {
                        NameText(name: f.route, parts: Array(parts.prefix(3)), tone: side)
                        StateLine(text: FlightDetailView.mark(f, flights: flights, now: now).text)
                    }
                } value: { Arrow() }
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("cancelledFlight")
        } else if let cause = Plan.risk(for: f, in: flights) {
            VStack(alignment: .leading, spacing: 0) {
                Line()
                VStack(alignment: .leading, spacing: big ? 12 : 8) {
                    NavigationLink(value: f.uuid) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .top, spacing: 12) {
                                NameText(name: f.route, parts: parts, tone: side).frame(maxWidth: .infinity, alignment: .leading)
                                Arrow().padding(.top, 5)
                            }
                            StateLine(text: T("state.risk"))
                        }
                        .contentShape(Rectangle())
                        .accessibilityElement(children: .combine)
                    }
                    .buttonStyle(.plain)
                    Button(T("conn.steps")) { steps = Steps(reason: .cancelled, first: cause, next: f) }
                        .buttonStyle(LinkStyle(schrift: .t15b, reach: true)).accessibilityIdentifier("nextSteps")
                }
                .padding(.vertical, 14)
            }
        } else {
            NavigationLink(value: f.uuid) {
                Row(line: line) { NameText(name: f.route, parts: parts, tone: side) } value: { Arrow() }.accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Schlusszeile

    /// Genau ein Satz am Ende: Beispiele, ausgeschaltete Mitteilungen oder woher die Zeiten kommen.
    @ViewBuilder private var foot: some View {
        if flights.contains(where: \.isSample) {
            footRow(T("sample.note"), T("sample.clear"), id: "removeSample") { DemoData.removeSamples(from: context) }
        } else if nav.remindersDenied {
            footRow(T("remind.denied"), T("remind.on"), id: "allowReminders") {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
        } else {
            Note(text: T("flights.live"))
        }
    }

    private func footRow(_ text: String, _ button: String, id: String, action: @escaping () -> Void) -> some View {
        Row(stacks: true, line: false) {
            Text(text).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        } value: {
            Button(button, action: action).buttonStyle(LinkStyle(schrift: .t15b, reach: true)).accessibilityIdentifier(id)
        }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: Flug, „Ändern“ oder „Nächste Schritte“ öffnen, sobald die Flüge da sind.
    private func openShot() async {
        guard ShotTime.isShot else { return }
        let d = UserDefaults.standard
        for i in 1..<12 where !nav.sheetSeen {
            try? await Task.sleep(for: .milliseconds(500))
            if let number = d.string(forKey: "shotFlight"), path.isEmpty, let f = flights.first(where: { $0.number == number }) { path = [f.uuid] }
            if let place = d.string(forKey: "shotEdit"), let f = d.object(forKey: "shotArrived") == nil ? upcoming.first : flights.first(where: { $0.number == "OS111" }) { editing = Edit(flight: f, start: FlightEditView.Start(rawValue: place) ?? .top) }
            if d.bool(forKey: "shotSteps") { openShotSteps() }
            if d.bool(forKey: "shotGuide"), let link = shotLink { guide = link }
            guard d.string(forKey: "shotEdit") != nil || d.bool(forKey: "shotSteps") || d.bool(forKey: "shotGuide") else { continue }
            // Auf langsamen Macs braucht das Blatt länger: jedes Mal mehr Geduld.
            try? await Task.sleep(for: .milliseconds(1200 * i))
            // Ein Blatt, das zu früh aufgehen soll, verschluckt iOS manchmal: noch einmal.
            if !nav.sheetSeen { editing = nil; steps = nil; guide = nil }
        }
    }

    /// Der Umstieg, den der Start gerade zeigt.
    private var shotLink: Plan.Connection? {
        guard case .next(let f) = StartPage.of(flights, now: now), let second = upcoming.first(where: { $0.uuid != f.uuid }) else { return nil }
        return Plan.connection(from: f, to: second)
    }

    private func openShotSteps() {
        guard let next = flights.first(where: { $0.number == "LH400" }), let first = flights.first(where: { $0.number == "OS111" }) else { return }
        let reason: NextSteps.Reason = first.isGrounded ? .cancelled : Plan.connection(from: first, to: next)?.buffer == .gone ? .gone : .short
        steps = Steps(reason: reason, first: first, next: next)
    }
    #endif
}

/// Der Zustand in Rot unter den Angaben: eine eigene Zeile, mit großem Anfang, nie mitten im Wort oder nach dem Punkt umbrochen.
private struct StateLine: View {
    let text: String
    var body: some View {
        Text(text.prefix(1).localizedUppercase + text.dropFirst()).schrift(.t15b).foregroundStyle(Palette.danger)
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }
}

/// Unterzeile auf dem Start. Passt sie nicht, fällt erst „Heute,“ weg, dann wird sie kleiner; zuletzt und bei größter Schrift steht der Zustand
/// darunter.
struct HeadLineText: View {
    let line: HeadLine
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize { stacked([line.day, line.text].filter { !$0.isEmpty }.joined(separator: ", ")) } else {
                ViewThatFits(in: .horizontal) {
                    if !line.day.isEmpty { text(line.day + ", " + line.text, 15) }
                    text(line.text, 15)
                    text(line.text, 12.75)
                    stacked([line.text, line.date].filter { !$0.isEmpty }.joined(separator: " · "))
                }
            }
        }
    }

    private func stacked(_ lead: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(lead).schrift(.t15)
            if !line.flag.isEmpty { Text(line.flag).schrift(.t15b).foregroundStyle(color) }
        }
        .foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    private var color: Color { line.tone == .bad ? Palette.danger : line.tone == .caution ? Palette.caution : Palette.ink }

    private func text(_ lead: String, _ size: CGFloat) -> some View {
        let plain = Schrift(face: .text, size: size, line: 20, style: .subheadline), strong = Schrift(face: .bold, size: size, line: 20, style: .subheadline)
        let whole = [lead, line.date].filter { !$0.isEmpty }.joined(separator: " · ")
        let first: Text = Text(line.flag.isEmpty ? whole : whole + " · ").foregroundColor(Palette.muted)
        let last: Text = Text(line.flag).font(strong.font).foregroundColor(color)
        return (first + last).schrift(plain).lineLimit(1)
    }
}
