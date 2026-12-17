import SwiftUI
import PhotoCore

/// Bausteine der Schlussfassung v2 (entwuerfe/v2/metriva-v2.html): Listen ohne Karten mit feinen Linien,
/// große leichte Zahl mit schmalem Limetten-Strich, Umriss-Knopf, Zustand als Punkt + Wort.
typealias Palette = AppRecipe.Palette

/// Große, leichte Zahl mit Limetten-Strich darunter (Markenzeichen 1 auf Start, Rechnung).
struct BigAmount: View {
    let text: String
    var size: CGFloat = 52
    /// Wächst mit der eingestellten Textgröße (Dynamic Type), Grundwert 1 = Entwurfsgröße.
    @ScaledMetric(relativeTo: .largeTitle) private var scale: CGFloat = 1

    var body: some View {
        Text(text)
            .font(.system(size: size * scale, weight: .light))
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.bottom, 2)
            .background(alignment: .bottom) {
                Rectangle()
                    .fill(AppRecipe.lime)
                    .frame(height: max(4, size / 9))
                    .offset(y: max(2, size / 16))
            }
            .accessibilityAddTraits(.isHeader)
    }
}

/// Überschrift einer Gruppe: Titel links, leiser Betrag/Hinweis rechts.
struct GroupTitle: View {
    let title: String
    var trailing: String = ""
    var alert = false

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(alert ? Palette.alert : Palette.ink)
            Spacer(minLength: 8)
            Text(trailing)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(Palette.muted)
        }
        .padding(.top, 28)
        .padding(.bottom, 6)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Eine Zeile einer Liste ohne Karte: Titel und Unterzeile links, Betrag (und Zusatz) rechts, Linie darunter.
struct LedgerRow<Trailing: View>: View {
    let title: String
    var subtitle: String = ""
    var subtitleColor: Color = Palette.muted
    var amount: String = ""
    var amountColor: Color = Palette.ink
    var showsDivider = true
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundStyle(subtitleColor)
                            .lineLimit(2)
                    }
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 6) {
                    if !amount.isEmpty {
                        Text(amount)
                            .font(.body.weight(.medium))
                            .monospacedDigit()
                            .foregroundStyle(amountColor)
                    }
                    trailing()
                }
            }
            .padding(.vertical, 14)
            if showsDivider {
                Rectangle().fill(Palette.line).frame(height: 1)
            }
        }
        .contentShape(Rectangle())
    }
}

extension LedgerRow where Trailing == EmptyView {
    init(title: String, subtitle: String = "", subtitleColor: Color = Palette.muted, amount: String = "",
         amountColor: Color = Palette.ink, showsDivider: Bool = true) {
        self.init(title: title, subtitle: subtitle, subtitleColor: subtitleColor, amount: amount,
                  amountColor: amountColor, showsDivider: showsDivider) { EmptyView() }
    }
}

/// Kleiner Umriss-Knopf als Pille (z. B. „Erinnern“).
struct OutlinePillStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .overlay(Capsule().stroke(Palette.line, lineWidth: 1.5))
            // Tippfläche mindestens 44 pt hoch, ohne das Aussehen oder den Abstand zu ändern.
            .padding(.vertical, 5)
            .contentShape(Rectangle())
            .padding(.vertical, -5)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Großer schwarzer Hauptknopf über die ganze Breite (Pille).
struct InkPillStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(AppRecipe.onInk)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(AppRecipe.ink, in: Capsule())
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.8 : 1)
    }
}

/// Hellgrüner Knopf (Tönung Limette) für die Foto-Vorschläge.
struct LimeSoftStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Palette.limeInk)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Palette.limeSoft, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Weiße Karte mit Radius 20 und feinem Schatten.
struct SoftCard: ViewModifier {
    var padding: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }
}

extension View {
    func softCard(padding: CGFloat = 20) -> some View { modifier(SoftCard(padding: padding)) }
}

/// Zustand als Punkt + Wort (Angebote): angenommen = Limette, gesendet = Schwarz, Entwurf = Grau,
/// abgelehnt = Rot, abgerechnet = Haken.
struct StatusDotLabel: View {
    let doc: BillingDocument
    let isBilled: Bool

    var body: some View {
        let status = DocumentStatus.of(doc)
        HStack(spacing: 6) {
            if isBilled {
                Image(systemName: "checkmark").font(.caption.weight(.semibold)).accessibilityHidden(true)
                Text(T("offer.state.billed"))
            } else {
                Circle().fill(dotColor(status)).frame(width: 8, height: 8)
                Text(status.title)
            }
        }
        .font(.subheadline)
        .foregroundStyle(textColor(status))
        .accessibilityElement(children: .combine)
    }

    private func dotColor(_ status: DocumentStatus) -> Color {
        switch status {
        case .accepted: AppRecipe.lime
        case .sent: Palette.ink
        case .declined: Palette.alert
        default: Palette.faint
        }
    }

    private func textColor(_ status: DocumentStatus) -> Color {
        if isBilled { return Palette.muted }
        switch status {
        case .accepted: return Palette.limeInk
        case .declined: return Palette.alert
        default: return Palette.muted
        }
    }
}
