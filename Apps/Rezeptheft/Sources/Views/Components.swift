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
                        Text(T("books.none")).foregroundStyle(Palette.mute)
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
                                    Image(systemName: "checkmark").foregroundStyle(Palette.accent)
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
            .steelBackground()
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
        .tint(Palette.accent)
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
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                TextEditor(text: $text)
                    .font(Typo.body())
                    .scrollContentBackground(.hidden)
                    .bonField(padding: 8)
            }
            .padding(16)
            .steelBackground()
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
        .tint(Palette.accent)
    }
}
