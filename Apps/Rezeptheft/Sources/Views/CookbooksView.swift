import SwiftUI
import SwiftData
import PhotoCore

/// Kochbücher (Bonschiene: Register mit großen Zahlen): „Alle Rezepte“ und eigene Kochbücher (anlegen, umbenennen, löschen), Suche über Titel und Zutaten.
struct CookbooksView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]
    @State private var query = ""
    @State private var showNew = false
    @State private var nameText = ""
    @State private var renaming: Cookbook?
    @State private var deleting: Cookbook?
    @AppStorage(RecipeSort.storageKey) private var sortRaw = RecipeSort.newest.rawValue

    private var results: [SavedRecipe] {
        let found = recipes.filter { RecipeSearch.matches($0, query) }
        return RecipeSort.resolve(sortRaw, for: recipes).apply(found)
    }

    var body: some View {
        NavigationStack {
            List {
                if query.trimmingCharacters(in: .whitespaces).isEmpty {
                    booksSection
                    if !recipes.isEmpty { recentSection }
                } else {
                    Section {
                        if results.isEmpty {
                            Text(T("books.search.none"))
                                .font(Typo.body())
                                .foregroundStyle(Palette.mute)
                                .bonRow()
                        }
                        ForEach(results) { recipe in
                            NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
                                .bonRow()
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .steelBackground()
            .navigationTitle(T("tab.cookbooks"))
            .searchable(text: $query, prompt: T("books.search"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        nameText = ""
                        showNew = true
                    } label: {
                        Label(T("books.newShort"), systemImage: "plus")
                            .labelStyle(.titleAndIcon)
                            .font(Typo.button(17))
                            .foregroundStyle(Palette.ink)
                            .padding(.horizontal, 10)
                            .frame(minHeight: 44)
                            .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.border))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("books.new"))
                }
            }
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
                Text(T("books.delete.message"))
            }
        }
    }

    /// Register: dunkler Kopf-Bon „Alle Rezepte“, darunter ein Bon mit allen Kochbüchern (große Zahlen), Zackenkante.
    private var booksSection: some View {
        Section {
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                HStack(spacing: 14) {
                    Text("\(recipes.count)")
                        .font(Typo.number(34))
                        .foregroundStyle(Palette.onDark)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(T("books.all"))
                        .font(Typo.rowTitle(20))
                        .foregroundStyle(Palette.onDark)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: 64)
                .accessibilityElement(children: .combine)
            }
            .listRowInsets(EdgeInsets(top: 4, leading: 30, bottom: 4, trailing: 30))
            .listRowBackground(Palette.dark.padding(.horizontal, 16).padding(.bottom, 8))
            .listRowSeparator(.hidden)
            let recentBook = lastUsed
            ForEach(cookbooks) { book in
                NavigationLink {
                    RecipeListView(bookID: book.id, title: book.name)
                } label: {
                    bookLabel(book, lastUsed: recentBook)
                }
                .bonRow(rule: true)
                .contextMenu {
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
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        deleting = book
                    } label: {
                        Label(T("books.delete"), systemImage: "trash")
                    }
                    Button {
                        nameText = book.name
                        renaming = book
                    } label: {
                        Label(T("books.rename"), systemImage: "pencil")
                    }
                    .tint(Palette.ink)
                }
            }
            Button {
                nameText = ""
                showNew = true
            } label: {
                Label(T("books.new"), systemImage: "plus")
                    .font(Typo.button(17))
                    .foregroundStyle(Palette.accent)
                    .frame(minHeight: 48)
            }
            .bonRow(rule: !cookbooks.isEmpty)
            tearRow
            Text(T("books.footer"))
                .font(Typo.note())
                .foregroundStyle(Palette.mute)
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 12, trailing: 16))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        }
    }

    /// Zackenkante als eigene Listenzeile unter dem Bon.
    private var tearRow: some View {
        ZigzagEdge()
            .fill(Palette.card)
            .frame(height: Bon.tear)
            .padding(.horizontal, 16)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .accessibilityHidden(true)
    }

    private var recentSection: some View {
        Section {
            ForEach(Array(recipes.prefix(10))) { recipe in
                NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
                    .bonRow(rule: true)
            }
            tearRow
        } header: {
            Kicker(T("home.recent"))
                .textCase(nil)
                .padding(.top, 8)
        }
    }

    /// Zuletzt benutztes Kochbuch: das Buch des zuletzt gekochten oder gespeicherten Rezepts (nur dort steht „zuletzt benutzt“).
    private var lastUsed: (book: UUID, recipe: String)? {
        let known = Set(cookbooks.map(\.id))
        let candidates = recipes.filter { r in r.cookbookIDs.contains { known.contains($0) } }
        guard let recent = candidates.max(by: { ($0.lastCookedAt ?? $0.createdAt) < ($1.lastCookedAt ?? $1.createdAt) }),
              let book = recent.cookbookIDs.first(where: { known.contains($0) }) else { return nil }
        return (book, recent.title)
    }

    private func bookLabel(_ book: Cookbook, lastUsed: (book: UUID, recipe: String)?) -> some View {
        let count = recipes.filter { $0.cookbookIDs.contains(book.id) }.count
        let recent = lastUsed.flatMap { $0.book == book.id ? $0.recipe : nil }
        return HStack(spacing: 14) {
            Text("\(count)")
                .font(Typo.number(26))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: 50, alignment: .trailing)
            VStack(alignment: .leading, spacing: 2) {
                Text(book.name)
                    .font(Typo.rowTitle(19))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let recent {
                    Text(T("books.lastUsed", recent))
                        .font(Typo.note())
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 60)
        .accessibilityElement(children: .combine)
    }

    private func createBook() {
        let name = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        context.insert(Cookbook(name: name, sortIndex: (cookbooks.map(\.sortIndex).max() ?? -1) + 1))
        try? context.save()
        Haptics.success()
    }

    private func renameBook() {
        let name = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let book = renaming, !name.isEmpty {
            book.name = name
            try? context.save()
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
        try? context.save()
        deleting = nil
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
                VStack(alignment: .leading, spacing: 10) {
                    Text(query.isEmpty ? T("books.empty") : T("books.search.none"))
                        .font(Typo.body())
                        .foregroundStyle(Palette.mute)
                    if query.isEmpty {
                        Button {
                            nav.showAdd = true
                        } label: {
                            Label(T("home.empty.button"), systemImage: "plus")
                        }
                        .font(Typo.button(17))
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 48)
                    }
                }
                .bonRow()
            }
            ForEach(items) { recipe in
                NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
                    .swipeActions(edge: .trailing) {
                        if let bookID {
                            Button {
                                recipe.cookbookIDs.removeAll { $0 == bookID }
                                try? context.save()
                            } label: {
                                Label(T("books.removeFrom"), systemImage: "minus.circle")
                            }
                            .tint(Palette.warn)
                        }
                    }
                    .bonRow(rule: true)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .steelBackground()
        .navigationTitle(title)
        .searchable(text: $query, prompt: T("books.search"))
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
    /// Listenzeile als Teil eines Bons: weiße Fläche mit Rand 16, auf Wunsch gestrichelte Linie oben.
    func bonRow(rule: Bool = false) -> some View {
        self
            .listRowInsets(EdgeInsets(top: 4, leading: 30, bottom: 4, trailing: 30))
            .listRowSeparator(.hidden)
            .listRowBackground(
                Palette.card
                    .overlay(alignment: .top) {
                        if rule { DashedRule().padding(.horizontal, 14) }
                    }
                    .padding(.horizontal, 16)
            )
    }
}
