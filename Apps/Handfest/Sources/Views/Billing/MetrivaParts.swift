import SwiftUI
import PhotoCore

/// Bausteine der Schlussfassung v2 (entwuerfe/v2/metriva-v2.html): Listen ohne Karten mit feinen Linien,
/// große leichte Zahl, Umriss-Knopf, Zustand als Punkt + Wort.
typealias Palette = AppRecipe.Palette

/// Große, leichte Zahl (offene Summe auf der Startseite).
struct BigAmount: View {
    let text: String
    var size: CGFloat = 52
    /// Wächst mit der eingestellten Textgröße (Dynamic Type), Grundwert 1 = Entwurfsgröße.
    @ScaledMetric(relativeTo: .largeTitle) private var scale: CGFloat = 1

    var body: some View {
        Text(text)
            .font(.appFixed(size * scale, .light))
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zwei Teile nebeneinander (links Text, rechts Betrag); bei sehr großer Schrift untereinander, damit kein Wort und
/// keine Zahl mitten umbricht.
struct SideBySide<Leading: View, Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var alignment: VerticalAlignment = .center
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) {
                leading()
                trailing()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: 12) {
                leading()
                Spacer(minLength: 8)
                trailing()
            }
        }
    }
}

/// Überschrift einer Gruppe: Titel links, leiser Betrag/Hinweis rechts.
struct GroupTitle: View {
    let title: String
    var trailing: String = ""
    var alert = false

    var body: some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title)
                .font(.app(.title3, .semibold))
                .foregroundStyle(alert ? Palette.alert : Palette.ink)
        } trailing: {
            Text(trailing)
                .font(.app(.subheadline))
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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        VStack(spacing: 0) {
            SideBySide {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.app(.body, .medium))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(isLarge ? nil : 2)
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.app(.subheadline))
                            .foregroundStyle(subtitleColor)
                            .lineLimit(isLarge ? nil : 2)
                    }
                }
            } trailing: {
                VStack(alignment: isLarge ? .leading : .trailing, spacing: 6) {
                    if !amount.isEmpty {
                        Text(amount)
                            .font(.app(.body, .medium))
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
            .font(.app(.subheadline, .semibold))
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
            .font(.app(.headline))
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.center)
            // Gesperrt: graue Fläche mit gut lesbarer Schrift statt eines halb durchsichtigen Knopfes.
            .foregroundStyle(isEnabled ? AppRecipe.onInk : Palette.muted)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? AppRecipe.ink : Palette.field, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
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

    /// Rollt der Inhalt unter die Uhr, deckt die Seitenfarbe ihn dort ab.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Palette.canvas, ignoresSafeAreaEdges: .top)
        }
    }
}

/// Zustand als Punkt + Wort (Angebote): angenommen = Limette, gesendet = Schwarz, Entwurf = Grau,
/// abgelehnt = Rot, abgelaufen = Grau, abgerechnet = Haken.
struct StatusDotLabel: View {
    let doc: BillingDocument
    let isBilled: Bool
    var isExpired = false

    var body: some View {
        let status = DocumentStatus.of(doc)
        HStack(spacing: 6) {
            if isBilled {
                Image(systemName: "checkmark").font(.app(.caption, .semibold)).accessibilityHidden(true)
                Text(T("offer.state.billed"))
            } else {
                Circle().fill(isExpired ? Palette.faint : dotColor(status)).frame(width: 8, height: 8)
                Text(isExpired ? T("offer.state.expired") : status.title)
            }
        }
        .font(.app(.subheadline))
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
