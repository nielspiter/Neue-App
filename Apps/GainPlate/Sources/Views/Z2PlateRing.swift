import SwiftUI
import UIKit

/// GP-0371 (D8, Markenzeichen „Teller“), GP-0373 neu gezeichnet: ein Porzellanteller von oben, überall gleich. Auf dem breiten
/// Rand liegt der Tag: je Mahlzeit ein Stück, so groß wie ihr Anteil, gefüllt mit dem eigenen Foto (ohne Foto in der einen
/// Akzentfarbe), 3 pt Lücke dazwischen. Der Sollbereich ist ein grüner Bogen außen auf dem Porzellan. Mehr trägt er nicht.
struct Z2PlateRing: View {
    let plate: Z2PlateDay
    /// Außenmaß des Rings mit den Mahlzeiten; das Porzellan ragt um `outset` darüber hinaus.
    var side: CGFloat = 256
    var ringWidth: CGFloat = 30
    var photos: [UUID: Data] = [:]
    /// Stücke ab dieser Breite zeigen ihr Foto; 0 = nie (kleine Ringe).
    var photoSize: CGFloat = 0
    /// Nur diese Mahlzeit kräftig, die übrigen blasser (Ergebnis: „so viel kommt dazu“).
    var highlighted: UUID? = nil
    /// Tag im Sollbereich: der ganze Porzellanrand wird grün (der eine schöne Moment, ruhig und ohne Bewegung).
    var isFulfilled: Bool = false

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var rim: CGFloat { Self.outset(side: side) }
    private var notch: CGFloat { Self.notchWidth(side: side) }

    static func notchWidth(side: CGFloat) -> CGFloat { side >= 160 ? 6 : 3 }
    /// Breite des Porzellanrands außen herum; dort liegt der grüne Bogen.
    static func outset(side: CGFloat) -> CGFloat { notchWidth(side: side) * 2 }

    /// 3 pt Lücke als Anteil des Umfangs; sehr schmale Stücke bleiben ohne Lücke sichtbar.
    static func gap(length: Double, side: CGFloat, ringWidth: CGFloat) -> Double {
        let circumference: Double = 2 * .pi * Double(side / 2 - ringWidth / 2)
        guard circumference > 0 else { return 0 }
        let gap: Double = 3 / circumference
        return length > gap * 2 ? gap : 0
    }

    var body: some View {
        let withPhoto: Set<UUID> = pictured
        return ZStack {
            Circle()
                .fill(style.porcelain)
                .overlay(Circle().strokeBorder(style.cardBorder.color, lineWidth: 1))
                .shadow(color: style.primaryText.color.opacity(side >= 160 ? 0.08 : 0), radius: 10, x: 0, y: 6)
                .padding(-rim)
            // Rand, noch frei
            arc(from: 0, to: 1).stroke(style.cardBorder.color.opacity(0.55), lineWidth: ringWidth)
            ForEach(plate.segments.filter { !withPhoto.contains($0.id) }) { segment in
                let gap: Double = Self.gap(length: segment.length, side: side, ringWidth: ringWidth)
                arc(from: segment.start, to: segment.end - gap)
                    .stroke(style.accentTint.color.opacity(strength(segment.id)), lineWidth: ringWidth)
            }
            ForEach(plate.segments.filter { withPhoto.contains($0.id) }) { segment in
                if let data = photos[segment.id], let image = UIImage(data: data) {
                    piece(image, of: segment)
                }
            }
            band
        }
        .frame(width: side, height: side)
        .z2FillAnimation(value: plate)
    }

    /// Stücke, die ihr Foto zeigen: breit genug und mit lesbarem Bild.
    private var pictured: Set<UUID> {
        guard photoSize > 0 else { return [] }
        let wide = plate.photoSegments(diameter: photoSize, side: side, ringWidth: ringWidth, limit: 8)
        return Set(wide.map(\.id).filter { id in photos[id].flatMap { UIImage(data: $0) } != nil })
    }

    private func strength(_ id: UUID) -> Double { highlighted == nil || highlighted == id ? 1 : 0.4 }

    /// Das Foto, in das Stück des Tellerrands geschnitten; eine feine Kante hält helle Bilder vom Porzellan ab.
    private func piece(_ image: UIImage, of segment: Z2PlateDay.Segment) -> some View {
        let gap: Double = Self.gap(length: segment.length, side: side, ringWidth: ringWidth)
        let shape = Z2PlatePiece(start: segment.start, end: segment.end - gap, ringWidth: ringWidth)
        let box: CGRect = shape.box(side: side)
        return Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: box.width, height: box.height)
            .position(x: box.midX, y: box.midY)
            .frame(width: side, height: side)
            .background(style.card.color)
            .clipShape(shape)
            .overlay(shape.stroke(style.primaryText.color.opacity(0.14), lineWidth: 1))
            .opacity(strength(segment.id))
            .allowsHitTesting(false)
    }

    /// Sollbereich auf dem Porzellan; ist er erreicht, schließt sich der Bogen zum ganzen Rand.
    @ViewBuilder private var band: some View {
        if isFulfilled {
            Circle().inset(by: -rim / 2).stroke(style.balanceGood.color, lineWidth: notch)
        } else if let start = plate.bandStart, let end = plate.bandEnd {
            Circle()
                .inset(by: -rim / 2)
                .trim(from: start, to: end)
                .rotation(.degrees(-90))
                .stroke(style.balanceGood.color, style: StrokeStyle(lineWidth: notch, lineCap: .round))
        }
    }

    private func arc(from start: Double, to end: Double) -> some Shape {
        Circle()
            .inset(by: ringWidth / 2)
            .trim(from: start, to: max(end, start))
            .rotation(.degrees(-90))
    }
}

/// Ein Stück des Tellerrands als Fläche (zum Ausschneiden eines Fotos). Lagen wie `Z2PlateDay.Segment`.
struct Z2PlatePiece: Shape {
    let start: Double
    let end: Double
    let ringWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        let outer: CGFloat = min(rect.width, rect.height) / 2
        let inner: CGFloat = max(outer - ringWidth, 0)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let from = Angle(degrees: start * 360 - 90)
        let to = Angle(degrees: max(end, start) * 360 - 90)
        var path = Path()
        path.addArc(center: center, radius: outer, startAngle: from, endAngle: to, clockwise: false)
        path.addArc(center: center, radius: inner, startAngle: to, endAngle: from, clockwise: true)
        path.closeSubpath()
        return path
    }

    /// Kleinstes Rechteck um das Stück; darin liegt die Mitte des Fotos.
    func box(side: CGFloat) -> CGRect {
        path(in: CGRect(x: 0, y: 0, width: side, height: side)).boundingRect
    }
}

/// GP-0371 (D9), GP-0373: Bild am Anfang jeder Essenszeile, überall gleich groß und rund wie ein Teller: das eigene Foto oder
/// die gezeichnete Speise (`FoodArt`), aus den Zutaten eines Gerichts oder aus seinem Namen.
struct Z2FoodImage: View {
    var data: Data? = nil
    var name: String = ""
    var kinds: [FoodArt.Kind]? = nil
    var side: CGFloat = 56
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: side, height: side)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(style.primaryText.color.opacity(0.14), lineWidth: 1))
            } else {
                FoodPlateArt(kinds: kinds ?? FoodArt.kinds(name: name), seed: name)
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

/// GP-0373: der leere Teller mit dem Sollbereich am Rand, für leere Seiten.
struct Z2EmptyPlate: View {
    var side: CGFloat = 72

    var body: some View {
        Z2PlateRing(plate: Z2PlateDay(segments: [], bandStart: 0.86, bandEnd: 0.97), side: side, ringWidth: side * 0.17)
            .padding(Z2PlateRing.outset(side: side))
            .accessibilityHidden(true)
    }
}

/// GP-0371 (D11): Gerichtnamen ohne Silbentrennung („Nüssen“ statt „Nüs-sen“). SwiftUI kennt dafür keinen Schalter; ein
/// unsichtbares Verbindungszeichen zwischen den Buchstaben verhindert die Trennstelle, Leerzeichen und Bindestriche bleiben
/// Umbruchstellen. Der Vorlesetext bleibt der reine Name.
enum Z2WholeWords {
    static let joiner = "\u{2060}"

    static func joined(_ text: String) -> String {
        var out = ""
        var previousIsLetter = false
        for character in text {
            if character.isLetter, previousIsLetter { out += joiner }
            out.append(character)
            previousIsLetter = character.isLetter
        }
        return out
    }

    static func text(_ name: String) -> Text { Text(verbatim: joined(name)).accessibilityLabel(Text(verbatim: name)) }
}
