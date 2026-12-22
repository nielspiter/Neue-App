import SwiftUI
import PhotoCore

/// Grundstil nach Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12.2026 23:25): weiß/kühles Hellgrau, feine Karten,
/// iOS-Systemschrift, EINE Akzentfarbe: Jadegrün #12805C (Prüfung 22.12., Blattkunde-D2: Violett wirkte wie KI-Standard und passte nicht zu Pflanzen).
/// Ersetzt den Stil „Herbarbeleg“ (zu schwer).
/// Alle Stil-Werte stehen hier zentral; die Namen (`violet`, `ochre`, `night`) bleiben aus der ersten Fassung, damit die Ansichten unverändert bleiben.
///
/// Grundstil (Entscheidung 18.12.2026 nach Blindprüfung, koordination/entscheidungen/pflanzen.md): „Lichtblatt“ = kühles Hellgrau,
/// weiße Karten mit weichem Schatten (Blindprüfung 7,5/10, am besten lesbar). Die zwei nächstbesten Grundstile liegen fertig als Schalter
/// bereit (Entwürfe: entwuerfe/leicht/): „Haarlinie“ (reines Weiß, nur feine Linien, 6,5/10) und „Kühlbogen“ (weißer Grund, hellgraue
/// Flächen, 6/10). Umschalten ohne neuen Code: Startargument `-grundstil haarlinie` bzw. `-grundstil kuehlbogen` (oder `defaultStyle` ändern).
enum HerbStyle: String, CaseIterable {
    case haarlinie, lichtblatt, kuehlbogen

    static let defaultStyle: HerbStyle = .lichtblatt

    static var current: HerbStyle {
        HerbStyle(rawValue: UserDefaults.standard.string(forKey: "grundstil") ?? "") ?? defaultStyle
    }
}

enum Herb {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    static let style = HerbStyle.current

    /// Hintergrund: Weiß (Haarlinie, Kühlbogen) bzw. kühles Hellgrau (Lichtblatt).
    static let sheet = style == .lichtblatt ? dynamic(0xF6FAF8, 0x0B0B0F) : dynamic(0xFFFFFF, 0x0B0B0F)
    /// Fläche: Weiß (Haarlinie, Lichtblatt) bzw. kühles Hellgrau (Kühlbogen).
    static let card = style == .kuehlbogen ? dynamic(0xF6F7F9, 0x1A1B21) : dynamic(0xFFFFFF, 0x16171C)
    /// Schrift.
    static let ink = dynamic(0x10201A, 0xF2F3F5)
    /// Nebentext: etwas dunkler als Standardgrau, damit er auch auf Hellgrau gut lesbar bleibt (Kontrast > 5:1, Blindprüfung 18.12.).
    static let mute = dynamic(0x585E6B, 0xA7AEBA)
    /// Feine Linien.
    static let line = dynamic(0xECEDF0, 0x2A2C33)
    /// Akzent Jadegrün (Name `violet` aus Fassung 1; Weiß darauf 5,0:1).
    static let violet = dynamic(0x12805C, 0x3FBF8F)
    /// Helle Tönung des Akzents (Name aus Fassung 1).
    static let ochre = dynamic(0xE3F3EC, 0x12291F)
    /// Hauptknopf: dieselbe Akzentfarbe, nur EINE Knopffarbe (D2).
    static let night = dynamic(0x12805C, 0x3FBF8F)
    /// Schrift auf dem Hauptknopf.
    static let onNight = dynamic(0xFFFFFF, 0x0B1A14)
    /// Herbarblatt (D1): weißes Blatt mit feinem grünlich-grauem Rand.
    static let paper = dynamic(0xFFFFFF, 0x16171C)
    static let paperLine = dynamic(0xDCE5E0, 0x2A2C33)
    /// Gießtag-Tropfen (D5).
    static let water = dynamic(0x1687C9, 0x5DB4E8)
    /// Warnfläche für Gift (sachlich: Ampel), sehr hell.
    static let warnTint = dynamic(0xFFF1EC, 0x3A1F18)
    static let warn = dynamic(0xD9480F, 0xFF8A5C)
    /// Gift-Kopf im Ergebnis als EINE Fläche (Blattkunde-D11): Grund und Trennlinie.
    static let warnSoft = dynamic(0xFFF6F4, 0x2E1A15)
    static let warnLine = dynamic(0xF3D9D3, 0x4A2A22)
    /// Papierstreifen über den Fotoecken des Herbarblatts (Blattkunde-D1/D10/D15): hell #DCE7DF, dunkel #4A5A51, je 85 % deckend.
    static let tape = dynamic(0xDCE7DF, 0x4A5A51)
    static let tapeOpacity: Double = 0.85
    static var radius: CGFloat { style == .kuehlbogen ? 24 : 20 }
}

/// Feine Trennlinie (Haarlinie).
struct HairLine: View {
    var body: some View {
        Rectangle().fill(Herb.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Waagerechte Linie als Form (für gestrichelte Haarlinien).
struct HLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// Abschnittskopf: Titel links, Nebenangabe rechts (Haarlinie-Entwurf).
struct SectionHead: View {
    let title: String
    var trailing: String = ""

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if !trailing.isEmpty {
                Text(trailing).font(.system(size: 13)).foregroundStyle(Herb.mute)
            }
        }
    }
}

/// Schriften: iOS-Systemschrift (SF Pro), Zahlen in SF Pro Rounded.
enum HerbFont {
    static func name(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .system(size: size, weight: .semibold)
    }

    static func botanical(_ size: CGFloat, relativeTo style: Font.TextStyle = .subheadline) -> Font {
        .system(size: size, weight: .regular).italic()
    }

    static func text(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight == .regular ? .regular : (weight == .bold || weight == .heavy ? .semibold : .medium))
    }

    static func mono(_ size: CGFloat = 11, relativeTo style: Font.TextStyle = .caption, bold: Bool = false) -> Font {
        .system(size: size + 1, weight: bold ? .semibold : .regular, design: .rounded)
    }
}

/// Kleine Überschrift in Grau (Satzschreibung, keine Großbuchstaben-Etiketten).
struct FieldLabel: View {
    let text: String
    var color: Color = Herb.mute

    init(_ text: String, color: Color = Herb.mute) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(color == Herb.ink ? Herb.mute : color)
    }
}

/// Markenzeichen 1: drei weiche Balken für die Sicherheit der Bestimmung.
struct ConfidenceBars: View {
    let level: Int
    var color: Color = Herb.violet

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    Capsule()
                        .fill(index < level ? color : Herb.line)
                        .frame(height: 6)
                }
            }
            Text(Self.label(level))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Herb.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("conf.a11y", Self.label(level)))
    }

    static func label(_ level: Int) -> String {
        switch level {
        case 3: return T("conf.high")
        case 2: return T("conf.medium")
        default: return T("conf.low")
        }
    }
}

/// Papierstreifen 34×9 pt (Blattkunde-D15), hält das Foto auf dem Herbarblatt: #DCE7DF zu 85 %, dunkel #4A5A51.
struct Tape: View {
    static let size = CGSize(width: 34, height: 9)
    var width: CGFloat = Tape.size.width
    var height: CGFloat = Tape.size.height
    var angle: Double = -8

    var body: some View {
        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
            .fill(Herb.tape.opacity(Herb.tapeOpacity))
            .frame(width: width, height: height)
            .overlay(RoundedRectangle(cornerRadius: 1.5, style: .continuous).strokeBorder(Color.black.opacity(0.08), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.14), radius: 1.5, y: 1)
            .rotationEffect(.degrees(angle))
            .accessibilityHidden(true)
    }
}

extension View {
    /// Zwei Papierstreifen schräg (±8°) über den oberen Fotoecken, je zur Hälfte über dem Fotorand (Blattkunde-D15).
    func tapedCorners(width: CGFloat = Tape.size.width, height: CGFloat = Tape.size.height) -> some View {
        overlay(alignment: .topLeading) { Tape(width: width, height: height, angle: -8).offset(x: -width * 0.25, y: -height / 2) }
            .overlay(alignment: .topTrailing) { Tape(width: width, height: height, angle: 8).offset(x: width * 0.25, y: -height / 2) }
    }
}

/// Kleine Pille mit getönter Fläche („offen“, „geplant“).
struct Stamp: View {
    let text: String
    var color: Color = Herb.violet

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.12)))
    }
}

/// Abschnitt je Grundstil: Haarlinie = ohne Fläche, unten eine feine Linie; Lichtblatt = weiße Karte mit weichem Schatten;
/// Kühlbogen = hellgraue Fläche ohne Rand. `dashed` markiert leere/offene Abschnitte (gestrichelte Linie).
struct Sheet<Content: View>: View {
    var dashed = false
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        switch Herb.style {
        case .haarlinie:
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(.vertical, padding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) {
                    HLineShape()
                        .stroke(Herb.line, style: StrokeStyle(lineWidth: 1, dash: dashed ? [5, 4] : []))
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
        case .lichtblatt:
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(padding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: Herb.radius, style: .continuous)
                        .fill(Herb.card)
                        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Herb.radius, style: .continuous)
                        .strokeBorder(dashed ? Herb.line : Color.clear, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                )
        case .kuehlbogen:
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(padding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous).fill(Herb.card))
                .overlay(
                    RoundedRectangle(cornerRadius: Herb.radius, style: .continuous)
                        .strokeBorder(dashed ? Herb.line : Color.clear, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                )
        }
    }
}

/// Hauptknopf in Pillenform, immer in der Akzentfarbe.
struct BlockButtonStyle: ButtonStyle {
    var violet = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Herb.onNight)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Capsule().fill(Herb.night))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Zweitknopf: helle Pille.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Herb.ink)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Capsule().fill(Herb.card))
            .overlay(Capsule().strokeBorder(Herb.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Gift-Hinweis: erste Zeile jedes Ergebnisses (Soll P4/V2), helle Warnfläche statt dunklem Band.
struct ToxicBand: View {
    let toxicity: Toxicity

    var body: some View {
        VStack(alignment: .leading, spacing: 10) { content }
    }

    @ViewBuilder private var content: some View {
        if let title = Household.warningTitle(toxicity) {
            // Eine Fläche (Blattkunde-D11): Warnung oben, darunter nach einer feinen Linie die drei Werte als Zeile.
            // Das Raster bleibt immer sichtbar: „unbekannt“ und der eigene Haushalt dürfen nie verschwinden (Blattkunde-P1).
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(Herb.warn)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.system(size: 16, weight: .semibold)).foregroundStyle(Herb.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        if let line = Household.householdLine(toxicity) {
                            Text(line).font(.system(size: 14, weight: .medium)).foregroundStyle(Herb.warn)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(detail).font(.system(size: 14)).foregroundStyle(Herb.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.bottom, 12)
                .accessibilityElement(children: .combine)
                Rectangle().fill(Herb.warnLine).frame(height: 1).accessibilityHidden(true)
                ToxicRow(toxicity: toxicity)
                    .padding(.top, 10)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Herb.warnSoft))
        } else {
            if let line = Household.householdLine(toxicity) {
                Label(line, systemImage: "questionmark.circle")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Herb.warn)
            }
            ToxicGrid(toxicity: toxicity)
        }
    }

    private var detail: String {
        let help = T("tox.band.help")
        // Steht der Hinweis allein, beginnt er groß („Im Zweifel …“).
        guard !toxicity.note.isEmpty else { return help.prefix(1).uppercased() + help.dropFirst() }
        // Nach einem ganzen Satz beginnt der Hinweis groß („… Rachen. Im Zweifel …“).
        let note = toxicity.note.trimmingCharacters(in: .whitespaces)
        let endsSentence = note.last.map { ".!?".contains($0) } ?? false
        return endsSentence ? note + " " + help.prefix(1).uppercased() + help.dropFirst() : note + " · " + help
    }
}

/// Kinder · Katze · Hund als eine Zeile in der Warnfläche (Blattkunde-D11), Werte 15 pt; Haushalt mit Häuschen markiert.
struct ToxicRow: View {
    let toxicity: Toxicity

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            cell(T("tox.kids"), toxicity.humans, highlighted: Household.hasKids)
            divider
            cell(T("tox.cat.short"), toxicity.cats, highlighted: Household.hasCat)
            divider
            cell(T("tox.dog.short"), toxicity.dogs, highlighted: Household.hasDog)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var divider: some View {
        Rectangle().fill(Herb.warnLine).frame(width: 1).padding(.horizontal, 10).accessibilityHidden(true)
    }

    private func cell(_ who: String, _ level: ToxicLevel, highlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text(who).font(.system(size: 13, weight: highlighted ? .semibold : .medium)).foregroundStyle(highlighted ? Herb.ink : Herb.mute)
                if highlighted {
                    Image(systemName: "house.fill").font(.system(size: 10)).foregroundStyle(Herb.violet)
                        .accessibilityLabel(T("tox.household.mark"))
                }
            }
            Text(level.label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(level.isHarmful || (highlighted && level == .unknown) ? Herb.warn : Herb.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Drei Felder Kinder · Katze · Hund.
struct ToxicGrid: View {
    let toxicity: Toxicity

    var body: some View {
        HStack(spacing: Herb.style == .haarlinie ? 0 : 8) {
            cell(T("tox.kids"), toxicity.humans, highlighted: Household.hasKids)
            cell(T("tox.cat.short"), toxicity.cats, highlighted: Household.hasCat)
            cell(T("tox.dog.short"), toxicity.dogs, highlighted: Household.hasDog)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Herb.style == .haarlinie && anyHarmful ? Herb.warnTint : Color.clear)
        )
    }

    private var anyHarmful: Bool {
        toxicity.humans.isHarmful || toxicity.cats.isHarmful || toxicity.dogs.isHarmful
    }

    private func cell(_ who: String, _ level: ToxicLevel, highlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text(who).font(.system(size: 13, weight: highlighted ? .semibold : .medium)).foregroundStyle(highlighted ? Herb.ink : Herb.mute)
                if highlighted {
                    Image(systemName: "house.fill").font(.system(size: 10)).foregroundStyle(Herb.violet)
                        .accessibilityLabel(T("tox.household.mark"))
                }
            }
            Text(level.label)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(level.isHarmful || (highlighted && level == .unknown) ? Herb.warn : Herb.ink)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Herb.style == .haarlinie ? Color.clear : Herb.card))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Herb.style == .haarlinie ? Color.clear : Herb.line, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}

/// Feines Linien-Blatt als Platzhalter, wenn kein Foto da ist.
struct LeafGlyph: View {
    var color: Color = Herb.violet

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            var leaf = Path()
            leaf.move(to: CGPoint(x: w * 0.5, y: h * 0.08))
            leaf.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.78), control: CGPoint(x: w * 1.02, y: h * 0.38))
            leaf.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.08), control: CGPoint(x: -w * 0.02, y: h * 0.38))
            var vein = Path()
            vein.move(to: CGPoint(x: w * 0.5, y: h * 0.12))
            vein.addLine(to: CGPoint(x: w * 0.5, y: h * 0.95))
            context.stroke(leaf, with: .color(color), lineWidth: 1.5)
            context.stroke(vein, with: .color(color), lineWidth: 1.5)
        }
        .accessibilityHidden(true)
    }
}

/// Foto oder Linien-Blatt, abgerundet.
struct SpecimenThumb: View {
    let photo: Data?
    var size: CGFloat = 46

    var body: some View {
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                LeafGlyph().padding(size * 0.2)
            }
        }
        .frame(width: size, height: size)
        .background(Herb.ochre)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
    }
}

/// Markenzeichen: das Herbarblatt (Prüfung 22.12., Blattkunde-D1). Jede Pflanze mit ihrem eigenen Foto auf weißem Blatt
/// (feiner Rand, kleiner Radius, Foto 3:4), darunter Name, lateinischer Name und Belegnummer.
struct SpecimenSheet: View {
    let specimen: Specimen
    let analysis: PlantID?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.clear
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .overlay {
                    if let photo = specimen.photo, let image = UIImage(data: photo) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        ZStack {
                            Herb.ochre
                            LeafGlyph().padding(28)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                .tapedCorners()
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(analysis?.commonName ?? specimen.displayName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Herb.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                if let botanical = analysis?.botanicalName, !botanical.isEmpty {
                    Text(botanical)
                        .font(.system(size: 13).italic())
                        .foregroundStyle(Herb.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Text(T("label.short", Ledger.format(specimen.number)))
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Herb.violet)
                    .padding(.top, 2)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 4, style: .continuous).fill(Herb.paper))
        .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Herb.paperLine, lineWidth: 1))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }
}

extension View {
    /// Hintergrund des Grundstils.
    func herbSheet() -> some View {
        background(Herb.sheet.ignoresSafeArea())
    }
}
