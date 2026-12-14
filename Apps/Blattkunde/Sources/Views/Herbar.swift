import SwiftUI
import PhotoCore

/// Grundstil „Herbarbeleg“ (Platz 1 der Entwurfsrunde 2, entwuerfe/v2/stile.json „herbar“): Bogengrau, Tusche, Etikettenviolett,
/// Ocker für Klebestreifen. Alle Stil-Werte stehen hier zentral, damit ein späterer Wechsel nur diese Datei betrifft.
enum Herb {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Montagebogen (Hintergrund).
    static let sheet = dynamic(0xE9ECEA, 0x121517)
    /// Etikett/Karte.
    static let card = dynamic(0xF7F8F6, 0x1B1F22)
    /// Tusche: Schrift und Rahmen.
    static let ink = dynamic(0x16191B, 0xE6EAE8)
    /// Zweite Schriftstufe.
    static let mute = dynamic(0x596066, 0x9AA3A8)
    /// Haarlinien.
    static let line = dynamic(0xA7AFB3, 0x3B4246)
    /// Etikettenviolett: Nummern, Stempel, Hauptaktion.
    static let violet = dynamic(0x5B37C8, 0xA58BFF)
    /// Ocker: Klebestreifen.
    static let ochre = dynamic(0xC99A2E, 0xD9AE4A)
    /// Dunkle Fläche (Giftband, Kamera, Hauptknopf).
    static let night = dynamic(0x16191B, 0x000000)
    /// Schrift auf dunkler Fläche.
    static let onNight = Color(hex: 0xF4F5F3)
}

/// Schriften: Petrona (Namen), Geologica (Text), Sometype Mono (Etiketten, Nummern). SIL Open Font License, Resources/Fonts.
/// Fehlt eine Schrift, nimmt iOS die Systemschrift.
enum HerbFont {
    static func name(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        Font.custom("Petrona-ExtraBold", size: size, relativeTo: style)
    }

    static func botanical(_ size: CGFloat, relativeTo style: Font.TextStyle = .subheadline) -> Font {
        Font.custom("Petrona-MediumItalic", size: size, relativeTo: style)
    }

    static func text(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        let face: String
        switch weight {
        case .bold, .heavy, .black: face = "Geologica-ExtraBold"
        case .semibold, .medium: face = "Geologica-SemiBold"
        default: face = "Geologica-Regular"
        }
        return Font.custom(face, size: size, relativeTo: style)
    }

    static func mono(_ size: CGFloat = 11, relativeTo style: Font.TextStyle = .caption, bold: Bool = false) -> Font {
        Font.custom(bold ? "SometypeMono-SemiBold" : "SometypeMono-Regular", size: size, relativeTo: style)
    }
}

/// Feldname wie auf einem Museumsetikett: Mono, Versalien, gesperrt.
struct FieldLabel: View {
    let text: String
    var color: Color = Herb.mute

    init(_ text: String, color: Color = Herb.mute) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased(with: PlantLanguage.locale))
            .font(HerbFont.mono(11))
            .tracking(0.8)
            .foregroundStyle(color)
    }
}

/// Markenzeichen 1: drei Balken für die Sicherheit der Bestimmung (statt Prozent-Ring).
struct ConfidenceBars: View {
    let level: Int
    var color: Color = Herb.ink

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    Rectangle()
                        .fill(index < level ? color : Color.clear)
                        .overlay(Rectangle().strokeBorder(color, lineWidth: 1))
                        .frame(height: 9)
                }
            }
            Text(Self.label(level))
                .font(HerbFont.mono(11))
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

/// Markenzeichen 2: Klebestreifen in Ocker (wie über dem Stängel auf dem Herbarbogen).
struct Tape: View {
    var width: CGFloat = 44
    var angle: Double = -14

    var body: some View {
        Rectangle()
            .fill(Herb.ochre.opacity(0.75))
            .frame(width: width, height: 14)
            .rotationEffect(.degrees(angle))
            .accessibilityHidden(true)
    }
}

/// Stempel mit Rahmen in Etikettenviolett („offen“, „geplant“).
struct Stamp: View {
    let text: String
    var color: Color = Herb.violet

    var body: some View {
        Text(text.uppercased(with: PlantLanguage.locale))
            .font(HerbFont.mono(10, bold: true))
            .tracking(0.8)
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .overlay(Rectangle().strokeBorder(color, lineWidth: 1.5))
            .rotationEffect(.degrees(-3))
    }
}

/// Fläche mit Haarlinie (eckig, ohne Schatten).
struct Sheet<Content: View>: View {
    var dashed = false
    var padding: CGFloat = 14
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Herb.card)
            .overlay(
                Rectangle().strokeBorder(Herb.ink, style: StrokeStyle(lineWidth: 1, dash: dashed ? [4, 3] : []))
            )
    }
}

/// Eckiger Hauptknopf: dunkel (Standard) oder violett (Abschluss).
struct BlockButtonStyle: ButtonStyle {
    var violet = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HerbFont.text(17, relativeTo: .headline, weight: .bold))
            .foregroundStyle(Herb.onNight)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(violet ? Herb.violet : Herb.night)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Zweitknopf: Rahmen, Tusche.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HerbFont.text(15, relativeTo: .subheadline, weight: .semibold))
            .foregroundStyle(Herb.ink)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 46)
            .overlay(Rectangle().strokeBorder(Herb.ink, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Giftband: erste Zeile jedes Ergebnisses (Soll P4/V2), ohne Scrollen sichtbar.
struct ToxicBand: View {
    let toxicity: Toxicity

    var body: some View {
        if let title = Household.warningTitle(toxicity) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 18, weight: .semibold))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(HerbFont.text(16, relativeTo: .headline, weight: .bold))
                    Text(detail).font(HerbFont.text(13, relativeTo: .footnote))
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Herb.onNight)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Herb.night)
            .accessibilityElement(children: .combine)
        } else {
            ToxicGrid(toxicity: toxicity)
        }
    }

    private var detail: String {
        let note = toxicity.note.isEmpty ? "" : toxicity.note + " · "
        return note + T("tox.band.help")
    }
}

/// Drei Felder Kinder · Katze · Hund (wie Etikettenfelder).
struct ToxicGrid: View {
    let toxicity: Toxicity

    var body: some View {
        HStack(spacing: 0) {
            cell(T("tox.kids"), toxicity.humans, highlighted: Household.hasKids)
            Rectangle().fill(Herb.line).frame(width: 1)
            cell(T("tox.cat.short"), toxicity.cats, highlighted: Household.hasCat)
            Rectangle().fill(Herb.line).frame(width: 1)
            cell(T("tox.dog.short"), toxicity.dogs, highlighted: Household.hasDog)
        }
        .fixedSize(horizontal: false, vertical: true)
        .overlay(Rectangle().strokeBorder(Herb.line, lineWidth: 1))
    }

    private func cell(_ who: String, _ level: ToxicLevel, highlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            FieldLabel(who, color: highlighted ? Herb.violet : Herb.mute)
            Text(level.label)
                .font(HerbFont.text(15, relativeTo: .subheadline, weight: .semibold))
                .foregroundStyle(level.isHarmful ? Herb.violet : Herb.ink)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Gezeichnetes Blatt als Platzhalter, wenn kein Foto da ist (Haarlinie, kein Emoji).
struct LeafGlyph: View {
    var color: Color = Herb.ink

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

/// Foto oder gezeichnetes Blatt, quadratisch beschnitten.
struct SpecimenThumb: View {
    let photo: Data?
    var size: CGFloat = 46

    var body: some View {
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                LeafGlyph().padding(size * 0.18)
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .background(Herb.card)
        .overlay(Rectangle().strokeBorder(Herb.line, lineWidth: 1))
    }
}

extension View {
    /// Bogengrauer Hintergrund des Grundstils.
    func herbSheet() -> some View {
        background(Herb.sheet.ignoresSafeArea())
    }
}
