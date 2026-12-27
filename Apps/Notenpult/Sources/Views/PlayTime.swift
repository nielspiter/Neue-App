import SwiftUI

/// Wie lange schon ohne Metronom gespielt wird, groß wie sonst das Tempo: So ist zu sehen, dass etwas läuft. Die Zeit springt von
/// Sekunde zu Sekunde, ohne Bewegung, und jede Ziffer ist gleich breit, damit nichts wackelt.
struct PlayTime: View {
    let clock: PracticeClock
    let size: CGFloat

    /// Breiteste Ziffer der Schrift (die 4), als Anteil der Größe.
    static let digit: CGFloat = 0.62

    /// Ab 100 Minuten etwas kleiner, damit es in jede Zeile passt.
    static func fitted(_ size: CGFloat, _ text: String) -> CGFloat { text.count > 5 ? size * 0.8 : size }

    /// Nur volle Sekunden zählen; das Zwanzigstel gleicht aus, dass die Anzeige eine Spur zu früh kommt.
    static func text(_ seconds: TimeInterval) -> String { TakeRow.clock((seconds + 0.05).rounded(.down)) }

    var body: some View {
        // Der Takt der Anzeige beginnt mit der Uhr: So fehlt nie eine Sekunde, und keine steht doppelt so lange da.
        TimelineView(.periodic(from: clock.began ?? .now, by: 1)) { context in
            let text = Self.text(clock.seconds(at: context.date)), size = Self.fitted(self.size, text)
            HStack(spacing: 0) {
                ForEach(Array(text.enumerated()), id: \.offset) { _, letter in
                    Text(String(letter)).font(Stil.figure(size)).foregroundStyle(Stil.ink).lineLimit(1).fixedSize()
                        .frame(width: letter == ":" ? nil : Self.digit * size)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("practice.noClick"))
            .accessibilityValue(text)
            .accessibilityAddTraits(.updatesFrequently)
            .accessibilityIdentifier("playTime")
        }
    }
}
