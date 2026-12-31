import SwiftUI
import PhotoCore

/// Ergebnis nach dem Foto in der neuen Gestaltung (`LookVariant.bold`): Das Foto ist die Liste. An jeder Sache steht ein Schild mit Name und
/// Wert, Antippen hakt es an. Was auf dem Foto keinen Platz hat, steht als Zeile darunter (`SignMath`); keine Sache fehlt.
extension RoomResultView {
    var signPage: some View {
        let plan: SignPlan = makePlan()
        return GeometryReader { geo in
            ScrollView {
                PhotoFirst(fold: big ? nil : geo.size.height, shapes: photoShapes) {
                    signHead.layoutValue(key: PagePartKey.self, value: .must)
                    signPhoto(plan).layoutValue(key: PagePartKey.self, value: .photo)
                    if images.count > 1 { photoStrip.layoutValue(key: PagePartKey.self, value: .must) }
                    if !openTwins.isEmpty { twinRow.layoutValue(key: PagePartKey.self, value: .must) }
                    tapRow.layoutValue(key: PagePartKey.self, value: .must)
                    ForEach(plan.rest, id: \.self) { index in restRow(index) }
                    signFoot
                }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar(showsRoom: true) { leaving = .close } }
        .bottomAction(isShown: !big) { saveButton }
        .sheet(item: $sheet) { which in
            Group {
                switch which {
                case .twin: twinSheet
                case .details: detailSheet
                }
            }
            .presentationBackground(Tone.page)
            .presentationDragIndicator(.visible)
        }
        // Zeilen unter dem Foto zeigen ihre Sache als kleines Bild, denn dort steht kein Schild.
        .task(id: plan.rest) {
            for index in plan.rest where cutouts[index] == nil {
                cutouts[index] = picture(analysis.items[index])
                await Task.yield()
            }
        }
    }

    // MARK: Oben

    private var signHead: some View {
        let sum: FoundSum = FoundSum(analysis.items.indices.map { item($0) }, free: pick.free)
        return VStack(alignment: .leading, spacing: 4) {
            if isDemo {
                Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let number = sum.number {
                HeadNumber(above: sum.above, number: number).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            } else {
                PageTitle(T("result.title", analysis.items.count))
            }
        }
        .padding(.horizontal, PageGrid.side)
        .padding(.bottom, 10)
    }

    // MARK: Foto mit Schildern

    private var photoShapes: [SignMath.Shape] {
        images.indices.map { number in
            var spots: [CGPoint] = []
            for entry in analysis.items {
                if let spot = fraction(entry, photo: number) { spots.append(spot) }
            }
            return SignMath.Shape(image: images[number].size, spots: spots)
        }
    }

    private func fraction(_ entry: DetectedItem, photo: Int) -> CGPoint? {
        guard PhotoFiling.spot(of: entry, photos: images.count) == photo, let x = entry.spotX, let y = entry.spotY else { return nil }
        return CGPoint(x: CGFloat(x) / 1000, y: CGFloat(y) / 1000)
    }

    private func makePlan() -> SignPlan {
        let all: [Int] = Array(analysis.items.indices)
        // In sehr großer Schrift verdeckten zwei Schilder das ganze Foto: Dann steht alles als Zeile darunter.
        guard !big, !images.isEmpty else { return SignPlan(rest: all) }
        // Erst messen, dann verteilen; vorher weder Schild noch Zeile, damit nichts springt.
        guard signArea.width > 0, signArea.height > 0 else { return SignPlan() }
        let whole = CGRect(origin: .zero, size: signArea)
        let shapes: [SignMath.Shape] = photoShapes
        var plan = SignPlan()
        var shown: Set<Int> = []
        for number in images.indices {
            let drawn: CGRect = SignMath.drawn(shapes[number], in: signArea)
            var labels: [Int: SignLabel] = [:]
            var signs: [SignMath.Sign] = []
            for index in all {
                guard let spot = fraction(analysis.items[index], photo: number), let label = signLabel(index) else { continue }
                let point = CGPoint(x: drawn.minX + spot.x * drawn.width, y: drawn.minY + spot.y * drawn.height)
                guard whole.contains(point) else { continue }
                labels[index] = label
                signs.append(SignMath.Sign(id: index, point: point, size: label.size))
            }
            let placed: [Int: CGRect] = SignMath.place(signs, in: signArea)
            for sign in signs {
                guard let rect = placed[sign.id], let label = labels[sign.id] else { continue }
                plan.signs[number, default: []].append(PlacedSign(id: sign.id, rect: rect, label: label))
                shown.insert(sign.id)
            }
        }
        plan.rest = all.filter { !shown.contains($0) }
        return plan
    }

    private func signLabel(_ index: Int) -> SignLabel? {
        let points: CGFloat = WholeWords.points(.footnote, typeSize)
        let heavy = UIFont.systemFont(ofSize: points, weight: .semibold)
        let normal = UIFont.systemFont(ofSize: points)
        return SignLabel.make(
            title: shortTitle(index), value: signValue(index), points: points, lineHeight: heavy.lineHeight,
            maxText: min(signArea.width * 0.32, 200),
            bold: { ($0 as NSString).size(withAttributes: [.font: heavy]).width },
            plain: { ($0 as NSString).size(withAttributes: [.font: normal]).width }
        )
    }

    /// „etwa 60 × Bücher“; der volle Name steht unter „Anzahl und Einzelheiten“.
    private func shortTitle(_ index: Int) -> String {
        var entry: DetectedItem = item(index)
        let head: String = entry.name.split(separator: ",").first.map(String.init) ?? ""
        let name: String = head.trimmingCharacters(in: .whitespaces)
        entry.name = name.isEmpty ? T("item.unnamed") : name
        return title(entry, index)
    }

    private func signValue(_ index: Int) -> String {
        switch mark(index) {
        case .ask: return T("result.sign.ask")
        case .same: return T("result.sign.same")
        case .on, .off:
            let range: ValueRange = item(index).range
            return range.isZero ? T("result.sign.novalue") : range.compact(approximate: true)
        }
    }

    private func mark(_ index: Int) -> SignMark.Mark {
        if pick.isOpen(index) { return .ask }
        if pick.same.contains(index) { return .same }
        return selected.contains(index) ? .on : .off
    }

    private func signPhoto(_ plan: SignPlan) -> some View {
        GeometryReader { proxy in
            Group {
                if images.count > 1 {
                    TabView(selection: $shownPhoto) {
                        ForEach(images.indices, id: \.self) { number in signedPhoto(number, plan, proxy.size).tag(number) }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                } else {
                    signedPhoto(0, plan, proxy.size)
                }
            }
            .onAppear { signArea = proxy.size }
            .onChange(of: proxy.size) { _, size in signArea = size }
        }
    }

    @ViewBuilder private func signedPhoto(_ number: Int, _ plan: SignPlan, _ area: CGSize) -> some View {
        if images.indices.contains(number) {
            let drawn: CGRect = SignMath.drawn(photoShapes[number], in: area)
            ZStack(alignment: .topLeading) {
                Image(uiImage: images[number]).resizable()
                    .frame(width: drawn.width, height: drawn.height)
                    .position(x: drawn.midX, y: drawn.midY)
                    .allowsHitTesting(false)
                    .accessibilityLabel(big ? T("result.photo.plain.a11y") : T("result.signs.a11y"))
                ForEach(plan.signs[number] ?? []) { sign in signButton(sign) }
            }
            .frame(width: area.width, height: area.height)
            .clipped()
        }
    }

    private func signButton(_ sign: PlacedSign) -> some View {
        let state: SignMark.Mark = mark(sign.id)
        let text: Color = state == .on ? Tone.onLine : Tone.ink
        return Button { tapped(sign.id) } label: {
            HStack(spacing: SignLabel.side) {
                SignMark(state: state, size: sign.label.circle)
                VStack(alignment: .leading, spacing: 0) {
                    Text(sign.label.lines.joined(separator: "\n")).font(.system(size: sign.label.points, weight: .semibold))
                    Text(sign.label.value).font(.system(size: sign.label.points))
                }
                .foregroundStyle(text)
                .fixedSize()
            }
            .padding(.leading, SignLabel.side)
            .frame(width: sign.rect.width, height: sign.rect.height, alignment: .leading)
            .background(state == .on ? Tone.line : Tone.page, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 3, y: 1)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .position(x: sign.rect.midX, y: sign.rect.midY)
        .accessibilityLabel(spoken(sign.id))
        .accessibilityAddTraits(state == .on ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("result.item.\(sign.id + 1)")
    }

    private func spoken(_ index: Int) -> String {
        let entry: DetectedItem = item(index)
        let line: String = valueLine(entry, index)
        switch mark(index) {
        case .ask: return "\(title(entry, index)), \(line), \(twinQuestion(index))"
        case .same: return "\(title(entry, index)), \(T("twin.same.done"))"
        case .on, .off: return "\(title(entry, index)), \(line)"
        }
    }

    /// Anhaken; ist noch offen, ob es die Sache schon gibt, zuerst die Frage.
    private func tapped(_ index: Int) {
        if pick.free.contains(index) { toggle(index) } else { ask(index) }
    }

    private func ask(_ index: Int) {
        asked = index
        sheet = .twin
    }

    /// Mehrere Fotos: jedes klein zum Antippen, dazu, wie viele Sachen darauf sind.
    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(images.indices, id: \.self) { number in stripButton(number) }
            }
            .padding(.horizontal, PageGrid.side)
        }
        .padding(.top, 10)
    }

    private func stripButton(_ number: Int) -> some View {
        let count: Int = analysis.items.filter { PhotoFiling.spot(of: $0, photos: images.count) == number }.count
        let isShown: Bool = shownPhoto == number
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        return Button { withAnimation(.easeOut(duration: 0.2)) { shownPhoto = number } } label: {
            HStack(spacing: 8) {
                Image(uiImage: images[number]).resizable().scaledToFill()
                    .frame(width: 56, height: 44)
                    .clipShape(shape)
                    .overlay { shape.strokeBorder(isShown ? Tone.line : Tone.rule, lineWidth: isShown ? 2.5 : 1) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("result.photo.n", "\(number + 1)")).font(.footnote.weight(.semibold)).foregroundStyle(isShown ? Tone.line : Tone.ink)
                    if count > 0 { Text(T("n.things", count)).font(.footnote).foregroundStyle(Tone.mute) }
                }
                .fixedSize()
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isShown ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("result.photo.\(number + 1)")
    }

    // MARK: Unter dem Foto

    private var openTwins: [Int] { analysis.items.indices.filter { pick.isOpen($0) } }

    private func twinQuestion(_ index: Int) -> String {
        if case .suggested = pick.twins[index] { return T("twin.row.photos") }
        return T("twin.row.listed")
    }

    @ViewBuilder private var twinRow: some View {
        if let first = openTwins.first {
            let names: String = openTwins.prefix(3).map { shortTitle($0) }.joined(separator: ", ")
            let detail: String = openTwins.count > 3 ? names + " …" : names
            LineRow(title: twinQuestion(first), detail: detail, value: openTwins.count > 1 ? "\(openTwins.count)" : nil, tint: Tone.line) { ask(first) }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityIdentifier("result.twins")
                .padding(.horizontal, PageGrid.side)
                .padding(.top, 10)
        }
    }

    private var tapRow: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(T("result.tap")).font(.body).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !big { Spacer(minLength: 0) }
            if analysis.items.count > 1 { allButton }
        }
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 4)
    }

    /// Zeile einer Sache, die auf dem Foto kein Schild hat.
    private func restRow(_ index: Int) -> some View {
        let state: SignMark.Mark = mark(index)
        return VStack(alignment: .leading, spacing: 0) {
            Rule()
            Button { tapped(index) } label: {
                Group {
                    if big {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 14) {
                                SignMark(state: state, size: 36)
                                thumb(index, size: 56)
                            }
                            bigText(index)
                        }
                        .padding(.vertical, 12)
                    } else {
                        HStack(spacing: 12) {
                            SignMark(state: state, size: 26)
                            thumb(index, size: 44)
                            rowText(index, beside: 94)
                        }
                        .padding(.vertical, 8)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .accessibilityLabel(spoken(index))
            .accessibilityAddTraits(state == .on ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("result.item.\(index + 1)")
        }
        .padding(.horizontal, PageGrid.side)
    }

    private func thumb(_ index: Int, size: CGFloat) -> some View {
        let entry: DetectedItem = analysis.items[index]
        return ItemThumb(data: cutouts[index], piece: entry.piece, color: PieceColor.of(entry.name, kind: entry.piece), size: size)
    }

    private func fullTitle(_ index: Int) -> String {
        let entry: DetectedItem = item(index)
        return entry.name.trimmingCharacters(in: .whitespaces).isEmpty ? shortTitle(index) : title(entry, index)
    }

    /// - Parameter beside: Breite von allem, was in derselben Zeile neben dem Text steht.
    private func rowText(_ index: Int, beside: CGFloat) -> some View {
        let entry: DetectedItem = item(index)
        let name: String = fullTitle(index)
        // Ein sehr langes Wort wird kleiner, statt mitten im Wort umzubrechen.
        let width: CGFloat = UIScreen.main.bounds.width - 2 * PageGrid.side - beside
        let points: CGFloat = WholeWords.size(name, wanted: WholeWords.points(.callout, typeSize), width: width)
        return VStack(alignment: .leading, spacing: 1) {
            Text(name).font(.system(size: points)).foregroundStyle(Tone.ink)
            CheckTag.line(value(entry), rowQuestion(index))
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Größte Schrift: Der Text bekommt die ganze Breite, damit kein Wort zerbricht.
    private func bigText(_ index: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            WholeWordText(text: fullTitle(index), margin: PageGrid.side).foregroundStyle(Tone.ink)
            WholeWordText(text: value(item(index)), style: .subheadline, margin: PageGrid.side).foregroundStyle(Tone.mute)
            if let question = rowQuestion(index) {
                WholeWordText(text: question, style: .subheadline, margin: PageGrid.side).foregroundStyle(Tone.ink)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func rowQuestion(_ index: Int) -> String? {
        switch mark(index) {
        case .ask: return twinQuestion(index)
        case .same: return T("result.sign.same")
        case .on, .off: return openQuestion(item(index), index)
        }
    }

    private var checkCount: Int {
        pick.free.filter { openQuestion(item($0), $0) != nil }.count
    }

    @ViewBuilder private var signFoot: some View {
        if big {
            saveButton.padding(.horizontal, PageGrid.side).padding(.vertical, 14)
        }
        LineRow(title: T("result.details"), value: checkCount > 0 ? T("result.check.n", checkCount) : nil) {
            expanded = analysis.items.indices.first { item($0).count > 1 && counts[$0] == nil }
            sheet = .details
        }
        // „Einzelheiten“ bräche in der größten Schrift mitten im Wort.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityIdentifier("result.details")
        .padding(.horizontal, PageGrid.side)
        .layoutValue(key: PagePartKey.self, value: .must)
        Text(T("result.honest")).font(.footnote).foregroundStyle(Tone.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, PageGrid.side)
            .padding(.top, 6)
            .layoutValue(key: PagePartKey.self, value: .must)
        Button { leaving = .retake } label: {
            Text(T("result.retake")).font(.body).foregroundStyle(Tone.line)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityIdentifier("result.retake")
        .padding(.horizontal, PageGrid.side)
        .layoutValue(key: PagePartKey.self, value: .nice)
        hints
    }

    /// Hinweise der Auswertung zu genau diesem Foto, wie bisher am Ende der Seite.
    @ViewBuilder private var hints: some View {
        if !analysis.missedHint.isEmpty || !analysis.note.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if !analysis.missedHint.isEmpty { Text(analysis.missedHint).foregroundStyle(Tone.ink) }
                if !analysis.note.isEmpty { Text(analysis.note).foregroundStyle(Tone.mute) }
            }
            .font(.callout)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, PageGrid.side)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    // MARK: Vielleicht schon in der Liste

    private func sheetHead(_ title: String) -> some View {
        let close = RoundButton(symbol: "xmark", label: T("common.close")) { sheet = nil }
            .accessibilityIdentifier("result.sheet.close")
        return Group {
            if big {
                // Der Titel bekommt die ganze Breite.
                VStack(alignment: .trailing, spacing: 8) {
                    close
                    PageTitle(title)
                }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    PageTitle(title)
                    close
                }
            }
        }
        .padding(.top, 24)
    }

    private var twinSheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                sheetHead(T("twin.ask"))
                if analysis.items.indices.contains(asked) { comparison(asked) { answered(asked) } }
            }
            .padding(.horizontal, PageGrid.side)
            .padding(.bottom, 24)
        }
        .presentationDetents(big ? [.large] : [.fraction(0.72), .large])
    }

    /// Nach der Antwort gleich die nächste offene Frage, sonst zurück zum Foto.
    private func answered(_ index: Int) {
        if let next = openTwins.first(where: { $0 != index }) { asked = next } else { sheet = nil }
    }

    /// Beide Sachen nebeneinander, darunter die zwei Antworten.
    @ViewBuilder private func comparison(_ index: Int, then: @escaping () -> Void) -> some View {
        if let twin = pick.twins[index] {
            let entry: DetectedItem = item(index)
            let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
            VStack(alignment: .leading, spacing: 16) {
                Group { layout {
                    switch twin {
                    case .listed(let id):
                        if let known = roomItems.first(where: { $0.id == id }) {
                            side(T("twin.listed"), photo: known.photo, piece: Furniture.of(known), name: known.titleWithCount(known.displayName),
                                 value: known.valueLine)
                        }
                    case .suggested(let first):
                        let other: DetectedItem = item(first)
                        side(photoName(first), photo: cutouts[first], piece: other.piece, name: fullTitle(first), value: value(other))
                    }
                    side(photoName(index), photo: cutouts[index], piece: entry.piece, name: fullTitle(index), value: value(entry))
                } }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                VStack(spacing: 0) {
                    answerRow(index, isSame: true, then: then)
                    answerRow(index, isSame: false, then: then)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
    }

    private func photoName(_ index: Int) -> String {
        guard images.count > 1, let photo = PhotoFiling.spot(of: analysis.items[index], photos: images.count) else { return T("twin.here") }
        return T("result.photo.n", "\(photo + 1)")
    }

    private func answerRow(_ index: Int, isSame: Bool, then: @escaping () -> Void) -> some View {
        let isChosen: Bool = isSame ? pick.same.contains(index) : pick.extra.contains(index)
        return LineRow(title: isSame ? T("twin.same") : T("twin.extra"), detail: isSame ? T("twin.same.done") : T("twin.extra.done"),
                       tint: Tone.line, symbol: isChosen ? "checkmark" : "chevron.right") {
            answer(index, isSame: isSame)
            then()
        }
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityIdentifier("\(isSame ? "twin.same" : "twin.extra").\(index + 1)")
    }

    // MARK: Anzahl und Einzelheiten

    private var detailSheet: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                sheetHead(T("result.details"))
                Text(T("result.sub")).font(.subheadline).foregroundStyle(Tone.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                    .padding(.bottom, 14)
                ForEach(analysis.items.indices, id: \.self) { index in detailRow(index) }
                Rule()
            }
            .padding(.horizontal, PageGrid.side)
            .padding(.bottom, 32)
        }
        .presentationDetents([.large])
    }

    private func detailRow(_ index: Int) -> some View {
        let isOpen: Bool = expanded == index
        return VStack(alignment: .leading, spacing: 0) {
            Rule()
            if big {
                HStack(spacing: 0) {
                    detailMark(index)
                    Spacer(minLength: 0)
                    detailArrow(isOpen).frame(minWidth: 44, minHeight: 50, alignment: .trailing)
                }
                expandButton(index) { bigText(index) }
            } else {
                HStack(spacing: 0) {
                    detailMark(index)
                    expandButton(index) {
                        HStack(spacing: 12) {
                            rowText(index, beside: 72)
                            detailArrow(isOpen)
                        }
                    }
                }
            }
            if isOpen {
                if pick.twins[index] != nil {
                    comparison(index) {}.padding(.top, 8).padding(.bottom, 14)
                }
                details(index, item(index), indent: big ? 0 : 44).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
    }

    private func detailArrow(_ isOpen: Bool) -> some View {
        Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Tone.mute)
            .accessibilityHidden(true)
    }

    private func detailMark(_ index: Int) -> some View {
        let state: SignMark.Mark = mark(index)
        return Button {
            if pick.free.contains(index) { toggle(index) } else { withAnimation(.easeOut(duration: 0.2)) { expanded = index } }
        } label: {
            SignMark(state: state, size: big ? 36 : 26).frame(minWidth: 44, minHeight: 56, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityLabel(spoken(index))
        .accessibilityAddTraits(state == .on ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("result.detail.\(index + 1)")
    }

    private func expandButton<Content: View>(_ index: Int, @ViewBuilder _ content: () -> Content) -> some View {
        let inner = content()
        return Button { withAnimation(.easeOut(duration: 0.2)) { expanded = expanded == index ? nil : index } } label: {
            inner.padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityLabel(T("result.more", fullTitle(index)))
        .accessibilityIdentifier("result.more.\(index + 1)")
    }
}

/// Blätter über der Seite mit den Schildern.
enum ResultSheet: String, Identifiable {
    case twin, details
    var id: String { rawValue }
}

/// Ein Schild an seinem Platz.
struct PlacedSign: Identifiable, Equatable {
    let id: Int
    let rect: CGRect
    let label: SignLabel
}

/// Schilder je Foto und alle Sachen, die stattdessen eine Zeile bekommen. Zusammen immer genau alle.
struct SignPlan: Equatable {
    var signs: [Int: [PlacedSign]] = [:]
    var rest: [Int] = []
}

/// Kreis auf Schild und Zeile: angehakt, offen, Frage oder schon vorhanden. Jeder Zustand hat ein eigenes Zeichen, nicht nur eine Farbe.
struct SignMark: View {
    enum Mark: Equatable { case on, off, ask, same }
    let state: Mark
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(state == .on ? Tone.onLine : Tone.page)
            .overlay { Circle().strokeBorder(state == .on || state == .ask ? Tone.line : Tone.quiet, lineWidth: 1.6) }
            .overlay {
                if let symbol {
                    Image(systemName: symbol).font(.system(size: size * 0.52, weight: .bold))
                        .foregroundStyle(state == .same ? Tone.mute : Tone.line)
                }
            }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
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

/// Rolle eines Teils der Seite: Das Foto bekommt den Platz, den die Teile mit `must` im ersten Bild übrig lassen.
enum PagePart { case photo, must, nice, later }

struct PagePartKey: LayoutValueKey {
    static let defaultValue: PagePart = .later
}

/// Senkrechte Seite, deren Foto genau so hoch wird, dass das Wichtige ohne Rollen darunter passt. Was die Unterkante anschneiden würde,
/// beginnt darunter (wie `FoldStack`).
struct PhotoFirst: Layout {
    /// Höhe des ersten Bildes; nil = Foto so flach wie erlaubt, alles einfach untereinander.
    var fold: CGFloat?
    var shapes: [SignMath.Shape]
    /// Weicher Rand über dem festen Knopf.
    private let edge: CGFloat = 24
    private let maxGap: CGFloat = 96

    init(fold: CGFloat?, shapes: [SignMath.Shape]) {
        self.fold = fold
        self.shapes = shapes
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (tops: [CGFloat], heights: [CGFloat], total: CGFloat) {
        var heights: [CGFloat] = []
        var must: CGFloat = 0
        var nice: CGFloat = 0
        for subview in subviews {
            let part: PagePart = subview[PagePartKey.self]
            let height: CGFloat = part == .photo ? 0 : subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            heights.append(height)
            if part == .must { must += height }
            if part == .nice { nice += height }
        }
        let room: CGFloat = (fold ?? 0) - edge - must
        let photo: CGFloat = SignMath.height(shapes, width: width, room: room - nice >= width * 0.85 ? room - nice : room)
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let isPhoto: Bool = subview[PagePartKey.self] == .photo
            if isPhoto { heights[index] = photo }
            let bottom: CGFloat = y + heights[index]
            if let fold, !isPhoto, heights[index] > 0, y < fold, bottom > fold - edge + 0.5, fold - y <= maxGap { y = fold }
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
            let isPhoto: Bool = subview[PagePartKey.self] == .photo
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + plan.tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: isPhoto ? plan.heights[index] : nil))
        }
    }
}
