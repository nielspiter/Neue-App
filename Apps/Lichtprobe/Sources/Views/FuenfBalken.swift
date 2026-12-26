import SwiftUI

/// Das Zeichen von Gradino: fünf schmale Balken von dunkel nach hell, wie die Streifen im Foto und der Griff. Steht vor „Heller“ und beim Prüfen.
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
