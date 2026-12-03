import SwiftUI
import PhotoCore

/// Signatur-Moment von Wiederwert (Leitfaden Abschnitt 6, Frage 23): Beim Ablegen wandert das Foto des Teils als
/// kleine Karte aus dem Kopf des Ergebnisses auf den Stapel in der Bestätigung „Im Stapel abgelegt“.
/// Ruhig: eine Bewegung, 0,28 Sekunden, ohne Nachfedern. Mit „Bewegung reduzieren“ nur eine kurze Überblendung.
/// Der Moment hängt an nichts: Liegt das Teil im Stapel, steht die Karte da, auch wenn die Bewegung ausfällt.
struct StackDropMark: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage
    @State private var landed = false

    private var pose: StackDrop.Pose { landed ? StackDrop.rest : StackDrop.start(reduceMotion: reduceMotion) }

    var body: some View {
        let width = StackDrop.markWidth
        let height = width * ItemPhoto.aspect
        ZStack(alignment: .bottomLeading) {
            // Der Stapel: zwei leere Karten, leicht versetzt. Grau, damit die Akzentfarbe der Haupttaste bleibt.
            ForEach([2, 1], id: \.self) { layer in
                RoundedRectangle(cornerRadius: PremiumMetrics.tagRadius, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
                    .overlay {
                        RoundedRectangle(cornerRadius: PremiumMetrics.tagRadius, style: .continuous)
                            .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1)
                    }
                    .frame(width: width, height: height)
                    .offset(x: CGFloat(layer) * 4, y: CGFloat(layer) * -4)
            }
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(width: width, height: height)
                .clipShape(RoundedRectangle(cornerRadius: PremiumMetrics.tagRadius, style: .continuous))
                .scaleEffect(pose.scale, anchor: .topLeading)
                .offset(x: pose.offsetX, y: pose.offsetY)
                .opacity(pose.opacity)
        }
        .padding(.top, 8)
        .padding(.trailing, 8)
        .onAppear {
            guard !landed else { return }
            withAnimation(Motion.spatialAnimation(reduceMotion: reduceMotion)) { landed = true }
        }
        // Schmuck: Die Bestätigung steht daneben als Text.
        .accessibilityHidden(true)
    }
}
