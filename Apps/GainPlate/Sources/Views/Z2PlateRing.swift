import SwiftUI
import UIKit

/// GP-0371 (D8, Markenzeichen „Teller“): der Tellerrand, überall gleich gezeichnet – groß auf „Heute“, klein neben der Zahl
/// eines Ergebnisses und über dem Tagesplan. Je Mahlzeit ein Bogen in der einen Akzentfarbe mit 3 pt Lücke; auf dem Bogen das
/// eigene Tellerfoto (ohne Foto ein gezeichneter Teller); der Sollbereich als grüne Kerbe außen am Rand. Mehr trägt er nicht.
struct Z2PlateRing: View {
    let plate: Z2PlateDay
    var side: CGFloat = 256
    var ringWidth: CGFloat = 30
    var photos: [UUID: Data] = [:]
    /// 0 = ohne Bilder (kleine Ringe).
    var photoSize: CGFloat = 0
    /// Nur diese Mahlzeit kräftig, die übrigen blasser (Ergebnis: „so viel kommt dazu“).
    var highlighted: UUID? = nil

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var notch: CGFloat { Self.notchWidth(side: side) }

    static func notchWidth(side: CGFloat) -> CGFloat { side >= 160 ? 6 : 3 }
    /// So weit ragt die Kerbe über den Rand hinaus; außen herum frei halten.
    static func outset(side: CGFloat) -> CGFloat { notchWidth(side: side) + 1 }

    /// 3 pt Lücke als Anteil des Umfangs; sehr schmale Stücke bleiben ohne Lücke sichtbar.
    static func gap(length: Double, side: CGFloat, ringWidth: CGFloat) -> Double {
        let circumference: Double = 2 * .pi * Double(side / 2 - ringWidth / 2)
        guard circumference > 0 else { return 0 }
        let gap: Double = 3 / circumference
        return length > gap * 2 ? gap : 0
    }

    var body: some View {
        ZStack {
            // Tellerrand (noch frei)
            arc(from: 0, to: 1).stroke(style.cardBorder.color, lineWidth: ringWidth)
            ForEach(plate.segments) { segment in
                let gap: Double = Self.gap(length: segment.length, side: side, ringWidth: ringWidth)
                arc(from: segment.start, to: segment.end - gap)
                    .stroke(style.accentTint.color.opacity(highlighted == nil || highlighted == segment.id ? 1 : 0.4),
                            lineWidth: ringWidth)
            }
            if let start = plate.bandStart, let end = plate.bandEnd {
                Circle()
                    .inset(by: -(1 + notch / 2))
                    .trim(from: start, to: end)
                    .rotation(.degrees(-90))
                    .stroke(style.balanceGood.color, lineWidth: notch)
            }
            if photoSize > 0 {
                ForEach(plate.photoSegments(diameter: photoSize, side: side, ringWidth: ringWidth, limit: 8)) { segment in
                    picture(photos[segment.id])
                        .frame(width: photoSize, height: photoSize)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(style.card.color, lineWidth: 2))
                        .position(Z2PlateDay.position(of: segment.middle, side: side, ringWidth: ringWidth))
                }
            }
        }
        .frame(width: side, height: side)
        .z2FillAnimation(value: plate)
    }

    @ViewBuilder private func picture(_ data: Data?) -> some View {
        if let data, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Z2PlateOutline().background(style.card.color)
        }
    }

    private func arc(from start: Double, to end: Double) -> some Shape {
        Circle()
            .inset(by: ringWidth / 2)
            .trim(from: start, to: max(end, start))
            .rotation(.degrees(-90))
    }
}

/// Selbst gezeichneter Teller von oben (zwei Ringe, Besteck): steht, wo es kein eigenes Foto gibt.
struct Z2PlateOutline: View {
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        GeometryReader { geo in
            let side: CGFloat = min(geo.size.width, geo.size.height)
            let line: CGFloat = max(side * 0.03, 1)
            ZStack {
                Rectangle().fill(style.accentTint.color.opacity(0.10))
                Circle().inset(by: side * 0.14).fill(style.card.color)
                Circle().inset(by: side * 0.14).stroke(style.accentTint.color.opacity(0.55), lineWidth: line)
                Circle().inset(by: side * 0.24).stroke(style.accentTint.color.opacity(0.25), lineWidth: line)
                Image(systemName: "fork.knife")
                    .font(.system(size: side * 0.24, weight: .medium))
                    .foregroundColor(style.accentTint.color.opacity(0.7))
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .accessibilityHidden(true)
    }
}

/// GP-0371 (D9): Bild am Anfang jeder Essenszeile, überall gleich groß: das eigene Foto oder der gezeichnete Teller.
struct Z2FoodImage: View {
    var data: Data? = nil
    var side: CGFloat = 56
    private static let radius: CGFloat = 14

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Z2PlateOutline()
            }
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: Self.radius, style: .continuous))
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
