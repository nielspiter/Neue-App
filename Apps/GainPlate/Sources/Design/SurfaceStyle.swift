import SwiftUI
import PhotoCore

// Zentrale Gestaltungswerte der neuen Oberfläche (Paket P2). Stufe 1 = nahe Fassung, Stufe 2 = Stufe 1 mit kleinen
// Verbesserungen und allen Stufe-2-Funktionen (GP-0121).
// Alle Bausteine unten lesen nur aus `SurfaceStyle.current`; Stufe 2 stellt daher überwiegend Werte um.
// Noch in keiner Ansicht verdrahtet (das ist Paket P4).

/// Eine Farbe als Hex-Paar (hell, dunkel). Rein rechnend, damit sie vergleichbar und testbar bleibt.
struct SurfaceColor: Equatable {
    let light: UInt32
    let dark: UInt32

    init(light: UInt32, dark: UInt32) {
        self.light = light
        self.dark = dark
    }

    /// Passt sich hell und dunkel an (nutzt den vorhandenen Helfer).
    var color: Color { GPColor.dynamic(light: light, dark: dark) }
}

/// Form der Haupt- und Nebenknöpfe.
enum ButtonShape: String, CaseIterable, Equatable {
    case capsule, rounded, square
}

/// Anordnung der drei Nährwert-Kacheln.
enum TileArrangement: String, CaseIterable, Equatable {
    case horizontal, vertical, grid
}

/// Die drei Nährwerte, deren Reihenfolge einstellbar ist.
enum SurfaceMacro: String, CaseIterable, Equatable {
    case protein, carbs, fat
}

/// Kartenstil: Schatten und/oder Rand.
struct CardStyle: Equatable {
    var shadow: Bool
    var border: Bool
}

/// Abstandsleiste, aufsteigend.
struct SurfaceSpacing: Equatable {
    var xs: CGFloat
    var s: CGFloat
    var m: CGFloat
    var l: CGFloat
    var xl: CGFloat

    var scale: [CGFloat] { [xs, s, m, l, xl] }
}

struct SurfaceStyle: Equatable {
    // Farben
    var background: SurfaceColor
    var card: SurfaceColor
    var cardBorder: SurfaceColor
    var primaryButtonFill: SurfaceColor
    var primaryButtonText: SurfaceColor
    var secondaryButtonFill: SurfaceColor
    var secondaryButtonText: SurfaceColor
    var primaryText: SurfaceColor
    var secondaryText: SurfaceColor
    /// Nebentext auf der Grau-Fläche der Kapseln (`cardBorder`): dunkler/heller als `secondaryText`, mindestens 4,5:1.
    var secondaryTextOnTint: SurfaceColor
    var kcalAccent: SurfaceColor
    var proteinAccent: SurfaceColor
    var carbsAccent: SurfaceColor
    var fatAccent: SurfaceColor

    // Formen
    var cardRadius: CGFloat
    var buttonRadius: CGFloat
    var buttonShape: ButtonShape
    var cardStyle: CardStyle
    var buttonHeight: CGFloat

    // Abstände und Anordnung
    var spacing: SurfaceSpacing
    var tileArrangement: TileArrangement
    var macroOrder: [SurfaceMacro]

    /// Schriftart der Zahlen (D195, Nr. 23): Stufe 1 Standard, Stufe 2 gerundet.
    var numberDesign: Font.Design = .default

    /// D204: Deckkraft der Restspur des Fett-Rings (Anteil der Ringfarbe über der Karte). Stufe 1 wie bisher 0,2;
    /// Eiweiß und Kohlenhydrate behalten 0,2.
    var fatRingTrackOpacity: Double = 0.2

    /// D295: Warnfarbe für Schrift (Löschen-Zeile). Stufe 1 bleibt beim System-Rot (`Color.red`, hier nur als Vergleichswert);
    /// Stufe 2 nimmt hell ein etwas dunkleres Rot (gleicher Farbton), damit die Schrift auf Karte und Grund 4,5:1 erreicht
    /// (System-Rot hell: 3,5:1).
    var destructiveText: SurfaceColor = SurfaceColor(light: 0xFF3B30, dark: 0xFF453A)

    /// GP-0291: Farbe „im Ziel“ der Kalorien-Bilanz (Schrift und Leiste). Kontrast auf der Karte hell 5,4:1, dunkel 8,9:1.
    /// „Noch offen“ nimmt `kcalAccent`, „über dem Soll“ `destructiveText`; jede Lage steht zusätzlich als Wort da.
    var balanceGood: SurfaceColor = SurfaceColor(light: 0x1E7A3A, dark: 0x5DD27A)

    /// GP-0300: acht Stufen der Zielerreichung für „Kalorien im Monat“ (Niels, Teil 3), Reihenfolge wie
    /// `Z2TargetRange.Level`: dunkelgrün, grün, hellgrün, neutral, gelb, orange, dunkelorange, rot. Nur Flächen; die Lage steht
    /// zusätzlich als Zeichen im Feld (Farbe allein reicht nicht). Hell mit dunkler, dunkel mit heller Schrift (`primaryText`),
    /// Kontrast in jeder Stufe mindestens 5,2:1.
    /// Farbfolge ist eine Entscheidung des Inhabers (9.12.); ein Wechsel zu Grautönen wäre seine Wahl (Vorschlag GP-0347).
    var levelColors: [SurfaceColor] = [
        SurfaceColor(light: 0x5DB874, dark: 0x1F5C35),
        SurfaceColor(light: 0x8ACB93, dark: 0x2B7A45),
        SurfaceColor(light: 0xB9E2BC, dark: 0x3D6E47),
        SurfaceColor(light: 0xE2E5DF, dark: 0x3A3F3B),
        SurfaceColor(light: 0xF3D45A, dark: 0x7A6418),
        SurfaceColor(light: 0xF2B060, dark: 0x8A4E16),
        SurfaceColor(light: 0xEE9050, dark: 0x9A3E14),
        SurfaceColor(light: 0xE86A5C, dark: 0xA8302A),
    ]

    /// GP-0356: Akzent für Auswahl (Menüleiste, Schalter, Zeichen). `nil` = wie bisher die Textfarbe.
    var tint: SurfaceColor? = nil

    /// GP-0374: Rand jeder Hauptseite und ihrer festen Fußleiste, links und rechts.
    var pageMargin: CGFloat = 20
    /// GP-0374: Luft zwischen zwei Blöcken derselben Seite (Zahl und Teller, Monate im Jahr), zwischen `spacing.m` und `spacing.l`.
    var sectionSpacing: CGFloat = 20
    /// GP-0374: Luft über und unter dem Knopf einer festen Fußleiste.
    var footerPadding: CGFloat = 12

    /// Wirksame Akzentfarbe (Auswahl in der Menüleiste, Zeichen in der Kopfzeile).
    var accentTint: SurfaceColor { tint ?? primaryText }

    func ringTrackOpacity(for macro: SurfaceMacro) -> Double { macro == .fat ? fatRingTrackOpacity : 0.2 }

    /// Restspur als feste Farbe (Ringfarbe über Karte gemischt), damit sie rechnend prüfbar ist.
    func ringTrack(for macro: SurfaceMacro) -> SurfaceColor {
        let accent = accent(for: macro)
        return SurfaceColor(light: SurfaceStyle.mix(accent.light, over: card.light, opacity: ringTrackOpacity(for: macro)),
                            dark: SurfaceStyle.mix(accent.dark, over: card.dark, opacity: ringTrackOpacity(for: macro)))
    }

    static func mix(_ top: UInt32, over base: UInt32, opacity: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let t = Double((top >> shift) & 0xFF), b = Double((base >> shift) & 0xFF)
            return UInt32((t * opacity + b * (1 - opacity)).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }

    /// Farbe eines Nährwerts.
    func accent(for macro: SurfaceMacro) -> SurfaceColor {
        switch macro {
        case .protein: return proteinAccent
        case .carbs: return carbsAccent
        case .fat: return fatAccent
        }
    }

    // MARK: Fassungen

    /// Stufe 1, nahe Fassung: helle Fläche, weiße runde Karten, dunkle Kapsel-Knöpfe, Ring plus drei Kacheln nebeneinander.
    static let stage1 = SurfaceStyle(
        background: SurfaceColor(light: 0xF4F4F6, dark: 0x000000),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E),
        cardBorder: SurfaceColor(light: 0xE5E5EA, dark: 0x38383A),
        primaryButtonFill: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x111111),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x2C2C2E),
        secondaryButtonText: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        primaryText: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        secondaryText: SurfaceColor(light: 0x6B6B70, dark: 0xA1A1A6),
        secondaryTextOnTint: SurfaceColor(light: 0x5C5C61, dark: 0xB0B0B5),
        kcalAccent: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        proteinAccent: SurfaceColor(light: 0xD9534F, dark: 0xFF7A75),
        carbsAccent: SurfaceColor(light: 0xE0A030, dark: 0xF2B94E),
        fatAccent: SurfaceColor(light: 0x4F7FD9, dark: 0x7FA3F0),
        cardRadius: 20,
        buttonRadius: 28,
        buttonShape: .capsule,
        cardStyle: CardStyle(shadow: true, border: false),
        buttonHeight: 56,
        spacing: SurfaceSpacing(xs: 4, s: 8, m: 16, l: 24, xl: 32),
        tileArrangement: .horizontal,
        macroOrder: [.protein, .carbs, .fat]
    )

    /// Stufe 2 (GP-0121, Entscheidung Niels 6.12.2026, gilt vor D191/D204/D274): Aussehen wieder wie
    /// Stufe 1 (helle Fläche, weiße runde Karten mit Schatten, schwarzer Kapsel-Knopf, Nährwert-Farben wie Stufe 1).
    /// Die Funktionen hinter Stufe 2 bleiben; aus Stufe 2 bleiben nur kleine Verbesserungen:
    /// - gerundete Zahlen (`numberDesign .rounded`), dadurch bleibt `stage2 != stage1` (Schalter-Vergleiche greifen weiter);
    /// - Nebentext-Grau hell etwas dunkler (0x65656A statt 0x6B6B70), damit es auch auf dem Kapselgrau 4,5:1 erreicht;
    /// - Kohlenhydrat-Farbe hell etwas dunkler (gleicher Farbton), damit Ring und Punkte auf Karte und Grund 3:1 erreichen.
    /// Die Fett-Restspur bleibt wie Stufe 1 (0,2): Ring gegen Spur liegt damit hell und dunkel über 3:1.
    /// Kontraste: `SurfaceContrastTests`, `Z2Gp0079ContrastTests`.
    static let stage2 = SurfaceStyle(
        background: stage1.background,
        card: stage1.card,
        cardBorder: stage1.cardBorder,
        primaryButtonFill: stage1.primaryButtonFill,
        primaryButtonText: stage1.primaryButtonText,
        secondaryButtonFill: stage1.secondaryButtonFill,
        secondaryButtonText: stage1.secondaryButtonText,
        primaryText: stage1.primaryText,
        secondaryText: SurfaceColor(light: 0x65656A, dark: stage1.secondaryText.dark),
        secondaryTextOnTint: stage1.secondaryTextOnTint,
        kcalAccent: stage1.kcalAccent,
        proteinAccent: stage1.proteinAccent,
        carbsAccent: SurfaceColor(light: 0xBA801C, dark: stage1.carbsAccent.dark),
        fatAccent: stage1.fatAccent,
        cardRadius: stage1.cardRadius,
        buttonRadius: stage1.buttonRadius,
        buttonShape: stage1.buttonShape,
        cardStyle: stage1.cardStyle,
        buttonHeight: stage1.buttonHeight,
        spacing: stage1.spacing,
        tileArrangement: stage1.tileArrangement,
        macroOrder: stage1.macroOrder,
        numberDesign: .rounded,
        fatRingTrackOpacity: stage1.fatRingTrackOpacity,
        destructiveText: SurfaceColor(light: 0xD13027, dark: stage1.destructiveText.dark)
    )

    /// GP-0318 „Tiefgrün und Salbei“ (Satz A, GP-0297 vom Nebenzweig übernommen): getönter Grund, Rand statt Schatten,
    /// tiefgrüner Hauptknopf, eigene Ecken und Abstände. Nur über `Z2Look` (Vorschau), ab Werk nicht aktiv.
    static let stage2Deep = SurfaceStyle(
        background: SurfaceColor(light: 0xF2F5F0, dark: 0x0B0D0C),
        card: stage1.card,
        cardBorder: stage1.cardBorder,
        primaryButtonFill: SurfaceColor(light: 0x1E5E3B, dark: 0x5DD27A),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x0B1A10),
        secondaryButtonFill: stage1.secondaryButtonFill,
        secondaryButtonText: stage1.secondaryButtonText,
        primaryText: stage1.primaryText,
        secondaryText: stage2.secondaryText,
        secondaryTextOnTint: stage1.secondaryTextOnTint,
        kcalAccent: stage1.kcalAccent,
        proteinAccent: stage1.proteinAccent,
        carbsAccent: stage2.carbsAccent,
        fatAccent: stage1.fatAccent,
        cardRadius: 14,
        buttonRadius: 14,
        buttonShape: .rounded,
        cardStyle: CardStyle(shadow: false, border: true),
        buttonHeight: 52,
        spacing: SurfaceSpacing(xs: 4, s: 10, m: 18, l: 26, xl: 36),
        tileArrangement: stage1.tileArrangement,
        macroOrder: stage1.macroOrder,
        numberDesign: .rounded,
        fatRingTrackOpacity: stage1.fatRingTrackOpacity,
        destructiveText: stage2.destructiveText,
        sectionSpacing: 22,
        footerPadding: 14
    )

    /// GP-0318 „Hafer und Tanne“ (Satz B; Werte und Kontraste docs/auftraege/gainplate-soll-video-2026-12-09.md auf
    /// cznay1): warmer Hafer-Grund, weiße Karten mit Linie, tannengrüner Akzent; dunkel tiefes Tannengrün. Ergänzt und
    /// nachgerechnet: Nebentext hell 0x4F5C54 statt 0x55635B (auf der Linienfarbe 4,99:1 statt 4,49:1; auf dem Grund 6,17:1), Stufe 2 dunkel
    /// 0x276E40 (5,29:1 statt 4,52:1). Nur über `Z2Look` (Vorschau), ab Werk nicht aktiv. Kontraste: `Z2Gp0318LookTests`.
    static let stage2Oat = SurfaceStyle(
        background: SurfaceColor(light: 0xF4F0E6, dark: 0x101A15),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x19261F),
        cardBorder: SurfaceColor(light: 0xE0D9C8, dark: 0x2C3A32),
        primaryButtonFill: SurfaceColor(light: 0x1F6B4A, dark: 0x6FCB9F),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x0E1A14),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x19261F),
        secondaryButtonText: SurfaceColor(light: 0x17261E, dark: 0xF1EDE2),
        primaryText: SurfaceColor(light: 0x17261E, dark: 0xF1EDE2),
        secondaryText: SurfaceColor(light: 0x4F5C54, dark: 0xA9B5AD),
        secondaryTextOnTint: SurfaceColor(light: 0x4F5C54, dark: 0xA9B5AD),
        kcalAccent: SurfaceColor(light: 0x17261E, dark: 0xF1EDE2),
        proteinAccent: stage1.proteinAccent,
        carbsAccent: stage2.carbsAccent,
        fatAccent: stage1.fatAccent,
        cardRadius: 16,
        buttonRadius: 16,
        buttonShape: .rounded,
        cardStyle: CardStyle(shadow: false, border: true),
        buttonHeight: 52,
        spacing: stage1.spacing,
        tileArrangement: stage1.tileArrangement,
        macroOrder: stage1.macroOrder,
        numberDesign: .rounded,
        fatRingTrackOpacity: stage1.fatRingTrackOpacity,
        destructiveText: stage2.destructiveText,
        balanceGood: SurfaceColor(light: 0x1E7A3A, dark: 0x63C785),
        levelColors: [
            SurfaceColor(light: 0x5DB874, dark: 0x1F5C35),
            SurfaceColor(light: 0x8ACB93, dark: 0x276E40),
            SurfaceColor(light: 0xB9E2BC, dark: 0x3D6E47),
            SurfaceColor(light: 0xE2E5DF, dark: 0x3A3F3B),
            SurfaceColor(light: 0xF3D45A, dark: 0x7A6418),
            SurfaceColor(light: 0xF2B060, dark: 0x8A4E16),
            SurfaceColor(light: 0xEE9050, dark: 0x9A3E14),
            SurfaceColor(light: 0xE86A5C, dark: 0xA8302A),
        ]
    )

    /// GP-0356 „Kreide und Kobalt“ (Auswahl des Inhabers 13.12., Punkt 8), GP-0374 nach dem Entwurf „Dein Tag auf einem Teller“:
    /// helles kühles Grau, weiße Flächen ohne Rand und Schatten, ein Blau zum Antippen. Die drei Nährwerte sind Stufen
    /// desselben Blaus; der Zielbereich ist grün (`balanceGood` für Schrift, `Z2PlateTone.range` für Bogen und Fläche).
    /// Kontraste: `Z2Gp0356AuswahlTests`, `Z2Gp0374EntwurfTests`.
    static let stage2Chalk = SurfaceStyle(
        background: SurfaceColor(light: 0xF5F7FA, dark: 0x0C101B),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x171D2C),
        cardBorder: SurfaceColor(light: 0xE6EAF1, dark: 0x262E41),
        primaryButtonFill: SurfaceColor(light: 0x2447D6, dark: 0x8AA2FF),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x0B1020),
        // GP-0375: Nebenknopf überall zartblau mit blauer Schrift.
        secondaryButtonFill: SurfaceColor(light: 0xE9EEFD, dark: 0x222C4D),
        secondaryButtonText: SurfaceColor(light: 0x2447D6, dark: 0x8AA2FF),
        primaryText: SurfaceColor(light: 0x111A33, dark: 0xEEF1F8),
        secondaryText: SurfaceColor(light: 0x56607A, dark: 0xA3ADC4),
        secondaryTextOnTint: SurfaceColor(light: 0x56607A, dark: 0xA3ADC4),
        kcalAccent: SurfaceColor(light: 0x2447D6, dark: 0x8AA2FF),
        proteinAccent: SurfaceColor(light: 0x2447D6, dark: 0x8AA2FF),
        carbsAccent: SurfaceColor(light: 0x6A84E6, dark: 0xB4C3FF),
        fatAccent: SurfaceColor(light: 0x14287F, dark: 0x6B86F2),
        cardRadius: 22,
        buttonRadius: 28,
        buttonShape: .capsule,
        cardStyle: CardStyle(shadow: false, border: false),
        buttonHeight: 56,
        spacing: stage1.spacing,
        tileArrangement: stage1.tileArrangement,
        macroOrder: stage1.macroOrder,
        numberDesign: .default,
        fatRingTrackOpacity: stage1.fatRingTrackOpacity,
        destructiveText: stage2.destructiveText,
        balanceGood: SurfaceColor(light: 0x1B7440, dark: 0x6FD89A),
        // GP-0371 (D7): Reihenfolge des Inhabers (grün über gelb und orange bis rötlich) in ruhigen Pastelltönen, damit ein
        // Tag mit wenig Essen nicht wie ein Alarm aussieht.
        levelColors: [
            SurfaceColor(light: 0x97D0A6, dark: 0x24563A),
            SurfaceColor(light: 0xB5DDBF, dark: 0x2B6341),
            SurfaceColor(light: 0xD5EBD9, dark: 0x355845),
            SurfaceColor(light: 0xE9ECF2, dark: 0x2C3650),
            SurfaceColor(light: 0xF7EBC6, dark: 0x504A30),
            SurfaceColor(light: 0xF6E0C2, dark: 0x54432E),
            SurfaceColor(light: 0xF4D5BE, dark: 0x573D30),
            SurfaceColor(light: 0xF0CABB, dark: 0x593832),
        ],
        tint: SurfaceColor(light: 0x2447D6, dark: 0x8AA2FF)
    )

    /// Schalter für Stufe 2 „eigenes Aussehen“ (Inhaber 6.12.2026: freigegeben, „mindestens die gleichen Funktionen,
    /// besser, auf keinen Fall schlechter“). Ab Werk AUS, bis Vorher-Nachher-Bilder belegen, dass Stufe 2 nicht schlechter
    /// ist; Startargument `-surfaceStage2 YES` für Bilder. Stufe 1 bleibt als Fassung erhalten (FASSUNGEN.md, Fassung 3).
    static let stage2DefaultsKey = "surfaceStage2"
    /// GP-0344: Schlüssel, die „Alle Daten löschen“ zurücksetzt (Werkszustand; ohne Wert gilt `stage2Default`).
    /// Hier, damit keine andere Datei den Schlüssel roh nennt (D237).
    static var deleteAllKeys: [String] { [stage2DefaultsKey] }

    /// D202 (6.12.2026): Blindvergleich D193 ergab Stufe 2 in 12 von 14 Bildpaaren besser, 2 gleich, keins schlechter.
    /// Darum in der TestFlight-Fassung ab Werk an (wie die neue Oberfläche); App Store, Tests und Bilder: aus.
    static var stage2Default: Bool { NewSurface.testDefault }

    /// Aktive Fassung: Stufe 2, wenn der Schalter an ist; ohne gespeicherte Wahl gilt der Ab-Werk-Wert.
    static var current: SurfaceStyle { current(defaults: .standard) }

    static func current(defaults: UserDefaults, fallback: Bool = SurfaceStyle.stage2Default) -> SurfaceStyle {
        guard isStage2(defaults: defaults, fallback: fallback) else { return stage1 }
        // GP-0318: Aussehen aus der Vorschau (Test-Fassungen). GP-0356: ohne Wahl „Kreide und Kobalt“ (`Z2Look.factory`).
        switch Z2Look.current(defaults: defaults) {
        case .standard: return stage2
        case .deepGreen: return stage2Deep
        case .oatAndFir: return stage2Oat
        case .chalkCobalt: return stage2Chalk
        }
    }

    /// Ist Stufe 2 aktiv? Ohne gespeicherte Wahl gilt der Ab-Werk-Wert (TestFlight an). Alle Stufe-2-Stellen fragen hier,
    /// nie den Schlüssel roh ab (Befund B, abgleich-z2.md 6.12.2026: sechs Stellen waren ab Werk aus).
    /// GP-0370: in ausgelieferten Fassungen immer an (`NewSurface.released`), ein gespeichertes „aus“ gilt dort nicht mehr.
    static func isStage2(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default,
                         released: Bool = NewSurface.released) -> Bool {
        released || (defaults.object(forKey: stage2DefaultsKey) == nil ? fallback : defaults.bool(forKey: stage2DefaultsKey))
    }
}

// MARK: - Bausteine (lesen nur aus den Werten)

extension SurfaceStyle {
    /// D239: Hauptknöpfe sind nie niedriger als 44 pt (Tippfläche), auch wenn ein Stil weniger vorgibt.
    static let minButtonHeight: CGFloat = 44

    /// Höhe, die Haupt- und Nebenknopf wirklich verwenden: der Wert aus `buttonHeight`, mindestens `minButtonHeight`.
    var effectiveButtonHeight: CGFloat { max(buttonHeight, SurfaceStyle.minButtonHeight) }

    /// Knopfform für Hintergrund und Rand.
    fileprivate var buttonClipShape: AnyShape {
        switch buttonShape {
        case .capsule: return AnyShape(Capsule())
        case .rounded: return AnyShape(RoundedRectangle(cornerRadius: buttonRadius, style: .continuous))
        case .square: return AnyShape(Rectangle())
        }
    }
}

private struct SurfaceCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        let style = SurfaceStyle.current
        let shape = RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous)
        content
            .padding(style.spacing.m)
            .background(style.card.color, in: shape)
            .overlay(
                shape.strokeBorder(style.cardBorder.color, lineWidth: style.cardStyle.border ? 1 : 0)
            )
            .shadow(color: Color.black.opacity(style.cardStyle.shadow ? 0.06 : 0), radius: 8, x: 0, y: 2)
    }
}

/// GP-0374: Farben des Tellers und der Balken („Kreide und Kobalt“), eine Rolle je Farbe. Bernstein heißt nur „über dem
/// Zielbereich“ und steht nur als feine Linie, helles Blau nur „ohne Foto“.
enum Z2PlateTone {
    static let porcelain = SurfaceColor(light: 0xFFFFFF, dark: 0x1F273A)
    static let well = SurfaceColor(light: 0xF3F5F9, dark: 0x171E2E)
    static let track = SurfaceColor(light: 0xE9EDF4, dark: 0x222A3C)
    static let ring = SurfaceColor(light: 0xD5DBE6, dark: 0x414C67)
    static let range = SurfaceColor(light: 0x22A05A, dark: 0x4CC47F)
    static let over = SurfaceColor(light: 0xE8A020, dark: 0xF0B24A)
    /// Schrift auf `over` (dunkel auf Bernstein, in beiden Darstellungen).
    static let onOver = SurfaceColor(light: 0x111A33, dark: 0x0C101B)
    static let piece = SurfaceColor(light: 0xCBD6FA, dark: 0x43579F)
    static let pieceSmall = SurfaceColor(light: 0xAFC0F7, dark: 0x5A72C8)
    static let dash = SurfaceColor(light: 0x76819B, dark: 0x8E9AB5)
    /// GP-0375: untere Seite des Porzellans (Licht von oben links) und die Kante eines herausgezogenen Stücks.
    static let porcelainShade = SurfaceColor(light: 0xE9EDF4, dark: 0x182031)
    /// GP-0387: im Dunkeln ein ruhiges Blaugrau, etwas heller als das Porzellan, statt fast weiß.
    static let edge = SurfaceColor(light: 0xFFFFFF, dark: 0x3B4763)
    /// Tellerstapel: Rand jedes Tellers, damit Weiß auf fast Weiß erkennbar bleibt; im Dunkeln eine dunkle Fuge. Im Zielstapel blau.
    static let rim = SurfaceColor(light: 0x8E9AB3, dark: 0x3B4763)
    static let goalRim = SurfaceColor(light: 0x5F78CF, dark: 0x7F95E6)
    /// Fläche des noch offenen Zielbereichs; sein Rand hat die Farbe `range`.
    static let goal = SurfaceColor(light: 0xD3ECDC, dark: 0x1F4A33)
    /// Rand eines Tages unter dem Zielbereich und die feine Kante des laufenden Tages.
    static let open = SurfaceColor(light: 0x8E9AB3, dark: 0x7C88A5)
    /// Zeichen „darunter“ und die Zeichnung auf den Zeichen „darunter“ und „im Zielbereich“.
    static let below = SurfaceColor(light: 0x6B7690, dark: 0x9CA8C2)
    static let onMark = SurfaceColor(light: 0xFFFFFF, dark: 0x0C101B)
    /// Leere Strecke der Nährwert-Balken.
    static let bar = SurfaceColor(light: 0xDDE3EC, dark: 0x2B3550)
    static let accentSoft = SurfaceColor(light: 0xE9EEFD, dark: 0x222C4D)
    /// Schlagschatten (Teller, gewähltes Feld im Umschalter); die Deckkraft steht an der Stelle.
    static let shade = SurfaceColor(light: 0x172246, dark: 0x000000)
}

/// Farben des großen Tellers. Porzellan bleibt auch im Dunkeln hell, darum stehen Schrift und Linien darauf immer dunkel.
enum Z2BoldTone {
    static let ink = SurfaceColor(light: 0x101A36, dark: 0x101A36)
    static let rim: [SurfaceColor] = [SurfaceColor(light: 0xFFFFFF, dark: 0xD8DEEA), SurfaceColor(light: 0xF4F7FC, dark: 0xB9C2D3),
                                      SurfaceColor(light: 0xD9E0EE, dark: 0x8F9AB0)]
    static let edge: [SurfaceColor] = [SurfaceColor(light: 0xD6DEEC, dark: 0x98A3B8), SurfaceColor(light: 0xEEF2F9, dark: 0xBEC7D7),
                                       SurfaceColor(light: 0xFFFFFF, dark: 0xDCE2EC)]
    static let well: [SurfaceColor] = [SurfaceColor(light: 0xFFFFFF, dark: 0xCFD6E3), SurfaceColor(light: 0xEFF3FA, dark: 0xB8C1D2)]
    static let range = SurfaceColor(light: 0x1F9D57, dark: 0x1F9D57)
    static let over = SurfaceColor(light: 0xE59A1C, dark: 0xE59A1C)
    static let piece = SurfaceColor(light: 0xCBD6FA, dark: 0xA9B8EC)
    /// Fuge zwischen zwei Mahlzeiten.
    static let joint = SurfaceColor(light: 0xFFFFFF, dark: 0xE8ECF4)
    static let dash = SurfaceColor(light: 0x596480, dark: 0x3F4A66)
    /// Schlagschatten (Teller, Essen in der Mulde) und die dunklere Kante des Essens; die Deckkraft steht an der Stelle.
    static let shade = SurfaceColor(light: 0x18285A, dark: 0x000000)
    static let foodShade = SurfaceColor(light: 0x141E3C, dark: 0x000000)
    static let foodEdge = SurfaceColor(light: 0x0A0C14, dark: 0x0A0E1A)
    /// Schließen-Knopf und Schild mit der Zahl auf dem Foto der Bezahlseite.
    static let photoButton = SurfaceColor(light: 0xFFFFFF, dark: 0xFFFFFF)
}

extension View {
    /// Karte im Stil der aktuellen Fassung.
    func surfaceCard() -> some View { modifier(SurfaceCardModifier()) }
}

/// Hauptknopf: breit, gefüllt, Schrift in Knopf-Textfarbe.
struct SurfacePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.primaryButtonText.color)
            .frame(maxWidth: .infinity, minHeight: style.effectiveButtonHeight)
            .background(style.primaryButtonFill.color, in: style.buttonClipShape)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Nebenknopf: helle Fläche mit dunkler Schrift, gleiche Form.
struct SurfaceSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.secondaryButtonText.color)
            .frame(maxWidth: .infinity, minHeight: style.effectiveButtonHeight)
            .background(style.secondaryButtonFill.color, in: style.buttonClipShape)
            .overlay(style.buttonClipShape.stroke(style.cardBorder.color, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// D69: Karte, die auf der neuen Oberfläche wie die übrigen neuen Seiten aussieht und sonst die alte Kern-Karte bleibt.
/// So wechseln ältere Seiten (Foto-Ergebnis) das Aussehen, ohne dass sich ihr Ablauf ändert.
struct SurfaceOrCard<Content: View>: View {
    private let padding: CGFloat?
    private let content: Content

    init(padding: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        if NewSurface.isOn {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
        } else {
            Card(padding: padding) { content }
        }
    }
}

/// D70: Formular-Seiten der alten Oberfläche bekommen auf der neuen Oberfläche den Seitenhintergrund der neuen Seiten.
private struct SurfaceFormBackground: ViewModifier {
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content
                .scrollContentBackground(.hidden)
                .background(SurfaceStyle.current.background.color)
        } else {
            content
        }
    }
}

extension View {
    /// Seitenhintergrund der neuen Oberfläche für Form und List; ohne neue Oberfläche unverändert.
    func surfaceFormBackground() -> some View { modifier(SurfaceFormBackground()) }

    /// GP-0370: derselbe Seitenhintergrund für ScrollView-Seiten (Ergebnis, Wochenplan, Rezepte); sonst der des Kerns.
    @ViewBuilder func surfaceScreenBackground() -> some View {
        if NewSurface.isOn {
            background(SurfaceStyle.current.background.color.ignoresSafeArea())
        } else {
            screenBackground()
        }
    }

    /// GP-0370: Seiten ohne Titelleiste: Inhalt läuft beim Scrollen nicht unter Uhrzeit und Akkuanzeige.
    func surfaceStatusBarCover() -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(SurfaceStyle.current.background.color, ignoresSafeAreaEdges: .top)
                .accessibilityHidden(true)
        }
    }
}

/// D117: Hauptknopf im Stil der neuen Oberfläche (schwarz wie im Leitbild), sonst der bisherige Kern-Knopf.
extension View {
    @ViewBuilder func surfacePrimaryButton() -> some View {
        if NewSurface.isOn { buttonStyle(SurfacePrimaryButtonStyle()) } else { buttonStyle(.primary) }
    }

    @ViewBuilder func surfaceSecondaryButton() -> some View {
        if NewSurface.isOn { buttonStyle(SurfaceSecondaryButtonStyle()) } else { buttonStyle(.secondary) }
    }
}

/// D123/D124: Grau für Nebentexte; auf der neuen Oberfläche kontrastreicher (über 4,5:1), sonst System-Grau.
extension Color {
    static var surfaceSecondary: Color { NewSurface.isOn ? SurfaceStyle.current.secondaryText.color : .secondary }
}

/// GP-0318: Wahl des Aussehens für den Vergleich am Gerät (Vorschau-Seite). Ab Werk `standard` (bisheriges Stufe-2-Aussehen).
enum Z2Look: String, CaseIterable {
    case standard, deepGreen, oatAndFir, chalkCobalt

    static let key = "gp.look"

    /// GP-0356: Ab-Werk-Aussehen von Stufe 2 (Wahl des Inhabers 13.12.: Platz 4 „Kreide und Kobalt“).
    static let factory: Z2Look = .chalkCobalt

    /// GP-0370: in ausgelieferten Fassungen nur noch dieses eine Aussehen; die übrigen gibt es nur in Entwicklungs-Läufen.
    static func current(defaults: UserDefaults = .standard, released: Bool = NewSurface.released) -> Z2Look {
        if released { return factory }
        // GP-0356 (Auswahl 13.12., Punkt 8): ohne gespeicherte Wahl gilt „Kreide und Kobalt“.
        return Z2Look(rawValue: defaults.string(forKey: key) ?? "") ?? factory
    }

    var titleKey: String {
        switch self {
        case .standard: return "gp356.look.blackWhite"
        case .deepGreen: return "gp318.look.deep"
        case .oatAndFir: return "gp318.look.oat"
        case .chalkCobalt: return "gp356.look.chalk"
        }
    }
}

