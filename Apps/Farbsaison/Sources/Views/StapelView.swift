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
        let image: UIImage? = pin?.item.thumbnail.flatMap { UIImage(data: $0) }
        let photo: CGFloat = pin == nil ? 0 : StapelLayout.photoWidth(row: width, height: full, image: image?.size ?? .zero)
        return ZStack(alignment: .topLeading) {
            if let pin { piece(pin, image: image, width: photo, height: full).offset(x: width - photo) }
            cloth(color, width: photo > 0 ? width - photo + 8 : width, height: full, isCut: photo > 0)
            name(color, isOpen: pin != nil, width: width - photo, height: height)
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

    @ViewBuilder
    private func cloth(_ color: NamedColor, width: CGFloat, height: CGFloat, isCut: Bool) -> some View {
        if isCut {
            SwatchFace(color: color.hex, cut: .trailing).frame(width: width, height: height)
        } else {
            Color(hex: color.hex).overlay { Weave() }.frame(width: width, height: height)
        }
    }

    private func piece(_ pin: PinnedItem, image: UIImage?, width: CGFloat, height: CGFloat) -> some View {
        Color(hex: pin.item.color)
            .overlay { if let image { Image(uiImage: image).resizable().scaledToFill() } }
            .frame(width: width, height: height)
            .clipped()
    }

    private func name(_ color: NamedColor, isOpen: Bool, width: CGFloat, height: CGFloat) -> some View {
        let grown: CGFloat = min(max(growth, 1), 1.35)
        let plain: CGFloat = min((height < 26 ? 15 : 17) * grown, height * 0.72)
        return VStack(alignment: .leading, spacing: 0) {
            Text(color.name).font(Face.fixed(isOpen ? 24 : plain, .semibold))
            if isOpen { Text(T("type.piece.fits")).font(Face.fixed(17 * grown, .medium)) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.55)
        .foregroundStyle(ColorMath.prefersWhite(color.hex) ? Color.white : Color.black)
        .padding(.leading, inset)
        .padding(.trailing, 12)
        .frame(height: height)
        // Die Zacken der Lage darüber ragen in diese hinein.
        .padding(.top, 2)
        .padding(.bottom, StapelLayout.overlap - 2)
        .background { NameGround(color: color.hex).padding(.trailing, -NameGround.fade) }
        .frame(width: max(0, width), height: height + StapelLayout.overlap, alignment: .leading)
        .clipped()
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
