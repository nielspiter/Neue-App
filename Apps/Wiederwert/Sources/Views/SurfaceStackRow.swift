import SwiftUI
import PhotoCore

/// Paket WW-0008 (Bauplan WW-7): Stapel-Zeile der nahen Fassung wie „meine Inserate“. Nur hinter `NewSurface.isOn`.
/// Zeigt nur, was `StackRowContent` liefert; Farben und Formen kommen aus `SurfaceStyle.current`.
struct SurfaceStackRow: View {
    @Environment(\.theme) private var theme
    let content: StackRowContent

    var body: some View {
        let style = SurfaceStyle.current
        HStack(alignment: .top, spacing: style.spacing.s + style.spacing.xs) {
            ItemThumb(data: content.photo, size: 72)
                .clipShape(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous))
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                // Nichts mit „…“ abschneiden (Checkliste Punkt 1): lieber eine zweite Zeile.
                Text(content.title)
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(style.primaryText.color)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                if let price = content.price {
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
            Spacer(minLength: style.spacing.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(style.secondaryText.color)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("stack.row.menuHint"))
    }
}
