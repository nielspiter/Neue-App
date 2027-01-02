import SwiftUI
import PhotoCore

/// Ergebnis nach dem Foto in der neuen Gestaltung (`LookVariant.bold`): oben der Raum und was die ausgewählten Sachen neu
/// kosten, dann das Foto mit Nummern, darunter Auswahl und dieselben Nummern als Liste zum Anhaken. Ist eine Sache vielleicht schon in der Liste, kommt zuerst diese eine Frage:
/// niedriges Foto, darunter beide Sachen groß nebeneinander und die zwei Antworten; die Liste folgt darunter. Nach Anzahl oder Größe fragt Habgut erst,
/// wenn die Sache ausgewählt ist. Der Hinweis zur Schätzung steht fest über dem Hauptknopf.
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
    /// Frage „Ist das zweimal dieselbe Sache?“ zu einer Nummer oder die Antwort darauf, über die ganze Breite.
    /// Dazu die Höhe der zwei Bilder zum Vergleichen.
    let question: (Int, CGFloat) -> Question
    let onSave: () -> Void
    let onClose: () -> Void
    let onRetake: () -> Void

    @State private var shownPhoto = 0
    /// Angetippte Sache, deren Frage zuerst dran ist; sonst kommt die erste offene.
    @State private var asked: Int?
    @State private var jumps = 0
    /// Sachen, die noch unter dem Bildrand liegen.
    @State private var below: [Int] = []
    @State private var pageWidth: CGFloat = 0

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
                    .coordinateSpace(name: Self.space)
                    .onPreferenceChange(ResultRowBottoms.self) { bottoms in
                        let hidden: [Int] = ResultFold.below(bottoms, height: geo.size.height)
                        if hidden != below { below = hidden }
                    }
                    .overlay(alignment: .bottom) {
                        if !big, let next = below.first {
                            moreButton { change { reader.scrollTo(below.count == all.count ? Self.listPlace : Self.rowPlace(next), anchor: .top) } }
                        }
                    }
                    .onChange(of: geo.size.width, initial: true) { _, width in pageWidth = width }
                    .onChange(of: jumps) { _, _ in
                        change { reader.scrollTo(Self.photoPlace, anchor: .top) }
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
        // Die Frage gehört zu dem Foto, auf dem die Sache steht.
        .onChange(of: shownTwin, initial: true) { _, open in
            if let open, let number = PhotoFiling.spot(of: analysis.items[open], photos: images.count) { shownPhoto = number }
        }
        .sheet(item: $detail) { shown in
            ResultDetailSheet(number: shown.id + 1, entry: item(shown.id), isCountConfirmed: counts[shown.id] != nil,
                              count: countBinding(shown.id)) { detail = nil }
        }
    }

    private static var space: String { "result.scroll" }
    private static var photoPlace: String { "result.photo" }
    private static var listPlace: String { "result.list" }
    private static func rowPlace(_ index: Int) -> String { "result.row.\(index)" }

    /// „Noch 3 Sachen“; steht bei einer offenen Frage noch keine Sache im Bild, zählt „Noch 7“ falsch: dann „Alle 7 Sachen zeigen“.
    private var belowTitle: String {
        below.count == all.count ? T("result.below.all", below.count) : T("result.below", below.count)
    }

    /// Solange unter einer offenen Frage noch keine Sache zu sehen ist, steht die Anzahl in derselben Zeile wie „Alle 8 Sachen zeigen“.
    /// „Alle auswählen“ steht gleich darunter über der Liste.
    private var belowPicked: String? {
        guard shownTwin != nil, below.count == all.count else { return nil }
        let picked: Int = pick.selected.count
        return picked == 0 ? T("result.picked.none") : T("result.picked", picked)
    }

    private var moreLine: some View {
        HStack(spacing: 6) {
            Text(belowTitle).lineLimit(1).minimumScaleFactor(0.7)
            Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Tone.line)
    }

    private func joinedLine(_ picked: String) -> some View {
        HStack(spacing: 6) {
            Text(picked).foregroundStyle(Tone.mute)
            Spacer(minLength: 12)
            Text(belowTitle).fontWeight(.semibold).foregroundStyle(Tone.line)
            Image(systemName: "chevron.down").fontWeight(.semibold).imageScale(.small).foregroundStyle(Tone.line).accessibilityHidden(true)
        }
        .lineLimit(1)
    }

    /// Was unter der Fußzeile liegt, ist angekündigt und mit einem Tippen da.
    private func moreButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Group {
                if let picked = belowPicked {
                    ViewThatFits(in: .horizontal) {
                        joinedLine(picked).font(.subheadline)
                        joinedLine(picked).font(.footnote)
                        moreLine
                    }
                } else {
                    moreLine
                }
            }
            .padding(.horizontal, PageGrid.side)
            .frame(maxWidth: .infinity)
            .frame(height: ResultFold.hint)
            .background(Tone.page)
            .overlay(alignment: .top) { Rule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("result.below")
    }

    private func page(_ size: CGSize) -> some View {
        ResultStack(fold: big ? nil : size.height, shapes: shapes) {
            head
            if big { honest.padding(.horizontal, PageGrid.side).padding(.bottom, 14) }
            photo
                .id(Self.photoPlace)
                .layoutValue(key: ResultPartKey.self, value: .photo)
            if let open = shownTwin {
                question(open, ResultFold.twinPicture(page: size))
                    .padding(.horizontal, PageGrid.side)
                    .padding(.top, 12)
                    .padding(.bottom, 10)
                    .layoutValue(key: ResultPartKey.self, value: .question)
            }
            listHead
                .id(Self.listPlace)
                .layoutValue(key: ResultPartKey.self, value: .row)
            ForEach(answeredTwins, id: \.self) { index in
                question(index, 0)
                    .padding(.horizontal, PageGrid.side)
                    .padding(.top, 4)
                    .layoutValue(key: ResultPartKey.self, value: .row)
            }
            ForEach(all, id: \.self) { index in
                row(index, width: size.width)
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(key: ResultRowBottoms.self, value: [index: proxy.frame(in: .named(Self.space)).maxY])
                        }
                    }
                    .id(Self.rowPlace(index))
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

    /// Immer nur eine Frage auf einmal; die übrigen sind in der Liste markiert.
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
        VStack(alignment: .leading, spacing: 0) {
            // In sehr großer Schrift verdeckte das Schild das Foto.
            if isDemo, big { Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true) }
            sumLine
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.bottom, 6)
    }

    /// Über der Liste, zu der beides gehört: wie viele ausgewählt sind und „Alle auswählen“.
    private var listHead: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        let picked: Int = pick.selected.count
        return layout {
            Text(picked == 0 ? T("result.title", analysis.items.count) : T("result.picked", picked))
                .font(.subheadline).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
            if !big { Spacer(minLength: 0) }
            if analysis.items.count > 1 { allButton }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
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
        // Die Frage selbst steht unter dem Foto, nicht noch einmal hier.
        return all.contains { pick.isOpen($0) } ? T("result.picked.none") : T("twin.listed")
    }

    // MARK: Foto

    private var shapes: [ResultFold.Shape] {
        images.indices.map { number in
            let spots: [CGPoint] = marked.compactMap { spot($0, photo: number) }
            return ResultFold.Shape(image: images[number].size, spots: spots)
        }
    }

    /// Nummern auf dem Foto: alle, bei einer offenen Frage nur die, um die es geht.
    private var marked: [Int] {
        guard let open = shownTwin else { return all }
        if case .suggested(let first) = pick.twins[open] { return [first, open] }
        return [open]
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
        }
    }

    /// Das Schild steht in der ersten Ecke ohne Nummer. Auf einem flachen Foto (iPhone SE), und wenn der ganze Satz nirgends frei steht,
    /// heißt es nur „Beispiel“.
    private func demoTag(_ number: Int, drawn: CGRect, area: CGSize) -> some View {
        let size: CGFloat = markSize(area.width)
        let points: [CGPoint] = marked.compactMap { place($0, photo: number, drawn: drawn, area: area) }
        let marks: [CGRect] = points.map { CGRect(x: $0.x - size / 2, y: $0.y - size / 2, width: size, height: size) }
        let texts: [String] = ResultFold.isShortTag(area.height) ? [T("result.demo.short")] : [T("result.demo"), T("result.demo.short")]
        let found = ResultFold.tag(texts.map(Self.tagSize), marks: marks, dots: images.count > 1, in: area)
        return Text(texts[found.text]).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink)
            .lineLimit(1)
            .frame(width: found.frame.width, height: found.frame.height)
            .background(Tone.page, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .position(x: found.frame.midX, y: found.frame.midY)
            .allowsHitTesting(false)
            .accessibilityLabel(T("result.demo"))
    }

    private static func tagSize(_ text: String) -> CGSize {
        let font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .footnote).pointSize, weight: .semibold)
        let raw: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        return CGSize(width: (raw * 1.04).rounded(.up) + 16, height: font.lineHeight.rounded(.up) + 4)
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
                // Unter den Nummern: Auch ohne freie Ecke verdeckt das Schild keine.
                if isDemo, !big { demoTag(number, drawn: drawn, area: area) }
                ForEach(marked, id: \.self) { index in
                    if let point = place(index, photo: number, drawn: drawn, area: area) {
                        Button { toggle(index) } label: {
                            NumberMark(number: index + 1, isOn: pick.selected.contains(index), onPhoto: true, fixed: markSize(area.width))
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(PressDim())
                        .position(point)
                        // Vorgelesen und bedient wird dieselbe Sache in der Liste.
                        .accessibilityHidden(true)
                    }
                }
            }
            .frame(width: area.width, height: area.height)
            .clipped()
        }
    }

    /// Auf dem kleinen iPhone ist das Foto flach: Kleinere Nummern verdecken weniger davon. Die Tippfläche bleibt 44 Punkt.
    private func markSize(_ width: CGFloat) -> CGFloat {
        if shownTwin != nil { return ResultFold.askedMark }
        let isSmall: Bool = width < 390
        return isSmall ? 23 : 28
    }

    private func place(_ index: Int, photo: Int, drawn: CGRect, area: CGSize) -> CGPoint? {
        guard let found = spot(index, photo: photo), area.width > 40, area.height > 40 else { return nil }
        let x: CGFloat = drawn.minX + found.x * drawn.width
        var y: CGFloat = drawn.minY + found.y * drawn.height
        guard x >= 0, y >= 0, x <= area.width, y <= area.height else { return nil }
        if shownTwin != nil {
            // Bei der Frage zeigt die Nummer nur, wo die Sache steht: auf ihrer oberen Kante, damit sie frei zu sehen ist. Steht sie allein auf einem von
            // mehreren Fotos, braucht sie keine.
            let entry: DetectedItem = analysis.items[index]
            if images.count > 1, PhotoFiling.isAlone(entry, in: analysis.items, photos: images.count) { return nil }
            y -= ResultFold.lift(share: entry.twinShare(photo: images[photo].size), drawn: drawn.size)
        }
        // Am Rand bleibt die Nummer ganz im Bild.
        return CGPoint(x: min(max(x, 20), area.width - 20), y: min(max(y, 20), area.height - 20))
    }

    // MARK: Liste

    /// „Bücher“: In der Liste steht der Kern des Namens, der volle unter „Anzahl und Einzelheiten“.
    private func coreName(_ index: Int) -> String {
        let start: String = analysis.items[index].name.split(separator: ",").first.map(String.init) ?? ""
        let trimmed: String = start.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? T("item.unnamed") : trimmed
    }

    /// „etwa 2 × Bücherregal“; nach dem Bestätigen ohne „etwa“.
    private func rowTitle(_ index: Int) -> String {
        let count: Int = item(index).count
        guard count > 1 else { return coreName(index) }
        return counts[index] == nil ? T("qty.about", "\(count)", coreName(index)) : "\(count)\u{00A0}× \(coreName(index))"
    }

    /// Nach Anzahl oder Größe wird erst gefragt, wenn die Sache in die Liste soll.
    private func ask(_ index: Int) -> String? {
        guard pick.selected.contains(index) else { return nil }
        return item(index).concreteQuestion(countConfirmed: counts[index] != nil)
    }

    /// „160–280 € zusammen“: Bei mehreren Stücken gilt der Betrag für alle.
    private func price(_ index: Int) -> String {
        if pick.same.contains(index), !pick.isOpen(index) { return T("twin.same") }
        let entry: DetectedItem = item(index)
        return entry.range.isZero ? T("source.none") : entry.forAll(entry.range.compact(approximate: true))
    }

    private func state(_ index: Int) -> ResultCheck.Mark {
        if pick.isOpen(index) { return .ask }
        if pick.same.contains(index) { return .same }
        return pick.selected.contains(index) ? .on : .off
    }

    private func row(_ index: Int, width: CGFloat) -> some View {
        Group {
            if big { bigRow(index) } else { smallRow(index, width) }
        }
        .padding(.horizontal, PageGrid.side)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { if index > 0 { Rule().padding(.horizontal, PageGrid.side) } }
    }

    private func toggleButton<Content: View>(_ index: Int, @ViewBuilder _ content: () -> Content) -> some View {
        let inner = content()
        return Button { toggle(index) } label: { inner.contentShape(Rectangle()) }
            .buttonStyle(PressDim())
            .accessibilityLabel(spoken(index))
            .accessibilityAddTraits(pick.selected.contains(index) ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("result.item.\(index + 1)")
    }

    /// Größte Schrift: Der Name bekommt die ganze Breite, damit kein Wort zerbricht.
    private func bigRow(_ index: Int) -> some View {
        let mark: ResultCheck.Mark = state(index)
        return VStack(alignment: .leading, spacing: 0) {
            toggleButton(index) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 12) {
                        NumberMark(number: index + 1, isOn: mark == .on)
                        Spacer(minLength: 0)
                        ResultCheck(state: mark, size: 36)
                    }
                    WholeWordText(text: rowTitle(index), margin: PageGrid.side).foregroundStyle(Tone.ink)
                    WholeWordText(text: price(index), style: .subheadline, margin: PageGrid.side).foregroundStyle(Tone.mute)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
            }
            if let ask = self.ask(index) {
                askButton(ask, index) {
                    askLabel(ask)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background { askShape(22) }
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
            }
        }
        .padding(.vertical, 6)
    }

    /// Nummer, Name mit Preis darunter, rechts der Haken. Die Rückfrage steht vor dem Haken und macht die Zeile nicht höher;
    /// nur wo der Platz dafür fehlt, steht sie unter dem Preis.
    private func smallRow(_ index: Int, _ width: CGFloat) -> some View {
        let sizes = ResultRow(width: width, typeSize: typeSize)
        let name: String = rowTitle(index)
        let ask: String? = self.ask(index)
        let scale: CGFloat? = ask.flatMap { sizes.scale(name: name, price: price(index), ask: $0) }
        let isBeside: Bool = scale != nil
        return VStack(alignment: .leading, spacing: 0) {
            toggleButton(index) { rowLabel(index, name, sizes, scale: scale, taken: isBeside ? sizes.taken(ask ?? "") : 0) }
                .overlay(alignment: .trailing) {
                    if let ask, isBeside {
                        smallAsk(ask, index).padding(.trailing, ResultRow.check + sizes.askGap)
                    }
                }
            if let ask, !isBeside {
                smallAsk(ask, index).padding(.leading, sizes.textStart).padding(.bottom, 4)
            }
        }
    }

    private func rowLabel(_ index: Int, _ name: String, _ sizes: ResultRow, scale: CGFloat?, taken: CGFloat) -> some View {
        let mark: ResultCheck.Mark = state(index)
        let wanted: CGFloat = sizes.points
        let free: CGFloat = WholeWords.size(name, wanted: wanted, width: sizes.textWidth, weight: .semibold)
        let points: CGFloat = scale.map { wanted * $0 } ?? free
        return HStack(spacing: ResultRow.gap) {
            NumberMark(number: index + 1, isOn: mark == .on, fixed: sizes.mark)
            VStack(alignment: .leading, spacing: 0) {
                Text(name).font(.system(size: points, weight: .semibold)).foregroundStyle(Tone.ink)
                    .lineLimit(scale == nil ? nil : 1)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: sizes.textLine, alignment: .leading)
                Text(price(index)).font(.system(size: wanted * (scale ?? 1))).foregroundStyle(Tone.mute)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(minHeight: sizes.textLine, alignment: .leading)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.trailing, taken)
            ResultCheck(state: mark, size: ResultRow.check)
        }
        .padding(.vertical, sizes.air)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private func smallAsk(_ ask: String, _ index: Int) -> some View {
        askButton(ask, index) {
            askLabel(ask)
                .lineLimit(1).minimumScaleFactor(0.75)
                .padding(.horizontal, ResultRow.askInset)
                .padding(.vertical, 5)
                .background { askShape(16) }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
    }

    private func askLabel(_ ask: String) -> some View {
        Text(ask).font(.footnote.weight(.semibold)).foregroundStyle(Tone.line).multilineTextAlignment(.leading)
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
            .accessibilityLabel("\(rowTitle(index)): \(ask)")
            .accessibilityIdentifier("result.ask.\(index + 1)")
    }

    private func spoken(_ index: Int) -> String {
        let entry: DetectedItem = item(index)
        let value: String = entry.range.isZero ? T("value.none") : entry.forAll(T("value.estimated", entry.range.headline(approximate: true)))
        let base: String = "\(T("twin.above", "\(index + 1)")), \(fullTitle(index)), \(value)"
        switch state(index) {
        case .ask: return "\(base), \(T("twin.ask"))"
        case .same: return "\(base), \(T("twin.same.done"))"
        case .on, .off: return base
        }
    }

    private func fullTitle(_ index: Int) -> String { item(index).fullTitle(isCountConfirmed: counts[index] != nil) }

    // MARK: Hinweis und Hauptknopf

    /// Minimal enger gesetzt, damit der deutsche Satz auf dem Air in zwei Zeilen passt; wo er dafür kleiner werden muss, steht er dunkler.
    private var honest: some View {
        let text: String = T("result.honest")
        let fit: ResultHint = big ? .normal : ResultHint.fitting(text, size: honestSize, width: pageWidth - 2 * PageGrid.side)
        return Text(text).font(.system(size: honestSize * fit.factor)).kerning(fit.kerning)
            .foregroundStyle(fit == .normal ? Tone.mute : Tone.ink)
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

    /// „160–280 € zusammen“: `range` gilt für alle Stücke; bei einem einzelnen bleibt der Betrag allein.
    func forAll(_ amount: String) -> String { count > 1 ? T("value.together", amount) : amount }

    /// Wie `checkQuestion`, aber bei der Größe mit dem Maß, um das es geht: „Größe 160 × 230 cm?“. Die Anzahl steht schon vor dem Namen.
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
        entry.range.isZero ? T("value.none") : entry.forAll(T("value.estimated", entry.range.headline(approximate: true)))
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

/// Haken-Kreis in der Liste. Jeder Zustand hat ein eigenes Zeichen, nicht nur eine Farbe.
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

/// Summe der ausgewählten Sachen: addiert genau die Spannen, die in der Liste stehen, wie später die Raumsumme (`Totals`).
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

/// Satz des Hinweises über dem Hauptknopf: so groß, dass er in zwei Zeilen passt, aber nie kleiner als 12,5 Punkt.
struct ResultHint: Equatable {
    let factor: CGFloat
    let kerning: CGFloat

    static let normal = ResultHint(factor: 1, kerning: -0.15)
    private static let tighter: [ResultHint] = [ResultHint(factor: 13 / 14, kerning: -0.25), ResultHint(factor: 12.5 / 14, kerning: -0.3)]

    /// Passt er auch kleiner nicht in zwei Zeilen, bleibt er in voller Größe und wird höher.
    static func fitting(_ text: String, size: CGFloat, width: CGFloat) -> ResultHint {
        guard width > 0 else { return .normal }
        let all: [ResultHint] = [.normal] + tighter
        return all.first { $0.lines(text, size: size, width: width) <= 2 } ?? .normal
    }

    func lines(_ text: String, size: CGFloat, width: CGFloat) -> Int {
        let font = UIFont.systemFont(ofSize: size * factor)
        let room = CGSize(width: width - 2, height: .greatestFiniteMagnitude)
        let marks: [NSAttributedString.Key: Any] = [.font: font, .kern: kerning]
        let box: CGRect = (text as NSString).boundingRect(with: room, options: [.usesLineFragmentOrigin], attributes: marks, context: nil)
        return Int((box.height / font.lineHeight).rounded())
    }
}

/// Maße einer Zeile der Liste.
struct ResultRow {
    static let gap: CGFloat = 8
    static let check: CGFloat = 24
    static let askInset: CGFloat = 10
    /// Kleiner werden Name und Preis neben einer Rückfrage nicht.
    static let least: CGFloat = 0.86

    let width: CGFloat
    /// Schriftgröße und Zeilenhöhe von Name und Preis.
    let points: CGFloat
    let textLine: CGFloat
    private let askFont: UIFont

    init(width: CGFloat, typeSize: DynamicTypeSize) {
        self.width = width
        points = WholeWords.points(.subheadline, typeSize)
        let traits: UITraitCollection = WholeWords.traits(typeSize)
        textLine = UIFont.preferredFont(forTextStyle: .subheadline, compatibleWith: traits).lineHeight.rounded(.up)
        let small: CGFloat = UIFont.preferredFont(forTextStyle: .footnote, compatibleWith: traits).pointSize
        askFont = UIFont.systemFont(ofSize: small, weight: .semibold)
    }

    /// Luft oben und unten: auf großen iPhones mehr, auf kleineren so, dass keine Sache aus dem ersten Bild fällt.
    var air: CGFloat { width >= 410 ? 8 : 6 }
    /// Luft links und rechts der Rückfrage.
    var askGap: CGFloat { width >= 390 ? 12 : Self.gap }
    var mark: CGFloat { min(textLine + 8, 36) }
    var textStart: CGFloat { mark + Self.gap }
    /// Höhe einer Zeile, deren Name in eine Zeile passt.
    var height: CGFloat { max(44, 2 * textLine + 2 * air) }
    /// Platz zwischen Nummer und Haken.
    var textWidth: CGFloat { width - 2 * PageGrid.side - mark - Self.check - 2 * Self.gap }

    func askWidth(_ ask: String) -> CGFloat { (Self.measure(ask, askFont) * 1.03).rounded(.up) + 2 * Self.askInset }

    /// Was die Rückfrage samt Luft dem Text nimmt; ein Abstand zum Haken ist in `textWidth` schon abgezogen.
    func taken(_ ask: String) -> CGFloat { askWidth(ask) + 2 * askGap - Self.gap }

    /// So weit müssen Name und Preis schrumpfen (höchstens 1), damit die Rückfrage daneben passt; nil, wenn das zu klein würde.
    func scale(name: String, price: String, ask: String) -> CGFloat? {
        let room: CGFloat = textWidth - taken(ask)
        let wideName: CGFloat = Self.measure(name, UIFont.systemFont(ofSize: points, weight: .semibold))
        let widePrice: CGFloat = Self.measure(price, UIFont.systemFont(ofSize: points))
        let widest: CGFloat = max(wideName, widePrice, 1) * 1.03
        let scale: CGFloat = min(1, room / widest)
        return scale >= Self.least ? scale : nil
    }

    private static func measure(_ text: String, _ font: UIFont) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: font]).width
    }
}

/// Unterkante jeder Sache in der Liste, gemessen im sichtbaren Ausschnitt.
struct ResultRowBottoms: PreferenceKey {
    static let defaultValue: [Int: CGFloat] = [:]
    static func reduce(value: inout [Int: CGFloat], nextValue: () -> [Int: CGFloat]) {
        value.merge(nextValue()) { _, new in new }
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

    /// Bei einer offenen Frage zeigt das Foto nur, wo die Sache steht; verglichen wird mit den zwei Bildern darunter.
    static func leastAsking(width: CGFloat) -> CGFloat { width * 0.22 }
    static func mostAsking(width: CGFloat) -> CGFloat { width * 0.5 }

    /// So weit steht die Nummer bei der Frage über der Mitte der Sache: auf ihrer oberen Kante, halb auf der Lehne. Nie frei darüber, sonst
    /// scheint sie die Wand zu meinen. `share` ist der Ausschnitt, der die Sache mit etwas Luft ganz zeigt.
    static func lift(share: CGFloat, drawn: CGSize) -> CGFloat { min(drawn.width, drawn.height) * share * 0.26 }
    /// Kleiner als sonst: Bei der Frage trägt das Foto nur diese Nummer.
    static let askedMark: CGFloat = 23

    /// Bei einer offenen Frage beginnt die Liste nicht halb unter den Antworten: Passt neben „2 Sachen ausgewählt“ keine ganze Sache mehr ins
    /// erste Bild, rückt alles darunter, und das Foto nimmt den Platz. `nil`: Die Liste beginnt schon im ersten Bild.
    static func photoAsking(_ photo: CGFloat, gap: CGFloat, rows: [CGFloat], width: CGFloat) -> CGFloat? {
        guard gap >= 0, rows.prefix(2).reduce(0, +) > gap else { return nil }
        return photo + min(gap, width * 0.12)
    }

    /// So flach ist das Foto, dass auf dem Schild darin nur „Beispiel“ steht.
    static func isShortTag(_ height: CGFloat) -> Bool { height < 150 }

    /// Lage des Schilds „Beispiel“: der erste Text, der in einer Ecke keine Nummer und keine Seitenpunkte berührt; Ecken in der Reihenfolge
    /// oben rechts, unten rechts, unten links, oben links. Ist keine frei, der kürzeste Text dort, wo er am wenigsten berührt.
    static func tag(_ sizes: [CGSize], marks: [CGRect], dots: Bool, in area: CGSize) -> (text: Int, frame: CGRect) {
        var blocked: [CGRect] = marks.map { $0.insetBy(dx: -2, dy: -2) }
        // Die Seitenpunkte mehrerer Fotos stehen unten in der Mitte.
        if dots { blocked.append(CGRect(x: area.width / 2 - 40, y: area.height - 36, width: 80, height: 36)) }
        var best: (text: Int, frame: CGRect) = (0, .zero)
        for (index, size) in sizes.enumerated() {
            let left: CGFloat = 12, right: CGFloat = area.width - 12 - size.width
            let top: CGFloat = 4, bottom: CGFloat = area.height - 4 - size.height
            let corners: [CGPoint] = [CGPoint(x: right, y: top), CGPoint(x: right, y: bottom), CGPoint(x: left, y: bottom), CGPoint(x: left, y: top)]
            var fewest: Int = Int.max
            for corner in corners {
                let frame = CGRect(origin: corner, size: size)
                let hits: Int = blocked.filter { $0.intersects(frame) }.count
                if hits == 0 { return (index, frame) }
                if hits < fewest {
                    fewest = hits
                    best = (index, frame)
                }
            }
        }
        return best
    }

    /// Zwischen den zwei Bildern; genauso weit stehen die Antworten darunter auseinander.
    static let twinGap: CGFloat = 10

    /// Höhe der zwei Bilder zum Vergleichen: auf hohen iPhones quer im Verhältnis 1 zu 0,7, auf kleinen flacher, damit beide Antworten
    /// ins erste Bild passen.
    static func twinPicture(page: CGSize) -> CGFloat {
        let half: CGFloat = max(0, page.width - 2 * PageGrid.side - twinGap) / 2
        let free: CGFloat = page.height * 0.25 - 22
        return min(half * 0.7, max(72, free))
    }

    /// Höhe der Zeile „Noch 3 Sachen“ am unteren Rand.
    static let hint: CGFloat = 44

    /// Sachen, die unter dem Bildrand oder unter der Zeile „Noch … Sachen“ liegen. Ist die letzte ganz zu sehen, liegt nichts mehr darunter.
    static func below(_ bottoms: [Int: CGFloat], height: CGFloat) -> [Int] {
        guard let last = bottoms.values.max(), last > height + 1 else { return [] }
        return bottoms.filter { $0.value > height - hint + 1 }.keys.sorted()
    }

    /// Erstes Bild: Passt alles, bekommt das Foto den Rest. Sonst bleibt unten Platz für die Zeile „Noch … Sachen“,
    /// und eine offene Frage steht allein unter dem Foto.
    static func first(room: CGFloat, question: CGFloat?, rows: [CGFloat], least: CGFloat, most: CGFloat) -> (photo: CGFloat, isCut: Bool) {
        let edge: CGFloat = 6
        let all: CGFloat = rows.reduce(question ?? 0, +)
        if all + least <= room - edge { return (min(room - edge - all, most), false) }
        let parts: [CGFloat] = question.map { [$0] } ?? rows
        return (height(room: room - hint, rows: parts, least: least, most: most), true)
    }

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
enum ResultPart { case photo, question, row, other }

struct ResultPartKey: LayoutValueKey {
    static let defaultValue: ResultPart = .other
}

/// Senkrechte Seite, deren Foto so hoch wird, dass das erste Bild mit einer ganzen Zeile endet. Was die Unterkante trotzdem
/// anschneiden würde, beginnt darunter (wie `FoldStack`).
struct ResultStack: Layout {
    /// Höhe des ersten Bildes; nil = einfach untereinander.
    var fold: CGFloat?
    var shapes: [ResultFold.Shape]

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (tops: [CGFloat], heights: [CGFloat], total: CGFloat) {
        let maxGap: CGFloat = 96
        var heights: [CGFloat] = []
        var rows: [CGFloat] = []
        var question: CGFloat?
        var above: CGFloat = 0
        for subview in subviews {
            let part: ResultPart = subview[ResultPartKey.self]
            let height: CGFloat = part == .photo ? 0 : subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            heights.append(height)
            if part == .row { rows.append(height) }
            if part == .question { question = height }
            if part == .other, rows.isEmpty { above += height }
        }
        let isAsking: Bool = question != nil && fold != nil
        let least: CGFloat = isAsking ? ResultFold.leastAsking(width: width) : ResultFold.least(shapes, width: width)
        let most: CGFloat = isAsking ? ResultFold.mostAsking(width: width) : ResultFold.most(width: width)
        var photo: CGFloat = least
        /// Ende des ersten Bildes: der untere Rand oder die Oberkante der Zeile „Noch … Sachen“.
        var end: CGFloat?
        /// Die Liste beginnt erst unter dem ersten Bild.
        var startsBelow = false
        if let fold {
            let first = ResultFold.first(room: fold - above, question: question, rows: rows, least: least, most: most)
            photo = first.photo
            end = first.isCut ? fold - ResultFold.hint : fold
            if isAsking, first.isCut, let question {
                let gap: CGFloat = fold - ResultFold.hint - above - first.photo - question
                if let larger = ResultFold.photoAsking(first.photo, gap: gap, rows: rows, width: width) {
                    photo = larger
                    startsBelow = true
                }
            }
        }
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let isPhoto: Bool = subview[ResultPartKey.self] == .photo
            if isPhoto { heights[index] = photo }
            if startsBelow, let end, subview[ResultPartKey.self] == .row, y < end { y = end }
            let bottom: CGFloat = y + heights[index]
            if let end, !isPhoto, heights[index] > 0, y < end, bottom > end + 0.5, end - y <= maxGap { y = end }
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
