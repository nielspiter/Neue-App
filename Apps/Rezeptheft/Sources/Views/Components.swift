import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Gemeinsamer Zustand der Navigation: offener Reiter, Plus-Blatt, Woche für Plan und Einkauf.
@Observable
final class AppNav {
    enum Tab: String, CaseIterable {
        case home, cookbooks, plan, shopping
    }

    var tab: Tab = .home
    /// Plus-Blatt „Rezept speichern“ offen.
    var showAdd = false
    /// Woche, die Plan und Einkauf zeigen (Wochenbeginn).
    var weekStart: Date = Week.start(of: .now)

    /// Bezahlseite öffnen. Ein offenes Blatt wird vorher geschlossen (zwei Fenster gleichzeitig zeigt iOS nicht).
    @MainActor
    func presentPaywall(_ core: CoreServices) {
        if showAdd {
            showAdd = false
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 550_000_000)
                core.isPaywallPresented = true
            }
        } else {
            core.isPaywallPresented = true
        }
    }
}

/// Entwurf im Plus-Blatt. Liegt in `RootView`, damit nichts verloren geht, wenn das Blatt weggewischt wird.
@Observable
final class AddFlow {
    enum Screen: Equatable { case choose, link, text, review }

    var screen: Screen = .choose
    var linkText = ""
    var pasteText = ""
    var draft = RecipeDraft()
    var books: Set<UUID> = []
    /// Läuft gerade ein Import oder das Speichern? Sperrt doppelte Tipps.
    var busy = false
    var error: String?

    func reset() {
        screen = .choose
        linkText = ""
        pasteText = ""
        draft = RecipeDraft()
        books = []
        busy = false
        error = nil
    }
}

/// Serifenschrift der Überschriften (Richtung „Heft“), wächst mit der eingestellten Schriftgröße.
extension Font {
    static func heft(_ style: Font.TextStyle, weight: Font.Weight = .bold) -> Font {
        .system(style, design: .serif, weight: weight)
    }
}

/// Große Titel der Navigationsleiste in Serifenschrift (einmal beim Start).
@MainActor
enum HeftAppearance {
    private static var applied = false

    static func apply() {
        guard !applied else { return }
        applied = true
        let ink = UIColor(Palette.ink)
        let large = UIFont.preferredFont(forTextStyle: .largeTitle)
        let inline = UIFont.preferredFont(forTextStyle: .headline)
        var largeAttrs: [NSAttributedString.Key: Any] = [.foregroundColor: ink]
        var inlineAttrs: [NSAttributedString.Key: Any] = [.foregroundColor: ink]
        if let d = large.fontDescriptor.withDesign(.serif)?.withSymbolicTraits(.traitBold) {
            largeAttrs[.font] = UIFont(descriptor: d, size: 0)
        }
        if let d = inline.fontDescriptor.withDesign(.serif)?.withSymbolicTraits(.traitBold) {
            inlineAttrs[.font] = UIFont(descriptor: d, size: 0)
        }
        UINavigationBar.appearance().largeTitleTextAttributes = largeAttrs
        UINavigationBar.appearance().titleTextAttributes = inlineAttrs
    }
}

/// Umrandete Karte auf Papier: feine Linie, runde Ecken, kein Schatten.
struct HeftCard: ViewModifier {
    var padding: CGFloat = 16
    var radius: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
    }
}

extension View {
    func heftCard(padding: CGFloat = 16, radius: CGFloat = 16) -> some View {
        modifier(HeftCard(padding: padding, radius: radius))
    }

    /// Gestrichelter Rahmen (leere Plätze, „Habe ich immer“).
    func dashedBox(radius: CGFloat = 14) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Palette.line, style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
        )
    }

    /// Papiergrund für ganze Bildschirme.
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Kleine Überschrift in Großbuchstaben mit Sperrung („HEUTE GEPLANT“, „OBST & GEMÜSE“).
struct Kicker: View {
    let text: String
    var color: Color = Palette.muted
    init(_ text: String, color: Color = Palette.muted) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased(with: AppLanguage.locale))
            .font(.caption.weight(.bold))
            .tracking(1.3)
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Abschnittsüberschrift in Serifenschrift mit optionalem Zusatz rechts.
struct SectionTitle<Trailing: View>: View {
    let text: String
    let trailing: Trailing

    init(_ text: String, @ViewBuilder trailing: () -> Trailing) {
        self.text = text
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text)
                .font(.heft(.title2))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
    }
}

extension SectionTitle where Trailing == EmptyView {
    init(_ text: String) {
        self.init(text) { EmptyView() }
    }
}

/// Kleines grünes Schild „PLUS“.
struct PlusBadge: View {
    var body: some View {
        Text(T("common.plus"))
            .font(.caption2.weight(.bold))
            .tracking(0.8)
            .foregroundStyle(Palette.basil)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Palette.basilSoft, in: Capsule())
    }
}

/// Rezeptbild; ohne Bild eine ruhige Farbfläche mit dem Anfangsbuchstaben.
struct RecipeImage: View {
    let data: Data?
    let title: String
    var cornerRadius: CGFloat = 12

    private static let fills: [(Color, Color)] = [
        (Palette.tomatoSoft, Palette.tomato),
        (Palette.basilSoft, Palette.basil),
        (Palette.warnSoft, Palette.warn)
    ]

    var body: some View {
        ZStack {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                let pair = Self.fills[Self.index(for: title, count: Self.fills.count)]
                Rectangle().fill(pair.0)
                Text(Self.initial(title))
                    .font(.system(.largeTitle, design: .serif, weight: .bold))
                    .foregroundStyle(pair.1)
                    .minimumScaleFactor(0.4)
                    .padding(6)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
        .accessibilityHidden(true)
    }

    static func initial(_ title: String) -> String {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.first.map { String($0).uppercased() } ?? "·"
    }

    /// Feste Farbe je Titel (gleicher Titel → gleiche Farbe).
    static func index(for title: String, count: Int) -> Int {
        guard count > 0 else { return 0 }
        let sum = title.unicodeScalars.reduce(0) { ($0 &+ Int($1.value)) % 10_007 }
        return sum % count
    }
}

/// Gefüllter Knopf in Tomatenrot mit leichtem Verlauf.
struct FilledButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Palette.onAccent)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, 12)
            .background(
                LinearGradient(colors: [Palette.tomato, Palette.tomatoDeep], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.45)
    }
}

/// Umrandeter Knopf auf Karte.
struct OutlineButtonStyle: ButtonStyle {
    var tint: Color = Palette.ink
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(tint)
            .frame(minHeight: 50)
            .padding(.horizontal, 16)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Runder Knopf mit Symbol (Profil, Schließen).
struct RoundIconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.card, in: Circle())
                .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Zwei-Wege-Umschalter im Heft-Stil (metrisch | US, nach Gang | nach Rezept).
struct HeftSegments<Value: Hashable>: View {
    let options: [(Value, String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let on = option.0 == selection
                Button {
                    if !on { Haptics.tick() }
                    selection = option.0
                } label: {
                    Text(option.1)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(on ? Palette.paper : Palette.muted)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .background(on ? Palette.ink : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
    }
}

/// Zeile einer Rezeptliste: Bild, Titel, Herkunft, Minuten.
struct RecipeRow: View {
    let recipe: SavedRecipe

    var body: some View {
        HStack(spacing: 12) {
            RecipeImage(data: recipe.imageData, title: recipe.title, cornerRadius: 10)
                .frame(width: 54, height: 54)
            VStack(alignment: .leading, spacing: 3) {
                Text(recipe.title)
                    .font(.heft(.headline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                HStack(spacing: 6) {
                    Text(recipe.originLabel)
                    if let m = recipe.minutes {
                        Text("·")
                        Text(T("common.minutes", m))
                    }
                }
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

/// Anzeige einer Zutatenzeile: Menge mit Einheit und Name; Unsicheres bleibt als Originalzeile stehen.
enum IngredientFormat {
    static func display(_ line: IngredientLine, factor: Double, units: UnitSystem) -> IngredientLine {
        UnitSystem.convert(line.scaled(by: factor), to: units)
    }

    static func amount(_ line: IngredientLine) -> String {
        guard let q = line.quantity else { return "" }
        return [Quantity.format(q), line.unit?.label].compactMap { $0 }.joined(separator: " ")
    }

    static func name(_ line: IngredientLine) -> String {
        line.quantity == nil && !line.confident ? line.raw : line.name
    }

    static func full(_ line: IngredientLine) -> String {
        let a = amount(line)
        return a.isEmpty ? name(line) : a + " " + name(line)
    }
}

/// Rezept als Text zum Teilen.
enum RecipeText {
    static func text(_ recipe: SavedRecipe, servings: Int, units: UnitSystem) -> String {
        let factor = Double(servings) / Double(max(1, recipe.servings))
        var out: [String] = [recipe.title, T("share.servings", servings)]
        if let m = recipe.minutes { out.append(T("common.minutes", m)) }
        out.append("")
        out.append(T("detail.ingredients"))
        for line in recipe.parsedIngredients {
            out.append("• " + IngredientFormat.full(IngredientFormat.display(line, factor: factor, units: units)))
        }
        if !recipe.steps.isEmpty {
            out.append("")
            out.append(T("detail.steps"))
            for (i, step) in recipe.steps.enumerated() { out.append("\(i + 1). \(step)") }
        }
        let note = recipe.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if !note.isEmpty {
            out.append("")
            out.append(T("detail.note") + ": " + note)
        }
        if let url = recipe.sourceURL {
            out.append("")
            out.append(T("share.source", url))
        }
        out.append("")
        out.append(T("share.footer"))
        return out.joined(separator: "\n")
    }
}

/// Suche über Titel und Zutaten.
enum RecipeSearch {
    static func matches(_ recipe: SavedRecipe, _ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return true }
        if recipe.title.localizedCaseInsensitiveContains(q) { return true }
        return recipe.ingredients.contains { $0.localizedCaseInsensitiveContains(q) }
    }
}

/// Wochen-Anzeige „14.–20. Dezember“.
enum WeekLabel {
    static func range(_ start: Date, calendar: Calendar = .current) -> String {
        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
        guard end > start else { return start.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale)) }
        // Sprachrichtig zusammengefasst über DateIntervalFormatter, z. B. „14.–20. Dezember“ bzw. „December 14 – 20“.
        let formatter = DateIntervalFormatter()
        formatter.locale = AppLanguage.locale
        formatter.calendar = calendar
        formatter.dateTemplate = "dMMMM"
        return formatter.string(from: start, to: end)
    }
}

/// Mehrere Kochbücher wählen (auch ein neues anlegen).
struct CookbookPicker: View {
    @Binding var selection: Set<UUID>
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]
    @State private var showNew = false
    @State private var newName = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if cookbooks.isEmpty {
                        Text(T("books.none")).foregroundStyle(Palette.muted)
                    }
                    ForEach(cookbooks) { book in
                        Button {
                            Haptics.tick()
                            if selection.contains(book.id) { selection.remove(book.id) } else { selection.insert(book.id) }
                        } label: {
                            HStack {
                                Label(book.name, systemImage: book.symbol).foregroundStyle(Palette.ink)
                                Spacer()
                                if selection.contains(book.id) {
                                    Image(systemName: "checkmark").foregroundStyle(Palette.tomato)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .accessibilityAddTraits(selection.contains(book.id) ? .isSelected : [])
                    }
                    Button {
                        newName = ""
                        showNew = true
                    } label: {
                        Label(T("books.new"), systemImage: "plus")
                    }
                } footer: {
                    Text(T("books.picker.footer"))
                }
                .listRowBackground(Palette.card)
            }
            .scrollContentBackground(.hidden)
            .paperBackground()
            .navigationTitle(T("books.picker.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
            .alert(T("books.new"), isPresented: $showNew) {
                TextField(T("books.name"), text: $newName)
                Button(T("common.cancel"), role: .cancel) {}
                Button(T("common.create")) { create() }
            }
        }
        .tint(Palette.tomato)
    }

    private func create() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let book = Cookbook(name: name, sortIndex: (cookbooks.map(\.sortIndex).max() ?? -1) + 1)
        context.insert(book)
        try? context.save()
        selection.insert(book.id)
    }
}

/// Text-Bearbeitung: eine Zeile je Zutat bzw. je Schritt.
struct LinesEditor: View {
    let title: String
    let hint: String
    @Binding var lines: [String]
    @State private var text: String
    @Environment(\.dismiss) private var dismiss

    init(title: String, hint: String, lines: Binding<[String]>) {
        self.title = title
        self.hint = hint
        self._lines = lines
        self._text = State(initialValue: lines.wrappedValue.joined(separator: "\n"))
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                Text(hint)
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                TextEditor(text: $text)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .heftCard(padding: 8, radius: 14)
            }
            .padding(16)
            .paperBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        lines = text.components(separatedBy: .newlines)
                            .map { $0.trimmingCharacters(in: .whitespaces) }
                            .filter { !$0.isEmpty }
                        dismiss()
                    }
                }
            }
        }
        .tint(Palette.tomato)
    }
}
