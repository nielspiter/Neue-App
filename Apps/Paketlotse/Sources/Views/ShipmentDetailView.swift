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
                HStack(spacing: 14) {
                    CarrierBadge(carrier: shipment.carrier, size: 52)
                    VStack(alignment: .leading, spacing: 4) {
                        TextField(T("add.name.placeholder"), text: $shipment.title)
                            .font(.title3.weight(.heavy))
                        Button {
                            UIPasteboard.general.string = shipment.number
                            Haptics.tick()
                            copied = true
                        } label: {
                            Label(copied ? T("detail.copied") : shipment.number, systemImage: copied ? "checkmark" : "doc.on.doc")
                                .font(.caption.monospaced())
                                .lineLimit(1)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(Palette.muted)
                    }
                }
                if let url = shipment.carrier.trackingURL(for: shipment.number) {
                    Button {
                        openURL(url)
                    } label: {
                        Label(T("detail.open", shipment.carrier.displayName), systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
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
            Text(T("pickup.footer"))
        }
    }
}

/// Ein Punkt der Zeitleiste mit Linie (Stand, Zeit, Herkunft).
struct TimelineRow: View {
    let event: TrackEvent
    let isFirst: Bool
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Rectangle().fill(isFirst ? Color.clear : Palette.line).frame(width: 2, height: 8)
                Circle()
                    .fill(isFirst ? Palette.accent : Palette.line)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Palette.card, lineWidth: 2))
                Rectangle().fill(isLast ? Color.clear : Palette.line).frame(width: 2).frame(maxHeight: .infinity)
            }
            .frame(width: 14)
            VStack(alignment: .leading, spacing: 2) {
                Text(T(event.status.titleKey)).font(.subheadline.weight(isFirst ? .heavy : .regular))
                Text(event.date.dayAndTime).font(.caption).foregroundStyle(Palette.muted)
                Text(T(event.source == .user ? "source.user" : "source.carrier")).font(.caption2).foregroundStyle(Palette.muted)
                if !event.note.isEmpty { Text(event.note).font(.caption) }
            }
            .padding(.bottom, 6)
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }
}
