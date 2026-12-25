import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: das Foto mit Nummern, darunter dieselben Nummern als Liste zum Abhaken.
/// Kreis rechts = kommt in die Liste. Tippen auf den Text zeigt Einzelheiten.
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
                .padding(20)
                if big { retakeButton.padding(.horizontal, 20) }
            }
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topTrailing) { closeButton { onDone(nil) } }
        .bottomAction(isShown: !big) { retakeButton }
    }

    private var retakeButton: some View { Button(T("result.none.retake"), action: onRetake).buttonStyle(MainButton()) }

    // MARK: Liste

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo(dots: true)
                VStack(alignment: .leading, spacing: 0) {
                    if isDemo { Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink).padding(.bottom, 4) }
                    head
                    hint
                    ForEach(analysis.items.indices, id: \.self) { index in row(index) }
                    Rule()
                    if big { saveButton.padding(.top, 18) }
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
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topTrailing) { closeButton { leaving = .close } }
        .bottomAction(isShown: !big, line: true) { saveButton }
    }

    private var big: Bool { typeSize.isAccessibilitySize }
    private var allSelected: Bool { selected.count == analysis.items.count }

    private var saveButton: some View {
        Button(ResultSelection.saveTitle(selected: selected.count, of: analysis.items.count), action: save)
            .buttonStyle(MainButton())
            .disabled(selected.isEmpty)
            .accessibilityIdentifier("result.save")
    }

    /// Titel links, der Raum rechts; bei sehr großer Schrift untereinander.
    private var head: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Text(T("result.title", analysis.items.count)).font(.title2.weight(.semibold)).foregroundStyle(Tone.ink)
                .accessibilityAddTraits(.isHeader)
                .layoutPriority(1)
            if !big { Spacer(minLength: 0) }
            roomPicker
        }
    }

    private var hint: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .center, spacing: 16))
        return layout {
            Text(T("result.sub")).font(.subheadline).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if analysis.items.count > 1 {
                Button(allSelected ? T("result.none") : T("result.all", analysis.items.count)) {
                    Haptics.tick()
                    selected = allSelected ? [] : Set(analysis.items.indices)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Tone.line)
                .frame(minWidth: 44, minHeight: 44)
                .fixedSize()
                .accessibilityIdentifier("result.all")
            }
        }
        .padding(.bottom, 8)
    }

    private func closeButton(_ action: @escaping () -> Void) -> some View {
        RoundButton(symbol: "xmark", label: T("common.close"), fill: Tone.page, action: action)
            .padding(.trailing, 20)
            .padding(.top, 4)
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
            .frame(height: big ? 220 : 278)
        }
    }

    private func spot(_ index: Int, image: CGSize, area: CGSize) -> CGPoint? {
        let entry = analysis.items[index]
        guard let x = entry.spotX, let y = entry.spotY,
              let point = Photo.place(spotX: x, spotY: y, image: image, in: area) else { return nil }
        // Unter Uhr und Akku ist eine Nummer nicht zu lesen.
        let down = min(max(point.y, 70), area.height - 20)
        // Rechts oben liegt der Knopf zum Schließen: Die Nummer weicht zur Seite aus, damit sie auf ihrem Gegenstand bleibt.
        let right: CGFloat = down < 116 ? 86 : 20
        return CGPoint(x: min(max(point.x, 20), area.width - right), y: down)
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
            HStack(spacing: 5) {
                Text(roomName).lineLimit(big ? nil : 1).minimumScaleFactor(0.8)
                Image(systemName: "chevron.up.chevron.down").font(.caption.weight(.semibold)).accessibilityHidden(true)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Tone.line)
            .frame(minHeight: 44)
        }
        .accessibilityLabel(choice.isNew ? T("result.room.new", roomName) : T("result.room", roomName))
        .accessibilityIdentifier("result.room")
    }

    private func row(_ index: Int) -> some View {
        let entry = item(index)
        let isOn = selected.contains(index)
        return VStack(alignment: .leading, spacing: 0) {
            Rule()
            HStack(alignment: big ? .top : .center, spacing: big ? 10 : 0) {
                Button { toggle(index) } label: {
                    NumberMark(number: index + 1, isOn: isOn).frame(minWidth: 44, minHeight: 50, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
                .accessibilityHidden(true)
                Button { withAnimation(.easeOut(duration: 0.2)) { expanded = expanded == index ? nil : index } } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(title(entry, index)).font(.callout).foregroundStyle(Tone.ink)
                        Text(valueLine(entry)).font(.subheadline).foregroundStyle(Tone.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
                .accessibilityLabel(T("result.more", entry.name))
                .accessibilityIdentifier("result.more.\(index + 1)")
                Button { toggle(index) } label: {
                    CheckCircle(isOn: isOn).frame(minWidth: 44, minHeight: 50, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
                .accessibilityLabel("\(title(entry, index)), \(valueLine(entry))")
                .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier("result.item.\(index + 1)")
            }
            if expanded == index { details(index, entry) }
        }
    }

    private func valueLine(_ entry: DetectedItem) -> String {
        guard !entry.range.isZero else { return T("value.none") }
        let value = T("value.estimated", entry.range.headline(approximate: true))
        return entry.level == .low ? T("result.unsure", value) : value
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
        .padding(.leading, 44)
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
    @ScaledMetric(relativeTo: .footnote) private var scaled: CGFloat = 28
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
            .background(isOn ? Tone.line : Tone.page, in: Circle())
            .overlay(Circle().stroke(onPhoto && isOn ? Tone.page : Tone.line, lineWidth: 1.5))
    }
}

/// Runder Haken: gefüllt = kommt in die Liste.
struct CheckCircle: View {
    @ScaledMetric(relativeTo: .body) private var scaled: CGFloat = 28
    let isOn: Bool

    var body: some View {
        let size = min(scaled, 40)
        Circle()
            .fill(isOn ? Tone.line : Tone.page)
            .overlay(Circle().strokeBorder(isOn ? Tone.line : Tone.quiet, lineWidth: 1.5))
            .overlay {
                if isOn { Image(systemName: "checkmark").font(.system(size: size * 0.45, weight: .bold)).foregroundStyle(Tone.onLine) }
            }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Was nach dem Foto vorab angehakt ist und was der Knopf darunter sagt.
enum ResultSelection {
    /// Nur sicher erkannte Vorschläge; alles andere bleibt offen, bis der Nutzer es einzeln bestätigt,
    /// und zählt bis dahin in keine Summe.
    static func initial(_ items: [DetectedItem]) -> Set<Int> {
        Set(items.indices.filter { items[$0].level == .high })
    }

    /// Der Knopf sagt genau, was übernommen wird, damit niemand Sachen aus Versehen zurücklässt.
    static func saveTitle(selected: Int, of total: Int) -> String {
        if selected == 0 { return T("result.save.none") }
        return selected == total ? T("result.save.all", total) : T("result.save", "\(selected)", "\(total)")
    }
}
