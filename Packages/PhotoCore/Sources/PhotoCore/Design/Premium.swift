import SwiftUI

// Bausteine für die strenge Gestaltung nach docs/design/PREMIUM_LEITFADEN.md (Messlatte Nr. 39):
// eine Akzentfarbe ohne Verlauf, vier Textrollen, festes Raster, gruppierte Listen, ruhige Zustände, dünne Diagramme.
// Eine App schaltet sie mit `Theme.premium(accent:)` ein. Apps ohne diese Gestaltung bleiben unverändert.

/// Feste Maße des Leitfadens.
public enum PremiumMetrics {
    /// Außenrand und Polster in Karten.
    public static let outer: CGFloat = 16
    /// Abstand zwischen eng Verwandtem.
    public static let tight: CGFloat = 8
    /// Polster einer Listenzeile oben und unten.
    public static let row: CGFloat = 12
    /// Abstand zwischen Abschnitten.
    public static let section: CGFloat = 24
    /// Abstand zwischen Zahl und Einheit.
    public static let unitGap: CGFloat = 4

    public static let cardRadius: CGFloat = 16
    public static let buttonRadius: CGFloat = 12
    public static let tagRadius: CGFloat = 8

    /// Mindesthöhe der Haupttaste und jeder Tippfläche.
    public static let buttonHeight: CGFloat = 50
    public static let tapTarget: CGFloat = 44
}

/// Dauern für Bewegung. Bei „Bewegung reduzieren" bleibt nur eine kurze Überblendung.
public enum Motion {
    /// Loslassen einer Taste.
    public static let release: Double = 0.12
    /// Auswahl und Wertwechsel.
    public static let select: Double = 0.18
    /// Eigener räumlicher Übergang, ohne Nachfedern.
    public static let spatial: Double = 0.28

    public static var releaseAnimation: Animation { .easeOut(duration: release) }
    public static var selectAnimation: Animation { .easeInOut(duration: select) }
    /// Räumlicher Übergang; mit „Bewegung reduzieren" nur eine kurze Überblendung (die Ansicht nutzt dann `.opacity`).
    public static func spatialAnimation(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: select) : .easeInOut(duration: spatial)
    }
}

/// Die vier Textrollen. Alle wachsen mit der eingestellten Schriftgröße. Hat die App eine eigene Schrift (`Theme.typeface`), gilt sie auch hier.
public enum TextRole: Sendable {
    /// Titel einer Ansicht: 34 fett.
    case title
    /// Kennzahl: 32 halbfett, tabellarische Ziffern.
    case figure
    /// Inhalt: 17 normal.
    case body
    /// Betonter Inhalt für Abschnitte und Tasten: 17 halbfett.
    case bodyStrong
    /// Zusatz: 13 normal.
    case note
}

private struct TextRoleModifier: ViewModifier {
    @Environment(\.theme) private var theme
    let role: TextRole
    /// 32 Punkt gibt es nicht als Systemstufe: aus „Titel 1" (28) hochgerechnet, wächst damit wie dieser.
    @ScaledMetric(relativeTo: .title) private var figureSize: CGFloat = 32

    func body(content: Content) -> some View {
        switch role {
        case .title:
            content.font(theme.typeface?.font(.largeTitle, weight: .bold) ?? Font.system(.largeTitle, weight: .bold))
        case .figure:
            content.font(theme.typeface.map { $0.fixed(figureSize) }
                         ?? Font.system(size: figureSize, weight: .semibold)).monospacedDigit()
        case .body:
            content.font(theme.typeface?.font(.body, weight: .regular) ?? Font.system(.body)).monospacedDigit()
        case .bodyStrong:
            content.font(theme.typeface?.font(.body, weight: .semibold) ?? Font.system(.body, weight: .semibold)).monospacedDigit()
        case .note:
            content.font(theme.typeface?.font(.footnote, weight: .regular) ?? Font.system(.footnote)).monospacedDigit()
        }
    }
}

public extension View {
    /// Setzt eine der vier Textrollen (Größe, Gewicht, tabellarische Ziffern).
    func textRole(_ role: TextRole) -> some View {
        modifier(TextRoleModifier(role: role))
    }
}

/// Für Bausteine des Kerns: bei strenger Gestaltung eine der vier Textrollen, sonst die bisherige Schrift.
private struct RoleOrFont: ViewModifier {
    @Environment(\.theme) private var theme
    let classic: Font
    let role: TextRole

    func body(content: Content) -> some View {
        if theme.system == .premium {
            content.textRole(role)
        } else {
            content.font(classic)
        }
    }
}

extension View {
    /// Bisherige Schrift; bei strenger Gestaltung stattdessen die Textrolle.
    func font(_ classic: Font, premium role: TextRole) -> some View {
        modifier(RoleOrFont(classic: classic, role: role))
    }

    /// Farbiger Schatten unter Tasten; bei strenger Gestaltung entfällt er.
    func accentGlow(_ theme: Theme, opacity: Double, radius: CGFloat, y: CGFloat = 0) -> some View {
        shadow(color: theme.system == .premium ? .clear : theme.accent.opacity(opacity),
               radius: theme.system == .premium ? 0 : radius, y: theme.system == .premium ? 0 : y)
    }
}

/// Zahl mit Einheit: Die Einheit ist kleiner und leiser als die Zahl. Als Kennzahl (groß) oder im Fließtext.
public struct FigureText: View {
    let value: String
    let unit: String?
    let role: TextRole

    public init(_ value: String, unit: String? = nil, role: TextRole = .figure) {
        self.value = value
        self.unit = unit
        self.role = role
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: PremiumMetrics.unitGap) {
            Text(value).textRole(role).foregroundStyle(.primary)
            if let unit {
                Text(unit).textRole(role == .figure ? .body : .note).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Gruppierte Liste: eine ruhige Fläche mit Trennlinien statt eines Kartenstapels. Ohne Schatten.
/// Mit einer Sammlung (`GroupedSection("Heute", items) { … }`) kommen die Trennlinien von selbst;
/// bei frei gebautem Inhalt setzt die App `GroupedDivider()` zwischen die Zeilen.
public struct GroupedSection<Content: View>: View {
    let header: String?
    let footer: String?
    let content: Content

    public init(_ header: String? = nil, footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.header = header
        self.footer = footer
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            if let header {
                Text(header).textRole(.bodyStrong)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 0) { content }
                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
                .clipShape(RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
            if let footer {
                Text(footer).textRole(.note).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Feine Trennlinie zwischen Zeilen einer gruppierten Liste, eingerückt auf die Textkante.
public struct GroupedDivider: View {
    public init() {}
    public var body: some View {
        Divider().padding(.leading, PremiumMetrics.outer)
    }
}

/// Zeilen einer Sammlung mit Trennlinien dazwischen (Inhalt einer `GroupedSection`).
public struct GroupedRows<Data: RandomAccessCollection, Row: View>: View where Data.Element: Identifiable {
    let data: Data
    let row: (Data.Element) -> Row

    public init(_ data: Data, @ViewBuilder row: @escaping (Data.Element) -> Row) {
        self.data = data
        self.row = row
    }

    public var body: some View {
        let lastID = data.last?.id
        ForEach(data) { item in
            row(item)
            if item.id != lastID { GroupedDivider() }
        }
    }
}

/// Zeile einer gruppierten Liste: Bild links, Name und Zusatz in der Mitte, Wert rechts.
/// Bei großer Schrift rutscht der Wert unter den Namen. Mit `action` ist die ganze Zeile tippbar.
public struct GroupedRow<Leading: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let title: String
    let detail: String?
    let value: String?
    let unit: String?
    let showsChevron: Bool
    let action: (() -> Void)?
    let leading: Leading

    public init(
        _ title: String, detail: String? = nil, value: String? = nil, unit: String? = nil,
        showsChevron: Bool = false, action: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading
    ) {
        self.title = title
        self.detail = detail
        self.value = value
        self.unit = unit
        self.showsChevron = showsChevron
        self.action = action
        self.leading = leading()
    }

    public var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(RowPressStyle())
        } else {
            row
        }
    }

    private var stacksValue: Bool { dynamicTypeSize >= .accessibility1 }

    private var row: some View {
        HStack(alignment: .center, spacing: PremiumMetrics.row) {
            leading
            VStack(alignment: .leading, spacing: 2) {
                Text(title).textRole(.body).foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail {
                    Text(detail).textRole(.note).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if stacksValue { valueView }
            }
            Spacer(minLength: PremiumMetrics.tight)
            if !stacksValue { valueView.layoutPriority(1) }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, PremiumMetrics.outer)
        .padding(.vertical, PremiumMetrics.row)
        .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var valueView: some View {
        if let value {
            FigureText(value, unit: unit, role: .body)
        }
    }
}

public extension GroupedRow where Leading == EmptyView {
    init(
        _ title: String, detail: String? = nil, value: String? = nil, unit: String? = nil,
        showsChevron: Bool = false, action: (() -> Void)? = nil
    ) {
        self.init(title, detail: detail, value: value, unit: unit, showsChevron: showsChevron, action: action) { EmptyView() }
    }
}

/// Druckzustand einer Listenzeile: sofort sichtbar, kurz ausklingend.
private struct RowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Color.primary.opacity(0.06) : Color.clear)
            .animation(.easeOut(duration: Motion.release), value: configuration.isPressed)
    }
}

/// Gestalteter Rand-Zustand einer Ansicht: leer, Laden, Fehler, ohne Netz. Ruhig, mit genau einem nächsten Schritt.
public struct StateNotice: View {
    public enum Kind: Sendable {
        case empty
        case loading
        case error
        case offline
    }

    let kind: Kind
    let title: String
    let message: String?
    let actionTitle: String?
    let action: (() -> Void)?
    let symbol: String?

    /// `symbol`: eigenes Systemsymbol für „leer"; sonst wählt der Baustein ein passendes.
    public init(_ kind: Kind, title: String, message: String? = nil, symbol: String? = nil,
                actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.kind = kind
        self.title = title
        self.message = message
        self.symbol = symbol
        self.actionTitle = actionTitle
        self.action = action
    }

    private var symbolName: String {
        if let symbol { return symbol }
        switch kind {
        case .empty: return "tray"
        case .loading: return "hourglass"
        case .error: return "exclamationmark.triangle"
        case .offline: return "wifi.slash"
        }
    }

    public var body: some View {
        VStack(spacing: PremiumMetrics.row) {
            if kind == .loading {
                ProgressView().controlSize(.regular)
            } else {
                Image(systemName: symbolName)
                    .font(.system(size: 28, weight: .regular))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            Text(title).textRole(.bodyStrong).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let message {
                Text(message).textRole(.note).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.secondary)
                    .padding(.top, PremiumMetrics.tight)
            }
        }
        .padding(PremiumMetrics.section)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }
}

/// Ein Messpunkt im Verlauf. `value == nil` ist eine Lücke (nicht erfasst) und bleibt als Lücke sichtbar.
public struct TrendPoint: Identifiable, Equatable, Sendable {
    public let date: Date
    public let value: Double?
    public var id: Date { date }

    public init(date: Date, value: Double?) {
        self.date = date
        self.value = value
    }
}

/// Rechnet Messpunkte in Linienstücke um: Lücken trennen die Linie, eine einzelne Messung bleibt ein Punkt.
public enum TrendMath {
    /// Zusammenhängende Stücke (Indizes in `points`), jeweils mindestens ein Messwert.
    public static func segments(_ points: [TrendPoint]) -> [[Int]] {
        var result: [[Int]] = []
        var current: [Int] = []
        for (index, point) in points.enumerated() {
            if point.value != nil {
                current.append(index)
            } else if !current.isEmpty {
                result.append(current)
                current = []
            }
        }
        if !current.isEmpty { result.append(current) }
        return result
    }

    /// Wertebereich mit etwas Luft; bei nur einem Wert ein kleiner Bereich um ihn herum.
    public static func range(_ points: [TrendPoint]) -> ClosedRange<Double>? {
        let values = points.compactMap(\.value)
        guard let low = values.min(), let high = values.max() else { return nil }
        if high - low < 0.0001 {
            let pad = max(abs(high) * 0.02, 0.5)
            return (low - pad)...(high + pad)
        }
        let pad = (high - low) * 0.12
        return (low - pad)...(high + pad)
    }

    /// Lage eines Wertes von 0 (unten) bis 1 (oben).
    public static func position(_ value: Double, in range: ClosedRange<Double>) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0.5 }
        return min(1, max(0, (value - range.lowerBound) / span))
    }
}

/// Verlauf als dünne Linie mit Messpunkten. Messgröße und Zeitraum stehen am Wert, Lücken bleiben sichtbar,
/// eine einzelne Messung ist ein Punkt ohne Linie. Farbe gedämpft, nie die Akzentfarbe der Tasten.
public struct TrendChart: View {
    let points: [TrendPoint]
    let latestText: String?
    let caption: String?
    let emptyText: String
    let color: Color
    let height: CGFloat

    /// - Parameters:
    ///   - latestText: letzter Wert mit Einheit, z. B. „72,4 kg".
    ///   - caption: Messgröße und Zeitraum, z. B. „Gewicht · letzte 4 Wochen".
    ///   - emptyText: Satz, wenn noch keine Messung da ist (sagt, was fehlt).
    public init(points: [TrendPoint], latestText: String? = nil, caption: String? = nil, emptyText: String,
                color: Color = Color(uiColor: .systemGray), height: CGFloat = 120) {
        self.points = points
        self.latestText = latestText
        self.caption = caption
        self.emptyText = emptyText
        self.color = color
        self.height = height
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            if let latestText {
                Text(latestText).textRole(.bodyStrong)
            }
            if let caption {
                Text(caption).textRole(.note).foregroundStyle(.secondary)
            }
            if let range = TrendMath.range(points) {
                GeometryReader { proxy in
                    plot(in: proxy.size, range: range)
                }
                .frame(height: height)
                .accessibilityHidden(true)
            } else {
                Text(emptyText).textRole(.note).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: height, alignment: .center)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func location(_ index: Int, in size: CGSize, range: ClosedRange<Double>) -> CGPoint {
        let inset: CGFloat = 5
        let width = max(size.width - inset * 2, 1)
        let x = points.count > 1 ? inset + width * CGFloat(index) / CGFloat(points.count - 1) : size.width / 2
        let share = TrendMath.position(points[index].value ?? range.lowerBound, in: range)
        let y = inset + (size.height - inset * 2) * CGFloat(1 - share)
        return CGPoint(x: x, y: y)
    }

    private func plot(in size: CGSize, range: ClosedRange<Double>) -> some View {
        let segments = TrendMath.segments(points)
        return ZStack {
            // Zurückhaltende Grundlinie.
            Path { path in
                path.move(to: CGPoint(x: 0, y: size.height - 0.5))
                path.addLine(to: CGPoint(x: size.width, y: size.height - 0.5))
            }
            .stroke(Color.secondary.opacity(0.25), lineWidth: 0.5)
            // Linie nur zwischen aufeinanderfolgenden Messungen; Lücken bleiben offen.
            Path { path in
                for segment in segments where segment.count > 1 {
                    path.move(to: location(segment[0], in: size, range: range))
                    for index in segment.dropFirst() {
                        path.addLine(to: location(index, in: size, range: range))
                    }
                }
            }
            .stroke(color, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            // Jede Messung als Punkt.
            ForEach(segments.flatMap { $0 }, id: \.self) { index in
                Circle()
                    .fill(color)
                    .frame(width: 5, height: 5)
                    .position(location(index, in: size, range: range))
            }
        }
    }
}
