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
    /// Ohne Foto weiter: eine Sache von Hand eintragen.
    let onByHand: () -> Void
    let onDone: (Room?) -> Void
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    @State private var pick: ResultPick
    /// Ausschnitte für den Vergleich mit einer Sache, die es vielleicht schon gibt.
    @State private var cutouts: [Int: Data] = [:]
    @State private var shownPhoto = 0
    @State private var choice: RoomChoice = .new(.other)
    @State private var expanded: Int?
    @State private var prepared = false
    /// Vom Nutzer berichtigte oder bestätigte Anzahl je Vorschlag.
    @State private var counts: [Int: Int] = [:]
    @State private var leaving: Leave?
    @State private var saveFailed = false
    /// Nur neue Gestaltung (`ResultPickPage.swift`): Sache, deren Blatt offen ist.
    @State private var detail: ResultDetail?

    enum Leave { case close, retake }

    init(images: [UIImage], analysis: InventoryAnalysis, isDemo: Bool, target: Room?, onRetake: @escaping () -> Void,
         onByHand: @escaping () -> Void, onDone: @escaping (Room?) -> Void) {
        self.images = images
        self.analysis = analysis
        self.isDemo = isDemo
        self.target = target
        self.onRetake = onRetake
        self.onByHand = onByHand
        self.onDone = onDone
        // Nur „sicher erkannt“ ist vorab angehakt; alles andere hakt der Nutzer einzeln ab (Messlatte Nr. 37).
        _pick = State(initialValue: ResultPick(analysis.items))
    }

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
            if analysis.isUsable {
                if LookVariant.shown(lookRaw) == .bold { pickPage } else { content }
            } else if LookVariant.shown(lookRaw) == .bold {
                NothingFoundPage(image: images.first, note: analysis.note, onRetake: onRetake, onByHand: onByHand) { onDone(nil) }
            } else {
                notRecognised
            }
        }
        .background(Tone.page.ignoresSafeArea())
        .onAppear(perform: prepare)
        .onChange(of: choice) { _, _ in compare() }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok"), role: .cancel) {} }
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

    // MARK: Neue Gestaltung

    private var pickPage: some View {
        ResultPickPage(
            images: images, analysis: analysis, isDemo: isDemo, pick: $pick, counts: $counts, detail: $detail, roomMenu: roomPicker,
            question: { index, height in boldQuestion(index, height) },
            onSave: save, onClose: { leaving = .close }, onRetake: { leaving = .retake }
        )
    }

    @ViewBuilder private func boldQuestion(_ index: Int, _ height: CGFloat) -> some View {
        if let twin = pick.twins[index] {
            if pick.isOpen(index) { boldOpen(index, twin, height) } else { boldAnswered(index) }
        }
    }

    /// Eine Entscheidung: oben die Frage mit dem Namen der Sache, darunter beide Aufnahmen groß nebeneinander, darunter zwei gleichwertige
    /// Antworten. Unter jedem Bild steht, woher es kommt, nicht die Nummer.
    /// - Parameter height: Höhe der beiden Bilder.
    private func boldOpen(_ index: Int, _ twin: Twin, _ height: CGFloat) -> some View {
        let answers = big ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        let own: String = title(item(index), index)
        return VStack(alignment: .leading, spacing: 12) {
            switch twin {
            case .listed(let id):
                if let known = roomItems.first(where: { $0.id == id }) {
                    let name: String = known.titleWithCount(known.displayName)
                    let isOneName: Bool = own == name && isOnPhoto(index)
                    let right = TwinPicture(data: known.photo, piece: Furniture.of(known), color: PieceColor.of(name, kind: Furniture.of(known)),
                                            height: height, title: T("twin.listed"))
                    boldAsk(name: isOneName ? name : nil, value: known.valueLine)
                    boldPair(cutout(index, height, T("twin.new")), right)
                    if !isOneName { boldNames((T("twin.new"), own), (T("twin.listed"), name), value: known.valueLine) }
                }
            case .suggested(let first):
                let other: DetectedItem = item(first)
                let name: String = title(other, first)
                let isOneName: Bool = own == name && isOnPhoto(index)
                let right = TwinPicture(data: cutouts[index], piece: item(index).piece, color: PieceColor.of(own, kind: item(index).piece),
                                        height: height, title: photoName(index))
                boldAsk(name: isOneName ? name : nil, value: value(other))
                boldPair(cutout(first, height, photoName(first)), right)
                if !isOneName { boldNames((photoName(first), name), (photoName(index), own), value: value(other)) }
            }
            answers {
                boldAnswer(index, isSame: true).accessibilityIdentifier("twin.same.\(index + 1)")
                boldAnswer(index, isSame: false).accessibilityIdentifier("twin.extra.\(index + 1)")
            }
        }
        .multilineTextAlignment(.leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Die Frage; heißen beide gleich, steht der Name gleich darunter, sonst jeder einzeln unter den Bildern.
    private func boldAsk(name: String?, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("twin.ask.twice")).font(.headline).foregroundStyle(Tone.ink).accessibilityAddTraits(.isHeader)
            if let name {
                Text(name).font(.callout).foregroundStyle(Tone.ink)
                Text(value).font(.subheadline).foregroundStyle(Tone.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func isOnPhoto(_ index: Int) -> Bool { PhotoFiling.spot(of: item(index), photos: images.count) != nil }

    /// „Foto 2“: die Aufnahme, auf der die Sache steht. Ohne sicheren Ort hilft nur ihre Nummer in der Liste.
    private func photoName(_ index: Int) -> String {
        guard let photo = PhotoFiling.spot(of: item(index), photos: images.count) else { return T("twin.above", "\(index + 1)") }
        return T("twin.photo.n", "\(photo + 1)")
    }

    /// Der Ausschnitt einer Sache vom Foto. Ohne sicheren Ort (`picture`) fehlt er; dann nennt `boldNames` sie mit Namen.
    private func cutout(_ index: Int, _ height: CGFloat, _ title: String) -> TwinPicture? {
        guard let cut = cutouts[index] else { return nil }
        return TwinPicture(data: cut, piece: item(index).piece, color: .neutral, height: height, title: title)
    }

    /// Beide Aufnahmen, die frühere oder neue links, je über die halbe Breite; unter jedem Bild steht, was es zeigt.
    private func boldPair(_ one: TwinPicture?, _ two: TwinPicture) -> some View {
        HStack(alignment: .top, spacing: ResultFold.twinGap) {
            if let one { one }
            two
            // Ein einzelnes Bild bleibt halb so breit wie die Seite.
            if one == nil { Color.clear.frame(maxWidth: .infinity).frame(height: 0) }
        }
        .accessibilityElement(children: .combine)
    }

    /// Zwei verschiedene Namen: je eine Zeile, die sagt, zu welchem Bild er gehört.
    private func boldNames(_ one: (head: String, name: String), _ two: (head: String, name: String), value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("\(one.head): \(one.name)").font(.subheadline).foregroundStyle(Tone.ink)
            Text("\(two.head): \(two.name)").font(.subheadline).foregroundStyle(Tone.ink)
            Text(value).font(.subheadline).foregroundStyle(Tone.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// „Nein, zwei Stück“; gehören zur Sache schon mehrere, stimmt die Zahl nicht: dann „Zusätzlich“.
    private func answerTitle(_ index: Int, isSame: Bool) -> String {
        if isSame { return T("twin.yes") }
        return item(index).count > 1 ? T("twin.extra") : T("twin.no")
    }

    private func boldAnswer(_ index: Int, isSame: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 23, style: .continuous)
        return Button { answer(index, isSame: isSame) } label: {
            Text(answerTitle(index, isSame: isSame)).font(.callout.weight(.semibold)).foregroundStyle(Tone.line)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(Tone.page, in: shape)
                .overlay { shape.strokeBorder(Tone.line, lineWidth: 1.5) }
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
    }

    /// Nach der Antwort bleibt eine Zeile, mit der sie sich ändern lässt.
    private func boldAnswered(_ index: Int) -> some View {
        let isSame: Bool = pick.same.contains(index)
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        let result: String = isSame ? T("twin.same.done") : T("twin.extra.done")
        return layout {
            Text("\(T("twin.above", "\(index + 1)")): \(result)").font(.subheadline).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { answer(index, isSame: !isSame) } label: {
                Text(answerTitle(index, isSame: !isSame)).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.line)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .fixedSize(horizontal: !big, vertical: false)
            .accessibilityIdentifier("twin.change.\(index + 1)")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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
        .safeAreaInset(edge: .top, spacing: 0) { topBar(showsRoom: false) { onDone(nil) } }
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
                    Text(T("result.sub")).font(.subheadline).foregroundStyle(Tone.mute).padding(.bottom, 12)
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
        .safeAreaInset(edge: .top, spacing: 0) { topBar(showsRoom: true) { leaving = .close } }
        .bottomAction(isShown: !big, line: true) { saveButton }
    }

    private var big: Bool { typeSize.isAccessibilitySize }
    private var selected: Set<Int> { pick.selected }
    /// Alles war schon in der Liste: Das neue Foto des Raums lässt sich trotzdem behalten.
    private var keepsPhotoOnly: Bool { selected.isEmpty && !pick.same.isEmpty }

    private var saveButton: some View {
        Button(keepsPhotoOnly ? T("result.save.photo") : ResultSelection.saveTitle(selected: selected.count, of: analysis.items.count), action: save)
            .buttonStyle(MainButton())
            .disabled(selected.isEmpty && !keepsPhotoOnly)
            .accessibilityIdentifier("result.save")
    }

    /// Titel links, „Alle“ rechts; bei sehr großer Schrift untereinander.
    private var head: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(T("result.title", analysis.items.count)).font(.title2.weight(.semibold)).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !big { Spacer(minLength: 0) }
            if analysis.items.count > 1 { allButton }
        }
        .frame(minHeight: 44)
    }

    private var allButton: some View {
        Button(pick.hasAll ? T("result.none") : T("result.all", pick.free.count)) {
            Haptics.tick()
            pick.toggleAll()
        }
        .disabled(pick.free.isEmpty)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Tone.line)
        .frame(minWidth: 44, minHeight: 44, alignment: big ? .leading : .trailing)
        .fixedSize()
        .accessibilityIdentifier("result.all")
    }

    /// Über dem Foto: der Raum links, Schließen rechts. Auf dem Foto selbst liegen nur die Nummern.
    private func topBar(showsRoom: Bool, close: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            if showsRoom { roomPicker }
            Spacer(minLength: 0)
            RoundButton(symbol: "xmark", label: T("common.close"), action: close)
                .accessibilityIdentifier("result.close")
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .background(Tone.page)
    }

    /// Foto über die ganze Breite; die Nummern sitzen auf den Gegenständen.
    @ViewBuilder private func photo(dots: Bool) -> some View {
        if images.count > 1 {
            // Alle Fotos zum Wischen, jede Nummer auf dem Foto, auf dem die Sache steht.
            TabView(selection: $shownPhoto) {
                ForEach(images.indices, id: \.self) { index in onePhoto(index, dots: dots).tag(index) }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .aspectRatio(1.7, contentMode: .fit)
        } else {
            onePhoto(0, dots: dots)
        }
    }

    @ViewBuilder private func onePhoto(_ number: Int, dots: Bool) -> some View {
        if images.indices.contains(number) {
            let image = images[number]
            GeometryReader { proxy in
                ZStack(alignment: .topLeading) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        .accessibilityLabel(T("result.photo.a11y"))
                    if dots {
                        ForEach(analysis.items.indices, id: \.self) { index in
                            if let point = spot(index, photo: number, image: image.size, area: proxy.size) {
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
            // Verhältnis statt fester Höhe: Auf breiten iPhones schnitt sie den Rand des Fotos samt Nummer ab.
            .aspectRatio(1.7, contentMode: .fit)
        }
    }

    private func spot(_ index: Int, photo: Int, image: CGSize, area: CGSize) -> CGPoint? {
        let entry = analysis.items[index]
        guard PhotoFiling.spot(of: entry, photos: images.count) == photo, let x = entry.spotX, let y = entry.spotY,
              let point = Photo.place(spotX: x, spotY: y, image: image, in: area) else { return nil }
        // Am Rand bleibt die Nummer ganz im Bild.
        return CGPoint(x: min(max(point.x, 20), area.width - 20), y: min(max(point.y, 20), area.height - 20))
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
                Text(roomName).lineLimit(1).minimumScaleFactor(0.7)
                Image(systemName: "chevron.up.chevron.down").font(.caption.weight(.semibold)).accessibilityHidden(true)
            }
            .font(.body.weight(.semibold))
            .foregroundStyle(Tone.line)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        // Ein langer Raumname bleibt so auch bei größter Schrift neben dem Knopf zum Schließen lesbar.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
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
                        valueText(entry, index)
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
                .accessibilityLabel("\(title(entry, index)), \(valueLine(entry, index))")
                .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier("result.item.\(index + 1)")
            }
            if let twin = pick.twins[index] { question(index, entry, twin) }
            if expanded == index { details(index, entry) }
        }
    }

    private func value(_ entry: DetectedItem) -> String {
        entry.range.isZero ? T("value.none") : T("value.estimated", entry.range.headline(approximate: true))
    }

    private func openQuestion(_ entry: DetectedItem, _ index: Int) -> String? { entry.checkQuestion(countConfirmed: counts[index] != nil) }

    /// Wert, dahinter bei Bedarf dieselbe Frage wie in der Liste.
    private func valueText(_ entry: DetectedItem, _ index: Int) -> some View {
        CheckTag.line(value(entry), openQuestion(entry, index))
    }

    private func valueLine(_ entry: DetectedItem, _ index: Int) -> String {
        guard let question = openQuestion(entry, index) else { return value(entry) }
        return "\(value(entry)), \(question)"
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

    // MARK: Vielleicht schon in der Liste

    /// Beide nebeneinander, dann die Frage. Bis zur Antwort kommt der Vorschlag nicht in die Liste.
    private func question(_ index: Int, _ entry: DetectedItem, _ twin: Twin, indent: CGFloat = 44) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        return VStack(alignment: .leading, spacing: 10) {
            if pick.isOpen(index) {
                Text(T("twin.ask")).font(.callout.weight(.semibold)).foregroundStyle(Tone.ink).accessibilityAddTraits(.isHeader)
                layout {
                    switch twin {
                    case .listed(let id):
                        if let item = roomItems.first(where: { $0.id == id }) {
                            side(T("twin.listed"), photo: item.photo, piece: Furniture.of(item), name: item.titleWithCount(item.displayName), value: item.valueLine)
                        }
                    case .suggested(let first):
                        let other = self.item(first)
                        side(T("twin.above", "\(first + 1)"), photo: cutouts[first], piece: other.piece, name: title(other, first), value: value(other))
                    }
                    side(T("twin.photo", "\(index + 1)"), photo: cutouts[index], piece: entry.piece, name: title(entry, index), value: value(entry))
                }
                let answers = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 28))
                answers {
                    answerButton(index, isSame: true).accessibilityIdentifier("twin.same.\(index + 1)")
                    answerButton(index, isSame: false).accessibilityIdentifier("twin.extra.\(index + 1)")
                }
            } else {
                let isSame = pick.same.contains(index)
                Text(isSame ? T("twin.same.done") : T("twin.extra.done")).font(.subheadline).foregroundStyle(Tone.mute)
                Button(isSame ? T("twin.extra") : T("twin.same")) { answer(index, isSame: !isSame) }
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Tone.line).frame(minHeight: 44)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, big ? 0 : indent)
        .padding(.top, 4)
        .padding(.bottom, 12)
    }

    private func side(_ head: String, photo: Data?, piece: Furniture, name: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(head).font(.footnote).foregroundStyle(Tone.mute)
            ItemThumb(data: photo, piece: piece, color: PieceColor.of(name, kind: piece), size: 96)
            Text(name).font(.subheadline).foregroundStyle(Tone.ink)
            Text(value).font(.footnote).foregroundStyle(Tone.mute)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    private func answerButton(_ index: Int, isSame: Bool) -> some View {
        Button(isSame ? T("twin.same") : T("twin.extra")) { answer(index, isSame: isSame) }
            .font(.callout.weight(.semibold)).foregroundStyle(Tone.line)
            .frame(minHeight: 44)
    }

    private func answer(_ index: Int, isSame: Bool) {
        Haptics.tick()
        withAnimation(.easeOut(duration: 0.2)) { pick.answer(index, isSame: isSame) }
    }

    private var roomItems: [Item] {
        guard case .existing(let id) = choice else { return [] }
        return rooms.first { $0.id == id }?.items.sorted { $0.createdAt < $1.createdAt } ?? []
    }

    private func compare() {
        pick.setTwins(ResultPick.findTwins(analysis.items, listed: roomItems.map { ($0.id, $0.traits) }, photos: images.count))
        for (index, twin) in pick.twins {
            if cutouts[index] == nil { cutouts[index] = twinPicture(analysis.items[index]) }
            if case .suggested(let first) = twin, cutouts[first] == nil { cutouts[first] = twinPicture(analysis.items[first]) }
        }
    }

    /// Bild zum Vergleichen. Nur in der neuen Gestaltung enger als das Bild, das in die Liste kommt (`Furniture.twinShare`).
    private func twinPicture(_ entry: DetectedItem) -> Data? {
        guard LookVariant.shown(lookRaw) == .bold else { return picture(entry) }
        // Steht sie allein auf einem von mehreren Fotos, ist das ganze Foto ihr Bild: Ein Ausschnitt zeigte nur noch Stoff.
        if images.count > 1, PhotoFiling.isAlone(entry, in: analysis.items, photos: images.count),
           let photo = PhotoFiling.spot(of: entry, photos: images.count) {
            return Photo.small(images[photo])
        }
        return picture(entry, isTwin: true)
    }

    /// Ausschnitt aus dem Foto, auf dem die Sache wirklich ist. Ohne sicheren Ort kein Bild: Das ganze Zimmer wäre kein Foto der Sache.
    private func picture(_ entry: DetectedItem, isTwin: Bool = false) -> Data? {
        if let photo = PhotoFiling.spot(of: entry, photos: images.count), let x = entry.spotX, let y = entry.spotY {
            let share: CGFloat = isTwin ? entry.twinShare(photo: images[photo].size) : entry.photoShare
            if let cut = Photo.crop(images[photo], spotX: x, spotY: y, share: share, wide: true) { return cut }
        }
        return analysis.isSingle ? images.first.flatMap { Photo.small($0) } : nil
    }

    private func toggle(_ index: Int) {
        if pick.toggle(index) { Haptics.tick() } else { Haptics.warning() }
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        choice = RoomChoice.suggested(rooms: rooms, target: target, guess: analysis.room)
        compare()
        #if DEBUG
        if LookVariant.shown(lookRaw) == .bold, ScreenshotSupport.shotSheet == "details" {
            detail = analysis.items.indices.first { analysis.items[$0].count > 1 }.map { ResultDetail(id: $0) }
        }
        #endif
    }

    private func save() {
        // Ein Beispiel ist nie das Ergebnis des eigenen Fotos und kommt nie in die Liste.
        guard !isDemo else { return onDone(nil) }
        let destination: Room
        switch choice {
        case .existing(let id):
            destination = rooms.first { $0.id == id } ?? RoomSetup.add(analysis.room, to: rooms, context: context)
        case .new(let kind):
            destination = RoomSetup.add(kind, to: rooms, context: context)
        }
        let chosen = analysis.items.indices.filter { selected.contains($0) }
        for index in chosen {
            let entry = item(index)
            let new = Item(detected: entry, photo: picture(entry))
            // Angesehene oder berichtigte Anzahl gilt als bestätigt.
            if counts[index] != nil { new.quantityConfirmed = true }
            context.insert(new)
            new.room = destination
            // Das Foto vom Typenschild gehört zu seiner Sache.
            if let label = PhotoFiling.label(of: entry, photos: images.count), let data = Photo.small(images[label], maxSide: 1_400) {
                let extra = ItemPhoto(data: data)
                context.insert(extra)
                extra.item = new
            }
        }
        let now = Date.now
        for (order, index) in PhotoFiling.room(chosen: chosen.map { analysis.items[$0] }, photos: images.count).enumerated() {
            guard let data = Photo.small(images[index]) else { continue }
            let overview = RoomPhoto(data: data)
            // Ein Hauch Abstand hält die Reihenfolge der Aufnahme.
            overview.createdAt = now.addingTimeInterval(Double(order) / 1_000)
            context.insert(overview)
            overview.room = destination
        }
        destination.lastScanAt = .now
        do {
            try context.save()
        } catch {
            // Nichts halb Gespeichertes zurücklassen; das Ergebnis bleibt stehen und lässt sich noch einmal übernehmen.
            context.rollback()
            Haptics.warning()
            saveFailed = true
            return
        }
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

/// Eines der zwei Bilder bei „Ist das dieselbe Sache?“, so breit wie sein Platz, mit Beschriftung darunter.
struct TwinPicture: View {
    let data: Data?
    let piece: Furniture
    let color: PieceColor
    let height: CGFloat
    let title: String

    /// Halbe Seitenbreite in voller Schärfe.
    private static let pixels = 900

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Tone.soft
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .overlay { picture }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            Text(title).font(.subheadline).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var picture: some View {
        if let data, let image = Thumbs.image(data, maxPixel: Self.pixels) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            ItemThumb(data: nil, piece: piece, color: color, size: height)
        }
    }
}

/// Nummer eines Fundstücks; gefüllt = wird übernommen. Dieselbe Marke auf dem Foto und in der Liste.
struct NumberMark: View {
    @ScaledMetric(relativeTo: .footnote) private var scaled: CGFloat = 28
    let number: Int
    let isOn: Bool
    var onPhoto = false
    /// Feste Größe auf der neuen Ergebnisseite.
    var fixed: CGFloat?

    var body: some View {
        let size = fixed ?? (onPhoto ? 28 : min(scaled, 40))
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
