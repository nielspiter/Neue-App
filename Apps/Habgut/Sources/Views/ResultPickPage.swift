import SwiftUI
import PhotoCore

/// Ergebnis nach dem Foto in der neuen Gestaltung (`LookVariant.bold`): oben, was ausgewählt ist und was es neu kostet, dann das Foto mit
/// Nummern, darunter dieselben Nummern als Raster gleich hoher Felder zum Anhaken. Ist eine Sache vielleicht schon in der Liste, steht
/// die Frage dazu auf einer eigenen Fläche zwischen Foto und Raster. Der Hinweis zur Schätzung steht fest über dem Hauptknopf.
struct ResultPickPage<RoomMenu: View, Question: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title) private var scaledSum: CGFloat = 30
    @ScaledMetric(relativeTo: .subheadline) private var honestSize: CGFloat = 14

    let images: [UIImage]
    let analysis: InventoryAnalysis
    let isDemo: Bool
    @Binding var pick: ResultPick
    @Binding var counts: [Int: Int]
    @Binding var detail: ResultDetail?
    let roomMenu: RoomMenu
    /// Frage „Ist das dieselbe Sache?“ zu einer Nummer oder die Antwort darauf, über die ganze Breite.
    let question: (Int) -> Question
    let onSave: () -> Void
    let onClose: () -> Void
    let onRetake: () -> Void

    @State private var shownPhoto = 0
    /// Angetippte Sache, deren Frage zuerst dran ist; sonst kommt die erste offene.
    @State private var asked: Int?
    @State private var jumps = 0

    private var big: Bool { typeSize.isAccessibilitySize }
    private var all: [Int] { Array(analysis.items.indices) }

    /// Vorschlag mit der Anzahl, die der Nutzer gesehen und ggf. berichtigt hat.
    private func item(_ index: Int) -> DetectedItem {
        var entry: DetectedItem = analysis.items[index]
        if let count = counts[index] { entry.quantity = count }
        return entry
    }

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { reader in
                ScrollView { page(geo.size) }
                    .onChange(of: jumps) { _, _ in
                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { reader.scrollTo(Self.questionPlace, anchor: .top) }
                    }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .bottomAction(isShown: !big, line: true) {
            VStack(spacing: 6) {
                honest
                saveButton
            }
        }
        .sheet(item: $detail) { shown in
            ResultDetailSheet(number: shown.id + 1, entry: item(shown.id), isCountConfirmed: counts[shown.id] != nil,
                              count: countBinding(shown.id)) { detail = nil }
        }
    }

    private static var questionPlace: String { "result.question" }

    private func page(_ size: CGSize) -> some View {
        let plan: ResultGrid.Plan = self.plan(size.width)
        let rows: [[Int]] = ResultGrid.rows(all, columns: plan.columns)
        return ResultStack(fold: big ? nil : size.height, shapes: shapes) {
            head
            if big { honest.padding(.horizontal, PageGrid.side).padding(.bottom, 14) }
            photo.layoutValue(key: ResultPartKey.self, value: .photo)
            if let open = shownTwin {
                question(open)
                    .padding(.horizontal, ResultGrid.margin)
                    .padding(.top, 8)
                    .id(Self.questionPlace)
                    .layoutValue(key: ResultPartKey.self, value: .row)
            }
            ForEach(answeredTwins, id: \.self) { index in
                question(index)
                    .padding(.horizontal, PageGrid.side)
                    .padding(.top, 4)
                    .layoutValue(key: ResultPartKey.self, value: .row)
            }
            ForEach(rows, id: \.self) { row in
                gridRow(row, isFirst: row.first == 0, plan)
                    .layoutValue(key: ResultPartKey.self, value: .row)
            }
            if big { saveButton.padding(.horizontal, PageGrid.side).padding(.top, 18) }
            notes
            details
            retake
        }
    }

    private var openTwins: [Int] { all.filter { pick.isOpen($0) } }
    private var answeredTwins: [Int] { all.filter { pick.twins[$0] != nil && !pick.isOpen($0) } }

    /// Immer nur eine Frage auf einmal; die übrigen sind im Raster markiert.
    private var shownTwin: Int? {
        if let asked, pick.isOpen(asked) { return asked }
        return openTwins.first
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            roomMenu
            Spacer(minLength: 0)
            RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                .accessibilityIdentifier("result.close")
        }
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 4)
        .background(Tone.page)
    }

    // MARK: Oben

    private var sum: ResultSum { ResultSum(all.map { item($0) }, selected: pick.selected) }

    private var head: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        let picked: Int = pick.selected.count
        return VStack(alignment: .leading, spacing: 0) {
            // In sehr großer Schrift verdeckte das Schild das Foto.
            if isDemo, big { Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true) }
            layout {
                Text(picked == 0 ? T("result.title", analysis.items.count) : T("result.picked", picked))
                    .font(.subheadline).foregroundStyle(Tone.mute)
                    .fixedSize(horizontal: false, vertical: true)
                if !big { Spacer(minLength: 0) }
                if analysis.items.count > 1 { allButton }
            }
            .frame(minHeight: 44)
            sumLine
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.bottom, 6)
    }

    private var allButton: some View {
        Button(pick.hasAll ? T("result.pick.clear") : T("result.pick.all")) {
            Haptics.tick()
            change { pick.toggleAll() }
        }
        .disabled(pick.free.isEmpty)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(pick.free.isEmpty ? Tone.mute : Tone.line)
        .frame(minWidth: 44, minHeight: 44, alignment: big ? .leading : .trailing)
        .fixedSize()
        .contentShape(Rectangle())
        .accessibilityIdentifier("result.all")
    }

    /// Die Summe der ausgewählten Sachen; ohne Auswahl nie „0 €“, sondern was jetzt zu tun ist.
    @ViewBuilder private var sumLine: some View {
        if let number = sum.number {
            VStack(alignment: .leading, spacing: 2) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        about
                        sumText(number).lineLimit(1)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        about
                        sumText(number).lineLimit(big ? 2 : 1).minimumScaleFactor(0.6)
                    }
                }
                if sum.withoutValue > 0 {
                    Text(T("result.pick.novalue", sum.withoutValue)).font(.subheadline).foregroundStyle(Tone.mute)
                }
            }
            .frame(minHeight: 36, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("result.sum")
        } else {
            Text(prompt).font(.title3.weight(.semibold)).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 36, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("result.prompt")
        }
    }

    private var about: some View { Text(T("home.value.short")).font(.subheadline).foregroundStyle(Tone.mute) }

    private func sumText(_ number: String) -> some View {
        Text(number).font(.system(size: min(scaledSum, 48))).kerning(-0.6).monospacedDigit().foregroundStyle(Tone.ink)
            .contentTransition(reduceMotion ? .identity : .numericText())
    }

    private var prompt: String {
        // Ausgewählt, aber für keine davon gibt es einen Wert.
        if !pick.selected.isEmpty { return T("value.none") }
        if !pick.free.isEmpty { return T("result.save.none") }
        return all.contains { pick.isOpen($0) } ? T("twin.ask") : T("twin.listed")
    }

    // MARK: Foto

    private var shapes: [ResultFold.Shape] {
        images.indices.map { number in
            let spots: [CGPoint] = all.compactMap { spot($0, photo: number) }
            return ResultFold.Shape(image: images[number].size, spots: spots)
        }
    }

    private func spot(_ index: Int, photo: Int) -> CGPoint? {
        let entry: DetectedItem = analysis.items[index]
        guard PhotoFiling.spot(of: entry, photos: images.count) == photo, let x = entry.spotX, let y = entry.spotY else { return nil }
        return CGPoint(x: CGFloat(x) / 1000, y: CGFloat(y) / 1000)
    }

    private var photo: some View {
        GeometryReader { proxy in
            Group {
                if images.count > 1 {
                    TabView(selection: $shownPhoto) {
                        ForEach(images.indices, id: \.self) { number in onePhoto(number, proxy.size).tag(number) }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                } else {
                    onePhoto(0, proxy.size)
                }
            }
            .overlay(alignment: .bottomTrailing) { if isDemo, !big { demoTag } }
        }
    }

    /// Unten rechts auf dem freien Boden: Oben verdeckte das Schild das Regal. Bei mehreren Fotos steht es über den Seitenpunkten.
    private var demoTag: some View {
        Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(Tone.page, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, ResultGrid.margin)
            .padding(.bottom, images.count > 1 ? 36 : 4)
            .allowsHitTesting(false)
    }

    @ViewBuilder private func onePhoto(_ number: Int, _ area: CGSize) -> some View {
        if images.indices.contains(number) {
            let drawn: CGRect = ResultFold.drawn(shapes[number], in: area)
            ZStack(alignment: .topLeading) {
                Image(uiImage: images[number]).resizable()
                    .frame(width: drawn.width, height: drawn.height)
                    .position(x: drawn.midX, y: drawn.midY)
                    .allowsHitTesting(false)
                    .accessibilityLabel(T("result.photo.a11y"))
                ForEach(all, id: \.self) { index in
                    if let point = place(index, photo: number, drawn: drawn, area: area) {
                        Button { toggle(index) } label: {
                            NumberMark(number: index + 1, isOn: pick.selected.contains(index), onPhoto: true)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(PressDim())
                        .position(point)
                        // Vorgelesen und bedient wird dieselbe Sache im Raster.
                        .accessibilityHidden(true)
                    }
                }
            }
            .frame(width: area.width, height: area.height)
            .clipped()
        }
    }

    private func place(_ index: Int, photo: Int, drawn: CGRect, area: CGSize) -> CGPoint? {
        guard let found = spot(index, photo: photo), area.width > 40, area.height > 40 else { return nil }
        let x: CGFloat = drawn.minX + found.x * drawn.width
        let y: CGFloat = drawn.minY + found.y * drawn.height
        guard x >= 0, y >= 0, x <= area.width, y <= area.height else { return nil }
        // Am Rand bleibt die Nummer ganz im Bild.
        return CGPoint(x: min(max(x, 20), area.width - 20), y: min(max(y, 20), area.height - 20))
    }

    // MARK: Raster

    private func plan(_ width: CGFloat) -> ResultGrid.Plan {
        // Auch nach dem Bestätigen bleibt der Platz, damit das Raster nicht springt.
        let hasLine: Bool = all.contains { line($0) != nil || analysis.items[$0].concreteQuestion(countConfirmed: false) != nil }
        var columns = 1
        var nameLines = 1
        if analysis.items.count > 1, typeSize <= .xLarge {
            let names: [String] = all.map { cellTitle($0) }
            if let lines = ResultGrid.nameLines(names, points: WholeWords.points(.subheadline, typeSize), width: width) {
                columns = 2
                nameLines = lines
            }
        }
        return ResultGrid.Plan(columns: columns, nameLines: nameLines, hasLine: hasLine, width: width, typeSize: typeSize)
    }

    /// „Bücher“: Im Raster steht der Kern des Namens, der volle unter „Anzahl und Einzelheiten“.
    private func coreName(_ index: Int) -> String {
        let start: String = analysis.items[index].name.split(separator: ",").first.map(String.init) ?? ""
        let trimmed: String = start.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? T("item.unnamed") : trimmed
    }

    /// „2 × Bücherregal“: die Anzahl gehört zum Namen; ob sie stimmt, fragt die Kapsel darunter.
    private func cellTitle(_ index: Int) -> String {
        let count: Int = item(index).count
        return count > 1 ? "\(count)\u{00A0}× \(coreName(index))" : coreName(index)
    }

    /// Unterste Zeile eines Feldes: eine Rückfrage zum Antippen (Kapsel mit Zeichen) oder eine stille Angabe.
    private enum CellLine: Equatable { case ask(String, symbol: String), note(String) }

    private func line(_ index: Int) -> CellLine? {
        if pick.isOpen(index) { return .note(T("twin.cell")) }
        if pick.same.contains(index) { return .note(T("twin.same")) }
        let entry: DetectedItem = item(index)
        guard let ask = entry.concreteQuestion(countConfirmed: counts[index] != nil) else { return nil }
        return .ask(ask, symbol: ask == T("ask.count") ? "plus.forwardslash.minus" : "pencil")
    }

    private func price(_ index: Int) -> String {
        let range: ValueRange = item(index).range
        return range.isZero ? T("source.none") : range.compact(approximate: true)
    }

    private func state(_ index: Int) -> ResultCheck.Mark {
        if pick.isOpen(index) { return .ask }
        if pick.same.contains(index) { return .same }
        return pick.selected.contains(index) ? .on : .off
    }

    private func gridRow(_ row: [Int], isFirst: Bool, _ plan: ResultGrid.Plan) -> some View {
        HStack(alignment: .top, spacing: ResultGrid.gap) {
            ForEach(row, id: \.self) { index in cell(index, plan) }
            if plan.columns == 2, row.count == 1 { Color.clear.frame(maxWidth: .infinity).frame(height: 1) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, ResultGrid.margin)
        .padding(.top, isFirst ? 6 : 4)
    }

    private func cell(_ index: Int, _ plan: ResultGrid.Plan) -> some View {
        let mark: ResultCheck.Mark = state(index)
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return Group {
            if big { bigCell(index, mark) } else { smallCell(index, mark, plan) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(mark == .on ? Tone.line.opacity(0.1) : (mark == .ask ? Tone.soft : Color.clear), in: shape)
        // Zu dieser Sache gehört die Frage auf der Fläche darüber.
        .overlay { if mark == .ask { shape.strokeBorder(Tone.line, lineWidth: 1.5).allowsHitTesting(false) } }
    }

    private func toggleButton<Content: View>(_ index: Int, _ mark: ResultCheck.Mark, @ViewBuilder _ content: () -> Content) -> some View {
        let inner = content()
        return Button { toggle(index) } label: { inner.contentShape(Rectangle()) }
            .buttonStyle(PressDim())
            .accessibilityLabel(spoken(index))
            .accessibilityAddTraits(mark == .on ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("result.item.\(index + 1)")
    }

    /// Größte Schrift: Der Name bekommt die ganze Breite, damit kein Wort zerbricht.
    private func bigCell(_ index: Int, _ mark: ResultCheck.Mark) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            toggleButton(index, mark) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 12) {
                        NumberMark(number: index + 1, isOn: mark == .on)
                        Spacer(minLength: 0)
                        ResultCheck(state: mark, size: 36)
                    }
                    WholeWordText(text: cellTitle(index), margin: PageGrid.side).foregroundStyle(Tone.ink)
                    WholeWordText(text: price(index), style: .subheadline, margin: PageGrid.side).foregroundStyle(Tone.mute)
                }
                .multilineTextAlignment(.leading)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
            }
            switch line(index) {
            case .ask(let ask, let symbol):
                askButton(ask, index) {
                    askLabel(ask, symbol)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background { askShape(22) }
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
            case .note(let note):
                lineText(note, mark == .ask ? Tone.ink : Tone.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
            case nil:
                EmptyView()
            }
        }
        .padding(.horizontal, ResultGrid.inset)
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    /// Nummer, Name und Haken auf einer Linie, darunter der Preis, unten die Kapsel. Alle Felder sind gleich hoch.
    private func smallCell(_ index: Int, _ mark: ResultCheck.Mark, _ plan: ResultGrid.Plan) -> some View {
        let middle: CGFloat = ResultGrid.top + plan.textLine / 2
        return toggleButton(index, mark) {
            HStack(alignment: .top, spacing: plan.space) {
                NumberMark(number: index + 1, isOn: mark == .on, fixed: plan.mark)
                    .padding(.top, max(0, middle - plan.mark / 2))
                VStack(alignment: .leading, spacing: 0) {
                    cellName(index, plan)
                    Text(price(index)).font(.subheadline).foregroundStyle(Tone.mute).lineLimit(1).minimumScaleFactor(0.7)
                }
                .padding(.top, ResultGrid.top)
                .frame(maxWidth: .infinity, alignment: .leading)
                ResultCheck(state: mark, size: ResultGrid.check)
                    .padding(.top, max(0, middle - ResultGrid.check / 2))
            }
            .padding(.horizontal, ResultGrid.inset)
            .padding(.bottom, plan.below)
            .frame(maxWidth: .infinity, minHeight: plan.height, maxHeight: .infinity, alignment: .topLeading)
        }
        .overlay(alignment: .bottomLeading) { smallLine(index, mark, plan) }
    }

    /// Die Rückfrage ist 44 Punkt hoch antippbar und lässt dem Haken-Kreis oben rechts seine eigenen 44 Punkt.
    @ViewBuilder private func smallLine(_ index: Int, _ mark: ResultCheck.Mark, _ plan: ResultGrid.Plan) -> some View {
        switch line(index) {
        case .ask(let ask, let symbol):
            askButton(ask, index) {
                askLabel(ask, symbol)
                    .lineLimit(1).minimumScaleFactor(0.75)
                    .padding(.horizontal, 9)
                    .frame(height: plan.capsule)
                    .background { askShape(plan.capsule / 2) }
                    .padding(.horizontal, ResultGrid.inset)
                    .padding(.bottom, ResultGrid.bottom)
                    .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 44, alignment: .bottomLeading)
                    .contentShape(ResultAskZone(cut: max(0, 88 - plan.height)))
            }
        case .note(let note):
            lineText(note, mark == .ask ? Tone.ink : Tone.mute)
                .lineLimit(1).minimumScaleFactor(0.75)
                .frame(height: plan.capsule)
                .padding(.trailing, ResultGrid.inset)
                .padding(.bottom, ResultGrid.bottom)
                .padding(.leading, plan.textStart)
                .allowsHitTesting(false)
                // Steht schon im vorgelesenen Text des Feldes.
                .accessibilityHidden(true)
        case nil:
            EmptyView()
        }
    }

    /// Ein sehr langes Wort wird kleiner, statt mitten im Wort umzubrechen; eine Zeile bleibt eine Zeile.
    private func cellName(_ index: Int, _ plan: ResultGrid.Plan) -> some View {
        let name: String = cellTitle(index)
        let isOneLine: Bool = plan.columns == 2 && plan.nameLines == 1
        let wanted: CGFloat = WholeWords.points(.subheadline, typeSize)
        let room: CGFloat = ResultGrid.textWidth(plan.width, columns: plan.columns, points: wanted)
        let points: CGFloat = isOneLine ? ResultGrid.oneLineSize(name, points: wanted, room: room)
            : WholeWords.size(name, wanted: wanted, width: room, weight: .semibold)
        return Text(name).font(.system(size: points, weight: .semibold)).foregroundStyle(Tone.ink)
            .multilineTextAlignment(.leading)
            .lineLimit(isOneLine ? 1 : nil)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: plan.textLine, alignment: .leading)
    }

    private func lineText(_ text: String, _ color: Color) -> some View {
        Text(text).font(.footnote.weight(.semibold)).foregroundStyle(color).multilineTextAlignment(.leading)
    }

    private func askLabel(_ ask: String, _ symbol: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol).font(.caption.weight(.semibold)).foregroundStyle(Tone.line).accessibilityHidden(true)
            lineText(ask, Tone.line)
        }
    }

    private func askShape(_ radius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return shape.fill(Tone.page).overlay { shape.strokeBorder(Tone.line.opacity(0.6), lineWidth: 1) }
    }

    /// „Anzahl stimmt?“: öffnet das Blatt, in dem sie sich berichtigen oder bestätigen lässt.
    private func askButton<Content: View>(_ ask: String, _ index: Int, @ViewBuilder _ content: () -> Content) -> some View {
        let inner = content()
        return Button { detail = ResultDetail(id: index) } label: { inner }
            .buttonStyle(PressDim())
            .accessibilityLabel("\(cellTitle(index)): \(ask)")
            .accessibilityIdentifier("result.ask.\(index + 1)")
    }

    private func spoken(_ index: Int) -> String {
        let entry: DetectedItem = item(index)
        let value: String = entry.range.isZero ? T("value.none") : T("value.estimated", entry.range.headline(approximate: true))
        let base: String = "\(T("twin.above", "\(index + 1)")), \(fullTitle(index)), \(value)"
        switch state(index) {
        case .ask: return "\(base), \(T("twin.ask"))"
        case .same: return "\(base), \(T("twin.same.done"))"
        case .on, .off: return base
        }
    }

    private func fullTitle(_ index: Int) -> String { item(index).fullTitle(isCountConfirmed: counts[index] != nil) }

    // MARK: Hinweis und Hauptknopf

    private var honest: some View {
        // Minimal enger gesetzt, damit der deutsche Satz auf dem Air in zwei Zeilen passt.
        Text(T("result.honest")).font(.system(size: honestSize)).kerning(-0.15).foregroundStyle(Tone.mute)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier("result.honest")
    }

    /// Alles war schon in der Liste: Das neue Foto des Raums lässt sich trotzdem behalten.
    private var keepsPhotoOnly: Bool { pick.selected.isEmpty && !pick.same.isEmpty }

    private var saveTitle: String {
        if keepsPhotoOnly { return T("result.save.photo") }
        if pick.selected.isEmpty { return T("result.picked.none") }
        return ResultSelection.saveTitle(selected: pick.selected.count, of: analysis.items.count)
    }

    private var saveButton: some View {
        Button(saveTitle, action: onSave)
            .buttonStyle(MainButton())
            .disabled(pick.selected.isEmpty && !keepsPhotoOnly)
            .accessibilityIdentifier("result.save")
    }

    // MARK: Darunter

    private var notes: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("result.sub")).foregroundStyle(Tone.mute)
            if !analysis.missedHint.isEmpty { Text(analysis.missedHint).foregroundStyle(Tone.ink) }
            if !analysis.note.isEmpty { Text(analysis.note).foregroundStyle(Tone.mute) }
        }
        .font(.callout)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 18)
    }

    /// Voller Name, Begründung, Marke, Seriennummer und Anzahl jeder Sache: je eine Zeile, die das Blatt dazu öffnet.
    private var details: some View {
        VStack(alignment: .leading, spacing: 0) {
            PartTitle(T("result.details")).padding(.bottom, 8)
            ForEach(all, id: \.self) { index in
                LineRow(title: fullTitle(index), detail: rowDetail(index)) { detail = ResultDetail(id: index) }
                    .accessibilityIdentifier("result.more.\(index + 1)")
            }
            Rule()
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 24)
    }

    private func rowDetail(_ index: Int) -> String {
        let number: String = T("twin.above", "\(index + 1)")
        return analysis.items[index].isValuable ? "\(number) · \(T("valuable.hint"))" : number
    }

    private var retake: some View {
        Button(action: onRetake) {
            Text(T("result.retake")).font(.body).foregroundStyle(Tone.line)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityIdentifier("result.retake")
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 4)
        .padding(.bottom, 20)
    }

    // MARK: Ändern

    private func change(_ body: () -> Void) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { body() }
    }

    private func toggle(_ index: Int) {
        // Solange offen ist, ob es die Sache schon gibt, entscheidet die Frage: Sie rückt ins Bild.
        if pick.isOpen(index) {
            Haptics.tick()
            change { asked = index }
            jumps += 1
            return
        }
        guard pick.free.contains(index) else { return Haptics.warning() }
        Haptics.tick()
        change { pick.toggle(index) }
    }

    private func countBinding(_ index: Int) -> Binding<Int> {
        Binding(get: { counts[index] ?? analysis.items[index].count }, set: { counts[index] = max(1, $0) })
    }
}

/// Sache, deren Blatt offen ist.
struct ResultDetail: Identifiable, Equatable {
    /// Platz in der Auswertung, ab 0.
    let id: Int
}

extension DetectedItem {
    /// „etwa 60 × Bücher“; nach dem Bestätigen ohne „etwa“.
    func fullTitle(isCountConfirmed: Bool) -> String {
        let shown: String = name.trimmingCharacters(in: .whitespaces).isEmpty ? T("item.unnamed") : name
        guard count > 1 else { return shown }
        return isCountConfirmed ? "\(count) × \(shown)" : T("qty.about", "\(count)", shown)
    }

    /// Wie `checkQuestion`, aber bei der Größe mit dem Maß, um das es geht: „160 × 230 cm?“. Die Anzahl steht schon vor dem Namen.
    func concreteQuestion(countConfirmed: Bool) -> String? {
        guard let plain = checkQuestion(countConfirmed: countConfirmed) else { return nil }
        if plain == T("ask.size"), let size = sizeInName { return T("ask.size.n", size) }
        return plain
    }

    /// Die geschätzte Größe aus der Bezeichnung: „160 × 230 cm“.
    var sizeInName: String? {
        let number = #"\d+(?:[.,]\d+)?"#
        let sides = number + #"(?:\s*[×x]\s*"# + number + #")+(?:\s*(?:cm|m)\b)?"#
        let one = number + #"\s*cm\b"#
        guard let found = name.range(of: sides + "|" + one, options: .regularExpression) else { return nil }
        return String(name[found])
    }
}

/// Einzelheiten zu einer Sache: Anzahl berichtigen oder bestätigen, dazu alles, was die Auswertung über sie sagt.
private struct ResultDetailSheet: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let number: Int
    let entry: DetectedItem
    let isCountConfirmed: Bool
    @Binding var count: Int
    let onClose: () -> Void

    private var big: Bool { typeSize.isAccessibilitySize }
    private var hasCount: Bool { entry.count > 1 || isCountConfirmed }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 12) {
                    NumberMark(number: number, isOn: false).accessibilityLabel(T("twin.above", "\(number)"))
                    Spacer(minLength: 0)
                    RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                        .accessibilityIdentifier("result.detail.close")
                }
                PartTitle(entry.fullTitle(isCountConfirmed: isCountConfirmed))
                Text(value).font(.body).foregroundStyle(Tone.mute)
                if hasCount {
                    Stepper(T("qty.correct", "\(entry.count)"), value: $count, in: 1...999)
                        .font(.body).foregroundStyle(Tone.ink)
                        .frame(minHeight: 52)
                        .accessibilityIdentifier("result.count")
                    if big { confirmButton }
                }
                facts
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, PageGrid.side)
            .padding(.top, 20)
            .padding(.bottom, 24)
        }
        .bottomAction(isShown: hasCount && !big) { confirmButton }
        .background(Tone.page.ignoresSafeArea())
        .presentationBackground(Tone.page)
        .presentationDetents(big ? [.large] : [.medium, .large])
    }

    private var value: String {
        entry.range.isZero ? T("value.none") : T("value.estimated", entry.range.headline(approximate: true))
    }

    private var confirmButton: some View {
        Button(T("qty.confirm")) {
            Haptics.tick()
            count = entry.count
            onClose()
        }
        .buttonStyle(MainButton())
        .accessibilityIdentifier("result.count.confirm")
    }

    private var facts: some View {
        VStack(alignment: .leading, spacing: 8) {
            if entry.isValuable { Text(T("result.valuable.hint")).foregroundStyle(Tone.ink) }
            if !entry.brandModel.isEmpty { Text(entry.brandModel).foregroundStyle(Tone.ink) }
            if !entry.reason.isEmpty { Text(entry.reason).foregroundStyle(Tone.mute) }
            if !entry.serialHint.isEmpty { Text(T("result.serial", entry.serialHint)).foregroundStyle(Tone.mute) }
            Text(T("result.later")).foregroundStyle(Tone.mute)
        }
        .font(.subheadline)
    }
}

/// Haken-Kreis im Raster. Jeder Zustand hat ein eigenes Zeichen, nicht nur eine Farbe.
struct ResultCheck: View {
    enum Mark: Equatable { case on, off, ask, same }
    let state: ResultCheck.Mark
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(state == .on ? Tone.line : Tone.page)
            .overlay { Circle().strokeBorder(state == .on || state == .ask ? Tone.line : Tone.quiet, lineWidth: 1.6) }
            .overlay {
                if let symbol {
                    Image(systemName: symbol).font(.system(size: size * 0.5, weight: .bold)).foregroundStyle(tint)
                }
            }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }

    private var tint: Color {
        switch state {
        case .on: return Tone.onLine
        case .ask: return Tone.line
        case .off, .same: return Tone.mute
        }
    }

    private var symbol: String? {
        switch state {
        case .on: return "checkmark"
        case .off: return nil
        case .ask: return "questionmark"
        case .same: return "equal"
        }
    }
}

/// Summe der ausgewählten Sachen: addiert genau die Spannen, die im Raster stehen, wie später die Raumsumme (`Totals`).
struct ResultSum: Equatable {
    private(set) var range: ValueRange = .zero
    /// Ausgewählte Sachen, für die es keinen Wert gibt.
    private(set) var withoutValue = 0

    init(_ items: [DetectedItem], selected: Set<Int>) {
        for index in items.indices where selected.contains(index) {
            let one: ValueRange = items[index].range
            if one.isZero { withoutValue += 1 } else { range = range + one.rounded }
        }
    }

    /// nil statt „0 €“, wenn nichts mit einem Wert ausgewählt ist.
    var number: String? { range.isZero ? nil : range.nearestTen.headline(approximate: false) }
}

/// Maße des Rasters.
enum ResultGrid {
    /// Rand außen und Einzug der getönten Felder; zusammen der Seitenrand.
    static let margin: CGFloat = 12
    static let inset: CGFloat = 8
    static let gap: CGFloat = 6
    /// Im Feld: Abstand zwischen Nummer, Text und Haken, Luft oben und unten, Größe des Haken-Kreises.
    static func space(_ width: CGFloat) -> CGFloat { isNarrow(width) ? 4 : 6 }
    static let top: CGFloat = 5
    static let bottom: CGFloat = 5
    static let check: CGFloat = 22

    /// iPhone SE: Dort zählt jeder Punkt für sechs ganze Felder unter dem Foto.
    static func isNarrow(_ width: CGFloat) -> Bool { width < 390 }

    /// Aufteilung, die für alle Felder gilt: Darum sind sie gleich hoch.
    struct Plan: Equatable {
        let columns: Int
        let nameLines: Int
        /// Hat irgendein Feld eine Kapsel, halten alle den Platz dafür frei.
        let hasLine: Bool
        let width: CGFloat
        /// Zeilenhöhe von Name und Preis.
        let textLine: CGFloat
        private let smallLine: CGFloat

        init(columns: Int, nameLines: Int, hasLine: Bool, width: CGFloat, typeSize: DynamicTypeSize) {
            self.columns = columns
            self.nameLines = nameLines
            self.hasLine = hasLine
            self.width = width
            textLine = ResultGrid.lineHeight(.subheadline, typeSize)
            smallLine = ResultGrid.lineHeight(.footnote, typeSize)
        }

        var mark: CGFloat { min(textLine + 6, 36) }
        var space: CGFloat { ResultGrid.space(width) }
        var textStart: CGFloat { ResultGrid.inset + mark + space }
        /// Höhe der Kapsel mit der Rückfrage.
        var capsule: CGFloat { smallLine + (ResultGrid.isNarrow(width) ? 6 : 9) }
        /// Platz unter dem Preis.
        var below: CGFloat { ResultGrid.bottom + (hasLine ? capsule + 2 : 0) }
        var height: CGFloat {
            let text: CGFloat = textLine * CGFloat(nameLines + 1)
            return max(44, ResultGrid.top + text + below)
        }
    }

    static func lineHeight(_ style: UIFont.TextStyle, _ typeSize: DynamicTypeSize) -> CGFloat {
        UIFont.preferredFont(forTextStyle: style, compatibleWith: WholeWords.traits(typeSize)).lineHeight.rounded(.up)
    }

    static func rows(_ all: [Int], columns: Int) -> [[Int]] {
        let step: Int = max(columns, 1)
        return stride(from: 0, to: all.count, by: step).map { start in Array(all[start..<min(start + step, all.count)]) }
    }

    /// Platz für den Namen zwischen Nummer und Haken-Kreis; `points` ist die Schriftgröße des Namens, nach der sich die Nummer richtet.
    static func textWidth(_ width: CGFloat, columns: Int, points: CGFloat) -> CGFloat {
        let inner: CGFloat = width - 2 * margin
        let field: CGFloat = columns == 2 ? (inner - gap) / 2 : inner
        let mark: CGFloat = min((points * 1.2).rounded(.up) + 6, 36)
        return field - 2 * inset - mark - check - 2 * space(width)
    }

    /// Größte Schrift bis `points`, in halben Schritten, bei der der ganze Name in eine Zeile passt.
    static func oneLineSize(_ name: String, points: CGFloat, room: CGFloat) -> CGFloat {
        var size: CGFloat = points
        while size > 8 {
            let font = UIFont.systemFont(ofSize: size, weight: .semibold)
            let wide: CGFloat = (name as NSString).size(withAttributes: [.font: font]).width
            if wide <= room * 0.98 { return size }
            size -= 0.5
        }
        return size
    }

    /// Zeilen je Name in einem halben Feld: 1, wenn alle (höchstens ein Fünftel kleiner) in eine Zeile passen, sonst 2.
    /// nil, wenn auch das nicht reicht; dann steht eine Sache je Zeile.
    static func nameLines(_ names: [String], points: CGFloat, width: CGFloat) -> Int? {
        let room: CGFloat = textWidth(width, columns: 2, points: points)
        guard room > 0 else { return nil }
        let least: CGFloat = points * 0.8
        if names.allSatisfy({ oneLineSize($0, points: points, room: room) >= least }) { return 1 }
        let fits: Bool = names.allSatisfy { name in
            guard WholeWords.size(name, wanted: points, width: room, weight: .semibold) == points else { return false }
            return WholeWords.lines(name, size: points, width: room * 0.92).split(separator: "\n").count <= 2
        }
        return fits ? 2 : nil
    }
}

/// Tippfläche der Rückfrage: die untere linke Ecke des Feldes, ohne das Stück, das zum Haken-Kreis gehört.
struct ResultAskZone: Shape {
    /// So weit reicht die Fläche des Haken-Kreises von oben hinein.
    let cut: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(CGRect(x: rect.minX, y: rect.minY, width: max(0, rect.width - 44), height: rect.height))
        path.addRect(CGRect(x: rect.maxX - 44, y: rect.minY + cut, width: 44, height: max(0, rect.height - cut)))
        return path
    }
}

/// Höhe und Ausschnitt des Fotos auf der Ergebnis-Seite.
enum ResultFold {
    /// Ein Foto und die Stellen der Sachen darauf, je 0 bis 1.
    struct Shape: Equatable {
        let image: CGSize
        let spots: [CGPoint]
        var isEmpty: Bool { image.width <= 0 || image.height <= 0 }
    }

    /// Flacher wird das Foto nicht; ein hohes Foto bekommt mehr, damit möglichst wenige Nummern wegfallen.
    static func least(_ shapes: [Shape], width: CGFloat) -> CGFloat {
        var out: CGFloat = width * 0.37
        for shape in shapes where !shape.isEmpty {
            let whole: CGFloat = width * shape.image.height / shape.image.width
            let needed: CGFloat = whole * min(1, span(shape.spots.map(\.y)) + 0.02)
            out = max(out, min(needed, width * 0.62))
        }
        return out
    }

    static func most(width: CGFloat) -> CGFloat { width * 0.82 }

    /// So hoch, dass darunter möglichst viele ganze Zeilen ins erste Bild passen; der Rest gehört dem Foto.
    static func height(room: CGFloat, rows: [CGFloat], least: CGFloat, most: CGFloat) -> CGFloat {
        var used: CGFloat = rows.reduce(0, +)
        for row in rows.reversed() {
            let left: CGFloat = room - used
            if left >= least { return min(left, most) }
            used -= row
        }
        return least
    }

    /// Lage des ganzen Fotos, wenn es die Fläche füllt und die Sachen in der Mitte liegen.
    static func drawn(_ shape: Shape, in area: CGSize) -> CGRect {
        guard !shape.isEmpty, area.width > 0, area.height > 0 else { return .zero }
        let scale: CGFloat = max(area.width / shape.image.width, area.height / shape.image.height)
        let size = CGSize(width: shape.image.width * scale, height: shape.image.height * scale)
        let midX: CGFloat = centre(shape.spots.map(\.x), seen: area.width / size.width)
        let midY: CGFloat = centre(shape.spots.map(\.y), seen: area.height / size.height)
        return CGRect(x: area.width / 2 - midX * size.width, y: area.height / 2 - midY * size.height, width: size.width, height: size.height)
    }

    private static func span(_ values: [CGFloat]) -> CGFloat {
        guard let low = values.min(), let high = values.max() else { return 0 }
        return high - low
    }

    /// Mitte des sichtbaren Teils; der Ausschnitt bleibt immer ganz im Foto.
    private static func centre(_ values: [CGFloat], seen: CGFloat) -> CGFloat {
        let half: CGFloat = min(seen, 1) / 2
        guard let low = values.min(), let high = values.max() else { return 0.5 }
        return min(max((low + high) / 2, half), 1 - half)
    }
}

/// Rolle eines Teils der Ergebnis-Seite.
enum ResultPart { case photo, row, other }

struct ResultPartKey: LayoutValueKey {
    static let defaultValue: ResultPart = .other
}

/// Senkrechte Seite, deren Foto so hoch wird, dass das erste Bild mit einer ganzen Rasterzeile endet. Was die Unterkante trotzdem
/// anschneiden würde, beginnt darunter (wie `FoldStack`).
struct ResultStack: Layout {
    /// Höhe des ersten Bildes; nil = einfach untereinander.
    var fold: CGFloat?
    var shapes: [ResultFold.Shape]

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (tops: [CGFloat], heights: [CGFloat], total: CGFloat) {
        let edge: CGFloat = 6
        let maxGap: CGFloat = 96
        var heights: [CGFloat] = []
        var rows: [CGFloat] = []
        var above: CGFloat = 0
        for subview in subviews {
            let part: ResultPart = subview[ResultPartKey.self]
            let height: CGFloat = part == .photo ? 0 : subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            heights.append(height)
            if part == .row { rows.append(height) }
            if part == .other, rows.isEmpty { above += height }
        }
        let least: CGFloat = ResultFold.least(shapes, width: width)
        var photo: CGFloat = least
        if let fold {
            photo = ResultFold.height(room: fold - edge - above, rows: rows, least: least, most: ResultFold.most(width: width))
        }
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let isPhoto: Bool = subview[ResultPartKey.self] == .photo
            if isPhoto { heights[index] = photo }
            let bottom: CGFloat = y + heights[index]
            if let fold, !isPhoto, heights[index] > 0, y < fold, bottom > fold + 0.5, fold - y <= maxGap { y = fold }
            tops.append(y)
            y += heights[index]
        }
        return (tops, heights, y)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: arrange(subviews, width: width).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let plan = arrange(subviews, width: bounds.width)
        for (index, subview) in subviews.enumerated() {
            let isPhoto: Bool = subview[ResultPartKey.self] == .photo
            let height: CGFloat? = isPhoto ? plan.heights[index] : nil
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + plan.tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: height))
        }
    }
}
