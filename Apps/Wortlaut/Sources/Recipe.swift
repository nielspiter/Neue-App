import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Aussehen nach Platz 1 der Entwurfsseite (`entwuerfe/auswahl.html`): Grundstil „Hellzeile“ v10.
enum AppRecipe {
    /// Kein Proxy-Rezept: Wortlaut schickt nichts an einen KI-Dienst.
    static let appID = "wortlaut"

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Farben der Welt „Hellzeile“ (Fassung v10, entwuerfe/abstimmung.md): fast weiß, Haarlinien statt Schatten,
    /// fast schwarze Schrift. „Kopiertinte“ (Purpur) gehört nur dem, was andere gesagt haben: Streifen, Ring, Faden. Rot steht nur für die laufende Aufnahme.
    /// Alles zum Tippen ist Tinte (`ink`), gefüllte Knöpfe tragen Schrift in `paper`.
    /// Im Dunkeln echtes Dunkel. (Namen der Farben aus der ersten Fassung beibehalten, damit sich wenig ändert.)
    enum Palette {
        /// Hintergrund der Seiten.
        static let paper = AppRecipe.dynamic(0xFAFAFB, 0x0B0B0F)
        /// Karten und Listenzeilen.
        static let card = AppRecipe.dynamic(0xFFFFFF, 0x16171C)
        /// Schrift.
        static let ink = AppRecipe.dynamic(0x111827, 0xF3F4F6)
        /// Nebensächliche Schrift (mindestens 4,5 : 1 auf dem Grund).
        static let muted = AppRecipe.dynamic(0x5B6270, 0xA1A6B0)
        /// Feine Linien und Ränder (Haarlinie statt Schatten).
        static let line = AppRecipe.dynamic(0xE6E7EB, 0x2A2D35)
        /// Kopiertinte: was andere sagen, dazu Ring und Faden. Nie ein Knopf.
        static let brick = AppRecipe.dynamic(0x8C1C9A, 0xD37BE0)
        /// Eingeschalteter Schalter: Im Dunkeln muss der weiße Knopf darauf zu sehen bleiben.
        static let toggle = AppRecipe.dynamic(0x111827, 0x7A808C)
        /// Fast schwarz: Nebenknöpfe, immer mit heller Schrift (`onFir`).
        static let fir = AppRecipe.dynamic(0x111827, 0x2A2D35)
        /// Schrift auf `fir`.
        static let onFir = AppRecipe.dynamic(0xFFFFFF, 0xF3F4F6)
        /// Helle Tönung der Kopiertinte: gespieltes Wort, Fundstelle.
        static let marker = AppRecipe.dynamic(0xF6E3F8, 0x3A1A41)
        /// „Ich“ im Streifen und Stimmen ohne Namen (grau).
        static let voice2 = AppRecipe.dynamic(0x111827, 0xF3F4F6)
        static let voice3 = AppRecipe.dynamic(0xB4B9C3, 0x5B6270)
        /// Dritte und weitere Personen: eigener zweiter Ton der Kopiertinte, auch am Absatz (mindestens 3 : 1 auf dem Grund).
        static let voiceThird = AppRecipe.dynamic(0xC76BD4, 0x9B4FA8)
        /// Feld für Eingaben und ruhige Knöpfe auf dem Seitengrund.
        static let field = AppRecipe.dynamic(0xF0F1F4, 0x1D1F26)
        /// Ältere Zeilen der Live-Abschrift.
        static let faded = AppRecipe.dynamic(0x6A7280, 0x8A909C)
        /// Löschen: Rot, nie Kopiertinte.
        static let danger = AppRecipe.dynamic(0xD92D20, 0xFF6B5E)
        /// Nimmt gerade auf: der Punkt am Wort und der Schreibpunkt, sonst nichts.
        static let recording = AppRecipe.dynamic(0xD92D20, 0xFF6B5E)
    }

    /// Eigene Schrift Gantari (OFL, Resources/Fonts, `UIAppFonts` in project.yml). Wächst mit der Textgröße mit.
    enum Typo {
        static func gantari(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
            Font.custom(name(weight), size: size, relativeTo: style)
        }

        static func name(_ weight: Font.Weight) -> String {
            switch weight {
            case .light, .thin, .ultraLight: return "Gantari-Light"
            case .medium: return "Gantari-Medium"
            case .semibold, .bold, .heavy, .black: return "Gantari-SemiBold"
            default: return "Gantari-Regular"
            }
        }
    }

    /// Ecken aller Karten und Knöpfe.
    static let radius: CGFloat = 18
    /// Seitenrand aller Seiten.
    static let margin: CGFloat = 20

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.ink,
            // Dieselbe Farbe: Verläufe des Kerns werden so zu einer ruhigen Fläche.
            accentSecondary: Palette.ink,
            onAccent: Palette.paper,
            fontDesign: .default,
            cornerRadius: 18,
            scanSymbol: "mic.fill",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .floating,
                onboardingProgress: .counter,
                onboardingOptions: .tiles,
                entry: .straightToScan,
                // Die Bezahlseite ist `PlusView` (eigene Sprache und Schrift); dieser Wert gilt nur, falls der Kern seine zeigt.
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .stepper,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        // Knöpfe und Überschriften des Kerns in derselben Schrift und auf demselben Grund wie die eigenen Seiten.
        theme.typeface = Theme.Typeface(regular: "Gantari-Regular", strong: "Gantari-SemiBold")
        theme.page = Palette.paper
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Fonotinta",
        theme: theme,
        freeScans: Allowance.freePerWeek,
        subscriptions: SubscriptionConfig(
            yearlyID: "wortlaut.premium.yearly",
            monthlyID: "wortlaut.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wortlaut/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wortlaut/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Der Kern verlangt einen Inhalt für seine eigene Bezahlseite. Gezeigt wird immer `PlusView`.
    static let paywall = PaywallContent(headline: "Fonotinta Plus", benefits: [])

    /// Ordner, die nach dem Einstieg passend zur Antwort angelegt werden.
    static func starterFolders(for use: String?) -> [String] {
        switch use {
        case "health": return [T("folder.health"), T("folder.work")]
        case "school": return [T("folder.school"), T("folder.study")]
        case "work": return [T("folder.work"), T("folder.health")]
        default: return [T("folder.health"), T("folder.work")]
        }
    }
}

/// Hauptknopf der App: Kapsel, 56 hoch, Gantari 19. Gefüllt in Tinte oder nur als Umriss.
struct PillButtonStyle: ButtonStyle {
    var isOutline = false
    @Environment(\.isEnabled) private var isEnabled
    private typealias P = AppRecipe.Palette

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppRecipe.Typo.gantari(19, .semibold, relativeTo: .headline))
            .multilineTextAlignment(.center)
            .foregroundStyle(isOutline ? P.ink : P.paper)
            .padding(.horizontal, 20).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isOutline ? P.card : P.ink, in: Capsule())
            .overlay { if isOutline { Capsule().stroke(P.line, lineWidth: 1.5) } }
            .contentShape(Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
    }
}

/// Runder Kopfknopf (Zurück, Schließen, Mehr): auf allen eigenen Seiten gleich groß und immer ein Kreis.
struct HeadIcon: View {
    let symbol: String
    private typealias P = AppRecipe.Palette

    var body: some View {
        Image(systemName: symbol).font(.body.weight(.semibold)).foregroundStyle(P.ink)
            .iconSize()
            .frame(width: 44, height: 44)
            .background(P.card, in: Circle())
            .overlay { Circle().stroke(P.line, lineWidth: 1) }
            .contentShape(Circle())
    }
}

/// Bausteine der Welt „Hellzeile“ (Namen aus der ersten Fassung beibehalten): Gantari für Überschriften,
/// Systemschrift für Fließtext, Karten weiß mit Haarlinie und Ecken 18.
extension View {
    /// Große Seitenüberschrift.
    func paperTitle() -> some View {
        font(AppRecipe.Typo.gantari(34, .semibold, relativeTo: .largeTitle)).foregroundStyle(AppRecipe.Palette.ink)
            .bigTitle()
    }

    /// Große Überschriften wachsen mit, aber nur so weit, dass lange Wörter („Zusammenfassung“) nicht zerbrechen.
    func bigTitle() -> some View {
        fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityAddTraits(.isHeader)
    }

    /// Deckt beim Blättern den Bereich unter Uhr und Statusleiste ab, sonst scheint der Inhalt dort durch.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(AppRecipe.Palette.paper, ignoresSafeAreaEdges: .top) }
    }

    func paperHeading() -> some View {
        font(AppRecipe.Typo.gantari(20, .semibold, relativeTo: .title3)).foregroundStyle(AppRecipe.Palette.ink)
            .keepsWordsWhole()
    }

    /// Kleinere Überschriften wachsen nur so weit, dass lange Wörter („Eisentabletten“) in eine Zeile passen.
    func keepsWordsWhole() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility2) }

    /// Obergrenze ganzer Seiten: Fließtext wächst bis zum Doppelten, die Überschriften bleiben dabei größer als er.
    /// (Der Text der Abschrift wächst noch eine Stufe weiter.)
    func pageText() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility2) }

    /// Nebenangaben wachsen langsamer als der Text, zu dem sie gehören.
    func quietText() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility1) }

    /// Zeichen in einem festen Feld wachsen nur bis zu dessen Rand, sonst lägen sie auf dem Text daneben.
    func iconSize() -> some View { dynamicTypeSize(...DynamicTypeSize.xxLarge) }

    /// Karte: helle Fläche, feiner Rand.
    func paperCard(padding: CGFloat = 14) -> some View {
        self.padding(padding)
            .background(AppRecipe.Palette.card, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous).stroke(AppRecipe.Palette.line, lineWidth: 1))
    }
}
