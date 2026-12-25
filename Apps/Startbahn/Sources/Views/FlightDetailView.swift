import SwiftUI
import SwiftData
import PhotoCore

/// Ein Flug: Titel, Datum, Bordkarte, derselbe Satz und dieselbe Bahn wie auf dem Start, danach die Rechte.
struct FlightDetailView: View {
    @Bindable var flight: Flight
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
            Plan.forget(flight, in: flights)
            context.delete(flight)
            try? context.save()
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
            if !facts.isEmpty || FlightRightsRow.entry(flight, flights: flights, now: now) != nil {
                VStack(spacing: 0) {
                    ForEach(facts, id: \.0) { fact in
                        Row(fact.0, muted: true, stacks: true) { RowText(text: fact.1) }.accessibilityElement(children: .combine)
                    }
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

    /// Tag, dann was daran nicht stimmt.
    private var state: some View {
        let day = [flight.scheduledDeparture.shortDay(in: flight.originAirport?.timeZone), flight.sampleMark].filter { !$0.isEmpty }.joined(separator: " · ")
        let mark = Self.mark(flight, flights: flights, now: now)
        let first: Text = Text(mark.text.isEmpty ? day : day + " · ").foregroundColor(Palette.muted)
        let color: Color = mark.tone == .bad ? Palette.danger : mark.tone == .strong ? Palette.ink : Palette.muted
        let last: Text = Text(mark.text).font((mark.tone == .plain ? Schrift.t15 : Schrift.t15b).font(at: typeSize)).foregroundColor(color)
        return (first + last).schrift(.t15).fixedSize(horizontal: false, vertical: true)
    }

    static func mark(_ f: Flight, flights: [Flight], now: Date) -> (text: String, tone: HeadLine.Tone) {
        if f.isCancelled { return (T("state.cancelled"), .bad) }
        if f.isMissed { return (T("state.missed"), .bad) }
        if f.actualArrival == nil, Plan.lost(f, in: flights) != nil { return (T("state.gone"), .bad) }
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
        } else if !flight.isMissed, flight.actualArrival != nil || Plan.lost(flight, in: flights) == nil {
            // Im verpassten Flug sitzt niemand: keine Bahn, kein „unterwegs“.
            if flight.arrival > now {
                let next = day.next(now)
                Text(next.title(from: now, in: next.kind == .arrival ? flight.destinationAirport?.timeZone : flight.originAirport?.timeZone))
                    .schrift(.t17b).foregroundStyle(Palette.ink).padding(.top, 24)
            }
            DepartureRunway(flight: flight, now: now, ends: nil).padding(.top, flight.arrival > now ? 8 : 24)
        }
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

/// Zeile „Ihre Rechte“, im Flug und auf dem Start: immer die offene Frage oder die Aussicht. Ohne beides entfällt sie.
struct FlightRightsRow: View {
    @Bindable var flight: Flight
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
                Row { NameText(name: T("rights.yours"), parts: [entry.text]) } value: { Arrow() }.accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("flightRights")
            .sheet(isPresented: $explains) { RightsInfo(flight: flight, flights: flights) }
        }
    }

    /// Gestört: die Frage oder der Betrag, und der Weg zum Fall. Kommend: ab wann es Geld gäbe. Gelandet ohne Ankunft: danach fragen.
    /// Gehört er zu einer Reise, zählt deren Fall; vor dem Flug fragt die Zeile nur bei einer Annullierung oder Nichtbeförderung nach der Buchung.
    static func entry(_ f: Flight, flights: [Flight], now: Date) -> (text: String, opensCase: Bool)? {
        let c = Claim.of(f, in: flights), r = c.rights, coming = f.isUpcoming(now: now)
        if !coming, !f.isSample, c.awaitsArrival { return (T(c.hasLanded(now) ? "rights.addArrival" : "rights.afterLanding"), true) }
        if c.booking == .alone, f.isMissed { return (T("state.missed"), true) }
        switch r.verdict {
        case .needsBooking, .needsStay:
            let firm = c.legs.contains { $0.isCancelled || $0.isMissed || $0.disruption == .deniedBoarding }
            if firm || !coming { return (T(c.stayAt == nil ? "rights.bookingQuestion" : "rights.stayAsk"), true) }
        case .needsNotice: return (T("rights.noticeQuestion"), true)
        case .unclear: return (T("rights.head.unclear"), true)
        case .needsReroute where !c.awaitsArrival: return (T(Eu261.asksForReroute(c.input) ? "rights.rerouteQuestion" : "rights.reroutedQuestion"), true)
        case .needsAirline: return (T(coming ? "rights.carrierAsk" : "rights.carrierQuestion"), true)
        case .movedForward: return (T("rights.head.early"), true)
        case .ukRules: return (T("rights.ukTag"), true)
        default: break
        }
        if r.amount > 0, !c.awaitsArrival { return (T(RightsView.dependsOnCause(c) ? "detail.rightsDepends" : "detail.rights", r.amount), true) }
        guard coming, let text = outlook(f, flights: flights) else { return nil }
        return (text, false)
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
    /// Wo das Blatt aufgeht. `delay`: Schalter „Neuer Abflug“ schon an. `arrival`: bei der Ankunft, Schalter an.
    enum Start: String { case top, delay, arrival, what }

    @Bindable var flight: Flight
    var start = Start.top
    /// Gelöscht wird erst, wenn das Blatt zu ist.
    let onDelete: () -> Void
    @State private var confirmDelete = false
    @State private var deleted = false
    @State private var arrived = Date()
    @State private var knowsArrival = false
    /// Der Nutzer hat an der Ankunft etwas geändert.
    @State private var touched = false
    @State private var base: Flight.DayBase?
    @State private var draft: FlightDraft?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.jetzt) private var now
    @Query private var flights: [Flight]

    private var zone: TimeZone? { flight.originAirport?.timeZone }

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
                let had = flight.actualArrival != nil
                new.apply(to: flight)
                // Passte die Ankunft nicht mehr zum Plan, ist sie wieder offen und wird nicht aus dem Feld zurückgeschrieben.
                if had, flight.actualArrival == nil {
                    knowsArrival = false
                    touched = false
                }
                base = flight.dayBase(now: .now)
                moved()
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
            touched = true
            keepArrival()
            dismiss()
        }
    }

    // MARK: Abschnitte

    /// Verspätet sich der Abflug, steht das zuerst: Schalter an, neue Zeit wählen. Die geplanten Zeiten bleiben, wie sie sind.
    private var newDeparture: some View {
        VStack(alignment: .leading, spacing: 0) {
            Row(T("edit.planned"), muted: true, stacks: true) { RowText(text: flight.scheduledDeparture.clock(in: zone)) }
                .accessibilityElement(children: .combine)
            SwitchRow(T("edit.newDeparture"), isOn: Binding(get: { flight.estimatedDeparture != nil }, set: { setDeparture($0 ? flight.scheduledDeparture : nil) }))
                .accessibilityIdentifier("newDeparture")
            if flight.estimatedDeparture != nil {
                Row(T("edit.newTime"), muted: true, stacks: true) {
                    MomentField(label: T("edit.newTime"), date: Binding(get: { flight.departure }, set: { setDeparture($0) }), zone: zone)
                }
            }
            Line()
            if flight.departureDelayMinutes == 0 { Note(text: T("edit.noLive")) } else { shift.padding(.top, 12) }
        }
    }

    /// „1 h später. Ankunft geschätzt 09:15. …“: nur was sich wirklich verschiebt.
    private var shift: some View {
        let texts = Self.shift(flight, base: base)
        let strong: Text = Text(texts.first ?? "").font(Schrift.t15b.font(at: typeSize))
        let rest: Text = Text(texts.dropFirst().map { " " + $0 }.joined())
        return (strong + rest).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    static func shift(_ f: Flight, base: Flight.DayBase?) -> [String] {
        let late = f.departureDelayMinutes, zone = f.originAirport?.timeZone
        guard late != 0 else { return [] }
        var out = [T(late > 0 ? "edit.later" : "edit.sooner", abs(late).hoursMinutes)]
        if f.actualArrival == nil { out.append(T("edit.moves.arrival", f.arrival.clock(in: f.destinationAirport?.timeZone))) }
        if let at = f.boardingAt, base?.movesBoarding != false { out.append(T("edit.moves.boarding", at.clock(in: zone))) }
        if let at = f.leaveAt, base?.movesLeave != false { out.append(T("edit.moves.leave", at.clock(in: zone))) }
        return out
    }

    private var mine: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(text: T("edit.mine"))
            Button { draft = FlightDraft(flight: flight) } label: { OpenRow(text: T("edit.route"), muted: true) }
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
            MenuRow(text: T("edit.what"), muted: true, selection: $flight.disruptionRaw,
                    options: Eu261.Disruption.allCases.map { .init($0.rawValue, T($0.titleKey)) }).id(Start.what)
            SwitchRow(text: T("edit.arrived"), isOn: Binding(get: { knowsArrival }, set: { setKnowsArrival($0) })) {
                if knowsArrival {
                    MomentField(label: T("edit.arrived"), date: Binding(get: { arrived }, set: { arrived = $0; touched = true }),
                                zone: flight.destinationAirport?.timeZone, earliest: flight.earliestArrival.addingTimeInterval(60))
                }
            }
            .id(Start.arrival)
            if knowsArrival, let key = Self.arrivalProblem(arrived, earliest: flight.earliestArrival, now: now) {
                Text(T(key)).schrift(.t13).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.bottom, 12)
            }
            if flight.disruption == .cancellation {
                MenuRow(text: T("rights.reroutedQuestion"), muted: true, selection: $flight.rerouted,
                        options: [.init(nil, T("answer.open")), .init(false, T("answer.no")), .init(true, T("answer.yes"))])
                NoticeRow(flight: flight, muted: true)
            }
            MenuRow(text: T("edit.cause"), muted: true, selection: $flight.causeRaw, options: Eu261.Cause.allCases.map { .init($0.rawValue, T($0.titleKey), short: T($0.shortKey)) })
            Line()
            Note(text: T("edit.rightsFooter"))
        }
    }

    private var remove: some View {
        VStack(spacing: 0) {
            Button(role: .destructive) { confirmDelete = true } label: {
                Row { Text(T("edit.delete")).schrift(.t17b).foregroundStyle(Palette.danger) } value: { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("deleteFlight")
            Line()
        }
        .padding(.top, 24)
        .confirmationDialog(T("delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("action.delete"), role: .destructive) {
                deleted = true
                onDelete()
                dismiss()
            }
        }
    }

    // MARK: Zeilen

    /// Losfahren oder Boarding: Schalter an, dann die Zeit am Flughafen davor.
    private func stop(_ label: String, _ date: Binding<Date?>, before minutes: Double) -> some View {
        let own = Binding<Date?>(get: { date.wrappedValue }, set: { new in
            date.wrappedValue = new
            // Ab hier gilt die eigene Zeit als Ausgangspunkt für den nächsten neuen Abflug.
            base = flight.dayBase(now: .now)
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
        base = flight.dayBase(now: .now)
        opened = flight.estimatedDeparture
        knowsArrival = start == .arrival || flight.actualArrival != nil
        arrived = flight.arrival
        if start == .delay, flight.estimatedDeparture == nil { setDeparture(flight.scheduledDeparture) }
    }

    /// Neuer Abflug beim Öffnen, für die Rückmeldung beim Schließen.
    @State private var opened: Date?

    private func setDeparture(_ date: Date?) {
        flight.setNewDeparture(date, from: base)
        moved()
    }

    /// Der Abflug hat sich geändert: Eine Ankunft, die noch niemand genannt hat, rückt im Feld mit; eine eingetragene bleibt, wie sie gespeichert ist.
    private func moved() {
        if let saved = flight.actualArrival { if !touched { arrived = saved } } else if !touched { arrived = flight.arrival }
    }

    /// Einschalten schlägt nur vor: Der Wert zählt erst, wenn die Zeit geändert wird oder mit „Fertig“. Ausschalten gilt sofort.
    private func setKnowsArrival(_ on: Bool) {
        knowsArrival = on
        touched = false
        if on { arrived = flight.arrival } else { flight.setArrival(nil) }
    }

    /// Beim Schließen, egal ob mit „Fertig“ oder mit einem Wisch.
    private func close() {
        guard !deleted else { return }
        // Schalter an, aber keine andere Zeit gewählt: Das ist kein neuer Abflug.
        if flight.estimatedDeparture == flight.scheduledDeparture { flight.setNewDeparture(nil, from: base) }
        keepArrival()
        Plan.relink(after: flight, in: flights)
        if flight.estimatedDeparture != opened { Haptics.tap() }
    }

    private func keepArrival() {
        let fits = Self.arrivalProblem(arrived, earliest: flight.earliestArrival, now: now) == nil
        if touched { flight.setArrival(knowsArrival && fits ? arrived : nil) }
    }

    /// Warum eine Ankunft nicht übernommen wird: vor dem Abflug, oder sie ist noch gar nicht vorbei.
    static func arrivalProblem(_ arrived: Date, earliest: Date, now: Date) -> String? {
        arrived <= earliest ? "edit.arrivalTooEarly" : arrived > now.addingTimeInterval(60) ? "edit.arrivalFuture" : nil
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
    var color = Palette.accent
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Text(text).schrift(.t17).foregroundStyle(color)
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
