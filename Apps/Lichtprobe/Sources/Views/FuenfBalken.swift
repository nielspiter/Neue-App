import SwiftUI
import UIKit
import CoreImage

/// Das Zeichen von Gradino: fünf schmale Balken von hell nach dunkel, wie der Probestreifen in der Dunkelkammer.
/// Steht in der App-Leiste, beim Prüfen, im leeren Archiv und auf der Bezahlseite.
struct FuenfBalken: View {
    static let deckkraft: [Double] = [0.16, 0.34, 0.54, 0.76, 1]
    var hoehe: CGFloat = 28
    var farbe = Farbe.cyan
    /// So viele Balken sind schon da (beim Prüfen laufen sie der Reihe nach ein).
    var sichtbar = 5

    var body: some View {
        HStack(spacing: hoehe * 0.09) {
            ForEach(0..<5, id: \.self) { i in
                RoundedRectangle(cornerRadius: hoehe * 0.05, style: .continuous)
                    .fill(farbe.opacity(i < sichtbar ? Self.deckkraft[i] : 0.06))
                    .frame(width: hoehe * 0.2, height: hoehe)
            }
        }
        .accessibilityHidden(true)
    }

    /// Dasselbe Zeichen als Symbol für die App-Leiste; iOS färbt es ein.
    static let reiter: UIImage = {
        let bild = UIGraphicsImageRenderer(size: CGSize(width: 27, height: 22)).image { _ in
            for i in 0..<5 {
                UIColor.black.withAlphaComponent(CGFloat(deckkraft[i])).setFill()
                UIBezierPath(roundedRect: CGRect(x: 1 + CGFloat(i) * 5.25, y: 1, width: 4, height: 20), cornerRadius: 1).fill()
            }
        }
        return bild.withRenderingMode(.alwaysTemplate)
    }()
}

/// Während geprüft wird, laufen die fünf Balken der Reihe nach ein.
struct BalkenLauf: View {
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.28)) { zeit in
            let takt = Int(zeit.date.timeIntervalSinceReferenceDate / 0.28) % 6
            FuenfBalken(hoehe: 64, sichtbar: ruhig ? 5 : takt)
        }
    }
}

/// Fünf Felder nebeneinander, die ihre Fläche ganz füllen. Entweder ein Foto in fünf Belichtungen (jedes Feld zeigt sein Stück
/// des Motivs) oder fünf verschiedene Fotos einer Serie.
struct FuenfFelder: View {
    let bilder: [UIImage]
    /// true = ein Motiv über alle Felder, false = je Feld ein eigenes Foto.
    var einMotiv = true
    var ecken: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let feld = max(1, (w - 8) / 5)
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { i in
                    Farbe.flaeche
                        .frame(width: feld, height: h)
                        .overlay(alignment: einMotiv ? .leading : .center) {
                            if i < bilder.count {
                                Image(uiImage: bilder[i])
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: einMotiv ? w : feld, height: h)
                                    .clipped()
                                    .offset(x: einMotiv ? -CGFloat(i) * (feld + 2) : 0)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: ecken, style: .continuous))
                }
            }
        }
        .accessibilityHidden(true)
    }

    /// Ein Beispielfoto in fünf Belichtungen, gerechnet mit den Formeln der App.
    /// `kraeftig`: ganze Stufen von −2 bis +2 für Einstieg und Bezahlseite, sonst halbe wie im echten Probestreifen.
    static func belichtungen(_ name: String, kraeftig: Bool = false) async -> [UIImage] {
        await belichtungen(Bildwerk.beispiel(name), kraeftig: kraeftig)
    }

    static func belichtungen(_ bild: CIImage, kraeftig: Bool = false) async -> [UIImage] {
        let weite: Double = kraeftig ? 1 : 0.5
        let stufen = [-2.0, -1, 0, 1, 2].map { Korrektur(belichtung: $0 * weite) }
        return await Task.detached(priority: .userInitiated) { Bildwerk.fassungen(stufen, von: bild, kante: 1200) }.value
    }
}
