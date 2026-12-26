import SwiftUI
import PhotoCore

// Gemeinsame Bausteine: große Wörter, Knöpfe, Zeilen, Personen-Auswahl.

/// Seitenrand links und rechts.
let sideMargin: CGFloat = 20

/// Großes Wort oder Überschrift. Wächst mit der Schriftgröße des iPhones, höchstens um ein Viertel: 46 pt sind schon groß,
/// und lange Wörter sollen nicht zerbrechen.
struct Big: View {
    let text: String
    let size: CGFloat
    let weight: Font.Weight
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    init(_ text: String, _ size: CGFloat, _ weight: Font.Weight = .semibold) {
        self.text = text
        self.size = size
        self.weight = weight
    }

    /// Längere Wörter dürfen umbrechen: Lieber geteilt als abgeschnitten, ein Treffer muss immer ganz zu lesen sein.
    private static let longWord = 20

    private var scaled: CGFloat { size * min(max(unit, 0.9), 1.25) }

    var body: some View {
        Text(text)
            .font(.system(size: scaled, weight: weight))
            .tracking(-scaled * 0.022)
            .lineLimit(text.contains(" ") || text.count > Self.longWord ? nil : 1)
            .minimumScaleFactor(0.5)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kleine Überschrift über den großen Wörtern.
struct Lead: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.body.weight(.semibold))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

struct HairLine: View {
    var body: some View { Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true) }
}

/// Seite mit Knöpfen am unteren Rand. Bei großer Schrift rollen die Knöpfe mit, damit der Inhalt Platz hat.
struct Page<Content: View, Actions: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Hinweis über den Knöpfen, ohne Rollen sichtbar. Bei größter Schrift rollt er mit, sonst verdeckt er die Warnung davor.
    private let note: String?
    private let content: Content
    private let actions: Actions

    init(note: String? = nil, @ViewBuilder content: () -> Content, @ViewBuilder actions: () -> Actions) {
        self.note = note
        self.content = content()
        self.actions = actions()
    }

    private var hasActions: Bool { Actions.self != EmptyView.self }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content
                if let note, typeSize.isAccessibilitySize {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(Palette.soft)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, sideMargin)
                        .padding(.top, 24)
                }
                if hasActions && typeSize.isAccessibilitySize {
                    VStack(spacing: 10) { actions }.padding(.horizontal, sideMargin).padding(.top, 24)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if hasBar {
                bar
                    .padding(.horizontal, sideMargin)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity)
                    .background(Palette.page)
                    // Was darunter weiterrollt, läuft weich aus statt mitten in der Zeile zu enden.
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Palette.page.opacity(0), Palette.page], startPoint: .top, endPoint: .bottom)
                            .frame(height: 16)
                            .offset(y: -16)
                            .allowsHitTesting(false)
                    }
            }
        }
        .background(Palette.page.ignoresSafeArea())
        .foregroundStyle(Palette.ink)
    }

    private var hasBar: Bool { (note != nil || hasActions) && !typeSize.isAccessibilitySize }

    private var bar: some View {
        VStack(spacing: 8) {
            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(Palette.soft)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 2)
            }
            actions
        }
    }
}

extension Page where Actions == EmptyView {
    init(@ViewBuilder content: () -> Content) { self.init(content: content, actions: { EmptyView() }) }
}

// MARK: - Knöpfe

/// Der eine Hauptknopf je Seite: schwarz, dunkel weiß.
struct InkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.onInk)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Palette.ink, in: Capsule())
            .contentShape(Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
    }
}

/// Zweiter Knopf: ruhig, ohne Farbe.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Palette.quiet, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.65 : 1)
    }
}

/// Kleine Pille: weiß auf der Beeren-Fläche, sonst ruhig.
struct PillButtonStyle: ButtonStyle {
    let onBerry: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(onBerry ? Palette.fixedInk : Palette.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .background(onBerry ? Color.white : Palette.quiet, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Unterstrichener Text zum Antippen.
struct TextLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .underline()
            .multilineTextAlignment(.leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == InkButtonStyle { static var ink: InkButtonStyle { InkButtonStyle() } }
extension ButtonStyle where Self == QuietButtonStyle { static var quiet: QuietButtonStyle { QuietButtonStyle() } }
extension ButtonStyle where Self == TextLinkStyle { static var textLink: TextLinkStyle { TextLinkStyle() } }

// MARK: - Zeilen

/// Zeile mit Überschrift, Nebentext und Pfeil.
struct RowLabel<Detail: View>: View {
    private let title: String
    private let star: Bool
    private let detail: Detail

    init(_ title: String, star: Bool = false, @ViewBuilder detail: () -> Detail) {
        self.title = title
        self.star = star
        self.detail = detail()
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.body.weight(.semibold))
                detail.font(.subheadline).foregroundStyle(Palette.soft)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if star { Image(systemName: "star.fill").font(.subheadline).accessibilityLabel(T("shelf.saved")) }
            Chevron()
        }
        .foregroundStyle(Palette.ink)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .contentShape(Rectangle())
    }
}

struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).opacity(0.6).accessibilityHidden(true)
    }
}

/// Zeilen, die nicht gelesen wurden: schraffiert, wo Text fehlt. Steht nur bei unvollständig gelesener Liste.
struct MissingLines: View {
    var height: CGFloat = 18
    var lineWidth: CGFloat = 2
    /// Abstand der Striche.
    var step: CGFloat = 9
    var spacing: CGFloat = 8

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            line(1)
            line(1)
            line(0.6)
        }
        .accessibilityHidden(true)
    }

    private func line(_ share: CGFloat) -> some View {
        Hatch(share: share, step: step).stroke(Palette.ink, lineWidth: lineWidth).frame(height: height).clipped()
    }
}

/// Schräge Striche über den linken Teil der Zeile (`share` = 1: ganze Breite).
private struct Hatch: Shape {
    let share: CGFloat
    let step: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        var x = rect.minX
        while x + rect.height <= rect.minX + rect.width * share {
            path.move(to: CGPoint(x: x, y: rect.maxY))
            path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += step
        }
        return path
    }
}

// MARK: - Personen

/// Alle Personen und die gerade gewählte, für jede Ansicht gleich gelesen.
struct HouseholdState: DynamicProperty {
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID

    var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    var person: Person { Household.active(people, id: activeID) }
    var profile: AllergyProfile { person.profile }

    func choose(_ id: String) { activeID = id }
}

/// „Für mich“: Auswahl, für wen gerade geprüft wird. Bei nur einer Person steht der Text ohne Menü da.
struct PersonMenu: View {
    let household: HouseholdState
    let onBerry: Bool
    /// Links in der Leiste: genau über den Überschriften. In der Mitte (Ergebnis) nicht.
    var atMargin = true

    var body: some View {
        let people = household.people
        let person = household.person
        let title = person.isMe ? T("person.forme") : T("person.for", person.name)
        Group {
            if people.count > 1 {
                Menu {
                    ForEach(people) { entry in
                        Button {
                            Haptics.tick()
                            household.choose(entry.id)
                        } label: {
                            if entry.id == person.id {
                                Label(entry.name, systemImage: "checkmark")
                            } else {
                                Text(entry.name)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(title).lineLimit(1)
                        Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(onBerry ? Color.white : Palette.ink)
                    .modifier(BarMargin(isOn: atMargin))
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(title)
            } else {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(onBerry ? Color.white : Palette.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .modifier(BarMargin(isOn: atMargin))
                    // Ohne Menü setzt das System den Text auf 16; so steht er am Seitenrand über den Überschriften.
                    .padding(.leading, sideMargin - 16)
            }
        }
        // Die Leiste oben hat eine feste Höhe: Dort wächst die Schrift nur bis zur größten normalen Stufe.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

/// Setzt Schrift in der Leiste genau auf den Seitenrand. Das System rückt Menü, Text und Kapsel je nach iOS verschieden ein,
/// darum wird die wirkliche Lage gemessen und nur der kleine Rest verschoben.
struct BarMargin: ViewModifier {
    var isOn = true
    @State private var shift: CGFloat = 0

    /// Größere Abweichungen sind keine Einrückung, sondern eine Bewegung der Seite: dann nichts verschieben.
    static func shift(from left: CGFloat) -> CGFloat {
        let missing = sideMargin - left
        return abs(missing) <= 12 ? missing : 0
    }

    func body(content: Content) -> some View {
        content
            .offset(x: isOn ? shift : 0)
            // Außerhalb der Verschiebung messen: Sonst misst sie sich selbst, springt endlos hin und her und die App steht.
            .background {
                GeometryReader { geo in
                    let left = geo.frame(in: .global).minX
                    Color.clear.onChange(of: left, initial: true) { _, now in shift = Self.shift(from: now) }
                }
            }
    }
}

/// Stern für die Merkliste der gerade gewählten Person.
struct FavoriteButton: View {
    @Environment(\.modelContext) private var context
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    let check: Check
    let onBerry: Bool

    var body: some View {
        let on = check.isFavorite(for: activeID)
        Button {
            Haptics.tick()
            check.toggleFavorite(for: activeID)
            try? context.save()
        } label: {
            Image(systemName: on ? "star.fill" : "star").foregroundStyle(onBerry ? Color.white : Palette.ink)
        }
        .accessibilityLabel(on ? T("favorite.remove") : T("favorite.add"))
    }
}

/// Buchstabe der Allergen-Kennzeichnung (A bis R), wie auf vielen Speisekarten.
struct AllergenLetter: View {
    let allergen: Allergen

    var body: some View {
        Text(allergen.letter)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Palette.soft)
            .frame(minWidth: 22, alignment: .leading)
            .accessibilityHidden(true)
    }
}

/// Die eigenen Wörter untereinander auf der Fläche, nur im Schutzplan. Viele Einträge werden kleiner, keiner fällt weg.
struct PlaneWords: View {
    let words: [String]

    private var size: CGFloat { words.count <= 5 ? 34 : (words.count <= 9 ? 28 : 24) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(words.enumerated()), id: \.offset) { _, word in Big(word, size) }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Die eigenen Wörter, leicht und in einem Satz: So sieht „danach wird gesucht“ aus, auch bei „Nichts davon gefunden“.
/// Ein Treffer steht dagegen immer fett auf der Fläche. Viele Einträge werden kleiner, keiner fällt weg.
struct AvoidWords: View {
    let words: [String]

    private var size: CGFloat { words.count <= 6 ? 34 : (words.count <= 10 ? 28 : 22) }

    var body: some View { Big(words.joined(separator: ", "), size, .light) }
}
