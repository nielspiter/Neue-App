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

    /// Treffer-Rot (Punkte, Buchstaben, Linie): #C4161C (Wahl 27.12., Punkt 1 und 3), dunkel #FF6B6B.
    static let hitLine = dynamic(0xC4161C, 0xFF6B6B)
    /// Rosa Fläche unter einem enthaltenen Allergen (Punkt 3): hell #FBD5D8, dunkel #5A1A1F.
    static let hitFill = dynamic(0xFBD5D8, 0x5A1A1F)
    /// Rot als Schrift: hell #C4161C (5,9:1 auf Weiß), dunkel #FF6B75.
    static let redInk = dynamic(0xC4161C, 0xFF6B75)
    /// „Kein Treffer“ (Punkt 1): Blaugrau #5B6B7D (5,5:1 auf Weiß), dunkel #9AA8BC. Nie Grün.
    static let blueGrey = dynamic(0x5B6B7D, 0x9AA8BC)
    /// Schrift fast schwarz #111418 (Punkt 1), dunkel fast weiß.
    static let ink = dynamic(0x111418, 0xF2F2F5)
    /// Gelb als Schrift auf Weiß wäre unlesbar: dafür ein dunkles Bernstein (über 4,5:1), dunkel das echte Gelb.
    static let amberInk = dynamic(0x805A00, 0xF2B705)
    /// Nicht markierter Rest der Zutatenliste: hell #6B7080 (4,9:1 auf Weiß), dunkel #8A8F9A (6,5:1 auf Schwarz).
    static let rest = dynamic(0x6B7080, 0x8A8F9A)
    /// Erklärender Text in eigenen Zeilen (Schutzplan): hell #5E6370, dunkel #A3A8B3.
    static let secondaryInk = dynamic(0x5E6370, 0xA3A8B3)
    /// Monoschrift im Beleg-Kopf, Abgleich und Fuß (Punkt 2): #6B7785 (4,6:1 auf Weiß), dunkel #9AA4B1.
    static let mono = dynamic(0x6B7785, 0x9AA4B1)
    /// Papier des Belegs (Punkt 4): Weiß, dunkel ein helleres Grau als der schwarze Grund.
    static let paper = dynamic(0xFFFFFF, 0x1C1F24)
    /// Punktlinie zwischen den Beleg-Abschnitten und in den Abgleich-Zeilen.
    static let dots = dynamic(0xC3CAD2, 0x3A4048)
    /// Rand des geraden „Kein Versprechen“-Kastens (Punkt 5): #8A97A6.
    static let promise = dynamic(0x8A97A6, 0x6E7A88)
    /// Druckschlitz über dem frisch gedruckten Beleg.
    static let slot = dynamic(0x1D242C, 0x2A3038)
    /// Lauf 6 (D31): Grund des Suchers auf dem Start hell (vorher derselbe dunkle Ton wie der Druckschlitz).
    static let viewfinder = dynamic(0xE9EDF1, 0x2A3038)
    /// Lauf 6 (D30): Unterstrich einer Spur ohne schwere Allergie: Bernstein #B88400 (dunkel das echte Gelb).
    static let traceLine = dynamic(0xB88400, 0xF2B705)
    /// Petrol der Sucher-Ecken (D31): hell #0E5A6E, dunkel heller, damit es auf #2A3038 sichtbar bleibt.
    static let petrol = dynamic(0x0E5A6E, 0x5FB8CC)
    /// Helles kühles Grau für Flächen auf dem Papier (Lücken, Vorschaubilder).
    static let surface = dynamic(0xEEF1F4, 0x23262C)
    static let line = dynamic(0xECEDF0, 0x2C2D33)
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
}

/// Schrift des Belegs (Punkt 2): SF Mono nur für Kopf, Abgleich und Fuß (12 pt), alles andere SF Pro.
enum ReceiptFont {
    static let monoSize: CGFloat = 12
    /// Ergebnis-Wörter rechts in den Abgleich-Zeilen (Punkt 3): mindestens 13 pt halbfett.
    static let resultSize: CGFloat = 13
    /// Urteil (Punkt 1): 40 pt heavy, wächst mit der Schriftgröße wie .largeTitle.
    static let verdictSize: CGFloat = 40
    /// Zeichen vor dem Urteil (Punkt 1): 28 pt.
    static let verdictSymbolSize: CGFloat = 28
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
            symbol = "xmark.octagon.fill"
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
            symbol = "questionmark.diamond.fill"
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
            symbol = "magnifyingglass.circle.fill"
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
    static func personHeadline(_ verdict: Verdict, personName: String?) -> String? {
        if verdict.avoid { return T("verdict.notfor", personName ?? T("person.you")) }
        guard let name = personName, !name.isEmpty else { return nil }
        switch verdict.level {
        case .contains: return T("verdict.notfor", name)
        case .traces: return T("verdict.traces.for", name)
        case .unclear:
            if verdict.hits.isEmpty && verdict.profileEmpty { return T("verdict.noProfile.for", name) }
            return T("verdict.unclear.for", name)
        case .nothingFound: return T("verdict.none.for", name)
        }
    }
}

/// Kopf des Ergebnisses (Lauf 5, Wahl Punkt 1): das Urteil zuerst, 40 pt heavy in Tinte, davor das Zeichen in der
/// Farbe des Urteils (Rot nur bei Treffer). "Kein Treffer" in Blaugrau, ohne Zeichen, nie Grün. Die Treffer selbst
/// stehen einmal markiert im Text und einmal als Abgleich-Zeile; eine Zusammenfassung darunter gibt es nur, wenn
/// keine Zutatenliste gezeigt wird (Gericht, Speisekarte).
struct VerdictHeader: View {
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .largeTitle) private var verdictSize: CGFloat = ReceiptFont.verdictSize
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = ReceiptFont.verdictSymbolSize
    let verdict: Verdict
    let personName: String?
    let productName: String
    let brand: String
    /// Zusammenfassung unter dem Urteil zeigen (nur ohne markierte Zutatenliste).
    var showsSummary = true

    var body: some View {
        let style = VerdictStyle(verdict, theme: theme)
        let summary = VerdictStyle.summary(verdict)
        VStack(alignment: .leading, spacing: 8) {
            if !productName.isEmpty {
                Text([brand, productName].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(theme.font(.subheadline, weight: .medium))
                    .foregroundStyle(Palette.secondaryInk)
                    .lineLimit(2)
            }
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if let symbol = VerdictHeader.symbol(for: verdict) {
                    Image(systemName: symbol)
                        .font(.system(size: symbolSize, weight: .bold))
                        .foregroundStyle(style.color)
                        .accessibilityHidden(true)
                }
                Text(VerdictStyle.headline(verdict, personName: personName, theme: theme))
                    .font(.system(size: verdictSize, weight: .heavy))
                    .kerning(-0.8)
                    .foregroundStyle(VerdictHeader.headlineColor(for: verdict))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if showsSummary {
                Text(summary.isEmpty ? VerdictStyle.subtitle(verdict, personName: personName, theme: theme) : summary)
                    .font(theme.font(.body, weight: summary.isEmpty ? .regular : .semibold))
                    .foregroundStyle(summary.isEmpty ? Palette.secondaryInk : Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Schrift des Urteils: Tinte, "Kein Treffer" Blaugrau (Punkt 1). Farbe trägt das Zeichen davor.
    static func headlineColor(for verdict: Verdict) -> Color {
        verdict.level == .nothingFound ? Palette.blueGrey : Palette.ink
    }

    /// Zeichen vor dem Urteil; "Kein Treffer" ohne Zeichen (neutral, kein Häkchen).
    static func symbol(for verdict: Verdict) -> String? {
        switch verdict.level {
        case .nothingFound: return nil
        case .contains: return "xmark.octagon.fill"
        case .traces: return verdict.tracesMatter ? "xmark.octagon.fill" : "exclamationmark.triangle.fill"
        case .unclear: return "questionmark.diamond.fill"
        }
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
    var weight: Font.Weight {
        switch self {
        case .red, .redDashed: return .bold
        case .yellow, .paleYellow: return .semibold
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
    var symbol: String {
        switch self {
        case .contains: return "xmark.circle.fill"
        case .traces: return "exclamationmark.triangle.fill"
        case .possible: return "questionmark.circle.fill"
        }
    }
}

/// Markierung eines Worts (Lauf 5, Wahl Punkt 3): Fläche (Ecke 3 pt) und darunter ein 2-pt-Unterstrich,
/// durchgezogen bei "enthält", gestrichelt (Strich 4, Lücke 3) bei Spur oder "möglich" mit schwerer Allergie.
/// So bleiben "Spur" und "enthält" auch ohne Farbunterschied unterscheidbar (durchgezogen = steht drin).
struct MarkFill: View {
    let tone: MarkTone

    /// D12: Ecke 3 pt.
    static let cornerRadius: CGFloat = 3
    /// Punkt 3: Unterstrich 2 pt, durchgezogen und gestrichelt gleich stark (vorher 1,25-pt-Innenlinie im Balken).
    static let underlineWidth: CGFloat = 2
    static let dashLineWidth: CGFloat = 2
    static let dashPattern: [CGFloat] = MarkTone.dashPattern
    static let dotPattern: [CGFloat] = MarkTone.dotPattern

    var body: some View {
        RoundedRectangle(cornerRadius: MarkFill.cornerRadius, style: .continuous)
            .fill(tone.fill)
            .overlay(alignment: .bottom) {
                if let line = tone.underline {
                    if let dash = tone.dash {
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

/// Papier des Belegs (Wahl Punkt 5): gerade Oberkante, unten eine Zackenkante (6 pt Schritt, 4 pt hoch), die mit
/// dem Inhalt mitwächst. Als Hintergrund oder Maske einsetzen.
struct ReceiptShape: Shape {
    static let toothWidth: CGFloat = 6
    static let toothHeight: CGFloat = 4

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let bottom = rect.maxY - ReceiptShape.toothHeight
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: bottom))
        var x = rect.maxX
        var down = true
        while x > rect.minX {
            let next = max(rect.minX, x - ReceiptShape.toothWidth / 2)
            path.addLine(to: CGPoint(x: next, y: down ? rect.maxY : bottom))
            down.toggle()
            x = next
        }
        path.addLine(to: CGPoint(x: rect.minX, y: bottom))
        path.closeSubpath()
        return path
    }
}

/// Weißes Papier mit feinem Schatten (Punkt 4: 1 pt, Blur 3, 6 %) und Zackenkante unten.
struct ReceiptPaper: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.bottom, ReceiptShape.toothHeight)
            .background(
                ReceiptShape()
                    .fill(Palette.paper)
                    .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
            )
    }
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
}

/// Abgleich-Zeile des Belegs: links was (SF Mono 12), Punktlinie, rechts das Ergebnis (≥ 13 pt halbfett, Punkt 3).
struct ReceiptLine: View {
    @ScaledMetric(relativeTo: .caption) private var monoSize: CGFloat = ReceiptFont.monoSize
    @ScaledMetric(relativeTo: .footnote) private var resultSize: CGFloat = ReceiptFont.resultSize
    @ScaledMetric(relativeTo: .footnote) private var detailSize: CGFloat = ReceiptFont.detailSize
    let label: String
    let value: String
    var valueColor: Color = Palette.ink
    var detail: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(label)
                    .font(.system(size: monoSize, design: .monospaced))
                    .foregroundStyle(Palette.ink)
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
}

/// Lauf 7 (D43): eine Legende für alle Personen, direkt unter der Zutatenliste. Zwei Codes: Fläche = steht drin,
/// gestrichelt = Spur oder möglich. Die Farbe sagt nur die Stärke der Allergie (Rot = meiden, Gelb = Vorsicht);
/// darum ist das gestrichelte Muster in der Legende neutral grau gezeichnet.
struct ReceiptLegend: View {
    @ScaledMetric(relativeTo: .footnote) private var size: CGFloat = ReceiptFont.detailSize

    /// Texte der Legende, für jede Person dieselben (vorher je nach Stärke „gelb = Spur“ oder „gestrichelt = Spur“).
    static let keys: [String] = ["bon.legend.contains", "bon.legend.trace", "bon.legend.color"]
    static let sampleWidth: CGFloat = 24
    static let sampleHeight: CGFloat = 14

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FlowLayout(spacing: 14) {
                item(filled: true, text: T("bon.legend.contains"))
                item(filled: false, text: T("bon.legend.trace"))
            }
            Text(T("bon.legend.color"))
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.system(size: size))
        .foregroundStyle(ReceiptFont.detailColor)
        .accessibilityElement(children: .combine)
    }

    private func item(filled: Bool, text: String) -> some View {
        HStack(spacing: 6) {
            sample(filled: filled)
            Text(text)
        }
    }

    private func sample(filled: Bool) -> some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: MarkFill.cornerRadius, style: .continuous)
                .fill(filled ? Palette.hitFill : Color.clear)
            if filled {
                Rectangle()
                    .fill(Palette.hitLine)
                    .frame(height: MarkFill.underlineWidth)
            } else {
                UnderlineShape()
                    .stroke(ReceiptFont.detailColor,
                            style: StrokeStyle(lineWidth: MarkFill.dashLineWidth, dash: MarkTone.dashPattern))
                    .frame(height: MarkFill.dashLineWidth)
            }
        }
        .frame(width: ReceiptLegend.sampleWidth, height: ReceiptLegend.sampleHeight)
        .accessibilityHidden(true)
    }
}

// Lauf 7 (K3-Rest): `VerdictDot` entfernt, er wurde nirgends benutzt (Listen zeigen das Urteil in `CheckRow`).

/// Auswahl, für wen gerade geprüft wird. Erscheint nur, wenn es mehr als eine Person gibt.
struct PersonPicker: View {
    @Environment(\.theme) private var theme
    let people: [Person]
    @Binding var activeID: String

    var body: some View {
        if people.count > 1 {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(people) { person in
                        let selected = person.id == Household.active(people, id: activeID).id
                        Button {
                            Haptics.tick()
                            activeID = person.id
                        } label: {
                            Text(person.name)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .foregroundStyle(selected ? theme.onAccent : Palette.ink)
                                .background(Capsule().fill(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Palette.paper)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("person.for", person.name))
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }
}

/// Stern für die Merkliste "passt für mich" der gerade gewählten Person.
struct FavoriteButton: View {
    @Environment(\.modelContext) private var context
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    @Bindable var check: Check

    var body: some View {
        let on = check.isFavorite(for: activeID)
        Button {
            Haptics.tick()
            check.toggleFavorite(for: activeID)
            try? context.save()
        } label: {
            Image(systemName: on ? "star.fill" : "star")
        }
        .accessibilityLabel(on ? T("favorite.remove") : T("favorite.add"))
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
