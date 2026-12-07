import SwiftUI

/// GP-0080 (D250): Größte Schrift (Bedienungshilfen-Größen) in Stufe 2. Zahlen und Texte stehen dann untereinander,
/// Zeilengrenzen und Verkleinern fallen weg, damit nichts abgeschnitten wird. Bei normaler Schrift und in Stufe 1
/// bleibt alles wie bisher. Die Entscheidungen sind reine Funktionen, damit sie ohne Bildschirm prüfbar sind.
enum Z2XxlLayout {
    /// Untereinander statt nebeneinander: nur Stufe 2 und nur ab den Bedienungshilfen-Größen.
    static func stacked(for size: DynamicTypeSize, stage2: Bool) -> Bool {
        stage2 && stacked(for: size)
    }

    /// Nur die Schriftgröße: ab „Bedienungshilfen 1“ untereinander.
    static func stacked(for size: DynamicTypeSize) -> Bool { size.isAccessibilitySize }

    /// Eine Zahl bleibt auf einer Zeile (mit Verkleinern) nur, wo nicht untereinander gestellt wird; sonst darf sie umbrechen.
    static func keepsSingleLine(for size: DynamicTypeSize, stage2: Bool) -> Bool {
        !stacked(for: size, stage2: stage2)
    }

    /// Breite eines Symbol-Platzes: bei normaler Schrift fest, bei der größten Schrift nur als Mindestbreite.
    static func iconWidth(base: CGFloat, for size: DynamicTypeSize, stage2: Bool) -> CGFloat? {
        stacked(for: size, stage2: stage2) ? nil : base
    }

    /// Größte Schrift für Zeilen mit sieben Spalten, die nie untereinander passen (Tage der Woche).
    static func cappedRange(stage2: Bool) -> ClosedRange<DynamicTypeSize> {
        stage2 ? (DynamicTypeSize.xSmall...DynamicTypeSize.xxxLarge) : (DynamicTypeSize.xSmall...DynamicTypeSize.accessibility5)
    }
}

/// Stufe 2 und größte Schrift: Umschalter für Ansichten (liest Stufe 2 nur über `SurfaceStyle.isStage2`).
struct Z2XxlReader {
    let size: DynamicTypeSize
    var stacked: Bool { Z2XxlLayout.stacked(for: size, stage2: SurfaceStyle.isStage2()) }
}

/// Zwei Teile (z. B. Name und Zahl): nebeneinander wie bisher, bei größter Schrift in Stufe 2 untereinander.
struct Z2TwoPart<Leading: View, Trailing: View>: View {
    var alignment: VerticalAlignment = .center
    /// Abstand im Stapel (`nil` = Systemwert wie beim bisherigen `HStack`); `minGap` ist der Mindestabstand des Platzhalters.
    var spacing: CGFloat? = nil
    var minGap: CGFloat = 8
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if Z2XxlReader(size: typeSize).stacked {
            VStack(alignment: .leading, spacing: 2) {
                leading()
                trailing()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) {
                leading()
                Spacer(minLength: minGap)
                trailing()
            }
        }
    }
}

/// Reihe gleichwertiger Teile: nebeneinander wie bisher, bei größter Schrift in Stufe 2 untereinander.
struct Z2XxlStack<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat? = nil
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if Z2XxlReader(size: typeSize).stacked {
            VStack(alignment: .leading, spacing: spacing) { content() }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) { content() }
        }
    }
}

/// Eine Zeile mit Verkleinern wie bisher; bei größter Schrift in Stufe 2 darf der Text umbrechen (nichts wird abgeschnitten).
struct Z2NumberLine: ViewModifier {
    let minScale: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        if Z2XxlLayout.keepsSingleLine(for: typeSize, stage2: SurfaceStyle.isStage2()) {
            content.lineLimit(1).minimumScaleFactor(minScale)
        } else {
            content.lineLimit(nil).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// GP-0150 (D303): wie `Z2NumberLine`, nur mit einer Zeilengrenze größer als eins (Beschriftungen, Knöpfe); bei größter Schrift
/// in Stufe 2 fällt die Grenze samt Verkleinern weg, damit nichts abgeschnitten wird.
struct Z2WrapLine: ViewModifier {
    let limit: Int
    let minScale: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        if Z2XxlLayout.keepsSingleLine(for: typeSize, stage2: SurfaceStyle.isStage2()) {
            content.lineLimit(limit).minimumScaleFactor(minScale)
        } else {
            content.lineLimit(nil).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Symbol-Platz: fest wie bisher, bei größter Schrift in Stufe 2 nur Mindestbreite (das Symbol darf wachsen).
struct Z2IconSlot: ViewModifier {
    let base: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        if let width = Z2XxlLayout.iconWidth(base: base, for: typeSize, stage2: SurfaceStyle.isStage2()) {
            content.frame(width: width)
        } else {
            content.frame(minWidth: base)
        }
    }
}

extension View {
    /// Siehe `Z2NumberLine`.
    func z2NumberLine(minScale: CGFloat) -> some View { modifier(Z2NumberLine(minScale: minScale)) }
    /// Siehe `Z2WrapLine`.
    func z2WrapLine(_ limit: Int, minScale: CGFloat = 1) -> some View { modifier(Z2WrapLine(limit: limit, minScale: minScale)) }
    /// Siehe `Z2IconSlot`.
    func z2IconSlot(_ base: CGFloat) -> some View { modifier(Z2IconSlot(base: base)) }
}
