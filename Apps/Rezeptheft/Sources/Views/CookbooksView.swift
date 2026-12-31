import SwiftUI
import SwiftData
import PhotoCore

/// Kochbücher: je Buch ein Fries aus bis zu drei Rezepten (gezeichnet oder Foto), jedes Buch mit eigenem Titelbild
/// (`BuchBilder`); der Name öffnet das ganze Buch.
/// Suche über Titel und Zutaten; „…“ neben dem Namen zum Umbenennen und Löschen.
struct CookbooksView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]
    @State private var query = ""
    @State private var showNew = false
    @State private var nameText = ""
    @State private var renaming: Cookbook?
    @State private var deleting: Cookbook?
    @State private var saveFailed = false
    @AppStorage(RecipeSort.storageKey) private var sortRaw = RecipeSort.newest.rawValue

    private var results: [SavedRecipe] {
        let found = recipes.filter { RecipeSearch.matches($0, query) }
        return RecipeSort.resolve(sortRaw, for: recipes).apply(found)
    }

    private var searching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                header
                if searching {
                    found
                } else if recipes.isEmpty && cookbooks.isEmpty {
                    LeereSeite(form: .ei, title: T("books.none"), text: T("books.none.text")) {
                        Button(T("home.empty.button")) { nav.showAdd = true }
                            .buttonStyle(FilledButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                } else {
                    overview
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .clearStatusBar()
            .screenBg()
            .navigationTitle(T("tab.cookbooks"))
            .toolbar(.hidden, for: .navigationBar)
            .alert(T("books.new"), isPresented: $showNew) {
                TextField(T("books.name"), text: $nameText)
                Button(T("common.cancel"), role: .cancel) {}
                Button(T("common.create")) { createBook() }
            }
            .alert(T("books.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
                TextField(T("books.name"), text: $nameText)
                Button(T("common.cancel"), role: .cancel) { renaming = nil }
                Button(T("common.save")) { renameBook() }
            }
            .confirmationDialog(T("books.delete.title"), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible) {
                Button(T("books.delete.confirm"), role: .destructive) { deleteBook() }
                Button(T("common.cancel"), role: .cancel) { deleting = nil }
            } message: {
                Text(verbatim: (deleting.map { $0.name + "\n" } ?? "") + T("books.delete.message"))
            }
            .saveFailedAlert(isPresented: $saveFailed)
        }
    }

    /// Kopf wie bei Plan und Einkauf: kleine Zeile mit der Aktion rechts, darunter der Titel, dann die Suche.
    /// Eigenes Feld statt `searchable`: iOS 26 legt es sonst unten über die Rezepte.
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                if recipes.isEmpty {
                    Text(TN("books.count", 0))
                        .font(Typo.note())
                        .foregroundStyle(Palette.sub)
                } else {
                    // „Alle 5 Rezepte ›“
                    NavigationLink {
                        RecipeListView(bookID: nil, title: T("books.all"))
                    } label: {
                        HStack(spacing: 4) {
                            Text(TN("books.all.count", recipes.count))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Image(systemName: "chevron.right")
                                .font(.system(.footnote, design: .default, weight: .semibold))
                        }
                        .font(Typo.note())
                        .foregroundStyle(Palette.sub)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 6)
                Button {
                    nameText = ""
                    showNew = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text(T("books.new"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .font(Typo.bodyBold())
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("books.new"))
            }
            FittedTitle(T("tab.cookbooks"))
                .accessibilityAddTraits(.isHeader)
            if !recipes.isEmpty { SuchFeld(text: $query, prompt: T("books.search")).padding(.top, 14) }
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 8)
    }

    /// Treffer der Suche.
    private var found: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            if results.isEmpty {
                Text(T("books.search.none"))
                    .font(Typo.body())
                    .foregroundStyle(Palette.sub)
                    .padding(.vertical, 16)
            }
            ForEach(results) { recipe in
                NavigationLink { RecipeDetailView(recipe: recipe) } label: {
                    RecipeRow(recipe: recipe)
                        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Hairline()
            }
        }
        .padding(.horizontal, 20)
    }

    /// Je Kochbuch ein Fries, zuletzt Rezepte ohne Buch.
    private var overview: some View {
        VStack(alignment: .leading, spacing: 18) {
            let shown = BuchBilder.auswahl(cookbooks.map { book in recipes.filter { $0.cookbookIDs.contains(book.id) }.map(\.id) })
            ForEach(Array(zip(cookbooks, shown)), id: \.0.id) { book, ids in
                bookSection(book, shown: ids)
            }
            let loose = recipes.filter { recipe in !cookbooks.contains { recipe.cookbookIDs.contains($0.id) } }
            if !loose.isEmpty {
                // Bei vielen Rezepten nur die sichtbaren Reihen aufbauen.
                LazyVStack(alignment: .leading, spacing: 10) {
                    Text(T("books.loose"))
                        .titleStyle()
                        .accessibilityAddTraits(.isHeader)
                    // Diese Rezepte haben kein eigenes Buch zum Öffnen: Hier stehen alle.
                    ForEach(Array(stride(from: 0, to: loose.count, by: 3)), id: \.self) { start in
                        row(Array(loose[start..<min(start + 3, loose.count)]))
                    }
                }
            }
            Text(T("books.footer"))
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 28)
    }

    /// Ein Kochbuch: „Sonntagsessen 3 ›“ (öffnet das ganze Buch), „…“ und bis zu drei Rezepte, `shown` zuerst das Titelbild.
    private func bookSection(_ book: Cookbook, shown: [UUID]) -> some View {
        let list = recipes.filter { $0.cookbookIDs.contains(book.id) }
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 0) {
                NavigationLink {
                    RecipeListView(bookID: book.id, title: book.name)
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Text(book.name)
                            .titleStyle()
                            .multilineTextAlignment(.leading)
                        Text(verbatim: "\(list.count)")
                            .font(Typo.note().monospacedDigit())
                            .foregroundStyle(Palette.sub)
                        Image(systemName: "chevron.right")
                            .font(.system(.footnote, design: .default, weight: .semibold))
                            .foregroundStyle(Palette.sub)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(book.name + ", " + TN("books.count", list.count))
                Menu {
                    Button {
                        nameText = book.name
                        renaming = book
                    } label: {
                        Label(T("books.rename"), systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        deleting = book
                    } label: {
                        Label(T("books.delete"), systemImage: "trash")
                    }
                } label: {
                    RoundIcon(symbol: "ellipsis")
                }
                .accessibilityLabel(T("detail.menu") + ", " + book.name)
                .padding(.trailing, -10)
            }
            row(shown.compactMap { id in list.first { $0.id == id } })
        }
    }

    /// Bis zu drei Kacheln nebeneinander; bei sehr großer Schrift Zeilen. Ein leeres Buch zeigt einen freien Platz.
    @ViewBuilder
    private func row(_ list: [SavedRecipe]) -> some View {
        if list.isEmpty {
            HStack(spacing: 12) {
                ZutatenKachel(zutaten: [], width: 56)
                Text(T("books.empty"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: 56)
        } else if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(list) { recipe in
                    NavigationLink { RecipeDetailView(recipe: recipe) } label: {
                        RecipeRow(recipe: recipe)
                            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        } else {
            fries(list)
        }
    }

    /// Ein Streifen ohne Lücken, darunter Titel und Minuten; jede Spalte öffnet ihr Rezept. Ein Rezept belegt ein Drittel.
    private func fries(_ list: [SavedRecipe]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(0..<3, id: \.self) { index in
                if index < list.count {
                    NavigationLink { RecipeDetailView(recipe: list[index]) } label: {
                        spalte(list[index], first: index == 0, last: index == list.count - 1)
                    }
                    .buttonStyle(.plain)
                } else {
                    Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                }
            }
        }
    }

    private func spalte(_ recipe: SavedRecipe, first: Bool, last: Bool) -> some View {
        let left = first ? Look.radius : 0, right = last ? Look.radius : 0
        let shape = UnevenRoundedRectangle(topLeadingRadius: left, bottomLeadingRadius: left, bottomTrailingRadius: right,
                                           topTrailingRadius: right, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            RezeptFlaeche(recipe: recipe)
                .frame(maxWidth: .infinity)
                .frame(height: 124)
                .clipShape(shape)
            FittedTitle(recipe.title, size: 16, lines: 2)
                .multilineTextAlignment(.leading)
                .padding(.top, 8)
                .padding(.trailing, 8)
            Text(recipe.minutes.map { T("common.minutes", $0) } ?? " ")
                .font(Typo.small().monospacedDigit())
                .foregroundStyle(Palette.sub)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func createBook() {
        let name = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        context.insert(Cookbook(name: name, sortIndex: (cookbooks.map(\.sortIndex).max() ?? -1) + 1))
        if save() { Haptics.success() }
    }

    /// Sichern; scheitert es, wird die Änderung zurückgenommen und gemeldet.
    @discardableResult
    private func save() -> Bool {
        do {
            try context.save()
            return true
        } catch {
            context.rollback()
            saveFailed = true
            return false
        }
    }

    private func renameBook() {
        let name = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let book = renaming, !name.isEmpty {
            book.name = name
            save()
        }
        renaming = nil
    }

    private func deleteBook() {
        guard let book = deleting else { return }
        let id = book.id
        for recipe in recipes where recipe.cookbookIDs.contains(id) {
            recipe.cookbookIDs.removeAll { $0 == id }
        }
        context.delete(book)
        save()
        deleting = nil
    }
}

/// Suche im Seitenkopf: ruhige Kapsel mit Lupe, Kreuz zum Leeren.
struct SuchFeld: View {
    @Binding var text: String
    let prompt: String
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Palette.subOnSoft)
                .accessibilityHidden(true)
            TextField("", text: $text, prompt: Text(prompt).foregroundColor(Palette.subOnSoft))
                .foregroundStyle(Palette.ink)
                .focused($focused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .accessibilityLabel(prompt)
            if !text.isEmpty {
                Button {
                    text = ""
                    focused = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.cancel"))
                .padding(.trailing, -14)
            }
        }
        .font(Typo.body())
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
        .background(Capsule().fill(Palette.soft))
        .contentShape(Capsule())
        .onTapGesture { focused = true }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Rezepte eines Kochbuchs (oder alle), durchsuchbar.
struct RecipeListView: View {
    let bookID: UUID?
    let title: String
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @State private var query = ""
    @State private var saveFailed = false
    @AppStorage(RecipeSort.storageKey) private var sortRaw = RecipeSort.newest.rawValue

    /// Rezepte dieser Liste (ohne Suche), Grundlage für die wählbaren Ordnungen.
    private var scope: [SavedRecipe] {
        recipes.filter { r in bookID.map { r.cookbookIDs.contains($0) } ?? true }
    }

    private var items: [SavedRecipe] {
        let list = scope
        return RecipeSort.resolve(sortRaw, for: list).apply(list.filter { RecipeSearch.matches($0, query) })
    }

    var body: some View {
        List {
            if items.isEmpty {
                if query.isEmpty {
                    LeereSeite(form: .ei, title: T("books.empty"), text: T("books.empty.text")) {
                        Button(T("home.empty.button")) { nav.showAdd = true }
                            .buttonStyle(FilledButtonStyle())
                    }
                    .padding(.top, 16)
                    .flatRow()
                } else {
                    Text(T("books.search.none"))
                        .font(Typo.body())
                        .foregroundStyle(Palette.sub)
                        .flatRow()
                }
            }
            ForEach(items) { recipe in
                NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
                    .swipeActions(edge: .trailing) {
                        if let bookID {
                            Button {
                                recipe.cookbookIDs.removeAll { $0 == bookID }
                                if !context.sichern() { saveFailed = true }
                            } label: {
                                Label(T("books.removeFrom"), systemImage: "minus.circle")
                            }
                            .tint(Palette.sub)
                        }
                    }
                    .flatRow(rule: true)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .screenBg()
        .navigationTitle(title)
        .saveFailedAlert(isPresented: $saveFailed)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: T("books.search"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if scope.count > 1 {
                    RecipeSortMenu(raw: $sortRaw, recipes: scope)
                }
            }
        }
    }
}

extension View {
    /// Listenzeile auf dem Bildschirmgrund, auf Wunsch mit feiner Linie oben.
    func flatRow(rule: Bool = false) -> some View {
        self
            .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
            .listRowSeparator(.hidden)
            .listRowBackground(
                Palette.bg
                    .overlay(alignment: .top) {
                        if rule { Hairline().padding(.horizontal, 20) }
                    }
            )
    }
}

/// Welche Rezepte die Übersicht je Kochbuch zeigt.
enum BuchBilder {
    /// `books`: je Buch seine Rezepte, das neueste zuerst. Jedes Buch bekommt erst ein eigenes Titelbild (Bücher mit wenigen Rezepten
    /// zuerst, sie haben keine Wahl), dann wird aufgefüllt: zuerst mit Rezepten, die noch nirgends stehen, sonst mit eigenen, damit rechts keine Lücke bleibt.
    static func auswahl<ID: Hashable>(_ books: [[ID]], je: Int = 3) -> [[ID]] {
        var shown = [[ID]](repeating: [], count: books.count)
        var used = Set<ID>()
        func gib(_ index: Int) {
            guard let next = books[index].first(where: { !used.contains($0) }) else { return }
            used.insert(next)
            shown[index].append(next)
        }
        let kleineZuerst = books.indices.sorted { (books[$0].count, $0) < (books[$1].count, $1) }
        kleineZuerst.forEach(gib)
        for index in books.indices where shown[index].isEmpty {
            if let first = books[index].first { shown[index].append(first) }
        }
        for _ in 1..<max(2, je) {
            for index in books.indices where shown[index].count < je { gib(index) }
        }
        for index in books.indices {
            let rest = books[index].filter { !shown[index].contains($0) }
            shown[index] += rest.prefix(max(0, je - shown[index].count))
        }
        return shown
    }
}
