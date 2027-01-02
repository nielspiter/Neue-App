import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Seite „Typ“ (`LookVariant.bold`): Stofflagen mit Namen, gemerkte Teile liegen in ihrer Farbe.
// Höhen und Trefferflächen: `StapelLayout.swift`.

/// Alle Farben eines Typs als Lagen. Antippen öffnet die Farbe unter dem Finger; für VoiceOver ist jede Farbe ein eigener Knopf.
struct StapelView: View {
    let colors: [NamedColor]
    let favorites: String
    let layout: StapelLayout
    var pins: [PinnedItem] = []
    var inset: CGFloat = Ink.margin
    /// Text, den VoiceOver vor der Farbe nennt, wenn zwei Paletten nebeneinander stehen.
    var spokenPrefix = ""
    let onTap: (NamedColor) -> Void
    @ScaledMetric(relativeTo: .body) private var growth: CGFloat = 1

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: -StapelLayout.overlap) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                    if layout.heights.indices.contains(index) {
                        row(color, pin: pins.first { $0.strip == index }, width: proxy.size.width, height: layout.heights[index])
                            .zIndex(Double(colors.count - index))
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { place in
                guard let index = layout.index(at: place.y), colors.indices.contains(index) else { return }
                Haptics.tick()
                onTap(colors[index])
            }
        }
        .frame(height: layout.total)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("rail.a11y"))
    }

    private func row(_ color: NamedColor, pin: PinnedItem?, width: CGFloat, height: CGFloat) -> some View {
        let full: CGFloat = height + StapelLayout.overlap
        let teeth: Int = max(2, Int((width / 8).rounded()))
        let shape = SwatchShape(cut: .bottom, teeth: teeth)
        let picture: PieceCut.Picture? = pin.flatMap { pin in pin.item.thumbnail.flatMap { PieceCut.picture($0, item: pin.item.color) } }
        let piece: PieceFrame? = picture.map { PieceFrame($0, row: width, height: height) }
        let free: CGFloat = piece?.x ?? width
        return ZStack(alignment: .topLeading) {
            Color(hex: color.hex).overlay { Weave() }.frame(width: width, height: full)
            name(color, isOpen: pin != nil, width: free, height: height)
            sign(color).frame(width: 12, height: height + StapelLayout.overlap).offset(x: max(0, free - (piece == nil ? 26 : 22)))
            if let piece { PieceImage(frame: piece) }
        }
        .frame(width: width, height: full, alignment: .topLeading)
        .clipShape(shape)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(color, pin: pin))
        .accessibilityHint(T("swatch.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onTap(color) }
    }

    private func spoken(_ color: NamedColor, pin: PinnedItem?) -> String {
        var parts: [String] = spokenPrefix.isEmpty ? [color.name] : [spokenPrefix, color.name]
        if let pin { parts.append("\(ColorMath.word(pin.item.color)), \(pin.verdict.stage.title)") }
        if FavoriteColors.contains(color, in: favorites) { parts.append(T("favorite.on")) }
        return parts.joined(separator: ", ")
    }

    /// Zeigt, dass sich die Lage antippen lässt.
    private func sign(_ color: NamedColor) -> some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(ColorMath.prefersWhite(color.hex) ? Color.white : Color.black)
    }

    private func name(_ color: NamedColor, isOpen: Bool, width: CGFloat, height: CGFloat) -> some View {
        let grown: CGFloat = min(max(growth, 1), 1.35)
        // Um den Namen bleibt Luft bis zu den Zacken darüber und darunter.
        let base: CGFloat = height < 33 ? 16 : height < 42 ? 17 : 19
        let most: CGFloat = (height - StapelLayout.overlap) * 0.68
        let plain: CGFloat = min(base * grown, most)
        return VStack(alignment: .leading, spacing: 0) {
            Text(color.name).font(Face.fixed(isOpen ? 22 : plain, .semibold))
            if isOpen { Text(T("type.piece.fits")).font(Face.fixed(16 * grown, .medium)) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.55)
        .foregroundStyle(ColorMath.prefersWhite(color.hex) ? Color.white : Color.black)
        .padding(.leading, inset)
        .padding(.trailing, 28)
        .frame(height: height)
        // Die Zacken der Lage darüber ragen in diese hinein.
        .padding(.top, 2)
        .padding(.bottom, StapelLayout.overlap - 2)
        .background { NameGround(color: color.hex).padding(.trailing, -NameGround.fade) }
        .frame(width: max(0, width), height: height + StapelLayout.overlap, alignment: .leading)
        .clipped()
    }
}

/// Lage des Kleidungsfotos in seiner Zeile.
struct PieceFrame {
    let picture: PieceCut.Picture
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat

    /// Freigestellt reicht das Teil bis an die Kante, an der es im Foto weiterging. Als ganzes Foto steht es mit Luft ringsum auf dem Stoff.
    init(_ picture: PieceCut.Picture, row: CGFloat, height rowHeight: CGFloat) {
        self.picture = picture
        let overlap: CGFloat = StapelLayout.overlap
        let most: CGFloat = picture.isCut ? rowHeight - 4 : rowHeight - overlap - 10
        let size: CGSize = picture.image.size
        let wide: CGFloat = StapelLayout.photoWidth(row: row, height: most, image: size)
        let tall: CGFloat = size.width > 0 ? min(most, wide * size.height / size.width) : most
        let toEdge: CGFloat = picture.isCut && picture.touchesRight ? 0 : 16
        width = wide
        height = tall
        x = max(0, row - wide - toEdge)
        if picture.isCut && picture.touchesBottom {
            y = rowHeight + overlap - tall
        } else {
            y = overlap + (rowHeight - overlap - tall) / 2
        }
    }
}

private struct PieceImage: View {
    let frame: PieceFrame

    var body: some View {
        let isCut: Bool = frame.picture.isCut
        Image(uiImage: frame.picture.image)
            .resizable()
            .frame(width: frame.width, height: frame.height)
            .clipShape(RoundedRectangle(cornerRadius: isCut ? 0 : 10, style: .continuous))
            .shadow(color: .black.opacity(isCut ? 0.38 : 0.18), radius: isCut ? 5 : 3, y: 1)
            .offset(x: frame.x, y: frame.y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Zweiter Weg mit klarer Kontur: sieht nie aus wie abgeschaltet.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.font(17, .semibold))
            .foregroundStyle(Ink.text)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Ink.ground, in: Capsule())
            .overlay { Capsule().strokeBorder(Ink.text, lineWidth: 1.5) }
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Unter dem Namen liegt der Stoff glatt: ohne Gewebe und mit genug Kontrast (`ColorMath.nameGround`). Nach rechts geht er weich in die echte Farbe über.
private struct NameGround: View {
    static let fade: CGFloat = 72
    let color: UInt32

    var body: some View {
        let ground = Color(hex: ColorMath.nameGround(color))
        HStack(spacing: 0) {
            ground
            LinearGradient(colors: [ground, ground.opacity(0)], startPoint: .leading, endPoint: .trailing).frame(width: Self.fade)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
