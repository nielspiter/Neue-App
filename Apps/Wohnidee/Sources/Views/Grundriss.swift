import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Foto und Strecke“: Das eigene Foto zeigt, wo etwas passiert, die Strecke darunter, was es kostet.
/// Weiß und kühles Hellgrau, eigene Schrift, feine Linien. Jede Farbe hat eine Bedeutung:
/// Blau heißt „erledigt“ (und der Knopf, der erledigt), Schwarz heißt „jetzt dran“ oder „gewählt“, Grau mit Zahl „kommt noch“,
/// die ganz helle Fläche „bleibt übrig“. Alle Stilwerte stehen nur hier.
enum Grundriss {
    // MARK: Farben (hell wie im Entwurf, dunkel passend abgeleitet)

    /// Erledigt (Schrift darauf ist weiß, Kontrast etwa 6,6:1).
    static let done = dynamic(light: 0x2B3BE8, dark: 0x3E4DF0)
    static let onDone = Color.white
    static let inkHex: UInt32 = 0x111318

    /// Hintergrund: Weiß, im Dunkeln echtes Dunkel.
    static let bg = dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Tusche: Text, Gewähltes, „jetzt dran“ und die Hauptknöpfe. Im Dunkeln fast Weiß.
    static let ink = dynamic(light: inkHex, dark: 0xF2F3F5)
    /// Schrift auf einer Tusche-Fläche.
    static let onInk = dynamic(light: 0xFFFFFF, dark: inkHex)
    /// Grau für Nebentexte (auf dem Hintergrund mindestens 4,5:1).
    static let mute = dynamic(light: 0x5F6672, dark: 0xA3A9B5)
    /// Kommt noch: Felder und Nummern offener Schritte.
    static let later = dynamic(light: 0xDFE2E9, dark: 0x2C2F39)
    /// Scheibe eines offenen Schritts auf einem Foto.
    static let mark = dynamic(light: 0xFFFFFF, dark: 0x2C2F39)
    /// Bleibt übrig; dieselbe helle Fläche haben Kästen und ruhige Knöpfe.
    static let card = dynamic(light: 0xF1F2F6, dark: 0x17181E)
    /// Feine Linien.
    static let line = dynamic(light: 0xE4E6EB, dark: 0x24262D)
    /// Gesperrter Knopf: ruhige Fläche, Schrift bleibt lesbar.
    static let disabled = dynamic(light: 0xE6E8EC, dark: 0x2A2C33)
    /// Hinweis auf ein Problem (über dem Budget, Möbel überschneiden sich).
    static let warn = dynamic(light: 0xB42318, dark: 0xFF9A8F)
    /// Worte, die man antippen kann, auf Hintergrund und Kästen (mindestens 4,5:1).
    static let action = dynamic(light: 0x2B3BE8, dark: 0xA3ADFF)
    /// Schalter und Regler: im Dunkeln grau, damit der weiße Griff sichtbar bleibt.
    static let control = dynamic(light: inkHex, dark: 0x6B7280)
    /// Gewählte Hälfte des Umschalters.
    static let raised = dynamic(light: 0xFFFFFF, dark: 0x30323B)
    /// Rand leerer Kreise, Umriss der Möbel von oben.
    static let outline = dynamic(light: 0x8A91A0, dark: 0x7D8494)

    // MARK: Maße

    static let hairline: CGFloat = 1
    static let gutter: CGFloat = 20
    /// Rundung von Karten und Kästen.
    static let radius: CGFloat = 20

    // MARK: Schriften (alle wachsen mit der eingestellten Schriftgröße)

    /// Eigene Schrift der App (Schibsted Grotesk, freie Lizenz OFL, `Resources/Fonts`).
    static let regularFont = "SchibstedGrotesk-Regular"
    static let strongFont = "SchibstedGrotesk-SemiBold"

    static let title = Font.custom(strongFont, size: 33, relativeTo: .largeTitle)
    /// „Geschafft.“
    static let finale = Font.custom(strongFont, size: 48, relativeTo: .largeTitle)
    /// Überschrift eines Blatts.
    static let page = Font.custom(strongFont, size: 30, relativeTo: .title)
    /// Name des Schritts, Name des Vorschlags.
    static let name = Font.custom(strongFont, size: 25, relativeTo: .title2)
    static let heading = Font.custom(strongFont, size: 20, relativeTo: .title3)
    static let strong = Font.custom(strongFont, size: 17, relativeTo: .body)
    static let body = Font.custom(regularFont, size: 17, relativeTo: .body)
    static let note = Font.custom(regularFont, size: 15, relativeTo: .subheadline)
    static let noteStrong = Font.custom(strongFont, size: 15, relativeTo: .subheadline)
    /// Kleinste Schrift.
    static let small = Font.custom(regularFont, size: 13, relativeTo: .footnote)
    static let smallStrong = Font.custom(strongFont, size: 13, relativeTo: .footnote)
    /// Große Zahl (Einkaufssumme, Liter).
    static let bigFigure = Font.custom(regularFont, size: 44, relativeTo: .largeTitle)
    /// Preis auf der Bezahlseite.
    static let price = Font.custom(regularFont, size: 22, relativeTo: .title3)

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            Grundriss.uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

extension View {
    /// Hintergrund über den ganzen Bildschirm, Tusche als Grundfarbe der Schrift. Ab der drittgrößten Bedienungshilfe-Stufe
    /// wächst nichts mehr, sonst zerbrechen lange Wörter in DE, NL und PL.
    func grundrissScreen() -> some View {
        foregroundStyle(Grundriss.ink)
            .background(Grundriss.bg.ignoresSafeArea())
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    /// Kasten: hellgraue Fläche, Radius 20.
    func grundrissBox() -> some View {
        background(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).fill(Grundriss.card))
    }

    /// Fester Fuß mit dem einen Hauptknopf der Seite, bei jeder Schriftgröße im ersten Blick. Deckend; solange Inhalt darunter
    /// durchrollt (`rollEnde`), läuft er davor weich aus, damit keine Zeile hart abgeschnitten ist.
    func festerFuss<Foot: View>(@ViewBuilder _ foot: () -> Foot) -> some View {
        modifier(FesterFuss(foot: foot()))
    }

    /// Kennzeichnet den gerollten Inhalt einer Seite mit festem Fuß, vor dem unteren Abstand.
    func rollEnde() -> some View {
        background {
            GeometryReader { geo in
                Color.clear.preference(key: RollEnde.self, value: geo.frame(in: .global).maxY)
            }
        }
    }
}

/// Unterkante des gerollten Inhalts auf dem Bildschirm.
private struct RollEnde: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

private struct FesterFuss<Foot: View>: ViewModifier {
    let foot: Foot
    @State private var end: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                FussLeiste(contentEnd: end) { foot }
            }
            .onPreferenceChange(RollEnde.self) { end = $0 }
    }
}

private struct FussLeiste<Content: View>: View {
    let contentEnd: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity)
            .background(Grundriss.bg)
            .overlay {
                GeometryReader { geo in
                    AuslaufSchleier()
                        .offset(y: -AuslaufSchleier.height)
                        .opacity(contentEnd > geo.frame(in: .global).minY + 1 ? 1 : 0)
                }
                .allowsHitTesting(false)
            }
    }
}

/// Weiches Ende gerollter Inhalte über einer Leiste.
struct AuslaufSchleier: View {
    static let height: CGFloat = 36

    var body: some View {
        LinearGradient(colors: [Grundriss.bg.opacity(0), Grundriss.bg.opacity(0.85), Grundriss.bg], startPoint: .top, endPoint: .bottom)
            .frame(height: Self.height)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Höhe des Fotos auf einer Seite, die oben mit einem Foto beginnt.
enum FotoHoehe {
    /// Das Foto bekommt den Platz, den der Inhalt darunter frei lässt.
    case fills(least: CGFloat, most: CGFloat)
    /// Feste Höhe auf einem Bildschirm mit 852 Punkten, auf kleineren anteilig kürzer.
    case fixed(CGFloat)
}

/// Seite, die mit einem Foto bis an die Oberkante beginnt, die Uhr liegt darauf. Auf kleinen iPhones wird nur das Foto kürzer.
/// Rollt der Inhalt höher, deckt eine ruhige Fläche die Uhrzeile ab.
struct FotoSeite<Bild: View, Inhalt: View>: View {
    let height: FotoHoehe
    @ViewBuilder let photo: (CGFloat) -> Bild
    @ViewBuilder let content: () -> Inhalt
    @State private var below: CGFloat = 0
    @State private var isPast = false

    var body: some View {
        GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(spacing: 0) {
                        photo(photoHeight(geo.size.height + top))
                            .environment(\.uhrHoehe, top)
                            .background {
                                GeometryReader { area in
                                    Color.clear.preference(key: FotoEnde.self, value: area.frame(in: .global).maxY)
                                }
                            }
                        content()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background {
                                GeometryReader { area in Color.clear.preference(key: InhaltHoehe.self, value: area.size.height) }
                            }
                            .rollEnde()
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                .ignoresSafeArea(edges: .top)
                Color.clear.frame(height: 1)
                    .background(Grundriss.bg, ignoresSafeAreaEdges: .top)
                    .opacity(isPast ? 1 : 0)
                    .allowsHitTesting(false)
            }
            .onPreferenceChange(FotoEnde.self) { isPast = $0 < top + 12 }
            .onPreferenceChange(InhaltHoehe.self) { below = $0 }
        }
    }

    private func photoHeight(_ page: CGFloat) -> CGFloat {
        switch height {
        case .fills(let least, let most): return min(max(page - below, least), most)
        case .fixed(let value): return value * min(max(page / 660, 0.7), 1)
        }
    }
}

/// Höhe der Uhrzeile über dem Foto (0 in einem Blatt).
private struct UhrHoehe: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var uhrHoehe: CGFloat {
        get { self[UhrHoehe.self] }
        set { self[UhrHoehe.self] = newValue }
    }
}

/// Unterkante des Fotos auf dem Bildschirm.
private struct FotoEnde: PreferenceKey {
    static let defaultValue: CGFloat = .infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = min(value, nextValue()) }
}

private struct InhaltHoehe: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Weicher Schleier unter der Uhr: So bleibt sie auf jedem Foto lesbar.
struct UhrSchleier: View {
    /// Im hellen Aussehen weglassen, weil das Foto dort schon hell genug ist.
    var isOnlyForDark = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let isDark = scheme == .dark
        LinearGradient(colors: [Grundriss.bg.opacity(isDark ? 0.55 : 0.72), Grundriss.bg.opacity(isDark ? 0.36 : 0.5), Grundriss.bg.opacity(0)],
                       startPoint: .top, endPoint: .bottom)
            .frame(height: 96)
            .opacity(isOnlyForDark && !isDark ? 0 : 1)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Kopf eines Blatts: links und rechts Text in derselben Flucht wie der Inhalt, der Titel genau in der Mitte.
struct Kopfleiste: View {
    struct Knopf {
        let title: String
        var isStrong = false
        var isEnabled = true
        var identifier = ""
        let action: () -> Void
    }

    var title = ""
    let leading: Knopf
    var trailing: Knopf?

    var body: some View {
        ZStack {
            HStack(spacing: 12) {
                button(leading)
                Spacer(minLength: 0)
                if let trailing { button(trailing) }
            }
            if !title.isEmpty {
                // Passt der Titel nicht zwischen beide Knöpfe, wird er kleiner statt schief.
                HStack(spacing: 12) {
                    ghost
                    Text(title).font(Grundriss.strong).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                        .accessibilityAddTraits(.isHeader)
                    ghost
                }
                .allowsHitTesting(false)
            }
        }
        .frame(minHeight: PremiumMetrics.tapTarget)
        .padding(.horizontal, Grundriss.gutter)
        .background(Grundriss.bg)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Hält auf beiden Seiten gleich viel Platz frei, so breit wie der längere Knopf.
    private var ghost: some View {
        ZStack {
            Text(leading.title).font(leading.isStrong ? Grundriss.strong : Grundriss.body)
            if let trailing { Text(trailing.title).font(trailing.isStrong ? Grundriss.strong : Grundriss.body) }
        }
        .lineLimit(1)
        .fixedSize()
        .hidden()
        .accessibilityHidden(true)
    }

    private func button(_ item: Knopf) -> some View {
        Button(action: item.action) {
            Text(item.title)
                .font(item.isStrong ? Grundriss.strong : Grundriss.body)
                .foregroundStyle(item.isEnabled ? Grundriss.ink : Grundriss.mute)
                .lineLimit(1)
                .frame(minHeight: PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!item.isEnabled)
        .accessibilityIdentifier(item.identifier)
    }
}

/// Runder Knopf, 44 groß, überall gleich.
struct RundKnopf: View {
    let symbol: String
    let label: String
    var isEnabled = true
    /// Auf einem Foto: weiß mit weichem Schatten, auch im Dunkeln.
    var isOnPhoto = false
    let action: () -> Void

    var body: some View {
        Button(action: action) { RundZeichen(symbol: symbol, isEnabled: isEnabled, isOnPhoto: isOnPhoto) }
            .buttonStyle(.plain)
            .disabled(!isEnabled)
            .accessibilityLabel(label)
    }
}

/// Nur das Aussehen des runden Knopfs (auch für Teilen-Knöpfe von iOS).
struct RundZeichen: View {
    let symbol: String
    var isEnabled = true
    var isOnPhoto = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle((isOnPhoto ? Color(hex: Grundriss.inkHex) : Grundriss.ink).opacity(isEnabled ? 1 : 0.35))
            .frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget)
            .background {
                if isOnPhoto {
                    Circle().fill(Color.white).shadow(color: .black.opacity(0.16), radius: 6, y: 1)
                } else {
                    Circle().fill(Grundriss.card)
                }
            }
            .contentShape(Circle())
    }
}

/// Angabe mit Minus und Plus rechts. VoiceOver bedient sie als einen Regler.
struct StufenZeile: View {
    let title: String
    let value: String
    var canLower = true
    var canRaise = true
    /// Wert zwischen den Knöpfen statt unter dem Namen.
    var isCompact = false
    let onChange: (Int) -> Void
    /// Antippen des Werts öffnet die genaue Eingabe.
    var onEnter: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        AdaptiveRow(alignment: .center, spacing: 10) {
            if isCompact {
                Text(title).font(Grundriss.body)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(Grundriss.small).foregroundStyle(Grundriss.mute)
                    if let onEnter {
                        Button(action: onEnter) {
                            HStack(spacing: 6) {
                                Text(value).font(Grundriss.strong)
                                Image(systemName: "pencil").font(.system(size: 13, weight: .semibold)).foregroundStyle(Grundriss.mute)
                            }
                            .frame(minHeight: 28)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text(value).font(Grundriss.strong)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            HStack(spacing: 10) {
                RundKnopf(symbol: "minus", label: "−", isEnabled: canLower) { onChange(-1) }
                if isCompact { Text(value).font(Grundriss.strong).monospacedDigit().lineLimit(1).frame(minWidth: 64) }
                RundKnopf(symbol: "plus", label: "+", isEnabled: canRaise) { onChange(1) }
            }
        }
        .padding(.vertical, isCompact ? 3 : 8)
        .frame(minHeight: 50)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if canRaise { onChange(1) }
            case .decrement: if canLower { onChange(-1) }
            @unknown default: break
            }
        }
        .accessibilityActions { if let onEnter { Button(T("layout.enter"), action: onEnter) } }
    }
}

/// Zeile mit Angabe rechts und Pfeil; Antippen öffnet etwas.
struct AngabeZeile: View {
    let title: String
    var value = ""
    var color: Color = Grundriss.ink
    var showsArrow = true
    var arrow = "chevron.right"
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 8) {
            AdaptiveRow(alignment: .center, spacing: 12) {
                Text(title).foregroundStyle(color)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                if !value.isEmpty {
                    Text(value).foregroundStyle(Grundriss.mute)
                        .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                }
            }
            if showsArrow {
                Image(systemName: arrow).font(.system(size: 13, weight: .semibold)).foregroundStyle(Grundriss.mute)
                    .accessibilityHidden(true)
            }
        }
        .font(Grundriss.body)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Umschalter mit zwei Hälften, 44 hoch.
struct Umschalter<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                let isOn = options[index].value == selection
                Button { selection = options[index].value } label: {
                    Text(options[index].title)
                        .font(isOn ? Grundriss.strong : Grundriss.body)
                        .foregroundStyle(isOn ? Grundriss.ink : Grundriss.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background {
                            if isOn { Capsule().fill(Grundriss.raised).shadow(color: .black.opacity(0.10), radius: 2.5, y: 1) }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(3)
        .frame(height: typeSize.isAccessibilitySize ? 60 : 44)
        .background(Capsule().fill(Grundriss.card))
    }
}

/// Haarlinie über die ganze Breite.
struct Hairline: View {
    var color: Color = Grundriss.line
    var body: some View {
        Rectangle().fill(color).frame(height: Grundriss.hairline).accessibilityHidden(true)
    }
}

/// Überschrift eines Abschnitts, 20 pt.
struct Abschnitt: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Grundriss.heading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Großer Titel einer Seite.
struct GrundrissTitle: View {
    let title: String
    var font: Font = Grundriss.title

    var body: some View {
        Text(title)
            .font(font)
            .tracking(-0.8)
            .foregroundStyle(Grundriss.ink)
            .minimumScaleFactor(0.7)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Eingabefeld im Kasten, der Name steht klein darüber.
struct EingabeFeld: View {
    let title: String
    @Binding var text: String
    var placeholder = ""
    /// Betrag in Euro; Cent werden beim Übernehmen gerundet.
    var isAmount = false
    var identifier = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Grundriss.small).foregroundStyle(Grundriss.mute).fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            HStack(spacing: 6) {
                TextField(placeholder, text: $text, axis: isAmount ? .horizontal : .vertical)
                    .keyboardType(isAmount ? .decimalPad : .default)
                    .font(Grundriss.strong)
                    .accessibilityLabel(title)
                    .accessibilityIdentifier(identifier)
                if isAmount { Text("€").font(Grundriss.strong).foregroundStyle(Grundriss.mute).accessibilityHidden(true) }
            }
            .frame(minHeight: 28)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Breiter Pillen-Knopf: schwarz für den nächsten Schritt der Seite, blau nur für den Knopf, der etwas erledigt.
struct GrundrissButtonStyle: ButtonStyle {
    var isDone = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    private var front: Color { isEnabled ? (isDone ? Grundriss.onDone : Grundriss.onInk) : Grundriss.mute }
    private var fill: Color { isEnabled ? (isDone ? Grundriss.done : Grundriss.ink) : Grundriss.disabled }

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.label
                .font(Grundriss.strong)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
        }
        .foregroundStyle(front)
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .frame(height: typeSize.isAccessibilitySize ? 78 : 54)
        .background(Capsule().fill(fill))
        .contentShape(Capsule())
        .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Zweiter Knopf: ruhige hellgraue Pille, dunkle Schrift.
struct GrundrissQuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Grundriss.strong)
            .foregroundStyle(Grundriss.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(RoundedRectangle(cornerRadius: 27, style: .continuous).fill(Grundriss.card))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Dritter Knopf: nur Schrift, mittig.
struct GrundrissLinkButtonStyle: ButtonStyle {
    var alignment: Alignment = .center

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Grundriss.strong)
            .foregroundStyle(Grundriss.ink)
            .multilineTextAlignment(alignment == .center ? .center : .leading)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: alignment)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == GrundrissButtonStyle {
    static var grundriss: GrundrissButtonStyle { GrundrissButtonStyle() }
    /// Hakt etwas ab: blau.
    static var grundrissDone: GrundrissButtonStyle { GrundrissButtonStyle(isDone: true) }
}

extension ButtonStyle where Self == GrundrissQuietButtonStyle {
    static var grundrissQuiet: GrundrissQuietButtonStyle { GrundrissQuietButtonStyle() }
}

extension ButtonStyle where Self == GrundrissLinkButtonStyle {
    static var grundrissLink: GrundrissLinkButtonStyle { GrundrissLinkButtonStyle() }
}

/// Nebeneinander, bei den Bedienungshilfe-Größen untereinander, damit kein Wort mitten im Wort umbricht.
struct AdaptiveRow<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    var alignment: VerticalAlignment = .firstTextBaseline
    var spacing: CGFloat = 12
    @ViewBuilder let content: () -> Content

    var body: some View {
        if size.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) { content() }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) { content() }
        }
    }
}

extension View {
    /// Seite ohne Titelleiste: Inhalt läuft beim Rollen nicht unter Uhr und Statusleiste.
    func statusBarShield() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Grundriss.bg, ignoresSafeAreaEdges: .top)
        }
    }
}
