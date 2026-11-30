import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: eine Liste zum Abhaken. Die KI schlägt vor, der Mensch entscheidet,
/// was in die Inventarliste kommt.
struct RoomResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Room.createdAt) private var rooms: [Room]

    let images: [UIImage]
    let analysis: InventoryAnalysis
    let isDemo: Bool
    /// Raum, für den fotografiert wurde, sonst nil.
    let target: Room?
    let onRetake: () -> Void
    let onDone: (Room?) -> Void

    @State private var selected: Set<Int> = []
    @State private var roomID: UUID?
    @State private var expanded: Int?
    @State private var prepared = false
    /// Vom Nutzer berichtigte oder bestätigte Anzahl je Vorschlag.
    @State private var counts: [Int: Int] = [:]

    /// Vorschlag mit der Anzahl, die der Nutzer gesehen und ggf. berichtigt hat.
    private func item(_ index: Int) -> DetectedItem {
        var item = analysis.items[index]
        if let count = counts[index] { item.quantity = count }
        return item
    }
    private var chosen: [DetectedItem] {
        analysis.items.indices.filter { selected.contains($0) }.map(item)
    }
    private var chosenRange: ValueRange { chosen.reduce(ValueRange.zero) { $0 + $1.range } }
    private var room: Room? { rooms.first { $0.id == roomID } }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(nil) }
                }
            }
            .onAppear(perform: prepare)
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            if let image = images.first {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 150, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .accessibilityHidden(true)
            }
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                roomPicker
                VStack(spacing: 0) {
                    ForEach(analysis.items.indices, id: \.self) { index in
                        row(index: index, item: item(index))
                        if index < analysis.items.count - 1 { Divider().padding(.leading, 52) }
                    }
                }
                .cardSurface()
                if !analysis.missedHint.isEmpty {
                    Card {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(T("result.missed")).font(theme.font(.subheadline, weight: .semibold))
                                Text(analysis.missedHint).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        } icon: {
                            Image(systemName: "eye.slash").foregroundStyle(theme.accentSecondary)
                        }
                    }
                }
                if !analysis.note.isEmpty {
                    Text(analysis.note).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Text(T("result.honest")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button(T("result.save", "\(chosen.count)", room?.name ?? analysis.room.title), action: save)
                    .buttonStyle(.primary)
                    .disabled(chosen.isEmpty)
                Button(T("result.retake"), action: onRetake).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            // Eigene Leiste mit Trennlinie: der Knopf liegt nicht über einer Zeile.
            .background(.bar)
            .overlay(alignment: .top) { Divider() }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            if let image = images.first {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 84, height: 112)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 6) {
                if isDemo { DemoPill() }
                Text(T("result.title", "\(analysis.items.count)")).font(theme.heading(.title2))
                Text(T("result.selected", chosenRange.isZero ? Euro.euro(0) : chosenRange.text(approximate: true))).font(theme.font(.subheadline, weight: .semibold))
                HStack(spacing: 8) {
                    SourceTag(source: .estimated)
                    ConfidenceTag(level: analysis.level)
                }
                Text(T("result.tap.sure")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var roomPicker: some View {
        Menu {
            ForEach(rooms) { option in
                Button {
                    roomID = option.id
                } label: {
                    Label(option.name, systemImage: option.id == roomID ? "checkmark" : option.kind.symbol)
                }
            }
        } label: {
            HStack {
                Image(systemName: room?.kind.symbol ?? analysis.room.symbol).foregroundStyle(theme.accent)
                Text(T("result.room", room?.name ?? analysis.room.title)).font(theme.font(.body, weight: .semibold))
                Spacer()
                Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundStyle(.secondary)
            }
            .padding(12)
            .cardSurface()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("result.room", room?.name ?? analysis.room.title))
    }

    private func row(index: Int, item: DetectedItem) -> some View {
        let isOn = selected.contains(index)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 12) {
                Button {
                    toggle(index)
                } label: {
                    Image(systemName: isOn ? "checkmark.square.fill" : "square")
                        .font(.title2)
                        .foregroundStyle(isOn ? theme.accent : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isOn ? T("result.a11y.on", item.name) : T("result.a11y.off", item.name))

                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(theme.font(.body, weight: .semibold))
                        .foregroundStyle(isOn ? .primary : .secondary)
                    if item.count > 1 {
                        // Aus dem Foto gezählt: „etwa 60“, antippen zum Berichtigen.
                        Button {
                            withAnimation(.snappy) { expanded = index }
                        } label: {
                            Label(counts[index] == nil ? T("qty.about.short", "\(item.count)") : T("qty.exact", "\(item.count)"),
                                  systemImage: counts[index] == nil ? "number.circle" : "checkmark.circle")
                                .font(theme.font(.caption, weight: .semibold))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(theme.accent)
                        .accessibilityHint(T("qty.a11y"))
                    }
                    Text(item.brandModel.isEmpty ? T("result.nobrand") : item.brandModel)
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        ConfidenceTag(level: item.level)
                        if item.isValuable {
                            Label(T("result.valuable"), systemImage: "diamond.fill")
                                .font(theme.font(.caption2, weight: .semibold))
                                .foregroundStyle(theme.accentSecondary)
                        }
                    }
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(item.range.isZero ? "–" : item.range.text(approximate: true))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .multilineTextAlignment(.trailing)
                    Button {
                        withAnimation(.snappy) { expanded = expanded == index ? nil : index }
                    } label: {
                        Text(expanded == index ? T("result.less") : T("result.why"))
                            .font(theme.font(.caption))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.accent)
                }
            }
            if expanded == index {
                VStack(alignment: .leading, spacing: 4) {
                    if item.count > 1 || counts[index] != nil {
                        Stepper(T("qty.correct", "\(item.count)"), value: Binding(
                            get: { counts[index] ?? analysis.items[index].count },
                            set: { counts[index] = max(1, $0) }
                        ), in: 1...999)
                        .font(theme.font(.subheadline))
                        Button(T("qty.confirm")) { counts[index] = item.count }
                            .font(theme.font(.caption, weight: .semibold))
                            .disabled(counts[index] != nil)
                    }
                    Text(item.reason).font(theme.font(.footnote))
                    if item.isValuable { Text(T("result.valuable.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary) }
                    if !item.serialHint.isEmpty {
                        Label(item.serialHint, systemImage: "barcode").font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                .padding(.leading, 40)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .contentShape(Rectangle())
    }

    private func toggle(_ index: Int) {
        Haptics.tick()
        if selected.contains(index) { selected.remove(index) } else { selected.insert(index) }
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        // Nur „sicher erkannt“ ist vorab angehakt; „recht sicher“ und „unsicher“ hakt der Nutzer einzeln ab (Messlatte Nr. 37).
        selected = ResultSelection.initial(analysis.items)
        if let target {
            roomID = target.id
        } else if let match = rooms.first(where: { $0.kind == analysis.room }) {
            roomID = match.id
        } else {
            roomID = rooms.first(where: { $0.items.isEmpty })?.id ?? rooms.first?.id
        }
    }

    private func save() {
        let destination: Room
        if let room {
            destination = room
        } else {
            destination = Room(kind: analysis.room)
            context.insert(destination)
        }
        let photo = images.first.flatMap { Photo.small($0) }
        for index in analysis.items.indices where selected.contains(index) {
            let item = Item(detected: self.item(index), photo: photo)
            // Angesehene oder berichtigte Anzahl gilt als bestätigt.
            if counts[index] != nil { item.quantityConfirmed = true }
            context.insert(item)
            item.room = destination
        }
        destination.lastScanAt = .now
        try? context.save()
        Haptics.success()
        Achievements.evaluate(rooms: rooms, badges: badges)
        // Einmal nach dem ersten Raum: jährliche Erinnerung "Neues dazugekommen?" anbieten.
        if !UserDefaults.standard.bool(forKey: "habgut.yearlyAsked"), !isDemo {
            UserDefaults.standard.set(true, forKey: "habgut.yearlyAsked")
            Task { await Yearly.set(true) }
        }
        onDone(destination)
    }
}

/// Fotos klein speichern: reicht für Liste und PDF und spart Platz.
enum Photo {
    static func small(_ image: UIImage, maxSide: CGFloat = 900) -> Data? {
        let longest = max(image.size.width, image.size.height)
        let scale = longest > maxSide ? maxSide / longest : 1
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: 0.75)
    }
}

/// Was nach dem Foto vorab angehakt ist.
enum ResultSelection {
    /// Nur sicher erkannte Vorschläge; alles andere bleibt offen, bis der Nutzer es einzeln bestätigt,
    /// und zählt bis dahin in keine Summe.
    static func initial(_ items: [DetectedItem]) -> Set<Int> {
        Set(items.indices.filter { items[$0].level == .high })
    }
}
