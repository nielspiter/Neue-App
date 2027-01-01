import SwiftUI
import PhotoCore

/// Schrift der App: San Francisco in festen Größen, die mit der eingestellten Schriftgröße wachsen, aber nur so weit, dass Wörter ganz bleiben.
enum JKType {
    /// Textstufe von iOS, an der eine Größe hängt.
    static func style(_ size: CGFloat) -> Font.TextStyle {
        switch size {
        case 40...: return .largeTitle
        case 26..<40: return .title
        case 20..<26: return .title3
        case 16..<20: return .body
        case 14..<16: return .subheadline
        case 12..<14: return .footnote
        default: return .caption2
        }
    }

    /// Obergrenze: Titel bis 46, Text bis 31, kleine Schrift bis 27, große Zahlen bis zum 1,4-Fachen.
    static func cap(_ size: CGFloat) -> CGFloat {
        switch size {
        case 40...: return size * 1.4
        case 26..<40: return 46
        case 20..<26: return 36
        case 14..<20: return 31
        case 12..<14: return 27
        default: return 22
        }
    }
}

private struct JKTextModifier: ViewModifier {
    @ScaledMetric private var scaled: CGFloat
    private let cap: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight) {
        _scaled = ScaledMetric(wrappedValue: size, relativeTo: JKType.style(size))
        cap = JKType.cap(size)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: min(scaled, cap), weight: weight))
    }
}

/// Fläche, die über der Karte schwebt: hell mit Schatten, dunkel mit feiner Linie.
private struct JKFloat<Outline: InsettableShape>: ViewModifier {
    let shape: Outline
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content
            .background {
                shape.fill(AppRecipe.card)
                    .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.13), radius: 12, y: 6)
                    .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.08), radius: 1.5, y: 1)
            }
            .overlay {
                if scheme == .dark { shape.strokeBorder(AppRecipe.hairline, lineWidth: 1).allowsHitTesting(false) }
            }
    }
}

private struct JKSheet: ViewModifier {
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
        content.background {
            shape.fill(AppRecipe.page)
                .overlay { if scheme == .dark { shape.strokeBorder(AppRecipe.hairline, lineWidth: 1) } }
                // Reicht unter die Leiste und einen Punkt über die Seiten: Nur die obere Kante ist zu sehen.
                .padding(.bottom, -40)
                .padding(.horizontal, -1)
                .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.09), radius: 10, y: -4)
        }
    }
}

extension View {
    /// Schrift der App in Punkt, z. B. `.jk(30, .semibold)`.
    func jk(_ size: CGFloat, _ weight: Font.Weight = .regular) -> some View { modifier(JKTextModifier(size: size, weight: weight)) }

    func jkFloat(_ shape: some InsettableShape) -> some View { modifier(JKFloat(shape: shape)) }

    /// Blatt am unteren Rand über der Karte: volle Breite, oben Radius 28. Dunkel trennt eine feine Linie statt des Schattens.
    func jkSheet() -> some View { modifier(JKSheet()) }

    /// Gewählt heißt überall: schwarzer Rand auf Weiß. Sonst eine ruhige graue Fläche.
    func jkChoice(_ isOn: Bool, radius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return background(isOn ? AppRecipe.page : AppRecipe.soft, in: shape)
            .overlay { if isOn { shape.strokeBorder(AppRecipe.ink, lineWidth: 2) } }
    }

    /// Karte über der Karte, Radius 24.
    func jkCard() -> some View { jkFloat(RoundedRectangle(cornerRadius: AppRecipe.cardRadius, style: .continuous)) }

    /// Inhalt läuft beim Blättern nicht unter Uhr und Akku.
    func jkCoversStatusBar(_ color: Color = AppRecipe.page) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }

    /// Feste Fläche am unteren Rand: deckend, kein Verlauf, damit keine Zeile halb ausgeblendet dasteht.
    /// Die Linie als Oberkante erscheint nur, solange Inhalt (`jkEnds`) darunter durchrollt.
    func jkFooter(_ edge: FooterEdge) -> some View { modifier(JKFooter(edge: edge)) }

    /// Merkt sich, wo der rollende Inhalt endet.
    func jkEnds(_ edge: FooterEdge) -> some View {
        onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY.rounded() } action: { edge.contentEnd = $0 }
    }

    /// Unterseite: Titel klein in der Leiste, Grund der App.
    func jkSubpage(_ title: String) -> some View {
        background(AppRecipe.page.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
    }
}

/// Wo der Inhalt endet und wo der feste Fuß beginnt. Nur der Fuß liest mit, die Seite zeichnet beim Rollen nicht neu.
@Observable
final class FooterEdge {
    var contentEnd: CGFloat = 0
    var footTop: CGFloat = .infinity
    /// Inhalt liegt unter dem Fuß.
    var isCovering: Bool { contentEnd > footTop + 1 }
}

private struct JKFooter: ViewModifier {
    let edge: FooterEdge

    func body(content: Content) -> some View {
        content
            .background(AppRecipe.page.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { if edge.isCovering { JKLine() } }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY.rounded() } action: { edge.footTop = $0 }
    }
}

/// 1-pt-Linie zwischen Zeilen.
struct JKLine: View {
    var body: some View { Rectangle().fill(AppRecipe.hairline).frame(height: 1).accessibilityHidden(true) }
}

/// Kopf jeder Hauptseite: Titel links 20, Oberkante 60, rechts die Knöpfe.
struct PageHead<Trailing: View>: View {
    let title: String
    /// Kleiner, wo gleich darunter die eigentliche Antwort groß steht.
    var size: CGFloat = 30
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 10) {
            Text(title).jk(size, .semibold).foregroundStyle(AppRecipe.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            trailing
        }
        .frame(minHeight: 44)
        .padding(.top, 2)
    }
}

/// Runder Knopf 44, bei sehr großer Schrift 56.
struct RoundIcon: View {
    let symbol: String
    /// Schwebt über der Karte (Schatten) oder liegt ruhig auf der Seite.
    var floats = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let icon = Image(systemName: symbol)
            .font(.system(size: big ? 25 : 18, weight: .medium))
            .foregroundStyle(AppRecipe.ink)
            .frame(width: big ? 56 : 44, height: big ? 56 : 44)
        if floats {
            icon.jkFloat(Circle()).contentShape(Circle())
        } else {
            icon.background(AppRecipe.soft, in: Circle()).contentShape(Circle())
        }
    }
}

/// Ruhige Marke „Premium“ mit Schloss.
struct PremiumTag: View {
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "lock").imageScale(.small)
            Text(T("me.premium.name")).lineLimit(1).fixedSize()
        }
        .jk(14, .semibold)
        .foregroundStyle(AppRecipe.ink)
        .padding(.leading, 9).padding(.trailing, 12)
        .frame(minHeight: 30)
        .background(AppRecipe.soft, in: Capsule())
    }
}

/// Zeile einer Liste ohne Kasten: links der Name, rechts Wert und Pfeil. Bei sehr großer Schrift untereinander.
struct JKRow: View {
    let title: String
    var value: String?
    var symbol = "chevron.right"
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        HStack(spacing: 8) {
            layout {
                Text(title).jk(16).foregroundStyle(AppRecipe.ink)
                if !stacked { Spacer(minLength: 0) }
                if let value {
                    Text(value).jk(16).foregroundStyle(AppRecipe.muted).multilineTextAlignment(stacked ? .leading : .trailing)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if stacked { Spacer(minLength: 0) }
            Image(systemName: symbol).jk(13, .semibold).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 54)
        .contentShape(Rectangle())
    }
}

private extension View {
    /// Gedrückt sofort dunkler und einen Hauch kleiner, beim Loslassen weich zurück. Mit „Bewegung reduzieren“ bleibt die Größe.
    func jkPressed(_ isPressed: Bool, dim: Double, reduceMotion: Bool) -> some View {
        opacity(isPressed ? dim : 1)
            .scaleEffect(isPressed && !reduceMotion ? 0.98 : 1)
            .animation(isPressed ? nil : .easeOut(duration: 0.18), value: isPressed)
    }
}

/// Hauptknopf: 54 hoch, voll rund. Gesperrt bleibt er gut lesbar (Grau mit dunkler Schrift statt blasser Tinte).
struct JKPrimaryStyle: ButtonStyle {
    /// Kleiner nur, wo auf dem kleinen iPhone jede Zeile zählt; nie unter 44.
    var minHeight: CGFloat = 54
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .jk(17, .semibold)
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? AppRecipe.onAction : AppRecipe.disabledText)
            .padding(.horizontal, PremiumMetrics.outer)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 76 : minHeight)
            .background(isEnabled ? AppRecipe.action : AppRecipe.disabledFill, in: RoundedRectangle(cornerRadius: typeSize.isAccessibilitySize ? 38 : minHeight / 2, style: .continuous))
            .contentShape(Rectangle())
            .jkPressed(configuration.isPressed, dim: 0.82, reduceMotion: reduceMotion)
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed) { _, isPressed in isPressed }
    }
}

/// Zweiter Knopf: ruhige graue Fläche, gleiche Höhe.
struct JKQuietStyle: ButtonStyle {
    var minHeight: CGFloat = 54
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .jk(16, .semibold)
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? AppRecipe.ink : AppRecipe.disabledText)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(AppRecipe.soft, in: RoundedRectangle(cornerRadius: minHeight / 2, style: .continuous))
            .contentShape(Rectangle())
            .jkPressed(configuration.isPressed, dim: 0.6, reduceMotion: reduceMotion)
    }
}

extension ButtonStyle where Self == JKQuietStyle {
    static var jkQuiet: JKQuietStyle { JKQuietStyle() }
}

extension ButtonStyle where Self == JKPrimaryStyle {
    static var jkPrimary: JKPrimaryStyle { JKPrimaryStyle() }
}
