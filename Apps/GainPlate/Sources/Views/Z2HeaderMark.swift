import SwiftUI

/// GP-0293 (Soll-Video 9.12.2026, Paket 1): vorläufiges GainPlate-Zeichen rechts oben auf „Heute“ (andere Apps setzen ihr
/// Logo links). Platzhalter aus Schrift und einem eigenen Symbol, kein Bild; das endgültige Logo entscheidet Niels.
/// GP-0346 (Video „Mein Film 7“, Paket 1): im aktiven Kopf (`NewTodayView.topBar`) steht es ganz rechts in der Kopfzeile,
/// nach dem Kalender-Symbol; dort ist es für VoiceOver ausgeblendet (Schmuck, die Überschrift trägt den Inhalt).
/// Für sich allein liest VoiceOver nur den App-Namen, einmal (alter Kopf ohne `Z2TodayHead`).
struct Z2HeaderMark: View {
    private static let mark = Z2PlateDay(segments: [Z2PlateDay.Segment(id: UUID(), name: "", start: 0, end: 0.62, proteinEnd: 0)],
                                         bandStart: 0.74, bandEnd: 0.95)
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        HStack(spacing: style.spacing.xs) {
            // GP-0373: das Zeichen ist der Teller selbst, klein: ein gegessenes Stück und der grüne Sollbereich.
            Z2PlateRing(plate: Self.mark, side: 18, ringWidth: 5)
                .padding(Z2PlateRing.outset(side: 18))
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
