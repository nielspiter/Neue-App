import SwiftUI
import SwiftData
import PhotoCore

/// Flug im Detail (Entwurf A „Bordkarte mit Klappziffern“, SOLL.md P3): geplant und erwartet nebeneinander als Klappziffern,
/// Verspätung rot; Gate, Sitz, Terminal, Band, Flugzeug; Zubringer als Tabellenzeile; Herkunft der Angaben.
struct FlightDetailView: View {
    @Bindable var flight: Flight
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmDelete = false

    var body: some View {
        let depTZ = flight.originAirport?.timeZone
        let arrTZ = flight.destinationAirport?.timeZone
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    FieldLabel(text: flight.displayNumber + " · " + flight.scheduledDeparture.formatted(
                        .dateTime.weekday(.wide).day().month(.twoDigits).locale(AppLang.locale)))
                    Spacer()
                    if flight.isSample { SampleTag() }
                }
                .padding(.top, 4)
                PageTitle(text: T("detail.route", flight.origin, flight.destination), size: 30)

                BoardingPass {
                    VStack(alignment: .leading, spacing: 4) {
                        FieldLabel(text: T("detail.dep.planned"))
                        HStack(spacing: 8) {
                            FlapText(text: flight.scheduledDeparture.clock(in: depTZ), size: 18)
                            Text("→").foregroundStyle(Palette.muted)
                            FlapText(text: flight.departure.clock(in: depTZ), size: 18, warn: flight.departureDelayMinutes >= 15)
                        }
                        FieldLabel(text: T("detail.arr.planned")).padding(.top, 8)
                        HStack(spacing: 8) {
                            FlapText(text: flight.scheduledArrival.clock(in: arrTZ), size: 18)
                            Text("→").foregroundStyle(Palette.muted)
                            FlapText(text: flight.arrival.clock(in: arrTZ), size: 18, warn: flight.arrivalDelayMinutes >= 15)
                        }
                        if flight.status == .cancelled {
                            Text(T("status.cancelled")).font(Typo.mono(12, .caption)).foregroundStyle(Palette.signal)
                        } else if flight.arrivalDelayMinutes >= 15 {
                            Text("+" + flight.arrivalDelayMinutes.hoursMinutes).font(Typo.mono(12, .caption)).foregroundStyle(Palette.signal)
                        }
                    }
                } stub: {
                    VStack(spacing: 4) {
                        FieldLabel(text: T("detail.gate"))
                        Text(flight.gate.isEmpty ? "–" : flight.gate).font(Typo.mono(17)).lineLimit(1).minimumScaleFactor(0.6)
                        FieldLabel(text: T("detail.seat")).padding(.top, 4)
                        Text(flight.seat.isEmpty ? "–" : flight.seat).font(Typo.mono(17)).lineLimit(1).minimumScaleFactor(0.6)
                    }
                    .foregroundStyle(Palette.ink)
                }

                SectionRow(title: T("detail.facts"))
                fact(T("detail.terminal"), [flight.terminal, flight.arrivalTerminal].map { $0.isEmpty ? "–" : $0 }.joined(separator: " → "), strong: true)
                fact(T("detail.belt"), flight.baggageBelt.isEmpty ? "–" : flight.baggageBelt)
                fact(T("detail.aircraft"), [flight.aircraft, flight.registration].filter { !$0.isEmpty }.joined(separator: " · ").ifEmpty("–"))
                fact(T("detail.distance"), flight.distanceKm.map { $0.whole + " km" } ?? "–")
                fact(T("detail.duration"), flight.durationMinutes.hoursMinutes)
                if !flight.bookingCode.isEmpty { fact(T("detail.booking"), flight.bookingCode) }

                SectionRow(title: T("detail.inbound"), trailing: flight.aircraft)
                TableRow(strong: true) {
                    if flight.inboundNumber.isEmpty {
                        Text(T("detail.inbound.unknown")).font(Typo.text(14)).foregroundStyle(Palette.muted)
                    } else {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("detail.inbound.from", flight.inboundOrigin)).font(Typo.text(15, .bold, .headline))
                            Text(FlightNumber.display(flight.inboundNumber)).font(Typo.mono(12, .caption)).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        OutlineTag(text: T(flight.inboundLanded ? "detail.inbound.landed" : "detail.inbound.air"),
                                   color: flight.inboundLanded ? Palette.good : Palette.ink)
                    }
                }

                if flight.rights.amount > 0 {
                    SectionRow(title: T("tab.rights"))
                    Button {
                        nav.rightsFlight = flight.uuid
                        nav.tab = .rights
                    } label: {
                        HStack {
                            Text(T("detail.rights", flight.rights.amount)).font(Typo.text(15, .bold, .headline))
                            Spacer()
                            Stamp(text: "EU 261")
                        }
                        .foregroundStyle(Palette.ink)
                    }
                    .buttonStyle(.plain)
                }

                SectionRow(title: T("detail.source"))
                Text(sourceText).font(Typo.text(12.5, .regular, .footnote)).foregroundStyle(Palette.muted)

                HStack(spacing: 8) {
                    ShareLink(item: shareText) { Text(T("detail.share")) }.buttonStyle(BlockButtonStyle(outlined: true))
                    Button(T("detail.edit")) { editing = true }.buttonStyle(BlockButtonStyle())
                }
                .padding(.top, 16)
                Button(T("action.delete"), role: .destructive) { confirmDelete = true }
                    .font(Typo.text(14, .semibold)).foregroundStyle(Palette.signal).padding(.top, 14)
            }
            .padding(.horizontal, 18).padding(.bottom, 24)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $editing) { FlightEditView(flight: flight) }
        .confirmationDialog(T("delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("action.delete"), role: .destructive) {
                context.delete(flight)
                try? context.save()
                dismiss()
            }
        }
    }

    private func fact(_ label: String, _ value: String, strong: Bool = false) -> some View {
        TableRow(strong: strong) {
            FieldLabel(text: label)
            Spacer()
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
                 flight.departure.shortDay, flight.departure.clock(in: tz))
    }
}

/// Eigene Angaben ändern: Sitz, Buchungscode, Notizen und was für den Rechte-Prüfer zählt.
struct FlightEditView: View {
    @Bindable var flight: Flight
    @Environment(\.dismiss) private var dismiss
    @State private var arrived = Date()
    @State private var knowsArrival = false

    var body: some View {
        NavigationStack {
            Form {
                Section(T("edit.mine")) {
                    TextField(T("detail.seat"), text: $flight.seat).textInputAutocapitalization(.characters)
                    TextField(T("detail.booking"), text: $flight.bookingCode).textInputAutocapitalization(.characters)
                    TextField(T("detail.gate"), text: $flight.gate).textInputAutocapitalization(.characters)
                    TextField(T("edit.notes"), text: $flight.notes, axis: .vertical)
                }
                Section {
                    Picker(T("edit.what"), selection: $flight.disruptionRaw) {
                        ForEach(Eu261.Disruption.allCases, id: \.rawValue) { Text(T($0.titleKey)).tag($0.rawValue) }
                    }
                    Toggle(T("edit.knowsArrival"), isOn: $knowsArrival)
                    if knowsArrival {
                        DatePicker(T("edit.arrived"), selection: $arrived)
                    }
                    if flight.disruption == .cancellation {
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
            }
            .navigationTitle(flight.displayNumber)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.done")) {
                        flight.actualArrival = knowsArrival ? arrived : nil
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

extension String {
    func ifEmpty(_ fallback: String) -> String { isEmpty ? fallback : self }
}
