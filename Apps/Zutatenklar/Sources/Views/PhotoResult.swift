import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): das eigene Foto randlos oben, darunter die Karte mit Urteil und Gründen.

/// Form der Karte: oben rund, nach unten offen, damit unter den festen Knöpfen nichts abgeschnitten wird.
struct CardTopShape: Shape {
    static let corner: CGFloat = 26

    func path(in rect: CGRect) -> Path {
        let long = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height + 200)
        return UnevenRoundedRectangle(topLeadingRadius: Self.corner, topTrailingRadius: Self.corner, style: .continuous).path(in: long)
    }
}

extension View {
    /// Karte auf der Seite: runde obere Ecken.
    func resultCard() -> some View {
        background(ZKStyle.page).clipShape(CardTopShape())
    }

    /// Ruhige Fläche hinter der Kopfzeile, wenn es kein Foto gibt.
    func resultBand() -> some View {
        background(alignment: .top) {
            ZKStyle.calm.ignoresSafeArea(edges: .top).frame(height: 60)
        }
    }
}

/// Foto oben, Karte darunter. Die Höhe des Fotos kommt aus unsichtbaren Kopien dessen, was im ersten Bild ganz stehen muss; sie sind immer
/// zugeklappt, das Foto springt beim Öffnen also nicht. Reihenfolge: Foto, Karte, Kopie, (Kopie des Hinweises).
struct PhotoCardLayout: Layout {
    /// Höhe von Statuszeile und runden Knöpfen.
    let bar: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions(by: CGSize(width: 375, height: 667))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count >= 3 else { return }
        let free = ProposedViewSize(width: bounds.width, height: nil)
        let need: CGFloat = subviews[2].sizeThatFits(free).height
        let note: CGFloat? = subviews.count > 3 ? subviews[3].sizeThatFits(free).height : nil
        let top: CGFloat = PhotoRoom.cardTop(height: bounds.height, bar: bar, need: need, note: note)
        subviews[0].place(at: bounds.origin, anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: top + CardTopShape.corner))
        let card = CGPoint(x: bounds.minX, y: bounds.minY + top)
        subviews[1].place(at: card, anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: max(bounds.height - top, 0)))
        for copy in subviews.dropFirst(2) { copy.place(at: card, anchor: .topLeading, proposal: free) }
    }
}

/// Das eigene Foto der Zutatenliste mit allen Strichen. Die Liste steht unter den runden Knöpfen und über der Karte.
struct LabelHero: View {
    let image: UIImage
    let scene: LabelScene
    let verdicts: [Int: Verdict]
    let selected: Int?
    /// Höhe von Statuszeile und runden Knöpfen.
    let bar: CGFloat
    /// Vorgelesen: welche Zutaten markiert sind.
    let names: String

    /// Auf dunkler oder kräftig farbiger Packung sieht man den Strich allein nicht: Dann hat er eine Kante.
    @State private var needsEdge = false

    /// Feld für die Liste in einer Ansicht dieser Größe.
    static func area(_ size: CGSize, bar: CGFloat) -> CGRect {
        let high: CGFloat = size.height - CardTopShape.corner - bar - 20
        return CGRect(x: 16, y: bar + 8, width: max(size.width - 32, 0), height: max(high, 0))
    }

    /// Das kleinste Feld, das neben der Karte übrig bleiben kann (`PhotoRoom.least`).
    static func leastArea(width: CGFloat) -> CGSize {
        area(CGSize(width: width, height: PhotoRoom.least + CardTopShape.corner), bar: 0).size
    }

    var body: some View {
        GeometryReader { geo in
            picture(geo.size, spot: scene.spot(selected: selected, view: geo.size, area: Self.area(geo.size, bar: bar)))
        }
        .onAppear { needsEdge = LabelTone.needsEdge(image, area: scene.list) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("photo.marked", names))
        .accessibilityAddTraits(.isImage)
    }

    private func picture(_ size: CGSize, spot: LabelScene.Spot) -> some View {
        Color.clear
            .frame(width: size.width, height: size.height)
            .overlay { backdrop(size) }
            .overlay(alignment: .topLeading) { marked(spot) }
            .overlay(alignment: .top) { scrim }
            .clipped()
            .allowsHitTesting(false)
    }

    /// Reicht das Foto nicht bis an den Rand, geht es dort unscharf weiter.
    private func backdrop(_ size: CGSize) -> some View {
        Image(uiImage: image).resizable().scaledToFill()
            .frame(width: size.width, height: size.height)
            .clipped()
            .blur(radius: 24, opaque: true)
    }

    private func marked(_ spot: LabelScene.Spot) -> some View {
        ZStack(alignment: .topLeading) {
            Image(uiImage: image).resizable()
                .frame(width: image.size.width * spot.scale, height: image.size.height * spot.scale)
                .offset(x: spot.origin.x, y: spot.origin.y)
            ForEach(Array(scene.marks.enumerated()), id: \.offset) { _, mark in stroke(mark, spot: spot) }
        }
        .compositingGroup()
    }

    private func stroke(_ mark: LabelScene.Mark, spot: LabelScene.Spot) -> some View {
        let verdict: Verdict = verdicts[mark.index] ?? .unclear
        let isChosen: Bool = mark.index == selected
        let wide: CGFloat = mark.size.width * spot.scale + 6
        let high: CGFloat = mark.size.height * spot.scale + 2
        let x: CGFloat = mark.center.x * spot.scale + spot.origin.x - wide / 2
        let y: CGFloat = mark.center.y * spot.scale + spot.origin.y - high / 2
        return ZStack {
            MarkerBand(verdict: verdict).blendMode(.multiply)
            if needsEdge || isChosen {
                MarkerStroke(progress: 1).stroke(ZKStyle.onMark.opacity(isChosen ? 1 : 0.6), lineWidth: isChosen ? 4 : 3)
                MarkerStroke(progress: 1).stroke(verdict.stroke, lineWidth: 1.8)
            }
        }
        .frame(width: wide, height: high)
        .rotationEffect(.radians(Double(mark.angle)))
        .offset(x: x, y: y)
    }

    /// Uhrzeit und Akku bleiben auf jedem Foto lesbar.
    private var scrim: some View {
        LinearGradient(colors: [ZKStyle.page.opacity(0.85), ZKStyle.page.opacity(0)], startPoint: .top, endPoint: .bottom)
            .frame(height: bar)
    }
}

/// Eine auffällige Zutat unter dem Foto: Name, kurzer Grund, Pfeil. Die Erklärung klappt als eigener Block darunter auf.
struct PhotoCauseRow: View {
    let item: IngredientResult
    let reason: BoldWording.Reason
    /// Vollständig vorgelesen, auch wenn nur die kurze Fassung Platz hat.
    let spoken: String
    /// Bei wenigen Zutaten steht der Grund immer ganz da.
    let isFull: Bool
    let isOpen: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                ZKRule()
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        name.foregroundStyle(ZKStyle.ink)
                        why.font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: isOpen ? "chevron.down" : "chevron.right").font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ZKStyle.mute)
                }
                .padding(.vertical, 8)
                .frame(minHeight: 57)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(T("result.tap.hint"))
        .accessibilityAddTraits(isOpen ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { action() }
    }

    /// Ein langer Name wird erst etwas kleiner und bricht dann um; die E-Nummer steht in der Erklärung.
    private var name: some View {
        let text = Text(item.ingredient.name)
        return ViewThatFits(in: .horizontal) {
            text.font(ZKStyle.text(17, weight: .semibold)).lineLimit(1).fixedSize()
            text.font(ZKStyle.text(15, weight: .semibold)).lineLimit(1).fixedSize()
            text.font(ZKStyle.text(17, weight: .semibold))
        }
    }

    @ViewBuilder private var why: some View {
        if isFull {
            Text(reason.full)
        } else {
            ViewThatFits(in: .horizontal) {
                Text(reason.full).lineLimit(1).fixedSize()
                Text(reason.short)
            }
        }
    }
}
