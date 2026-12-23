import SwiftUI
import SwiftData
import PhotoCore

/// Flug im Detail (Entwurf A „Bordkarte mit Klappziffern“, SOLL.md P3): geplant und erwartet nebeneinander als Klappziffern,
/// Verspätung rot; Gate, Sitz, Terminal, Band, Flugzeug; Herkunft der Angaben.
struct FlightDetailView: View {
    @Bindable var flight: Flight
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    /// Im Bearbeiten-Blatt gelöscht: erst das Blatt schließen, dann den Flug entfernen.
    @State private var gone = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlexRow {
                    FieldLabel(text: flight.displayNumber + " · " + flight.scheduledDeparture.day(
                        .dateTime.weekday(.wide).day().month(.wide), in: flight.originAirport?.timeZone))
                    FlexGap()
                    if flight.isSample { SampleTag() }
                }
                .padding(.top, 4)
                PageTitle(text: T("detail.route", flight.originAirport?.city ?? flight.origin, flight.destinationAirport?.city ?? flight.destination), size: 30)

                WidePass(flight: flight)
                if flight.isCancelled {
                    Text(T("status.cancelled")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.signal).padding(.top, 10)
                }

                SectionRow(title: T("detail.facts"))
                fact(T("detail.distance"), flight.distanceKm.map { $0.whole + " km" } ?? "–", strong: true)
                if !flight.baggageBelt.isEmpty { fact(T("detail.belt"), flight.baggageBelt) }
                if !flight.arrivalTerminal.isEmpty { fact(T("detail.arrTerminal"), flight.arrivalTerminal) }
                if !flight.bookingCode.isEmpty { fact(T("detail.booking"), flight.bookingCode) }

                // Auch wenn noch eine Frage offen ist (Ersatzflug, Sitz der Airline), führt ein Weg zu den Rechten.
                if flight.rights.amount > 0 || flight.rights.verdict.isOpenQuestion {
                    SectionRow(title: T("tab.rights"))
                    Button {
                        nav.rightsFlight = flight.uuid
                        nav.tab = .rights
                    } label: {
                        FlexRow {
                            Text(flight.rights.amount > 0 ? T("detail.rights", flight.rights.amount) : T("flights.claim")).font(Typo.text(15, .bold, .headline))
                                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                            FlexGap()
                            Stamp(text: "EU 261")
                        }
                        .foregroundStyle(Palette.ink)
                    }
                    .buttonStyle(.plain)
                }

                Text(sourceText).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
            }
            .padding(.horizontal, 18).padding(.bottom, 24)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Ein gemeinsames Feld, sonst reißt iOS eine Lücke zwischen Zeichen und Wort.
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    ShareLink(item: shareText) { Image(systemName: "square.and.arrow.up").frame(minHeight: 44) }.accessibilityLabel(T("detail.share"))
                    Button(T("detail.edit")) { editing = true }.accessibilityIdentifier("editFlight")
                }
                .padding(.horizontal, 4)
            }
        }
        .sheet(isPresented: $editing, onDismiss: {
            guard gone else { return }
            context.delete(flight)
            try? context.save()
            dismiss()
        }) { FlightEditView(flight: flight) { gone = true } }
    }

    private func fact(_ label: String, _ value: String, strong: Bool = false) -> some View {
        TableRow(strong: strong) {
            Text(label).font(Typo.text(15)).foregroundStyle(Palette.muted)
            FlexGap()
            Text(value).font(Typo.mono(15)).foregroundStyle(Palette.ink).multilineTextAlignment(.trailing)
        }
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
    /// Gelöscht wird erst, wenn das Blatt zu ist.
    let onDelete: () -> Void
    @State private var confirmDelete = false
    @Environment(\.dismiss) private var dismiss
    @State private var arrived = Date()
    @State private var knowsArrival = false
    @State private var draft: FlightDraft?

    var body: some View {
        NavigationStack {
            Form {
                Section(T("edit.mine")) {
                    Button(T("edit.route")) { draft = FlightDraft(flight: flight) }
                        .accessibilityIdentifier("editRoute")
                    ClearField(T("detail.seat"), text: $flight.seat).textInputAutocapitalization(.characters)
                    ClearField(T("detail.booking"), text: $flight.bookingCode).textInputAutocapitalization(.characters)
                    ClearField(T("detail.terminal"), text: $flight.terminal).textInputAutocapitalization(.characters)
                    ClearField(T("detail.gate"), text: $flight.gate).textInputAutocapitalization(.characters)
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
            .navigationTitle(flight.displayNumber)
            .sheet(item: $draft) { d in
                ManualFlightView(draft: d, step: nil) { $0.apply(to: flight) }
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
                knowsArrival = flight.actualArrival != nil
                arrived = flight.actualArrival ?? flight.arrival
            }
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
            DatePicker(label, selection: Binding(get: { date ?? fallback }, set: { date = $0 }))
                .environment(\.timeZone, zone ?? .current)
        }
    }
}

extension String {
    func ifEmpty(_ fallback: String) -> String { isEmpty ? fallback : self }
}
