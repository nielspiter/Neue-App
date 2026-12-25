import SwiftUI
import UIKit

/// Das Zeichen von Gradino: fünf schmale Balken von dunkel nach hell, wie die Streifen im Foto und der Griff. Steht in der App-Leiste, vor „Heller“ und beim Prüfen.
struct FuenfBalken: View {
    static let deckkraft: [Double] = [1, 0.76, 0.54, 0.34, 0.16]
    var hoehe: CGFloat = 28
    var farbe = Farbe.akzent
    /// So viele Balken sind schon da (beim Prüfen laufen sie der Reihe nach ein).
    var sichtbar = 5

    var body: some View {
        HStack(spacing: hoehe * 0.0625) {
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

/// Im Archiv: welcher der fünf Streifen gewählt wurde (0 = Original, 2 = Vorschlag, 4 = doppelt so viel). Sieht aus wie der Griff im Vergleich.
struct StufenMarke: View {
    let stufe: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(i == stufe ? Farbe.stufeAufWeiss : Farbe.griffBalken[i].opacity(0.75))
                    .frame(width: 4, height: i == stufe ? 17 : 8)
            }
        }
        .frame(width: 50, height: 26)
        .background(Color.white, in: Capsule())
        .accessibilityElement()
        .accessibilityLabel(T("streifen.name") + ", " + (stufe == 2 ? T("streifen.mitte") : T("serie.zaehler", stufe + 1, 5)))
    }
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
