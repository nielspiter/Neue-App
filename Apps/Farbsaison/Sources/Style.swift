import SwiftUI
import UIKit

/// Farblose Bedienung: Weiß, ein helles Grau, Tinte. Farbe kommt nur aus den Paletten.
enum Ink {
    static let ground = dynamic(0xFFFFFF, 0x101013)
    static let second = dynamic(0xF4F5F7, 0x1D1D21)
    static let text = dynamic(0x16161A, 0xF2F2F4)
    static let onText = dynamic(0xFFFFFF, 0x16161A)
    static let quiet = dynamic(0x5B6070, 0xA9ADB9)
    static let line = dynamic(0xE3E5E9, 0x34343A)

    /// Schriftfarbe auf einem Stoff: Weiß oder Schwarz. Eins von beiden hat immer mindestens 4,5 Kontrast (getestet);
    /// Tinte statt Schwarz käme auf mittleren Tönen wie Graugrün nur auf gut 4.
    static func on(_ cloth: UInt32) -> Color {
        ColorMath.carriesWhiteText(cloth) ? .white : .black
    }

    static let margin: CGFloat = 22
    static let gap: CGFloat = 36

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? color(dark) : color(light) })
    }

    private static func color(_ hex: UInt32) -> UIColor {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        return UIColor(red: red, green: green, blue: blue, alpha: 1)
    }
}

/// Hausschrift „Bricolage Grotesque“ (OFL, liegt in Resources/Fonts). Alle Größen wachsen mit der Schriftgröße des iPhones.
enum Face {
    static let regular = "BricolageGrotesque-Regular"
    static let medium = "BricolageGrotesque-Medium"
    static let semibold = "BricolageGrotesque-SemiBold"

    static func name(_ weight: Font.Weight) -> String {
        switch weight {
        case .medium: return medium
        case .semibold, .bold: return semibold
        default: return regular
        }
    }

    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom(name(weight), size: size, relativeTo: style)
    }

    /// Wächst nicht mit: nur für Menüleiste und Teilbild.
    static func fixed(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom(name(weight), fixedSize: size)
    }

    /// Größe, bei der das längste Wort noch in `width` passt: Wörter werden kleiner statt mitten geteilt.
    static func size(_ size: CGFloat, fitting text: String, in width: CGFloat, weight: Font.Weight = .semibold) -> CGFloat {
        guard width > 0, let font = UIFont(name: name(weight), size: size) else { return size }
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        var widest: CGFloat = 0
        for word in words(in: text) {
            widest = max(widest, (word as NSString).size(withAttributes: attributes).width)
        }
        return widest > width ? size * width / widest * 0.98 : size
    }

    /// Teile, zwischen denen umbrochen werden darf: nach Leerzeichen und nach Bindestrichen („Verde-acinzentado“).
    static func words(in text: String) -> [String] {
        text.replacingOccurrences(of: "-", with: "- ").split(separator: " ").map(String.init)
    }

    /// Titel in Apples Navigationsleiste in derselben Schrift.
    @MainActor static func applyToNavigationBar() {
        let bar = UINavigationBar.appearance()
        if let small = UIFont(name: semibold, size: 17) { bar.titleTextAttributes = [.font: small] }
        if let large = UIFont(name: semibold, size: 38) { bar.largeTitleTextAttributes = [.font: large] }
    }
}

extension View {
    /// Name des Farbtyps und Seitentitel.
    func heroText(_ size: CGFloat = 40) -> some View {
        font(Face.font(size, .semibold, relativeTo: .largeTitle))
            .tracking(size * -0.02)
            .foregroundStyle(Ink.text)
            .minimumScaleFactor(0.55)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityAddTraits(.isHeader)
    }

    /// Überschrift eines Abschnitts.
    func sectionText() -> some View {
        font(Face.font(22, .semibold, relativeTo: .title3))
            .tracking(-0.3)
            .foregroundStyle(Ink.text)
            .accessibilityAddTraits(.isHeader)
    }

    func bodyText(_ color: Color = Ink.text, weight: Font.Weight = .regular) -> some View {
        font(Face.font(17, weight)).foregroundStyle(color)
    }

    /// Nebenzeile 15 pt.
    func quietText(_ size: CGFloat = 15) -> some View {
        font(Face.font(size, relativeTo: .subheadline)).foregroundStyle(Ink.quiet)
    }

    /// Text-Knopf ohne Fläche, gut antippbar.
    func linkText() -> some View {
        font(Face.font(17, .medium))
            .foregroundStyle(Ink.text)
            .underline(true, color: Ink.line)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }

    /// Beim Scrollen läuft nichts unter die Uhr.
    func clockGuard() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Ink.ground, ignoresSafeAreaEdges: .top)
        }
    }

    func inkGround() -> some View { background(Ink.ground.ignoresSafeArea()) }
}

/// Der eine Hauptknopf eines Bildschirms.
struct InkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.font(17, .semibold))
            .foregroundStyle(isEnabled ? Ink.onText : Ink.quiet)
            .multilineTextAlignment(.center)
            // Lange Beschriftungen brechen um, statt abgeschnitten zu werden.
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? Ink.text : Ink.second, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Weg: graue Fläche, gleiche Form.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.font(17, .medium))
            .foregroundStyle(Ink.text)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Ink.second, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Unten festgehaltener Knopf auf dem Grund der Seite; der Inhalt scrollt darunter weg und wird nicht verdeckt.
struct BottomBar<Content: View>: View {
    /// Feine Linie oben, wenn Inhalt sichtbar darunter weiterläuft.
    var showsLine = true
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 8, content: content)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
            .background(Ink.ground.ignoresSafeArea())
            .overlay(alignment: .top) { if showsLine { Rectangle().fill(Ink.line).frame(height: 0.5) } else { SoftEdge() } }
    }
}

/// Der Inhalt läuft über dem Knopf weich aus, statt mitten in einer Zeile zu enden.
struct SoftEdge: View {
    static let height: CGFloat = 18

    var body: some View {
        LinearGradient(colors: [Ink.ground.opacity(0), Ink.ground], startPoint: .top, endPoint: .bottom)
            .frame(height: Self.height)
            .offset(y: -Self.height)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
