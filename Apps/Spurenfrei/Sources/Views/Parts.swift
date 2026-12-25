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

    private var scaled: CGFloat { size * min(max(unit, 0.9), 1.25) }

    var body: some View {
        Text(text)
            .font(.system(size: scaled, weight: weight))
            .tracking(-scaled * 0.022)
            .lineLimit(text.contains(" ") ? nil : 1)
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
    private let content: Content
    private let actions: Actions

    init(@ViewBuilder content: () -> Content, @ViewBuilder actions: () -> Actions) {
        self.content = content()
        self.actions = actions()
    }

    private var hasActions: Bool { Actions.self != EmptyView.self }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content
                if hasActions && typeSize.isAccessibilitySize {
                    VStack(spacing: 10) { actions }.padding(.horizontal, sideMargin).padding(.top, 24)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if hasActions && !typeSize.isAccessibilitySize {
                VStack(spacing: 8) { actions }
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
            }
        }
        // Die Leiste oben hat eine feste Höhe: Dort wächst die Schrift nur bis zur größten normalen Stufe.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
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

/// Die eigenen Wörter untereinander. Viele Einträge werden kleiner, keiner fällt weg.
struct AvoidWords: View {
    let words: [String]

    private var size: CGFloat { words.count <= 5 ? 46 : (words.count <= 9 ? 34 : 26) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(words.enumerated()), id: \.offset) { _, word in Big(word, size) }
        }
        .accessibilityElement(children: .combine)
    }
}
