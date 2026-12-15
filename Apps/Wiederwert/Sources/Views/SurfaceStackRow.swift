import SwiftUI
import PhotoCore

/// Paket WW-0008 (Bauplan WW-7): Stapel-Zeile der nahen Fassung wie „meine Inserate“. Nur hinter `NewSurface.isOn`.
/// Zeigt nur, was `StackRowContent` liefert; Farben und Formen kommen aus `SurfaceStyle.current`.
struct SurfaceStackRow: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let content: StackRowContent

    var body: some View {
        let style = SurfaceStyle.current
        // WW-0023: Bei sehr großer Schrift steht das Foto über dem Text, sonst bleibt die Textspalte zu schmal
        // und Wörter brechen mitten im Wort um (wie `StackView` bei den Zählern).
        let large = dynamicTypeSize.isAccessibilitySize
        let outer = AnyLayout(HStackLayout(alignment: .top, spacing: style.spacing.cozy))
        let inner = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: style.spacing.s))
                          : AnyLayout(HStackLayout(alignment: .top, spacing: style.spacing.cozy))
        outer {
            inner {
            ItemThumb(data: content.photo, size: 72)
                .clipShape(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous))
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                // Nichts mit „…“ abschneiden (Checkliste Punkt 1): lieber eine zweite Zeile.
                Text(content.title)
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(style.primaryText.color)
                    .lineLimit(large ? nil : 2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: large)
                // Grundstil „Preisauszeichner“: Preis rechts groß wie auf dem Hängeetikett; bei sehr großer Schrift hier.
                if let price = content.price, !tagPrice(large: large) {
                    Text(price)
                        .font(theme.font(.body, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(content.priceOpen ? Color.openText : style.primaryText.color)
                }
                Text(content.status)
                    .font(theme.font(.footnote))
                    .foregroundStyle(style.secondaryText.color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if let task = content.nextTask {
                    Text(task)
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(content.isOpen ? Color.openText : style.accentText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            }
            Spacer(minLength: style.spacing.xs)
            if let price = content.price, tagPrice(large: large) {
                Text(price)
                    .font(WWFont.figure(22, relativeTo: .title3))
                    // Akzent nur für Handlungen (Blindtest 15.12., Verbesserung 4): Preis in Schriftfarbe.
                    .foregroundStyle(content.priceOpen ? Color.openText : (style.ownFonts ? style.accentText.color : style.primaryText.color))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .layoutPriority(1)
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(style.secondaryText.color)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, style.ownFonts ? style.spacing.m : 0)
        .surfaceCard()
        // Lochung des Hängeetiketts (nur Schmuck, nur im Grundstil mit eigener Formensprache).
        .overlay(alignment: .leading) {
            if style.ownFonts {
                Circle()
                    .strokeBorder(style.lineColor.color, lineWidth: style.lineWidth)
                    .background(Circle().fill(style.background.color))
                    .frame(width: 10, height: 10)
                    .padding(.leading, 10)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("stack.row.menuHint"))
    }

    /// Preis rechts als große Zahl (Entwurf v2 „Orchidee“ wie zuvor „Preisauszeichner“), nicht bei sehr großer Schrift.
    private func tagPrice(large: Bool) -> Bool { !large }
}
