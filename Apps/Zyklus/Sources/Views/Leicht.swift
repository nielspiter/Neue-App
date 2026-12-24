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
    /// Freiraum am Ende jeder Seite, damit die letzte Karte nicht an der Menüleiste klebt.
    static let pageBottom: CGFloat = 24
}

// MARK: Grund und Karten

extension View {
    /// Kühles Hellgrau als Hintergrund eines Bildschirms.
    func appBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }

    /// Deckender Streifen hinter Uhr und Akku: Auf Seiten ohne Kopfleiste liefe der Inhalt sonst beim Rollen unter die
    /// Uhrzeit.
    func coversStatusBar(_ color: Color = Palette.bg) -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 1)
                .background(color, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Schrift wächst mit, höchstens bis zur zweiten der fünf besonders großen Stufen: Darüber bräche jedes längere Wort
    /// mitten im Wort um.
    func limitsLargestType() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility2)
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

/// Breiter Knopf in Pillenform, 56 pt hoch: Koralle (Hauptknopf, einzige Handlungsfarbe) oder ruhig (weiß mit feinem
/// Rand). Gesperrt bleibt die Schrift lesbar: ruhige Fläche mit Nebentext statt verblasster Koralle.
struct PillButtonStyle: ButtonStyle {
    enum Kind { case coral, quiet }
    var kind: Kind = .coral
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.bodyStrong)
            .multilineTextAlignment(.center)
            .foregroundStyle(foreground)
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(background, in: Capsule())
            .overlay(Capsule().strokeBorder(border, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }

    private var foreground: Color {
        guard isEnabled else { return Palette.mute }
        return kind == .coral ? Palette.onAction : Palette.ink
    }

    private var background: Color {
        guard isEnabled else { return Palette.chipFill }
        return kind == .coral ? Palette.action : Palette.surface
    }

    private var border: Color {
        isEnabled && kind == .coral ? Color.clear : Palette.line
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
/// App-Symbol (icon_motif.py).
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

// MARK: Die Blüte

/// Der laufende Zyklus als Ringelblume, das Zeichen der App: ein Blatt je Zyklustag, Tag 1 oben, dann im Uhrzeigersinn.
/// Vergangene Tage sind gefüllt, kommende nur umrandet, der heutige Tag ist doppelt so lang. Antippen oder waagrecht
/// über den Kranz streichen zeigt einen anderen Tag in der Mitte.
struct CycleFlower: View {
    let model: FlowerModel
    /// Zahl in der Mitte für den gezeigten Tag.
    var number: Int?
    /// Gewählter Tag (nil = heute).
    var selected: Binding<Int?> = .constant(nil)
    /// Solange der Finger den Kranz dreht, steht die Seite still.
    var isTurning: Binding<Bool> = .constant(false)
    /// Beginn eines senkrechten Strichs: Der gehört der Seite, nicht der Blüte.
    @State private var scrollStart: CGPoint?
    /// Geht von selbst zurück, auch wenn das System die Geste abbricht.
    @GestureState private var isDragging = false

    /// Maße bei voller Größe (296 pt): Kranz 260 pt, Blätter 8 × 44 pt, heutiges Blatt 88 pt.
    static let size: CGFloat = 296
    private static let outer: CGFloat = 126
    private static let inner: CGFloat = 82
    private static let longOuter: CGFloat = 146
    private static let longInner: CGFloat = 58

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, Self.size)
            let center = CGPoint(x: proxy.size.width / 2, y: Self.size / 2)
            Canvas { context, _ in
                draw(context, center: center, scale: side / Self.size)
            }
            .contentShape(Rectangle())
            .gesture(tap(center))
            .simultaneousGesture(turn(center))
        }
        .frame(height: Self.size)
        .overlay { middle }
        .onChange(of: isDragging) { _, dragging in
            if !dragging { isTurning.wrappedValue = false }
        }
    }

    @ViewBuilder private var middle: some View {
        if let number {
            VStack(spacing: -2) {
                Text(verbatim: "\(number)")
                    .font(.system(size: 56, weight: .light))
                    .monospacedDigit()
                    .foregroundStyle(Palette.ink)
                Text(T("flower.day"))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
            }
            .dynamicTypeSize(...DynamicTypeSize.large)
            .lineLimit(1)
            .frame(width: 108)
            .allowsHitTesting(false)
        }
    }

    private func tap(_ center: CGPoint) -> some Gesture {
        SpatialTapGesture().onEnded { value in
            // Tipp in die Mitte: zurück zu heute.
            choose(FlowerModel.day(at: value.location, center: center, hole: Self.longInner, count: model.petals.count))
        }
    }

    private func turn(_ center: CGPoint) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($isDragging) { _, state, _ in state = true }
            .onChanged { value in
                if !isTurning.wrappedValue {
                    guard scrollStart != value.startLocation else { return }
                    // Senkrecht heißt: Die Seite wird gerollt, nicht die Blüte gedreht.
                    guard abs(value.translation.width) > abs(value.translation.height) else {
                        scrollStart = value.startLocation
                        return
                    }
                    isTurning.wrappedValue = true
                }
                if let day = FlowerModel.day(at: value.location, center: center, hole: 24, count: model.petals.count) {
                    choose(day)
                }
            }
            .onEnded { _ in isTurning.wrappedValue = false }
    }

    private func choose(_ day: Int?) {
        let today = model.petals.first(where: \.isToday)?.day
        let next = day == today ? nil : day
        guard next != selected.wrappedValue else { return }
        selected.wrappedValue = next
        Haptics.tick()
    }

    private func draw(_ context: GraphicsContext, center: CGPoint, scale: CGFloat) {
        let count = max(model.petals.count, 1)
        // Schmaler, wenn der Zyklus sehr lang ist: Die Blätter sollen einzeln bleiben.
        let room = 2 * CGFloat.pi * Self.inner / CGFloat(count)
        let width = min(8, room * 0.66) * scale
        for petal in model.petals {
            let angle = 2 * CGFloat.pi * CGFloat(petal.day - 1) / CGFloat(count)
            let isLong = petal.isToday
            let isChosen = petal.day == selected.wrappedValue
            let outer = (isLong || isChosen ? Self.longOuter : Self.outer) * scale
            let inner = (isLong ? Self.longInner : Self.inner) * scale
            let w = isLong ? width * 1.2 : width
            let turnTo = CGAffineTransform(translationX: center.x, y: center.y).rotated(by: angle)
            let rect = CGRect(x: -w / 2, y: -outer, width: w, height: outer - inner)
            if petal.isComing {
                let line: CGFloat = isChosen ? 2 : 1.3
                let inset = rect.insetBy(dx: line / 2, dy: line / 2)
                let shape = Path(roundedRect: inset, cornerRadius: inset.width / 2).applying(turnTo)
                context.stroke(shape, with: .color(isChosen && petal.tone == .plain ? Palette.mute : outline(petal.tone)), lineWidth: line)
            } else {
                let shape = Path(roundedRect: rect, cornerRadius: w / 2).applying(turnTo)
                context.fill(shape, with: .color(fill(petal, isChosen: isChosen)))
            }
        }
    }

    private func fill(_ petal: FlowerModel.Petal, isChosen: Bool) -> Color {
        if petal.isToday { return Palette.ink }
        switch petal.tone {
        case .period: return Palette.coral
        case .fertile: return Palette.fertile
        case .plain: return isChosen ? Palette.mute : Palette.petal
        }
    }

    private func outline(_ tone: FlowerModel.Tone) -> Color {
        switch tone {
        case .period: return Palette.coral
        case .fertile: return Palette.fertile
        case .plain: return Palette.petalLine
        }
    }
}

// MARK: Monat zum Antippen

/// Monatskalender, in dem man einen Tag wählt. Anders als der des iPhones beginnt er ohne Auswahl: Niemand übernimmt
/// aus Versehen einen vorgeschlagenen Tag.
struct MonthPick: View {
    @Binding var day: Date?
    let range: ClosedRange<Date>
    @State private var month: Date

    init(day: Binding<Date?>, range: ClosedRange<Date>) {
        _day = day
        self.range = CycleMath.day(range.lowerBound)...CycleMath.day(range.upperBound)
        _month = State(initialValue: CycleMath.monthStart(day.wrappedValue ?? range.upperBound))
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text(month.monthYear)
                    .font(Typo.sheetTitle)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                RoundIconButton(systemImage: "chevron.left", label: T("cal.prev"), fill: Palette.inset) { shift(-1) }
                    .disabled(!canShift(-1))
                    .opacity(canShift(-1) ? 1 : 0.35)
                RoundIconButton(systemImage: "chevron.right", label: T("cal.next"), fill: Palette.inset) { shift(1) }
                    .disabled(!canShift(1))
                    .opacity(canShift(1) ? 1 : 0.35)
            }
            HStack(spacing: 0) {
                ForEach(Array(CycleMath.weekdaySymbols(AppLanguageChoice.locale).enumerated()), id: \.offset) { _, name in
                    Text(name)
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            ForEach(CycleMath.weeks(of: month), id: \.self) { monday in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        cell(CycleMath.add(i, to: monday))
                    }
                }
            }
        }
        // Sieben Spalten: Größere Ziffern passten nicht mehr nebeneinander.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    @ViewBuilder private func cell(_ d: Date) -> some View {
        if CycleMath.calendar.isDate(d, equalTo: month, toGranularity: .month) {
            let isOn = d == day
            let isOpen = range.contains(d)
            Button {
                day = d
                Haptics.tick()
            } label: {
                Text(verbatim: "\(CycleMath.calendar.component(.day, from: d))")
                    .font(isOn ? Typo.calendarDay.weight(.semibold) : Typo.calendarDay)
                    .foregroundStyle(isOn ? Palette.onAction : (isOpen ? Palette.ink : Palette.mute))
                    .frame(width: 40, height: 40)
                    .background(isOn ? Palette.action : Color.clear, in: Circle())
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!isOpen)
            .accessibilityLabel(d.longDay)
            .accessibilityAddTraits(isOn ? [.isSelected] : [])
        } else {
            Color.clear.frame(maxWidth: .infinity, minHeight: 44).accessibilityHidden(true)
        }
    }

    private func canShift(_ by: Int) -> Bool {
        guard let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) else { return false }
        return by < 0 ? month > range.lowerBound : m <= range.upperBound
    }

    private func shift(_ by: Int) {
        guard canShift(by), let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) else { return }
        withAnimation(Motion.selectAnimation) { month = m }
    }
}
