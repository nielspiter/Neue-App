import SwiftUI
import PhotoCore

// Motiv der App: „Die Wasserlinie ist das Maßband.“ Ein Maßband liegt als Wasseroberfläche da, darunter schwimmt der Fang in
// seiner wahren Länge, Maulspitze bei 0. Gemessen = voller Fisch, nur geschätzt = Umriss.

// MARK: - Fisch zeichnen

enum FishPainter {
    enum Look { case solid, outline, dashed }

    /// Zeichnet den Fisch mit der Maulspitze bei `mouth`, `width` Punkte lang.
    static func draw(_ drawing: FishDrawing, in context: GraphicsContext, mouth: CGPoint, width: CGFloat, look: Look = .solid) {
        guard width > 1 else { return }
        let scale = width / 100
        var layer = context
        layer.translateBy(x: mouth.x, y: mouth.y)
        layer.scaleBy(x: scale, y: scale)
        let light = GraphicsContext.Shading.color(FangStyle.fish)
        let ink = GraphicsContext.Shading.color(FangStyle.fishInk)
        let eyeBox = CGRect(x: drawing.eye.x - drawing.eyeRadius, y: drawing.eye.y - drawing.eyeRadius,
                            width: drawing.eyeRadius * 2, height: drawing.eyeRadius * 2)
        // Sehr kleine Fische tragen keine feinen Striche, sonst werden sie zu Flecken.
        let fine = width >= 44
        switch look {
        case .solid:
            layer.fill(drawing.fins, with: .color(FangStyle.fish.opacity(0.62)))
            layer.fill(drawing.body, with: light)
            if !drawing.bars.isEmpty {
                layer.stroke(drawing.bars, with: .color(FangStyle.fishInk.opacity(0.30)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
            if fine {
                for spot in drawing.spots {
                    let box = CGRect(x: spot.x - 1.05, y: spot.y - 0.8, width: 2.1, height: 1.6)
                    layer.fill(Path(ellipseIn: box), with: .color(FangStyle.fishInk.opacity(0.38)))
                }
                layer.stroke(drawing.marks, with: .color(FangStyle.fishInk.opacity(0.55)), style: StrokeStyle(lineWidth: 0.6, lineCap: .round))
            }
            layer.stroke(drawing.feelers, with: light, style: StrokeStyle(lineWidth: 0.7, lineCap: .round))
            layer.fill(Path(ellipseIn: eyeBox), with: ink)
        case .outline:
            let line = 1.3 / scale
            layer.fill(drawing.fins, with: .color(FangStyle.fish.opacity(0.10)))
            layer.stroke(drawing.fins, with: light, lineWidth: line)
            layer.fill(drawing.body, with: ink)
            layer.fill(drawing.body, with: .color(FangStyle.fish.opacity(0.12)))
            layer.stroke(drawing.body, with: light, lineWidth: line)
            if fine {
                layer.stroke(drawing.marks, with: .color(FangStyle.fish.opacity(0.55)), style: StrokeStyle(lineWidth: 0.6, lineCap: .round))
            }
            layer.stroke(drawing.feelers, with: light, lineWidth: line)
            layer.fill(Path(ellipseIn: eyeBox), with: light)
        case .dashed:
            let style = StrokeStyle(lineWidth: 1.6 / scale, lineCap: .round, dash: [5 / scale, 5 / scale])
            layer.stroke(drawing.body, with: .color(FangStyle.fish.opacity(0.85)), style: style)
            layer.stroke(drawing.fins, with: .color(FangStyle.fish.opacity(0.5)), style: style)
        }
    }
}

/// Ein Fisch in fester Breite (Punkte), so hoch wie seine Zeichnung.
struct FishView: View {
    let species: FishSpecies
    let width: CGFloat
    var look: FishPainter.Look = .solid
    /// Luft rundum, damit Umrisse nicht an der Kante abgeschnitten werden.
    private static let inset: CGFloat = 2

    var body: some View {
        let drawing = FishFigure.of(species).drawing
        let height = width * drawing.ratio
        Canvas { context, _ in
            let mouth = CGPoint(x: Self.inset, y: Self.inset - drawing.top * width / 100)
            FishPainter.draw(drawing, in: context, mouth: mouth, width: width, look: look)
        }
        .frame(width: width + Self.inset * 2, height: height + Self.inset * 2)
        .padding(-Self.inset)
        .accessibilityHidden(true)
    }
}

// MARK: - Wasser

/// Das Wasser unter dem Band: oben hell, nach unten tief.
struct WaterFill: View {
    var body: some View {
        LinearGradient(colors: [FangStyle.waterTop, FangStyle.waterDeep], startPoint: .top, endPoint: .bottom)
            .accessibilityHidden(true)
    }
}

/// Fisch auf dem Maßstab des Bands: füllt die Breite zwischen den Seitenrändern, 0 links, `top` cm rechts.
struct FishOnTape: View {
    let species: FishSpecies
    let length: Double
    /// Ende des Bands in cm.
    let top: Double
    var look: FishPainter.Look = .solid
    /// Schonmaß als gestrichelte Linie durch das Wasser, 0 = keine.
    var minSize: Double = 0
    var progress: Double = 1
    private static let inset: CGFloat = 3

    var body: some View {
        let drawing = FishFigure.of(species).drawing
        let share = CGFloat(TapeMath.position(length, max: top))
        let aspect = 1 / max(share * drawing.ratio, 0.01)
        Color.clear
            .aspectRatio(aspect, contentMode: .fit)
            .frame(maxWidth: .infinity)
            // Höhe folgt immer der Breite, sonst stimmte der Maßstab nicht.
            .fixedSize(horizontal: false, vertical: true)
            .overlay {
                Canvas { context, size in
                    let width = (size.width - Self.inset * 2) * share
                    let mouth = CGPoint(x: Self.inset, y: Self.inset - drawing.top * width / 100)
                    FishPainter.draw(drawing, in: context, mouth: mouth, width: width, look: look)
                }
                .padding(-Self.inset)
                .mask {
                    Rectangle()
                        .padding(-Self.inset)
                        .scaleEffect(x: max(CGFloat(progress), 0.001), y: 1, anchor: .leading)
                }
            }
            .overlay {
                if minSize > 0, minSize <= top {
                    GeometryReader { geo in
                        let x = geo.size.width * CGFloat(TapeMath.position(minSize, max: top))
                        Path { path in
                            path.move(to: CGPoint(x: x, y: -18))
                            path.addLine(to: CGPoint(x: x, y: geo.size.height + 10))
                        }
                        .stroke(FangStyle.notchInWater, style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                    }
                }
            }
            .accessibilityHidden(true)
    }
}

/// Kopf eines Fangs: Foto über die ganze Breite, das Maßband als Wasserlinie, darunter der Fisch in seiner Länge mit Name und Zahl.
/// Auf der Fangkarte fährt das Band beim Öffnen aus; beim Überschreiten des Schonmaßes tippt das iPhone kurz.
struct CatchHero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage?
    var photoHeight: CGFloat = 240
    let species: FishSpecies
    let name: String
    /// `nil` oder 0 = Länge unbekannt.
    let length: Double?
    var range: ClosedRange<Double>? = nil
    var measured = true
    var minSize: Double = 0
    /// Große Zahl, z. B. „78“ oder „61–67“.
    let number: String
    let unit: String
    /// Kleine Zeile über dem Namen, z. B. „Dein längster Fang“.
    var label: String? = nil
    var details: [String] = []
    var animates = false

    @State private var progress = 1.0
    @State private var started = false

    private var known: Double { max(length ?? 0, 0) }
    private var top: Double { TapeMath.heroMax(length: known, range: range, minSize: minSize) }

    var body: some View {
        VStack(spacing: 0) {
            if let image {
                FangStyle.photoBackdrop
                    .frame(height: photoHeight)
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .clipped()
                    .accessibilityHidden(true)
            }
            MeasureTape(top: top, length: known > 0 ? known : nil, range: range, minSize: minSize, progress: progress)
            VStack(alignment: .leading, spacing: 0) {
                if known > 0 {
                    FishOnTape(species: species, length: known, top: top, look: measured ? .solid : .outline, minSize: minSize,
                               progress: progress)
                        .padding(.bottom, 12)
                }
                CatchCaption(label: label, name: name, number: number, unit: unit, details: details)
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 18)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(WaterFill())
        }
        .task { await unroll() }
        .onChange(of: length) { old, new in
            if TapeMath.crosses(from: old ?? 0, to: new ?? 0, minSize: minSize) { Haptics.tap() }
        }
    }

    @MainActor
    private func unroll() async {
        guard animates, !started else { return }
        started = true
        guard !reduceMotion, known > 0 else { return }
        progress = 0
        // Ein Bild Pause, damit der Anfang bei 0 wirklich gezeichnet ist.
        try? await Task.sleep(for: .milliseconds(40))
        withAnimation(.linear(duration: TapeMath.duration)) { progress = 1 }
        guard let wait = TapeMath.crossing(length: known, minSize: minSize) else { return }
        try? await Task.sleep(for: .seconds(wait))
        if !Task.isCancelled { Haptics.tap() }
    }
}

/// Name links, große Zahl rechts, darunter die Angaben. Passt beides nicht nebeneinander, stehen sie untereinander.
struct CatchCaption: View {
    var label: String? = nil
    let name: String
    let number: String
    let unit: String
    var details: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            if let label {
                Text(label)
                    .font(FangStyle.text(.subheadline, bold: true))
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    nameText.lineLimit(1).fixedSize()
                    Spacer(minLength: 8)
                    numberText.fixedSize()
                }
                VStack(alignment: .leading, spacing: 0) {
                    nameText.wholeWords(name, lines: 3)
                    numberText
                }
            }
            ForEach(details, id: \.self) { line in
                Text(line)
                    .font(FangStyle.text(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(FangStyle.onWater)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var nameText: some View {
        Text(name)
            .font(FangStyle.display(24, relativeTo: .title2))
            .accessibilityAddTraits(.isHeader)
    }

    private var numberText: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(number)
                .font(FangStyle.display(56, relativeTo: .largeTitle))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
            if !unit.isEmpty {
                Text(unit)
                    .font(FangStyle.text(.body, bold: true))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
    }
}

// MARK: - Leere Seiten

/// Leere Seite: das Band liegt bereit, im Wasser der gestrichelte Platz für den ersten Fisch, dazu ein eigener Satz und ein Knopf.
struct EmptyWater: View {
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            MeasureTape(top: TapeMath.standard, length: nil, range: nil, minSize: 0)
            VStack(alignment: .leading, spacing: 10) {
                FishOnTape(species: .pike, length: 78, top: TapeMath.standard, look: .dashed)
                    .padding(.bottom, 14)
                Text(title)
                    .font(FangStyle.display(28, relativeTo: .title))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(FangStyle.text(.body))
                    .fixedSize(horizontal: false, vertical: true)
                if let actionTitle {
                    Button(actionTitle, action: action)
                        .buttonStyle(FangWaterButtonStyle())
                        .padding(.top, 10)
                }
            }
            .foregroundStyle(FangStyle.onWater)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 26)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(WaterFill())
        }
    }
}

/// Knopf im Wasser: weiße Pille mit dunkler Schrift, hell wie dunkel gleich gut zu sehen.
struct FangWaterButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.text(.headline, bold: true))
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            .foregroundStyle(FangStyle.dynamic(light: 0x064953, dark: 0x04262D))
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Capsule().fill(Color.white))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .contentShape(Capsule())
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// Zweiter Weg im Wasser: nur Text, große Tippfläche.
struct FangWaterLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.text(.body, bold: true))
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            .foregroundStyle(FangStyle.onWater)
            .frame(maxWidth: .infinity, minHeight: 48)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

// MARK: - Schwarm

/// Die Fische eines Gewässers im gleichen Maßstab (reine Logik, getestet).
enum Shoal {
    struct Fish: Identifiable, Equatable {
        let id: Int
        let species: FishSpecies
        let lengthCm: Double
        let measured: Bool
    }

    /// Längste zuerst, höchstens `limit`. Fänge ohne Länge lassen sich nicht zeichnen und zählen zu `hidden`.
    static func fish(_ catches: [Catch], limit: Int = 12) -> (shown: [Fish], hidden: Int) {
        let known = catches.filter { $0.lengthCm > 0 }.sorted { $0.lengthCm > $1.lengthCm }
        let shown = known.prefix(max(limit, 0)).enumerated().map { index, item in
            Fish(id: index, species: item.fishSpecies, lengthCm: item.lengthCm, measured: item.measured)
        }
        return (shown, catches.count - shown.count)
    }

    /// Punkte je Zentimeter: für alle Gewässer gleich, nur bei Fischen über 150 cm kleiner, damit sie auf den Schirm passen.
    static func pointsPerCm(longest: Double) -> CGFloat {
        CGFloat(2.2 * min(1, 150 / max(longest, 1)))
    }
}

/// Wasserstreifen mit allen Fischen im wahren Verhältnis zueinander.
struct ShoalWater: View {
    let fish: [Shoal.Fish]
    let pointsPerCm: CGFloat

    var body: some View {
        ShoalLayout(spacing: 18, rowSpacing: 12) {
            ForEach(fish) { item in
                FishView(species: item.species, width: CGFloat(item.lengthCm) * pointsPerCm, look: item.measured ? .solid : .outline)
            }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(WaterFill())
        .accessibilityHidden(true)
    }
}

/// Reihen von links nach rechts, in jeder Reihe mittig ausgerichtet.
struct ShoalLayout: Layout {
    var spacing: CGFloat = 16
    var rowSpacing: CGFloat = 10

    /// Lage der Felder und Gesamthöhe (reine Rechnung, getestet).
    static func arrange(_ sizes: [CGSize], width: CGFloat, spacing: CGFloat, rowSpacing: CGFloat) -> (frames: [CGRect], height: CGFloat) {
        var frames: [CGRect] = []
        var row: [Int] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        func closeRow() {
            for index in row { frames[index].origin.y = y + (rowHeight - frames[index].height) / 2 }
            y += rowHeight
            row = []
            x = 0
            rowHeight = 0
        }

        for (index, size) in sizes.enumerated() {
            if !row.isEmpty, x + size.width > width {
                closeRow()
                y += rowSpacing
            }
            frames.append(CGRect(x: x, y: 0, width: size.width, height: size.height))
            row.append(index)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        closeRow()
        return (frames, y)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 353
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let result = Self.arrange(sizes, width: width, spacing: spacing, rowSpacing: rowSpacing)
        return CGSize(width: width, height: result.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let result = Self.arrange(sizes, width: bounds.width, spacing: spacing, rowSpacing: rowSpacing)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                                  anchor: .topLeading, proposal: ProposedViewSize(frame.size))
        }
    }
}

// MARK: - Fangzeile

/// Gelesene Fangfotos, damit Listen beim Rollen nicht jedes Bild neu lesen.
@MainActor
enum FangPhoto {
    private static let cache: NSCache<NSData, UIImage> = {
        let cache = NSCache<NSData, UIImage>()
        cache.countLimit = 80
        return cache
    }()

    static func image(_ data: Data?) -> UIImage? {
        guard let data, !data.isEmpty else { return nil }
        let key = data as NSData
        if let hit = cache.object(forKey: key) { return hit }
        guard let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Kleines Bild einer Zeile: das eigene Foto, sonst der gezeichnete Fisch im Wasser.
struct CatchThumb: View {
    let item: Catch
    var size: CGFloat = 72

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous)
        Group {
            if let image = FangPhoto.image(item.photo) {
                Color.clear
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .overlay(shape.strokeBorder(FangStyle.ink.opacity(0.10), lineWidth: 1))
            } else {
                FishThumb(species: item.fishSpecies, size: size, look: item.measured ? .solid : .outline)
            }
        }
        .frame(width: size, height: size)
        .clipShape(shape)
        .accessibilityHidden(true)
    }
}

/// Die Art als kleines Bild im Wasser.
struct FishThumb: View {
    let species: FishSpecies
    var size: CGFloat = 56
    var look: FishPainter.Look = .solid

    var body: some View {
        WaterFill()
            .overlay { FishView(species: species, width: size * 0.78, look: look) }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Ein Fang als Zeile: Bild, Art, wann und wo, Länge rechts und als Balken im gemeinsamen 100-cm-Maßstab.
struct CatchRow: View {
    let item: Catch
    /// Zweite Zeile, z. B. „22. Dez. · Ammersee“.
    let detail: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
        layout {
            CatchThumb(item: item, size: stacked ? 96 : 72)
            VStack(alignment: .leading, spacing: 3) {
                FangStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(item.displaySpecies)
                        .font(FangStyle.text(.body, bold: true))
                        .wholeWords(item.displaySpecies)
                    if !stacked { Spacer(minLength: 4) }
                    length
                }
                Text(detail)
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.sub)
                    .lineLimit(stacked ? 4 : 2)
                if item.lengthCm > 0 {
                    LengthBar(lengthCm: item.lengthCm, minCm: item.minSizeCm, measured: item.measured)
                }
                if let note = CatchTable.note(item.verdict) {
                    Text(note).font(FangStyle.label(13)).foregroundStyle(VerdictBanner.color(item.verdict))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(FangStyle.ink)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var length: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(CatchTable.cmText(lengthCm: item.lengthCm, measured: item.measured))
                .font(.system(size: FangStyle.capped(24, UIFontMetrics(forTextStyle: .title3).scaledValue(for: 24)), weight: .regular))
                .monospacedDigit()
            if item.lengthCm > 0 { Text(T("table.cm")).font(FangStyle.text(.footnote)) }
        }
        .lineLimit(1)
        .fixedSize()
    }
}

extension String {
    /// Leerzeichen, an denen nicht umgebrochen wird („22. Dez.“, „78 cm“).
    var glued: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}
