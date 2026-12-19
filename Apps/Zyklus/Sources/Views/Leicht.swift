import SwiftUI
import PhotoCore

// Bausteine des Stils „Calendula hell“ (entwuerfe/v3, Projektstandard Design 14.12.2026): weiße Karten mit Radius 20
// und sehr leichtem Schatten, feine Trennlinien, runde Auswahlfelder, Pillenknöpfe, das Zyklus-Band. Farben und
// Schriften nur aus `Palette` und `Typo` (Recipe.swift).

enum Leicht {
    /// Radius der Karten.
    static let radius: CGFloat = 20
    /// Innenabstand der Karten.
    static let padding: CGFloat = 20
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 16
    /// Freiraum am Ende jeder Seite mit Menüleiste, zusätzlich zum Platz für Leiste und Ausblendung (beide als
    /// Einlage, siehe `fadesAboveTabBar()`): letzte Karte und letzte Zeile enden sichtbar darüber (Blindtest v6, v16).
    static let pageBottom: CGFloat = 16
    /// Höhe der weichen Ausblendung am unteren Rand des sichtbaren Bereichs (über der Menüleiste).
    static let fadeHeight: CGFloat = 20
    /// Freier Streifen (voller, deckender Grund) zwischen dem ausgeblendeten Inhalt und der Menüleiste (Blindtest v11,
    /// v16, v21: der Strich über dem aktiven Reiter lag auf angeschnittenem Text und wirkte wie eine Durchstreichung).
    /// Mindestens 16 pt. Der Strich selbst sitzt im Kern an der Oberkante der Leiste und ist von der App aus nicht
    /// verschiebbar.
    static let barGap: CGFloat = 16
    /// So weit reicht der deckende Grund unter der Einlage nach unten weiter (Blindtest v22, F1). Der Kern hält unter
    /// jeder Seite `barHeight` frei; der Wert startet bei 72 pt, und `BarHeightKey.reduce` nimmt das Maximum mit diesem
    /// Startwert, darum bleibt er bei der klassischen Leiste ohne Knopf (gemessen ca. 50 pt) auf 72 pt. Die Einlage der
    /// App sitzt dadurch gut 20 pt über der Leiste, dazwischen lief der Inhalt scharf weiter (Fotos v22: Einlage endet
    /// bei ca. 740 pt, Leiste beginnt bei ca. 760 pt). Der Grund reicht deshalb nach unten bis unter die Leiste; dort
    /// deckt ihn die undurchsichtige Leiste ab. So schließt er in jedem Fall an die Leiste an, auch wenn der Kern die
    /// Höhe später genau misst oder die Leiste bei großer Schrift höher wird.
    static let underBar: CGFloat = 120
}

// MARK: Grund und Karten

extension View {
    /// Kühles Hellgrau als Hintergrund eines Bildschirms.
    func appBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }

    /// Scrollender Inhalt endet weich und sichtbar getrennt über der Menüleiste. Der Kern hält unter jeder Seite Platz
    /// für die Leiste frei (`safeAreaInset` in `TabShell`); diese zweite, innere Einlage sitzt direkt darüber: oben
    /// `Leicht.fadeHeight` Verlauf von durchsichtig zum Grund, darunter `Leicht.barGap` voller Grund. So steht nie Text
    /// direkt unter dem Strich des aktiven Reiters. Blindtest v16: Die frühere Maske wirkte nicht, weil der scrollende
    /// Bereich bis unter die Leiste reicht und die Ausblendung dort verdeckt lag. Blindtest v21: Auch die Einlage am
    /// ScrollView war auf den Fotos nicht zu sehen (Text lief bis an den Strich); vermutlich kam die Einlage des Kerns
    /// nicht durch den NavigationStack, und der Streifen lag hinter der Leiste. Darum jetzt außen am NavigationStack
    /// anbringen, direkt in der Kette mit der Einlage des Kerns. Die Einlage vergrößert zugleich den Scroll-Abstand am
    /// Listenende, die letzte Zeile bleibt erreichbar. Blindtest v22 (F1): Die Einlage war zu sehen, endete aber gut
    /// 20 pt über der Leiste (Lücke aus dem Kern, siehe `Leicht.underBar`); der deckende Grund reicht jetzt nach unten
    /// bis unter die Leiste. Nur eine überstehende Fläche, keine Messung.
    func fadesAboveTabBar() -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                LinearGradient(colors: [Palette.bg.opacity(0), Palette.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: Leicht.fadeHeight)
                Palette.bg
                    .frame(height: Leicht.barGap)
                    // Steht nach unten über (Hintergrund größer als die Ansicht, oben bündig): deckt die Lücke bis zur
                    // Leiste; unter der Leiste verdeckt sie die Leiste selbst.
                    .background(alignment: .top) {
                        Palette.bg.frame(height: Leicht.barGap + Leicht.underBar)
                    }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Weiße Karte: Radius 20, sehr leichter Schatten (hell) bzw. feine Kante (dunkel).
    func cardStyle(padding: CGFloat = Leicht.padding) -> some View {
        modifier(CardStyle(padding: padding))
    }
}

struct CardStyle: ViewModifier {
    var padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Leicht.radius, style: .continuous)
                    .fill(Palette.surface)
                    .shadow(color: Palette.shadow, radius: 8, x: 0, y: 4)
            }
            .overlay {
                RoundedRectangle(cornerRadius: Leicht.radius, style: .continuous)
                    .strokeBorder(Palette.cardEdge, lineWidth: 1)
            }
    }
}

/// Karte mit senkrecht gestapeltem Inhalt.
struct Card<Content: View>: View {
    var spacing: CGFloat
    var padding: CGFloat
    let content: Content

    init(spacing: CGFloat = 0, padding: CGFloat = Leicht.padding, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) { content }
            .cardStyle(padding: padding)
    }
}

/// Feine Trennlinie (#ECEDF0).
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Kartentitel links, optional ein Zusatz rechts (z. B. „geschätzt“ oder ein Textknopf).
struct CardHeader<Trailing: View>: View {
    let title: String
    let trailing: Trailing

    init(_ title: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title)
                .font(Typo.sheetTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            trailing
        }
    }
}

extension CardHeader where Trailing == EmptyView {
    init(_ title: String) {
        self.init(title) { EmptyView() }
    }
}

/// Titel eines Blatts in der Leiste oben, in der App-Titelschrift `Typo.sheetTitle` (SF Pro halbfett; Blindtest v9: eine Schrift-Linie).
/// Steht als `ToolbarItem(placement: .principal)`; `navigationTitle` bleibt für Bedienungshilfen gesetzt.
struct SheetTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Typo.sheetTitle)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleiner Pfeil nach rechts am Zeilenende.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(Palette.mute)
            .accessibilityHidden(true)
    }
}

/// Feines Linien-Symbol: eine Strichstärke, eine Größe (26 × 26 pt), immer Umriss und einfarbig (Blindtest v9: Umriss,
/// Umriss in Schwarz und gefülltes Männchen in Rot standen nebeneinander). Blindtest v22 (ein Symbolstil): Standardfarbe
/// Nebentext-Grau wie unter „Ich“, auch an den Überschriften beim Eintragen (vorher dort Tinte – las sich als zweiter
/// Stil). Gleiche Strichstärke `.light` überall, wo die App Zeilen-Symbole setzt.
struct LineIcon: View {
    let systemImage: String
    var color: Color = Palette.mute

    var body: some View {
        Image(systemName: systemImage)
            .symbolVariant(.none)
            .symbolRenderingMode(.monochrome)
            .font(.system(size: 19, weight: .light))
            .foregroundStyle(color)
            .frame(width: 26, height: 26)
            .accessibilityHidden(true)
    }
}

// MARK: Zeilen

/// Etikett links, Inhalt rechts. Passt das Etikett nicht in die Spalte (lange Wörter, große Schrift), steht es über
/// dem Inhalt. Erwartet genau zwei Unteransichten: Etikett und Inhalt.
struct LabelColumn: Layout {
    var labelWidth: CGFloat
    var spacing: CGFloat = 12
    var forceStack: Bool = false
    /// Höhe der ersten Inhaltszeile, an der das Etikett mittig steht.
    var firstLine: CGFloat = 44

    private func sideBySide(_ subviews: Subviews) -> Bool {
        guard !forceStack, subviews.count == 2 else { return false }
        let ideal = subviews[0].sizeThatFits(.unspecified)
        if ideal.width <= labelWidth { return true }
        // Zwei Zeilen sind in Ordnung, solange das Etikett nicht viel breiter als die Spalte ist.
        let wrapped = subviews[0].sizeThatFits(ProposedViewSize(width: labelWidth, height: nil))
        return ideal.width <= labelWidth * 1.8 && wrapped.height <= ideal.height * 2.2
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        guard subviews.count == 2 else { return CGSize(width: width, height: 0) }
        if sideBySide(subviews) {
            let contentWidth = max(0, width - labelWidth - spacing)
            let l = subviews[0].sizeThatFits(ProposedViewSize(width: labelWidth, height: nil))
            let c = subviews[1].sizeThatFits(ProposedViewSize(width: contentWidth, height: nil))
            return CGSize(width: width, height: max(l.height, c.height))
        }
        let l = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil))
        let c = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil))
        return CGSize(width: width, height: l.height + 4 + c.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        if sideBySide(subviews) {
            let contentWidth = max(0, bounds.width - labelWidth - spacing)
            let l = subviews[0].sizeThatFits(ProposedViewSize(width: labelWidth, height: nil))
            let c = subviews[1].sizeThatFits(ProposedViewSize(width: contentWidth, height: nil))
            let lineHeight = min(c.height, firstLine)
            let labelY = bounds.minY + max(0, (lineHeight - l.height) / 2)
            subviews[0].place(at: CGPoint(x: bounds.minX, y: labelY), proposal: ProposedViewSize(width: labelWidth, height: l.height))
            subviews[1].place(at: CGPoint(x: bounds.minX + labelWidth + spacing, y: bounds.minY),
                              proposal: ProposedViewSize(width: contentWidth, height: c.height))
        } else {
            let l = subviews[0].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            let c = subviews[1].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            subviews[0].place(at: CGPoint(x: bounds.minX, y: bounds.minY), proposal: ProposedViewSize(width: bounds.width, height: l.height))
            subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + l.height + 4),
                              proposal: ProposedViewSize(width: bounds.width, height: c.height))
        }
    }
}

/// Zeile in einer Karte: Etikett links (grau), Inhalt rechts, feine Linie darunter (abschaltbar für die letzte Zeile).
struct RuledRow<Content: View>: View {
    let label: String
    var showsLine: Bool
    let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var labelWidth: CGFloat = 104

    init(_ label: String, showsLine: Bool = true, @ViewBuilder content: () -> Content) {
        self.label = label
        self.showsLine = showsLine
        self.content = content()
    }

    var body: some View {
        LabelColumn(labelWidth: labelWidth, forceStack: typeSize.isAccessibilitySize) {
            Text(label)
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 6) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { if showsLine { Hairline() } }
    }
}

/// Zeile „Symbol · Titel (· Zusatz) ………… Wert ›“ (mindestens 48 pt hoch, ganze Zeile antippbar).
struct MeRowLabel: View {
    let title: String
    let value: String?
    var detail: String? = nil
    var systemImage: String? = nil
    var color: Color = Palette.ink
    var iconColor: Color = Palette.mute
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 14) {
            if let systemImage { LineIcon(systemImage: systemImage, color: iconColor) }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typo.body)
                    .foregroundStyle(color)
                    .multilineTextAlignment(.leading)
                if let detail {
                    Text(detail)
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                Text(verbatim: value).font(Typo.body).foregroundStyle(Palette.mute).multilineTextAlignment(.trailing)
            }
            if chevron { Chevron() }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Textknopf (mindestens 44 pt hoch), optional mit Pfeil.
struct LineButtonLabel: View {
    let title: String
    var color: Color = Palette.coralText
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 6) {
            Text(title).font(Typo.bodyStrong).foregroundStyle(color).multilineTextAlignment(.leading)
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(color)
                    .accessibilityHidden(true)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }
}

// MARK: Bedienelemente

/// Farbton einer Gruppe im Eintragen-Blatt. Gewählte Auswahlfelder sind getönt (deutliche helle Fläche, farbiger Rand
/// 2 pt, dunkle farbige Schrift halbfett), nicht voll gefüllt: Blindtest v10 – voll gefüllte Farbe sah aus wie ein
/// Aktionsknopf („Mein Ziel“). Blindtest v11: die blasse Tönung #FDF0E4 (1,1:1 zu Weiß) war kaum von ungewählt zu
/// unterscheiden, jetzt #FCE1BE (v12 gelblicher, vorher #FADCC2) bzw. #D6E7FB. Die Gruppen-Symbole sind alle gleich (Tinte, `LineIcon`, Blindtest v9).
/// Nur zwei Töne: Koralle, Himmelblau für Fruchtbares.
enum GroupTone {
    case coral, teal, neutral

    /// Fläche eines gewählten Felds.
    var tint: Color {
        switch self {
        case .coral, .neutral: return Palette.coralSelect
        case .teal: return Palette.fertileSelect
        }
    }

    /// Schrift auf `tint` (Koralle hell 5,1:1, dunkel 6,7:1; Himmelblau hell 5,0:1, dunkel 6,3:1, siehe `Palette`).
    var text: Color {
        switch self {
        case .coral, .neutral: return Palette.coralSelectText
        case .teal: return Palette.fertileText
        }
    }

    /// Rand eines gewählten Felds.
    var border: Color {
        switch self {
        case .coral, .neutral: return Palette.coral
        case .teal: return Palette.fertile
        }
    }
}

/// Rundes Auswahlfeld (Kapsel, mindestens 44 pt hoch), ohne Rand (Blindtest v22, Maßnahme 2): ungewählt ruhige helle
/// Fläche `fill` (Standard `Palette.chipFill`, auf heller Fläche wie der Kinderwunsch-Karte Weiß), gewählt getönt im Ton
/// der Gruppe (Koralle #FBD9D5 mit Schrift #A8322A 5,1:1), halbfett und mit Haken – Auswahl ist also auch ohne Farbe
/// erkennbar. Vorher grauer Rand ungewählt und Koralle-Rand 2 pt gewählt (Blindtest v22: „nur Fläche oder nur Rand“). Keine Symbole vor dem Wort (Blindtest v13: Stimmungen mit
/// Wetter-Bildchen, Beschwerden ohne – uneinheitlich; Bildzeichen trägt nur die Blutungsstärke als Tropfen-Stufe).
/// `fills`: so breit wie möglich (zwei gleich breite Felder nebeneinander als Umschalter).
/// `singleLine`: Umschalter mit genau einer Zeile und ohne Haken (beide Felder gleich hoch, Blindtest v7 „Mein Ziel“);
/// gewählt mit 1,5 pt Koralle-Rand statt Haken (Blindtest v24: nicht nur an der Farbe erkennbar).
/// Passen beide nicht nebeneinander, stellt „Ich“ sie untereinander (`ViewThatFits`), ohne die Schrift zu verkleinern.
struct ChoiceChip: View {
    let title: String
    let isOn: Bool
    var tone: GroupTone = .neutral
    var fills: Bool = false
    var singleLine: Bool = false
    /// Fläche im ungewählten Zustand.
    var fill: Color = Palette.chipFill
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isOn, !singleLine {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .accessibilityHidden(true)
                }
                if singleLine {
                    Text(title)
                        .font(isOn ? Typo.bodyStrong : Typo.body)
                        .lineLimit(1)
                        // Ohne minimumScaleFactor: damit blieb „Ich“ im Fotolauf 14 leer (Verdacht Layout-Schleife).
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(title)
                        .font(isOn ? Typo.bodyStrong : Typo.body)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .foregroundStyle(isOn ? tone.text : Palette.ink)
            .padding(.horizontal, singleLine ? 12 : 18)
            .padding(.vertical, 8)
            .frame(maxWidth: fills ? .infinity : nil)
            .frame(minWidth: 44, minHeight: 46)
            .background(isOn ? tone.tint : fill, in: Capsule())
            // Blindtest v24 (F5, „Ich“): Der Umschalter ohne Haken war nur an der Farbe erkennbar. Gewählt jetzt zusätzlich
            // mit 1,5 pt Rand im Ton der Gruppe (Koralle #F2655A; Rand an Weiß 3,1:1, also als Kontur ≥ 3:1 sichtbar).
            // Der Rand liegt innen (`strokeBorder`), ändert also weder Breite noch Höhe. Schrift #A8322A auf #FBD9D5
            // 5,1:1, dunkel #FF9A90 auf #4A2220 6,7:1.
            .overlay(Capsule().strokeBorder(isOn && singleLine ? tone.border : Color.clear, lineWidth: 1.5))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// „nein“ einer Frage („keine Blutung“, „nichts davon“, „kein Ausfluss“) als echte, aber zurückhaltende Kapsel am Ende
/// der Gruppe (Blindtest v12: der kleine graue Kreis-Knopf war deutlich schwächer als die Felder und leicht zu übersehen;
/// v11: als gleiche Kapsel zwischen den Merkmalen sah es aus wie ein Merkmal). Gleiche Form und Höhe wie `ChoiceChip`,
/// aber gestrichelter Rand in Nebentext-Grau und Schrift in Nebentext-Grau (#6B7280 auf Weiß 4,8:1, dunkel 6,2:1), ohne
/// Fläche – bleibt damit neben den randlosen Feldern (Blindtest v22) die zurückhaltende Text-Kapsel.
/// Gewählt wie jedes Feld: getönt ohne Rand, halbfett und mit Haken.
struct NoneChip: View {
    let title: String
    let isOn: Bool
    var tone: GroupTone = .neutral
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(isOn ? Typo.bodyStrong : Typo.body)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isOn ? tone.text : Palette.mute)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 46)
            .background(isOn ? tone.tint : Color.clear, in: Capsule())
            .overlay(
                Capsule().strokeBorder(isOn ? Color.clear : Palette.mute.opacity(0.7),
                                       style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Großer Knopf in Pillenform: Koralle (Hauptknopf, einzige Handlungsfarbe), schlank oder ruhig (weiß mit feinem Rand).
/// Deaktiviert bleibt die Schrift lesbar: ruhige Fläche mit Nebentext statt verblasster Koralle.
/// `slim` (Prüfung Zugang 2, 19.12.; DESIGN_STANDARD §1 „ein klarer Hauptknopf (schwarz oder Akzentfarbe, Pillenform)“):
/// „+ Eintragen“ auf Heute und im Kalender als schlanke, ganz gefüllte Pille in Koralle, so breit wie ihr Text und mittig,
/// 48 pt hoch. Vorher über die ganze Breite getönt mit Rand: wirkte schwer und stand als zweiter gleich starker Block
/// neben dem Bogen. Schrift wie beim Hauptknopf (`onAction`, hell Weiß 4,52:1, dunkel fast Schwarz 6,4:1; Blindtest v19
/// las im Dunkelfoto „Weiß auf #F1675A“ – die Bildpunkte der Schrift sind dort fast schwarz, um #010000–#0D0000).
struct PillButtonStyle: ButtonStyle {
    enum Kind { case coral, slim, quiet }
    var kind: Kind = .coral
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.bodyStrong)
            .multilineTextAlignment(.center)
            .foregroundStyle(foreground)
            .padding(.horizontal, kind == .slim ? 22 : 24)
            .padding(.vertical, 10)
            .frame(maxWidth: kind == .slim ? CGFloat?.none : CGFloat.infinity, minHeight: kind == .slim ? 48 : 56)
            .background(background, in: Capsule())
            .overlay(Capsule().strokeBorder(border, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
            // Schlanke Pille mittig in der Spalte (die Seiten stehen sonst links bündig).
            .frame(maxWidth: .infinity)
    }

    private var foreground: Color {
        guard isEnabled else { return Palette.mute }
        switch kind {
        case .coral, .slim: return Palette.onAction
        case .quiet: return Palette.ink
        }
    }

    private var background: Color {
        guard isEnabled else { return Palette.inset }
        switch kind {
        case .coral, .slim: return Palette.action
        case .quiet: return Palette.surface
        }
    }

    private var border: Color {
        guard isEnabled else { return Palette.line }
        switch kind {
        case .coral, .slim: return Color.clear
        case .quiet: return Palette.line
        }
    }
}

/// Runder Knopf mit Pfeil (Monatswechsel, Tag vor/zurück), 44 pt.
struct RoundIconButton: View {
    let systemImage: String
    let label: String
    var fill: Color = Palette.surface
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(fill, in: Circle())
                .shadow(color: Palette.shadow, radius: 6, x: 0, y: 2)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Punkte für Häufigkeiten („●●●●○○“ = in 4 von 6 Zyklen).
struct DotMeter: View {
    let count: Int
    let total: Int

    var body: some View {
        let n = min(max(total, 0), 12)
        HStack(spacing: 4) {
            ForEach(0..<n, id: \.self) { i in
                Circle()
                    .fill(i < count ? Palette.coral : Color.clear)
                    .overlay(Circle().strokeBorder(Palette.coral, lineWidth: 1.2))
                    .frame(width: 9, height: 9)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: Streifen und Raute

/// Schräge Streifen (= erwartet, geschätzt). Nur im Zyklus-Band, im Kalender und in der Legende.
struct Stripes: View {
    var color: Color
    var spacing: CGFloat = 4
    var lineWidth: CGFloat = 1.3

    var body: some View {
        Canvas { context, size in
            Stripes.draw(in: context, clip: Path(CGRect(origin: .zero, size: size)), rect: CGRect(origin: .zero, size: size),
                         color: color, spacing: spacing, lineWidth: lineWidth)
        }
        .accessibilityHidden(true)
    }

    static func draw(in context: GraphicsContext, clip: Path, rect: CGRect, color: Color, spacing: CGFloat = 4, lineWidth: CGFloat = 1.3) {
        guard rect.width > 0, rect.height > 0 else { return }
        context.drawLayer { layer in
            layer.clip(to: clip)
            var path = Path()
            var x = rect.minX - rect.height
            while x < rect.maxX {
                path.move(to: CGPoint(x: x, y: rect.maxY))
                path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
                x += spacing
            }
            layer.stroke(path, with: .color(color), lineWidth: lineWidth)
        }
    }
}

/// Raute (Eisprung, geschätzt).
struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

/// Punktlinie (= möglicher Beginn der Periode, Blindtest v10: deutlich anders als die zwei Streifen-Arten vorher).
struct DotLine: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + 2, y: rect.midY))
        p.addLine(to: CGPoint(x: max(rect.minX + 2, rect.maxX - 2), y: rect.midY))
        return p
    }

    /// Strich der Punktlinie: runde Punkte im Abstand von 5 pt.
    static let style = StrokeStyle(lineWidth: 3, lineCap: .round, dash: [0.1, 5])
}

// MARK: Markenzeichen Ringelblume

/// Blütenblätter der Ringelblume (Calendula): `count` schmale, ovale Blätter strahlenförmig um die Mitte, flach, ohne
/// Verlauf. Blatt (Ellipse) von `inner` bis `outer` des Radius, größte Breite `width` des Radius; `turn` dreht den Kranz
/// um einen Bruchteil des Blattabstands (0,5 = genau zwischen die Blätter des anderen Kranzes). Gleiche Maße wie im
/// App-Symbol (icon_motif.py) und im Begrüßungsbild (bild/begruessung.py).
struct CalendulaPetals: Shape {
    var count: Int = 14
    var inner: CGFloat = 0.34
    var outer: CGFloat = 1
    var width: CGFloat = 0.16
    var turn: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        let w = radius * width
        let r0 = radius * inner, r1 = radius * outer
        // Ein Blatt senkrecht nach oben (Mitte = Nullpunkt), dann je Blatt gedreht und in die Mitte verschoben.
        let petal = Path(ellipseIn: CGRect(x: -w / 2, y: -r1, width: w, height: r1 - r0))
        var path = Path()
        let n = max(count, 1)
        for i in 0..<n {
            let angle = (CGFloat(i) + turn) * 2 * CGFloat.pi / CGFloat(n)
            let t = CGAffineTransform(translationX: rect.midX, y: rect.midY).rotated(by: angle)
            path.addPath(petal, transform: t)
        }
        return path
    }
}

/// Markenzeichen: flache Ringelblume in Koralle, zweifarbig und fein (Prüfung Zugang 2, 19.12.: die alte Blume mit
/// breiten orangen Blättern und dicker brauner Mitte wirkte wie Sonnenblumen-Clipart). Außen 14 schmale Blätter in
/// `coral`, dazwischen 14 kürzere in heller Koralle (`bloomInner`), in der Mitte nur ein kleiner Punkt in dunkler
/// Koralle (`bloomCore`, 15 % des Durchmessers statt 36 %). Nur Schmuck, für VoiceOver verborgen.
struct CalendulaMark: View {
    var size: CGFloat = 28

    var body: some View {
        ZStack {
            CalendulaPetals().fill(Palette.coral)
            CalendulaPetals(inner: 0.20, outer: 0.58, width: 0.13, turn: 0.5).fill(Palette.bloomInner)
            Circle()
                .fill(Palette.bloomCore)
                .frame(width: size * 0.15, height: size * 0.15)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: Zyklus-Band

/// Ein Zyklus als feines Band (Kalender: Zyklus des gewählten Tages). Formen statt nur Farben: gefüllter Balken =
/// Periode (eingetragen), gestreifter Balken mit Rand = erwartet, himmelblaue Linie = fruchtbar (geschätzt), Raute =
/// Eisprung (geschätzt, dunkles Himmelblau), gefüllter Kreis in Tinte = heute (wie im Kalender und auf dem Bogen). Alle Tage 1-basiert. Beschriftungen überlappen nie (wer keinen Platz
/// hat, entfällt).
struct CycleRibbon: View {
    let days: Int
    let periodDays: Int
    let today: Int?
    let fertile: ClosedRange<Int>?
    let ovulation: Int?
    let nextPeriod: ClosedRange<Int>?
    /// Möglicher früherer Beginn, Tage vor dem erwarteten Tag (Punktlinie auf der Höhe des Balkens, endet vor dem
    /// gestreiften Balken wie im Kalender, Blindtest v13).
    var possible: ClosedRange<Int>? = nil
    let startLabel: String
    /// Beschriftung unter den fruchtbaren Tagen (Himmelblau).
    let ovulationLabel: String?
    /// Beschriftung am Ende: mit `nextPeriod` am Anfang des gestreiften Balkens („ca. 24. Dez.“, Blindtest v10: stand
    /// vorher rechtsbündig unter dem Balken-Ende), sonst rechts am Ende (letzter Tag eines abgeschlossenen Zyklus).
    let endLabel: String?
    /// Wort über dem Heute-Kreis („heute“).
    let todayLabel: String
    /// Datum unter dem Heute-Kreis.
    var todayDateLabel: String? = nil
    /// false: Die Marke zeigt einen anderen gewählten Tag (Kalender) und sieht aus wie der gewählte Tag im Raster
    /// (getönter Kreis mit Koralle-Rand), nicht wie heute.
    var markerIsToday: Bool = true
    @ScaledMetric(relativeTo: .footnote) private var labelLine: CGFloat = 18

    var body: some View {
        Canvas { context, size in
            draw(context, size: size)
        }
        .frame(height: labelLine * 2 + 46)
        .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, size: CGSize) {
        let n = max(days, 1)
        let width = size.width
        let unit = width / CGFloat(n)
        // Wort über dem Heute-Kreis vorab messen: das Band liegt 18 pt unter dem Wort (Blindtest v4, Kalender).
        let todayText = context.resolve(Text(todayLabel).font(Typo.kicker).foregroundColor(Palette.ink))
        let todaySize = todayLabel.isEmpty ? CGSize.zero : todayText.measure(in: CGSize(width: size.width, height: labelLine * 2))
        let top = max(labelLine, todaySize.height) + 6
        let barY = top + 12
        let barHeight: CGFloat = 12
        func left(_ d: Int) -> CGFloat { CGFloat(d - 1) * unit }
        func center(_ d: Int) -> CGFloat { (CGFloat(d) - 0.5) * unit }
        func bar(_ range: ClosedRange<Int>) -> CGRect {
            let lo = min(max(range.lowerBound, 1), n), hi = min(max(range.upperBound, lo), n)
            return CGRect(x: left(lo), y: barY - barHeight / 2, width: CGFloat(hi - lo + 1) * unit, height: barHeight)
        }

        // Spur
        var track = Path()
        track.move(to: CGPoint(x: 0, y: barY))
        track.addLine(to: CGPoint(x: width, y: barY))
        context.stroke(track, with: .color(Palette.track), style: StrokeStyle(lineWidth: 2, lineCap: .round))

        if periodDays > 0 {
            let r = bar(1...periodDays)
            context.fill(Path(roundedRect: r, cornerRadius: barHeight / 2), with: .color(Palette.coral))
        }
        if let fertile {
            let r = bar(fertile)
            var line = Path()
            line.move(to: CGPoint(x: r.minX + 2, y: barY))
            line.addLine(to: CGPoint(x: r.maxX - 2, y: barY))
            context.stroke(line, with: .color(Palette.fertile), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
        if let nextPeriod {
            let r = bar(nextPeriod).insetBy(dx: 1, dy: 0.75)
            let shape = Path(roundedRect: r, cornerRadius: r.height / 2)
            Stripes.draw(in: context, clip: shape, rect: r, color: Palette.coral, spacing: 4, lineWidth: 1.4)
            context.stroke(shape, with: .color(Palette.coral), lineWidth: 1.5)
        }
        if let possible {
            // Auf der Höhe des Balkens, vor dem gestreiften Balken (wie im Kalender): kein zweites Zeichen darunter.
            let r = bar(possible)
            let line = CGRect(x: r.minX, y: barY - 2, width: r.width, height: 4)
            context.stroke(DotLine().path(in: line), with: .color(Palette.coral), style: DotLine.style)
        }
        if let ovulation, ovulation >= 1, ovulation <= n {
            let c = center(ovulation)
            let diamond = Diamond().path(in: CGRect(x: c - 7, y: barY - 7, width: 14, height: 14))
            context.fill(diamond, with: .color(Palette.ovulation))
            context.stroke(diamond, with: .color(Palette.surface), lineWidth: 1.5)
        }

        // Heute: gefüllter Kreis in Tinte auf dem Band mit Hof in Kartenfarbe, Wort darüber (Blindtest v14: ein Zeichen
        // für heute wie im Kalender und auf dem Bogen; vorher ein senkrechter Strich).
        var todayX: CGFloat?
        if let today, today >= 1 {
            let x = center(min(today, n))
            todayX = x
            context.fill(Path(ellipseIn: CGRect(x: x - 9, y: barY - 9, width: 18, height: 18)), with: .color(Palette.surface))
            let dot = Path(ellipseIn: CGRect(x: x - 6, y: barY - 6, width: 12, height: 12))
            if markerIsToday {
                context.fill(dot, with: .color(Palette.ink))
            } else {
                context.fill(dot, with: .color(Palette.coralTint))
                context.stroke(dot, with: .color(Palette.coral), lineWidth: 1.5)
            }
            if !todayLabel.isEmpty {
                let lx = min(max(x - todaySize.width / 2, 0), max(0, width - todaySize.width))
                context.draw(todayText, at: CGPoint(x: lx, y: 0), anchor: .topLeading)
            }
        }

        // Beschriftungen darunter: Beginn, Ende, Heute-Datum, fruchtbar – in dieser Rangfolge, ohne Überlappung.
        let labelY = barY + 16
        var placed: [CGRect] = []
        func place(_ string: String?, at x: CGFloat, anchor: UnitPoint, color: Color) {
            guard let string, !string.isEmpty else { return }
            let t = context.resolve(Text(string).font(Typo.note).foregroundColor(color))
            let s = t.measure(in: CGSize(width: width, height: labelLine * 2))
            var minX = x - s.width * anchor.x
            minX = min(max(minX, 0), max(0, width - s.width))
            let rect = CGRect(x: minX, y: labelY, width: s.width, height: s.height)
            guard !placed.contains(where: { $0.insetBy(dx: -6, dy: 0).intersects(rect) }) else { return }
            placed.append(rect)
            context.draw(t, at: CGPoint(x: minX, y: labelY), anchor: .topLeading)
        }
        place(startLabel, at: 0, anchor: .leading, color: Palette.mute)
        if let nextPeriod {
            place(endLabel, at: bar(nextPeriod).minX, anchor: .leading, color: Palette.mute)
        } else {
            place(endLabel, at: width, anchor: .trailing, color: Palette.mute)
        }
        if let todayX { place(todayDateLabel, at: todayX, anchor: .center, color: Palette.mute) }
        if let fertile {
            let r = bar(fertile)
            place(ovulationLabel, at: r.midX, anchor: .center, color: Palette.fertileText)
        }
    }
}

/// Legende unter Band und Kalender. Jede Art hat eine eigene Form (gefüllt, Punktlinie, gestreift mit Rand, schmales
/// Band, Raute, Punkt),
/// damit sie auch ohne Farbe unterscheidbar ist.
struct LegendItem: View {
    /// `forecastEarly`: Vorausberechnung mit „früher möglich“ davor, `fertileOvulation`: fruchtbar mit Eisprung – je ein
    /// Eintrag mit beiden Zeichen (Blindtest v15: Legende kürzer).
    enum Kind { case period, possible, forecast, forecastEarly, fertile, fertileOvulation, ovulation, entry }
    let kind: Kind
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            LegendSwatch(kind: kind)
            Text(title).font(Typo.note).foregroundStyle(Palette.mute)
        }
    }
}

/// Nur das Zeichen der Legende (18 × 10 pt, zusammengesetzte Zeichen 30 × 10 pt).
struct LegendSwatch: View {
    let kind: LegendItem.Kind

    var body: some View {
        swatch
            .frame(width: kind == .forecastEarly || kind == .fertileOvulation ? 30 : 18, height: 10)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var swatch: some View {
        switch kind {
        case .forecastEarly:
            // Punkte, dann Streifen – wie im Kalender: früher möglich, mündet in die vorausberechnete Periode.
            HStack(spacing: 2) {
                DotLine().stroke(Palette.coral, style: DotLine.style).frame(width: 10, height: 4)
                Stripes(color: Palette.coral, spacing: 3, lineWidth: 1)
                    .clipShape(Capsule())
                    .overlay(Capsule().strokeBorder(Palette.coral, lineWidth: 1.2))
                    .frame(width: 18, height: 9)
            }
        case .fertileOvulation:
            // Band mit Raute, wie im Kalender am Eisprung-Tag.
            ZStack {
                Capsule().fill(Palette.fertile).frame(height: 5)
                Diamond().fill(Palette.ovulation)
                    .overlay(Diamond().stroke(Palette.bg, lineWidth: 1))
                    .frame(width: 10, height: 10)
            }
        case .period:
            Capsule().fill(Palette.coral).frame(height: 8)
        case .possible:
            // Möglicher Beginn (Spanne vor dem erwarteten Tag): Punktlinie statt blasser Streifen (Blindtest v10: zwei
            // Streifen-Arten waren auf dem Handy kaum zu unterscheiden).
            DotLine().stroke(Palette.coral, style: DotLine.style)
        case .forecast:
            Stripes(color: Palette.coral, spacing: 3, lineWidth: 1)
                .clipShape(Capsule())
                .overlay(Capsule().strokeBorder(Palette.coral, lineWidth: 1.2))
                .frame(height: 9)
        case .fertile:
            // Schmales himmelblaues Band wie im Kalender und auf der Zeitleiste (alle Zeiträume als Band, Blindtest v7).
            Capsule().fill(Palette.fertile).frame(height: 5)
        case .ovulation:
            Diamond().fill(Palette.ovulation).frame(width: 10, height: 10)
        case .entry:
            Circle().fill(Palette.mute).frame(width: 7, height: 7)
        }
    }
}

// MARK: Zyklus-Bogen

/// Der laufende Zyklus als Bogen (Markenzeichen auf „Heute“, Blindtest 15.12.2026): ein Halbkreis von Tag 1 (links
/// unten) bis zum Ende des Zyklus (rechts unten, Blindtest v7; mit `endCap` rundes hohles Ende = nächste Periode), kein
/// voller Ring. Ohne `endCap` kann `nextPeriod` als hohles Stück auf dem Bogen liegen. Periode (eingetragen) Koralle,
/// fruchtbare Tage Himmelblau, Eisprung als blaue Raute (wie im Kalender und im Begrüßungsbild), erwartete Periode als
/// hohles Stück mit Koralle-Rand (dieselben Tage wie im Kalender). Heute ist ein gefüllter Kreis in Tinte auf einem Hof
/// in Kartenfarbe wie der Heute-Kreis im Kalender (Blindtest v14: vorher Punkt mit Ring, zwei Zeichen für heute), das
/// Wort „heute“ außen mit Luft daneben (Blindtest v11: der Strich quer über den Bogen wirkte wie ein Fremdstrich). Drei
/// Zeichen, drei Formen: gefüllter Kreis = heute, Raute = Eisprung, hohler Koralle-Ring = nächste Periode. Die Spanne des Beginns (z. B. 23.–25.) steht
/// nur als Text unter dem Bogen (Blindtest v13: Ring plus drei Pünktchen daneben war rätselhaft).
/// Beschriftet direkt an der Grafik statt mit Legende; in der Mitte
/// „Tag 24 · von ca. 29“. Beschriftungen überlappen nie (wer keinen Platz hat, entfällt). Alle Tage 1-basiert.
struct CycleArc: View {
    let days: Int
    let periodDays: Int
    let today: Int?
    let fertile: ClosedRange<Int>?
    let ovulation: Int?
    let nextPeriod: ClosedRange<Int>?
    var periodLabel: String? = nil
    var fertileLabel: String? = nil
    var ovulationLabel: String? = nil
    var nextLabel: String? = nil
    /// Wort am Heute-Kreis („heute“).
    var todayLabel: String? = nil
    var centerTop: String? = nil
    var centerNumber: String? = nil
    var centerBottom: String? = nil
    /// Rundes, hohles Ende mit Koralle-Rand am rechten Bogenende: Hier beginnt die nächste Periode. Der Bogen ist dann
    /// genau ein Zyklus (Tag 1 bis Ø-Länge), damit „heute“ bei Tag/Länge steht (24/29 = 83 %, Blindtest v7).
    var endCap: Bool = false
    @ScaledMetric(relativeTo: .footnote) private var labelLine: CGFloat = 18
    /// Höhe des Mitteltexts (Zahl und Zusatz), wächst mit der Schriftgröße.
    @ScaledMetric(relativeTo: .largeTitle) private var centerHeight: CGFloat = 86
    /// Höhe der optionalen Zeile über der Zahl.
    @ScaledMetric(relativeTo: .subheadline) private var centerTopLine: CGFloat = 22

    private static let lineWidth: CGFloat = 14

    private var bottomReserve: CGFloat { labelLine + 14 }

    var body: some View {
        Canvas { context, size in
            draw(context, size: size)
        }
        .frame(height: 170 + labelLine * 2)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            VStack(spacing: 0) {
                if let centerTop {
                    Text(centerTop)
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                }
                if let centerNumber {
                    Text(verbatim: centerNumber)
                        .font(Typo.arcNumber)
                        .foregroundStyle(Palette.ink)
                        .monospacedDigit()
                }
                if let centerBottom {
                    Text(centerBottom)
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: 160)
            .padding(.bottom, bottomReserve + 2)
        }
    }

    private func draw(_ context: GraphicsContext, size: CGSize) {
        let n = max(days, 1)
        let lw = Self.lineWidth
        let cy = size.height - bottomReserve
        let cx = size.width / 2
        // Seitlich Platz für „heute“ außen am Punkt (Blindtest v13: Marke und Wort klebten rechts am Kartenrand). Bei
        // 24/29 liegt das Wort etwa 0,86 × (r + 20) + 35 pt rechts der Mitte; mit 33 pt Rand bleibt es auf einer 320 pt
        // breiten Karte ganz innerhalb (vorher 16 pt, das Wort wurde an den Rand geschoben). Der Bogen wird dafür
        // etwa 10 pt kleiner (Halbmesser 127 statt 137 pt).
        let sideRoom = lw / 2 + 26
        let r = max(20, min(size.width / 2 - sideRoom, cy - labelLine - 12 - lw / 2))

        /// Punkt auf dem Bogen: t = 0 links unten, 0,5 oben, 1 rechts unten.
        func point(_ t: CGFloat, _ radius: CGFloat) -> CGPoint {
            let a = Double.pi * (1 + Double(min(max(t, 0), 1)))
            return CGPoint(x: cx + radius * CGFloat(cos(a)), y: cy + radius * CGFloat(sin(a)))
        }
        func arc(_ t0: CGFloat, _ t1: CGFloat, radius: CGFloat? = nil) -> Path {
            var path = Path()
            let steps = max(2, Int((t1 - t0) * 160))
            for i in 0...steps {
                let p = point(t0 + (t1 - t0) * CGFloat(i) / CGFloat(steps), radius ?? r)
                if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
            }
            return path
        }
        /// Anteil am Bogen für die Tage `range`, mit kleinem Abstand an den Enden.
        func span(_ range: ClosedRange<Int>) -> (CGFloat, CGFloat) {
            let lo = min(max(range.lowerBound, 1), n), hi = min(max(range.upperBound, lo), n)
            let gap: CGFloat = 0.006
            let t0 = CGFloat(lo - 1) / CGFloat(n) + gap
            let t1 = CGFloat(hi) / CGFloat(n) - gap
            return (t0, max(t1, t0 + 0.001))
        }
        func middle(_ d: Int) -> CGFloat { (CGFloat(min(max(d, 1), n)) - 0.5) / CGFloat(n) }
        let stroke = StrokeStyle(lineWidth: lw, lineCap: .round)

        context.stroke(arc(0, 1), with: .color(Palette.track), style: stroke)
        if let nextPeriod {
            // Erwartet: hohles Stück mit Koralle-Rand (wie das umrandete Band im Kalender). Keine halbdurchsichtige
            // Fläche, die im Dunkeln schlammbraun wurde (Blindtest v6).
            let s = span(nextPeriod)
            let segment = arc(s.0, s.1)
            context.stroke(segment, with: .color(Palette.coral), style: stroke)
            context.stroke(segment, with: .color(Palette.surface), style: StrokeStyle(lineWidth: lw - 4, lineCap: .round))
        }
        if let fertile {
            let s = span(fertile)
            context.stroke(arc(s.0, s.1), with: .color(Palette.fertile), style: stroke)
        }
        if periodDays > 0 {
            let s = span(1...periodDays)
            context.stroke(arc(s.0, s.1), with: .color(Palette.coral), style: stroke)
        }
        if let ovulation, ovulation >= 1, ovulation <= n {
            // Raute wie im Kalender, in der Legende und im Begrüßungsbild (Blindtest v9: vorher hier ein Punkt).
            let p = point(middle(ovulation), r)
            let diamond = Diamond().path(in: CGRect(x: p.x - 8, y: p.y - 8, width: 16, height: 16))
            context.stroke(diamond, with: .color(Palette.surface), lineWidth: 4)
            context.fill(diamond, with: .color(Palette.ovulation))
        }
        if endCap {
            // Hohles rundes Ende (wie die erwartete Periode im Kalender: Koralle-Rand, innen Kartenfarbe), ohne weiteres
            // Zeichen daneben (Blindtest v13).
            let p = point(1, r)
            let d = lw + 4
            context.fill(Path(ellipseIn: CGRect(x: p.x - d / 2, y: p.y - d / 2, width: d, height: d)), with: .color(Palette.coral))
            context.fill(Path(ellipseIn: CGRect(x: p.x - d / 2 + 2.5, y: p.y - d / 2 + 2.5, width: d - 5, height: d - 5)),
                         with: .color(Palette.surface))
        }
        // Heute: gefüllter Kreis in Tinte genau bei Tag/Länge (Tag 24 von 29 = 24/29 des Bogens), auf einem Hof in
        // Kartenfarbe, damit er sich von Bogen, Raute und Punkten abhebt. Dieselbe Form wie der Heute-Kreis im Kalender
        // und der Reiter „Heute“ (Blindtest v14: vorher Punkt mit Ring). Hof 24 pt, Kreis 16 pt (größer als die Bogenbreite
        // 14 pt, damit er nicht wie ein Stück Bogen wirkt); dunkel ist Tinte fast weiß, der Hof fast schwarz.
        var todayT: CGFloat?
        if let today, today >= 1 {
            let t = CGFloat(min(today, n)) / CGFloat(n)
            todayT = t
            let p = point(t, r)
            func circle(_ d: CGFloat) -> Path { Path(ellipseIn: CGRect(x: p.x - d / 2, y: p.y - d / 2, width: d, height: d)) }
            context.fill(circle(24), with: .color(Palette.surface))
            context.fill(circle(16), with: .color(Palette.ink))
        }

        // Beschriftungen: Mitteltext freihalten, dann Periode und nächste Periode unter den Enden, fruchtbar außen,
        // Eisprung innen am Punkt.
        // Freifläche für den Mitteltext plus 12 pt Luft nach oben, damit „Eisprung“ nicht an der Zahl klebt.
        let reserved = centerHeight + (centerTop == nil ? 0 : centerTopLine) + 12
        var placed: [CGRect] = [CGRect(x: cx - 80, y: cy - reserved, width: 160, height: reserved)]
        /// Setzt die Beschriftung, wenn sie frei ist; `avoiding` ist eine Fläche, die sie nicht berühren darf (Hof des
        /// Heute-Kreises). Gibt zurück, ob sie gesetzt wurde.
        @discardableResult
        func place(_ string: String?, at p: CGPoint, anchor: UnitPoint, color: Color, font: Font = Typo.note,
                   avoiding: CGRect? = nil) -> Bool {
            guard let string, !string.isEmpty else { return false }
            let t = context.resolve(Text(string).font(font).foregroundColor(color))
            let s = t.measure(in: CGSize(width: size.width / 2, height: labelLine * 2))
            let minX = min(max(p.x - s.width * anchor.x, 0), max(0, size.width - s.width))
            let minY = min(max(p.y - s.height * anchor.y, 0), max(0, size.height - s.height))
            let rect = CGRect(x: minX, y: minY, width: s.width, height: s.height)
            guard !placed.contains(where: { $0.insetBy(dx: -6, dy: -2).intersects(rect) }) else { return false }
            if let avoiding, avoiding.intersects(rect) { return false }
            placed.append(rect)
            context.draw(t, at: CGPoint(x: minX, y: minY), anchor: .topLeading)
            return true
        }
        /// Beschriftung am Bogen: außen bzw. innen, die Ecke des Textes zeigt auf den Bogen.
        @discardableResult
        func radial(_ string: String?, t: CGFloat, inside: Bool, color: Color, font: Font = Typo.note, gap: CGFloat = 8,
                    avoiding: CGRect? = nil) -> Bool {
            let a = Double.pi * (1 + Double(min(max(t, 0), 1)))
            let c = CGFloat(cos(a)), s = CGFloat(sin(a))
            let radius = inside ? r - lw / 2 - gap : r + lw / 2 + gap
            let p = CGPoint(x: cx + radius * c, y: cy + radius * s)
            let anchor = inside ? UnitPoint(x: 0.5 + 0.5 * c, y: 0.5 + 0.5 * s) : UnitPoint(x: 0.5 - 0.5 * c, y: 0.5 - 0.5 * s)
            return place(string, at: p, anchor: anchor, color: color, font: font, avoiding: avoiding)
        }
        // „heute“ zuerst (wichtigste Beschriftung), außen am Punkt (seit v21 mit fester Grenze, siehe unten): 8 pt Luft hinter dem Hof (Hof reicht 5 pt über den
        // Bogen, Blindtest v10/v11: das Wort klebte am Zeichen).
        // Alle Beschriftungen in einem Stil (Blindtest v12: „heute“ fett, die anderen normal wirkte unruhig): gleiche
        // Schrift `Typo.note`, gleiches Gewicht; nur die Farbe trägt Bedeutung (Tinte = heute, Koralle = Periode,
        // Blau = fruchtbar, Grau = Geschätztes ohne eigene Farbe).
        // Blindtest v19 (Französisch „aujourd’hui“): Ein langes Wort passt außen nicht neben den Punkt, der Kartenrand
        // schob es zurück auf den Punkt. Dann steht es innen am Punkt (gleiche Regel wie die anderen Beschriftungen).
        // Die Fassung „über dem Punkt“ (Rechnung über die Bogenhöhe) ließ die französische Heute-Seite im Fotolauf 28/29
        // leer und ist wieder entfernt.
        // Blindtest v21 (F4): „vandaag“ stand über dem Punkt, „heute“ rechts daneben, „aujourd’hui“ fehlte ganz (innen
        // ist neben der großen Zahl kein Platz). Einheitliche Regel für alle Sprachen: immer außen, und zwar höchstens bei
        // 74 % bzw. mindestens 26 % des Bogens. Auf den flachen Enden des Bogens ist außen neben dem Kartenrand kein Platz
        // für lange Wörter; dort steht das Wort außen schräg über dem Punkt statt daneben. Gleiche Stelle in jeder Sprache.
        if let todayT {
            let dot = point(todayT, r)
            // Sperrfläche: Punkt 16 pt plus 2 pt Rand.
            let keepClear = CGRect(x: dot.x - 10, y: dot.y - 10, width: 20, height: 20)
            let labelT = min(max(todayT, 0.26), 0.74)
            if !radial(todayLabel, t: labelT, inside: false, color: Palette.ink, gap: 13, avoiding: keepClear) {
                radial(todayLabel, t: todayT, inside: true, color: Palette.ink, gap: 13, avoiding: keepClear)
            }
        }
        let below = cy + lw / 2 + 4
        // Schrift der Bogen-Beschriftungen nur in Text-Tönen (Blindtest v11, kleine Schrift ≥ 4,5:1): `coralText` hell
        // 5,7:1 auf Weiß, dunkel 7,8:1 auf der Karte; `fertileText` 6,4:1 bzw. 9,7:1; `mute` 4,8:1 bzw. 6,2:1; Tinte
        // 18,9:1 bzw. 16,3:1. Die Flächenfarben `coral`/`fertile` (≤ 3,1:1) tragen nie Schrift.
        if periodDays > 0 { place(periodLabel, at: CGPoint(x: cx - r, y: below), anchor: .top, color: Palette.coralText) }
        if nextPeriod != nil || endCap {
            place(nextLabel, at: CGPoint(x: cx + r, y: below), anchor: .top, color: Palette.mute)
        }
        if let fertile {
            let s = span(fertile)
            radial(fertileLabel, t: (s.0 + s.1) / 2, inside: false, color: Palette.fertileText)
        }
        if let ovulation, ovulation >= 1, ovulation <= n {
            radial(ovulationLabel, t: middle(ovulation), inside: true, color: Palette.mute)
        }
    }
}
