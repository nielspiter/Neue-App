import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: das Foto mit Nummern, darunter dieselben Nummern als Liste zum Abhaken.
/// Die KI schlägt vor, der Mensch entscheidet, was in die Liste kommt.
struct RoomResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Room.createdAt) private var rooms: [Room]

    let images: [UIImage]
    let analysis: InventoryAnalysis
    let isDemo: Bool
    /// Raum, für den fotografiert wurde, sonst nil.
    let target: Room?
    let onRetake: () -> Void
    let onDone: (Room?) -> Void

    @State private var selected: Set<Int> = []
    @State private var choice: RoomChoice = .new(.other)
    @State private var expanded: Int?
    @State private var prepared = false
    /// Vom Nutzer berichtigte oder bestätigte Anzahl je Vorschlag.
    @State private var counts: [Int: Int] = [:]
    @State private var leaving: Leave?

    enum Leave { case close, retake }

    /// Vorschlag mit der Anzahl, die der Nutzer gesehen und ggf. berichtigt hat.
    private func item(_ index: Int) -> DetectedItem {
        var item = analysis.items[index]
        if let count = counts[index] { item.quantity = count }
        return item
    }

    private var roomName: String {
        switch choice {
        case .existing(let id): return rooms.first { $0.id == id }?.name ?? analysis.room.title
        case .new(let kind): return kind.title
        }
    }

    var body: some View {
        Group {
            if analysis.isUsable { content } else { notRecognised }
        }
        .background(Tone.page.ignoresSafeArea())
        .onAppear(perform: prepare)
        // Das Foto ist schon ausgewertet: Schließen ohne Übernehmen darf es nicht wortlos wegwerfen.
        .confirmationDialog(T("result.leave.title"), isPresented: Binding(get: { leaving != nil }, set: { if !$0 { leaving = nil } }),
                            titleVisibility: .visible, presenting: leaving) { way in
            Button(T("result.leave.yes"), role: .destructive) {
                if way == .close { onDone(nil) } else { onRetake() }
            }
            Button(T("result.leave.no"), role: .cancel) {}
        } message: { _ in
            Text(T("result.leave.message"))
        }
    }

    // MARK: Nichts erkannt

    private var notRecognised: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo(dots: false)
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("result.none.title")).font(.title2.weight(.semibold)).foregroundStyle(Tone.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note).font(.body).foregroundStyle(Tone.ink)
                    Text(T("result.none.free")).font(.callout).foregroundStyle(Tone.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(24)
            }
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topTrailing) { closeButton { onDone(nil) } }
        .bottomAction { Button(T("result.none.retake"), action: onRetake).buttonStyle(MainButton()) }
    }

    // MARK: Liste

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo(dots: true)
                VStack(alignment: .leading, spacing: 0) {
                    if isDemo { Text(T("result.demo")).font(.footnote).foregroundStyle(Tone.warn).padding(.bottom, 4) }
                    Text(T("result.title", analysis.items.count)).font(.title.weight(.semibold)).foregroundStyle(Tone.ink)
                        .accessibilityAddTraits(.isHeader)
                    roomPicker
                    ForEach(analysis.items.indices, id: \.self) { index in row(index) }
                    Rule()
                    if !analysis.missedHint.isEmpty {
                        Text(analysis.missedHint).font(.callout).foregroundStyle(Tone.ink).padding(.top, 18)
                    }
                    if !analysis.note.isEmpty {
                        Text(analysis.note).font(.callout).foregroundStyle(Tone.mute).padding(.top, 8)
                    }
                    Text(T("result.honest")).font(.footnote).foregroundStyle(Tone.mute).padding(.top, 14)
                    Button(T("result.retake")) { leaving = .retake }.font(.body).foregroundStyle(Tone.line)
                        .frame(minHeight: 48).padding(.top, 4)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topTrailing) { closeButton { leaving = .close } }
        .bottomAction {
            Button(selected.isEmpty ? T("result.save.none") : T("result.save", selected.count), action: save)
                .buttonStyle(MainButton())
                .disabled(selected.isEmpty)
                .accessibilityIdentifier("result.save")
        }
    }

    private func closeButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(Tone.ink)
                .frame(width: 44, height: 44)
                .background(Tone.page.opacity(0.94), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(.trailing, 16)
        .padding(.top, 8)
        .accessibilityLabel(T("common.close"))
        .accessibilityIdentifier("result.close")
    }

    /// Foto über die ganze Breite; die Nummern sitzen auf den Gegenständen.
    @ViewBuilder private func photo(dots: Bool) -> some View {
        if let image = images.first {
            GeometryReader { proxy in
                ZStack(alignment: .topLeading) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        .accessibilityLabel(T("result.photo.a11y"))
                    if dots {
                        ForEach(analysis.items.indices, id: \.self) { index in
                            if let point = spot(index, image: image.size, area: proxy.size) {
                                Button { toggle(index) } label: {
                                    NumberMark(number: index + 1, isOn: selected.contains(index), onPhoto: true)
                                        .frame(width: 44, height: 44)
                                }
                                .buttonStyle(PressDim())
                                .position(point)
                                .accessibilityHidden(true)
                            }
                        }
                    }
                }
            }
            .frame(height: typeSize.isAccessibilitySize ? 220 : 300)
        }
    }

    private func spot(_ index: Int, image: CGSize, area: CGSize) -> CGPoint? {
        let entry = analysis.items[index]
        guard let x = entry.spotX, let y = entry.spotY,
              let point = Photo.place(spotX: x, spotY: y, image: image, in: area) else { return nil }
        // Unter Uhr und Akku ist eine Nummer nicht zu lesen.
        return CGPoint(x: min(max(point.x, 20), area.width - 20), y: min(max(point.y, 70), area.height - 20))
    }

    private var roomPicker: some View {
        Menu {
            ForEach(rooms) { option in
                Button(option.name) { choice = .existing(option.id) }
            }
            if !rooms.contains(where: { $0.kind == analysis.room }) {
                Button(T("result.room.new", analysis.room.title)) { choice = .new(analysis.room) }
            }
        } label: {
            HStack(spacing: 6) {
                Text(choice.isNew ? T("result.room.new", roomName) : T("result.room", roomName))
                Image(systemName: "chevron.up.chevron.down").font(.caption.weight(.semibold)).accessibilityHidden(true)
            }
            .font(.body)
            .foregroundStyle(Tone.line)
            .frame(minHeight: 48)
        }
        .accessibilityIdentifier("result.room")
    }

    private func row(_ index: Int) -> some View {
        let entry = item(index)
        let isOn = selected.contains(index)
        return VStack(alignment: .leading, spacing: 0) {
            Rule()
            HStack(alignment: .top, spacing: 14) {
                Button { toggle(index) } label: {
                    HStack(alignment: .top, spacing: 14) {
                        NumberMark(number: index + 1, isOn: isOn)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title(entry, index)).font(.body).foregroundStyle(Tone.ink)
                            Text(entry.range.isZero ? T("value.none") : T("value.estimated", entry.range.headline(approximate: true)))
                                .font(.subheadline).foregroundStyle(Tone.mute)
                            if entry.level != .high, !isOn {
                                Text(T("item.check")).font(.subheadline).foregroundStyle(Tone.warn)
                            }
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier("result.item.\(index + 1)")
                Button { withAnimation(.easeOut(duration: 0.2)) { expanded = expanded == index ? nil : index } } label: {
                    Image(systemName: expanded == index ? "chevron.up" : "chevron.down").font(.footnote.weight(.semibold))
                        .foregroundStyle(Tone.mute).frame(width: 44, height: 48)
                }
                .buttonStyle(PressDim())
                .accessibilityLabel(T("result.more", entry.name))
            }
            if expanded == index { details(index, entry) }
        }
    }

    private func title(_ entry: DetectedItem, _ index: Int) -> String {
        guard entry.count > 1 else { return entry.name }
        return counts[index] == nil ? T("qty.about", "\(entry.count)", entry.name) : "\(entry.count) × \(entry.name)"
    }

    private func details(_ index: Int, _ entry: DetectedItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !entry.brandModel.isEmpty { Text(entry.brandModel).foregroundStyle(Tone.ink) }
            Text(entry.reason).foregroundStyle(Tone.mute)
            if entry.isValuable { Text(T("result.valuable.hint")).foregroundStyle(Tone.mute) }
            if !entry.serialHint.isEmpty { Text(T("result.serial", entry.serialHint)).foregroundStyle(Tone.mute) }
            if entry.count > 1 || counts[index] != nil {
                Stepper(T("qty.correct", "\(entry.count)"), value: Binding(
                    get: { counts[index] ?? analysis.items[index].count },
                    set: { counts[index] = max(1, $0) }
                ), in: 1...999)
                .foregroundStyle(Tone.ink)
                if counts[index] == nil {
                    Button(T("qty.confirm")) { counts[index] = entry.count }.foregroundStyle(Tone.line).frame(minHeight: 44)
                }
            }
        }
        .font(.subheadline)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.leading, 40)
        .padding(.bottom, 14)
    }

    private func toggle(_ index: Int) {
        Haptics.tick()
        if selected.contains(index) { selected.remove(index) } else { selected.insert(index) }
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        // Nur „sicher erkannt“ ist vorab angehakt; alles andere hakt der Nutzer einzeln ab (Messlatte Nr. 37).
        selected = ResultSelection.initial(analysis.items)
        choice = RoomChoice.suggested(rooms: rooms, target: target, guess: analysis.room)
    }

    private func save() {
        let destination: Room
        switch choice {
        case .existing(let id):
            destination = rooms.first { $0.id == id } ?? RoomSetup.add(analysis.room, to: rooms, context: context)
        case .new(let kind):
            destination = RoomSetup.add(kind, to: rooms, context: context)
        }
        let whole = images.first.flatMap { Photo.small($0) }
        for index in analysis.items.indices where selected.contains(index) {
            let entry = item(index)
            var picture = whole
            if let image = images.first, let x = entry.spotX, let y = entry.spotY, (0...1000).contains(x), (0...1000).contains(y) {
                picture = Photo.crop(image, spotX: x, spotY: y) ?? whole
            }
            let new = Item(detected: entry, photo: picture)
            // Angesehene oder berichtigte Anzahl gilt als bestätigt.
            if counts[index] != nil { new.quantityConfirmed = true }
            context.insert(new)
            new.room = destination
        }
        if let whole {
            let overview = RoomPhoto(data: whole)
            context.insert(overview)
            overview.room = destination
        }
        destination.lastScanAt = .now
        try? context.save()
        ChangeLog.note()
        Haptics.success()
        onDone(destination)
    }
}

/// Wohin die Sachen kommen.
enum RoomChoice: Equatable {
    case existing(UUID)
    case new(RoomKind)

    var isNew: Bool { if case .new = self { return true } else { return false } }

    /// Gewählter Raum, sonst der passende, sonst ein neuer. Nie einfach irgendein leerer: Ein Rasenmäher gehört nicht in die Küche.
    static func suggested(rooms: [Room], target: Room?, guess: RoomKind) -> RoomChoice {
        if let target { return .existing(target.id) }
        let matching = rooms.filter { $0.kind == guess }
        if let match = matching.first(where: { $0.items.isEmpty }) ?? matching.first { return .existing(match.id) }
        return .new(guess)
    }
}

/// Nummer eines Fundstücks; gefüllt = wird übernommen. Dieselbe Marke auf dem Foto und in der Liste.
struct NumberMark: View {
    @ScaledMetric(relativeTo: .footnote) private var scaled: CGFloat = 26
    let number: Int
    let isOn: Bool
    var onPhoto = false

    var body: some View {
        let size = onPhoto ? 28 : min(scaled, 40)
        Text("\(number)")
            .font(.system(size: size * 0.5, weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(isOn ? Tone.onLine : Tone.line)
            .frame(width: size, height: size)
            .background(isOn ? Tone.line : Tone.room, in: Circle())
            .overlay(Circle().stroke(onPhoto && isOn ? Tone.room : Tone.line, lineWidth: 1.5))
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
