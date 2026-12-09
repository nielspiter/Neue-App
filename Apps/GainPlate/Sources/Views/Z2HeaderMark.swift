import SwiftUI

/// GP-0293 (Soll-Video 9.12.2026, Paket 1): vorläufiges GainPlate-Zeichen rechts oben auf „Heute“ (andere Apps setzen ihr
/// Logo links). Platzhalter aus Schrift und einem eigenen Symbol, kein Bild; das endgültige Logo entscheidet Niels.
/// Rein schmückend: VoiceOver liest nur den App-Namen, einmal.
struct Z2HeaderMark: View {
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        HStack(spacing: style.spacing.xs) {
            Image(systemName: "circle.hexagongrid.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(style.balanceGood.color)
            Text(AppName.display)
                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                .foregroundColor(style.primaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, style.spacing.s)
        .frame(minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppName.display)
    }
}
