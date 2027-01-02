import SwiftUI
import UIKit
import PhotoCore

/// Eine Mahlzeit in der Dose.
struct BoxTile: Identifiable {
    let id: String
    let name: String
    let net: Double
    /// `nil` = ruhiges Fach mit Name und Grammzahl: ohne Foto eingetragen, oder das Foto zeigt nach einem Tausch nicht mehr, was gegessen wird.
    var image: UIImage?
    var isEstimate = false
    /// Unten im Fach steht schon eine Beschriftung mit einem Betrag; dann nennt das Fach ohne Foto nur den Namen.
    var hasCaption = false
    /// Bestandteile; ohne Foto füllen sie ein großes Fach als farbige, benannte Felder.
    var parts: [FoodPart] = []

    /// Zeigt das Fach in dieser Größe die farbigen Felder?
    func showsParts(in size: CGSize) -> Bool { image == nil && FoodFields.fits(parts, in: size) }

    /// Grammzahl im Fach ohne Foto; „≈“ = geschätzt.
    var amount: String { hasCaption ? "" : T(isEstimate ? "unit.g.approx" : "unit.g", net.whole) }
}

/// Maße der gezeichneten Dose.
struct BoxStyle {
    var rim: CGFloat = 13
    var radius: CGFloat = 46
    var gap: CGFloat = 3
    var tileRadius: CGFloat = 14
    /// Kleine Fassung ohne Verschluss, Scharniere und Schatten (Verlauf).
    var isMini = false
    /// Feste Innenbreite (Verlauf: alle Tage im selben Maßstab).
    var inner: CGFloat?
    /// Weite des Schattens unter der Dose.
    var shadow: CGFloat = 13
    /// Neue Gestaltung von „Heute“: In schmalen Fächern bleibt das Gericht erkennbar (`TilePhoto`), statt zur Hälfte abgeschnitten zu sein.
    var showsDish = false

    /// Leichter Rahmen für Nebenseiten; der volle Rahmen bleibt „Heute“ und der Begrüßung.
    static let light = BoxStyle(rim: 7, radius: 32, tileRadius: 12, shadow: 7)
}

/// Die Dose: Innenbreite = Tagesbudget, jedes Fach eine Mahlzeit, Fläche = Netto-Kohlenhydrate. Leere = was noch passt.
struct LunchBox<Caption: View, Free: View>: View {
    private let tiles: [BoxTile]
    private let budget: Double
    private let style: BoxStyle
    private let caption: (BoxTile, CGSize) -> Caption
    private let free: (CGSize) -> Free

    /// - Parameters:
    ///   - caption: Beschriftung eines Fachs (bekommt dessen Größe).
    ///   - free: Inhalt der Leere (bekommt deren Größe).
    init(tiles: [BoxTile], budget: Double, style: BoxStyle = BoxStyle(),
         @ViewBuilder caption: @escaping (BoxTile, CGSize) -> Caption,
         @ViewBuilder free: @escaping (CGSize) -> Free) {
        self.tiles = tiles
        self.budget = budget
        self.style = style
        self.caption = caption
        self.free = free
    }

    var body: some View {
        GeometryReader { geo in
            drawing(in: geo.size)
        }
    }

    private func innerSize(in size: CGSize) -> CGSize {
        let total: Double = tiles.reduce(0) { $0 + $1.net }
        let width = style.inner ?? BoxLayout.innerWidth(total: total, budget: budget, available: size.width, rim: style.rim)
        return CGSize(width: width, height: max(size.height - 2 * style.rim, 1))
    }

    private func drawing(in size: CGSize) -> some View {
        let inner = innerSize(in: size)
        let slots = BoxLayout.slots(tiles.map(\.net), budget: budget, inner: inner)
        let used: CGFloat = slots.map { $0.rect.maxX }.max() ?? 0
        let room = CGSize(width: max(inner.width - used, 0), height: inner.height)
        return ZStack(alignment: .topLeading) {
            BoxShell(style: style, width: inner.width + 2 * style.rim, height: size.height)
            if room.width > 1 {
                free(room)
                    .frame(width: room.width, height: room.height)
                    .offset(x: style.rim + used, y: style.rim)
            }
            ForEach(slots, id: \.index) { slot in
                tile(tiles[slot.index], in: slot.rect, inner: inner)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    // MARK: Fach

    private func tile(_ tile: BoxTile, in rect: CGRect, inner: CGSize) -> some View {
        let gap = style.gap
        let size = CGSize(width: max(rect.width - 2 * gap, 4), height: max(rect.height - 2 * gap, 4))
        let isFlat = style.isMini || tile.image == nil
        return ZStack {
            picture(tile, size: size)
            caption(tile, size)
        }
        .frame(width: size.width, height: size.height)
        .clipShape(corners(of: rect, size: size, inner: inner))
        .mask(alignment: .topLeading) {
            // Ein schmales Fach kann die große Eckrundung nicht selbst tragen und stünde sonst auf dem Rand.
            if rect.maxX <= inner.width + 1 {
                RoundedRectangle(cornerRadius: max(style.radius - style.rim - gap, 0), style: .continuous)
                    .frame(width: max(inner.width - 2 * gap, 4), height: max(inner.height - 2 * gap, 4))
                    .offset(x: -rect.minX, y: -rect.minY)
            } else {
                Rectangle()
            }
        }
        .shadow(color: Color(hex: 0x140814, opacity: isFlat ? 0 : 0.26), radius: 2.5, y: 2)
        .offset(x: style.rim + rect.minX + gap, y: style.rim + rect.minY + gap)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func picture(_ tile: BoxTile, size: CGSize) -> some View {
        if let image = tile.image, style.showsDish {
            TilePhoto(image: image, size: size)
        } else if let image = tile.image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
        } else if !style.isMini, tile.showsParts(in: size) {
            FoodFields(parts: tile.parts, size: size, captionHeight: tile.hasCaption ? 90 : 0)
        } else {
            // In den schmalen Dosen im Verlauf nur ein ganzer Name, kein einzelner Buchstabe.
            FoodFill(name: tile.name, amount: tile.amount, size: size, fontSize: style.isMini ? 11 : 15, padding: style.isMini ? 6 : 12,
                     showsNames: !style.isMini || size.width >= 55)
        }
    }

    /// In den Ecken der Dose laufen die Fächer gleich mit der Innenrundung.
    private func corners(of rect: CGRect, size: CGSize, inner: CGSize) -> UnevenRoundedRectangle {
        let limit: CGFloat = min(size.width, size.height) / 2
        let small: CGFloat = min(style.tileRadius, limit)
        let big: CGFloat = min(max(style.radius - style.rim - style.gap, style.tileRadius), limit)
        let isLeft = rect.minX < 1
        let isTop = rect.minY < 1
        let isBottom = rect.maxY > inner.height - 1
        let isRight = rect.maxX > inner.width - style.radius * 0.4 && rect.maxX <= inner.width + 1
        return UnevenRoundedRectangle(
            topLeadingRadius: isLeft && isTop ? big : small,
            bottomLeadingRadius: isLeft && isBottom ? big : small,
            bottomTrailingRadius: isRight && isBottom ? big : small,
            topTrailingRadius: isRight && isTop ? big : small,
            style: .continuous
        )
    }
}

/// Foto in einem schmalen Fach: Vom Gericht sind mindestens vier Fünftel zu sehen. Was das Fach höher oder breiter ist als das Foto, füllt dasselbe
/// Foto unscharf; die Ränder laufen weich aus. Passt das Foto ungefähr ins Fach, füllt es ihn wie bisher.
struct TilePhoto: View {
    let image: UIImage
    let size: CGSize

    static let share: CGFloat = 0.8

    /// Größe des scharfen Fotos im Fach; nie verzerrt.
    static func placed(_ image: CGSize, in tile: CGSize) -> CGSize {
        guard image.width > 0, image.height > 0 else { return tile }
        let fill: CGFloat = max(tile.width / image.width, tile.height / image.height)
        let fit: CGFloat = min(tile.width / image.width, tile.height / image.height)
        // In ganz schmalen Fächern wäre das Gericht winzig: Dort zählt die Farbe.
        let isTiny: Bool = min(tile.width, tile.height) < 40
        let scale: CGFloat = isTiny ? fill : min(fill, fit / share)
        return CGSize(width: image.width * scale, height: image.height * scale)
    }

    var body: some View {
        let sharp: CGSize = Self.placed(image.size, in: size)
        let isShort: Bool = sharp.height < size.height - 1
        let isNarrow: Bool = sharp.width < size.width - 1
        ZStack {
            if isShort || isNarrow {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .blur(radius: 9, opaque: true)
            }
            Image(uiImage: image).resizable()
                .frame(width: sharp.width, height: sharp.height)
                .mask { fade(isOn: isShort, from: .top, to: .bottom) }
                .mask { fade(isOn: isNarrow, from: .leading, to: .trailing) }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func fade(isOn: Bool, from: UnitPoint, to: UnitPoint) -> LinearGradient {
        let edge: Color = isOn ? .clear : .black
        let stops: [Gradient.Stop] = [.init(color: edge, location: 0), .init(color: .black, location: 0.12),
                                      .init(color: .black, location: 0.88), .init(color: edge, location: 1)]
        return LinearGradient(stops: stops, startPoint: from, endPoint: to)
    }
}

extension LunchBox where Caption == EmptyView, Free == EmptyView {
    init(tiles: [BoxTile], budget: Double, style: BoxStyle = BoxStyle()) {
        self.init(tiles: tiles, budget: budget, style: style, caption: { _, _ in EmptyView() }, free: { _ in EmptyView() })
    }
}

/// Gehäuse der Dose: Rand, Innenwand, Boden, zwei Scharniere und Verschluss.
private struct BoxShell: View {
    let style: BoxStyle
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            if !style.isMini {
                hinge.offset(x: width * 0.22, y: -style.rim * 0.3)
                hinge.offset(x: width * 0.65, y: -style.rim * 0.3)
            }
            outside
            if !style.isMini { wall }
            floor
            if !style.isMini { clasp }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var outside: some View {
        RoundedRectangle(cornerRadius: style.radius, style: .continuous)
            .fill(LinearGradient(stops: [.init(color: Tone.rimTop, location: 0), .init(color: Tone.accent, location: 0.4)],
                                 startPoint: .top, endPoint: .bottom))
            .shadow(color: Color(hex: 0x320F2D, opacity: style.isMini ? 0 : 0.24), radius: style.shadow, y: style.shadow - 1)
    }

    private var wall: some View {
        RoundedRectangle(cornerRadius: style.radius - style.rim / 2, style: .continuous)
            .fill(LinearGradient(colors: [Tone.wallTop, Tone.wallBottom], startPoint: .top, endPoint: .bottom))
            .padding(style.rim / 2)
    }

    private var floor: some View {
        RoundedRectangle(cornerRadius: style.radius - style.rim, style: .continuous)
            .fill(Tone.floor.shadow(.inner(color: style.isMini ? Color.clear : Tone.innerShade, radius: 5, x: 0, y: 4)))
            .padding(style.rim)
    }

    private var clasp: some View {
        Capsule()
            .fill(LinearGradient(colors: [Tone.rimTop, Tone.accent], startPoint: .top, endPoint: .bottom))
            .frame(width: width * 0.24, height: style.rim * 1.25)
            .shadow(color: .black.opacity(0.25), radius: 2, y: 2)
            .offset(x: width * 0.38, y: height - style.rim * 0.83)
    }

    private var hinge: some View {
        UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4)
            .fill(Tone.rimTop)
            .frame(width: width * 0.13, height: style.rim * 0.6)
    }
}

/// Beschriftung unten im Fach: auf einem Foto weiß auf dunklem Verlauf, auf farbigen Feldern dunkel, sonst die Schriftfarbe der Seite.
struct TileCaption<Content: View>: View {
    private let padding: CGFloat
    private let onPhoto: Bool
    private let onParts: Bool
    private let rise: CGFloat
    private let content: Content

    /// - Parameter rise: Höhe des dunklen Auslaufs über der Schrift.
    init(padding: CGFloat = 13, onPhoto: Bool = true, onParts: Bool = false, rise: CGFloat = 36, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.onPhoto = onPhoto
        self.onParts = onParts
        self.rise = rise
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .foregroundStyle(color)
            .multilineTextAlignment(.leading)
            .padding(padding)
            .padding(.top, rise)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { if onPhoto { scrim } }
            // Ist das Fach niedriger als Schrift und Auslauf, fällt oben der Auslauf weg, nie unten die Schrift.
            .frame(minHeight: 0, maxHeight: .infinity, alignment: .bottom)
    }

    private var color: Color {
        if onPhoto { return .white }
        return onParts ? Food.ink : Tone.text
    }

    private var scrim: LinearGradient {
        LinearGradient(stops: [.init(color: Self.shade(0), location: 0), .init(color: Self.shade(0.55), location: 0.45),
                               .init(color: Self.shade(0.78), location: 1)], startPoint: .top, endPoint: .bottom)
    }

    private static func shade(_ opacity: Double) -> Color { Color(hex: 0x0F060E, opacity: opacity) }
}

/// Fotos der Einträge, einmal entpackt.
enum MealPhotos {
    private static let cache = NSCache<NSString, UIImage>()

    static func image(_ meal: KetoMeal) -> UIImage? {
        guard let data = meal.photo else { return nil }
        return cached("\(meal.id.uuidString)-\(data.count)") { UIImage(data: data) }
    }

    /// Mitgeliefertes Beispielfoto (Herkunft: Resources/DemoPhotos/LIZENZEN.md).
    static func sample(_ name: String) -> UIImage? {
        cached("sample-\(name)") {
            Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
        }
    }

    private static func cached(_ key: String, _ load: () -> UIImage?) -> UIImage? {
        if let image = cache.object(forKey: key as NSString) { return image }
        guard let image = load() else { return nil }
        cache.setObject(image, forKey: key as NSString)
        return image
    }
}

extension KetoMeal {
    var tile: BoxTile {
        BoxTile(id: id.uuidString, name: name, net: netCarbs, image: showsOldFood ? nil : MealPhotos.image(self),
                isEstimate: isEstimate, parts: items.map { FoodPart(name: $0.name, weight: $0.grams) })
    }
}

extension Array where Element == KetoMeal {
    /// Fächer in der Reihenfolge der Uhrzeit.
    var tiles: [BoxTile] { sorted { $0.date < $1.date }.map { $0.tile } }
}
