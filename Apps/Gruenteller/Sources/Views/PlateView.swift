import SwiftUI
import PhotoCore

/// Ein Tortenstück mit runden Ecken und gerader Fuge. `index` 0 zeigt nach oben, dann im Uhrzeigersinn (je 60 Grad).
/// `reach` = Anteil des Radius, `gap` = Breite der Fuge.
struct PlateWedge: Shape {
    let index: Int
    var reach: CGFloat = 1
    var gap: CGFloat = 5
    var corner: CGFloat = 9

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(reach, gap) }
        set { reach = newValue.first; gap = newValue.second }
    }

    static func angle(_ index: Int) -> CGFloat { CGFloat(index) * .pi / 3 }

    /// Punkt im Abstand `radius` von der Mitte; Winkel 0 zeigt nach oben.
    static func place(_ angle: CGFloat, _ radius: CGFloat) -> CGSize {
        CGSize(width: sin(angle) * radius, height: -cos(angle) * radius)
    }

    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2 * reach
        var path = Path()
        guard radius > max(gap, 2) else { return path }
        let center = CGPoint(x: rect.midX, y: rect.midY)
        func polar(_ angle: CGFloat, _ distance: CGFloat) -> CGPoint {
            CGPoint(x: center.x + sin(angle) * distance, y: center.y - cos(angle) * distance)
        }
        func toward(_ from: CGPoint, _ to: CGPoint, _ distance: CGFloat) -> CGPoint {
            let length = max(hypot(to.x - from.x, to.y - from.y), 0.001)
            return CGPoint(x: from.x + (to.x - from.x) * distance / length, y: from.y + (to.y - from.y) * distance / length)
        }
        let middle = Self.angle(index)
        let half = CGFloat.pi / 6
        let shift = asin(gap / 2 / radius)
        let start = middle - half + shift
        let end = middle + half - shift
        let round = min(corner, radius * 0.22)
        let apex = polar(middle, gap / 2 / sin(half))
        let left = polar(start, radius)
        let right = polar(end, radius)

        path.move(to: toward(apex, left, round / 2))
        path.addLine(to: toward(left, apex, round))
        path.addQuadCurve(to: polar(start + round / radius, radius), control: left)
        path.addArc(center: center, radius: radius,
                    startAngle: .radians(Double(start + round / radius) - .pi / 2),
                    endAngle: .radians(Double(end - round / radius) - .pi / 2), clockwise: false)
        path.addQuadCurve(to: toward(right, apex, round), control: right)
        path.addLine(to: toward(apex, right, round / 2))
        path.addQuadCurve(to: toward(apex, left, round / 2), control: apex)
        path.closeSubpath()
        return path
    }
}

/// Der Teller mit sechs Feldern. Nur die Füllhöhe zeigt die Menge. Woher eine Angabe kommt, steht im Blatt
/// des Nährstoffs, nicht auf dem Teller.
struct PlateView: View {
    @Environment(\.colorScheme) private var scheme
    let radius: CGFloat
    var fields: [Nutrient: PlateField] = PlateField.allEmpty
    /// Foto je Feld (Wochenteller); am Ergebnis der Ausschnitt mit der Zutat, die den Nährstoff liefert.
    var pictures: [Nutrient: UIImage] = [:]
    /// Bild oder Name je Feld ohne Foto.
    var motifs: [Nutrient: FieldMotif] = [:]
    /// Ein Foto über alle Felder (Ergebnis).
    var whole: UIImage?
    var gap: CGFloat = 5
    /// Dieses offene Feld trägt neben seinem Plus auch seinen Namen (Einstieg, Verlauf).
    var named: Nutrient?
    /// Offene Felder ohne Plus, weil dort eine Zahl steht (Richtwerte).
    var numbered: Set<Nutrient> = []
    /// Felder mit schwarzem Rand: Um sie geht es gerade. Nie für einen Füllstand.
    var outlined: Set<Nutrient> = []
    /// Blasser Teller mit dem Wort „Beispiel“ für leere Seiten.
    var isExample = false
    /// 0 = ganzes Foto, 1 = in Felder geteilt (nur Ergebnis).
    var cut: CGFloat = 1
    /// Worte je Feld für VoiceOver, z. B. „noch Platz“.
    var words: [Nutrient: String] = [:]
    var onTap: ((Nutrient) -> Void)?

    private var well: CGFloat { radius * 0.84 }

    var body: some View {
        ZStack {
            china
            ZStack {
                ForEach(Array(Nutrient.plateOrder.enumerated()), id: \.element) { index, nutrient in
                    field(nutrient, index: index)
                }
            }
            .saturation(isExample ? 0.8 : 1)
            .opacity(isExample ? 0.42 : 1)
            if isExample { exampleMark }
            if let named { nameMark(named) }
        }
        .frame(width: radius * 2, height: radius * 2)
        .modifier(PlateSpeech(isWhole: onTap == nil, label: summary))
    }

    private var exampleMark: some View {
        Text(T("plate.example"))
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Gruen.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(Gruen.page, in: Capsule())
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var summary: String {
        if isExample { return T("welcome.plate") }
        return Nutrient.plateOrder.map { "\($0.title): \(words[$0] ?? "")" }.joined(separator: ", ")
    }

    private func position(_ nutrient: Nutrient, _ share: CGFloat) -> CGSize {
        PlateWedge.place(PlateWedge.angle(Nutrient.plateOrder.firstIndex(of: nutrient) ?? 0), well * share)
    }

    /// Der Name steht außen neben dem Plus: in der unteren Hälfte darunter, in der oberen darüber.
    private func nameMark(_ nutrient: Nutrient) -> some View {
        let mark = position(nutrient, openShare(nutrient))
        let step: CGFloat = mark.height < 0 ? -radius * 0.203 : radius * 0.203
        return Text(nutrient.title)
            .font(.system(size: max(radius * 0.084, 12), weight: .semibold))
            .foregroundStyle(Gruen.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: well * 0.8)
            .offset(x: mark.width, y: mark.height + step)
            .accessibilityHidden(true)
    }

    private func openShare(_ nutrient: Nutrient) -> CGFloat { named == nutrient ? 0.54 : 0.6 }

    /// Das eine Zeichen für ein offenes Feld, auf jeder Seite gleich: graue Mulde mit feinem Plus.
    private var openMark: some View {
        Image(systemName: "plus")
            .font(.system(size: max(radius * 0.15, 8), weight: .medium))
            .foregroundStyle(Gruen.mute)
    }

    private var china: some View {
        ZStack {
            Ellipse()
                .fill(Gruen.shade(scheme))
                .frame(width: radius * 1.94, height: radius * 1.92)
                .offset(y: radius * 0.07)
                .blur(radius: radius * 0.06)
            Circle().fill(RadialGradient(colors: [Gruen.rimLight, Gruen.rimShade], center: UnitPoint(x: 0.38, y: 0.3),
                                         startRadius: 0, endRadius: radius * 1.7))
            Circle().strokeBorder(Gruen.outline, lineWidth: 1.2)
            Circle()
                .fill(RadialGradient(stops: [.init(color: Gruen.wellLight, location: 0.9), .init(color: Gruen.wellShade, location: 1)],
                                     center: .center, startRadius: 0, endRadius: radius * 0.885))
                .frame(width: radius * 1.77, height: radius * 1.77)
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func field(_ nutrient: Nutrient, index: Int) -> some View {
        let shape = ZStack {
            fieldShape(nutrient, index: index)
        }
        .frame(width: well * 2, height: well * 2)
        if let onTap {
            shape
                .contentShape(PlateWedge(index: index, gap: gap))
                .onTapGesture { onTap(nutrient) }
                .accessibilityElement(children: .ignore)
                .contentShape(.accessibility, PlateWedge(index: index, gap: gap))
                .accessibilityLabel("\(nutrient.title), \(words[nutrient] ?? "")")
                .accessibilityHint(T("plate.hint"))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onTap(nutrient) }
        } else {
            shape
        }
    }

    @ViewBuilder
    private func fieldShape(_ nutrient: Nutrient, index: Int) -> some View {
        let state = fields[nutrient] ?? .empty
        let target: CGFloat = state.level == 2 ? 1 : state.level == 1 ? 0.64 : 0
        let isOwn = state.level > 0 && state.source == .own
        let shownGap = whole == nil ? gap : gap * cut
        if state.level < 2 {
            PlateWedge(index: index, gap: shownGap).fill(Gruen.hole)
        }
        if let whole {
            // Vor dem Teilen liegt das ganze Foto auf dem Teller; danach schrumpfen die schwachen Felder.
            let photoTarget: CGFloat = isOwn ? 0 : target
            picture(whole, side: well * 2, at: .zero)
                .clipShape(PlateWedge(index: index, reach: 1 - (1 - photoTarget) * cut, gap: shownGap))
            if photoTarget > 0, let detail = pictures[nutrient] {
                // Nach dem Teilen zeigt das Feld die Stelle im Foto, die den Nährstoff vor allem liefert.
                picture(detail, side: well * target * 1.2, at: PlateWedge.place(PlateWedge.angle(index), well * target * 0.58))
                    .clipShape(PlateWedge(index: index, reach: target, gap: gap))
                    .opacity(cut)
            }
        }
        if state.level > 0 {
            if isOwn {
                FieldMotifView(motif: motifs[nutrient], index: index, radius: well, reach: target, gap: gap,
                               showsNames: radius >= 80)
                    .opacity(whole == nil ? 1 : cut)
            } else if whole == nil {
                if let image = pictures[nutrient] {
                    picture(image, side: well * target * 1.2, at: PlateWedge.place(PlateWedge.angle(index), well * target * 0.58))
                        .clipShape(PlateWedge(index: index, reach: target, gap: gap))
                } else {
                    PlateWedge(index: index, reach: target, gap: gap).fill(Gruen.quiet)
                }
            }
        }
        if state.level == 0, !numbered.contains(nutrient) {
            openMark
                .offset(position(nutrient, openShare(nutrient)))
                .opacity(whole == nil ? 1 : cut)
        }
        // Zuletzt, über dem Inhalt: So ist der Rand um volle und leere Felder gleich stark.
        if outlined.contains(nutrient) {
            PlateWedge(index: index, gap: shownGap)
                .stroke(Gruen.ink, style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))
        }
    }

    private func picture(_ image: UIImage, side: CGFloat, at offset: CGSize) -> some View {
        Color.clear
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: side, height: side)
                    .clipped()
                    .offset(offset)
            }
    }

}

/// Der Beispielteller mit echten Fotos: am Einstieg kräftig, auf leeren Seiten blass und als Beispiel benannt.
@MainActor
enum SamplePlate {
    static let fields: [Nutrient: PlateField] = {
        let photo = PlateField(level: 2, source: .photo(UUID()))
        return [
            .iron: photo, .protein: photo, .omega3: photo, .calcium: PlateField(level: 1, source: .photo(UUID())),
            .b12: PlateField(level: 2, source: .own), .iodine: .empty
        ]
    }()

    static let pictures: [Nutrient: UIImage] = {
        var out: [Nutrient: UIImage] = [:]
        out[.iron] = PlatePhotos.sample("demo-linsen")
        out[.protein] = PlatePhotos.sample("demo-tofu")
        out[.omega3] = PlatePhotos.sample("demo-brei")
        out[.calcium] = PlatePhotos.sample("demo-gruenkohl")
        return out
    }()

    static let motifs: [Nutrient: FieldMotif] = [.b12: .picture(.supplement)]

    static func pale(radius: CGFloat, words: [Nutrient: String] = [:], onTap: ((Nutrient) -> Void)? = nil) -> PlateView {
        PlateView(radius: radius, fields: fields, pictures: pictures, motifs: motifs, isExample: true, words: words, onTap: onTap)
    }
}

/// Ohne tippbare Felder ist der Teller ein einziges Bild mit einer Beschreibung.
private struct PlateSpeech: ViewModifier {
    let isWhole: Bool
    let label: String

    func body(content: Content) -> some View {
        if isWhole {
            content
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label)
                .accessibilityAddTraits(.isImage)
        } else {
            content.accessibilityElement(children: .contain)
        }
    }
}

/// Teller mit den sechs Namen ringsum. Die Wörter stehen in den Ecken, die der runde Teller frei lässt.
struct NamedPlate: View {
    let plate: PlateView
    /// Kleines Wort unter dem Namen, z. B. „gut“.
    var words: [Nutrient: String] = [:]
    var nameFont: Font = .callout.weight(.semibold)

    private var rowHeight: CGFloat { words.isEmpty ? 26 : 44 }

    var body: some View {
        let radius = plate.radius
        ZStack(alignment: .top) {
            plate.padding(.top, rowHeight)
            // Unten bündig: Ohne kleines Wort säße der Name sonst zu weit über dem Teller.
            label(.protein, .center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(height: rowHeight - 5, alignment: .bottom)
            label(.iron, .leading).padding(.top, rowHeight + radius * 0.22 - 15)
            label(.b12, .trailing).padding(.top, rowHeight + radius * 0.22 - 15)
            label(.omega3, .leading).padding(.top, rowHeight + radius * 1.84 - 15)
            label(.iodine, .trailing).padding(.top, rowHeight + radius * 1.84 - 15)
            label(.calcium, .center).padding(.top, rowHeight + radius * 2 + 10)
        }
        .frame(maxWidth: .infinity)
        // Die Wörter liegen am Bild und wachsen nur so weit, wie Platz ist; ab großer Schrift gibt es die Liste.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func label(_ nutrient: Nutrient, _ side: HorizontalAlignment) -> some View {
        let edge: Alignment = side == .leading ? .leading : side == .trailing ? .trailing : .center
        return VStack(alignment: side, spacing: 0) {
            Text(nutrient.title).font(nameFont).foregroundStyle(Gruen.ink)
            if let word = words[nutrient] { Text(word).font(.footnote).foregroundStyle(Gruen.mute) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, alignment: edge)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Kleiner Teller neben einer Zeile: zeigt nur das Feld eines Nährstoffs und wie voll es ist.
struct MiniPlate: View {
    let nutrient: Nutrient
    let level: Int
    var size: CGFloat = 36
    /// Zeigt nur, welches Feld gemeint ist, keinen Füllstand (Richtwerte).
    var isFocus = false

    var body: some View {
        let index = Nutrient.plateOrder.firstIndex(of: nutrient) ?? 0
        ZStack {
            Circle().fill(Gruen.soft)
            Circle().strokeBorder(Gruen.quiet, lineWidth: 1.3)
            Group {
                PlateWedge(index: index, gap: 0.8, corner: 1).fill(Gruen.hole)
                if level > 0 {
                    PlateWedge(index: index, reach: level == 2 ? 1 : 0.66, gap: 0.8, corner: 1).fill(Gruen.ink)
                }
                if isFocus {
                    PlateWedge(index: index, gap: 0.8, corner: 1)
                        .stroke(Gruen.ink, style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
                }
            }
            .padding(2.5)
            if level == 0, !isFocus {
                Image(systemName: "plus")
                    .font(.system(size: size * 0.2, weight: .bold))
                    .foregroundStyle(Gruen.mute)
                    .offset(PlateWedge.place(PlateWedge.angle(index), size * 0.3))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Richtwerte als Zahlen in den Feldern.
struct TargetNumbers: View {
    let targets: NutrientTargets
    let visible: Set<Nutrient>
    let radius: CGFloat

    var body: some View {
        ZStack {
            ForEach(Nutrient.plateOrder.filter { visible.contains($0) }) { nutrient in
                let index = Nutrient.plateOrder.firstIndex(of: nutrient) ?? 0
                let parts = nutrient.parts(targets.daily[nutrient])
                VStack(spacing: -1) {
                    Text(parts.0).font(.system(size: max(radius * 0.18, 17))).foregroundStyle(Gruen.ink)
                    Text(parts.1).font(.system(size: radius < 100 ? 11 : 13)).foregroundStyle(Gruen.mute)
                }
                .offset(PlateWedge.place(PlateWedge.angle(index), radius * 0.6))
                .transition(.opacity)
            }
        }
        .frame(width: radius * 2, height: radius * 2)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Leerer Teller mit den Richtwerten eines Tages.
struct TargetPlate: View {
    let targets: NutrientTargets
    /// So viele Felder sind schon beschriftet (Aufbau nach dem Fragebogen).
    var shown = 6
    var radius: CGFloat = 134
    /// Was eine Ergänzung deckt: Das Feld ist voll statt mit Zahl.
    var covered: Set<Nutrient> = []

    private var motifs: [Nutrient: FieldMotif] {
        Dictionary(uniqueKeysWithValues: covered.map { ($0, FieldMotif.picture(.supplement)) })
    }

    private var fields: [Nutrient: PlateField] {
        Dictionary(uniqueKeysWithValues: Nutrient.allCases.map { ($0, covered.contains($0) ? PlateField(level: 2, source: .own) : .empty) })
    }

    var body: some View {
        NamedPlate(plate: PlateView(radius: radius, fields: fields, motifs: motifs, numbered: Set(Nutrient.allCases), words: values))
            .overlay(alignment: .top) {
                TargetNumbers(targets: targets, visible: visible, radius: radius).padding(.top, 26)
            }
    }

    private var visible: Set<Nutrient> { Set(Nutrient.plateOrder.prefix(shown)).subtracting(covered) }

    private var values: [Nutrient: String] {
        Dictionary(uniqueKeysWithValues: Nutrient.allCases.map { nutrient -> (Nutrient, String) in
            let value = nutrient.format(targets.daily[nutrient])
            return (nutrient, covered.contains(nutrient) ? value + ", " + T("plate.legend.own") : value)
        })
    }
}

/// Die sechs Nährstoffe als Liste mit kleinen Tellern (größte Schrift, und überall, wo Worte gebraucht werden).
struct NutrientList: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let levels: [Nutrient: Int]
    let words: [Nutrient: String]
    let order: [Nutrient]
    var onTap: ((Nutrient) -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(order) { nutrient in
                if let onTap {
                    Button { onTap(nutrient) } label: { row(nutrient) }.buttonStyle(.plain)
                } else {
                    // Kein gesperrter Knopf: der würde die Zeile blass machen.
                    row(nutrient)
                }
                Rule()
            }
        }
    }

    private func row(_ nutrient: Nutrient) -> some View {
        HStack(spacing: 16) {
            MiniPlate(nutrient: nutrient, level: levels[nutrient] ?? 0, size: typeSize.isAccessibilitySize ? 54 : 36)
            VStack(alignment: .leading, spacing: 0) {
                Text(nutrient.title).font(.body.weight(.semibold)).foregroundStyle(Gruen.ink)
                Text(words[nutrient] ?? "").font(typeSize.isAccessibilitySize ? .callout : .footnote).foregroundStyle(Gruen.mute)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
