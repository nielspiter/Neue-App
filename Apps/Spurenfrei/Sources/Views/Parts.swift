import SwiftUI
import PhotoCore

/// Farben mit Bedeutung (Prüfrunde 26.12., D1): Rot heißt Treffer, Gelb heißt Spuren oder unsicher, Blaugrau heißt
/// "kein Treffer". Nie Grün, nie eine Entwarnung in Farbe. Alles andere ist Schrift auf Weiß.
/// Lauf 2, D6: Bei schwerer Allergie gibt es kein Gelb, Spuren und "möglich" sind dann rot (siehe `MarkTone`).
enum Palette {
    static let red = Color(hex: 0xC81E2C)
    static let yellow = Color(hex: 0xF2B705)
    static let blueGrey = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x9A / 255, green: 0xA8 / 255, blue: 0xBC / 255, alpha: 1)
        : UIColor(red: 0x44 / 255, green: 0x54 / 255, blue: 0x6A / 255, alpha: 1) })
    /// Gelb als Schrift auf Weiß wäre unlesbar: dafür ein dunkles Bernstein (über 4,5:1), dunkel das echte Gelb.
    static let amberInk = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xF2 / 255, green: 0xB7 / 255, blue: 0x05 / 255, alpha: 1)
        : UIColor(red: 0x80 / 255, green: 0x5A / 255, blue: 0x00 / 255, alpha: 1) })
    /// Rot als Schrift: dunkel etwas heller, damit es auf Schwarz lesbar bleibt.
    static let redInk = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xFF / 255, green: 0x6B / 255, blue: 0x75 / 255, alpha: 1)
        : UIColor(red: 0xC8 / 255, green: 0x1E / 255, blue: 0x2C / 255, alpha: 1) })
    /// Schrift fast schwarz (dunkel fast weiß).
    static let ink = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xF2 / 255, green: 0xF2 / 255, blue: 0xF5 / 255, alpha: 1)
        : UIColor(red: 0x15 / 255, green: 0x15 / 255, blue: 0x1B / 255, alpha: 1) })
    /// Helles, deckendes Gelb für "möglich" (ohne schwere Allergie). Deckend, damit es auch dunkel nicht oliv wirkt.
    static let paleYellow = Color(hex: 0xFBE38E)
    /// Nicht markierter Rest der Zutatenliste: hell #6B7080 (4,9:1 auf Weiß), dunkel #8A8F9A (6,5:1 auf Schwarz).
    static let rest = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x8A / 255, green: 0x8F / 255, blue: 0x9A / 255, alpha: 1)
        : UIColor(red: 0x6B / 255, green: 0x70 / 255, blue: 0x80 / 255, alpha: 1) })
    /// Erklärender Text in eigenen Zeilen (Schutzplan): hell #5E6370, dunkel #A3A8B3.
    static let secondaryInk = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xA3 / 255, green: 0xA8 / 255, blue: 0xB3 / 255, alpha: 1)
        : UIColor(red: 0x5E / 255, green: 0x63 / 255, blue: 0x70 / 255, alpha: 1) })
    /// Sehr helles kühles Grau für Flächen (Sucher, Lücken).
    static let surface = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x1C / 255, green: 0x1D / 255, blue: 0x22 / 255, alpha: 1)
        : UIColor(red: 0xF6 / 255, green: 0xF7 / 255, blue: 0xF9 / 255, alpha: 1) })
    static let line = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x2C / 255, green: 0x2D / 255, blue: 0x33 / 255, alpha: 1)
        : UIColor(red: 0xEC / 255, green: 0xED / 255, blue: 0xF0 / 255, alpha: 1) })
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

/// Kopf des Ergebnisses: "Nicht für dich" groß, darunter in einer Zeile, was getroffen wurde. Keine Kästen,
/// keine Pillen; die Treffer selbst stehen markiert in der Zutatenliste darunter.
struct VerdictHeader: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    let personName: String?
    let productName: String
    let brand: String

    var body: some View {
        let style = VerdictStyle(verdict, theme: theme)
        let summary = VerdictStyle.summary(verdict)
        VStack(alignment: .leading, spacing: 8) {
            if !productName.isEmpty {
                Text([brand, productName].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(theme.font(.subheadline, weight: .medium))
                    .foregroundStyle(Color.readableSecondary)
                    .lineLimit(2)
            }
            Text(VerdictStyle.headline(verdict, personName: personName, theme: theme))
                .font(.largeTitle.bold())
                .foregroundStyle(style.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(summary.isEmpty ? style.subtitle : summary)
                .font(theme.font(.body, weight: summary.isEmpty ? .regular : .semibold))
                .foregroundStyle(summary.isEmpty ? Color.readableSecondary : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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

/// Ton einer Markierung (Prüfrunde 26.12., Lauf 2, D6). Farbe darf nie beruhigen: Bei schwerer Allergie
/// (`Severity.tracesMatter`) sind Spuren und "möglich" genauso rot wie "enthält"; unterschieden wird dann nur über
/// eine gestrichelte weiße Innenlinie. Gelb gibt es nur ohne schwere Allergie, "möglich" als helles, deckendes Gelb
/// (nicht durchscheinend, sonst wirkt es oliv).
enum MarkTone: Equatable {
    case red, redDashed, yellow, paleYellow

    var fill: Color {
        switch self {
        case .red, .redDashed: return Palette.red
        case .yellow: return Palette.yellow
        case .paleYellow: return Palette.paleYellow
        }
    }
    /// Schrift auf der Fläche.
    var onFill: Color {
        switch self {
        case .red, .redDashed: return .white
        case .yellow, .paleYellow: return Color(hex: 0x15151B)
        }
    }
    /// Schrift oder Symbol auf Weiß.
    var ink: Color {
        switch self {
        case .red, .redDashed: return Palette.redInk
        case .yellow, .paleYellow: return Palette.amberInk
        }
    }
    var dashed: Bool { self == .redDashed }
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

/// Fläche einer Markierung: bei `.redDashed` (Spur oder "möglich" bei schwerer Allergie) mit gestrichelter weißer
/// Innenlinie (1 pt, Strich 3, Lücke 2), damit "Spur" und "enthält" auch ohne Farbunterschied unterscheidbar bleiben.
struct MarkFill: View {
    let tone: MarkTone

    /// D12: Ecke 3 pt.
    static let cornerRadius: CGFloat = 3
    /// D18 (Lauf 4): Strich bei knapperem Balken deutlicher (1,25 pt, Strich 4, Lücke 3, 2 pt eingerückt).
    static let dashLineWidth: CGFloat = 1.25
    static let dashPattern: [CGFloat] = [4, 3]
    static let dashInset: CGFloat = 2

    var body: some View {
        RoundedRectangle(cornerRadius: MarkFill.cornerRadius, style: .continuous)
            .fill(tone.fill)
            .overlay {
                if tone.dashed {
                    RoundedRectangle(cornerRadius: MarkFill.cornerRadius, style: .continuous)
                        .inset(by: MarkFill.dashInset)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: MarkFill.dashLineWidth, dash: MarkFill.dashPattern))
                }
            }
    }
}

/// Punkt in der Begründungsliste, im selben Ton wie der Balken.
struct MarkDot: View {
    let tone: MarkTone

    var body: some View {
        Circle()
            .fill(tone.fill)
            .overlay {
                if tone.dashed {
                    Circle()
                        .inset(by: 1.5)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 1, dash: [2, 1.5]))
                }
            }
            .frame(width: 10, height: 10)
    }
}

/// Kleines Zeichen in der Farbe des Urteils (Listen).
struct VerdictDot: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict

    var body: some View {
        let style = VerdictStyle(verdict, theme: theme)
        Image(systemName: style.symbol)
            .font(.title3)
            .foregroundStyle(style.color)
            .accessibilityLabel(style.title)
    }
}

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
                                .background(Capsule().fill(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Palette.surface)))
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
