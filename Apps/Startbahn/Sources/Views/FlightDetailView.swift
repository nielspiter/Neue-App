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
                    way.padding(.top, 28)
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
        .sheet(isPresented: $explains) { RightsInfo() }
    }

    /// Kommend: der Satz vom Start und die Bahn. In der Luft und danach die Strecke, nach der Landung ohne Restzeit.
    @ViewBuilder private var way: some View {
        let day = TravelDay(flight)
        let landed = flight.arrival <= now
        VStack(alignment: .leading, spacing: 8) {
            if !landed {
                let next = day.next(now)
                Text(next.title(from: now, in: next.kind == .arrival ? flight.destinationAirport?.timeZone : flight.originAirport?.timeZone))
                    .font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
            }
            DepartureRunway(day: day, now: now, zone: flight.originAirport?.timeZone, ends: nil)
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
        if r.amount > 0 || r.verdict.isOpenQuestion {
            rightsLink(r.amount > 0 ? T("detail.rights", r.amount) : T("flights.claim")) {
                nav.rightsFlight = flight.uuid
                nav.tab = .rights
            }
        } else if flight.isUpcoming(now: now), let promise = Eu261.promise(flight) {
            rightsLink(T("rights.promise", promise.hours, Double(promise.amount).money())) { explains = true }
        } else if r.verdict == .needsArrival, !flight.isUpcoming(now: now), !flight.isSample {
            rightsLink(T("rights.addArrival")) {
                nav.rightsFlight = flight.uuid
                nav.tab = .rights
            }
        }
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

/// Eigene Angaben ändern: Sitz, Buchungscode, Notizen und was für den Rechte-Prüfer zählt.
struct FlightEditView: View {
    @Bindable var flight: Flight
    /// Vom Rechte-Fall aus: gleich zur Ankunft, Schalter schon an.
    var askArrival = false
    /// Gelöscht wird erst, wenn das Blatt zu ist.
    let onDelete: () -> Void
    @State private var confirmDelete = false
    @Environment(\.dismiss) private var dismiss
    @State private var arrived = Date()
    @State private var knowsArrival = false
    @State private var draft: FlightDraft?

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                form.task {
                    guard askArrival else { return }
                    try? await Task.sleep(for: .milliseconds(350))
                    scroll.scrollTo("arrival", anchor: .center)
                }
            }
            .navigationTitle(flight.displayNumber)
            .sheet(item: $draft) { d in
                ManualFlightView(draft: d, step: nil, showsNumber: true) { $0.apply(to: flight) }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.done")) {
                        flight.actualArrival = knowsArrival ? arrived : nil
                        // Eine Ankunft bei einem annullierten Flug kann nur die mit dem Ersatzflug sein.
                        if knowsArrival, flight.disruption == .cancellation, flight.rerouted == nil { flight.rerouted = true }
                        if knowsArrival, flight.disruption == .none, flight.arrivalDelayMinutes >= 15 { flight.disruption = .delay }
                        dismiss()
                    }
                }
            }
            .onAppear {
                knowsArrival = askArrival || flight.actualArrival != nil
                arrived = flight.actualArrival ?? flight.arrival
            }
        }
    }
}

extension FlightEditView {
    fileprivate var form: some View {
        Form {
            newDeparture
            Section(T("edit.mine")) {
                Button(T("edit.route")) { draft = FlightDraft(flight: flight) }
                    .accessibilityIdentifier("editRoute")
                value(T("detail.seat"), $flight.seat)
                value(T("detail.booking"), $flight.bookingCode)
                value(T("detail.terminal"), $flight.terminal)
                value(T("detail.gate"), $flight.gate)
                ClearField(T("edit.notes"), text: $flight.notes, axis: .vertical)
            }
            Section {
                OptionalTimeRow(label: T("edit.leave"), date: $flight.leaveAt, fallback: flight.departure.addingTimeInterval(-150 * 60), zone: flight.originAirport?.timeZone)
                OptionalTimeRow(label: T("edit.boarding"), date: $flight.boardingAt, fallback: flight.departure.addingTimeInterval(-40 * 60), zone: flight.originAirport?.timeZone)
            } header: {
                Text(T("edit.day"))
            } footer: {
                Text(T("edit.dayFooter"))
            }
            Section {
                Picker(T("edit.what"), selection: $flight.disruptionRaw) {
                    ForEach(Eu261.Disruption.allCases, id: \.rawValue) { Text(T($0.titleKey)).tag($0.rawValue) }
                }
                Toggle(T("edit.knowsArrival"), isOn: $knowsArrival)
                if knowsArrival {
                    DatePicker(T("edit.arrived"), selection: $arrived)
                        .environment(\.timeZone, flight.destinationAirport?.timeZone ?? .current)
                        .id("arrival")
                }
                if flight.disruption == .cancellation {
                    Picker(T("rights.reroutedQuestion"), selection: $flight.rerouted) {
                        Text(T("answer.open")).tag(Bool?.none)
                        Text(T("answer.no")).tag(Bool?.some(false))
                        Text(T("answer.yes")).tag(Bool?.some(true))
                    }
                    Stepper(T("edit.notice", flight.cancellationNoticeDays ?? 0),
                            value: Binding(get: { flight.cancellationNoticeDays ?? 0 }, set: { flight.cancellationNoticeDays = $0 }),
                            in: 0...60)
                }
                Picker(T("edit.cause"), selection: $flight.causeRaw) {
                    ForEach(Eu261.Cause.allCases, id: \.rawValue) { Text(T($0.titleKey)).tag($0.rawValue) }
                }
            } header: {
                Text(T("tab.rights"))
            } footer: {
                Text(T("edit.rightsFooter"))
            }
            Section {
                Button(T("action.delete"), role: .destructive) { confirmDelete = true }
                    .accessibilityIdentifier("deleteFlight")
                    .confirmationDialog(T("delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                        Button(T("action.delete"), role: .destructive) {
                            onDelete()
                            dismiss()
                        }
                    }
            }
        }
    }

    /// Bezeichnung links, Eingabe rechts: Auch ein ausgefülltes Feld sagt, was es ist.
    private func value(_ label: String, _ text: Binding<String>) -> some View {
        LabeledContent(label) {
            TextField(label, text: text, prompt: Text(verbatim: "–").foregroundStyle(Palette.ghost))
                .textInputAutocapitalization(.characters).autocorrectionDisabled()
                .multilineTextAlignment(.trailing).foregroundStyle(Palette.ink)
        }
    }

    /// Verspätet sich der Abflug, steht das zuerst: Schalter an, neue Zeit wählen. Die geplanten Zeiten bleiben, wie sie sind.
    fileprivate var newDeparture: some View {
        Section {
            OptionalTimeRow(label: T("edit.newDeparture"),
                            date: Binding(get: { flight.estimatedDeparture }, set: { flight.setNewDeparture($0) }),
                            fallback: flight.scheduledDeparture, zone: flight.originAirport?.timeZone)
                .accessibilityIdentifier("newDeparture")
        } footer: {
            Text(T("edit.newDepartureFooter"))
        }
    }
}

/// Uhrzeit, die auch fehlen darf: Schalter an, dann die Zeit am Flughafen.
struct OptionalTimeRow: View {
    let label: String
    @Binding var date: Date?
    let fallback: Date
    let zone: TimeZone?

    var body: some View {
        Toggle(label, isOn: Binding(get: { date != nil }, set: { date = $0 ? fallback : nil }))
        if date != nil {
            // Wie der Schalter darüber heißt, muss hier nicht noch einmal stehen.
            HStack {
                Spacer(minLength: 0)
                DatePicker(label, selection: Binding(get: { date ?? fallback }, set: { date = $0 })).labelsHidden()
                    .environment(\.timeZone, zone ?? .current)
            }
        }
    }
}

extension String {
    func ifEmpty(_ fallback: String) -> String { isEmpty ? fallback : self }
}
