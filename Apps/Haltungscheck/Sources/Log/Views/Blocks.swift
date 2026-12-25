import SwiftUI
import PhotoCore

// Gemeinsame Bausteine aller Seiten: Hauptknopf, Zweitknopf, große Zahl mit Einheit, Seitentitel, Unterseite.

/// Der eine dunkle Hauptknopf einer Seite: Kapsel, 58 hoch.
struct MainButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.action)
            // Gesperrt: graue Fläche mit dunkler Schrift, damit das Wort lesbar bleibt.
            .foregroundStyle(isEnabled ? Brand.onInk : Brand.muted)
            .multilineTextAlignment(.center)
            .padding(.vertical, 8)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(isEnabled ? Brand.ink : Brand.surface2, in: RoundedRectangle(cornerRadius: 36, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.985 : 1)
    }
}

/// Zweitknopf ohne Fläche, mindestens 48 hoch.
struct QuietButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(isEnabled ? Brand.ink : Brand.muted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Zweitknopf mit heller Fläche, 48 hoch: eine echte Alternative zum Hauptknopf („Bei 65 kg bleiben“).
struct SoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(Brand.ink)
            .multilineTextAlignment(.center)
            .padding(.vertical, 6)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Große dünne Zahl mit kleiner Einheit daneben („70 kg“). Wächst mit der Schriftgröße bis `cap`, danach nicht weiter,
/// damit sie in eine Zeile passt.
struct NumberUnit: View {
    let value: String
    var unit: String = ""
    let size: CGFloat
    var cap: CGFloat = 128
    var color: Color = Brand.ink
    /// Uhr: gleich breite Ziffern, damit nichts springt. Sonst risse die schmale 1 Lücken („110“).
    var isClock = false

    @ScaledMetric(relativeTo: .largeTitle) private var grown: CGFloat = 100

    private var points: CGFloat { min(size * grown / 100, cap) }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: points * 0.07) {
            Text(value)
                .font(isClock ? Brand.bigFixed(points).monospacedDigit() : Brand.bigFixed(points))
                .kerning(-0.03 * points)
                .foregroundStyle(color)
                .contentTransition(.numericText())
            if !unit.isEmpty {
                Text(unit)
                    .font(Brand.bigFixed(max(points * 0.36, 13)))
                    .foregroundStyle(Brand.muted)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.45)
        .accessibilityElement(children: .combine)
    }
}

/// Seitentitel: 34, kräftig, links.
struct PageTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Brand.heading(.largeTitle))
            .kerning(-0.6)
            .foregroundStyle(Brand.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kopf eines Reiters: oben die Höhe der Leiste mit einem runden Knopf rechts, darunter der Titel. So steht der Titel auf
/// derselben Höhe wie auf den Unterseiten mit ihrem Pfeil zurück.
struct TabHead<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: () -> Trailing

    /// Höhe der Leiste, die iOS auf den Unterseiten zeichnet.
    private var barHeight: CGFloat {
        if #available(iOS 26.0, *) { return 54 }
        return 44
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                trailing()
            }
            .frame(height: barHeight)
            .padding(.trailing, -4)
            PageTitle(title)
        }
    }
}

extension TabHead where Trailing == EmptyView {
    init(_ title: String) {
        self.init(title: title) { EmptyView() }
    }
}

/// Abschnitt: 22, kräftig.
struct SectionTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Brand.heading(.title2))
            .foregroundStyle(Brand.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Haarlinie zwischen Zeilen.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Brand.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Kleiner Pfeil am Ende einer Zeile.
struct RowArrow: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Brand.steel)
            .accessibilityHidden(true)
    }
}

/// Runder Kopfknopf (Zurück, Schließen, Plus, Mehr) für Seiten ohne Leiste. Er sieht aus wie die Knöpfe, die iOS selbst in
/// die Leiste setzt: ab iOS 26 im runden Glas, davor nur das Zeichen. So gibt es in der ganzen App eine Form.
struct HeadIcon: View {
    let symbol: String

    init(_ symbol: String) { self.symbol = symbol }

    private var icon: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Brand.ink)
            .frame(width: 44, height: 44)
            .contentShape(Circle())
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            icon.glassEffect(.regular.interactive(), in: Circle())
        } else {
            icon.background(Brand.page, in: Circle())
        }
    }
}

extension View {
    /// Unterseite: nur der Pfeil zurück in der Leiste, der Titel steht groß im Inhalt.
    func subpage() -> some View {
        self
            .screenBackground()
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarRole(.editor)
    }

    /// Reiter: keine Leiste, der Titel steht im Inhalt; beim Rollen läuft nichts unter die Uhr.
    func tabPage() -> some View {
        self
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .statusBarGuard()
    }
}
