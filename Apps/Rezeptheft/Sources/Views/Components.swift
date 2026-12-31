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
    /// Jetziger Zeitpunkt für alle Ansichten. Wird beim Zurückkehren in die App und um Mitternacht erneuert (`refreshDay`).
    private(set) var now: Date
    /// Woche, die Plan und Einkauf zeigen (Wochenbeginn).
    var weekStart: Date
    /// Rezept, dessen Kochmodus über der App aufgehen soll (Tipp auf einen laufenden Timer).
    var cookTarget: CookTarget?
    /// Sichern gescheitert, nachdem die Seite schon zu ist (Rezept gelöscht, Notiz): Die Meldung zeigt `RootView`.
    var saveFailed = false

    struct CookTarget: Identifiable, Equatable {
        let id = UUID()
        let recipeID: UUID
        let servings: Int
    }

    init(now: Date = CoreClock.now) {
        self.now = now
        weekStart = Week.start(of: now)
    }

    /// Wochenbeginn der laufenden Woche.
    var thisWeek: Date { Week.start(of: now) }

    func isToday(_ day: Date) -> Bool { Calendar.current.isDate(day, inSameDayAs: now) }

    /// Neuer Tag: „heute“ rückt weiter. Zeigten Plan und Einkauf die laufende Woche, folgen sie in die neue.
    func refreshDay(now fresh: Date = CoreClock.now) {
        guard DayKey.string(fresh) != DayKey.string(now) || Week.start(of: fresh) != Week.start(of: now) else { return }
        let followed = Calendar.current.isDate(weekStart, inSameDayAs: thisWeek)
        now = fresh
        if followed { weekStart = thisWeek }
    }

    /// Tipp auf den Link-Karte der Startseite: Das Plus-Blatt liest beim Öffnen die Zwischenablage und holt das Rezept.
    var pasteLinkOnOpen = false

    /// Link oder Text aus dem Teilen-Menü: Das Plus-Blatt holt ihn beim Öffnen ab und liest ihn.
    var sharedItem: SharedItem?

    /// Bezahlseite `PlusView` offen (eigene Seite statt der des Kerns).
    var showPlus = false

    /// Bezahlseite öffnen. Ein offenes Blatt wird vorher geschlossen (zwei Fenster gleichzeitig zeigt iOS nicht).
    @MainActor
    func presentPaywall(_ core: CoreServices) {
        guard !core.purchases.hasAccess else { return }
        if showAdd {
            showAdd = false
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 550_000_000)
                showPlus = true
            }
        } else {
            showPlus = true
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
    /// Was beim gescheiterten Import gelesen wurde (Titel, Text). Damit geht „Trotzdem prüfen“.
    var partial: RecipeDraft?
    /// Zählt dieser Entwurf beim Speichern als Import? Nur, wenn das Einlesen geklappt hat.
    var countsAsImport = false
    /// Derselbe Link ist schon gespeichert (Hinweis beim Prüfen).
    var duplicateTitle: String?
    /// Kennung des Entwurfs: wird beim Speichern zur Kennung des Rezepts (gleiche Zeichnung beim Prüfen und danach).
    var draftID = UUID()
    /// Aus dem Teilen-Menü: Dieser Eintrag liegt noch in der Ablage, bis er gespeichert, verworfen oder gelesen ist.
    var sharedID: UUID?
    /// Noch nicht gelesen (kein Netz, kein freier Import): Der Eintrag bleibt liegen, auch wenn das Blatt zugeht.
    var sharedWaits = false

    /// Kein Netz oder kein freier Import: Nach dem Schließen kommt nicht gleich der nächste Eintrag mit derselben Meldung.
    var queuePaused = false
    /// Laufendes Laden einer Seite, damit „Abbrechen“ es beenden kann.
    var importTask: Task<Void, Never>?
    /// Was aus dem Teilen-Menü ins Feld kam; alles andere hat der Nutzer selbst eingegeben.
    private var sharedInput: String?
    /// Selbst Eingegebenes, dem ein geteilter Eintrag das Feld genommen hat. Kommt danach zurück.
    private var own: OwnInput?

    private struct OwnInput {
        var screen: Screen
        var link: String
        var text: String
    }

    /// Einen Eintrag aus dem Teilen-Menü in sein Feld setzen. Schon Getipptes wird beiseitegelegt, nicht überschrieben.
    func openShared(_ item: SharedItem, as shared: Importer.Shared, inbox: SharedInbox = SharedInbox()) {
        finishShared(inbox)
        let link = linkText == sharedInput ? "" : linkText
        let text = pasteText == sharedInput ? "" : pasteText
        if !link.isEmpty || !text.isEmpty {
            let typing = (screen == .text && !text.isEmpty) || (screen == .link && !link.isEmpty)
            own = OwnInput(screen: typing ? screen : .choose, link: link, text: text)
        }
        linkText = ""
        pasteText = ""
        sharedID = item.id
        sharedWaits = true
        queuePaused = false
        error = nil
        partial = nil
        switch shared {
        case .link(let value):
            linkText = value
            sharedInput = value
            screen = .link
        case .text(let value):
            pasteText = value
            sharedInput = value
            screen = .text
        }
    }

    /// Import gescheitert. Ungeladenes bleibt in der Ablage, öffnet sich aber nicht mehr von selbst; sonst ist der Eintrag gelesen.
    func importFailed(_ failure: Importer.Failure, partial: RecipeDraft? = nil, inbox: SharedInbox = SharedInbox()) {
        error = Importer.message(failure)
        self.partial = partial
        queuePaused = failure == .network
        let unread = failure == .network || failure == .unreachable
        sharedWaits = sharedID != nil && unread
        if unread, let id = sharedID { inbox.markFailed(id) }
    }

    /// „Abbrechen“ während des Ladens: wie ungeladen, nur ohne Fehlermeldung.
    func importCancelled(_ inbox: SharedInbox = SharedInbox()) {
        guard let id = sharedID else { return }
        inbox.markFailed(id)
        sharedWaits = true
        queuePaused = true
    }

    /// Steht im Feld inzwischen etwas anderes, gehört das Ergebnis nicht mehr zum geteilten Eintrag: Ungelesenes bleibt liegen.
    func releaseShared(ifChanged input: String, inbox: SharedInbox = SharedInbox()) {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard sharedID != nil, trimmed != sharedInput?.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
        detachShared(inbox)
    }

    /// Den geteilten Eintrag verlassen (Zurück, Schließen). Wartet er noch, steht er danach in der Liste statt im Feld.
    func leaveShared(_ inbox: SharedInbox = SharedInbox()) {
        if sharedID != nil, sharedWaits { clearSharedField() }
        finishShared(inbox)
    }

    /// „Verwerfen“: Der Eintrag wird ungelesen gelöscht.
    func discardShared(_ inbox: SharedInbox = SharedInbox()) {
        sharedWaits = false
        clearSharedField()
        finishShared(inbox)
    }

    private func clearSharedField() {
        if linkText == sharedInput { linkText = "" }
        if pasteText == sharedInput { pasteText = "" }
        error = nil
        partial = nil
        screen = .choose
    }

    private func detachShared(_ inbox: SharedInbox) {
        if let id = sharedID, !sharedWaits { inbox.remove(id) }
        sharedID = nil
        sharedWaits = false
    }

    /// Gelesen, gespeichert oder verworfen: Der Eintrag kommt aus der Ablage. Ungelesenes bleibt liegen, selbst Getipptes kehrt zurück.
    func finishShared(_ inbox: SharedInbox = SharedInbox()) {
        detachShared(inbox)
        guard let own else { return }
        self.own = nil
        sharedInput = nil
        linkText = own.link
        pasteText = own.text
        screen = own.screen
        error = nil
        partial = nil
    }

    /// Blatt geschlossen: Ein offener Entwurf in der Prüfansicht bleibt zur Sicherheit auch in der Ablage.
    func sheetClosed(_ inbox: SharedInbox = SharedInbox()) {
        guard screen != .review, !busy else { return }
        leaveShared(inbox)
    }

    func reset() {
        draftID = UUID()
        screen = .choose
        linkText = ""
        pasteText = ""
        draft = RecipeDraft()
        books = []
        busy = false
        error = nil
        partial = nil
        countsAsImport = false
        duplicateTitle = nil
        sharedInput = nil
    }
}

/// Anzeige einer Zutatenzeile: Menge mit Einheit und Name; Unsicheres bleibt als Originalzeile stehen.
enum IngredientFormat {
    static func display(_ line: IngredientLine, factor: Double, units: UnitSystem) -> IngredientLine {
        UnitSystem.convert(line.scaled(by: factor), to: units)
    }

    static func amount(_ line: IngredientLine) -> String {
        // „Saft von 2 Zitronen“ steht ganz im Namen.
        line.prefix == nil ? Quantity.text(line) : ""
    }

    /// Menge mit Einheit in den gewählten Maßen (Einkaufsliste, Start, Herkunft je Rezept).
    static func amount(_ quantity: Double?, _ unit: MeasureUnit?, units: UnitSystem = Prefs.units) -> String {
        amount(UnitSystem.convert(IngredientLine(quantity: quantity, unit: unit, name: "", raw: "", confident: true), to: units))
    }

    /// Menge zum Lesen aus der Entfernung: „1 Liter“ statt „1 l“ (die Eins und das kleine L sehen gleich aus).
    static func bigAmount(_ line: IngredientLine) -> String {
        guard line.unit == .l, line.prefix == nil, let q = line.quantity else { return amount(line) }
        return [line.approx, Quantity.range(line.lower, q), T(q > 1 ? "unit.l.long.pl" : "unit.l.long", in: line.language)].compactMap { $0 }.joined(separator: " ")
    }

    static func name(_ line: IngredientLine) -> String {
        if line.quantity == nil && !line.confident { return line.raw }
        let name = Mehrzahl.name(line.name, quantity: line.quantity, unit: line.unit, language: line.language ?? AppLanguage.current)
        guard let prefix = line.prefix else { return name + Quantity.size(line) }
        return [prefix, Quantity.text(line), name].joined(separator: " ")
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
        var out: [String] = [recipe.title]
        if recipe.servingsKnown { out.append(TN("share.servings", servings)) }
        if let m = recipe.minutes { out.append(T("common.minutes", m)) }
        out.append("")
        out.append(T("detail.ingredients"))
        for line in recipe.ingredientRows {
            if line.isHeading {
                out.append(line.name.hasSuffix(":") ? line.name : line.name + ":")
                continue
            }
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

/// Sicherung aller Rezepte als eine Textdatei: Zutaten wortgetreu wie gespeichert, nichts umgerechnet.
enum RecipeBackup {
    static func text(_ recipes: [SavedRecipe]) -> String {
        recipes.sorted { $0.createdAt < $1.createdAt }.map(one).joined(separator: "\n\n" + String(repeating: "—", count: 20) + "\n\n") + "\n"
    }

    private static func one(_ recipe: SavedRecipe) -> String {
        var out = [recipe.title]
        if recipe.servingsKnown { out.append(TN("share.servings", recipe.servings)) }
        if let m = recipe.minutes { out.append(T("common.minutes", m)) }
        if !recipe.person.isEmpty { out.append(T("detail.from", recipe.person)) }
        if let url = recipe.sourceURL { out.append(T("share.source", url)) }
        if !recipe.ingredients.isEmpty { out += ["", T("detail.ingredients")] + recipe.ingredients }
        if !recipe.steps.isEmpty { out += ["", T("detail.steps")] + recipe.steps.enumerated().map { "\($0.offset + 1). \($0.element)" } }
        let note = recipe.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if !note.isEmpty { out += ["", T("detail.note") + ": " + note] }
        return out.joined(separator: "\n")
    }

    /// Schreibt die Datei zum Teilen („CookTab 2027-01-15.txt“) in den Zwischenspeicher der App.
    static func file(_ recipes: [SavedRecipe], now: Date = CoreClock.now) throws -> URL {
        // Frühere Dateien liegen sonst weiter im Zwischenspeicher.
        removeFiles()
        let day = DayKey.string(now)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("CookTab \(day).txt")
        try Data(text(recipes).utf8).write(to: url, options: .atomic)
        return url
    }

    /// Räumt die Dateien zum Teilen aus dem Zwischenspeicher („Alle Daten löschen“).
    static func removeFiles() {
        let folder = FileManager.default.temporaryDirectory
        for name in (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] where name.hasPrefix("CookTab ") && (name.hasSuffix(".txt") || name.hasSuffix(".json")) {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
    }
}

/// Teilen-Blatt von iOS für eine fertige Datei.
struct DateiTeilen: UIViewControllerRepresentable, Identifiable {
    let url: URL
    var id: String { url.path }

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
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

/// Ordnung der Rezeptlisten: Neueste, A–Z, Zuletzt gekocht (nur, wenn schon etwas gekocht wurde).
enum RecipeSort: String, CaseIterable, Identifiable {
    case newest, title, cooked

    static let storageKey = "recipes.sort"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest: return T("sort.newest")
        case .title: return T("sort.title")
        case .cooked: return T("sort.cooked")
        }
    }

    /// Wählbare Ordnungen: „Zuletzt gekocht“ nur, wenn mindestens ein Rezept schon gekocht wurde.
    static func available(_ recipes: [SavedRecipe]) -> [RecipeSort] {
        recipes.contains { $0.lastCookedAt != nil } ? allCases : [.newest, .title]
    }

    /// Gespeicherte Wahl, die es für diese Liste auch gibt (sonst Neueste).
    static func resolve(_ raw: String, for recipes: [SavedRecipe]) -> RecipeSort {
        let sort = RecipeSort(rawValue: raw) ?? .newest
        return available(recipes).contains(sort) ? sort : .newest
    }

    func apply(_ recipes: [SavedRecipe]) -> [SavedRecipe] {
        switch self {
        case .newest:
            return recipes.sorted { $0.createdAt > $1.createdAt }
        case .title:
            return recipes.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case .cooked:
            // Gekochte zuerst (zuletzt gekocht oben), danach die übrigen nach Neueste.
            return recipes.sorted { a, b in
                switch (a.lastCookedAt, b.lastCookedAt) {
                case let (x?, y?): return x > y
                case (.some, .none): return true
                case (.none, .some): return false
                case (.none, .none): return a.createdAt > b.createdAt
                }
            }
        }
    }
}

/// Knopf „Ordnen“ in der Navigationsleiste: zeigt die aktuelle Ordnung, Menü zur Wahl.
struct RecipeSortMenu: View {
    @Binding var raw: String
    let recipes: [SavedRecipe]

    var body: some View {
        let current = RecipeSort.resolve(raw, for: recipes)
        Menu {
            Picker(T("sort.menu"), selection: $raw) {
                ForEach(RecipeSort.available(recipes)) { sort in
                    Text(sort.title).tag(sort.rawValue)
                }
            }
        } label: {
            Label(current.title, systemImage: "arrow.up.arrow.down")
                .labelStyle(.titleAndIcon)
                .font(Typo.note().weight(.semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .frame(minHeight: 44)
        }
        .accessibilityLabel(T("sort.a11y", current.title))
    }
}

/// Wochen-Anzeige „14.–20. Dezember“.
enum WeekLabel {
    static func range(_ start: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
        guard end > start else { return start.formatted(AppLanguage.dateStyle.day().month(.wide)) }
        // Sprachrichtig zusammengefasst über DateIntervalFormatter, z. B. „14.–20. Dezember“ bzw. „December 14 – 20“.
        let formatter = DateIntervalFormatter()
        formatter.locale = AppLanguage.locale
        formatter.calendar = TextLanguage.calendar(device: calendar)
        formatter.dateTemplate = "dMMMM"
        return formatter.string(from: start, to: end)
    }

    /// Kalenderwoche nach ISO 8601 („KW 51“). Für einen Wochenbeginn wird der Donnerstag dieser Woche gezählt,
    /// damit auch Wochen, die am Sonntag beginnen, die richtige Nummer bekommen.
    static func isoWeek(of date: Date) -> Int {
        Calendar(identifier: .iso8601).component(.weekOfYear, from: date)
    }

    static func isoWeek(weekStart: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        let start = calendar.startOfDay(for: weekStart)
        let thursday = calendar.date(byAdding: .day, value: 3, to: start) ?? start
        return isoWeek(of: thursday)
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
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if cookbooks.isEmpty {
                        Text(T("books.none")).foregroundStyle(Palette.sub)
                    }
                    ForEach(cookbooks) { book in
                        Button {
                            Haptics.tick()
                            if selection.contains(book.id) { selection.remove(book.id) } else { selection.insert(book.id) }
                        } label: {
                            HStack {
                                Text(book.name).foregroundStyle(Palette.ink)
                                Spacer()
                                if selection.contains(book.id) {
                                    Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(Palette.ink)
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
                .listRowBackground(Palette.tile)
            }
            .scrollContentBackground(.hidden)
            .screenBg()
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
            .saveFailedAlert(isPresented: $saveFailed)
        }
        .tint(Palette.ink)
    }

    private func create() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let book = Cookbook(name: name, sortIndex: (cookbooks.map(\.sortIndex).max() ?? -1) + 1)
        let id = book.id
        context.insert(book)
        guard context.sichern() else {
            saveFailed = true
            return
        }
        selection.insert(id)
    }
}

/// Text-Bearbeitung: eine Zeile je Zutat bzw. je Schritt.
struct LinesEditor: View {
    let title: String
    let hint: String
    @Binding var lines: [String]
    private let initial: String
    @State private var text: String
    @State private var confirmDiscard = false
    @Environment(\.dismiss) private var dismiss

    init(title: String, hint: String, lines: Binding<[String]>) {
        self.title = title
        self.hint = hint
        self._lines = lines
        self.initial = lines.wrappedValue.joined(separator: "\n")
        self._text = State(initialValue: initial)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                Text(hint)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                TextEditor(text: $text)
                    .font(Typo.body())
                    .scrollContentBackground(.hidden)
                    .inputField(padding: 8)
            }
            .padding(16)
            .screenBg()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) {
                        if text == initial { dismiss() } else { confirmDiscard = true }
                    }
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
        .tint(Palette.ink)
        // Getipptes nicht durch Wischen verlieren.
        .interactiveDismissDisabled(text != initial)
        .discardDialog(isPresented: $confirmDiscard) { dismiss() }
    }
}

extension View {
    /// „Änderungen verwerfen?“ vor dem Schließen mit ungesicherten Eingaben.
    func discardDialog(isPresented: Binding<Bool>, onDiscard: @escaping () -> Void) -> some View {
        confirmationDialog(T("common.discard.title"), isPresented: isPresented, titleVisibility: .visible) {
            Button(T("common.discard"), role: .destructive, action: onDiscard)
            Button(T("common.keepEditing"), role: .cancel) {}
        }
    }

    /// Hinweis, wenn das Speichern auf dem iPhone scheitert (z. B. Speicher voll).
    func saveFailedAlert(isPresented: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isPresented) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("save.failed.text"))
        }
    }
}

/// Laufende Timer über der Menüleiste, solange der Kochmodus zu ist: antippen öffnet das Rezept wieder.
struct TimerStrip: View {
    @Environment(AppNav.self) private var nav
    @State private var timers = CookTimers.shared

    var body: some View {
        VStack(spacing: 0) {
            ForEach(timers.items) { item in
                let left = item.remaining(at: timers.now)
                let finished = item.isFinished(at: timers.now)
                HStack(spacing: 10) {
                    Button {
                        Haptics.tap()
                        nav.cookTarget = AppNav.CookTarget(recipeID: item.recipeID, servings: item.servings)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: finished ? "bell.fill" : "timer")
                                .font(.system(size: 16, weight: .medium))
                            Text(finished ? T("cook.timer.done") : StepTimes.clock(left))
                                .font(Typo.bodyBold().monospacedDigit())
                                .lineLimit(1)
                                .fixedSize()
                            Text((item.step.map { T("cook.timer.step", $0 + 1) + " · " } ?? "") + item.recipeTitle)
                                .font(Typo.note())
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(finished ? T("cook.timer.done") + ", " + item.recipeTitle
                                        : T("cook.timer.left", item.recipeTitle, StepTimes.clock(left)))
                    Button {
                        Haptics.tick()
                        timers.stop(item.id)
                    } label: {
                        Image(systemName: finished ? "checkmark" : "stop.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("cook.timer.stop"))
                }
                .foregroundStyle(Palette.ink)
                .padding(.leading, 20)
                .padding(.trailing, 8)
            }
        }
        .background(Palette.soft)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}
