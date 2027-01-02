import SwiftUI
import ImageIO
import PhotoCore

/// Gestaltung „Farbe ist Wasser“ (Meisterentwurf 25.12.2026): Das eigene Foto ist die Anzeige, randlos und ohne Rahmen.
/// Farben haben feste Bedeutung: Blau = gießen, Orangerot = giftig, Jade = Hauptknopf. Alle Werte stehen hier.
enum Herb {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    static let sheet = dynamic(0xFFFFFF, 0x0D1110)
    static let card = dynamic(0xF1F5F3, 0x1A201E)
    /// Gewählter Umschalter: in beiden Aussehen heller als seine Fläche.
    static let raised = dynamic(0xFFFFFF, 0x3A4641)
    static let ink = dynamic(0x121815, 0xF2F5F3)
    static let mute = dynamic(0x5C6863, 0x9DAAA4)
    static let line = dynamic(0xE6EBE8, 0x242B28)
    static let jade = dynamic(0x12805C, 0x3FBF8F)
    static let onJade = dynamic(0xFFFFFF, 0x06231A)
    /// Helle Tönung des Akzents.
    static let tint = dynamic(0xE3F3EC, 0x12291F)
    static let water = dynamic(0x0E73AE, 0x5DB8EA)
    static let onWater = dynamic(0xFFFFFF, 0x06202F)
    /// Warnschrift auf dem Seitengrund.
    static let warn = dynamic(0xC23B10, 0xFF9A78)
    /// Giftig: Fläche mit weißer Schrift, hell wie dunkel gleich.
    static let toxic = Color(hex: 0xC23B10)
    static let mild = Color(hex: 0xFDEBE4)
    static let onMild = Color(hex: 0x8F2A0A)
    /// „leicht giftig“ im Giftfeld: im Dunkeln dunkel getönt, damit „giftig“ daneben mehr auffällt.
    static let mildField = dynamic(0xFDEBE4, 0x3B1A10)
    static let onMildField = dynamic(0x8F2A0A, 0xFFB8A0)
    /// „leicht giftig“ im Giftfeld der neuen Gestaltung: kräftiges Gelborange, hell wie dunkel. Blass wirkte das Feld abgeschaltet.
    static let mildStrong = Color(hex: 0xF5B041)
    static let onMildStrong = Color(hex: 0x3A1D00)
    /// Schrift auf weißen Schildern, unabhängig vom Aussehen des iPhones.
    static let shieldInk = Color(hex: 0x121815)
    /// Abdunklung hinter weißer Schrift auf Fotos.
    static let shade = Color(hex: 0x0A1A12)
    static let radius: CGFloat = 20
}

/// Feine Trennlinie (Haarlinie).
struct HairLine: View {
    var body: some View {
        Rectangle().fill(Herb.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Schriften: iOS-Systemschrift. Alle Größen hängen an den Textstilen von iOS und wachsen mit der eingestellten Schriftgröße.
enum HerbFont {
    /// Textstil, der der Entwurfsgröße am nächsten liegt.
    static func style(_ size: CGFloat) -> Font.TextStyle {
        switch size {
        case ..<12: return .caption2
        case ..<13: return .caption
        case ..<14: return .footnote
        case ..<16: return .subheadline
        case ..<17: return .callout
        case ..<19: return .body
        case ..<22: return .title3
        case ..<26: return .title2
        case ..<32: return .title
        default: return .largeTitle
        }
    }

    static func scaled(_ size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        .system(style(size), design: design, weight: weight)
    }

    static func name(_ size: CGFloat) -> Font { scaled(size, weight: .semibold) }

    static func botanical(_ size: CGFloat) -> Font { scaled(size).italic() }

    static func text(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        scaled(size, weight: weight == .regular ? .regular : (weight == .bold || weight == .heavy ? .semibold : .medium))
    }
}

/// Genaue Entwurfsgröße, die mitwächst, höchstens bis `cap`.
private struct SizedFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight
    private let cap: CGFloat

    init(size: CGFloat, weight: Font.Weight, cap: CGFloat) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: HerbFont.style(size))
        self.weight = weight
        self.cap = cap
    }

    func body(content: Content) -> some View {
        content.font(.system(size: min(size, cap), weight: weight))
    }
}

extension View {
    func herbFont(_ size: CGFloat, _ weight: Font.Weight = .semibold, cap: CGFloat = .infinity) -> some View {
        modifier(SizedFont(size: size, weight: weight, cap: cap))
    }

    /// Hintergrund der Seiten.
    func herbSheet() -> some View {
        background(Herb.sheet.ignoresSafeArea())
    }
}

/// Keine Silbentrennung („Gift-notruf“): Für Indonesisch hat iOS kein Trennwörterbuch. Bei sehr großer Schrift bleibt die Trennung an,
/// sonst brächen überlange Wörter ohne Strich mitten durch; `always` schaltet sie auch dort ab.
struct WholeWords: ViewModifier {
    var always = false
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.typesettingLanguage(Locale.Language(identifier: "id"), isEnabled: always || !typeSize.isAccessibilitySize)
    }
}

/// Seitentitel: 32 Punkt, zwei Zeilen möglich, wächst bis 44.
struct PageTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .herbFont(32, cap: 44)
            .tracking(-0.7)
            .foregroundStyle(Herb.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Name groß auf dem Foto. Passt das längste Wort nicht in die Breite, wird der ganze Name kleiner, statt mitten im Wort umzubrechen.
struct HeroName: View {
    let text: String
    let wanted: CGFloat
    let width: CGFloat
    @ScaledMetric(relativeTo: .largeTitle) private var scale: CGFloat = 1

    var body: some View {
        let size = Self.size(for: text, wanted: min(wanted * scale, 56), width: width)
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.025 * size)
            .lineLimit(4)
            .minimumScaleFactor(0.5)
            .modifier(WholeWords(always: true))
            .accessibilityAddTraits(.isHeader)
    }

    /// Größte Schrift bis `wanted`, in der jedes Wort mit 6 % Luft in eine Zeile passt.
    static func size(for text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: 100, weight: .semibold)
        let words: [String] = text.split(whereSeparator: { $0.isWhitespace }).map { String($0) }
        let widest: CGFloat = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        guard widest > 0, width > 0 else { return wanted }
        let fitting: CGFloat = width / (widest * 1.06) * 100
        return min(wanted, fitting)
    }
}

/// Heutiger Tag, vom Hauptbereich gesetzt: springt um Mitternacht und bei der Rückkehr in die App mit.
private struct HerbTodayKey: EnvironmentKey {
    static var defaultValue: Date { .now }
}

extension EnvironmentValues {
    var herbToday: Date {
        get { self[HerbTodayKey.self] }
        set { self[HerbTodayKey.self] = newValue }
    }
}

/// Nebeneinander; bei sehr großer Schrift untereinander, damit kein Wort zerbricht.
struct Adaptive<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 12
    @ViewBuilder var content: Content

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: min(spacing, 10)))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
    }
}

/// Kleine Überschrift in Grau.
struct FieldLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(HerbFont.scaled(13, weight: .medium))
            .foregroundStyle(Herb.mute)
    }
}

/// Abschnittskopf in Schriftfarbe.
struct SectionTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(HerbFont.scaled(20, weight: .semibold))
            .foregroundStyle(Herb.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Wie sicher die Bestimmung ist, in Worten. Auch die höchste Stufe bleibt eine Einschätzung: nie „sicher“.
enum Certainty {
    static func label(_ level: Int) -> String {
        switch level {
        case 3: return T("conf.high")
        case 2: return T("conf.medium")
        default: return T("conf.low")
        }
    }
}

/// Kleine Pille mit getönter Fläche („offen“, „geplant“).
struct Stamp: View {
    let text: String
    var color: Color = Herb.jade

    var body: some View {
        Text(text)
            .font(HerbFont.scaled(13, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.12)))
    }
}

/// Ruhige Fläche für einen Abschnitt.
struct Sheet<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous).fill(Herb.card))
    }
}

/// Zeile mit Pfeil, die irgendwohin führt.
struct ArrowRow: View {
    let title: String
    var detail: String = ""
    var symbol: String?

    var body: some View {
        HStack(spacing: 12) {
            if let symbol {
                Image(systemName: symbol).font(HerbFont.scaled(17)).foregroundStyle(Herb.ink).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(HerbFont.scaled(17)).foregroundStyle(Herb.ink)
                if !detail.isEmpty { Text(detail).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Image(systemName: "chevron.right").font(HerbFont.scaled(13, weight: .semibold)).foregroundStyle(Herb.mute)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 10)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}

/// Rundes Kreuz zum Schließen, auf dem Foto dunkel, sonst auf ruhiger Fläche. Wächst nicht mit, damit es nichts verdeckt.
struct CloseCircle: View {
    var onPhoto = false
    /// Dunkler und mit weißem Rand: auch auf hellem oder unruhigem Laub gut zu finden.
    var strong = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(onPhoto ? Color.white : Herb.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(onPhoto ? Herb.shade.opacity(strong ? 0.88 : 0.62) : Herb.card))
                .overlay { if strong { Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5) } }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(coreText("common.close"))
    }
}

/// Hauptknopf in Pillenform. `water` = Gießen (blau), sonst Jade.
struct BlockButtonStyle: ButtonStyle {
    var water = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HerbFont.scaled(17, weight: .semibold))
            .foregroundStyle(water ? Herb.onWater : Herb.onJade)
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Capsule().fill(water ? Herb.water : Herb.jade))
            .opacity(configuration.isPressed ? 0.85 : (isEnabled ? 1 : 0.7))
            .contentShape(Capsule())
    }
}

/// Zweitknopf: helle Pille.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HerbFont.scaled(17, weight: .semibold))
            .foregroundStyle(Herb.ink)
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Capsule().fill(Herb.card))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }
}

// MARK: Gift

/// Das eine Giftschild für alle Fotos: schlimmste Einstufung, immer als Wort, bei allem außer „ungiftig“ mit Dreieck.
struct ToxicShield: View {
    let level: ToxicLevel
    let text: String

    init(_ toxicity: Toxicity) {
        level = toxicity.worst
        text = toxicity.shieldText
    }

    init(level: ToxicLevel, text: String) {
        self.level = level
        self.text = text
    }

    var body: some View {
        // Ein kurzes Wort wie „unbekannt“ rückt lieber enger zusammen, als sich zu trennen.
        ViewThatFits(in: .horizontal) {
            shield(size: 15, side: 11).fixedSize()
            shield(size: 14, side: 7).fixedSize()
            shield(size: 15, side: 11)
        }
    }

    private func shield(size: CGFloat, side: CGFloat) -> some View {
        HStack(spacing: 5) {
            if level != .safe { Image(systemName: "exclamationmark.triangle").accessibilityHidden(true) }
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .font(HerbFont.scaled(size, weight: .semibold))
        .foregroundStyle(level == .toxic ? Color.white : (level == .mild ? Herb.onMild : Herb.shieldInk))
        .multilineTextAlignment(.leading)
        .padding(.horizontal, side)
        .padding(.vertical, 4)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(level == .toxic ? Herb.toxic : (level == .mild ? Herb.mild : Color.white)))
    }
}

/// Giftfeld über die ganze Breite: Katze, Hund, Kinder, jede Stufe in ihrer Farbe; wer im Haushalt lebt, steht zuerst (bisherige Gestaltung: mit
/// Häuschen; neu nur vorgelesen, das Zeichen erklärte sich nicht).
/// Darunter, was passiert und was zu tun ist.
struct ToxicBand: View {
    let toxicity: Toxicity
    /// Fester Satz bei unsicherer Bestimmung oder widersprüchlichen Angaben: „wie giftig behandeln“; `nil` = nicht nötig.
    let caution: String?
    /// Haushalt im Profil geändert: sofort neu zeichnen.
    @AppStorage(Household.revisionKey) private var householdRevision = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Neue Gestaltung: niedrigere Felder, deren Breite sich nach dem Wort richtet.
    private let fitted: Bool

    /// Nur über die geprüfte Angabe (`shownToxicity`), nie direkt mit der Antwort der KI.
    init(_ analysis: PlantID, fitted: Bool = false) {
        self.fitted = fitted
        toxicity = analysis.shownToxicity
        caution = analysis.cautionKey.map { T($0) }
    }

    private struct Group: Identifiable {
        let id: String
        let name: String
        let level: ToxicLevel
        let isHome: Bool
    }

    private var groups: [Group] {
        let all = [
            Group(id: "cat", name: T("tox.cat.short"), level: toxicity.cats, isHome: Household.hasCat),
            Group(id: "dog", name: T("tox.dog.short"), level: toxicity.dogs, isHome: Household.hasDog),
            Group(id: "kids", name: T("tox.kids"), level: toxicity.humans, isHome: Household.hasKids)
        ]
        return all.filter(\.isHome) + all.filter { !$0.isHome }
    }

    private var hasUnknownAtHome: Bool { groups.contains { $0.isHome && $0.level == .unknown } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                VStack(spacing: 2) { ForEach(groups) { cell($0, leading: 20) } }
            } else if fitted {
                ViewThatFits(in: .horizontal) {
                    fittedRow(splitsWords: false)
                    fittedRow(splitsWords: true)
                    VStack(spacing: 2) { ForEach(groups) { cell($0, leading: 20) } }
                }
            } else {
                // Nur das erste Feld beginnt am Seitenrand: So behält „leicht giftig“ rechts Luft.
                HStack(spacing: 0) { ForEach(groups) { cell($0, leading: $0.id == groups.first?.id ? 20 : 12) } }
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: 6) {
                if let caution {
                    Text(caution).font(HerbFont.scaled(17, weight: .semibold)).foregroundStyle(Herb.ink)
                }
                if let detail {
                    Text(detail).foregroundStyle(Herb.ink)
                }
                if hasUnknownAtHome, let line = Household.householdLine(toxicity) {
                    Text(line).foregroundStyle(Herb.warn)
                }
                if detail != nil { PoisonHelpRow(outlined: fitted).padding(.top, fitted ? 2 : 0) }
            }
            .font(HerbFont.scaled(17))
            .modifier(WholeWords(always: true))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.top, detail == nil && !hasUnknownAtHome && caution == nil ? 0 : (fitted ? 12 : 14))
        }
        .id(householdRevision)
    }

    private func cell(_ group: Group, leading: CGFloat) -> some View {
        let colors = palette(group.level)
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                Text(group.name).font(HerbFont.scaled(15))
                    .accessibilityLabel(group.isHome && fitted ? group.name + ", " + T("tox.household.mark") : group.name)
                if group.isHome, !fitted {
                    Image(systemName: "house").font(HerbFont.scaled(13, weight: .semibold)).accessibilityLabel(T("tox.household.mark"))
                }
            }
            Text(group.level.label)
                .font(HerbFont.scaled(20, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(colors.text)
        .padding(.leading, leading)
        .padding(.trailing, 8)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 84, maxHeight: .infinity, alignment: .leading)
        .background(colors.ground)
        .accessibilityElement(children: .combine)
    }

    /// Drei Felder nebeneinander, jede Stufe in einer Zeile oder, wenn das zu breit ist, ein Wort je Zeile. Nie bricht ein Wort.
    private func fittedRow(splitsWords: Bool) -> some View {
        let shown = groups
        return FairRow {
            ForEach(shown) { fittedCell($0, leading: $0.id == shown.first?.id ? 20 : 12, splitsWords: splitsWords) }
        }
    }

    private func fittedCell(_ group: Group, leading: CGFloat, splitsWords: Bool) -> some View {
        let colors = palette(group.level)
        let label = group.level.label
        let lines: [String] = splitsWords ? label.split(separator: " ").map { String($0) } : [label]
        return VStack(alignment: .leading, spacing: 1) {
            Text(group.name).font(HerbFont.scaled(15, weight: .medium))
                .accessibilityLabel(group.isHome ? group.name + ", " + T("tox.household.mark") : group.name)
            ForEach(lines, id: \.self) { Text($0).font(HerbFont.scaled(20, weight: .semibold)) }
        }
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(colors.text)
        .padding(.leading, leading)
        .padding(.trailing, 8)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(colors.ground)
        .accessibilityElement(children: .combine)
    }

    private func palette(_ level: ToxicLevel) -> (ground: Color, text: Color) {
        switch level {
        case .toxic: return (Herb.toxic, .white)
        case .mild: return fitted ? (Herb.mildStrong, Herb.onMildStrong) : (Herb.mildField, Herb.onMildField)
        case .safe, .unknown: return (Herb.card, Herb.ink)
        }
    }

    /// Was passiert, dann der Rat. Ist alles ungiftig, braucht es keinen.
    private var detail: String? {
        guard toxicity.worst != .safe else { return nil }
        let help = T("tox.band.help")
        let note = toxicity.note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let last = note.last else { return help }
        return (".!?".contains(last) ? note : note + ".") + " " + help
    }
}

/// Felder nebeneinander, gleich breit. Braucht eines mehr, bekommt es seine Breite, und die übrigen teilen sich den Rest.
struct FairRow: Layout {
    static func widths(ideals: [CGFloat], total: CGFloat) -> [CGFloat] {
        var wide: Set<Int> = []
        while wide.count < ideals.count {
            let used: CGFloat = wide.reduce(0) { $0 + ideals[$1] }
            let share: CGFloat = max(0, total - used) / CGFloat(ideals.count - wide.count)
            let more = ideals.indices.filter { !wide.contains($0) && ideals[$0] > share }
            if more.isEmpty { return ideals.indices.map { wide.contains($0) ? ideals[$0] : share } }
            wide.formUnion(more)
        }
        return ideals
    }

    private func shares(_ subviews: Subviews, _ width: CGFloat?) -> [CGFloat] {
        let ideals: [CGFloat] = subviews.map { $0.sizeThatFits(.unspecified).width }
        guard let width, width.isFinite else { return ideals }
        return Self.widths(ideals: ideals, total: width)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let widths: [CGFloat] = shares(subviews, proposal.width)
        let heights: [CGFloat] = subviews.map { $0.sizeThatFits(.unspecified).height }
        return CGSize(width: widths.reduce(0, +), height: heights.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX
        for (view, width) in zip(subviews, shares(subviews, bounds.width)) {
            view.place(at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(width: width, height: bounds.height))
            x += width
        }
    }
}

// MARK: Fotos

/// Verkleinerte Fotos im Speicher: Die Fotowände zeichnen sonst bei jedem Rollen die vollen Bilder neu.
enum PhotoCache {
    private static let cache = NSCache<NSString, UIImage>()

    static func image(_ data: Data?, maxPixels: Int = 1200) -> UIImage? {
        guard let data, !data.isEmpty else { return nil }
        let key = "\(data.count)-\(data.suffix(64).hashValue)-\(maxPixels)" as NSString
        if let found = cache.object(forKey: key) { return found }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let small = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return UIImage(data: data) }
        let image = UIImage(cgImage: small)
        cache.setObject(image, forKey: key)
        return image
    }

    /// Mitgeliefertes Beispielfoto.
    static func demo(_ name: String, maxPixels: Int = 1200) -> UIImage? {
        let key = "demo-\(name)-\(maxPixels)" as NSString
        if let found = cache.object(forKey: key) { return found }
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg"), let data = try? Data(contentsOf: url),
              let image = Self.image(data, maxPixels: maxPixels) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Feines Linien-Blatt als Platzhalter, wenn kein Foto da ist.
struct LeafGlyph: View {
    var color: Color = Herb.jade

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

/// Breiten einer Reihe der Fotowand: 60 zu 40 und umgekehrt im Wechsel, dazwischen 2 Punkt.
enum WallRow {
    static func widths(row: Int, total: CGFloat) -> [CGFloat] {
        let share: CGFloat = row.isMultiple(of: 2) ? 0.6 : 0.4
        let first = ((total - 2) * share).rounded()
        return [first, max(0, total - 2 - first)]
    }
}

/// Zwei Fotos nebeneinander, 60 zu 40 und umgekehrt im Wechsel; ein einzelnes füllt die Breite.
struct PhotoWall<Item: Identifiable, Tile: View>: View {
    let items: [Item]
    let height: CGFloat
    @ViewBuilder let tile: (Item) -> Tile
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        LazyVStack(spacing: 2) {
            if typeSize.isAccessibilitySize {
                ForEach(items) { tile($0).frame(height: height) }
            } else {
                ForEach(Array(stride(from: 0, to: items.count, by: 2)), id: \.self) { start in
                    row(start).frame(height: height)
                }
            }
        }
    }

    @ViewBuilder private func row(_ start: Int) -> some View {
        if start + 1 < items.count {
            GeometryReader { proxy in
                let widths = WallRow.widths(row: start / 2, total: proxy.size.width)
                HStack(spacing: 2) {
                    tile(items[start]).frame(width: widths[0])
                    tile(items[start + 1]).frame(width: widths[1])
                }
            }
        } else {
            tile(items[start])
        }
    }
}

/// Weicher Streifen unter Uhrzeit und Navigationsleiste, damit beides auf jedem Foto lesbar bleibt.
struct TopVeil: View {
    let height: CGFloat

    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .mask(LinearGradient(stops: [.init(color: .black, location: 0.3), .init(color: .black.opacity(0.55), location: 0.65), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
            .frame(height: height)
            .frame(maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Platz unter dem Foto bis zum unteren Rand des ersten Bildes; damit bricht die Seite zwischen zwei Abschnitten um, nicht mitten im Titel.
private struct FirstBlockHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var firstBlockHeight: CGFloat {
        get { self[FirstBlockHeightKey.self] }
        set { self[FirstBlockHeightKey.self] = newValue }
    }
}

/// Füllt mindestens den Rest des ersten Bildes unter dem Foto (`PhotoPage`).
struct FirstBlock<Content: View>: View {
    @Environment(\.firstBlockHeight) private var height
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .frame(maxWidth: .infinity, minHeight: height, alignment: .topLeading)
    }
}

/// Seite, die mit einem randlosen Foto unter der Statusleiste beginnt.
struct PhotoPage<Header: View, Content: View>: View {
    let headerHeight: CGFloat
    /// Meldet, ob die Seite schon gerollt ist.
    var isScrolled: Binding<Bool>?
    /// So viel Höhe braucht der erste Block unter dem Foto; auf hohen iPhones wächst dafür das Foto. 0 = feste Höhe.
    var firstBlock: CGFloat = 0
    @ViewBuilder let header: (_ top: CGFloat) -> Header
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            // Sichtbare Höhe ohne feste Knöpfe unten.
            let visible = proxy.size.height + proxy.safeAreaInsets.top
            let photoHeight = firstBlock > 0 ? max(headerHeight, visible - firstBlock) : headerHeight
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header(proxy.safeAreaInsets.top).frame(height: photoHeight)
                    content.environment(\.firstBlockHeight, max(0, visible - photoHeight))
                }
                .background {
                    if let isScrolled {
                        GeometryReader { box in
                            let gone = box.frame(in: .global).minY < -24
                            Color.clear.onChange(of: gone, initial: true) { _, now in isScrolled.wrappedValue = now }
                        }
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .top) {
                TopVeil(height: proxy.safeAreaInsets.top + 12)
            }
        }
        .herbSheet()
    }
}
