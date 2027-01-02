import SwiftUI
import PhotoCore

/// Farbwerte als UIColor (hell/dunkel), damit Tests sie je Modus auflösen können. Lauf 5, Entwurf „Beleg“.
enum PaletteValues {
    /// UIColor aus 0xRRGGBB.
    static func rgb(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }

    /// Eine Farbe, die sich nach hell/dunkel richtet.
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> UIColor {
        let lightColor = rgb(light)
        let darkColor = rgb(dark)
        return UIColor { $0.userInterfaceStyle == .dark ? darkColor : lightColor }
    }

    // Lauf 9, Design „Küchenbeleg“ (zweite Entwurfswahl 27.12., Sieger D): warmes Leinen statt Kühlgrau, Papier
    // #FFFCF6, dunkel Bon #312B25 auf #1E1A17. Farbe heißt weiter nur Stärke: Rot = meiden, Bernstein = Vorsicht,
    // Schiefer = kein Treffer (nie Grün). Alle Textpaare ≥ 4,5:1 (getestet in `testLauf9Design…`).

    /// Treffer-Rot (Linie, Symbol, Urteil „Nicht für …“): hell #B3141F (6,8:1 auf Papier, Verbesserung 3), dunkel #FF8A80.
    static let hitLine = dynamic(0xB3141F, 0xFF8A80)
    /// Fläche unter einem enthaltenen Allergen (Chip und Liste, Verbesserung 3): hell #F7CFCF, dunkel #4A2220.
    /// Lauf 15 (O7): dunkel #6A2A28 statt #4A2220 – die Fläche war auf dem dunklen Bon (#312B25, 1,03:1) unsichtbar,
    /// „enthalten“ sah dunkel wie eine Spur aus. Jetzt 1,31:1 zum Bon, Tinte darauf 9,0:1, Rot-Schrift 6,3:1.
    static let hitFill = dynamic(0xF7CFCF, 0x6A2A28)
    /// Rot als Schrift (Chips, Karte): hell #8E1823 (8,9:1 auf Papier), dunkel #FFB4AC.
    static let redInk = dynamic(0x8E1823, 0xFFB4AC)
    /// „Kein Treffer“: Schiefer #4C5B6B (6,8:1 auf Papier), dunkel #AFBDCB. Nie Grün.
    static let blueGrey = dynamic(0x4C5B6B, 0xAFBDCB)
    /// Schrift: warmes Fast-Schwarz #2B2420, dunkel #F3EBE0.
    static let ink = dynamic(0x2B2420, 0xF3EBE0)
    /// Vorsicht als Schrift: hell #9A6200 (5,0:1 auf Papier, Verbesserung 3), dunkel #F2B84B.
    /// Lauf 26 (AG5, Sicherheit): hell #845A00 – 6,0:1 auf Papier, 5,2:1 auf der rosa Kopf-Tönung, 5,5:1 auf der
    /// Vorsicht-Tönung (vorher #9A6200: 5,0 / 4,3 / 4,6). Der gelbe Spur-Chip las sich mit hellem Rand zu blass.
    static let amberInk = dynamic(0x845A00, 0xF2B84B)
    /// Nicht markierter Rest, Schraffur: hell #685B51, dunkel #BFB1A2.
    static let rest = dynamic(0x685B51, 0xBFB1A2)
    /// Zweite Textfarbe (Begründung, Unterzeilen): hell #685B51 (6,4:1 auf Papier), dunkel #BFB1A2 (6,7:1).
    static let secondaryInk = dynamic(0x685B51, 0xBFB1A2)
    /// Monoschrift-Kopfzeilen (Verbesserung 1): #5E584F (6,9:1 auf Papier), dunkel #B5AC9F.
    static let mono = dynamic(0x5E584F, 0xB5AC9F)
    /// Papier des Belegs: #FFFCF6, dunkel #312B25 (Verbesserung 7).
    static let paper = dynamic(0xFFFCF6, 0x312B25)
    /// Leinen-Grund aller app-eigenen Seiten: #F3ECE2, dunkel #1E1A17.
    static let linen = dynamic(0xF3ECE2, 0x1E1A17)
    /// Gestrichelte Trennlinie im Beleg (1,5 pt): #E3D8C8, dunkel #4A423A.
    static let dots = dynamic(0xE3D8C8, 0x4A423A)
    /// Stempel und Rand des Garantie-Kastens bei „Kein Treffer“ (Verbesserung 4): Schiefer #4A6378, dunkel #9DB3CB.
    static let promise = dynamic(0x4A6378, 0x9DB3CB)
    /// Druckschlitz über dem frisch gedruckten Beleg.
    static let slot = dynamic(0x2B2420, 0x3A332C)
    /// Grund des Suchers auf dem Start: Leinen auf Papier (Lauf 9, vorher kühles #E9EDF1).
    static let viewfinder = dynamic(0xF3ECE2, 0x3A332C)
    /// Unterstrich und Rand einer Spur ohne schwere Allergie: Bernstein #C08410, dunkel #F0B550.
    static let traceLine = dynamic(0xC08410, 0xF0B550)
    /// Akzent der Sucher-Ecken: Petrol #1F5A66 (Verbesserung 2), dunkel Sand #E9CFA6 (kein Hellcyan, Verbesserung 7).
    /// Lauf 26 (AG12): eine Quelle mit dem Hauptknopf (`AppRecipe.petrolUI`) – dunkel gedämpftes Petrol statt Sand.
    static let petrol = AppRecipe.petrolUI
    /// Warme Fläche auf dem Papier (Lücken, Vorschaubilder).
    static let surface = dynamic(0xF3ECE2, 0x3A332C)
    static let line = dynamic(0xE3D8C8, 0x4A423A)
    /// Übernahme (1): oberer Bon-Teil bis zur Trennlinie getönt nach Stärke. Meiden #FCE8E8 (dunkel #3A1E1E),
    /// Vorsicht #FFF1D6 (dunkel #3E2F14), kein Treffer Schiefer #E6ECF2 (dunkel #262D35), nie Grün.
    static let tintAvoid = dynamic(0xFCE8E8, 0x3A1E1E)
    static let tintCaution = dynamic(0xFFF1D6, 0x3E2F14)
    static let tintClear = dynamic(0xE6ECF2, 0x262D35)
    /// Verbesserung 7: dunkel eine 0,5-pt-Haarlinie #FFFFFF1A um den Bon, hell keine.
    static let hairline = UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(white: 1, alpha: 0.1) : UIColor(white: 1, alpha: 0) }
    /// Lauf 7 (D45): Innenschatten oben im Beleg statt des schwarzen Druckschlitzes. Hell 12 % Schwarz, dunkel 55 %,
    /// damit er auch auf dem dunklen Papier (#1C1F24) sichtbar bleibt.
    static let slotShade = UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(white: 0, alpha: 0.55) : UIColor(white: 0, alpha: 0.12) }
}

/// Farben mit Bedeutung (Prüfrunde 26.12., D1): Rot heißt Treffer, Gelb heißt Spuren oder unsicher, Blaugrau heißt
/// "kein Treffer". Nie Grün, nie eine Entwarnung in Farbe. Petrol (Aktionsfarbe) nur für Knöpfe und Verweise.
/// Lauf 2, D6: Bei schwerer Allergie gibt es kein Gelb, Spuren und "möglich" sind dann rot (siehe `MarkTone`).
enum Palette {
    static let red = Color(uiColor: PaletteValues.hitLine)
    static let hitLine = Color(uiColor: PaletteValues.hitLine)
    static let hitFill = Color(uiColor: PaletteValues.hitFill)
    static let yellow = Color(hex: 0xF2B705)
    static let blueGrey = Color(uiColor: PaletteValues.blueGrey)
    static let amberInk = Color(uiColor: PaletteValues.amberInk)
    static let redInk = Color(uiColor: PaletteValues.redInk)
    static let ink = Color(uiColor: PaletteValues.ink)
    /// Helles, deckendes Gelb für "möglich" (ohne schwere Allergie). Deckend, damit es auch dunkel nicht oliv wirkt.
    static let paleYellow = Color(hex: 0xFBE38E)
    static let rest = Color(uiColor: PaletteValues.rest)
    static let secondaryInk = Color(uiColor: PaletteValues.secondaryInk)
    static let mono = Color(uiColor: PaletteValues.mono)
    static let paper = Color(uiColor: PaletteValues.paper)
    static let dots = Color(uiColor: PaletteValues.dots)
    static let promise = Color(uiColor: PaletteValues.promise)
    static let slot = Color(uiColor: PaletteValues.slot)
    static let viewfinder = Color(uiColor: PaletteValues.viewfinder)
    static let traceLine = Color(uiColor: PaletteValues.traceLine)
    /// Petrol der Sucher-Ecken (D31).
    static let petrol = Color(uiColor: PaletteValues.petrol)
    static let surface = Color(uiColor: PaletteValues.surface)
    static let line = Color(uiColor: PaletteValues.line)
    static let slotShade = Color(uiColor: PaletteValues.slotShade)
    /// Lauf 9 (Küchenbeleg): Leinen-Grund, Tönungen des oberen Bon-Teils, Stempel, Haarlinie.
    static let linen = Color(uiColor: PaletteValues.linen)
    static let tintAvoid = Color(uiColor: PaletteValues.tintAvoid)
    static let tintCaution = Color(uiColor: PaletteValues.tintCaution)
    static let tintClear = Color(uiColor: PaletteValues.tintClear)
    static let stamp = Color(uiColor: PaletteValues.promise)
    static let hairline = Color(uiColor: PaletteValues.hairline)
}

/// Lauf 9 (Küchenbeleg): Leinen-Grund für alle app-eigenen Seiten. Der Kern kennt nur Grau, Weiß oder Verlauf
/// (`Theme.Backdrop`), darum bleiben Kern-Seiten (Fragebogen, Bezahlseite, Profil-Teil des Kerns) kühlgrau.
extension View {
    /// Grund einer Seite: neue Gestaltung weiß bzw. fast schwarz, sonst Leinen.
    func pageGround(_ isBold: Bool) -> some View {
        background((isBold ? BoldLook.ground : Palette.linen).ignoresSafeArea())
    }

    func linenBackground() -> some View {
        background(Palette.linen.ignoresSafeArea())
    }
}

/// Schrift des Belegs (Punkt 2): SF Mono nur für Kopf, Abgleich und Fuß (12 pt), alles andere SF Pro.
enum ReceiptFont {
    static let monoSize: CGFloat = 12
    /// Ergebnis-Wörter rechts in den Abgleich-Zeilen (Punkt 3): mindestens 13 pt halbfett.
    static let resultSize: CGFloat = 13
    /// Urteil: Lauf 9 (Küchenbeleg) 36 pt heavy (vorher 40), wächst mit der Schriftgröße wie .largeTitle.
    static let verdictSize: CGFloat = 36
    /// Zeichen vor dem Urteil: Stopp-Achteck rund 38 pt breit (Schrift 32 pt).
    static let verdictSymbolSize: CGFloat = 32
    /// Lauf 12 (L3): „Kein Treffer“ eine Stufe kleiner als „Nicht für dich“ (30 statt 36 pt), Lupe 26 pt.
    static let noHitSize: CGFloat = 30
    static let noHitSymbolSize: CGFloat = 26
    /// Lauf 9 (Verbesserung 1): Laufweite der Mono-Kopfzeilen +0,5.
    static let monoTracking: CGFloat = 0.5
    /// Lauf 9 (Übernahme 2): „4 Treffer“ 15 pt halbfett über den Chips.
    static let summarySize: CGFloat = 15
    /// Lauf 9 (Verbesserung 5): „Gesucht: …“ 13 pt in Mono-Farbe.
    /// Lauf 22 (Y6): 14 pt (vorher 13) und Tinte statt Mono-Farbe – „… und 280 weitere“ stand klein und blass auf der
    /// Schiefer-Tönung. Tinte #2B2420 auf #E6ECF2 12,8:1, Verweis Petrol 6,5:1 (dunkel Sand auf #262D35 9,2:1).
    static let searchedSize: CGFloat = 14
    /// Lauf 22 (Y6): Schrift der Suchwort-Beispiele und des Verweises (getestet: ≥ 4,5:1 auf der Tönung).
    static let searchedColorUI: UIColor = PaletteValues.ink
    static let searchedMoreColorUI: UIColor = AppRecipe.petrolUI
    /// Lauf 7 (D44): Begründung unter einer Abgleich-Zeile und Legende in SF Pro 14 pt (vorher SF Mono 12 pt grau,
    /// rund 3,3:1). Monoschrift nur noch für Kopf und Leitlinien („Kiwi ······ enthalten“).
    static let detailSize: CGFloat = 14
    /// Lauf 7 (D44): Fuß des Belegs (womit abgeglichen wurde) in SF Pro 13 pt.
    static let footSize: CGFloat = 13
    /// Lauf 7 (D44): Schrift der Begründung, Legende und des Fußes: #5E6370 (6,0:1 auf Weiß), dunkel #A3A8B3 (6,9:1).
    static let detailColor: Color = Palette.secondaryInk
}

/// Gemeinsame Linkskante aller app-eigenen Seiten (Lauf 4): Titel und Inhalt beginnen 20 pt vom Rand. Seiten mit
/// eigenem Titel (Prüfen, Schutzplan, Karte) setzen ihn selbst in den Inhalt statt in die Systemleiste, damit er auf
/// derselben Kante steht wie der Text darunter.
enum AppLayout {
    static let edge: CGFloat = 20
}

/// Farbe, Symbol und Worte je Urteil. Bewusst ohne grünes Häkchen: "nichts gefunden" ist kein "sicher".
struct VerdictStyle {
    /// Farbe der Überschrift (Schrift auf Weiß).
    let color: Color
    let symbol: String
    let title: String
    let subtitle: String

    init(_ verdict: Verdict, theme: Theme) {
        switch verdict.level {
        case .contains:
            color = Palette.redInk
            // Lauf 24 (AB1): aus `FindingStatus.symbol` (eine Quelle für „enthalten“).
            symbol = FindingStatus.contains.symbol
            title = T("verdict.contains")
            subtitle = T("verdict.contains.sub")
        case .traces:
            color = verdict.tracesMatter ? Palette.redInk : Palette.amberInk
            symbol = "exclamationmark.triangle.fill"
            title = verdict.tracesMatter ? T("verdict.traces.avoid") : T("verdict.traces")
            subtitle = verdict.tracesMatter ? T("verdict.traces.severe") : T("verdict.traces.sub")
        case .unclear:
            // Bei schwerer Allergie ist ein möglicher Treffer rot, nie bernstein (D6: Farbe darf nie beruhigen).
            color = verdict.tracesMatter && !verdict.hits.isEmpty ? Palette.redInk : Palette.amberInk
            // Lauf 22 (Y1, Sicherheit): dasselbe Zeichen wie „möglich“ überall (gestrichelter Kreis), keine Raute.
            symbol = FindingStatus.possible.symbol
            if verdict.hits.isEmpty && verdict.profileEmpty {
                title = T("verdict.noProfile")
            } else {
                title = verdict.hits.isEmpty ? T("verdict.unclear.empty") : T("verdict.unclear")
            }
            switch verdict.kind {
            case .dish, .menu: subtitle = T("verdict.unclear.ask")
            default:
                if verdict.hits.isEmpty && verdict.profileEmpty {
                    subtitle = T("report.noProfile")
                } else if verdict.hits.isEmpty && !verdict.untranslated.isEmpty {
                    subtitle = T("verdict.unclear.untranslated")
                } else if verdict.hits.isEmpty && !verdict.unmatched.isEmpty {
                    subtitle = T("verdict.unclear.unmatched")
                } else {
                    subtitle = verdict.readable == .full ? T("verdict.unclear.sub") : T("verdict.unclear.unreadable")
                }
            }
        case .nothingFound:
            color = Palette.blueGrey
            // Lauf 15 (O4): neutrales Zeichen statt Lupe.
            symbol = NoHitMark.filledSymbol
            title = T("verdict.none")
            subtitle = T("verdict.none.sub")
        }
    }

    /// Kurze Zeile unter der Überschrift: "Kiwi, Schalenfrüchte · Spuren: Erdnüsse, Sesam". Ohne Treffer der Untertitel.
    static func summary(_ verdict: Verdict) -> String {
        var parts: [String] = []
        let contains = verdict.contains.map(\.title)
        if !contains.isEmpty { parts.append(contains.joined(separator: ", ")) }
        let traces = verdict.traces.map(\.title)
        if !traces.isEmpty { parts.append(T("summary.traces", traces.joined(separator: ", "))) }
        let possible = verdict.possible.map(\.title)
        if !possible.isEmpty { parts.append(T("summary.possible", possible.joined(separator: ", "))) }
        return parts.joined(separator: " · ")
    }

    /// Lauf 7 (K3-Rest): Unterzeile mit dem Namen der Person ("Etwas könnte Allergene von Mia enthalten" statt
    /// "… deine Allergene …"). Ohne Namen oder bei anderen Unterzeilen wie `subtitle`.
    static func subtitle(_ verdict: Verdict, personName: String?, theme: Theme) -> String {
        let plain = VerdictStyle(verdict, theme: theme).subtitle
        guard let name = personName, !name.isEmpty else { return plain }
        let named: [(String, String)] = [("verdict.unclear.sub", "verdict.unclear.sub.for"),
                                         ("verdict.contains.sub", "verdict.contains.sub.for"),
                                         ("verdict.traces.sub", "verdict.traces.sub.for"),
                                         // Lauf 8 (K3-Rest2): "Für Mia sind noch keine Allergene gewählt …".
                                         ("report.noProfile", "report.noProfile.for")]
        for (key, personKey) in named where plain == T(key) { return T(personKey, name) }
        return plain
    }

    /// Überschrift mit Person: "Nicht für dich" / "Nicht für Mia". Andere Urteile wie in Listen.
    static func headline(_ verdict: Verdict, personName: String?, theme: Theme) -> String {
        personHeadline(verdict, personName: personName) ?? VerdictStyle(verdict, theme: theme).title
    }

    /// Lauf 5 (K3): Prüft man für eine andere Person, nennt jedes Urteil ihren Namen ("Keine Allergene von Mia
    /// gefunden" statt "Keine deiner Allergene gefunden"). `nil` = Titel wie in Listen.
    /// Lauf 26 (AG6, Sicherheit): ein Name für „meiden“ überall – „Nicht geeignet“ wie im Querverweis („Ich: nicht
    /// geeignet“), aus derselben Quelle (`cross.status.avoid`). Vorher „Nicht für dich“ im Kopf und „nicht geeignet“ im
    /// Querverweis. Die Person nennt die Zeile darunter („Laut Zutatenliste nicht für Mia geeignet.“).
    static func personHeadline(_ verdict: Verdict, personName: String?) -> String? {
        if verdict.avoid { return unsuitableHeadline }
        guard let name = personName, !name.isEmpty else { return nil }
        switch verdict.level {
        case .contains: return unsuitableHeadline
        case .traces: return T("verdict.traces.for", name)
        case .unclear:
            if verdict.hits.isEmpty && verdict.profileEmpty { return T("verdict.noProfile.for", name) }
            return T("verdict.unclear.for", name)
        case .nothingFound: return T("verdict.none.for", name)
        }
    }

    /// Lauf 26 (AG6): Urteil mit Person für Texte ohne Bildschirm (Export, Fehlermeldung): „Für Mia · Nicht geeignet“;
    /// andere Urteile nennen die Person schon selbst („Spuren für Mia“).
    static func namedHeadline(_ verdict: Verdict, personName: String?, theme: Theme) -> String {
        guard verdict.avoid else { return headline(verdict, personName: personName, theme: theme) }
        let who = personName.map { T("cross.for", $0) } ?? T("cross.for.me")
        return who + " · " + unsuitableHeadline
    }

    /// Lauf 26 (AG6): „Nicht geeignet“ – das Wort des Querverweises (`cross.status.avoid`) mit großem Anfang.
    static var unsuitableHeadline: String {
        let word = T("cross.status.avoid")
        return word.prefix(1).uppercased() + String(word.dropFirst())
    }
}

/// Stärke eines Urteils (Lauf 9, Küchenbeleg): bestimmt Tönung des oberen Bon-Teils und Farbe des Urteils.
/// Farbe nur nach Stärke: Rot = meiden, Bernstein = Vorsicht, Schiefer = kein Treffer (nie Grün), sonst neutral.
enum VerdictTone: Equatable {
    case avoid, caution, clear, neutral

    static func of(_ verdict: Verdict) -> VerdictTone {
        switch verdict.level {
        case .contains: return .avoid
        case .traces: return verdict.tracesMatter ? .avoid : .caution
        case .unclear:
            if verdict.hits.isEmpty { return verdict.profileEmpty ? .neutral : .caution }
            return verdict.tracesMatter ? .avoid : .caution
        case .nothingFound: return .clear
        }
    }

    /// Übernahme (1): Fläche des oberen Bon-Teils bis zur Trennlinie.
    var tint: Color {
        switch self {
        case .avoid: return Palette.tintAvoid
        case .caution: return Palette.tintCaution
        case .clear: return Palette.tintClear
        case .neutral: return Palette.paper
        }
    }

    /// Schrift des Urteils: Rot bei meiden, Bernstein bei Vorsicht, Tinte bei „Kein Treffer“ (Entwurf D: Kein Treffer
    /// in Text-Farbe, beruhigt nicht über Farbe) und neutral.
    var headline: Color {
        switch self {
        case .avoid: return Palette.hitLine
        case .caution: return Palette.amberInk
        case .clear, .neutral: return Palette.ink
        }
    }

    /// Zeichen vor dem Urteil.
    var symbolColor: Color {
        switch self {
        case .avoid: return Palette.hitLine
        case .caution: return Palette.amberInk
        case .clear, .neutral: return Palette.secondaryInk
        }
    }
}

/// Kopf des Ergebnisses (Lauf 9, Küchenbeleg): Stopp-Achteck + Urteil 36 pt heavy in der Farbe der Stärke.
/// „Kein Treffer“: kleine sachliche Zeile „Nichts gefunden.“ in Schiefer (Lauf 10, V1; bei schwerer Allergie ohne),
/// Urteil in Tinte. Lauf 11 (H1): statt des runden Stempels rechts ein schlichter eckiger Vermerk unter dem Urteil
/// („Gelesen für Mia · 27.12. · 08:51“, `ReadNote`) – kein Siegel, keine Kreisschrift, kein Haken.
struct VerdictHeader: View {
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .largeTitle) private var verdictSize: CGFloat = ReceiptFont.verdictSize
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = ReceiptFont.verdictSymbolSize
    @ScaledMetric(relativeTo: .title) private var noHitSize: CGFloat = ReceiptFont.noHitSize
    @ScaledMetric(relativeTo: .title) private var noHitSymbolSize: CGFloat = ReceiptFont.noHitSymbolSize
    let verdict: Verdict
    let personName: String?
    /// Prüfzeit für den Vermerk.
    var date = Date()
    /// Lauf 12 (Y8): für wen gelesen wurde (gespeicherte Prüfung); nil = die gewählte Person.
    var readFor: ReadFor? = nil
    /// Lauf 12 (L2): Der Bericht setzt den Vermerk selbst unter den Querverweis (der rote Treffer einer anderen
    /// Person steht direkt unter der Überschrift). false = kein Vermerk hier.
    var includesReadNote = true
    /// Neue Gestaltung: „Kein Treffer“ ohne Zeichen, das Feld darunter trägt die Aussage.
    var showsSymbol = true

    var body: some View {
        let tone = VerdictTone.of(verdict)
        let noHit = verdict.level == .nothingFound
        VStack(alignment: .leading, spacing: 2) {
            if let kicker = VerdictHeader.kicker(for: verdict) {
                Text(kicker)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.blueGrey)
            }
            HStack(alignment: .center, spacing: noHit ? 10 : 12) {
                if showsSymbol, let symbol = VerdictHeader.symbol(for: verdict) {
                    Image(systemName: symbol)
                        .font(.system(size: noHit ? noHitSymbolSize : symbolSize, weight: .bold))
                        .foregroundStyle(tone.symbolColor)
                        .accessibilityHidden(true)
                }
                // Lauf 12 (L3): „Kein Treffer“ eine Stufe kleiner und fett statt schwarz-fett (30 statt 36 pt).
                Text(VerdictHeader.title(verdict, personName: personName, theme: theme))
                    .font(.system(size: noHit ? noHitSize : verdictSize, weight: VerdictHeader.titleWeight(verdict)))
                    .kerning(noHit ? -0.6 : -1)
                    .foregroundStyle(tone.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            // Lauf 12 (L3): „Keine Garantie.“ direkt darunter, gleich groß und gleich fett wie die Überschrift.
            if let line = VerdictHeader.guaranteeLine(for: verdict) {
                Text(line)
                    .font(.system(size: noHitSize, weight: VerdictHeader.titleWeight(verdict)))
                    .kerning(-0.6)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if includesReadNote && VerdictHeader.showsReadNote(verdict) {
                ReadNote(personName: personName, date: date, readFor: readFor)
                    .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Lauf 11 (H1): der Vermerk steht nur bei „Kein Treffer“ (bei Treffern sagt das Urteil genug).
    static func showsReadNote(_ verdict: Verdict) -> Bool { verdict.level == .nothingFound }

    /// Lauf 12 (L3): Schriftstärke der Überschrift: „Kein Treffer“ fett, alle anderen schwarz-fett.
    static func titleWeight(_ verdict: Verdict) -> Font.Weight {
        verdict.level == .nothingFound ? .bold : .heavy
    }

    /// Lauf 12 (L3): Zeile „Keine Garantie.“ unter „Kein Treffer“; sonst keine.
    /// Lauf 15 (O4): keine eigene Zeile mehr – „keine Garantie“ steht in der einen Überschrift („Kein Treffer für Mia –
    /// keine Garantie“, `title`). Vorher stand „keine Garantie“ dreimal auf 480 px (Überschrift, Zeile, Kasten).
    static func guaranteeLine(for verdict: Verdict) -> String? { nil }

    /// Lauf 10 (V1): kleine Zeile über „Kein Treffer“. Vorher „Durchatmen.“ – ein Wort der Erleichterung vor dem
    /// Garantie-Hinweis. Sicherere Wahl: nie ein Erleichterungs-Wort, sondern sachlich „Nichts gefunden.“; bei
    /// schwerer Allergie gar keine Zeile (dort zählt nur „Das ist keine Garantie …“). Andere Urteile: keine Zeile.
    /// Lauf 15 (O4): keine Zeile mehr über „Kein Treffer“ – „Nichts gefunden.“ wiederholte nur die Überschrift.
    static func kicker(for verdict: Verdict) -> String? { nil }

    /// Lauf 9: „Kein Treffer für Mia“ / „Kein Treffer für dich“; alle anderen Urteile wie bisher („Nicht für dich“).
    /// Lauf 15 (O4): eine Überschrift mit der Garantie-Aussage: „Kein Treffer für Mia – keine Garantie“ (vorher
    /// „Kein Treffer für Mia“ und darunter „Keine Garantie.“ als zweite Zeile).
    static func title(_ verdict: Verdict, personName: String?, theme: Theme) -> String {
        if verdict.level == .nothingFound { return T("verdict.none.headline.for", personName ?? T("person.you")) }
        return VerdictStyle.headline(verdict, personName: personName, theme: theme)
    }

    /// Schrift des Urteils nach Stärke (Lauf 9): meiden Rot, Vorsicht Bernstein, „Kein Treffer“ Tinte, nie Grün.
    static func headlineColor(for verdict: Verdict) -> Color {
        VerdictTone.of(verdict).headline
    }

    /// Zeichen vor dem Urteil. Lauf 12 (L3): "Kein Treffer" mit Lupe in Schiefer (gesucht, nicht freigegeben; kein
    /// Häkchen), vorher ohne Zeichen.
    /// Lauf 22 (Y1, Sicherheit): Zeichen für „möglich/unklar“ wie in Liste und Zutatenliste (vorher rote Raute).
    /// Lauf 24 (AB1): eine Funktion für Kopf und Querverweis (`CrossCheck.symbol`), vorher zwei gleiche Tabellen.
    static func symbol(for verdict: Verdict) -> String? {
        CrossCheck.symbol(for: verdict)
    }

    /// Lauf 12 (L3): Lupe vor „Kein Treffer“. Lauf 15 (O4): neutraler Kreis mit Strich statt Lupe (die Lupe wirkte
    /// wie ein Suchfeld); kein Häkchen, nie Grün.
    static let noHitSymbol = NoHitMark.symbol
}

/// Lauf 15 (O4): Zeichen für „Kein Treffer“ an allen Stellen (Kopf, Querverweis, Abzeichen in „Produkte“). Kein
/// View-Typ, damit auch `CrossCheck` (kein MainActor-Typ) es lesen kann.
/// Lauf 16 (Q2, Sicherheit): Info-Kreis in Schiefer statt Minus-Kreis – der graue Minus-Kreis las sich in der
/// Produktliste wie „neutral/ok“. Das „i“ heißt: lies den Hinweis („keine Garantie“), kein Häkchen, nie Grün.
/// Lauf 23 (Z1, Sicherheit): Das „i“ steht nur noch für den Status „Kein Treffer“. Hinweiszeilen („Keine Garantie –
/// Rezepturen ändern sich.“, „Bei schwerer Allergie …“, Begründung in „Stelle im Foto“) tragen kein Zeichen mehr.
enum NoHitMark {
    static let symbol = "info.circle"
    static let filledSymbol = "info.circle.fill"
    /// Lauf 23 (Z1): Hinweiszeilen ohne Zeichen (getestet).
    static let hintLinesHaveSymbol = false
    /// Lauf 16 (Q2): Zeichen, die „Kein Treffer“ nie tragen darf (wirken wie ok/neutral/freigegeben).
    static let forbidden: [String] = ["checkmark", "minus", "magnifyingglass"]
}

/// Lauf 12 (Y8): Für wen eine gespeicherte Prüfung gelesen wurde. Der Vermerk nennt die damals gewählte Person; ist
/// jetzt eine andere gewählt, steht zusätzlich „jetzt für Mia bewertet“ daneben.
struct ReadFor: Equatable {
    /// „Gelesen für Mia“ / „Gelesen für dich“ / „Gelesen“ (ältere Prüfung ohne gemerkte Person).
    let label: String
    /// Gesicht der eigenen Person?
    let isMe: Bool
    /// Name der jetzt gewählten Person, wenn sie eine andere ist („dich“ für die eigene); sonst nil.
    let nowFor: String?

    static func make(storedID: String, storedName: String, active: Person, people: [Person]) -> ReadFor {
        guard !storedID.isEmpty else { return ReadFor(label: T("readnote.plain"), isMe: active.isMe, nowFor: nil) }
        let nowFor: String? = storedID == active.id ? nil : (active.isMe ? T("person.you") : active.name)
        if storedID == Person.meID { return ReadFor(label: T("readnote.me"), isMe: true, nowFor: nowFor) }
        let name = people.first(where: { $0.id == storedID })?.name ?? storedName
        guard !name.isEmpty else { return ReadFor(label: T("readnote.plain"), isMe: false, nowFor: nowFor) }
        return ReadFor(label: T("readnote.for", name), isMe: false, nowFor: nowFor)
    }
}

/// Gezeichnete Gesichter (Vektor-PDF aus `face_art.py`): die eigene Person und jede weitere Person, je drei Stimmungen.
enum FaceArt {
    enum Mood: String { case ok, sorry, happy }

    /// Bildname, z. B. "face_ich_sorry". Die eigene Person bekommt „ich“, jede weitere Person „mia“.
    static func name(isMe: Bool, mood: Mood) -> String {
        "face_" + (isMe ? "ich" : "mia") + "_" + mood.rawValue
    }

    static let names: [String] = [Mood.ok, .sorry, .happy].flatMap { mood -> [String] in
        [name(isMe: true, mood: mood), name(isMe: false, mood: mood)]
    }
}

/// Rundes Gesicht einer Person.
struct FaceView: View {
    let isMe: Bool
    var mood: FaceArt.Mood = .ok
    var size: CGFloat = 28

    var body: some View {
        Image(FaceArt.name(isMe: isMe, mood: mood))
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .accessibilityHidden(true)
    }
}

/// Lauf 11 (H1): Vermerk bei „Kein Treffer“ statt des runden Stempels „FÜR MIA GELESEN“, den die Prüfung als
/// Freigabe-Siegel las. Eine schlichte Zeile mit kleinem Gesicht: „Gelesen für Mia · 27.12. · 08:51“ in Schiefer,
/// eckig (Ecke 4 pt, feine Linie), nicht gedreht, keine Kreisschrift, kein Haken, neutrales Gesicht.
struct ReadNote: View {
    @Environment(\.theme) private var theme
    let personName: String?
    let date: Date
    /// Lauf 12 (Y8): gespeicherte Person einer alten Prüfung (nil = `personName`).
    var readFor: ReadFor? = nil

    /// Neutrales Gesicht für jede Stärke (vorher froh bei leichter Allergie): keine Erleichterung neben „Kein Treffer“.
    static let mood: FaceArt.Mood = .ok
    static let faceSize: CGFloat = 20
    /// Eckig statt rund: kleine Ecke, kein Kreis.
    static let corner: CGFloat = 4
    static let rotation: Double = 0
    static let color: Color = Palette.blueGrey
    /// Woraus der Vermerk besteht (getestet: kein Ring, kein Haken, kein Siegel).
    static let parts: [String] = ["face", "text", "frame"]

    /// „Gelesen für Mia · 27.12. · 08:51“ bzw. „Gelesen für dich · …“, normale Schreibung (keine Versalien).
    static func text(personName: String?, date: Date) -> String {
        let who = personName.map { T("readnote.for", $0) } ?? T("readnote.me")
        let day = date.formatted(.appDateTime.day(.twoDigits).month(.twoDigits))
        let time = date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).inAppCalendar)
        return who + " · " + day + " · " + time
    }

    /// Lauf 12 (Y8): Vermerk einer gespeicherten Prüfung: „Gelesen für Mia · 27.12. · 08:51“, bei anderer gewählter
    /// Person dazu „· jetzt für dich bewertet“.
    static func text(readFor: ReadFor, date: Date) -> String {
        let day = date.formatted(.appDateTime.day(.twoDigits).month(.twoDigits))
        let time = date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).inAppCalendar)
        let base = readFor.label + " · " + day + " · " + time
        guard let now = readFor.nowFor else { return base }
        return base + " · " + T("readnote.now", now)
    }

    /// Lauf 16 (Q3): Vermerk ohne Datum und Uhrzeit („Gelesen für Mia“), wenn der Beleg-Kopf die Zeit schon zeigt.
    static func label(personName: String?, readFor: ReadFor?) -> String {
        if let readFor {
            guard let now = readFor.nowFor else { return readFor.label }
            return readFor.label + " · " + T("readnote.now", now)
        }
        return personName.map { T("readnote.for", $0) } ?? T("readnote.me")
    }

    /// Lauf 16 (Q3): Der Prüfbericht zeigt die Zeit im Kopf; der Vermerk darunter wiederholt sie nicht.
    var showsTime = true

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: ReadNote.corner, style: .continuous)
        HStack(spacing: 6) {
            FaceView(isMe: readFor?.isMe ?? (personName == nil), mood: ReadNote.mood, size: ReadNote.faceSize)
            Text(!showsTime ? ReadNote.label(personName: personName, readFor: readFor)
                 : (readFor.map { ReadNote.text(readFor: $0, date: date) } ?? ReadNote.text(personName: personName, date: date)))
                .font(theme.font(.footnote, weight: .semibold))
                .foregroundStyle(ReadNote.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 3)
        .padding(.leading, 4)
        .padding(.trailing, 8)
        .overlay(shape.strokeBorder(ReadNote.color.opacity(0.45), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

/// Treffer-Chip unter dem Urteil (Verbesserung 3). Enthalten: Fläche #F7CFCF, 2-pt-Unterkante Rot, fett, Achteck.
/// Spur/möglich: ohne Fläche, 1,5 pt gestrichelter Rand (4/3) in der Farbe der Stärke. „Enthalten“ ist so immer
/// lauter als „Spur“.
struct HitChip: View {
    @ScaledMetric(relativeTo: .subheadline) private var textSize: CGFloat = HitChip.nameSize
    let hit: Hit
    let tracesMatter: Bool

    /// Lauf 23 (Z4): Schriftgröße der Treffer-Namen – im Kärtchen und in der Begründungsliste dieselbe (SF Pro 14 pt).
    static let nameSize: CGFloat = 14

    static let height: CGFloat = 32
    static let corner: CGFloat = 9
    static let underline: CGFloat = 2
    static let dashWidth: CGFloat = 1.5
    static let dash: [CGFloat] = [4, 3]
    static let symbolSize: CGFloat = 12
    /// Lauf 10 (V5): Zeilen je Chip; `nil` = so viele wie nötig, nichts wird abgeschnitten.
    static let lineLimit: Int? = nil
    /// Lauf 10 (V5): Innenabstand oben/unten, falls der Chip umbricht (einzeilig bleibt er 32 pt hoch).
    static let verticalPadding: CGFloat = 5

    /// Aussehen je Befund (getestet).
    struct Style: Equatable {
        let fill: Color
        let line: Color
        let text: Color
        let dashed: Bool
        let weight: Font.Weight
        let symbol: String?
    }

    static func style(_ status: FindingStatus, tracesMatter: Bool) -> Style {
        let tone = status.tone(tracesMatter: tracesMatter)
        // Lauf 24 (AB1, Sicherheit): jeder Chip trägt das Zeichen seiner Stufe aus `FindingStatus.symbol` – dieselbe
        // Funktion wie in „Produkte“, Querverweis und Legende (vorher hatten Spur- und möglich-Chips kein Zeichen).
        if status == .contains {
            return Style(fill: Palette.hitFill, line: Palette.hitLine, text: Palette.redInk, dashed: false,
                         weight: .bold, symbol: status.symbol)
        }
        // Lauf 19 (T5): Spur-Chip auf Papier statt durchsichtig – auf dem rosa Kopf (#FCE8E8) hatte Bernstein #9A6200 nur
        // 4,3:1, auf Papier #FFFCF6 5,0:1 (dunkel #F2B84B auf #312B25 7,8:1). Weiter ohne Rot-Fläche, gestrichelt.
        return Style(fill: HitChip.traceFill, line: chipLine(tone), text: tone.ink, dashed: true,
                     weight: .semibold, symbol: status.symbol)
    }

    /// Lauf 26 (AG5, Sicherheit): Rand und Zeichen des gelben Chips in der Schriftfarbe (Bernstein #845A00, 6,0:1 auf
    /// dem Papier des Chips) statt im hellen Unterstrich-Bernstein #C08410 (3,1:1) – der Chip wirkte auf Rosa blass.
    /// Rot (schwere Allergie) bleibt beim roten Strich.
    static func chipLine(_ tone: MarkTone) -> Color {
        switch tone {
        case .yellow, .paleYellow: return tone.ink
        case .red, .redDashed: return tone.underline ?? Palette.hitLine
        }
    }

    /// Lauf 19 (T5): Grund des Spur-/möglich-Chips.
    static let traceFill: Color = Palette.paper

    var body: some View {
        let style = HitChip.style(hit.status, tracesMatter: tracesMatter)
        let shape = RoundedRectangle(cornerRadius: HitChip.corner, style: .continuous)
        HStack(spacing: 5) {
            if let symbol = style.symbol {
                Image(systemName: symbol)
                    .font(.system(size: HitChip.symbolSize, weight: .bold))
                    .foregroundStyle(style.line)
                    .accessibilityHidden(true)
            }
            // Lauf 10 (V5): ein Text, der umbrechen darf (vorher zwei Texte mit lineLimit 1: bei großer Schrift wurde
            // das Ergebnis „steht drin“/„Spur“ abgeschnitten).
            // Lauf 12 (L9): kurzer Name („Nüsse“) und kurzes Ergebnis („Spur“), damit zwei Chips nebeneinander passen
            // (vorher vier Zeilen untereinander, die Zutatenliste rutschte unter den Knopf). Die Stärke zeigt die Farbe.
            (Text(HitChip.title(hit)).font(.system(size: textSize, weight: style.weight))
                + Text(verbatim: " ")
                + Text(HitChip.statusWord(hit.status)).font(.system(size: textSize)))
                .lineLimit(HitChip.lineLimit)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(style.text)
        .padding(.horizontal, HitChip.horizontalPadding)
        .padding(.vertical, HitChip.verticalPadding)
        .frame(minHeight: HitChip.height)
        .background(shape.fill(style.fill))
        .clipShape(shape)
        .overlay {
            // Lauf 12 (L9): keine Unterstreichung am Chip mehr (wirkte wie ein Fehler); „enthalten“ hat Fläche, Achteck
            // und eine durchgezogene Kante, „Spur“ nur eine gestrichelte – „enthalten“ bleibt lauter.
            if style.dashed {
                shape.strokeBorder(style.line, style: StrokeStyle(lineWidth: HitChip.dashWidth, dash: HitChip.dash))
            } else {
                shape.strokeBorder(style.line, lineWidth: HitChip.solidBorder)
            }
        }
        .accessibilityElement(children: .combine)
        // Lauf 20 (U3): VoiceOver nennt denselben kurzen Namen wie der Chip.
        .accessibilityLabel(HitChip.title(hit) + ", " + CheckReport.statusWord(hit.status, tracesMatter: tracesMatter))
    }

    /// Lauf 12 (L9): Unterstreichung nur noch im Fließtext, nicht am Chip.
    static let underlinesChip = false
    /// Lauf 12 (L9): durchgezogene Kante bei „enthalten“ (statt der Unterstreichung).
    static let solidBorder: CGFloat = 1.5
    /// Lauf 12 (L9): Innenabstand links/rechts (vorher 10).
    static let horizontalPadding: CGFloat = 9

    /// Lauf 12 (L9): kurzer Name im Chip („Nüsse“ statt „Schalenfrüchte (Nüsse)“), eigene Einträge wie eingetragen.
    static func title(_ hit: Hit) -> String {
        hit.allergen?.shortTitle ?? hit.title
    }

    /// Lauf 12 (L9): kurzes Ergebnis im Chip: „enthalten“, „Spur“, „möglich“ (ohne „· schwer“; die Farbe zeigt die
    /// Stärke, die Zeilen im Beleg und VoiceOver sagen sie weiter ausdrücklich).
    static func statusWord(_ status: FindingStatus) -> String {
        CheckReport.statusWord(status, tracesMatter: false)
    }
}

/// Treffer-Zusammenfassung direkt unter dem Urteil (Übernahme 2): „4 Treffer“ 15 pt halbfett, rechts
/// „8 Zutaten gelesen“, darunter die Chips. Ohne Scrollen sichtbar (Mangel F2).
struct HitSummary: View {
    @ScaledMetric(relativeTo: .subheadline) private var size: CGFloat = ReceiptFont.summarySize
    let verdict: Verdict
    /// Rechts oben, z. B. „8 Zutaten gelesen“ (leer = nichts).
    let readLine: String

    var body: some View {
        // AL7: Trefferzahl als eigene Kopfzeile mit Abstand zu den Chips.
        VStack(alignment: .leading, spacing: HitSummary.headSpacing) {
            HStack(alignment: .firstTextBaseline) {
                Text(HitSummary.countLine(verdict.hits.count))
                    .font(.system(size: size + 2, weight: .bold))
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                if !readLine.isEmpty {
                    Text(readLine)
                        .font(.system(size: size - 2))
                        .foregroundStyle(Palette.secondaryInk)
                        .lineLimit(1)
                }
            }
            FlowLayout(spacing: 6) {
                ForEach(verdict.hits) { hit in
                    HitChip(hit: hit, tracesMatter: verdict.tracesMatter)
                }
            }
        }
    }

    static let headSpacing: CGFloat = 12

    /// „1 Treffer“ / „4 Treffer“.
    static func countLine(_ count: Int) -> String {
        count == 1 ? T("bon.hits.one") : T("bon.hits.many", count)
    }
}

/// Runder Buchstabe der Allergen-Kennzeichnung (A bis R), wie auf vielen Speisekarten.
struct AllergenLetter: View {
    let allergen: Allergen
    var tint: Color
    var filled = true

    var body: some View {
        Text(allergen.letter)
            .font(.system(.footnote, design: .rounded, weight: .heavy))
            .frame(width: 26, height: 26)
            .foregroundStyle(filled ? .white : tint)
            .background(Circle().fill(filled ? AnyShapeStyle(tint) : AnyShapeStyle(tint.opacity(0.14))))
            .accessibilityHidden(true)
    }
}

/// Ton einer Markierung (Prüfrunde 26.12., Lauf 2, D6; Lauf 5 Entwurf „Beleg“, Wahl Punkt 3). Farbe darf nie
/// beruhigen: Bei schwerer Allergie (`Severity.tracesMatter`) sind Spuren und "möglich" genauso rot wie "enthält".
/// Enthalten = rosa Fläche mit durchgezogenem roten Unterstrich (wie ein Textmarker); Spur bei schwerer Allergie =
/// gestrichelter roter Unterstrich ohne Fläche.
/// Lauf 6 (D30): Eine Spur darf nie lauter wirken als "enthält". Nur "enthält" hat eine Fläche. Spur ohne schwere
/// Allergie = Bernstein-Unterstrich #B88400, 2 pt gestrichelt, Schrift Bernstein halbfett; "möglich" = gepunktet.
enum MarkTone: Equatable {
    case red, redDashed, yellow, paleYellow

    /// Fläche unter dem Wort: nur bei "enthält".
    var fill: Color {
        switch self {
        case .red: return Palette.hitFill
        case .redDashed, .yellow, .paleYellow: return .clear
        }
    }
    /// Unterstrich unter dem Wort: rot bei Treffer und bei Spur mit schwerer Allergie, sonst Bernstein.
    var underline: Color? {
        switch self {
        case .red, .redDashed: return Palette.hitLine
        case .yellow, .paleYellow: return Palette.traceLine
        }
    }
    /// Schrift des markierten Worts: Tinte bei Rot, Bernstein bei Spur und "möglich" (lesbar auf Weiß).
    var onFill: Color {
        switch self {
        case .red, .redDashed: return Palette.ink
        case .yellow, .paleYellow: return Palette.amberInk
        }
    }
    /// Schriftstärke: fett bei Rot, halbfett bei Spur und "möglich" (leiser als "enthält").
    /// Lauf 9 (Küchenbeleg): nur „enthält“ fett; jede Spur halbfett, auch die rote bei schwerer Allergie.
    var weight: Font.Weight {
        switch self {
        case .red: return .bold
        case .redDashed, .yellow, .paleYellow: return .semibold
        }
    }
    /// Strichmuster des Unterstrichs: `nil` = durchgezogen (steht drin); gestrichelt 4/3 bei Spur und "möglich".
    /// Lauf 7 (D43): nur noch zwei Codes, Fläche = enthalten, gestrichelt = Spur oder möglich (vorher "möglich"
    /// gepunktet als vierte Art). Die Farbe sagt nur die Stärke der Allergie (rot bei schwerer Allergie, sonst gelb).
    var dash: [CGFloat]? {
        switch self {
        case .red: return nil
        case .redDashed, .yellow, .paleYellow: return MarkTone.dashPattern
        }
    }
    /// Strich 4, Lücke 3.
    static let dashPattern: [CGFloat] = [4, 3]
    /// Lauf 6 (D30): gepunktet (runde Enden, Punkt 0,1 + Lücke 4). Seit Lauf 7 (D43) nicht mehr für Markierungen.
    static let dotPattern: [CGFloat] = [0.1, 4]
    /// Lauf 7 (D43): Wie viele Arten von Markierungen es gibt (Fläche, gestrichelt), unabhängig von der Farbe.
    static var markCodes: Int {
        let all: [MarkTone] = [.red, .redDashed, .yellow, .paleYellow]
        return Set(all.map { $0.fill == Color.clear ? "dash" : "fill" }).count
    }
    /// Schrift oder Symbol auf Weiß.
    var ink: Color {
        switch self {
        case .red, .redDashed: return Palette.redInk
        case .yellow, .paleYellow: return Palette.amberInk
        }
    }
    var dashed: Bool { dash != nil }
}

/// Farbe je Befund, abhängig vom Profil.
extension FindingStatus {
    func tone(tracesMatter: Bool) -> MarkTone {
        switch self {
        case .contains: return .red
        case .traces: return tracesMatter ? .redDashed : .yellow
        case .possible: return tracesMatter ? .redDashed : .paleYellow
        }
    }
    /// Fläche (Balken im Etikett, Punkte).
    func color(tracesMatter: Bool) -> Color { tone(tracesMatter: tracesMatter).fill }
    /// Schrift auf der Fläche.
    func onColor(tracesMatter: Bool) -> Color { tone(tracesMatter: tracesMatter).onFill }
    /// Schrift oder Symbol auf Weiß.
    func ink(tracesMatter: Bool) -> Color { tone(tracesMatter: tracesMatter).ink }
    /// Lauf 20 (U2, Sicherheit): eindeutige Zeichen je Stufe, wie im Bericht: enthalten = Stopp-Achteck (wie am Chip),
    /// Spur = gestrichelter Kreis (wie die gestrichelte Markierung im Text), möglich/unklar = Raute mit Fragezeichen
    /// (wie das Zeichen „unklar“ im Bericht). Vorher Kreuz/Dreieck/Fragezeichen – Dreieck und „?“ waren mehrdeutig.
    /// Lauf 21 (W5): Spur = leerer gestrichelter Kreis („circle.dashed“) wie die gestrichelte Unterstreichung; der
    /// gefüllte Kern („circle.dashed.inset.filled“) wirkte klein wie eine Sonne oder ein Zahnrad.
    /// Lauf 22 (Y1, Sicherheit): „möglich“ trägt dasselbe gestrichelte Zeichen wie „Spuren“ – wie im Bericht
    /// („gestrichelt = Spur oder möglich“). Die rote Raute mit Fragezeichen stand in keiner Legende mehr; unterschieden
    /// wird über das Wort direkt daneben („möglich: Erdnüsse“, „Spuren: Sesam“), Farbe nur nach Schwere.
    /// Lauf 23 (Z2, Sicherheit): drei Stufen, drei Zeichen – enthalten = Stopp-Achteck, Spur = gestrichelter Kreis,
    /// möglich/unklar = Kreis mit Fragezeichen. Das Wort daneben bleibt. Vorher trugen Spur und möglich dasselbe Zeichen.
    var symbol: String {
        switch self {
        case .contains: return "xmark.octagon.fill"
        case .traces: return FindingStatus.dashedSymbol
        case .possible: return FindingStatus.possibleSymbol
        }
    }

    /// Lauf 22 (Y1): gestrichelter Kreis für Spur. Lauf 23 (Z2): nur noch für Spur.
    static let dashedSymbol = "circle.dashed"
    /// Lauf 23 (Z2): eigenes Zeichen für „möglich“ (SF Symbols 1, ab iOS 13).
    /// Lauf 26 (AG1/AG9, Sicherheit): freies Fragezeichen ohne Kreis – drei klar verschiedene Formen: gefülltes
    /// Achteck (enthalten), gestrichelter Kreis (Spur), Fragezeichen (möglich). Der Kreis mit „?“ sah bei 12 pt in Rot
    /// fast wie das Achteck mit „×“ aus.
    static let possibleSymbol = "questionmark"
    /// Lauf 22 (Y1): Zeichen, die für „möglich“ nirgends mehr stehen. Lauf 26: dazu der Kreis mit Fragezeichen.
    static let retiredPossibleSymbols: [String] = ["questionmark.diamond.fill", "questionmark.diamond", "questionmark.circle"]
    /// Lauf 26 (AG1, Sicherheit): Form der Markierung im Text je Stufe – Fläche, gestrichelt, wellig.
    enum MarkShape: String { case fill, dashed, wavy }
    var markShape: MarkShape {
        switch self {
        case .contains: return .fill
        case .traces: return .dashed
        case .possible: return .wavy
        }
    }
}

/// Markierung eines Worts (Lauf 5, Wahl Punkt 3): Fläche (Ecke 3 pt) und darunter ein 2-pt-Unterstrich,
/// durchgezogen bei "enthält", gestrichelt (Strich 4, Lücke 3) bei Spur oder "möglich" mit schwerer Allergie.
/// So bleiben "Spur" und "enthält" auch ohne Farbunterschied unterscheidbar (durchgezogen = steht drin).
struct MarkFill: View {
    let tone: MarkTone
    /// Lauf 26 (AG1, Sicherheit): „möglich“ wellig unterstrichen statt gestrichelt wie die Spur (Farbe bleibt nach
    /// Schwere, die Form unterscheidet).
    var wavy = false

    /// Lauf 26 (AG1): Welle 6 pt lang, 3 pt hoch, Linie 1,5 pt.
    static let waveLength: CGFloat = 6
    static let waveHeight: CGFloat = 3

    /// D12: Ecke 3 pt.
    static let cornerRadius: CGFloat = 3
    /// Lauf 9 (Verbesserung 3): enthalten 2,5 pt durchgezogen, Spur nur 1,5 pt gestrichelt – „enthalten“ deutlich
    /// stärker als „Spur“ (vorher beide 2 pt).
    static let underlineWidth: CGFloat = 2.5
    static let dashLineWidth: CGFloat = 1.5
    static let dashPattern: [CGFloat] = MarkTone.dashPattern
    static let dotPattern: [CGFloat] = MarkTone.dotPattern

    var body: some View {
        RoundedRectangle(cornerRadius: MarkFill.cornerRadius, style: .continuous)
            .fill(tone.fill)
            .overlay(alignment: .bottom) {
                if let line = tone.underline {
                    if wavy {
                        WaveShape(length: MarkFill.waveLength)
                            .stroke(line, style: StrokeStyle(lineWidth: MarkFill.dashLineWidth, lineCap: .round,
                                                             lineJoin: .round))
                            .frame(height: MarkFill.waveHeight)
                    } else if let dash = tone.dash {
                        UnderlineShape()
                            .stroke(line, style: StrokeStyle(lineWidth: MarkFill.dashLineWidth,
                                                             lineCap: dash == MarkFill.dotPattern ? .round : .butt, dash: dash))
                            .frame(height: MarkFill.dashLineWidth)
                    } else {
                        Rectangle()
                            .fill(line)
                            .frame(height: MarkFill.underlineWidth)
                    }
                }
            }
    }
}

/// Waagrechte Linie durch die Mitte (für den gestrichelten Unterstrich).
struct UnderlineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// Lauf 26 (AG1): Wellenlinie durch die Mitte (Unterstrich für „möglich“), je `length` Punkte eine Welle.
struct WaveShape: Shape {
    var length: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let step = max(2, length) / 2
        var x = rect.minX
        var up = true
        path.move(to: CGPoint(x: x, y: rect.midY))
        while x < rect.maxX {
            let next = min(x + step, rect.maxX)
            path.addQuadCurve(to: CGPoint(x: next, y: rect.midY),
                              control: CGPoint(x: (x + next) / 2, y: up ? rect.minY : rect.maxY))
            x = next
            up.toggle()
        }
        return path
    }
}

/// Punktlinie des Belegs (1,5 pt, gepunktet), waagrecht über die ganze Breite oder als Füller in einer Abgleich-Zeile.
struct DottedRule: View {
    var color: Color = Palette.dots

    var body: some View {
        UnderlineShape()
            .stroke(color, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.1, 4]))
            .frame(height: 1.5)
            .accessibilityHidden(true)
    }
}

/// Zackenrand des Belegs (Lauf 9, Verbesserung 8): eine Form für alle Bons und die Karte. Zahn 8 pt breit, 5 pt
/// tief, wahlweise oben und/oder unten; die Zacken wachsen mit der Breite mit. Als Hintergrund oder Maske einsetzen.
struct ReceiptShape: Shape {
    static let toothWidth: CGFloat = 8
    static let toothHeight: CGFloat = 5
    var top = true
    var bottom = true

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let upper = top ? rect.minY + ReceiptShape.toothHeight : rect.minY
        let lower = bottom ? rect.maxY - ReceiptShape.toothHeight : rect.maxY
        let count = max(1, Int((rect.width / ReceiptShape.toothWidth).rounded()))
        let step = rect.width / CGFloat(count)
        path.move(to: CGPoint(x: rect.minX, y: upper))
        if top {
            for index in 0..<count {
                let x = rect.minX + CGFloat(index) * step
                path.addLine(to: CGPoint(x: x + step / 2, y: rect.minY))
                path.addLine(to: CGPoint(x: x + step, y: upper))
            }
        } else {
            path.addLine(to: CGPoint(x: rect.maxX, y: upper))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: lower))
        if bottom {
            for index in 0..<count {
                let x = rect.maxX - CGFloat(index) * step
                path.addLine(to: CGPoint(x: x - step / 2, y: rect.maxY))
                path.addLine(to: CGPoint(x: x - step, y: lower))
            }
        } else {
            path.addLine(to: CGPoint(x: rect.minX, y: lower))
        }
        path.closeSubpath()
        return path
    }
}

/// Papier mit Zackenrand oben und unten, Schatten y 1, Radius 2, 6 % (Verbesserung 8), dunkel mit Haarlinie.
struct ReceiptPaper: ViewModifier {
    var fill: Color = Palette.paper
    var top = true
    var bottom = true

    func body(content: Content) -> some View {
        content
            .padding(.top, top ? ReceiptShape.toothHeight : 0)
            .padding(.bottom, bottom ? ReceiptShape.toothHeight : 0)
            .background(
                ReceiptShape(top: top, bottom: bottom)
                    .fill(fill)
                    .shadow(color: Color.black.opacity(ReceiptPaper.shadowOpacity), radius: ReceiptPaper.shadowRadius,
                            x: 0, y: ReceiptPaper.shadowY)
            )
            .overlay(ReceiptShape(top: top, bottom: bottom).stroke(Palette.hairline, lineWidth: 0.5))
    }

    static let shadowOpacity: Double = 0.06
    static let shadowRadius: CGFloat = 2
    static let shadowY: CGFloat = 1
}

/// Lauf 7 (D45): statt des schwarzen Druckschlitzes, der links und rechts über den Beleg hinausstand und dunkel
/// unsichtbar war, ein Innenschatten genau so breit wie das Papier: oben dunkel, nach unten auslaufend.
struct PrintSlotShade: View {
    static let height: CGFloat = 10
    /// Wie weit der Schatten über das Papier hinaussteht (vorher 6 pt je Seite).
    static let overhang: CGFloat = 0

    var body: some View {
        LinearGradient(colors: [Palette.slotShade, Palette.slotShade.opacity(0)], startPoint: .top, endPoint: .bottom)
            .frame(height: PrintSlotShade.height)
            .padding(.horizontal, -PrintSlotShade.overhang)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

extension View {
    /// Inhalt als Beleg auf weißem Papier mit Zackenkante unten.
    func receiptPaper() -> some View { modifier(ReceiptPaper()) }
    /// Lauf 9: Teilstück eines Belegs (z. B. der getönte obere Teil nur mit Zacken oben).
    func receiptPaper(fill: Color, top: Bool, bottom: Bool) -> some View {
        modifier(ReceiptPaper(fill: fill, top: top, bottom: bottom))
    }
}

/// Abgleich-Zeile des Belegs: links der Treffer-Name (Lauf 23: SF Pro 14 wie im Kärtchen, vorher SF Mono 12),
/// Punktlinie, rechts das Ergebnis (≥ 13 pt halbfett, Punkt 3).
struct ReceiptLine: View {
    // Lauf 23 (Z4): Treffer-Name in derselben Schrift wie im Kärtchen (vorher SF Mono 12 pt).
    @ScaledMetric(relativeTo: .subheadline) private var labelSize: CGFloat = ReceiptLine.labelFontSize
    @ScaledMetric(relativeTo: .footnote) private var resultSize: CGFloat = ReceiptFont.resultSize
    @ScaledMetric(relativeTo: .footnote) private var detailSize: CGFloat = ReceiptFont.detailSize
    let label: String
    let value: String
    var valueColor: Color = Palette.ink
    var detail: String? = nil
    /// Lauf 23 (Z4): Schriftstärke des Namens wie im Kärtchen (enthalten fett, Spur/möglich halbfett).
    var nameWeight: Font.Weight = ReceiptLine.labelWeight

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                // Lauf 20 (U14): Bezeichner halbfett in voller Tinte (im Dunkeln wirkte die dünne Monoschrift grau).
                Text(label)
                    .font(.system(size: labelSize, weight: nameWeight, design: ReceiptLine.labelDesign))
                    .foregroundStyle(ReceiptLine.labelColor)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                DottedRule()
                    .frame(minWidth: 12)
                Text(value)
                    .font(.system(size: resultSize, weight: .semibold))
                    .foregroundStyle(valueColor)
                    .fixedSize()
            }
            if let detail {
                // Lauf 7 (D44): Begründung in SF Pro 14 pt, #5E6370 (≥ 4,5:1), nicht mehr Mono 12 pt grau.
                Text(detail)
                    .font(.system(size: detailSize))
                    .foregroundStyle(ReceiptFont.detailColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Lauf 20 (U14): Bezeichner links („Kiwi“) halbfett in Tinte (hell #2B2420 auf #FFFCF6, dunkel #F3EBE0 auf
    /// #312B25 – beide weit über 4,5:1).
    static let labelWeight: Font.Weight = .semibold
    static let labelColor: Color = Palette.ink
    /// Lauf 23 (Z4): ein Schriftbild für Treffer-Namen – SF Pro (nicht Mono) in der Größe des Kärtchens.
    static let labelDesign: Font.Design = .default
    static let labelFontSize: CGFloat = HitChip.nameSize

    /// Lauf 23 (Z4): Stärke des Namens je Befund, genau wie im Kärtchen (`HitChip.style`).
    static func nameWeight(for status: FindingStatus, tracesMatter: Bool) -> Font.Weight {
        HitChip.style(status, tracesMatter: tracesMatter).weight
    }
}

/// Lauf 7 (D43): eine Legende für alle Personen, direkt unter der Zutatenliste. Zwei Codes: Fläche = steht drin,
/// gestrichelt = Spur oder möglich. Die Farbe sagt nur die Stärke der Allergie (Rot = meiden, Gelb = Vorsicht);
/// darum ist das gestrichelte Muster in der Legende neutral grau gezeichnet.
/// Lauf 9 (Mangel F1, Entwurf D): eine Zeile – Form neutral (Fläche = steht drin, gestrichelt = Spur), Farbe als
/// Punkte (Rot = meiden, Bernstein = Vorsicht). Bricht bei großer Schrift um.
/// Lauf 11 (H8): Die Musterfelder sind exakt die Markierungen im Text (`MarkFill`): „steht drin“ rosa Fläche mit
/// roter 2,5-pt-Linie (vorher grau), „Spur oder möglich“ gestrichelt in der Farbe dieser Person (Rot bei schwerer
/// Allergie, sonst Bernstein). Die Legende steht über der Zutatenliste, damit sie nie unter dem Verlauf über
/// „Fertig“ verschwindet.
struct ReceiptLegend: View {
    @ScaledMetric(relativeTo: .footnote) private var size: CGFloat = 12.5
    /// Stärke der Person: bestimmt die Farbe des gestrichelten Musters wie im Text.
    var tracesMatter = false

    /// Lauf 11 (H8): Muster wie im Text – Fläche = `MarkTone.red`, gestrichelt = Ton der Spur dieser Person.
    /// Lauf 24 (AB1): drei Muster (enthalten, Spur, möglich) – je Stufe ein eigener Eintrag.
    static func sampleTones(tracesMatter: Bool) -> [MarkTone] {
        stages.map { $0.tone(tracesMatter: tracesMatter) }
    }

    /// Lauf 10 (V2, F1-Rest): zwei saubere Zeilen statt einer, die in fr/pl bei ≈311/313 pt mitten umbrach. Zeile 1
    /// die Form (Fläche = steht drin, gestrichelt = „Spur oder möglich“ – „möglich“ ist auch gestrichelt), Zeile 2
    /// die Farbe (Rot = meiden, Bernstein = Vorsicht).
    /// Lauf 15 (O7): nur noch die Form-Zeile (zwei Zeichen: Fläche = enthalten, gestrichelt = Spur oder möglich).
    /// Die Farbpunkte „meiden/Vorsicht“ kamen im Text nie als Punkte vor; die Farbe zeigen die Muster selbst (in der
    /// Farbe dieser Person). Die Texte `bon.legend.avoid/caution` bleiben in den Sprachdateien.
    /// Lauf 16 (Q5, Sicherheit): wieder eine zweite, feste Farb-Zeile „Farbe: ● meiden ● Vorsicht“ – für jede Person
    /// gleich. Die Muster der ersten Zeile tragen die Farbe nach der Stärke der gewählten Person (rot bei schwerer
    /// Allergie, sonst ocker); die zweite Zeile erklärt, was die Farben heißen (vorher sah die Legende je Person
    /// anders aus, ohne Erklärung).
    /// Lauf 24 (AB1, Sicherheit): erste Zeile = die drei Stufen getrennt („enthalten“, „Spur“, „möglich“) mit
    /// denselben Wörtern wie die Chips; der Sammeleintrag „Spur oder möglich“ ist weg.
    /// Lauf 26 (AG1, Sicherheit): eine Zeile – nur die Stufen. Die Farb-Zeile „Farbe: ● meiden ● Vorsicht“ ist weg:
    /// Jede Stufe unterscheidet sich jetzt in der Form (Fläche, gestrichelt, wellig; Achteck, gestrichelter Kreis,
    /// Fragezeichen) und im Wort; die Farbe ist nie allein Träger, die Schwere nennt der Satz im Kopf.
    static let rows: [[String]] = [["bon.contains", "bon.traces", "bon.possible"]]
    /// Lauf 24 (AB1): Stufen der ersten Zeile, in dieser Reihenfolge (Schlüssel wie `CheckReport.statusWord`).
    static let stages: [FindingStatus] = [.contains, .traces, .possible]
    /// AL2 (Sicherheit): Die Legende ist fest – alle drei Stufen und „kein Treffer“, auf jedem Bildschirm gleich.
    static let noHitKey = "list.legend.none"
    /// Lauf 16 (Q5): Vorspann der Farb-Zeile. Lauf 26 (AG1): im Bericht nicht mehr gezeigt (nur noch `StageLegend`).
    static let colorLeadKey = "bon.legend.color"
    /// Texte der Legende, für jede Person dieselben.
    static let keys: [String] = rows.flatMap { $0 }
    static let dotSize: CGFloat = 9
    /// Farbpunkte: Rot = meiden, Bernstein = Vorsicht.
    static let dotColors: [Color] = [Palette.hitLine, Palette.traceLine]

    /// Lauf 24 (AB1): Zeichen eines Legenden-Eintrags – genau `FindingStatus.symbol` (wie Chip und Liste).
    static func symbol(for status: FindingStatus) -> String { status.symbol }

    /// Lauf 28 (AK1, Sicherheit): Im Bericht trägt das Wort die Markierung wie im Text; in Listen (Produkte, Prüfen)
    /// stehen nur Zeichen und Wort in der Stufenfarbe wie in den Zeilen – dieselbe Legende, eine Zeile.
    var marksWords = true

    var body: some View {
        // Lauf 15 (O7): eine Zeile, zwei Zeichen. Lauf 16 (Q5): darunter fest „Farbe: ● meiden ● Vorsicht“.
        // Lauf 24 (AB1): drei Einträge – Stufenzeichen plus das Wort, markiert wie im Text (Fläche bzw. gestrichelt).
        // Lauf 26 (AG1): ohne Farb-Zeile. AL2: immer alle vier Zeichen.
        FlowLayout(spacing: 12) {
            ForEach(ReceiptLegend.stages, id: \.self) { status in
                stageItem(status)
            }
            noHitItem
        }
        .font(.system(size: size, weight: .medium))
        .foregroundStyle(ReceiptFont.detailColor)
        .accessibilityElement(children: .combine)
    }

    /// AL2: „kein Treffer“ mit demselben Zeichen wie in den Listen, immer mit „keine Garantie“.
    private var noHitItem: some View {
        HStack(spacing: 4) {
            Image(systemName: NoHitMark.symbol)
                .font(.system(size: size - 1, weight: .bold))
                .foregroundStyle(Palette.blueGrey)
                .accessibilityHidden(true)
            Text(T(ReceiptLegend.noHitKey))
                .foregroundStyle(Palette.blueGrey)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Lauf 11 (H8): dasselbe Feld wie die Markierung im Text. Lauf 24 (AB1): das Wort selbst trägt die Markierung
    /// (`MarkFill`), davor das Stufenzeichen in der Farbe dieser Person.
    private func stageItem(_ status: FindingStatus) -> some View {
        let tone = status.tone(tracesMatter: tracesMatter)
        return HStack(spacing: 4) {
            Image(systemName: ReceiptLegend.symbol(for: status))
                .font(.system(size: size - 1, weight: .bold))
                .foregroundStyle(tone.ink)
                .accessibilityHidden(true)
            if marksWords {
                Text(CheckReport.statusWord(status, tracesMatter: tracesMatter))
                    .fontWeight(tone.weight)
                    .foregroundStyle(tone.onFill)
                    .lineLimit(1)
                    .padding(.horizontal, 2)
                    .padding(.bottom, 1)
                    .background(MarkFill(tone: tone, wavy: status.markShape == .wavy))
            } else {
                Text(CheckReport.statusWord(status, tracesMatter: tracesMatter))
                    .foregroundStyle(tone.ink)
                    .lineLimit(1)
            }
        }
    }
}

// Lauf 7 (K3-Rest): `VerdictDot` entfernt, er wurde nirgends benutzt (Listen zeigen das Urteil in `CheckRow`).

/// Auswahl, für wen gerade geprüft wird. Erscheint nur, wenn es mehr als eine Person gibt.
struct PersonPicker: View {
    @Environment(\.theme) private var theme
    let people: [Person]
    @Binding var activeID: String

    /// Lauf 9 (Küchenbeleg): Umschalter als Kapsel auf Papier, je Person Gesicht 28 pt + Name; gewählt = Petrol gefüllt (AL15).
    static let faceSize: CGFloat = 28

    /// Lauf 21 (W7): eine Auswahl für alle Bildschirme (Start, Bericht, Produkte, Karte). Passt sie in die Breite,
    /// steht sie fest (so passt „+“ auf dem Start direkt daneben); sonst scrollt sie.
    var body: some View {
        if people.count > 1 {
            ViewThatFits(in: .horizontal) {
                capsule
                ScrollView(.horizontal, showsIndicators: false) { capsule }
            }
        }
    }

    private var capsule: some View {
                HStack(spacing: 4) {
                    ForEach(people) { person in
                        let selected = person.id == Household.active(people, id: activeID).id
                        Button {
                            Haptics.tick()
                            activeID = person.id
                        } label: {
                            HStack(spacing: 6) {
                                FaceView(isMe: person.isMe, size: PersonPicker.faceSize)
                                Text(person.name)
                                    .font(theme.font(.subheadline, weight: .semibold))
                                    .lineLimit(1)
                            }
                            .padding(.leading, 4)
                            .padding(.trailing, 12)
                            .frame(minHeight: 34)
                            // AL15: gewählt hell und dunkel gleich (Petrol, weiße Schrift) statt Farbumkehr.
                            .foregroundStyle(selected ? Color(uiColor: AppRecipe.onButtonUI) : Palette.secondaryInk)
                            .background(Capsule().fill(selected ? Color(uiColor: AppRecipe.buttonPetrolUI) : Color.clear))
                            // Mindestens 44 Punkt hoch antippbar, die Kapsel bleibt so niedrig wie bisher.
                            .tapArea(5)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("person.for", person.name))
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                .padding(3)
                .background(Capsule().fill(Palette.paper))
                .overlay(Capsule().strokeBorder(Palette.dots, lineWidth: 1))
    }
}

/// Stern für die Merkliste "passt für mich" der gerade gewählten Person.
struct FavoriteButton: View {
    @Environment(\.modelContext) private var context
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    @Bindable var check: Check
    /// Ältere Prüfungen derselben Zeile in „Produkte“.
    var siblings: [Check] = []
    /// Neue Gestaltung: als Taste mit Fläche, so viel Luft links und rechts. `nil` = Wort ohne Grund.
    var pad: CGFloat? = nil

    var body: some View {
        let group: [Check] = [check] + siblings
        let on = Check.isSaved(group, for: activeID)
        Button {
            Check.setSaved(!on, group: group, for: activeID)
            if context.keep() { Haptics.tick() }
        } label: {
            // Lauf 19 (T6): Stern mit Wort „Merken“ / „Gemerkt“ (der Stern allein las sich wie „bewerten“).
            Label(FavoriteButton.title(on: on), systemImage: FavoriteButton.symbol(on: on))
                .labelStyle(.titleAndIcon)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, pad ?? 0)
                .frame(minHeight: FavoriteButton.tapHeight)
                .background { if pad != nil { Capsule().fill(BoldLook.ring) } }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(Palette.petrol)
        .accessibilityLabel(on ? T("favorite.remove") : T("favorite.add"))
        .accessibilityValue(FavoriteButton.title(on: on))
    }

    /// Lauf 19 (T6): sichtbarer Zustand.
    static func title(on: Bool) -> String { on ? T("favorite.short.on") : T("favorite.short.add") }
    static func symbol(on: Bool) -> String { on ? "star.fill" : "star" }
    /// Lauf 23 (Z5): überall gleich – Stern mit Wort rechts neben der Personenwahl, ohne runden Grund, nie in der
    /// Titelleiste (dort ragte der runde Grund über die Leiste, und im Blatt „Stelle im Foto“ fehlte er).
    static let inPersonRow = true
    static let inToolbar = false
    /// Lauf 23 (Z5): Tippfläche ≥ 44 pt.
    static let tapHeight: CGFloat = 44
}

/// Lauf 23 (Z5): Personenwahl links, „Merken“-Stern rechts (Bericht direkt nach dem Foto und gespeicherte Prüfung).
/// Ohne gesicherte Prüfung (noch nicht gespeichert) nur die Personenwahl.
struct PersonRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let people: [Person]
    @Binding var activeID: String
    let check: Check?
    var siblings: [Check] = []
    /// Neue Gestaltung direkt nach dem Foto: „Fertig“ steht in derselben Zeile statt in einer Titelleiste.
    var onDone: (() -> Void)? = nil

    var body: some View {
        if LookVariant.isBold(lookRaw, dynamicTypeSize) {
            bold
        } else {
            HStack(alignment: .center, spacing: 8) {
                PersonPicker(people: people, activeID: $activeID)
                Spacer(minLength: 0)
                if let check { FavoriteButton(check: check, siblings: siblings) }
            }
        }
    }

    /// Eine Zeile, wenn alles hineinpasst, sonst die Personen darunter.
    private var bold: some View {
        ViewThatFits(in: .horizontal) {
            line(pad: 13, gap: 8)
            line(pad: 8, gap: 4)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Spacer(minLength: 0)
                    actions(pad: 13, gap: 8)
                }
                picker
            }
        }
    }

    private func line(pad: CGFloat, gap: CGFloat) -> some View {
        HStack(alignment: .center, spacing: gap) {
            picker
            Spacer(minLength: 0)
            actions(pad: pad, gap: gap)
        }
    }

    @ViewBuilder
    private var picker: some View {
        if people.count > 1 { BoldPersonPicker(people: people, activeID: $activeID) }
    }

    /// „Merken“ und „Fertig“ als Tasten mit eigener Fläche, 44 Punkt hoch.
    private func actions(pad: CGFloat, gap: CGFloat) -> some View {
        HStack(spacing: gap) {
            if let check { FavoriteButton(check: check, siblings: siblings, pad: pad) }
            if let onDone {
                Button(action: onDone) {
                    Text(T("result.done"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.petrol)
                        .padding(.horizontal, pad)
                        .frame(minWidth: 44, minHeight: FavoriteButton.tapHeight)
                        .background(Capsule().fill(BoldLook.ring))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .fixedSize()
    }
}

/// Vier Ecken eines Suchers (Start "Prüfen").
struct ViewfinderCorners: Shape {
    var length: CGFloat = 28
    var radius: CGFloat = 14

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let l = min(length, rect.width / 3, rect.height / 3)
        let r = min(radius, l)
        // oben links
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + l))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        path.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + l, y: rect.minY))
        // oben rechts
        path.move(to: CGPoint(x: rect.maxX - l, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r), control: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + l))
        // unten rechts
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - l))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - l, y: rect.maxY))
        // unten links
        path.move(to: CGPoint(x: rect.minX + l, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - l))
        return path
    }
}

/// Schraffur für nicht gelesene Stellen der Zutatenliste.
struct Hatching: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            var x: CGFloat = -size.height
            while x < size.width {
                path.move(to: CGPoint(x: x, y: size.height))
                path.addLine(to: CGPoint(x: x + size.height, y: 0))
                x += 6
            }
            context.stroke(path, with: .color(Palette.rest.opacity(0.7)), lineWidth: 1)
        }
    }
}

/// Fließtext aus Wörtern: wie `FlowLayout`, aber mit eigenem Zeilenabstand und ohne Abstand zwischen Wörtern
/// (jedes Wort trägt sein Leerzeichen selbst, so schließen markierte Wörter derselben Zutat zu einem Balken).
struct WordFlow: Layout {
    var lineSpacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x + size.width > width, x > 0 {
                x = 0
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            x += size.width
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width
            rowHeight = max(rowHeight, size.height)
        }
    }
}
