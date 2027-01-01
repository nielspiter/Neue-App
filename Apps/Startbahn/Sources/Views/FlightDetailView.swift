import SwiftUI
import SwiftData
import PhotoCore

/// Ein Flug: Titel, Datum, Bordkarte, derselbe Satz und dieselbe Bahn wie auf dem Start, danach die Rechte.
struct FlightDetailView: View {
    @Bindable var flight: Flight
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var flights: [Flight]
    @State private var editing = false
    /// Im Bearbeiten-Blatt gelöscht: erst das Blatt schließen, dann den Flug entfernen.
    @State private var gone = false
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            PageBar {
                if !big {
                    ShareLink(item: shareText) { Icon(.share, size: 22).foregroundStyle(Palette.accent).frame(width: 44, height: 44).contentShape(Rectangle()) }
                        .padding(.trailing, -11)
                        .accessibilityLabel(T("detail.share")).accessibilityIdentifier("shareFlight")
                }
                BarButton(T("detail.edit")) { editing = true }.accessibilityIdentifier("editFlight")
            }
            ScrollView { content }
        }
        .background(Palette.paper)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $editing, onDismiss: {
            guard gone else { return }
            gone = false
            guard let removal = Removal.remove(flight, from: flights, context: context) else { return }
            nav.removal = removal
            dismiss()
        }) { FlightEditView(flight: flight) { gone = true } }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("detail.route", flight.originAirport?.city ?? flight.origin, flight.destinationAirport?.city ?? flight.destination))
            state.padding(.top, 2)
            WidePass(flight: flight).padding(.top, 16)
            way
            if flight.crossesDateLine { Note(text: T("detail.localTime"), top: 24) }
            if !facts.isEmpty || asksFlew || FlightRightsRow.entry(flight, flights: flights, now: now) != nil {
                VStack(spacing: 0) {
                    ForEach(facts, id: \.0) { fact in
                        Row(fact.0, muted: true, stacks: true) { RowText(text: fact.1) }.accessibilityElement(children: .combine)
                    }
                    if asksFlew { FlewRow(flight: flight, flights: flights) }
                    FlightRightsRow(flight: flight)
                    Line()
                }
                .padding(.top, 24)
            }
            Note(text: sourceText)
            // Bei sehr großer Schrift hat das Zeichen oben zu wenig Platz: Teilen als Textknopf am Ende.
            if big {
                ShareLink(item: shareText) { Text(T("detail.share")) }.buttonStyle(LinkStyle()).padding(.top, 8)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .rand().padding(.bottom, 16)
    }

    // MARK: Unterzeile

    /// Tag, dann was daran nicht stimmt. Passt beides nicht in eine Zeile, steht der Zustand ganz in der nächsten.
    private var state: some View {
        let day = [flight.scheduledDeparture.shortDay(in: flight.originAirport?.timeZone), flight.sampleMark].filter { !$0.isEmpty }.joined(separator: " · ")
        let mark = Self.mark(flight, flights: flights, now: now)
        let first: Text = Text(day + " · ").foregroundColor(Palette.muted)
        let color: Color = mark.tone == .bad ? Palette.danger : mark.tone == .strong ? Palette.ink : Palette.muted
        let last: Text = Text(mark.text).font((mark.tone == .plain ? Schrift.t15 : Schrift.t15b).font(at: typeSize)).foregroundColor(color)
        return ViewThatFits(in: .horizontal) {
            if mark.text.isEmpty { Text(day).foregroundStyle(Palette.muted) } else {
                (first + last).lineLimit(1)
                VStack(alignment: .leading, spacing: 0) {
                    DotText(day.components(separatedBy: " · ")).foregroundStyle(Palette.muted)
                    last
                }
            }
        }
        .schrift(.t15).fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    static func mark(_ f: Flight, flights: [Flight], now: Date) -> (text: String, tone: HeadLine.Tone) {
        if f.isCancelled { return (T("state.cancelled"), .bad) }
        if f.isMissed { return (T("state.missed"), .bad) }
        if f.isGrounded { return (T("disruption.deniedBoarding"), .bad) }
        if f.actualArrival == nil, Plan.gone(f, in: flights) != nil { return (T("state.gone"), .bad) }
        if f.arrival <= now {
            guard let arrived = f.actualArrival else { return (T("detail.landed"), .plain) }
            return (T("edit.arrived") + " " + arrived.clock(in: f.destinationAirport?.timeZone), .plain)
        }
        let late = f.departureDelayMinutes
        if abs(late) >= 15 { return (T(late > 0 ? "flights.delayed" : "flights.earlier", abs(late).hoursMinutes), .strong) }
        return Plan.risk(for: f, in: flights) == nil ? ("", .plain) : (T("state.risk"), .bad)
    }

    // MARK: Bahn

    /// Kommend: der Satz vom Start und die Bahn. In der Luft und danach die Strecke, nach der Landung ohne Restzeit. Annulliert: gesperrt.
    @ViewBuilder private var way: some View {
        let day = TravelDay(flight)
        if flight.isCancelled {
            ClosedRunway().padding(.top, 24)
        } else if Plan.isTaken(flight, in: flights) {
            // Im verpassten Flug oder in einem ohne einen sitzt niemand: keine Bahn, kein „unterwegs“.
            if flight.arrival > now {
                let next = day.next(now)
                Text(next.title(from: now, in: next.kind == .arrival ? flight.destinationAirport?.timeZone : flight.originAirport?.timeZone))
                    .schrift(.t17b).foregroundStyle(Palette.ink).padding(.top, 24)
            }
            DepartureRunway(flight: flight, now: now, ends: nil).padding(.top, flight.arrival > now ? 8 : 24)
        }
    }

    /// Der Flug davor fiel aus, und niemand weiß, ob man diesen erreichte: Danach fragt die Seite ab dem Abflug, und die Antwort bleibt änderbar.
    private var asksFlew: Bool {
        !flight.isSample && !flight.isGrounded && flight.departure <= now && (flight.flew != nil || flight.link == .answer || Journey(flights).seat(flight) == .open)
    }

    /// Nur was eingetragen ist.
    private var facts: [(String, String)] {
        [(T("detail.belt"), flight.baggageBelt), (T("detail.arrTerminal"), flight.arrivalTerminal), (T("detail.booking"), flight.bookingCode)]
            .filter { !$0.1.isEmpty }
    }

    private var sourceText: String {
        switch flight.source {
        case .sample: return T("detail.source.sample")
        case .user: return T("detail.source.user")
        case .provider: return T("detail.source.provider", flight.updatedAt.dayAndTime)
        }
    }

    private var shareText: String {
        let tz = flight.originAirport?.timeZone
        return T("detail.shareText", flight.displayNumber, flight.origin, flight.destination,
                 flight.departure.shortDay(in: tz), flight.departure.clock(in: tz))
    }
}

/// Was die Zeile „Ihre Rechte“ sagt und wohin sie führt.
struct RightsEntry {
    let text: String
    /// Zum Fall unter „Rechte“, sonst zur Erklärung.
    var opensCase = true
    /// Vor dem Flug ist nur noch offen, welche Airline ihn durchführt.
    var picksAirline = false
}

/// Zeile „Ihre Rechte“, im Flug und auf dem Start: immer die offene Frage oder die Aussicht. Ohne beides entfällt sie.
struct FlightRightsRow: View {
    @Bindable var flight: Flight
    var tone = Palette.muted
    @Environment(AppNav.self) private var nav
    @Environment(\.jetzt) private var now
    @Query private var flights: [Flight]
    @State private var explains = false

    var body: some View {
        if let entry = Self.entry(flight, flights: flights, now: now) {
            Button {
                if entry.opensCase {
                    nav.rightsFlight = flight.uuid
                    nav.tab = .rights
                } else { explains = true }
            } label: {
                // Fehlt noch, wer fliegt, sagt die Zeile, was zu tun ist und wozu.
                if entry.picksAirline {
                    Row(stacks: true) { NameText(name: T("flights.airline"), parts: [T("flights.airline.why")], tone: tone) } value: {
                        Text(T("action.choose")).schrift(.t17b).foregroundStyle(Palette.accent).fixedSize()
                    }
                    .accessibilityElement(children: .combine)
                } else {
                    Row { NameText(name: T("rights.yours"), parts: [entry.text], tone: tone) } value: { Arrow() }.accessibilityElement(children: .combine)
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("flightRights")
            .sheet(isPresented: $explains) { RightsInfo(flight: flight, flights: flights) }
        }
    }

    /// Gestört: die Frage oder der Betrag, und der Weg zum Fall. Kommend: ab wann es Geld gäbe. Gelandet ohne Ankunft: danach fragen.
    /// Gehört er zu einer Reise, zählt deren Fall; vor dem Flug fragt die Zeile nur bei einer Annullierung oder Nichtbeförderung nach der Buchung.
    static func entry(_ f: Flight, flights: [Flight], now: Date) -> RightsEntry? {
        let c = Claim.of(f, in: flights), r = c.rights, coming = f.isUpcoming(now: now)
        if !coming, !f.isSample, c.awaitsArrival { return RightsEntry(text: T(c.hasLanded(now) ? "rights.addArrival" : "rights.afterLanding")) }
        if c.legs.count == 1, f.isMissed, r.verdict == .none { return RightsEntry(text: T("state.missed")) }
        switch r.verdict {
        case .needsBooking, .needsStay:
            let firm = c.legs.contains { $0.isGrounded || $0.isMissed }
            if firm || !coming { return RightsEntry(text: T(c.stayAt == nil ? "rights.bookingQuestion" : "rights.stayAsk")) }
        case .needsFlew:
            if !coming, let leg = c.flewLeg, c.hasLanded(now) { return RightsEntry(text: T("rights.flewQuestion", leg.displayNumber.unbroken)) }
        case .needsNotice: return RightsEntry(text: T("rights.noticeQuestion"))
        case .unclear: return RightsEntry(text: T("rights.head.unclear"))
        case .advise: return RightsEntry(text: T("rights.head.advise"))
        case .needsReroute where !c.awaitsArrival: return RightsEntry(text: T(Eu261.asksForReroute(c.input) ? "rights.rerouteQuestion" : "rights.reroutedQuestion"))
        case .needsAirline: return RightsEntry(text: T(coming ? "rights.carrierAsk" : "rights.carrierQuestion"), picksAirline: coming)
        case .movedForward: return RightsEntry(text: T("rights.head.early"))
        case .ukRules: return RightsEntry(text: T("rights.ukTag"))
        default: break
        }
        if r.amount > 0, !c.awaitsArrival { return RightsEntry(text: T(RightsView.dependsOnCause(c) ? "detail.rightsDepends" : "detail.rights", r.amount)) }
        guard coming, let text = outlook(f, flights: flights) else { return nil }
        return RightsEntry(text: text, opensCase: false, picksAirline: f.asksCarrier && Eu261.delayRule(f.rightsInput) == .unclear)
    }

    /// Vor dem Flug: das Versprechen. Hängt es daran, wer fliegt, zuerst die Frage; danach auch „gilt nicht“, damit die Antwort änderbar bleibt.
    static func outlook(_ f: Flight, flights: [Flight]) -> String? {
        if f.asksCarrier, Eu261.delayRule(f.rightsInput) == .unclear { return T("rights.carrierAsk") }
        return Eu261.promise(f) != nil || f.asksCarrier ? RightsInfo.outcome(f, flights: flights) : nil
    }
}

/// Eigene Angaben ändern: Verspätung zuerst, dann Sitz und Buchung, der Reisetag und was für den Rechte-Prüfer zählt. Derselbe Aufbau wie
/// „Strecke und Zeiten“. Jede Eingabe gilt sofort; auch wer das Blatt wegwischt, verliert nichts.
struct FlightEditView: View {
    /// Wo das Blatt aufgeht: oben bei der Verspätung, bei der Ankunft (Schalter an) oder bei „Was ist passiert?“.
    enum Start: String { case top, arrival, what }

    @Bindable var flight: Flight
    var start = Start.top
    /// Gelöscht wird erst, wenn das Blatt zu ist.
    let onDelete: () -> Void
    @State private var deleted = false
    @State private var arrival = ArrivalEntry()
    /// „Uhrzeit“ gewählt: Tag und Zeit stehen als eigene Zeile da.
    @State private var picksTime = false
    @State private var clock = ClockChoice()
    @State private var base: Flight.DayBase?
    @State private var draft: FlightDraft?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.jetzt) private var now
    @Query private var flights: [Flight]

    private var zone: TimeZone? { flight.originAirport?.timeZone }
    /// Früher kann man nicht angekommen sein, auch nicht mit einem Ersatz für einen Flug davor.
    private var earliest: Date { Plan.earliestArrival(of: flight, in: flights) }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView { content }
                .scrollDismissesKeyboard(.interactively)
                .task {
                    guard start == .arrival || start == .what else { return }
                    try? await Task.sleep(for: .milliseconds(350))
                    scroll.scrollTo(start, anchor: .center)
                }
        }
        .pinnedHead(head)
        .sheetLook()
        .sheet(item: $draft) { d in
            ManualFlightView(draft: d, step: nil, showsNumber: true) { new in
                var entry = arrival
                entry.replan(flight, with: new, among: flights, now: now)
                guard context.keep(tells: false) else { return false }
                arrival = entry
                base = flight.dayBase(now: now)
                clock.set(flight.departure, plan: flight.scheduledDeparture, in: zone)
                return true
            }
        }
        .onAppear(perform: load)
        .onDisappear(perform: close)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            HeadInScroll(head: head)
            newDeparture.padding(.top, 16)
            mine
            travelDay
            afterwards
            remove
        }
        .rand().padding(.bottom, 24).underHead()
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var head: SheetHead {
        SheetHead(title: flight.displayNumber,
                  sub: flight.origin + " → " + flight.destination + " · " + flight.scheduledDeparture.shortDay(in: zone), button: T("action.done")) {
            arrival.isTouched = true
            arrival.keep(in: flight, now: now, earliest: earliest)
            dismiss()
        }
    }

    // MARK: Abschnitte

    /// Verspätet sich der Abflug, steht das zuerst: ein Tipp auf „+30 min“ genügt, ein zweiter nimmt es zurück. Die geplanten Zeiten bleiben.
    private var newDeparture: some View {
        VStack(alignment: .leading, spacing: 0) {
            Row(T("edit.planned"), muted: true, stacks: true) { RowText(text: flight.scheduledDeparture.clock(in: zone), color: Palette.muted) }
                .accessibilityElement(children: .combine)
            Line()
            SectionTitle(text: T("edit.delay"))
            DelayChoice(chosen: showsTime ? nil : Self.preset(flight), picksTime: showsTime) { minutes in
                picksTime = false
                let new = minutes.map { flight.scheduledDeparture.addingTimeInterval(TimeInterval($0 * 60)) }
                clock.set(new ?? flight.scheduledDeparture, plan: flight.scheduledDeparture, in: zone)
                setDeparture(new)
            } onTime: { picksTime = true }
            if showsTime {
                Row(T("edit.newTime"), stacks: true, line: false) {
                    MomentField(label: T("edit.newTime"), date: Binding(get: { flight.departure }, set: { new in
                        setDeparture(clock.pick(new, was: flight.departure, plan: flight.scheduledDeparture, in: zone))
                    }), zone: zone)
                }
                .padding(.top, 4)
            }
            if flight.departureDelayMinutes == 0 { Note(text: T("edit.noLive")) } else { shift.padding(.top, 12) }
            // Zurücknehmen ist ein eigener Schritt: Wer „Uhrzeit“ noch einmal antippt, will sie ändern.
            if showsTime {
                Button(T("edit.asPlanned")) {
                    picksTime = false
                    clock = ClockChoice()
                    setDeparture(nil)
                }
                .buttonStyle(LinkStyle(schrift: .t15b)).accessibilityIdentifier("delay.none")
            }
        }
    }

    /// Über Mitternacht: 23:50 geplant und 00:20 gewählt ist der nächste Tag, nicht über 23 Stunden früher. Dreht man von dort wieder auf 23:55,
    /// ist es wieder der geplante Tag. `byApp`: Den nächsten Tag hat die App gesetzt, dann führt auch 23:40 zurück. Aber nie mehr als eine Stunde vor
    /// den Plan: Von einem Flug, der auf morgen früh rückte, führt eine spätere Uhrzeit nicht auf heute zu einer Vorverlegung.
    static func nearPlan(_ new: Date, was: Date, plan: Date, in zone: TimeZone?, byApp: Bool = false) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone ?? .current
        func moved(_ days: Int) -> Date { cal.date(byAdding: .day, value: days, to: new) ?? new }
        if new.timeIntervalSince(plan) < -12 * 3600 { return moved(1) }
        let isRolled = cal.isDate(new, inSameDayAs: was) && !cal.isDate(was, inSameDayAs: plan) && was.timeIntervalSince(plan) < 12 * 3600
        return isRolled && moved(-1).timeIntervalSince(plan) >= (byApp ? -3600 : 0) ? moved(-1) : new
    }

    /// Eine der festen Verspätungen, falls genau sie eingetragen ist.
    static func preset(_ f: Flight) -> Int? { f.estimatedDeparture == nil ? nil : DelayChoice.presets.first { $0 == f.departureDelayMinutes } }

    private var showsTime: Bool { picksTime || flight.estimatedDeparture != nil && Self.preset(flight) == nil }

    /// „1 h später. Ankunft geschätzt 09:15. …“: nur was sich wirklich verschiebt.
    private var shift: some View {
        let texts = Self.shift(flight, base: base, now: now)
        let strong: Text = Text(texts.first ?? "").font(Schrift.t15b.font(at: typeSize))
        let rest: Text = Text(texts.dropFirst().map { " " + $0 }.joined())
        return (strong + rest).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Losfahren und Boarding nur, solange die neue Zeit noch kommt: Eine vergangene ist kein Rat.
    static func shift(_ f: Flight, base: Flight.DayBase?, now: Date) -> [String] {
        let late = f.departureDelayMinutes, zone = f.originAirport?.timeZone
        guard late != 0 else { return [] }
        var out = [T(late > 0 ? "edit.later" : "edit.sooner", abs(late).hoursMinutes)]
        if f.actualArrival == nil { out.append(T("edit.moves.arrival", f.arrival.clock(in: f.destinationAirport?.timeZone))) }
        if let at = f.boardingAt, at > now, base?.movesBoarding != false { out.append(T("edit.moves.boarding", at.clock(in: zone))) }
        if let at = f.leaveAt, at > now, base?.movesLeave != false { out.append(T("edit.moves.leave", at.clock(in: zone))) }
        return out
    }

    private var mine: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(text: T("edit.mine"))
            Button { draft = FlightDraft(flight: flight) } label: { OpenRow(text: T("edit.route")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("editRoute")
            FieldRow(label: T("detail.seat"), text: $flight.seat, id: "editSeat")
            FieldRow(label: T("detail.gate"), text: $flight.gate, id: "editGate")
            FieldRow(label: T("detail.terminal"), text: $flight.terminal, id: "editTerminal")
            FieldRow(label: T("detail.booking"), text: $flight.bookingCode, id: "editBooking")
            FieldRow(label: T("edit.notes"), text: $flight.notes, axis: .vertical, capitals: false, id: "editNotes")
            Line()
        }
    }

    private var travelDay: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(text: T("edit.day"))
            stop(T("edit.leave"), $flight.leaveAt, before: 150)
            stop(T("edit.boarding"), $flight.boardingAt, before: 40)
            Line()
            Note(text: T("edit.dayFooter"))
            if let lost = Self.offRunway(flight) {
                Text(T("edit.notOnRunway", lost)).schrift(.t13).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
        }
    }

    private var afterwards: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(text: T("edit.after"))
            MenuRow(text: T("edit.what"), selection: $flight.disruptionRaw,
                    options: Eu261.Disruption.allCases.map { .init($0.rawValue, T($0 == .deniedBoarding ? "rights.check.denied" : $0.titleKey), short: T($0.titleKey)) }).id(Start.what)
            SwitchRow(text: T("edit.arrived"), isOn: Binding(get: { arrival.isKnown }, set: { arrival.setKnown($0, for: flight) })) {
                if arrival.isKnown {
                    MomentField(label: T("edit.arrived"), date: Binding(get: { arrival.at }, set: { arrival.at = $0; arrival.isTouched = true }),
                                zone: flight.destinationAirport?.timeZone, earliest: earliest.addingTimeInterval(60))
                }
            }
            .id(Start.arrival)
            if arrival.wasDropped {
                Text(T("edit.arrivalDropped")).schrift(.t15b).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.bottom, 12)
            }
            if arrival.isKnown, let key = ArrivalEntry.problem(arrival.at, earliest: earliest, now: now) {
                Text(T(key)).schrift(.t13).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.bottom, 12)
            }
            if [.cancellation, .deniedBoarding].contains(flight.disruption) {
                MenuRow(text: T("rights.reroutedQuestion"), selection: $flight.rerouted,
                        options: [.init(nil, T("answer.open")), .init(false, T("answer.no")), .init(true, T("answer.yes"))])
            }
            if flight.disruption == .cancellation { NoticeRow(flight: flight) }
            MenuRow(text: T("edit.cause"), selection: $flight.causeRaw, options: Eu261.Cause.allCases.map { .init($0.rawValue, T($0.titleKey), short: T($0.shortKey)) })
            Line()
            Note(text: T("edit.rightsFooter"))
        }
    }

    private var remove: some View {
        VStack(spacing: 0) {
            // Ohne Rückfrage: „Rückgängig“ steht danach über der Leiste.
            Button(role: .destructive) {
                deleted = true
                onDelete()
                dismiss()
            } label: {
                Row { Text(T("edit.delete")).schrift(.t17b).foregroundStyle(Palette.danger) } value: { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("deleteFlight")
            Line()
        }
        .padding(.top, 24)
    }

    // MARK: Zeilen

    /// Losfahren oder Boarding: Schalter an, dann die Zeit am Flughafen davor.
    private func stop(_ label: String, _ date: Binding<Date?>, before minutes: Double) -> some View {
        let own = Binding<Date?>(get: { date.wrappedValue }, set: { new in
            date.wrappedValue = new
            // Ab hier gilt die eigene Zeit als Ausgangspunkt für den nächsten neuen Abflug.
            base = flight.dayBase(now: now)
        })
        let isOn = Binding(get: { own.wrappedValue != nil }, set: { own.wrappedValue = $0 ? flight.departure.addingTimeInterval(-minutes * 60) : nil })
        return SwitchRow(text: label, isOn: isOn) {
            if let at = own.wrappedValue {
                MomentField(label: label, date: Binding(get: { own.wrappedValue ?? at }, set: { own.wrappedValue = $0 }), zone: zone,
                            showsDay: at.daysAhead(of: flight.departure, in: zone) != 0)
            }
        }
    }

    // MARK: Regeln

    /// Losfahren oder Boarding, das zu diesem Abflug nicht passt und darum nicht auf der Startbahn steht.
    static func offRunway(_ f: Flight) -> String? {
        let shown = TravelDay(f).stops.map(\.kind)
        if f.boardingAt != nil, !shown.contains(.boarding) { return T("edit.boarding") }
        if f.leaveAt != nil, !shown.contains(.leave) { return T("edit.leave") }
        return nil
    }

    private func load() {
        guard base == nil else { return }
        base = flight.dayBase(now: now)
        opened = flight.estimatedDeparture
        clock.set(flight.departure, plan: flight.scheduledDeparture, in: zone)
        arrival.isKnown = start == .arrival || flight.actualArrival != nil
        arrival.at = flight.arrival
    }

    /// Neuer Abflug beim Öffnen, für die Rückmeldung beim Schließen.
    @State private var opened: Date?

    private func setDeparture(_ date: Date?) {
        flight.setNewDeparture(date, from: base)
        // Eine Ankunft, die noch niemand genannt hat, rückt im Feld mit; eine eingetragene bleibt, wie sie gespeichert ist.
        if !arrival.isTouched { arrival.at = flight.arrival }
    }

    /// Beim Schließen, egal ob mit „Fertig“ oder mit einem Wisch.
    private func close() {
        guard !deleted else { return }
        // „Uhrzeit“ gewählt, aber keine andere Zeit: Das ist kein neuer Abflug.
        if flight.estimatedDeparture == flight.scheduledDeparture { flight.setNewDeparture(nil, from: base) }
        arrival.keep(in: flight, now: now, earliest: earliest)
        Plan.relink(after: flight, in: flights)
        guard context.keep() else { return }
        if flight.estimatedDeparture != opened { Haptics.tap() }
    }

}

/// Die Uhrzeit im Blatt „Ändern“ und wer den Tag dazu gewählt hat: Nur einen Tag, den die App selbst gesetzt hat, nimmt sie auch zurück.
struct ClockChoice {
    private(set) var dayByApp = false

    /// Was schon eingetragen ist, beim Öffnen und nach einer festen Verspätung: Ein neuer Abflug am nächsten Tag, aber keine zwölf Stunden nach dem
    /// geplanten, ist über Mitternacht gerückt, nicht auf einen anderen Tag gelegt.
    mutating func set(_ departure: Date, plan: Date, in zone: TimeZone?) {
        let late = departure.timeIntervalSince(plan)
        dayByApp = late > 0 && late < 12 * 3600 && !Self.sameDay(departure, plan, zone)
    }

    /// Tag oder Uhrzeit gedreht: was der neue Abflug wird.
    mutating func pick(_ new: Date, was: Date, plan: Date, in zone: TimeZone?) -> Date {
        let at = FlightEditView.nearPlan(new, was: was, plan: plan, in: zone, byApp: dayByApp)
        if at != new { dayByApp = at > new } else if !Self.sameDay(new, was, zone) { dayByApp = false }
        return at
    }

    private static func sameDay(_ a: Date, _ b: Date, _ zone: TimeZone?) -> Bool {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone ?? .current
        return cal.isDate(a, inSameDayAs: b)
    }
}

/// Die Ankunft im Blatt „Ändern“, bis sie gespeichert ist.
struct ArrivalEntry {
    var at = Date()
    /// Schalter „Angekommen“.
    var isKnown = false
    /// Der Nutzer hat hier etwas geändert. Ein bloßer Vorschlag wird nur mit „Fertig“ gespeichert.
    var isTouched = false
    /// Eine eingetragene Ankunft passte nach einer Berichtigung nicht mehr zum Plan und muss neu eingetragen werden.
    private(set) var wasDropped = false

    /// Einschalten schlägt nur vor: Der Wert zählt erst, wenn die Zeit geändert wird oder mit „Fertig“. Ausschalten gilt sofort.
    mutating func setKnown(_ on: Bool, for flight: Flight) {
        isKnown = on
        isTouched = false
        wasDropped = false
        if on { at = flight.arrival } else { flight.setArrival(nil) }
    }

    /// Übernimmt, was im Feld steht, wenn es stimmen kann.
    func keep(in flight: Flight, now: Date, earliest: Date? = nil) {
        guard isTouched else { return }
        let from = earliest ?? flight.earliestArrival
        flight.setArrival(isKnown && Self.problem(at, earliest: from, now: now) == nil ? at : nil, earliest: from)
    }

    /// „Strecke und Zeiten“ geändert: zuerst sichern, was hier schon steht, damit es denselben Weg geht wie eine gespeicherte Ankunft. Danach
    /// zeigt das Feld, was der Flug jetzt sagt.
    mutating func replan(_ flight: Flight, with draft: FlightDraft, among flights: [Flight] = [], now: Date) {
        keep(in: flight, now: now, earliest: Plan.earliestArrival(of: flight, in: flights))
        let had = flight.actualArrival != nil
        draft.apply(to: flight, among: flights)
        if had {
            isKnown = flight.actualArrival != nil
            wasDropped = !isKnown
        }
        isTouched = false
        at = flight.arrival
    }

    /// Warum eine Ankunft nicht übernommen wird: vor dem Abflug, oder sie ist noch gar nicht vorbei.
    static func problem(_ at: Date, earliest: Date, now: Date) -> String? {
        at <= earliest ? "edit.arrivalTooEarly" : at > now.addingTimeInterval(60) ? "edit.arrivalFuture" : nil
    }
}

/// Verspätung in vier Feldern: drei feste Zeiten, die ein zweiter Tipp zurücknimmt, und „Uhrzeit“. Bei größter Schrift untereinander.
struct DelayChoice: View {
    static let presets = [15, 30, 60]
    let chosen: Int?
    let picksTime: Bool
    let onPreset: (Int?) -> Void
    let onTime: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        layout {
            ForEach(Self.presets, id: \.self) { minutes in
                field("+" + minutes.hoursMinutes, on: chosen == minutes, id: "delay.\(minutes)") { onPreset(chosen == minutes ? nil : minutes) }
            }
            field(T("edit.delay.clock"), on: picksTime, id: "delay.time", action: onTime)
        }
    }

    private func field(_ text: String, on: Bool, id: String, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return Button {
            Haptics.tick()
            action()
        } label: {
            Text(text).schrift(typeSize.isAccessibilitySize ? .t17b : .t15b).foregroundStyle(Palette.accent).lineLimit(1).fixedSize()
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(on ? Palette.tint : Color.clear, in: shape)
                .overlay(shape.strokeBorder(on ? Palette.accent : Palette.hair, lineWidth: on ? 1.5 : 1))
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier(id)
    }
}

extension Eu261.Cause {
    /// Kurz für die Zeile; im Menü steht, was dazugehört.
    var shortKey: String {
        switch self {
        case .unknown: return "cause.unknown"
        case .airline: return "cause.short.airline"
        case .extraordinary: return "cause.short.extraordinary"
        }
    }
}

/// Datum und Uhrzeit als grüner Text wie alle Werte zum Wählen. Antippen öffnet die Auswahl von iOS, die unsichtbar darüberliegt.
struct MomentField: View {
    let label: String
    @Binding var date: Date
    let zone: TimeZone?
    var earliest = Date.distantPast
    /// Losfahren und Boarding nennen den Tag nur, wenn er ein anderer ist als der des Abflugs.
    var showsDay = true

    var body: some View {
        HStack(spacing: 8) {
            if showsDay { MomentPart(text: date.dayMonth(in: zone), label: label, date: $date, zone: zone, earliest: earliest, what: .date) }
            MomentPart(text: date.clock(in: zone), label: label, date: $date, zone: zone, earliest: earliest, what: .hourAndMinute)
        }
    }
}

/// Ein Teil davon: Tag oder Uhrzeit. Auch der Reisetag in „Strecke und Zeiten“ nutzt ihn.
struct MomentPart: View {
    let text: String
    let label: String
    @Binding var date: Date
    var zone: TimeZone?
    var earliest = Date.distantPast
    let what: DatePickerComponents
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Text(text).schrift(.t17).foregroundStyle(Palette.accent)
            .lineLimit(1).fixedSize()
            // 44 hoch zum Antippen, ohne die Zeile zu dehnen.
            .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
            .accessibilityHidden(true)
            .overlay {
                DatePicker(label, selection: $date, in: earliest..., displayedComponents: what)
                    .labelsHidden().datePickerStyle(.compact)
                    .environment(\.timeZone, zone ?? .current)
                    .scaleEffect(x: 1, y: 1.3)
                    // Knapp über null: unsichtbar, aber antippbar und für VoiceOver da.
                    .opacity(0.015)
            }
            .clipped()
            // Bei größter Schrift steht sie unter der Bezeichnung und braucht ihre volle Höhe.
            .padding(.vertical, typeSize.isAccessibilitySize ? 0 : -11)
    }
}
