import SwiftUI
import PhotoCore

/// Ergebnis nach dem Foto in der neuen Gestaltung (`LookVariant.bold`): im Kopf nur Raum, „Alle auswählen“ und Schließen, dann das Foto mit Marken
/// zum Antippen, darunter je Sache eine Zeile mit ihrem Bild aus dem Foto. Ob etwas schon in der Liste steht, ist vorher geklärt
/// (`TwinQuestionPage`). Nach Anzahl oder Größe fragt Habgut erst, wenn die Sache ausgewählt ist. Der Hinweis zur Schätzung steht fest über dem
/// Hauptknopf, die Summe der ausgewählten Sachen darin.
struct ResultPickPage<RoomMenu: View, Answered: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .subheadline) private var honestSize: CGFloat = 14

    let images: [UIImage]
    let analysis: InventoryAnalysis
    let isDemo: Bool
    @Binding var pick: ResultPick
    @Binding var counts: [Int: Int]
    @Binding var detail: ResultDetail?
    /// Raum in der gewünschten Schrift.
    let roomMenu: (Font) -> RoomMenu
    /// Die Antwort auf „Ist das zweimal dieselbe Sache?“, zum Ändern.
    let answered: (Int) -> Answered
    let onSave: () -> Void
    let onClose: () -> Void
    let onRetake: () -> Void

    @State private var shownPhoto = 0
    /// Sachen, die noch unter dem Bildrand liegen.
    @State private var below: [Int] = []
    @State private var pageWidth: CGFloat = 0
    /// Ausschnitt je Sache für ihre Zeile.
    @State private var pictures: [Int: UIImage] = [:]
    /// Gerade angetippt: Marke und Zeile heben sich kurz hervor.
    @State private var lit: Int?
    @State private var taps = 0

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
                            moreButton { change { reader.scrollTo(Self.rowPlace(next), anchor: .top) } }
                        }
                    }
                    .onChange(of: geo.size.width, initial: true) { _, width in pageWidth = width }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .bottomAction(isShown: !big, line: true) {
            VStack(spacing: 6) {
                honest
                withoutValue
                saveButton
            }
        }
        .task { await cutPictures() }
        .task(id: taps) { await fade() }
        .sheet(item: $detail) { shown in
            ResultDetailSheet(picture: pictures[shown.id], entry: item(shown.id), isCountConfirmed: counts[shown.id] != nil,
                              count: countBinding(shown.id)) { detail = nil }
        }
    }

    private static var space: String { "result.scroll" }
    private static func rowPlace(_ index: Int) -> String { "result.row.\(index)" }

    /// „Noch 3 Sachen“; ist noch keine im Bild, „Alle 7 Sachen zeigen“.
    private var belowTitle: String {
        below.count == all.count ? T("result.below.all", below.count) : T("result.below", below.count)
    }

    /// Was unter der Fußzeile liegt, ist angekündigt und mit einem Tippen da.
    private func moreButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(belowTitle).lineLimit(1).minimumScaleFactor(0.7)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Tone.line)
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
            if big { bigHead }
            photo
                .layoutValue(key: ResultPartKey.self, value: .photo)
            ForEach(answeredTwins, id: \.self) { index in
                answered(index)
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
            if big { bigSave }
            notes
            details
            retake
        }
    }

    private var answeredTwins: [Int] { all.filter { pick.twins[$0] != nil && !pick.isOpen($0) } }

    // MARK: Oben

    /// Passt „Alle auswählen“ nicht neben den Raum, wird der Raum etwas kleiner; reicht auch das nicht, steht es darunter.
    private var topBar: some View {
        Group {
            if big || analysis.items.count < 2 {
                HStack(spacing: 12) {
                    roomMenu(.title2.weight(.semibold))
                    Spacer(minLength: 0)
                    closeButton
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    barLine(.title2.weight(.semibold))
                    barLine(.title3.weight(.semibold))
                    VStack(alignment: .trailing, spacing: 0) {
                        HStack(spacing: 12) {
                            roomMenu(.title3.weight(.semibold))
                            Spacer(minLength: 0)
                            closeButton
                        }
                        allButton
                    }
                }
            }
        }
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 4)
        .padding(.bottom, 6)
        .background(Tone.page)
    }

    private func barLine(_ font: Font) -> some View {
        HStack(spacing: 8) {
            roomMenu(font)
            Spacer(minLength: 0)
            allButton
            closeButton
        }
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
            .accessibilityIdentifier("result.close")
    }

    /// Größte Schrift: Hinweis, Beispiel und „Alle auswählen“ rollen mit.
    private var bigHead: some View {
        VStack(alignment: .leading, spacing: 8) {
            honest
            // In sehr großer Schrift verdeckte das Schild das Foto.
            if isDemo { Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true) }
            if analysis.items.count > 1 { allButton }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.bottom, 10)
    }

    private var allButton: some View {
        Button {
            Haptics.tick()
            change { pick.toggleAll() }
        } label: {
            // Immer so breit wie der längere der beiden Texte: Beim Umschalten springt nichts.
            ZStack(alignment: big ? .leading : .trailing) {
                Text(T("result.pick.all")).opacity(pick.hasAll ? 0 : 1)
                Text(T("result.pick.clear")).opacity(pick.hasAll ? 1 : 0)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(pick.free.isEmpty ? Tone.mute : Tone.line)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .disabled(pick.free.isEmpty)
        .fixedSize(horizontal: !big, vertical: true)
        .accessibilityLabel(pick.hasAll ? T("result.pick.clear") : T("result.pick.all"))
        .accessibilityIdentifier("result.all")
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
        }
    }

    /// „Beispiel, nicht aus deinem Foto“, immer der ganze Satz und wo es keine Marke verdeckt.
    private func demoTag(_ number: Int, drawn: CGRect, area: CGSize) -> some View {
        let size: CGFloat = markSize(area.width)
        let points: [CGPoint] = all.compactMap { place($0, photo: number, drawn: drawn, area: area) }
        let marks: [CGRect] = points.map { CGRect(x: $0.x - size / 2, y: $0.y - size / 2, width: size, height: size) }
        let text: String = T("result.demo")
        let frame: CGRect = ResultFold.tag(Self.tagSize(text, most: area.width - 24), marks: marks, dots: images.count > 1, in: area)
        return Text(text).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, 6)
            .frame(width: frame.width, height: frame.height)
            .background(Tone.page, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .position(x: frame.midX, y: frame.midY)
            .allowsHitTesting(false)
    }

    private static func tagSize(_ text: String, most: CGFloat) -> CGSize {
        let font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .footnote).pointSize, weight: .semibold)
        let raw: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        return CGSize(width: min((raw * 1.06).rounded(.up) + 12, most), height: font.lineHeight.rounded(.up) + 4)
    }

    @ViewBuilder private func onePhoto(_ number: Int, _ area: CGSize) -> some View {
        if images.indices.contains(number) {
            let drawn: CGRect = ResultFold.drawn(shapes[number], in: area)
            ZStack(alignment: .topLeading) {
                Image(uiImage: images[number]).resizable()
                    .frame(width: drawn.width, height: drawn.height)
                    .position(x: drawn.midX, y: drawn.midY)
                    .allowsHitTesting(false)
                    .accessibilityLabel(T("result.photo.marks"))
                if isDemo, !big { demoTag(number, drawn: drawn, area: area) }
                ForEach(all, id: \.self) { index in
                    if let point = place(index, photo: number, drawn: drawn, area: area) {
                        mark(index, size: markSize(area.width)).position(point)
                    }
                }
            }
            .frame(width: area.width, height: area.height)
            .clipped()
        }
    }

    private func mark(_ index: Int, size: CGFloat) -> some View {
        Button { toggle(index) } label: {
            PhotoMark(state: state(index), size: size, isLit: lit == index)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        // Vorgelesen und bedient wird dieselbe Sache in der Liste.
        .accessibilityHidden(true)
    }

    /// Auf dem kleinen iPhone ist das Foto flach: Kleinere Marken verdecken weniger davon. Die Tippfläche bleibt 44 Punkt.
    private func markSize(_ width: CGFloat) -> CGFloat { width < 390 ? 24 : 27 }

    private func place(_ index: Int, photo: Int, drawn: CGRect, area: CGSize) -> CGPoint? {
        guard let found = spot(index, photo: photo), area.width > 40, area.height > 40 else { return nil }
        let x: CGFloat = drawn.minX + found.x * drawn.width
        let y: CGFloat = drawn.minY + found.y * drawn.height
        guard x >= 0, y >= 0, x <= area.width, y <= area.height else { return nil }
        // Am Rand bleibt die Marke ganz im Bild.
        return CGPoint(x: min(max(x, 20), area.width - 20), y: min(max(y, 20), area.height - 20))
    }

    // MARK: Liste

    /// „etwa 2 × Bücherregal“; nach dem Bestätigen ohne „etwa“.
    private func rowTitle(_ index: Int) -> String {
        let entry: DetectedItem = item(index)
        guard entry.count > 1 else { return entry.coreName }
        return counts[index] == nil ? T("qty.about", "\(entry.count)", entry.coreName) : "\(entry.count)\u{00A0}× \(entry.coreName)"
    }

    /// Nach Anzahl oder Größe wird erst gefragt, wenn die Sache in die Liste soll.
    private func ask(_ index: Int) -> String? {
        guard pick.selected.contains(index) else { return nil }
        return item(index).concreteQuestion(countConfirmed: counts[index] != nil)
    }

    /// „160–280 € zusammen“: Bei mehreren Stücken gilt der Betrag für alle.
    private func price(_ index: Int) -> String {
        if pick.same.contains(index) { return T("twin.same") }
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
        .background(Tone.line.opacity(lit == index ? 0.14 : 0))
        .overlay(alignment: .top) { if big { Rule().padding(.horizontal, PageGrid.side) } }
    }

    private func toggleButton<Content: View>(_ index: Int, @ViewBuilder _ content: () -> Content) -> some View {
        let inner = content()
        return Button { toggle(index) } label: { inner.contentShape(Rectangle()) }
            .buttonStyle(PressDim())
            .accessibilityLabel(spoken(index))
            .accessibilityAddTraits(pick.selected.contains(index) ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("result.item.\(index + 1)")
    }

    private func picture(_ index: Int, _ size: CGSize) -> some View {
        let entry: DetectedItem = analysis.items[index]
        let isComing: Bool = pictures[index] == nil && source(entry) != nil
        return RowPicture(image: pictures[index], piece: entry.piece, size: size, isWaiting: isComing)
    }

    /// Größte Schrift: Der Name bekommt die ganze Breite, damit kein Wort zerbricht.
    private func bigRow(_ index: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            toggleButton(index) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 12) {
                        picture(index, CGSize(width: 96, height: 72))
                        Spacer(minLength: 0)
                        ResultCheck(state: state(index), size: 36)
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
                    Text(ask).font(.footnote.weight(.semibold)).foregroundStyle(Tone.line)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
            }
        }
        .padding(.vertical, 6)
    }

    /// Bild, Name mit Preis darunter, rechts der Haken. Die Rückfrage steht hinter dem Preis; nur wo der Platz dafür fehlt, darunter.
    /// Sie ist ein eigener Knopf: Er liegt als zweite, gleich gesetzte Schicht über der Zeile, damit er genau auf seinem Platz sitzt.
    private func smallRow(_ index: Int, _ width: CGFloat) -> some View {
        let sizes = ResultRow(width: width, typeSize: typeSize)
        let ask: String? = self.ask(index)
        return toggleButton(index) { rowLayer(index, sizes, ask: ask, isQuestion: false) }
            .overlay {
                if ask != nil { rowLayer(index, sizes, ask: ask, isQuestion: true) }
            }
    }

    private func rowLayer(_ index: Int, _ sizes: ResultRow, ask: String?, isQuestion: Bool) -> some View {
        HStack(spacing: ResultRow.gap) {
            if isQuestion {
                Color.clear.frame(width: ResultRow.picture.width, height: ResultRow.picture.height).allowsHitTesting(false)
            } else {
                picture(index, ResultRow.picture)
            }
            rowText(index, sizes, ask: ask, isQuestion: isQuestion)
                .frame(maxWidth: .infinity, alignment: .leading)
            if isQuestion {
                Color.clear.frame(width: ResultRow.check, height: ResultRow.check).allowsHitTesting(false)
            } else {
                ResultCheck(state: state(index), size: ResultRow.check)
            }
        }
        .padding(.vertical, sizes.air)
        .frame(maxWidth: .infinity, minHeight: sizes.height, alignment: .leading)
    }

    private func rowText(_ index: Int, _ sizes: ResultRow, ask: String?, isQuestion: Bool) -> some View {
        let name: String = rowTitle(index)
        let points: CGFloat = WholeWords.size(name, wanted: sizes.points, width: sizes.textWidth, weight: .semibold)
        return VStack(alignment: .leading, spacing: 0) {
            Text(name).font(.system(size: points, weight: .semibold)).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(isQuestion ? 0 : 1)
                .accessibilityHidden(isQuestion)
            secondLine(index, sizes, ask: ask, isQuestion: isQuestion)
        }
        .multilineTextAlignment(.leading)
    }

    /// Preis und Rückfrage; in jeder der zwei Schichten ist nur der eigene Teil zu sehen.
    private func secondLine(_ index: Int, _ sizes: ResultRow, ask: String?, isQuestion: Bool) -> some View {
        let amount: String = price(index)
        let fit: CGFloat? = ask.flatMap { sizes.scale(price: amount, ask: $0) }
        let points: CGFloat = sizes.pricePoints * (fit ?? 1)
        let isBeside: Bool = fit != nil
        let layout = isBeside ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
        return layout {
            Group {
                Text(amount).lineLimit(1).minimumScaleFactor(0.7)
                if isBeside { Text(verbatim: "·").padding(.horizontal, ResultRow.dot) }
            }
            .font(.system(size: points))
            .foregroundStyle(Tone.mute)
            .opacity(isQuestion ? 0 : 1)
            .accessibilityHidden(isQuestion)
            if let ask {
                if isQuestion { smallAsk(ask, index, points) } else { askText(ask, points).opacity(0).accessibilityHidden(true) }
            }
        }
    }

    private func askText(_ ask: String, _ points: CGFloat) -> some View {
        Text(ask).font(.system(size: points, weight: .semibold)).foregroundStyle(Tone.line)
            .lineLimit(1).minimumScaleFactor(0.7)
    }

    /// Die Tippfläche ragt über den Text hinaus: 44 Punkt hoch.
    private func smallAsk(_ ask: String, _ index: Int, _ points: CGFloat) -> some View {
        askButton(ask, index) {
            askText(ask, points).contentShape(Rectangle().inset(by: -13))
        }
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
        let base: String = "\(fullTitle(index)), \(value)"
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

    private var sum: ResultSum { ResultSum(all.map { item($0) }, selected: pick.selected) }

    /// Nur wenn in der Summe etwas fehlt.
    @ViewBuilder private var withoutValue: some View {
        if sum.withoutValue > 0, sum.number != nil {
            Text(T("result.pick.novalue", sum.withoutValue)).font(.subheadline).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Alles war schon in der Liste: Das neue Foto des Raums lässt sich trotzdem behalten.
    private var keepsPhotoOnly: Bool { pick.selected.isEmpty && !pick.same.isEmpty }

    private var saveTitle: String {
        if keepsPhotoOnly { return T("result.save.photo") }
        if pick.selected.isEmpty { return T("result.picked.none") }
        return T("result.take", pick.selected.count)
    }

    /// Die Summe; ohne Auswahl nie „0 €“, sondern was jetzt zu tun ist.
    private var saveDetail: String? {
        if keepsPhotoOnly { return nil }
        if pick.selected.isEmpty { return T("result.save.none") }
        return sum.number ?? T("value.none")
    }

    private var saveButton: some View {
        Button(action: onSave) { saveLabel }
            .buttonStyle(MainButton())
            .disabled(pick.selected.isEmpty && !keepsPhotoOnly)
            .accessibilityIdentifier("result.save")
    }

    /// „2 Sachen übernehmen · 1.060–1.680 €“; was nicht in eine Zeile passt, steht in zweien statt in kleiner Schrift. Immer gleich hoch, damit die
    /// Liste beim Anhaken nicht springt.
    private var saveLabel: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) {
                Text(saveTitle).lineLimit(1)
                if let saveDetail {
                    Text(verbatim: "·").accessibilityHidden(true)
                    Text(saveDetail).monospacedDigit().lineLimit(1)
                }
            }
            VStack(spacing: 0) {
                Text(saveTitle)
                if let saveDetail { Text(saveDetail).monospacedDigit() }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(minHeight: 42)
    }

    private var bigSave: some View {
        VStack(alignment: .leading, spacing: 8) {
            withoutValue
            saveButton
        }
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 18)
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
                LineRow(title: fullTitle(index), detail: analysis.items[index].isValuable ? T("valuable.hint") : nil) { detail = ResultDetail(id: index) }
                    .accessibilityIdentifier("result.more.\(index + 1)")
            }
            Rule()
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 24)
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

    // MARK: Bilder der Zeilen

    /// Foto und Stelle, aus denen das Bild der Sache entsteht. Ohne sicheren Ort keines, außer die Auswertung gilt nur dieser einen Sache.
    private func source(_ entry: DetectedItem) -> (photo: Int, x: Int, y: Int)? {
        if let photo = PhotoFiling.spot(of: entry, photos: images.count), let x = entry.spotX, let y = entry.spotY { return (photo: photo, x: x, y: y) }
        guard analysis.isSingle, !images.isEmpty else { return nil }
        return (photo: 0, x: 500, y: 500)
    }

    /// Ein Ausschnitt nach dem anderen, damit die Seite gleich bedienbar ist.
    @MainActor private func cutPictures() async {
        var small: [Int: UIImage] = [:]
        for index in all where pictures[index] == nil {
            let entry: DetectedItem = analysis.items[index]
            guard let from = source(entry) else { continue }
            let image: UIImage = small[from.photo] ?? Photo.reduced(images[from.photo])
            small[from.photo] = image
            // Steht sie allein auf einem von mehreren Fotos, ist fast das ganze Foto ihr Bild.
            let isAlone: Bool = images.count > 1 && PhotoFiling.isAlone(entry, in: analysis.items, photos: images.count)
            let share: CGFloat = isAlone || analysis.isSingle ? 0.75 : entry.rowShare
            pictures[index] = Photo.rowPicture(image, spotX: from.x, spotY: from.y, share: share)
            await Task.yield()
            if Task.isCancelled { return }
        }
    }

    // MARK: Ändern

    private func change(_ body: () -> Void) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { body() }
    }

    private func toggle(_ index: Int) {
        // Auch wenn sich nichts ändern lässt: Marke und Zeile zeigen, was zusammengehört.
        taps += 1
        change {
            lit = index
            if let number = PhotoFiling.spot(of: analysis.items[index], photos: images.count) { shownPhoto = number }
        }
        guard pick.free.contains(index) else { return Haptics.warning() }
        Haptics.tick()
        change { pick.toggle(index) }
    }

    /// Nach kurzer Zeit ist die Hervorhebung weg; ein neues Tippen beginnt von vorn.
    @MainActor private func fade() async {
        guard lit != nil else { return }
        try? await Task.sleep(for: .milliseconds(800))
        if Task.isCancelled { return }
        change { lit = nil }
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
    /// „Sofa“: In der Liste steht der Kern des Namens, der volle unter „Anzahl und Einzelheiten“.
    var coreName: String {
        let start: String = name.split(separator: ",").first.map(String.init) ?? ""
        let trimmed: String = start.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? T("item.unnamed") : trimmed
    }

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
    let picture: UIImage?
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
                    if let picture { RowPicture(image: picture, piece: entry.piece, size: ResultRow.picture) }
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

/// Marke auf dem Foto, in jedem Zustand gleich groß: blau mit Haken = ausgewählt, sonst weißer Ring mit Plus. Dunkler Grund, dunkler Rand und
/// Schatten halten den Ring auch auf einer weißen Lampe und vor einem schwarzen Fernseher sichtbar.
struct PhotoMark: View {
    let state: ResultCheck.Mark
    let size: CGFloat
    /// Gerade angetippt, hier oder in der Liste.
    let isLit: Bool

    var body: some View {
        Image(systemName: symbol).font(.system(size: size * 0.48, weight: .bold))
            .foregroundStyle(state == .on ? Tone.onLine : Color.white)
            .frame(width: size, height: size)
            .background(state == .on ? Tone.line : Color.black.opacity(0.5), in: Circle())
            .overlay { Circle().strokeBorder(Color.white, lineWidth: 2.5) }
            .background { Circle().stroke(Color.black.opacity(0.45), lineWidth: 1.5) }
            .shadow(color: Color.black.opacity(0.5), radius: 3, y: 1)
            .scaleEffect(isLit ? 1.35 : 1)
    }

    private var symbol: String {
        switch state {
        case .on: return "checkmark"
        case .off: return "plus"
        case .ask: return "questionmark"
        case .same: return "equal"
        }
    }
}

/// Kleines Bild einer Zeile: der Ausschnitt aus dem Foto, ohne sicheren Ort das Bild aus dem Modell.
struct RowPicture: View {
    let image: UIImage?
    let piece: Furniture
    let size: CGSize
    /// Der Ausschnitt entsteht noch: bis dahin ruhige Fläche.
    var isWaiting = false

    var body: some View {
        Tone.soft
            .frame(width: size.width, height: size.height)
            .overlay {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else if !isWaiting {
                    ItemThumb(data: nil, piece: piece, size: size.height)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .accessibilityHidden(true)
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

    /// „1.060–1.680 €“ für den Hauptknopf; nil statt „0 €“, wenn nichts mit einem Wert ausgewählt ist.
    var number: String? { range.isZero ? nil : range.nearestTen.compact(approximate: false) }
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
    /// Bild links in der Zeile.
    static let picture = CGSize(width: 56, height: 42)
    static let gap: CGFloat = 12
    static let check: CGFloat = 26
    /// Kleiner werden Preis und Rückfrage nebeneinander nicht.
    static let least: CGFloat = 0.86
    /// „ · “ zwischen Preis und Rückfrage.
    static let dot: CGFloat = 5

    let width: CGFloat
    /// Schriftgröße von Name, Preis und Rückfrage.
    let points: CGFloat
    let pricePoints: CGFloat
    /// Höhe der beiden Textzeilen zusammen.
    let textLines: CGFloat

    init(width: CGFloat, typeSize: DynamicTypeSize) {
        self.width = width
        points = WholeWords.points(.callout, typeSize)
        pricePoints = WholeWords.points(.subheadline, typeSize)
        let first: CGFloat = UIFont.systemFont(ofSize: points, weight: .semibold).lineHeight
        let second: CGFloat = UIFont.systemFont(ofSize: pricePoints).lineHeight
        textLines = first.rounded(.up) + second.rounded(.up)
    }

    /// Luft oben und unten: auf großen iPhones mehr, auf kleineren so, dass keine Sache aus dem ersten Bild fällt.
    var air: CGFloat { width >= 410 ? 6 : 4 }
    /// Höhe einer Zeile, deren Name in eine Zeile passt.
    var height: CGFloat { max(ResultRow.picture.height, textLines) + 2 * air }
    /// Platz zwischen Bild und Haken.
    var textWidth: CGFloat { width - 2 * PageGrid.side - ResultRow.picture.width - Self.check - 2 * Self.gap }

    /// So weit müssen Preis und Rückfrage schrumpfen (höchstens 1), damit beide in die zweite Zeile passen; nil, wenn das zu klein würde.
    /// Gemessen mit 6 % Luft.
    func scale(price: String, ask: String) -> CGFloat? {
        let widePrice: CGFloat = Self.measure(price, UIFont.systemFont(ofSize: pricePoints))
        let wideAsk: CGFloat = Self.measure(ask, UIFont.systemFont(ofSize: pricePoints, weight: .semibold))
        let wideDot: CGFloat = Self.measure("·", UIFont.systemFont(ofSize: pricePoints)) + 2 * Self.dot
        let scale: CGFloat = min(1, textWidth / ((widePrice + wideAsk + wideDot) * 1.06))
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

    /// Flacher wird das Foto nicht; ein hohes Foto bekommt mehr, damit möglichst wenige Marken wegfallen.
    static func least(_ shapes: [Shape], width: CGFloat) -> CGFloat {
        var out: CGFloat = width * 0.42
        for shape in shapes where !shape.isEmpty {
            let whole: CGFloat = width * shape.image.height / shape.image.width
            let needed: CGFloat = whole * min(1, span(shape.spots.map(\.y)) + 0.02)
            out = max(out, min(needed, width * 0.62))
        }
        return out
    }

    static func most(width: CGFloat) -> CGFloat { width * 0.82 }

    /// Lage des Schilds „Beispiel, nicht aus deinem Foto“: die erste Ecke, in der es keine Marke und keine Seitenpunkte berührt (oben rechts,
    /// unten rechts, unten links, oben links), sonst der erste freie Streifen dazwischen. Ist nirgends Platz, dort, wo es am wenigsten berührt.
    static func tag(_ size: CGSize, marks: [CGRect], dots: Bool, in area: CGSize) -> CGRect {
        var blocked: [CGRect] = marks.map { $0.insetBy(dx: -2, dy: -2) }
        // Die Seitenpunkte mehrerer Fotos stehen unten in der Mitte.
        if dots { blocked.append(CGRect(x: area.width / 2 - 40, y: area.height - 36, width: 80, height: 36)) }
        let left: CGFloat = 12, right: CGFloat = area.width - 12 - size.width
        let top: CGFloat = 4, bottom: CGFloat = max(4, area.height - 4 - size.height)
        var places: [CGPoint] = [CGPoint(x: right, y: top), CGPoint(x: right, y: bottom), CGPoint(x: left, y: bottom), CGPoint(x: left, y: top)]
        for y in stride(from: bottom, through: top, by: -2) {
            for x in [left, right, (left + right) / 2] { places.append(CGPoint(x: x, y: y)) }
        }
        var best: CGRect = .zero
        var fewest: Int = Int.max
        for place in places {
            let frame = CGRect(origin: place, size: size)
            let hits: Int = blocked.filter { $0.intersects(frame) }.count
            if hits == 0 { return frame }
            if hits < fewest {
                fewest = hits
                best = frame
            }
        }
        return best
    }

    /// Höhe der Zeile „Noch 3 Sachen“ am unteren Rand.
    static let hint: CGFloat = 44

    /// Sachen, die unter dem Bildrand oder unter der Zeile „Noch … Sachen“ liegen. Ist die letzte ganz zu sehen, liegt nichts mehr darunter.
    static func below(_ bottoms: [Int: CGFloat], height: CGFloat) -> [Int] {
        guard let last = bottoms.values.max(), last > height + 1 else { return [] }
        return bottoms.filter { $0.value > height - hint + 1 }.keys.sorted()
    }

    /// Erstes Bild: Passt alles, bekommt das Foto den Rest. Sonst bleibt unten Platz für die Zeile „Noch … Sachen“.
    static func first(room: CGFloat, rows: [CGFloat], least: CGFloat, most: CGFloat) -> (photo: CGFloat, isCut: Bool) {
        let edge: CGFloat = 6
        let all: CGFloat = rows.reduce(0, +)
        if all + least <= room - edge { return (min(room - edge - all, most), false) }
        return (height(room: room - hint, rows: rows, least: least, most: most), true)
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
enum ResultPart { case photo, row, other }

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
        var above: CGFloat = 0
        for subview in subviews {
            let part: ResultPart = subview[ResultPartKey.self]
            let height: CGFloat = part == .photo ? 0 : subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            heights.append(height)
            if part == .row { rows.append(height) }
            if part == .other, rows.isEmpty { above += height }
        }
        var photo: CGFloat = ResultFold.least(shapes, width: width)
        /// Ende des ersten Bildes: der untere Rand oder die Oberkante der Zeile „Noch … Sachen“.
        var end: CGFloat?
        if let fold {
            let first = ResultFold.first(room: fold - above, rows: rows, least: photo, most: ResultFold.most(width: width))
            photo = first.photo
            end = first.isCut ? fold - ResultFold.hint : fold
        }
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let isPhoto: Bool = subview[ResultPartKey.self] == .photo
            if isPhoto { heights[index] = photo }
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
