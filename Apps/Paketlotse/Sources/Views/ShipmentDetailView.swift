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
    /// „Abgeholt“ getippt: Der Abschnitt reißt ab, erst danach gilt die Sendung als zugestellt.
    @State private var torn = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ClearField(T("add.name.placeholder"), text: $shipment.title, axis: .vertical)
                    .font(Typo.head(28)).foregroundStyle(Palette.ink)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .onChange(of: shipment.title) { _, new in
                        if new.contains("\n") { shipment.title = new.replacingOccurrences(of: "\n", with: "") }
                    }
                    .padding(.top, 4)
                if shipment.needsPickup || torn { pickupTop } else { routeTop }
                rows.padding(.top, 14)
                timeline
                moreRows
            }
            .padding(.horizontal, 20).padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.paper)
        .tint(Palette.accent)
        // Der Name steht schon groß oben.
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(T("delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("action.delete"), role: .destructive) {
                context.delete(shipment)
                try? context.save()
                dismiss()
            }
        }
        .onAppear(perform: startDeadline)
        .onChange(of: shipment.status) { _, _ in startDeadline() }
        .onDisappear { try? context.save() }
    }

    /// Liegt zur Abholung: der Schein mit Code und Frist, darunter genau ein farbiger Knopf.
    private var pickupTop: some View {
        VStack(spacing: 4) {
            PickupTicket(shipment: shipment, large: true, torn: torn).zIndex(1).padding(.bottom, 10)
            Button(T("pickup.done")) {
                Haptics.success()
                withAnimation(.easeIn(duration: 0.35)) { torn = true }
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(370))
                    withAnimation { shipment.record(.delivered); torn = false }
                    try? context.save()
                }
            }
            .buttonStyle(PinkButtonStyle())
            .disabled(torn)
            .accessibilityIdentifier("detailPickedUp")
            if let url = shipment.carrier.trackingURL(for: shipment.number) {
                textButton(T("detail.open", shipment.carrier.displayName)) { open(url) }
            }
        }
        .padding(.top, 14)
    }

    /// Unterwegs: der Stand in Worten, die Stationen, dann die Seite des Dienstes.
    private var routeTop: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T(shipment.status.titleKey)).font(Typo.head(20))
                .foregroundStyle(shipment.status.isException ? Palette.bad : Palette.accent)
                .padding(.top, 14)
            if shipment.status != .added && !shipment.status.isException {
                RouteStations(status: shipment.status, labelled: false).padding(.top, 14)
            }
            VStack(spacing: 4) {
                if shipment.canRepeatDelivery() {
                    Button(T("detail.againToday")) { set(.outForDelivery) }
                        .buttonStyle(PinkButtonStyle())
                        .accessibilityIdentifier("againToday")
                }
                if let url = shipment.carrier.trackingURL(for: shipment.number) {
                    if shipment.canRepeatDelivery() || !shipment.isOpen {
                        textButton(T("detail.open", shipment.carrier.displayName)) { open(url) }
                    } else {
                        Button(T("detail.open", shipment.carrier.displayName)) { open(url) }.buttonStyle(PinkButtonStyle())
                    }
                    Text(T("detail.open.footer")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                }
                if shipment.isOpen { textButton(T("detail.markReceived")) { set(.delivered, success: true) } }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(17, .semibold)).foregroundStyle(Palette.accent).multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func open(_ url: URL) {
        // Zeigt der Dienst nur seine Startseite, ist die Nummer schon zum Einfügen bereit.
        UIPasteboard.general.string = shipment.number
        openURL(url)
    }

    private func set(_ status: ShipmentStatus, success: Bool = false) {
        if success { Haptics.success() } else { Haptics.tap() }
        withAnimation { shipment.record(status) }
        try? context.save()
    }

    /// Ohne Angabe des Dienstes gelten sieben Tage, bis der Nutzer die Frist vom Zettel einträgt.
    private func startDeadline() {
        guard shipment.needsPickup, shipment.pickupDeadline == nil else { return }
        shipment.pickupDeadline = Calendar.current.date(byAdding: .day, value: 7, to: .now)
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            if shipment.needsPickup {
                LineRow {
                    Text(T("pickup.code")).foregroundStyle(Palette.ink)
                    ClearField(T("ticket.noCode"), text: $shipment.pickupCode)
                        .font(Typo.value(17)).textInputAutocapitalization(.characters).autocorrectionDisabled()
                        .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                }
                LineRow {
                    Text(T("pickup.place")).foregroundStyle(Palette.ink)
                    FlexGap()
                    Picker(T("pickup.place"), selection: Binding(get: { shipment.pickupPlace }, set: { shipment.pickupPlace = $0 })) {
                        ForEach(PickupPlace.allCases) { Label(T($0.titleKey), systemImage: $0.symbol).tag($0) }
                    }
                    .labelsHidden().padding(.horizontal, -12)
                }
                LineRow { ClearField(T("pickup.address"), text: $shipment.pickupAddress, axis: .vertical).foregroundStyle(Palette.ink) }
                LineRow {
                    Text(T("pickup.deadline")).foregroundStyle(Palette.ink)
                    FlexGap()
                    DatePicker(T("pickup.deadline"), selection: Binding(get: { shipment.pickupDeadline ?? .now }, set: { shipment.pickupDeadline = $0 }),
                               displayedComponents: .date).labelsHidden()
                }
                Text(shipment.pickupDeadline.map { ReminderPlanner.pickupDate($0) == nil } ?? false ? T("remind.tooLate") : T("pickup.footer"))
                    .font(Typo.text(13)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2).padding(.bottom, 14)
            }
            numberRow
            LineRow {
                Text(T("detail.setStatus")).foregroundStyle(Palette.ink)
                FlexGap()
                Picker(T("detail.setStatus"), selection: statusChoice) {
                    if !ShipmentStatus.selectable.contains(shipment.status) { Text(T(shipment.status.titleKey)).tag(shipment.status) }
                    ForEach(ShipmentStatus.selectable) { Text(T($0.titleKey)).tag($0) }
                }
                .labelsHidden().padding(.horizontal, -12)
            }
            if shipment.isOpen, !shipment.needsPickup { expectedRow }
        }
    }

    /// Tippen kopiert die Nummer.
    private var numberRow: some View {
        Button {
            UIPasteboard.general.string = shipment.number
            Haptics.tick()
            copied = true
        } label: {
            LineRow {
                Text(shipment.carrier.displayName).foregroundStyle(Palette.ink)
                FlexGap()
                HStack(spacing: 8) {
                    Text(copied ? T("detail.copied") : shipment.number).font(Typo.value(16)).foregroundStyle(Palette.ink)
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.7)
                    Image(systemName: copied ? "checkmark" : "doc.on.doc").font(.system(size: 15)).foregroundStyle(Palette.muted)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("detail.number") + " " + shipment.number)
    }

    private var timeline: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("detail.timeline")).font(Typo.head(19)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                if !shipment.events.contains(where: { $0.source == .carrier }) {
                    Text(T("source.user")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                }
            }
            .padding(.top, 26).padding(.bottom, 10)
            ForEach(Array(shipment.events.reversed().enumerated()), id: \.element.id) { idx, ev in
                TimelineRow(event: ev, isFirst: idx == 0, isLast: idx == shipment.events.count - 1)
                    .padding(.vertical, 11)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            }
        }
    }

    private var moreRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            LineRow {
                Text(T("detail.carrier")).foregroundStyle(Palette.ink)
                FlexGap()
                Picker(T("detail.carrier"), selection: $shipment.carrierID) {
                    ForEach(Carriers.all) { Text($0.displayName).tag($0.id) }
                }
                .labelsHidden().padding(.horizontal, -12)
            }
            LineRow { ClearField(T("detail.note"), text: $shipment.note, axis: .vertical).foregroundStyle(Palette.ink) }
            Button(role: .destructive) { confirmDelete = true } label: {
                LineRow { Text(T("action.delete")).foregroundStyle(Palette.bad) }.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 14)
    }

    private var statusChoice: Binding<ShipmentStatus> {
        Binding(get: { shipment.status }, set: { new in
            guard new != shipment.status else { return }
            Haptics.tap()
            withAnimation { shipment.record(new) }
            try? context.save()
        })
    }

    private var expectedRow: some View {
        let binding = Binding<Date>(
            get: { shipment.expectedDate ?? Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now },
            set: { shipment.expectedDate = $0 }
        )
        return LineRow {
            if shipment.expectedDate == nil {
                Button { shipment.expectedDate = binding.wrappedValue } label: {
                    Text(T("detail.addExpected")).font(Typo.text(17)).foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                Text(T("detail.expected")).foregroundStyle(Palette.ink)
                FlexGap()
                HStack(spacing: 4) {
                    DatePicker(T("detail.expected"), selection: binding, displayedComponents: .date).labelsHidden()
                    Button { shipment.expectedDate = nil } label: {
                        Image(systemName: "xmark").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.muted)
                            .frame(width: 44, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("action.remove"))
                    .padding(.trailing, -14)
                }
            }
        }
    }
}

/// Zeile mit Haarlinie oben, mindestens 52 pt; in sehr großer Schrift stehen die Teile untereinander.
struct LineRow<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        FlexRow(spacing: 12, content: content)
            .font(Typo.text(17))
            .padding(.vertical, 4)
            .frame(minHeight: 52)
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}

/// Dehnt sich nur nebeneinander aus, untereinander verschwindet es.
struct FlexGap: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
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
