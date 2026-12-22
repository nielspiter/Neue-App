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
                    TextField(T("add.name.placeholder"), text: $shipment.title)
                        .font(Typo.head(28, .title))
                        .foregroundStyle(Palette.ink)
                    labelBox
                    sourceLine
                    if shipment.status != .added && !shipment.status.isException {
                        RouteStations(status: shipment.status)
                    }
                }
                .listRowBackground(Palette.paper)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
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
                }
                if shipment.isOpen {
                    Button {
                        Haptics.success()
                        withAnimation { shipment.record(.delivered) }
                        try? context.save()
                    } label: {
                        Label(T("detail.markReceived"), systemImage: "checkmark")
                            .font(Typo.text(15, .semibold, .subheadline))
                            .frame(maxWidth: .infinity)
                    }
                    .foregroundStyle(Palette.ink)
                }
            } footer: {
                Text(T("detail.open.footer"))
            }

            Section(T("detail.setStatus")) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ShipmentStatus.selectable) { st in
                            Button {
                                Haptics.tap()
                                withAnimation { shipment.record(st) }
                                try? context.save()
                            } label: {
                                Label(T(st.titleKey), systemImage: st.symbol)
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(shipment.status == st ? Palette.accent : Color.clear, in: Capsule())
                                    .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
                                    .foregroundStyle(shipment.status == st ? Palette.onAccent : Color.primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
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
                TextField(T("detail.note"), text: $shipment.note, axis: .vertical)
                Button(T("action.delete"), role: .destructive) { confirmDelete = true }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.card)
        .navigationTitle(shipment.displayTitle)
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
                        Text("\(T("detail.number")) · \(shipment.carrier.displayName)").font(Typo.label)
                            .foregroundStyle(Palette.ink.opacity(0.8))
                        Text(copied ? T("detail.copied") : shipment.number).font(Typo.value(17, .body))
                            .foregroundStyle(Palette.ink).lineLimit(2).minimumScaleFactor(0.7)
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
                    Text(T("detail.expected")).font(Typo.label).foregroundStyle(Palette.ink.opacity(0.8))
                    Text(expectedText).font(Typo.head(20, .title3))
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
        return Label(text, systemImage: last?.source == .carrier ? "antenna.radiowaves.left.and.right" : "hand.tap")
            .font(Typo.text(13, .medium, .footnote))
            .foregroundStyle(Palette.muted)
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
            TextField(T("pickup.code"), text: $shipment.pickupCode)
                .font(.title2.monospaced().weight(.heavy))
                .textInputAutocapitalization(.characters)
            Picker(T("pickup.place"), selection: Binding(get: { shipment.pickupPlace }, set: { shipment.pickupPlace = $0 })) {
                ForEach(PickupPlace.allCases) { Label(T($0.titleKey), systemImage: $0.symbol).tag($0) }
            }
            TextField(T("pickup.address"), text: $shipment.pickupAddress, axis: .vertical)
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

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(event.date.dayAndTime).font(Typo.text(12.5, .medium, .caption))
                .foregroundStyle(Palette.ink.opacity(0.8))
                .frame(width: 96, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(T(event.status.titleKey)).font(Typo.text(15, isFirst ? .bold : .regular))
                    .foregroundStyle(isFirst ? Palette.accent : Palette.ink)
                Text(T(event.source == .user ? "source.user" : "source.carrier")).font(Typo.text(12, .regular, .caption2))
                    .foregroundStyle(Palette.muted)
                if !event.note.isEmpty { Text(event.note).font(Typo.text(13, .regular, .footnote)) }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
