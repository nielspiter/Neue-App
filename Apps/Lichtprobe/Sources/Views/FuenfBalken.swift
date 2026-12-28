import SwiftUI

/// Das Zeichen von Gradino: fünf schmale Balken von dunkel nach hell, wie die Streifen im Foto und der Griff. Steht vor „Heller“.
struct FuenfBalken: View {
    static let deckkraft: [Double] = [1, 0.76, 0.54, 0.34, 0.16]
    var hoehe: CGFloat = 28
    var farbe = Farbe.akzent

    var body: some View {
        HStack(spacing: hoehe * 0.0625) {
            ForEach(0..<5, id: \.self) { i in
                RoundedRectangle(cornerRadius: hoehe * 0.05, style: .continuous)
                    .fill(farbe.opacity(Self.deckkraft[i]))
                    .frame(width: hoehe * 0.2, height: hoehe)
            }
        }
        .accessibilityHidden(true)
    }
}
