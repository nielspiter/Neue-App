import SwiftUI
import PhotoCore

/// Rechnung für das Lineal: Endwert, Beschriftung und Lage. Reine Logik, getestet.
enum TapeMath {
    /// So lange gleitet der Fisch am Lineal hinunter.
    static let duration: Double = 0.6
    /// Mögliche Endwerte in cm.
    static let ends: [Double] = [30, 40, 60, 80, 100, 150, 200, 250]

    /// Ende des Lineals: der kleinste Endwert mit mindestens 5 % Luft über Länge, Spanne und Schonmaß. Ohne Werte 40 cm.
    static func top(length: Double, range: ClosedRange<Double>? = nil, minSize: Double = 0) -> Double {
        let value = max(length, range?.upperBound ?? 0, minSize)
        guard value > 0 else { return 40 }
        let needed = value * 1.05
        return ends.first { $0 >= needed } ?? (needed / 50).rounded(.up) * 50
    }

    /// Abstand der Zahlen: alle 10 cm, wenn dafür Platz ist, sonst 20, 50 oder 100. `scale` = Punkte je Zentimeter.
    static func labelStep(scale: CGFloat) -> Double {
        for step in [10.0, 20, 50] where CGFloat(step) * scale >= 22 { return step }
        return 100
    }

    /// Abstand der Teilstriche: 1 cm, wenn dafür Platz ist, sonst 5 cm.
    static func tickStep(scale: CGFloat) -> Double { scale >= 2.8 ? 1 : 5 }

    /// Lage eines Werts auf dem Lineal (0 bis 1).
    static func position(_ cm: Double, max top: Double) -> Double {
        guard top > 0 else { return 0 }
        return Swift.min(Swift.max(cm / top, 0), 1)
    }

    /// Wert an einer Stelle des Lineals, auf halbe Zentimeter (Ziehen beim Nachmessen).
    static func value(at position: Double, top: Double) -> Double {
        let raw = Swift.min(Swift.max(position, 0), 1) * top
        return Swift.max((raw * 2).rounded() / 2, 0.5)
    }

    /// Bleibt der Fisch sicher unter dem Schonmaß? Bei einer Schätzung erst, wenn auch ihr oberes Ende darunter liegt.
    /// Nur dann ist die Maßlinie rot.
    static func isBelow(_ info: LengthInfo, minSize: Double) -> Bool {
        guard minSize > 0, let best = info.best, best > 0 else { return false }
        return (info.span?.upperBound ?? best) < minSize
    }

    /// Geht die Länge beim Nachmessen über das Schonmaß (in eine der beiden Richtungen)?
    static func crosses(from old: Double, to new: Double, minSize: Double) -> Bool {
        minSize > 0 && (old >= minSize) != (new >= minSize)
    }
}

/// Maße des hängenden Lineals. Reine Logik, getestet.
enum HangMath {
    /// Lage der Latte, die Zahlen stehen links davon.
    static let tape: CGFloat = 48
    /// Hier beginnt der erste Fisch.
    static let fish: CGFloat = 72
    /// Halbe Stärke des Anschlags: dort ist 0 cm.
    static let zero: CGFloat = 1
    /// Luft zwischen einer Längenlinie und den Worten darunter.
    static let air: CGFloat = 16
    /// Luft zwischen zwei Fischen. Eine Längenlinie endet mit ihrer Spalte und läuft nie durch die Worte des Nachbarn.
    static let gap: CGFloat = 16

    /// Höhe des Lineals, bei der ein Fisch höchstens `widest` Punkte breit wird. `ratio` = Höhe durch Länge des Fischs,
    /// `share` = Anteil des Lineals, den er füllt.
    static func height(most: CGFloat, ratio: CGFloat, share: Double, widest: CGFloat) -> CGFloat {
        let width = most * CGFloat(share) * ratio
        return width > widest ? most * widest / width : most
    }

    /// Rechte Kante des Fischs.
    static func edge(length: Double, scale: CGFloat, ratio: CGFloat) -> CGFloat { fish + CGFloat(length) * scale * ratio }

    /// Breite je Spalte. Passen alle nebeneinander, teilen sie den Platz auf, sonst rollt die Reihe seitlich.
    static func columns(_ widths: [CGFloat], room: CGFloat, least: CGFloat = 128) -> (widths: [CGFloat], scrolls: Bool) {
        guard !widths.isEmpty else { return ([], false) }
        let base = widths.map { max($0, least) }
        let used = base.reduce(0, +) + gap * CGFloat(base.count - 1)
        guard used <= room else { return (base, true) }
        let extra = (room - used) / CGFloat(base.count)
        return (base.map { $0 + extra }, false)
    }

    /// Verteilt Fische der Reihe nach auf Anschläge: höchstens drei je Reihe und nur, was in `room` passt.
    static func shelves(_ widths: [CGFloat], room: CGFloat, least: CGFloat = 84, spacing: CGFloat = 10, most: Int = 3) -> [Range<Int>] {
        var rows: [Range<Int>] = []
        var start = 0
        var used: CGFloat = 0
        for (index, width) in widths.enumerated() {
            let column = max(width, least)
            if index > start, index - start >= most || used + spacing + column > room {
                rows.append(start..<index)
                start = index
                used = column
            } else {
                used += (index > start ? spacing : 0) + column
            }
        }
        if start < widths.count { rows.append(start..<widths.count) }
        return rows
    }

    /// Ende der Latte einer Reihe: der nächste Zwanziger.
    static func shelfTop(_ longest: Double) -> Double { max((longest / 20).rounded(.up) * 20, 20) }
}

/// Das hängende Lineal: oben der Anschlag über die volle Breite (0 cm), links die Latte mit Teilstrichen und Zahlen.
/// Darauf die Spanne als helles Band und kräftige Striche bei den Längen der Fische daneben. Nur Bild; vorgelesen wird der Fisch.
struct HangingScale: View {
    /// Ende des Lineals in cm (`TapeMath.top`).
    let top: Double
    /// Punkte je Zentimeter.
    let scale: CGFloat
    var range: ClosedRange<Double>? = nil
    /// Rechtes Ende des Bands, `nil` = Bildschirmrand.
    var bandEnd: CGFloat? = nil
    /// 0 = kein Schonmaß bekannt.
    var minSize: Double = 0
    var isBelow = false
    /// Längen, die auf der Latte einen kräftigen Strich bekommen.
    var marks: [Double] = []

    /// Platz unter dem letzten Strich, damit seine Zahl nicht angeschnitten ist.
    static let foot: CGFloat = 10

    var body: some View {
        let copy = self
        return Canvas { context, size in copy.draw(&context, size) }
            .frame(height: HangMath.zero + CGFloat(top) * scale + Self.foot)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func y(_ cm: Double) -> CGFloat { HangMath.zero + CGFloat(cm) * scale }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize) {
        let left = HangMath.tape
        if let range, range.upperBound > range.lowerBound {
            let band = CGRect(x: left, y: y(range.lowerBound), width: min(bandEnd ?? size.width, size.width) - left,
                              height: y(range.upperBound) - y(range.lowerBound))
            context.fill(Path(band), with: .color(FangStyle.band))
        }
        context.fill(Path(CGRect(x: left, y: 0, width: 1, height: y(top))), with: .color(FangStyle.tick))
        let step = TapeMath.tickStep(scale: scale)
        var cm = step
        while cm <= top + 0.001 {
            let width: CGFloat = isMultiple(cm, 10) ? 14 : (isMultiple(cm, 5) ? 10 : 6)
            context.fill(Path(CGRect(x: left, y: y(cm) - 0.5, width: width, height: 1)), with: .color(FangStyle.tick))
            cm += step
        }
        drawNumbers(&context)
        for mark in marks where mark > 0 {
            context.fill(Path(CGRect(x: left, y: y(mark) - 1, width: 18, height: 2)), with: .color(FangStyle.ink))
        }
        context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: 2)), with: .color(FangStyle.ink))
    }

    private func drawNumbers(_ context: inout GraphicsContext) {
        let step = TapeMath.labelStep(scale: scale)
        var cm = step
        while cm <= top + 0.001 {
            let near = minSize > 0 && abs(y(cm) - y(minSize)) < 15
            if !near {
                let label = Text(cm.whole).font(.system(size: 13).monospacedDigit()).foregroundColor(FangStyle.sub)
                context.draw(label, at: CGPoint(x: HangMath.tape - 8, y: y(cm)), anchor: .trailing)
            }
            cm += step
        }
        if minSize > 0, minSize <= top {
            let number = CatchTable.cmText(lengthCm: minSize, measured: true)
            let label = Text(number).font(.system(size: 13, weight: .semibold).monospacedDigit())
                .foregroundColor(isBelow ? FangStyle.bad : FangStyle.ink)
            context.draw(label, at: CGPoint(x: HangMath.tape - 8, y: y(minSize)), anchor: .trailing)
        }
    }

    private func isMultiple(_ value: Double, _ step: Double) -> Bool {
        abs(value.truncatingRemainder(dividingBy: step)) < 0.001
    }
}

/// Der hängende Fisch: Maul oben, Rücken rechts. `length` ist seine Länge in Punkten, die Breite folgt ihr, sonst stimmte der Maßstab nicht.
struct HungFish: View {
    let picture: FishPicture
    let length: CGFloat
    /// Wie weit der Fisch schon zu sehen ist (0 bis 1).
    var progress: Double = 1

    var body: some View {
        let long = max(length, 1)
        let wide = long * picture.ratio
        FishImage(picture: picture)
            .frame(width: long, height: wide)
            .rotationEffect(.degrees(90))
            .frame(width: wide, height: long)
            .mask(alignment: .top) {
                // Luft rundum, damit Umrisse nicht an der Kante abgeschnitten werden.
                Rectangle().padding(-3).scaleEffect(x: 1, y: max(CGFloat(progress), 0.001), anchor: .top)
            }
            .accessibilityHidden(true)
    }
}

/// Ein Fisch am hängenden Lineal. Gemessen läuft eine Linie am Schwanzende, geschätzt liegt dort die Spanne als helles Band.
/// Das Schonmaß ist eine dunkle Linie am Fisch, rot nur, wenn er darunter bleibt.
struct HangingFish: View {
    let picture: FishPicture
    /// Unbekannt = nur das Lineal.
    let info: LengthInfo
    var minSize: Double = 0
    /// Fester Endwert, sonst der passende.
    var top: Double? = nil
    /// Höhe der Latte.
    var height: CGFloat = 300
    /// Neben dem Fisch stehen Worte: Dann enden Linie und Band am Fisch.
    var isShort = false
    /// Spanne der Schätzung, die zusätzlich zur eigenen Messung sichtbar bleibt (Nachmessen).
    var guess: ClosedRange<Double>? = nil
    var progress: Double = 1

    var body: some View {
        let known = info.best ?? 0
        let range = info.span ?? guess
        let end = top ?? TapeMath.top(length: known, range: range, minSize: minSize)
        let scale = height / CGFloat(end)
        let edge = HangMath.edge(length: known, scale: scale, ratio: picture.ratio) + 10
        ZStack(alignment: .topLeading) {
            HangingScale(top: end, scale: scale, range: range, bandEnd: isShort ? edge : nil, minSize: minSize,
                         isBelow: TapeMath.isBelow(info, minSize: minSize))
            if known > 0 {
                HungFish(picture: picture, length: CGFloat(known) * scale, progress: progress)
                    .offset(x: HangMath.fish, y: HangMath.zero)
                if info.span == nil {
                    line(FangStyle.ink, 1, to: isShort ? edge : nil)
                        .offset(y: HangMath.zero + CGFloat(known) * scale * CGFloat(progress) - 0.5)
                }
            }
            if minSize > 0, minSize <= end {
                line(TapeMath.isBelow(info, minSize: minSize) ? FangStyle.bad : FangStyle.ink, 1.5, to: max(edge, HangMath.fish + 60))
                    .offset(y: HangMath.zero + CGFloat(minSize) * scale - 0.75)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        // Ohne Länge ist das Lineal nur Bild (leere Seiten).
        .accessibilityHidden(known <= 0 && minSize == 0)
    }

    /// Von der Latte bis `end`, sonst bis zum Bildschirmrand.
    private func line(_ color: Color, _ thickness: CGFloat, to end: CGFloat?) -> some View {
        Rectangle().fill(color)
            .frame(width: end.map { $0 - HangMath.tape }, height: thickness)
            .padding(.leading, HangMath.tape)
    }

    private var spoken: String {
        let known = info.best ?? 0
        let text = info.span.map { T("measure.span", CatchTable.cmText(lengthCm: $0.lowerBound, measured: true), CatchInsights.cm($0.upperBound)) }
            ?? CatchInsights.cm(known)
        var parts = [known > 0 ? T("board.a11y.length", text) : T("length.none")]
        if minSize > 0 { parts.append(T("board.a11y.min", CatchInsights.cm(minSize))) }
        return parts.joined(separator: ", ")
    }
}

/// Der Fisch am Lineal, rechts neben seinem Schwanzende die große Zahl: Beim Messen steht sie auf der Längenlinie, beim Schätzen über
/// der Spanne.
struct HangingHero: View {
    let picture: FishPicture
    let info: LengthInfo
    var minSize: Double = 0
    var height: CGFloat = 360
    var numberSize: CGFloat = 72
    var progress: Double = 1

    var body: some View {
        let label = LengthLabel(info)
        let length = info.best ?? 0
        let end = TapeMath.top(length: length, range: info.span, minSize: minSize)
        // Neben dem Fisch bleiben mindestens 110 Punkte frei für die Zahl.
        let tall = HangMath.height(most: height, ratio: picture.ratio, share: TapeMath.position(length, max: end), widest: 180)
        let scale = tall / CGFloat(end)
        let line = CGFloat(info.span?.lowerBound ?? length) * scale
        let left = HangMath.edge(length: length, scale: scale, ratio: picture.ratio) + 10
        HangingFish(picture: picture, info: info, minSize: minSize, top: end, height: tall, progress: progress)
            .overlay {
                GeometryReader { geo in
                    BigNumber(number: label.number, unit: T("table.cm"), size: numberSize)
                        .frame(width: max(geo.size.width - FangStyle.gutter - left, 0), height: max(line, 1), alignment: .bottomTrailing)
                        .offset(x: left)
                }
                .accessibilityHidden(true)
            }
    }
}

/// Der Fisch am Lineal, rechts daneben Worte: Fangkarte, Begrüßung, Bezahlseite.
struct HangingPanel<Words: View>: View {
    let picture: FishPicture
    let info: LengthInfo
    var minSize: Double = 0
    var height: CGFloat = 300
    @ViewBuilder let words: Words

    var body: some View {
        let length = info.best ?? 0
        let end = TapeMath.top(length: length, range: info.span, minSize: minSize)
        // Höchstens so breit, dass die Worte daneben auch auf dem kleinsten iPhone Platz haben.
        let tall = HangMath.height(most: height, ratio: picture.ratio, share: TapeMath.position(length, max: end), widest: 150)
        let edge = HangMath.edge(length: length, scale: tall / CGFloat(end), ratio: picture.ratio)
        ZStack(alignment: .topLeading) {
            HangingFish(picture: picture, info: info, minSize: minSize, top: end, height: tall, isShort: true)
            words
                .frame(maxWidth: .infinity, minHeight: tall, alignment: .topLeading)
                .padding(.leading, max(edge + 22, 180))
                .padding(.trailing, FangStyle.gutter)
        }
        // Nie höher als nötig: Die Worte enthalten einen Abstandhalter, der sonst jeden freien Platz nähme.
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Mehrere Fische

/// Ein Fisch in einer Reihe: Bild, Länge, Name und eine leise Zeile.
struct ShelfItem: Identifiable {
    let id: String
    let picture: FishPicture
    let info: LengthInfo
    let name: String
    let detail: String
    let spoken: String
}

/// Fische im selben Maßstab nebeneinander, höchstens drei je Anschlag. Ihre Worte stehen auf einer Linie unter dem längsten.
struct HangingShelves: View {
    let items: [ShelfItem]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 393

    private static let least: CGFloat = 84
    private static let spacing: CGFloat = 10

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let lengths = items.map { CGFloat($0.info.best ?? 0) }
        let scale = min(3, 270 / max(lengths.max() ?? 0, 1))
        let fish = zip(items, lengths).map { $0.picture.ratio * $1 * scale }
        let room = width - HangMath.fish - FangStyle.gutter
        let rows = HangMath.shelves(fish, room: room, least: Self.least, spacing: Self.spacing, most: large ? 1 : 3)
        VStack(alignment: .leading, spacing: 28) {
            ForEach(rows, id: \.lowerBound) { range in shelf(range, fish: fish, scale: scale, room: room, large: large) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { width = geo.size.width }
                    .onChange(of: geo.size.width) { _, new in width = new }
            }
        }
    }

    private func shelf(_ range: Range<Int>, fish: [CGFloat], scale: CGFloat, room: CGFloat, large: Bool) -> some View {
        let longest = range.map { items[$0].info.best ?? 0 }.max() ?? 0
        let base = range.map { max(fish[$0], Self.least) }
        let used = base.reduce(0, +) + Self.spacing * CGFloat(range.count - 1)
        let extra = max(room - used, 0) / CGFloat(range.count)
        return ZStack(alignment: .topLeading) {
            HangingScale(top: HangMath.shelfTop(longest), scale: scale, marks: range.map { items[$0].info.best ?? 0 })
            HStack(alignment: .top, spacing: Self.spacing) {
                ForEach(range, id: \.self) { index in
                    VStack(alignment: large ? .leading : .center, spacing: HangMath.air) {
                        HungFish(picture: items[index].picture, length: CGFloat(items[index].info.best ?? 0) * scale)
                            .frame(height: CGFloat(longest) * scale, alignment: .top)
                        words(items[index], large: large)
                    }
                    .frame(width: large ? room : max(fish[index], Self.least) + min(extra, 40), alignment: large ? .leading : .center)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(items[index].spoken)
                }
            }
            .padding(.leading, HangMath.fish)
            .padding(.top, HangMath.zero)
        }
    }

    private func words(_ item: ShelfItem, large: Bool) -> some View {
        VStack(alignment: large ? .leading : .center, spacing: 0) {
            BigNumber(number: LengthLabel(item.info).number, unit: T("table.cm"), size: 28)
            Text(item.name)
                .font(FangStyle.font(15, .semibold))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(item.name)
            Text(item.detail)
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
                .lineLimit(large ? nil : 2)
                .minimumScaleFactor(0.8)
        }
        .multilineTextAlignment(large ? .leading : .center)
    }
}

// MARK: - Große Zahl

/// Große leichte Zahl mit Einheit. Optisch 4 pt nach links gerückt, damit sie auf dem Rand steht.
struct BigNumber: View {
    let number: String
    let unit: String
    var size: CGFloat = 76
    var tint: Color = FangStyle.ink

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(number)
                .font(FangStyle.font(size, .light))
                .tracking(-size * 0.034)
                .monospacedDigit()
                .contentTransition(.numericText())
            if !unit.isEmpty {
                Text(unit)
                    .font(FangStyle.font(size < 60 ? 15 : 22))
                    .foregroundStyle(tint == FangStyle.ink ? FangStyle.sub : tint)
            }
        }
        .foregroundStyle(tint)
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .padding(.leading, -4)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Länge einstellen

/// Länge eintragen: Minus, große Zahl, Plus. Die Zahl lässt sich antippen und tippen.
struct LengthEntry: View {
    @Binding var value: Double
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var text = ""
    @FocusState private var focused: Bool

    /// „63,5“ oder „63.5“; leer, null und Unsinn sind `nil`.
    static func parse(_ text: String) -> Double? {
        let clean = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard let number = Double(clean), number.isFinite, number > 0 else { return nil }
        return min(number, 250)
    }

    static func format(_ value: Double) -> String {
        guard value > 0 else { return "" }
        return value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never).locale(FangLanguage.locale))
    }

    /// Ein halber Zentimeter mehr oder weniger, zwischen 0,5 und 250 cm (reine Logik, getestet).
    static func stepped(_ value: Double, up: Bool) -> Double {
        let rounded = (value * 2).rounded() / 2
        return min(max(rounded + (up ? 0.5 : -0.5), 0.5), 250)
    }

    var body: some View {
        HStack(spacing: 8) {
            stepButton("minus", up: false)
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                TextField("–", text: $text)
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    // „152,5“ ist breiter als „52“: kleiner, damit Minus und Plus am Seitenrand bleiben.
                    .font(FangStyle.font(text.count > 3 ? 60 : (typeSize.isAccessibilitySize ? 76 : 88), .light))
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .fixedSize()
                    .accessibilityLabel(T("measure.title"))
                Text(T("table.cm"))
                    .font(FangStyle.font(typeSize.isAccessibilitySize ? 17 : 22))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize()
            }
            .foregroundStyle(FangStyle.ink)
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            Spacer(minLength: 0)
            stepButton("plus", up: true)
        }
        .frame(minHeight: 88)
        .onAppear { text = Self.format(value) }
        .onChange(of: text) { _, new in
            guard focused else { return }
            let parsed = Self.parse(new) ?? 0
            if parsed != value { value = parsed }
        }
        .onChange(of: value) { _, new in
            if (Self.parse(text) ?? 0) != new { text = Self.format(new) }
        }
        .onChange(of: focused) { _, now in
            if !now { text = Self.format(value) }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if focused {
                    Spacer()
                    Button(T("water.at.done")) { focused = false }
                }
            }
        }
    }

    /// Plus und Minus wirken erst, wenn eine Zahl dasteht: Aus dem leeren Feld wird nie durch Tippen auf Plus ein Messwert.
    private func stepButton(_ symbol: String, up: Bool) -> some View {
        Button {
            Haptics.tick()
            value = Self.stepped(value, up: up)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(FangStyle.chartreuse)
                .frame(width: 56, height: 56)
                .background(Circle().fill(FangStyle.petrolSoft))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(value <= 0)
        .opacity(value > 0 ? 1 : 0.4)
        .accessibilityLabel(T(up ? "measure.more" : "measure.less"))
    }
}
