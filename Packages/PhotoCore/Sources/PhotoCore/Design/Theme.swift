import SwiftUI
import UIKit

/// Aussehen einer App. Jede App hat eigene Farben, Schrift, Formen und einen eigenen Aufbau
/// (`layout`), damit jede App ein eigenständiges Produkt ist.
public struct Theme: Sendable {
    /// Wie Karten gezeichnet werden.
    public enum Surface: Sendable {
        /// Gefüllte Fläche ohne Rand (ruhig, iOS-typisch).
        case filled
        /// Feiner Rand, flach (sachlich, gut für Dokumente und Listen).
        case outlined
        /// Weicher Schatten (plastisch, gut für Shopping und Werte).
        case elevated
    }

    /// Form der großen Knöpfe.
    public enum ButtonShape: Sendable {
        case capsule
        case rounded
        case block
    }

    /// Füllung der großen Knöpfe.
    public enum ButtonFill: Sendable {
        case gradient
        case solid
    }

    /// Hintergrund der Bildschirme.
    public enum Backdrop: Sendable {
        /// Helles Grau wie in den iOS-Einstellungen.
        case grouped
        /// Zarter Farbverlauf in der Akzentfarbe von oben.
        case tinted
        /// Reines Weiß bzw. Schwarz.
        case plain
    }

    public var accent: Color
    public var accentSecondary: Color
    /// Farbe für Text/Symbole auf der Akzentfarbe.
    public var onAccent: Color
    public var fontDesign: Font.Design
    public var cornerRadius: CGFloat
    /// Symbol für den Kamera-Knopf (SF Symbol).
    public var scanSymbol: String
    public var surface: Surface
    public var buttonShape: ButtonShape
    public var buttonFill: ButtonFill
    public var backdrop: Backdrop
    /// Gewicht der Überschriften (`.bold`, `.heavy`, `.semibold` ...).
    public var headingWeight: Font.Weight
    /// Aufbau und Ablauf: Menüleiste, Fragebogen, Bezahlseite, Analyse-Moment, Fahrplan.
    public var layout: LayoutVariants
    /// Gestaltungs-System. `.premium` schaltet die strenge Gestaltung nach docs/design/PREMIUM_LEITFADEN.md ein
    /// (ruhige Tasten ohne Verlauf und Federn, Karten ohne Schatten). Am einfachsten über `Theme.premium(accent:)`.
    public var system: DesignSystem = .classic
    /// Eigene Schrift der App (Dateien liegen in der App). `nil` = Systemschrift.
    public var typeface: Typeface?
    /// Eigene Seitenfarbe für Fragebogen und Bezahlseite, damit sie zur restlichen App passen. `nil` = nach `backdrop`.
    public var page: Color?
    /// Akzentfarbe für Schrift, wenn `accent` auf hellem Grund zu blass zum Lesen ist. `nil` = `accent`.
    public var accentInk: Color?
    /// Hauptknopf im Fragebogen: Text links, Pfeil rechts (statt mittig).
    public var buttonArrow = false

    /// Namen der eigenen Schriftschnitte, z. B. „NataSans-Regular“ und „NataSans-SemiBold“.
    public struct Typeface: Sendable, Equatable {
        public let regular: String
        public let strong: String
        public init(regular: String, strong: String) { self.regular = regular; self.strong = strong }

        func font(_ style: Font.TextStyle, weight: Font.Weight) -> Font {
            let font = Font.custom(Self.isStrong(weight) ? strong : regular, size: Self.size(style), relativeTo: style)
            // Eine einzige variable Schriftdatei (gleicher Name für beide Schnitte): Das Gewicht stellt iOS darin ein.
            return regular == strong ? font.weight(weight) : font
        }

        /// Kräftiger Schnitt in fester Größe (die Größe ist schon mit der Schriftgröße des iPhones gerechnet).
        func fixed(_ size: CGFloat) -> Font {
            let font = Font.custom(strong, fixedSize: size)
            return regular == strong ? font.weight(.semibold) : font
        }

        static func isStrong(_ weight: Font.Weight) -> Bool { [.semibold, .bold, .heavy, .black].contains(weight) }

        /// Grundgrößen von iOS; wachsen über `relativeTo` mit der Schriftgröße des iPhones.
        static func size(_ style: Font.TextStyle) -> CGFloat {
            switch style {
            case .largeTitle: 34
            case .title: 28
            case .title2: 22
            case .title3: 20
            case .headline, .body: 17
            case .callout: 16
            case .subheadline: 15
            case .footnote: 13
            case .caption: 12
            case .caption2: 11
            default: 17
            }
        }
    }

    /// Welche Gestaltungsregeln die Kern-Bausteine anwenden.
    public enum DesignSystem: Sendable {
        /// Bisheriges Aussehen der App (Verlauf, Kapsel, Federn je nach Einstellung).
        case classic
        /// Strenge Gestaltung: eine Akzentfarbe vollflächig, Radien 16/12/8, Tasten mindestens 50 hoch, keine Schatten.
        case premium
    }

    public init(
        accent: Color,
        accentSecondary: Color,
        onAccent: Color = .white,
        fontDesign: Font.Design = .rounded,
        cornerRadius: CGFloat = 22,
        scanSymbol: String = "camera.fill",
        surface: Surface = .filled,
        buttonShape: ButtonShape = .capsule,
        buttonFill: ButtonFill = .gradient,
        backdrop: Backdrop = .grouped,
        headingWeight: Font.Weight = .bold,
        layout: LayoutVariants = LayoutVariants()
    ) {
        self.accent = accent
        self.accentSecondary = accentSecondary
        self.onAccent = onAccent
        self.fontDesign = fontDesign
        self.cornerRadius = cornerRadius
        self.scanSymbol = scanSymbol
        self.surface = surface
        self.buttonShape = buttonShape
        self.buttonFill = buttonFill
        self.backdrop = backdrop
        self.headingWeight = headingWeight
        self.layout = layout
    }

    public var gradient: LinearGradient {
        LinearGradient(colors: [accent, accentSecondary], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// Füllung für Haupt-Knöpfe und Kamera-Knopf (Verlauf oder einfarbig, je nach `buttonFill`).
    public var actionFill: AnyShapeStyle {
        switch buttonFill {
        case .gradient: return AnyShapeStyle(gradient)
        case .solid: return AnyShapeStyle(accent)
        }
    }

    /// Form der großen Knöpfe.
    public var actionShape: AnyShape {
        switch buttonShape {
        case .capsule: return AnyShape(Capsule())
        case .rounded:
            return AnyShape(RoundedRectangle(cornerRadius: system == .premium ? PremiumMetrics.buttonRadius : 16, style: .continuous))
        case .block: return AnyShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    public func font(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        typeface?.font(style, weight: weight) ?? .system(style, design: fontDesign, weight: weight)
    }

    /// Wie `font`, aber ohne eigene Schrift immer die normale Systemschrift (für Stellen, die `fontDesign` nie nutzten).
    public func text(_ style: Font.TextStyle, weight: Font.Weight? = nil) -> Font {
        typeface?.font(style, weight: weight ?? (style == .headline ? .semibold : .regular))
            ?? weight.map { Font.system(style, weight: $0) } ?? .system(style)
    }

    /// Schrift für Überschriften im Gewicht der App.
    public func heading(_ style: Font.TextStyle) -> Font {
        font(style, weight: headingWeight)
    }

    /// Aufbau des Abo-Blocks im Profil: ausdrücklich gewählt oder passend zum Hintergrund.
    public var resolvedProfile: LayoutVariants.Profile {
        if let profile = layout.profile { return profile }
        switch backdrop {
        case .grouped: return .list
        case .tinted: return .card
        case .plain: return .banner
        }
    }

    /// Dieselbe Gestaltung, aber mit Akzentfarben, die auch in der dunklen Ansicht lesbar bleiben:
    /// Sehr dunkle Farben werden dort automatisch aufgehellt. Der Kern wendet das auf jede App an.
    public func readableInDarkMode() -> Theme {
        var copy = self
        copy.accent = Self.liftedInDarkMode(accent)
        copy.accentSecondary = Self.liftedInDarkMode(accentSecondary)
        return copy
    }

    /// Helligkeit (0 bis 1), wie sie für Kontrast gerechnet wird.
    static func luminance(red: CGFloat, green: CGFloat, blue: CGFloat) -> CGFloat {
        func linear(_ value: CGFloat) -> CGFloat {
            value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// Mischt so viel Weiß bei, bis die Farbe mindestens `target` hell ist.
    static func lifted(red: CGFloat, green: CGFloat, blue: CGFloat, target: CGFloat = 0.2) -> (red: CGFloat, green: CGFloat, blue: CGFloat) {
        var result = (red: red, green: green, blue: blue)
        var share: CGFloat = 0
        while luminance(red: result.red, green: result.green, blue: result.blue) < target, share < 1 {
            share += 0.05
            result = (red + (1 - red) * share, green + (1 - green) * share, blue + (1 - blue) * share)
        }
        return result
    }

    private static func liftedInDarkMode(_ color: Color) -> Color {
        let base = UIColor(color)
        return Color(uiColor: UIColor { traits in
            let resolved = base.resolvedColor(with: traits)
            guard traits.userInterfaceStyle == .dark else { return resolved }
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            guard resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return resolved }
            let clamped = (min(max(red, 0), 1), min(max(green, 0), 1), min(max(blue, 0), 1))
            guard luminance(red: clamped.0, green: clamped.1, blue: clamped.2) < 0.26 else { return resolved }
            let light = lifted(red: clamped.0, green: clamped.1, blue: clamped.2, target: 0.26)
            return UIColor(red: light.red, green: light.green, blue: light.blue, alpha: alpha)
        })
    }

    public static let `default` = Theme(accent: .blue, accentSecondary: .purple)

    /// Strenge Gestaltung nach dem Leitfaden: Systemschrift, eine Akzentfarbe ohne Verlauf, Karten mit Radius 16
    /// ohne Schatten, Haupttaste mit Radius 12, ruhige Menüleiste, ruhiger Analyse-Moment, ruhige Bezahlseite.
    /// `accent` muss zu `onAccent` mindestens 4,5:1 Kontrast haben (prüfbar mit `Theme.contrast`).
    public static func premium(
        accent: Color, onAccent: Color = .white, scanSymbol: String = "camera.fill",
        layout: LayoutVariants? = nil
    ) -> Theme {
        var variants = layout ?? LayoutVariants()
        if layout == nil {
            variants.shell = .quiet
            variants.discovery = .calm
            variants.paywall = .calm
        }
        var theme = Theme(
            accent: accent, accentSecondary: accent, onAccent: onAccent, fontDesign: .default,
            cornerRadius: PremiumMetrics.cardRadius, scanSymbol: scanSymbol, surface: .filled,
            buttonShape: .rounded, buttonFill: .solid, backdrop: .grouped, headingWeight: .bold, layout: variants
        )
        theme.system = .premium
        return theme
    }

    /// Kontrast zweier Farben nach WCAG (1 bis 21), in heller Darstellung gerechnet.
    public static func contrast(_ first: Color, _ second: Color) -> Double {
        contrast(first, second, style: .light)
    }

    /// Kontrast zweier Farben nach WCAG (1 bis 21) in der angegebenen Darstellung (hell oder dunkel).
    public static func contrast(_ first: Color, _ second: Color, style: UIUserInterfaceStyle) -> Double {
        func value(_ color: Color) -> CGFloat {
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            let resolved = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
            guard resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return 0 }
            return luminance(red: min(max(red, 0), 1), green: min(max(green, 0), 1), blue: min(max(blue, 0), 1))
        }
        let a = value(first), b = value(second)
        return Double((max(a, b) + 0.05) / (min(a, b) + 0.05))
    }
}

/// Aufbau-Varianten. Jede App wählt eine eigene Kombination (siehe docs/VARIANTEN.md).
public struct LayoutVariants: Sendable {
    /// Menüleiste unten.
    public enum Shell: Sendable {
        /// Leiste über die ganze Breite, großer Kamera-Knopf in der Mitte.
        case dock
        /// Schwebende Pille mit den Bereichen, Kamera-Knopf rechts daneben.
        case floating
        /// Klassische Leiste, Kamera als beschrifteter Knopf darüber rechts.
        case classic
        /// Ruhige Leiste: Ziele gleich groß, aktives Ziel durch gefülltes Symbol und dunkle Schrift, die Kamera
        /// als vollflächige Taste in der Mitte, ohne Leuchten und ohne Überstand.
        case quiet
    }

    /// Fortschrittsanzeige im Fragebogen.
    public enum OnboardingProgress: Sendable {
        case bar
        case segments
        case counter
    }

    /// Darstellung der Antworten im Fragebogen.
    public enum OnboardingOptions: Sendable {
        /// Breite Zeilen untereinander.
        case rows
        /// Kacheln in zwei Spalten (Symbol oben).
        case tiles
    }

    /// Reihenfolge beim ersten Start.
    public enum Entry: Sendable {
        /// Fragen → persönlicher Plan → Bezahlseite → Hauptbereich.
        case planThenPaywall
        /// Fragen → persönlicher Plan → Hauptbereich. Bezahlseite erst, wenn die Gratis-Analysen verbraucht sind.
        case planThenMain
        /// Kurze Begrüßung → Hauptbereich, die Kamera öffnet sich sofort für die erste Analyse.
        case straightToScan
    }

    /// Aufbau der Bezahlseite. Preis, Laufzeit und Schließen-Knopf sind in jeder Variante gleich gut sichtbar.
    public enum Paywall: Sendable {
        /// Vorteile als Liste, Zeitleiste für den Gratis-Test.
        case timeline
        /// Tabelle "Gratis" gegen "Premium".
        case comparison
        /// Farbiger Kopf, Vorteile als Kacheln, Abos nebeneinander.
        case spotlight
        /// Ruhig wie eine Apple-Seite: kein Farbverlauf, kurze Liste, Tag der ersten Abbuchung und der Satz,
        /// was ohne Abo gratis bleibt, gut sichtbar über den Abos.
        case calm
    }

    /// Aufbau der Zustimmungs-Seite vor dem ersten Foto und der Hinweis-Seite bei unbrauchbaren Fotos.
    public enum Consent: Sendable {
        /// Punkte als schlichte Liste.
        case rows
        /// Jeder Punkt in einer eigenen Karte.
        case cards
        /// Alle Punkte in einer gemeinsamen Karte mit Trennlinien.
        case panel
        /// Ohne Schild-Kachel, Karten und getönte Kreise: freie Symbole, dazwischen feine Linien.
        case hairline
    }

    /// Aufbau des Abo-Blocks im Profil.
    public enum Profile: Sendable {
        /// Schlichte Zeilen wie in den iOS-Einstellungen.
        case list
        /// Karte mit großer Zahl der freien Auswertungen und Fortschrittsbalken.
        case card
        /// Farbiges Band zum Antippen; der Abo-Block steht unter den Einstellungen der App.
        case banner
    }

    /// Wo der Datenschutz-Satz an der Kamera steht.
    public enum PrivacyLine: Sendable {
        /// Klein unter dem Auslöser.
        case belowShutter
        /// Als Zeile oben unter dem Titel.
        case belowTitle
    }

    /// Der Moment, in dem das Foto ausgewertet wird.
    public enum Discovery: Sendable {
        /// Scan-Strahl über dem Foto.
        case beam
        /// Rundes Foto mit kreisendem Ring.
        case rings
        /// Kleine Fotokarte, darunter eine Liste, die Punkt für Punkt abgehakt wird.
        case checklist
        /// Ruhig: das Foto, ein Satz und ein schmaler Fortschrittsbalken, keine Ringe, kein Leuchten.
        case calm
    }

    /// Hilfsrahmen im Kamerabild.
    public enum CaptureFrame: Sendable {
        case corners
        case rounded
        /// Hochkant (3:4), z. B. für Kleidung, Karten, Briefe.
        case portrait
        case none
    }

    /// Darstellung des Fahrplans.
    public enum Roadmap: Sendable {
        /// Senkrechte Linie mit Punkten (wie Paketverfolgung).
        case timeline
        /// Nummerierte Karten untereinander.
        case cards
        /// Punkte-Leiste oben, darunter groß der aktuelle Schritt.
        case stepper
    }

    public var shell: Shell
    public var onboardingProgress: OnboardingProgress
    public var onboardingOptions: OnboardingOptions
    /// Überschriften im Fragebogen mittig statt linksbündig.
    public var onboardingCentered: Bool
    /// Kopfleiste des Fragebogens bündig mit der Überschrift: gleicher Seitenrand, auf der ersten Seite keine Lücke für den
    /// dort unsichtbaren Zurück-Knopf. Aus = bisheriger Aufbau.
    public var onboardingAligned: Bool
    public var entry: Entry
    public var paywall: Paywall
    public var discovery: Discovery
    public var captureFrame: CaptureFrame
    public var roadmap: Roadmap
    /// `nil` = richtet sich nach dem Aufbau der Bezahlseite.
    public var consent: Consent?
    public var privacyLine: PrivacyLine
    /// `nil` = richtet sich nach dem Hintergrund der App (`Theme.backdrop`).
    public var profile: Profile?

    public init(
        shell: Shell = .dock,
        onboardingProgress: OnboardingProgress = .bar,
        onboardingOptions: OnboardingOptions = .rows,
        onboardingCentered: Bool = false,
        onboardingAligned: Bool = false,
        entry: Entry = .planThenPaywall,
        paywall: Paywall = .timeline,
        discovery: Discovery = .beam,
        captureFrame: CaptureFrame = .corners,
        roadmap: Roadmap = .timeline,
        consent: Consent? = nil,
        privacyLine: PrivacyLine = .belowShutter,
        profile: Profile? = nil
    ) {
        self.profile = profile
        self.consent = consent
        self.privacyLine = privacyLine
        self.shell = shell
        self.onboardingProgress = onboardingProgress
        self.onboardingOptions = onboardingOptions
        self.onboardingCentered = onboardingCentered
        self.onboardingAligned = onboardingAligned
        self.entry = entry
        self.paywall = paywall
        self.discovery = discovery
        self.captureFrame = captureFrame
        self.roadmap = roadmap
    }

    /// Ob die Kopfleiste des Fragebogens auf dieser Seite Platz für den Zurück-Knopf hält.
    func keepsBackSpace(at index: Int) -> Bool { !onboardingAligned || index > 0 }

    /// Aufbau der Zustimmungs-Seite: ausdrücklich gewählt oder passend zur Bezahlseite.
    public var resolvedConsent: Consent {
        if let consent { return consent }
        switch paywall {
        case .timeline, .calm: return .rows
        case .comparison: return .cards
        case .spotlight: return .panel
        }
    }
}

private struct ThemeKey: EnvironmentKey {
    static let defaultValue = Theme.default
}

private struct OnboardingHeroKey: EnvironmentKey {
    nonisolated(unsafe) static let defaultValue: AnyView? = nil
}

private struct ConsentHeroKey: EnvironmentKey {
    nonisolated(unsafe) static let defaultValue: AnyView? = nil
}

private struct PaywallHeroKey: EnvironmentKey {
    nonisolated(unsafe) static let defaultValue: AnyView? = nil
}

/// Eigene Bezahlseite der App: bekommt, was beim Schließen zu tun ist. Ohne Wert gilt `PaywallView`.
public typealias PaywallPageBuilder = (_ onClose: @escaping () -> Void) -> AnyView

private struct PaywallPageKey: EnvironmentKey {
    nonisolated(unsafe) static let defaultValue: PaywallPageBuilder? = nil
}

public extension EnvironmentValues {
    /// Ganze Bezahlseite der App statt der des Kerns (überall, wo der Kern sie öffnet). `nil` (Standard) = `PaywallView`.
    var paywallPage: PaywallPageBuilder? {
        get { self[PaywallPageKey.self] }
        set { self[PaywallPageKey.self] = newValue }
    }

    /// Eigenes Bild der App oben auf der ruhigen Bezahlseite statt des kleinen Symbols.
    var paywallHero: AnyView? {
        get { self[PaywallHeroKey.self] }
        set { self[PaywallHeroKey.self] = newValue }
    }

    /// Eigenes Bild der App auf der Zustimmungsseite, zwischen Überschrift und Aussagen. `nil` (Standard) = keines.
    var consentHero: AnyView? {
        get { self[ConsentHeroKey.self] }
        set { self[ConsentHeroKey.self] = newValue }
    }

    /// Eigenes Bild der App auf der Begrüßungsseite (`.info`) statt des großen Symbols.
    var onboardingHero: AnyView? {
        get { self[OnboardingHeroKey.self] }
        set { self[OnboardingHeroKey.self] = newValue }
    }

    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

public extension Color {
    /// Farbe aus Hex-Wert, z. B. `Color(hex: 0xFF6A3D)`.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    static let screenBackground = Color(uiColor: .systemGroupedBackground)

    /// Farbe für Nebentexte (statt `.secondary`), die auf allen Hintergründen des Kerns mindestens 4,5:1 Kontrast hat,
    /// hell wie dunkel (geprüft in `ReadabilityTests`). `.secondary` liegt auf hellem Grau bei etwa 3,7:1.
    static let readableSecondary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xB0 / 255, green: 0xB0 / 255, blue: 0xB8 / 255, alpha: 1)
            : UIColor(red: 0x55 / 255, green: 0x55 / 255, blue: 0x5C / 255, alpha: 1)
    })
}

/// Hintergrund eines Bildschirms im Stil der App. Einbinden mit `.screenBackground()`.
public struct ScreenBackdrop: View {
    @Environment(\.theme) private var theme

    public init() {}

    public var body: some View {
        if let page = theme.page { page } else { standard }
    }

    @ViewBuilder private var standard: some View {
        switch theme.backdrop {
        case .grouped:
            Color.screenBackground
        case .plain:
            Color(uiColor: .systemBackground)
        case .tinted:
            ZStack(alignment: .top) {
                Color.screenBackground
                LinearGradient(
                    colors: [theme.accent.opacity(0.16), theme.accent.opacity(0)],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: 340)
            }
        }
    }
}

public extension View {
    /// Hintergrund im Stil der App (statt `Color.screenBackground`).
    func screenBackground() -> some View {
        background(ScreenBackdrop().ignoresSafeArea())
    }
}
