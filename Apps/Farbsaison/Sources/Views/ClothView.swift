import SwiftUI
import UIKit
import PhotoCore

/// Umgelegtes Tuch für das eigene Foto: Farbe, weiche Falten vom Hals nach unten und feines Gewebe.
struct ClothView: View {
    let color: UInt32
    var center: CGFloat = 0.5

    var body: some View {
        let shape = DrapeShape(center: center)
        shape
            .fill(Color(hex: color))
            .overlay { ClothFolds(center: center).clipShape(shape) }
            .overlay { Weave().clipShape(shape) }
    }
}

/// Falten als weiche helle und dunkle Bahnen; der Farbton bleibt, nur die Helligkeit spielt.
private struct ClothFolds: View {
    let center: CGFloat
    /// Unterkante links und rechts (Anteil der Breite), Deckkraft, hell oder dunkel.
    private struct Fold {
        let from: CGFloat
        let to: CGFloat
        let opacity: Double
        let isLight: Bool
    }

    private static let folds: [Fold] = [
        Fold(from: 0.08, to: 0.22, opacity: 0.13, isLight: false),
        Fold(from: 0.29, to: 0.37, opacity: 0.11, isLight: true),
        Fold(from: 0.42, to: 0.48, opacity: 0.10, isLight: false),
        Fold(from: 0.54, to: 0.60, opacity: 0.11, isLight: true),
        Fold(from: 0.64, to: 0.73, opacity: 0.12, isLight: false),
        Fold(from: 0.84, to: 0.95, opacity: 0.10, isLight: true)
    ]

    var body: some View {
        Canvas { context, size in
            context.addFilter(.blur(radius: 9))
            let neck = size.width * min(max(center, 0.3), 0.7)
            for fold in Self.folds {
                let left = size.width * fold.from
                let right = size.width * fold.to
                let top = neck + (left - neck) * 0.42
                var path = Path()
                path.move(to: CGPoint(x: top, y: 20))
                path.addQuadCurve(to: CGPoint(x: left, y: size.height), control: CGPoint(x: (top + left) / 2 - 4, y: size.height * 0.45))
                path.addLine(to: CGPoint(x: right, y: size.height))
                path.addQuadCurve(to: CGPoint(x: top + 10, y: 24), control: CGPoint(x: (top + right) / 2 + 6, y: size.height * 0.45))
                path.closeSubpath()
                let shade: Color = fold.isLight ? .white : .black
                context.fill(path, with: .color(shade.opacity(fold.opacity)))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Das eigene Foto mit einem Tuch unter dem Kinn; `other` liegt links daneben zum Vergleichen.
/// Ohne Foto ein Beispielmensch, sichtbar als „Beispielbild“ gekennzeichnet.
struct DrapeStage: View {
    let photo: UIImage?
    let face: FaceSpot?
    let size: CGSize
    let color: UInt32
    var other: UInt32? = nil
    /// Abstand des Schilds „Beispielbild“ von oben; `nil`, wenn es schon daneben steht.
    var tagTop: CGFloat? = 14
    /// Kante zwischen `other` (links) und `color` (rechts), Anteil der Breite; `nil` = zwei Hälften ohne Naht.
    var split: CGFloat? = nil
    /// Nur Beispielbild: Luft über dem Scheitel, wenn das Gesicht so groß wie möglich sein soll.
    var headroom: CGFloat? = nil
    let label: String

    var body: some View {
        let layout = DrapeLayout(image: photo?.size ?? .zero, view: size, face: face)
        let clothTop = layout.clothTop
        let clothSize = CGSize(width: size.width, height: max(1, size.height - clothTop))
        ZStack(alignment: .topLeading) {
            if let photo {
                Color(hex: cloths.last ?? color)
                Image(uiImage: photo)
                    .resizable()
                    .frame(width: layout.imageFrame.width, height: layout.imageFrame.height)
                    .offset(x: layout.imageFrame.minX, y: layout.imageFrame.minY)
                cloth(size: clothSize, center: layout.clothCenter).offset(y: clothTop)
            } else {
                SampleFace(colors: cloths, size: size, split: split, headroom: headroom)
                if let tagTop { SampleTag(isNarrow: size.width > 300).padding(.leading, Ink.margin).padding(.top, tagTop) }
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    /// Farben auf dem Tuch, von links nach rechts.
    private var cloths: [UInt32] {
        if let other { return [other, color] }
        return [color]
    }

    private func cloth(size: CGSize, center: CGFloat) -> some View {
        // Der Ausschnitt ragt oben über die Fläche hinaus, deshalb ist die Maske höher als das Tuch.
        ZStack(alignment: .bottom) {
            ForEach(Array(cloths.enumerated()), id: \.offset) { index, hex in
                // Jede Farbe beginnt an ihrer Kante und reicht bis rechts; die nächste liegt darüber. So bleibt keine Fuge.
                let start = ClothSplit.start(index, of: cloths.count, split: split, width: size.width)
                ClothView(color: hex, center: center)
                    .mask(alignment: .bottomTrailing) {
                        Rectangle().frame(width: max(0, size.width - start), height: size.height * 2)
                    }
            }
            // Die Naht liegt nur auf dem Stoff, nie auf dem Gesicht.
            if split != nil, cloths.count == 2 {
                DrapeShape(center: center).fill(.white)
                    .mask(alignment: .bottomLeading) {
                        Rectangle().frame(width: 3, height: size.height * 2)
                            .offset(x: ClothSplit.start(1, of: 2, split: split, width: size.width) - 1.5)
                    }
            }
        }
        .frame(width: size.width, height: size.height)
        .compositingGroup()
        .shadow(color: .black.opacity(0.22), radius: 7, y: -1)
        .animation(.easeInOut(duration: 0.2), value: cloths)
    }
}

/// Zweimal dasselbe Gesicht, jedes mit einer anderen Farbe: Nur der Stoff unterscheidet sich, das Gesicht nie.
struct FaceTwice: View {
    let photo: UIImage?
    let face: FaceSpot?
    let colors: [UInt32]
    let size: CGSize
    var gap: CGFloat = 2
    /// `nil`, wenn das Schild schon daneben steht.
    var tagTop: CGFloat? = 14
    var headroom: CGFloat? = nil

    var body: some View {
        let half = CGSize(width: max(1, (size.width - gap) / 2), height: size.height)
        HStack(spacing: gap) {
            ForEach(Array(colors.prefix(2).enumerated()), id: \.offset) { index, color in
                DrapeStage(photo: photo, face: face, size: half, color: color, tagTop: index == 0 ? tagTop : nil,
                           headroom: headroom, label: "")
            }
        }
        .accessibilityHidden(true)
    }
}

/// Wo auf dem Stoff eine Farbe beginnt, und die drei Stellungen des Schiebers.
enum ClothSplit {
    /// Ganz links bleibt der Griff erreichbar: fast nur die rechte Farbe.
    static let least: CGFloat = 0.07
    static let middle: CGFloat = 0.5
    /// Fast nur die linke Farbe.
    static let most: CGFloat = 0.93

    /// Die Farbe, die beim Vergleichen rechts daneben liegt: die nächste in der Reihe, nach der letzten wieder die erste.
    static func partner(of color: NamedColor, in colors: [NamedColor]) -> NamedColor {
        guard let index = colors.firstIndex(of: color) else { return colors.first ?? color }
        return colors[(index + 1) % colors.count]
    }

    /// Linke Kante der Farbe `index`.
    static func start(_ index: Int, of count: Int, split: CGFloat?, width: CGFloat) -> CGFloat {
        if let split, count == 2 { return index == 0 ? 0 : width * split }
        return width * CGFloat(index) / CGFloat(max(count, 1))
    }

    /// Neue Stellung beim Ziehen: Die Kante behält ihren Abstand zum Finger, sie springt nicht unter ihn.
    static func dragged(from start: CGFloat, by distance: CGFloat, width: CGFloat) -> CGFloat { clamped(start + distance / max(width, 1)) }

    /// Mehr zur Seite als nach oben oder unten; sonst will man rollen.
    static func isAcross(_ move: CGSize) -> Bool { abs(move.width) > abs(move.height) }

    static func clamped(_ value: CGFloat) -> CGFloat { min(most, max(least, value)) }

    /// Nächste Stellung für VoiceOver: `true` = mehr von der linken Farbe.
    static func step(from value: CGFloat, more: Bool) -> CGFloat {
        let stops = [least, middle, most]
        if more { return stops.first(where: { $0 > value + 0.01 }) ?? most }
        return stops.last(where: { $0 < value - 0.01 }) ?? least
    }

    /// Antippen zeigt die angetippte Farbe ganz, noch einmal wieder beide.
    static func tapped(at place: CGFloat, split: CGFloat) -> CGFloat {
        let target = place < split ? most : least
        return abs(split - target) < 0.01 ? middle : target
    }
}

/// Ein großes Gesicht, darunter links eine passende und rechts eine unpassende Farbe. Der Schieber verschiebt nur die Kante im Stoff;
/// das Gesicht bleibt unverändert. Antippen einer Seite zeigt diese Farbe allein, VoiceOver stellt mit Wischen nach oben und unten um.
struct FaceSlider: View {
    struct Side {
        let color: NamedColor
        let word: String
        var spoken: String { "\(color.name): \(word)." }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: UIImage?
    let face: FaceSpot?
    let left: Side
    let right: Side
    let size: CGSize
    let label: String
    /// Solange die Kante gezogen wird, rollt die Seite nicht mit.
    @Binding var isSliding: Bool
    @State private var split = ClothSplit.middle
    /// Kante beim Beginn des Ziehens; `nil` = es wird nicht gezogen.
    @State private var dragStart: CGFloat?
    /// Der Finger wischt senkrecht: Dieser Zug gehört der Seite.
    @State private var isScrolling = false
    /// Fällt auch dann zurück, wenn das Rollen den Zug abbricht.
    @GestureState private var isTouched = false

    var body: some View {
        DrapeStage(photo: photo, face: face, size: size, color: right.color.hex, other: left.color.hex, split: split, label: "")
            .overlay { names }
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { place in
                move(to: ClothSplit.tapped(at: place.x / max(size.width, 1), split: split))
            }
            .clipShape(SwatchShape())
            .overlay(alignment: .topLeading) { grip }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue(spoken)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: move(to: ClothSplit.step(from: split, more: true))
                case .decrement: move(to: ClothSplit.step(from: split, more: false))
                @unknown default: break
                }
            }
    }

    private var spoken: String {
        if split >= ClothSplit.most - 0.01 { return left.spoken }
        if split <= ClothSplit.least + 0.01 { return right.spoken }
        return "\(left.spoken) \(right.spoken)"
    }

    private func move(to value: CGFloat) {
        Haptics.tick()
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { split = value }
    }

    // MARK: Griff

    private var grip: some View {
        HStack(spacing: 3) {
            Image(systemName: "chevron.left")
            Image(systemName: "chevron.right")
        }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color(hex: 0x16161A))
            .frame(width: 40, height: 40)
            .background(Color.white, in: Circle())
            .shadow(color: .black.opacity(0.3), radius: 4, y: 1)
            .frame(width: 60, height: 60)
            .contentShape(Rectangle())
            // Der Griff wandert mit, darum wird im ganzen Bildschirm gemessen.
            .simultaneousGesture(
                DragGesture(minimumDistance: 5, coordinateSpace: .global)
                    .updating($isTouched) { _, touched, _ in touched = true }
                    .onChanged(drag)
            )
            .onChange(of: isTouched) { _, touched in
                guard !touched else { return }
                dragStart = nil
                isScrolling = false
                isSliding = false
            }
            .offset(x: size.width * split - 30, y: size.height - 74)
    }

    private func drag(_ value: DragGesture.Value) {
        if dragStart == nil, !isScrolling {
            if ClothSplit.isAcross(value.translation) {
                // Der Weg bis zum Erkennen zählt nicht mit, sonst ruckte die Kante beim Anfassen.
                dragStart = split - value.translation.width / max(size.width, 1)
                isSliding = true
            } else {
                isScrolling = true
            }
        }
        guard let start = dragStart else { return }
        split = ClothSplit.dragged(from: start, by: value.translation.width, width: size.width)
    }

    // MARK: Name und Urteil

    /// Jeder Name liegt fest auf seiner Seite; die Kante deckt ihn zu, wenn seine Farbe nicht mehr zu sehen ist.
    private var names: some View {
        ZStack(alignment: .bottom) {
            name(left, alignment: .leading)
                .mask(alignment: .leading) { Rectangle().frame(width: size.width * split) }
            name(right, alignment: .trailing)
                .mask(alignment: .trailing) { Rectangle().frame(width: size.width * (1 - split)) }
        }
        .frame(width: size.width, height: size.height, alignment: .bottom)
        .allowsHitTesting(false)
    }

    private func name(_ side: Side, alignment: HorizontalAlignment) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        // Weit genug innen, dass der Name auf dem Stoff steht und nicht neben der Schulter.
        let inset: CGFloat = isLarge ? 68 : 40
        return VStack(alignment: alignment, spacing: 0) {
            Text(side.color.name).font(Face.fixed(isLarge ? 24 : 20, .semibold))
            Text(side.word).font(Face.fixed(isLarge ? 22 : 17))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .foregroundStyle(Ink.on(side.color.hex))
        // Neben dem Griff in der Mitte bleibt der Name frei.
        .frame(width: max(0, size.width / 2 - inset - 24), alignment: Alignment(horizontal: alignment, vertical: .bottom))
        .padding(.horizontal, inset)
        .padding(.bottom, 12)
        .frame(width: size.width, alignment: Alignment(horizontal: alignment, vertical: .bottom))
    }
}
