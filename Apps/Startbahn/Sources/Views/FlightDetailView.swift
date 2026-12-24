import SwiftUI
import SwiftData
import PhotoCore

/// Ein Flug: Titel, Datum, Bordkarte, derselbe Satz und dieselbe Bahn wie auf dem Start, danach die Rechte.
struct FlightDetailView: View {
    @Bindable var flight: Flight
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    /// Im Bearbeiten-Blatt gelöscht: erst das Blatt schließen, dann den Flug entfernen.
    @State private var gone = false
    @State private var explains = false
    @Environment(\.jetzt) private var clock
    @Environment(\.dynamicTypeSize) private var typeSize

    private var now: Date { ShotTime.now(clock, before: flight.departure) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("detail.route", flight.originAirport?.city ?? flight.origin, flight.destinationAirport?.city ?? flight.destination),
                          size: 32, tight: true)
                FlexRow {
                    Text(flight.scheduledDeparture.day(.dateTime.weekday(.wide).day().month(.wide), in: flight.originAirport?.timeZone))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                    FlexGap()
                    if flight.isSample { SampleTag() }
                }
                WidePass(flight: flight).padding(.top, 16)
                if flight.isCancelled {
                    Text(T("status.cancelled")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.signal).padding(.top, 16)
                } else {
                    way.padding(.top, typeSize.isAccessibilitySize ? 12 : 28)
                }
                if !facts.isEmpty {
                    VStack(spacing: 0) { ForEach(facts, id: \.0) { fact($0.0, $0.1) } }.padding(.top, 20)
                }
                rightsRow.padding(.top, facts.isEmpty ? 28 : 0)
                Text(sourceText).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                // Bei sehr großer Schrift hat das Zeichen oben zu wenig Platz: Teilen als Textknopf am Ende.
                if typeSize.isAccessibilitySize {
                    ShareLink(item: shareText) {
                        Text(T("detail.share")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.accent)
                            .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 18).padding(.bottom, 24)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !typeSize.isAccessibilitySize {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: shareText) { Image(systemName: "square.and.arrow.up") }
                        .accessibilityLabel(T("detail.share")).accessibilityIdentifier("shareFlight")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(T("detail.edit")) { editing = true }.accessibilityIdentifier("editFlight")
            }
        }
        .sheet(isPresented: $editing, onDismiss: {
            guard gone else { return }
            context.delete(flight)
            try? context.save()
            dismiss()
        }) { FlightEditView(flight: flight) { gone = true } }
        .sheet(isPresented: $explains) { RightsInfo(flight: flight) }
    }

    /// Kommend: der Satz vom Start und die Bahn. In der Luft und danach die Strecke, nach der Landung ohne Restzeit.
    @ViewBuilder private var way: some View {
        let day = TravelDay(flight)
        let landed = flight.arrival <= now
        VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 2 : 8) {
            if !landed {
                let next = day.next(now)
                Text(next.title(from: now, in: next.kind == .arrival ? flight.destinationAirport?.timeZone : flight.originAirport?.timeZone))
                    .font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
            }
            DepartureRunway(day: day, now: now, zone: flight.originAirport?.timeZone, ends: nil)
            // Bei sehr großer Schrift hat die Bahn keine Beschriftung: Ihre Halte stehen darunter als Zeilen.
            if typeSize.isAccessibilitySize, !day.inAir(now), !day.stops.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(day.stops, id: \.kind) { s in
                        Text(DepartureRunway.word(s.kind) + " " + s.at.clock(in: flight.originAirport?.timeZone))
                    }
                }
                .font(Typo.text(17)).foregroundStyle(Palette.ink)
                .accessibilityHidden(true)
            }
        }
    }

    /// Nur was eingetragen ist.
    private var facts: [(String, String)] {
        [(T("detail.belt"), flight.baggageBelt), (T("detail.arrTerminal"), flight.arrivalTerminal), (T("detail.booking"), flight.bookingCode)]
            .filter { !$0.1.isEmpty }
    }

    /// Kommend: ab wann es Geld gäbe. Gestört: der Betrag und der Weg zum Fall. Gelandet ohne Ankunft: danach fragen. Sonst nichts.
    @ViewBuilder private var rightsRow: some View {
        let r = flight.rights
        if r.amount > 0 || r.verdict.isOpenQuestion || r.verdict == .movedForward {
            rightsLink(r.amount > 0 ? T("detail.rights", r.amount) : T(r.verdict == .movedForward ? "rights.head.early" : "flights.claim")) {
                nav.rightsFlight = flight.uuid
                nav.tab = .rights
            }
        } else if flight.isUpcoming(now: now), let text = Self.outlook(flight) {
            rightsLink(text) { explains = true }
        } else if r.verdict == .needsArrival, !flight.isUpcoming(now: now), !flight.isSample {
            rightsLink(T("rights.addArrival")) {
                nav.rightsFlight = flight.uuid
                nav.tab = .rights
            }
        }
    }

    /// Vor dem Flug: das Versprechen. Hängt es daran, wer fliegt, zuerst die Frage; danach auch „gilt nicht“, damit die Antwort änderbar bleibt.
    static func outlook(_ f: Flight) -> String? {
        if f.asksCarrier, Eu261.delayRule(f.rightsInput) == .unclear { return T("rights.carrierAsk") }
        guard let promise = Eu261.promise(f) else { return f.asksCarrier ? RightsInfo.outcome(f) : nil }
        return T("rights.promise", promise.hours, Double(promise.amount).money())
    }

    private func rightsLink(_ text: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("rights.yours")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                    Text(text).font(Typo.text(15)).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.muted)
            }
            .padding(.vertical, 8).frame(minHeight: 64).contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.hair).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("flightRights")
    }

    private func fact(_ label: String, _ value: String) -> some View {
        TableRow {
            Text(label).font(Typo.text(17)).foregroundStyle(Palette.muted)
            FlexGap()
            Text(value).font(Typo.text(17).monospacedDigit()).foregroundStyle(Palette.ink).multilineTextAlignment(.trailing)
        }
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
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

/// Eigene Angaben ändern: Verspätung zuerst, dann Sitz und Buchung, der Reisetag und was für den Rechte-Prüfer zählt. Derselbe Aufbau wie
/// „Strecke und Zeiten“. Jede Eingabe gilt sofort; auch wer das Blatt wegwischt, verliert nichts.
struct FlightEditView: View {
    /// Wo das Blatt aufgeht.
    enum Start { case top, arrival, what }

    @Bindable var flight: Flight
    /// Vom Rechte-Fall aus: gleich zur Ankunft, Schalter schon an, oder zu „Was ist passiert?“.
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

    private var zone: TimeZone? { flight.originAirport?.timeZone }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView { content }
                    .scrollDismissesKeyboard(.interactively)
                    .background(Palette.paper)
                    .task {
                        guard start != .top else { return }
                        try? await Task.sleep(for: .milliseconds(350))
                        scroll.scrollTo(start, anchor: .center)
                    }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.done")) {
                        touched = true
                        keepArrival()
                        dismiss()
                    }
                }
            }
            .sheet(item: $draft) { d in
                ManualFlightView(draft: d, step: nil, showsNumber: true) { new in
                    new.apply(to: flight)
                    base = flight.dayBase(now: .now)
                    moved()
                }
            }
        }
        .tint(Palette.accent)
        .onAppear(perform: load)
        .onDisappear(perform: keepArrival)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: flight.displayNumber, tight: true)
            Text(flight.scheduledDeparture.day(.dateTime.weekday(.wide).day().month(.wide), in: zone)).font(Typo.text(15)).foregroundStyle(Palette.muted)
            newDeparture.padding(.top, 20)
            mine.padding(.top, 28)
            travelDay.padding(.top, 28)
            rights.padding(.top, 28)
            remove
        }
        .padding(.horizontal, 18).padding(.bottom, 24)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: Abschnitte

    /// Verspätet sich der Abflug, steht das zuerst: Schalter an, neue Zeit wählen. Die geplanten Zeiten bleiben, wie sie sind.
    private var newDeparture: some View {
        VStack(alignment: .leading, spacing: 0) {
            toggle(T("edit.newDeparture"), Binding(get: { flight.estimatedDeparture != nil }, set: { setDeparture($0 ? flight.scheduledDeparture : nil) }))
                .accessibilityIdentifier("newDeparture")
            if flight.estimatedDeparture != nil {
                SheetRow(label: T("edit.newTime")) {
                    MomentField(label: T("edit.newTime"), date: Binding(get: { flight.departure }, set: { setDeparture($0) }), zone: zone)
                }
            }
            line
            note(T("edit.newDepartureFooter"))
        }
    }

    private var mine: some View {
        VStack(alignment: .leading, spacing: 0) {
            header(T("edit.mine"))
            Button { draft = FlightDraft(flight: flight) } label: {
                // Der Pfeil bleibt in jeder Schriftgröße rechts neben dem Text.
                VStack(spacing: 0) {
                    line
                    HStack(spacing: 12) {
                        Text(T("edit.route")).font(Typo.text(17)).foregroundStyle(Palette.muted).multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.muted).accessibilityHidden(true)
                    }
                    .padding(.vertical, 4).frame(minHeight: 53)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("editRoute")
            field(T("detail.seat"), $flight.seat)
            field(T("detail.booking"), $flight.bookingCode)
            field(T("detail.terminal"), $flight.terminal)
            field(T("detail.gate"), $flight.gate)
            line
            ClearField(T("edit.notes"), text: $flight.notes, axis: .vertical).font(Typo.text(17)).foregroundStyle(Palette.ink)
                .padding(.vertical, 8).frame(minHeight: 53)
            line
        }
    }

    private var travelDay: some View {
        VStack(alignment: .leading, spacing: 0) {
            header(T("edit.day"))
            stop(T("edit.leave"), $flight.leaveAt, before: 150)
            stop(T("edit.boarding"), $flight.boardingAt, before: 40)
            line
            note(T("edit.dayFooter"))
            if let lost = Self.offRunway(flight) {
                Text(T("edit.notOnRunway", lost)).font(Typo.label).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
        }
    }

    private var rights: some View {
        VStack(alignment: .leading, spacing: 0) {
            header(T("tab.rights"))
            choice(T("edit.what"), $flight.disruptionRaw, Eu261.Disruption.allCases.map { ($0.rawValue, T($0.titleKey)) }).id(Start.what)
            toggle(T("edit.knowsArrival"), Binding(get: { knowsArrival }, set: { setKnowsArrival($0) })).id(Start.arrival)
            if knowsArrival {
                SheetRow(label: T("edit.arrived")) {
                    MomentField(label: T("edit.arrived"), date: Binding(get: { arrived }, set: { arrived = $0; touched = true }),
                                zone: flight.destinationAirport?.timeZone, earliest: flight.earliestArrival.addingTimeInterval(60))
                }
                if arrived <= flight.earliestArrival {
                    Text(T("edit.arrivalTooEarly")).font(Typo.label).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.bottom, 12)
                }
            }
            if flight.disruption == .cancellation {
                choice(T("rights.reroutedQuestion"), $flight.rerouted, [(Bool?.none, T("answer.open")), (false, T("answer.no")), (true, T("answer.yes"))])
                line
                Stepper(value: Binding(get: { flight.cancellationNoticeDays ?? 0 }, set: { flight.cancellationNoticeDays = $0 }), in: 0...60) {
                    Text(T("edit.notice", flight.cancellationNoticeDays ?? 0)).font(Typo.text(17)).foregroundStyle(Palette.muted)
                }
                .padding(.vertical, 4).frame(minHeight: 53)
            }
            choice(T("edit.cause"), $flight.causeRaw, Eu261.Cause.allCases.map { ($0.rawValue, T($0.titleKey)) })
            line
            note(T("edit.rightsFooter"))
        }
    }

    private var remove: some View {
        Button(role: .destructive) { confirmDelete = true } label: {
            Text(T("action.delete")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.danger)
                .frame(maxWidth: .infinity, minHeight: 53).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 20)
        .accessibilityIdentifier("deleteFlight")
        .confirmationDialog(T("delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("action.delete"), role: .destructive) {
                deleted = true
                onDelete()
                dismiss()
            }
        }
    }

    // MARK: Zeilen

    private var line: some View { Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true) }

    private func header(_ text: String) -> some View {
        Text(text).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink).padding(.bottom, 8).accessibilityAddTraits(.isHeader)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.label).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
    }

    /// Der Schalter steht in jeder Schriftgröße rechts neben dem Text.
    private func toggle(_ label: String, _ on: Binding<Bool>) -> some View {
        VStack(spacing: 0) {
            line
            Toggle(isOn: on) { Text(label).font(Typo.text(17)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true) }
                .padding(.vertical, 4).frame(minHeight: 53)
        }
    }

    /// Bezeichnung links, Eingabe rechts: Auch ein ausgefülltes Feld sagt, was es ist.
    private func field(_ label: String, _ text: Binding<String>) -> some View {
        SheetRow(label: label) {
            TextField(label, text: text, prompt: Text(verbatim: "–").foregroundStyle(Palette.ghost))
                .textInputAutocapitalization(.characters).autocorrectionDisabled()
                .font(Typo.text(17)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .frame(minWidth: 90, minHeight: 44)
        }
    }

    /// Losfahren oder Boarding: Schalter an, dann die Zeit am Flughafen.
    @ViewBuilder private func stop(_ label: String, _ date: Binding<Date?>, before minutes: Double) -> some View {
        let own = Binding<Date?>(get: { date.wrappedValue }, set: { new in
            date.wrappedValue = new
            // Ab hier gilt die eigene Zeit als Ausgangspunkt für den nächsten neuen Abflug.
            base = flight.dayBase(now: .now)
        })
        toggle(label, Binding(get: { own.wrappedValue != nil }, set: { own.wrappedValue = $0 ? flight.departure.addingTimeInterval(-minutes * 60) : nil }))
        if let at = own.wrappedValue {
            SheetRow(label: T("edit.time")) {
                MomentField(label: label, date: Binding(get: { own.wrappedValue ?? at }, set: { own.wrappedValue = $0 }), zone: zone)
            }
        }
    }

    /// Auswahl: der gewählte Wert steht ganz da und öffnet das Menü.
    private func choice<Value: Hashable>(_ label: String, _ selection: Binding<Value>, _ options: [(Value, String)]) -> some View {
        let chosen = options.first { $0.0 == selection.wrappedValue }?.1 ?? ""
        return SheetRow(label: label) {
            Menu {
                Picker(label, selection: selection) { ForEach(options.indices, id: \.self) { Text(options[$0].1).tag(options[$0].0) } }
            } label: {
                HStack(spacing: 6) {
                    Text(chosen).font(Typo.text(17)).multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: typeSize.isAccessibilitySize ? 20 : 12, weight: .semibold))
                }
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44).contentShape(Rectangle())
            }
            .accessibilityLabel(label)
            .accessibilityValue(chosen)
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
        knowsArrival = start == .arrival || flight.actualArrival != nil
        arrived = flight.arrival
    }

    private func setDeparture(_ date: Date?) {
        flight.setNewDeparture(date, from: base)
        moved()
    }

    /// Der Abflug hat sich geändert: Eine Ankunft, die noch niemand genannt hat, rückt im Feld mit.
    private func moved() {
        if flight.actualArrival == nil, !touched { arrived = flight.arrival }
    }

    private func setKnowsArrival(_ on: Bool) {
        knowsArrival = on
        touched = true
        if on { arrived = flight.arrival }
    }

    /// Beim Schließen, egal ob mit „Fertig“ oder mit einem Wisch. Ein nur vorgeschlagener Wert zählt erst mit „Fertig“.
    private func keepArrival() {
        guard touched, !deleted else { return }
        flight.setArrival(knowsArrival ? arrived : nil)
    }
}

/// Datum und Uhrzeit als schlichter Text wie die übrigen Werte. Antippen öffnet die Auswahl von iOS, die unsichtbar darüberliegt.
struct MomentField: View {
    let label: String
    @Binding var date: Date
    let zone: TimeZone?
    var earliest = Date.distantPast

    var body: some View {
        HStack(spacing: 14) {
            part(date.day(.dateTime.day().month(.abbreviated), in: zone), .date)
            part(date.clock(in: zone), .hourAndMinute)
        }
    }

    private func part(_ text: String, _ what: DatePickerComponents) -> some View {
        Text(text).font(Typo.text(17).monospacedDigit()).foregroundStyle(Palette.ink)
            .lineLimit(1).fixedSize()
            .frame(minWidth: 44, minHeight: 44)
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
    }
}

extension String {
    func ifEmpty(_ fallback: String) -> String { isEmpty ? fallback : self }
}
