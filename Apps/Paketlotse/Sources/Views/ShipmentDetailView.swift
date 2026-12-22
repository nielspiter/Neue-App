import SwiftUI
import SwiftData
import PhotoCore

/// Detail einer Sendung (SOLL.md P4): Zeitleiste, „Beim Paketdienst ansehen“, Stand per Fingertipp, Abholen, erwarteter Tag.
struct ShipmentDetailView: View {
    @Bindable var shipment: Shipment
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var confirmDelete = false
    @State private var copied = false

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    ClearField(T("add.name.placeholder"), text: $shipment.title)
                        .font(Typo.head(28))
                        .foregroundStyle(Palette.ink)
                    labelBox
                    sourceLine
                    if shipment.status != .added && !shipment.status.isException {
                        RouteStations(status: shipment.status)
                    }
                }
                .listRowBackground(Palette.paper)
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 8, trailing: 16))
                .listRowSeparator(.hidden)
                if let url = shipment.carrier.trackingURL(for: shipment.number) {
                    Button {
                        // Zeigt der Dienst nur seine Startseite, ist die Nummer schon zum Einfügen bereit.
                        UIPasteboard.general.string = shipment.number
                        openURL(url)
                    } label: {
                        Label(T("detail.open", shipment.carrier.displayName), systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PinkButtonStyle())
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowSeparator(.hidden)
                }
                if shipment.isOpen {
                    Button {
                        Haptics.success()
                        withAnimation { shipment.record(.delivered) }
                        try? context.save()
                    } label: {
                        Label(T("detail.markReceived"), systemImage: "checkmark")
                            .font(Typo.text(15, .semibold))
                            .frame(maxWidth: .infinity, minHeight: 32)
                    }
                    .foregroundStyle(Palette.ink)
                    .listRowSeparator(.hidden)
                }
            } footer: {
                Text(T("detail.open.footer"))
            }

            Section {
                // Eine Zeile statt einer Reihe, die rechts aus dem Bild läuft.
                Picker(T("detail.setStatus"), selection: statusChoice) {
                    if !ShipmentStatus.selectable.contains(shipment.status) { Text(T(shipment.status.titleKey)).tag(shipment.status) }
                    ForEach(ShipmentStatus.selectable) { Text(T($0.titleKey)).tag($0) }
                }
                expectedRow
            }

            if shipment.status == .pickupReady || !shipment.pickupCode.isEmpty {
                pickupSection
            }

            Section(T("detail.timeline")) {
                ForEach(Array(shipment.events.reversed().enumerated()), id: \.element.id) { idx, ev in
                    TimelineRow(event: ev, isFirst: idx == 0, isLast: idx == shipment.events.count - 1)
                }
            }

            Section {
                Picker(T("detail.carrier"), selection: $shipment.carrierID) {
                    ForEach(Carriers.all) { Text($0.displayName).tag($0.id) }
                }
                ClearField(T("detail.note"), text: $shipment.note, axis: .vertical)
                Button(T("action.delete"), role: .destructive) { confirmDelete = true }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.card)
        .tint(Palette.accent)
        // Der Name steht schon groß im ersten Kasten.
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(T("delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("action.delete"), role: .destructive) {
                context.delete(shipment)
                try? context.save()
                dismiss()
            }
        }
        .onDisappear { try? context.save() }
    }

    private var statusChoice: Binding<ShipmentStatus> {
        Binding(get: { shipment.status }, set: { new in
            guard new != shipment.status else { return }
            Haptics.tap()
            withAnimation { shipment.record(new) }
            try? context.save()
        })
    }

    /// Etikett-Kasten: Sendungsnummer (Tippen kopiert) und Paketdienst, darunter der erwartete Tag.
    private var labelBox: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                UIPasteboard.general.string = shipment.number
                Haptics.tick()
                copied = true
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(shipment.carrier.displayName + " · " + T("detail.number.short")).font(Typo.label).foregroundStyle(Palette.muted)
                        Text(copied ? T("detail.copied") : shipment.number).font(Typo.value(17))
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Image(systemName: copied ? "checkmark" : "doc.on.doc").foregroundStyle(Palette.ink)
                }
                .padding(12)
            }
            .buttonStyle(.plain)
            if shipment.isOpen && !shipment.needsPickup {
                Rectangle().fill(Palette.line).frame(height: 1)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("detail.expected")).font(Typo.label).foregroundStyle(Palette.muted)
                    Text(expectedText).font(Typo.head(20))
                        .foregroundStyle(shipment.expectedDate == nil ? Palette.muted : Palette.ink)
                }
                .padding(12)
            }
        }
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.frame, lineWidth: 1))
    }

    /// Nur ein Tag, nie eine Uhrzeit: „Heute erwartet“, ein Datum oder „Termin unbekannt“ (keine Zusage ohne Datenquelle).
    private var expectedText: String {
        guard let e = shipment.expectedDate else { return T("detail.expected.unknown") }
        if Calendar.current.isDateInToday(e) { return T("detail.expected.today") }
        return e.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale))
    }

    /// Woher der letzte Stand stammt und wann (Astra Runde 1, Punkt 3).
    private var sourceLine: some View {
        let last = shipment.events.last
        let when = last?.date.dayAndTime ?? ""
        let text = last?.source == .carrier
            ? T("detail.source.carrier", shipment.carrier.displayName, when)
            : T("detail.source.user", when)
        return Text(text).font(Typo.text(13)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    private var expectedRow: some View {
        let binding = Binding<Date>(
            get: { shipment.expectedDate ?? Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now },
            set: { shipment.expectedDate = $0 }
        )
        return Group {
            if shipment.expectedDate == nil {
                Button { shipment.expectedDate = binding.wrappedValue } label: {
                    Label(T("detail.addExpected"), systemImage: "calendar.badge.plus")
                }
            } else {
                HStack {
                    DatePicker(T("detail.expected"), selection: binding, displayedComponents: .date)
                    Button { shipment.expectedDate = nil } label: { Image(systemName: "xmark.circle.fill") }
                        .buttonStyle(.plain).foregroundStyle(Palette.muted)
                        .accessibilityLabel(T("action.remove"))
                }
            }
        }
    }

    private var pickupSection: some View {
        let deadline = Binding<Date>(
            get: { shipment.pickupDeadline ?? Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now },
            set: { shipment.pickupDeadline = $0 }
        )
        return Section {
            ClearField(T("pickup.code"), text: $shipment.pickupCode)
                .font(Typo.value(22))
                .textInputAutocapitalization(.characters)
            Picker(T("pickup.place"), selection: Binding(get: { shipment.pickupPlace }, set: { shipment.pickupPlace = $0 })) {
                ForEach(PickupPlace.allCases) { Label(T($0.titleKey), systemImage: $0.symbol).tag($0) }
            }
            ClearField(T("pickup.address"), text: $shipment.pickupAddress, axis: .vertical)
            DatePicker(T("pickup.deadline"), selection: deadline, displayedComponents: .date)
                .onAppear { if shipment.pickupDeadline == nil { shipment.pickupDeadline = deadline.wrappedValue } }
        } header: {
            Text(T("tab.pickup"))
        } footer: {
            Text(shipment.pickupDeadline.map { ReminderPlanner.pickupDate($0) == nil } ?? false
                 ? T("remind.tooLate") : T("pickup.footer"))
        }
    }
}

/// Eine Zeile im Sendungsverlauf: Zeit links in fester Spalte, Stand rechts (statt Punkt-Zeitleiste).
struct TimelineRow: View {
    let event: TrackEvent
    let isFirst: Bool
    let isLast: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        FlexRow(alignment: .firstTextBaseline) {
            Text(event.date.dayAndTime).font(Typo.text(13).monospacedDigit())
                .foregroundStyle(Palette.muted)
                .frame(minWidth: typeSize.isAccessibilitySize ? 0 : 112, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(T(event.status.titleKey)).font(Typo.text(15, isFirst ? .bold : .regular))
                    .foregroundStyle(isFirst ? Palette.accent : Palette.ink)
                // „von dir eingetragen“ steht schon oben; hier nur, was vom Dienst kam.
                if event.source == .carrier { Text(T("source.carrier")).font(Typo.text(13)).foregroundStyle(Palette.muted) }
                if !event.note.isEmpty { Text(event.note).font(Typo.text(13)) }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
