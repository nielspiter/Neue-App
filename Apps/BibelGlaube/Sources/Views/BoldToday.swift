import SwiftUI
import PhotoCore

// „Heute“ in der neuen Gestaltung (`LookVariant.bold`): großer Vers vor hellem Himmel, randloses Buch, die Kapitel des Tages als Leiste
// über dem Knopf. Das Buch ist dasselbe wie bisher (`BookPicture`), nur größer; so stimmt es bei jeder Kapitelzahl und Sprache.

/// Reine Rechnung hinter dem großen Buch, getestet.
enum BoldBook {
    /// So viel vom Bild liegt über den Blattspitzen (Anteil der Bildhöhe).
    static let top: CGFloat = 0.13
    /// Wo die Blätter im Falz stehen (Anteil der Bildhöhe). Diese Stelle liegt an der Oberkante des Plans.
    static let fold: CGFloat = 0.727
    /// Mitte der stehenden Blätter (Anteil der Bildbreite). Sie steht in der Mitte des Bildschirms.
    static let middle: CGFloat = 0.515
    /// Höhe des weichen Übergangs in den Seitengrund.
    static let fade: CGFloat = 96

    /// Bild auf der Seite: so groß wie möglich, ohne den Vers zu berühren. `room` ist der freie Platz zwischen Vers und Plan.
    static func frame(room: CGSize) -> CGRect {
        let ratio = BookTips.size.width / BookTips.size.height
        let byHeight = room.height / (fold - top)
        // Breiter als das 1,6-Fache des Bildschirms schnitte die äußeren Blätter ab.
        let byWidth = room.width * 1.6 / ratio
        let height = max(1, min(byHeight, byWidth))
        let width = height * ratio
        // Auf hohen Bildschirmen steht das Buch in der Mitte des freien Platzes statt ganz unten.
        let spare = max(0, room.height - height * (fold - top))
        let foldY = room.height - spare * 0.35
        return CGRect(x: room.width / 2 - width * middle, y: foldY - height * fold, width: width, height: height)
    }

    /// Größe des Tagesverses vor dem Mitwachsen: lange Verse und niedrige Bildschirme kleiner.
    static func verse(count: Int, isLow: Bool) -> CGFloat {
        let size: CGFloat = count > 200 ? 21 : (count > 130 ? 24 : 29)
        return isLow ? min(size, 23) : size
    }
}

/// Himmel hinter dem Vers.
struct BoldSky: View {
    private static let near = Palette.dynamic(0xFFFFFF, 0x2A3A92)
    private static let mid = Palette.dynamic(0xE3EAFB, 0x141C4C)
    private static let far = Palette.dynamic(0xBFCDF2, 0x0B0D1C)

    var body: some View {
        GeometryReader { geo in
            RadialGradient(stops: [.init(color: Self.near, location: 0), .init(color: Self.mid, location: 0.45), .init(color: Self.far, location: 1)],
                           center: UnitPoint(x: 0.26, y: 0.46), startRadius: 0, endRadius: max(1, geo.size.height * 0.6))
        }
        .accessibilityHidden(true)
    }
}

/// Die Kapitel des Tages als Leiste: golden = gelesen, blau = jetzt dran, Umriss = offen. Ein Tipp liest oder hakt ab.
struct BoldChapters: View {
    let leaves: [BookLeaf]
    let menu: (BookLeaf) -> AnyView
    @ScaledMetric(relativeTo: .subheadline) private var size: CGFloat = 15

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            ForEach(Array(leaves.enumerated()), id: \.offset) { _, leaf in part(leaf) }
        }
    }

    private func part(_ leaf: BookLeaf) -> some View {
        let isNow = leaf.state == .now
        let shown = min(size, 22)
        return Menu {
            menu(leaf)
        } label: {
            VStack(spacing: 6) {
                bar(leaf.state).frame(height: 8)
                Text(leaf.label)
                    .font(.system(size: shown, weight: isNow ? .bold : .medium))
                    .foregroundStyle(leaf.state == .open ? Palette.muted : Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(min(1, 11 / shown))
            }
            .padding(.top, 10)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(leaf.ref.label)
        .accessibilityValue(leaf.state == .read ? T("week.read") : "")
    }

    @ViewBuilder
    private func bar(_ state: BookLeaf.State) -> some View {
        switch state {
        case .read: Capsule().fill(Palette.gold)
        case .now: Capsule().fill(Palette.accent)
        case .open: Capsule().strokeBorder(Palette.ring, lineWidth: 1.5)
        }
    }
}
