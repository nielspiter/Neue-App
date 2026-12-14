import SwiftUI
import SwiftData
import PhotoCore

/// Kochbücher: „Alle Rezepte“ und eigene Kochbücher (anlegen, umbenennen, löschen), Suche über Titel und Zutaten.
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

    private var results: [SavedRecipe] { recipes.filter { RecipeSearch.matches($0, query) } }

    var body: some View {
        NavigationStack {
            List {
                if query.trimmingCharacters(in: .whitespaces).isEmpty {
                    booksSection
                    if !recipes.isEmpty { recentSection }
                } else {
                    Section {
                        if results.isEmpty {
                            Text(T("books.search.none")).foregroundStyle(Palette.muted)
                        }
                        ForEach(results) { recipe in
                            NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
                        }
                    }
                    .listRowBackground(Palette.card)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .paperBackground()
            .navigationTitle(T("tab.cookbooks"))
            .searchable(text: $query, prompt: T("books.search"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        nameText = ""
                        showNew = true
                    } label: {
                        Image(systemName: "folder.badge.plus")
                    }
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

    private var booksSection: some View {
        Section {
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                bookLabel(symbol: "books.vertical", name: T("books.all"), count: recipes.count)
            }
            ForEach(cookbooks) { book in
                NavigationLink {
                    RecipeListView(bookID: book.id, title: book.name)
                } label: {
                    bookLabel(symbol: book.symbol, name: book.name, count: recipes.filter { $0.cookbookIDs.contains(book.id) }.count)
                }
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
                    .tint(Palette.basil)
                }
            }
            Button {
                nameText = ""
                showNew = true
            } label: {
                Label(T("books.new"), systemImage: "plus")
                    .foregroundStyle(Palette.tomato)
            }
        } footer: {
            if cookbooks.isEmpty { Text(T("books.footer")) }
        }
        .listRowBackground(Palette.card)
    }

    private var recentSection: some View {
        Section {
            ForEach(Array(recipes.prefix(10))) { recipe in
                NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
            }
        } header: {
            Text(T("home.recent"))
                .font(.heft(.title3))
                .foregroundStyle(Palette.ink)
                .textCase(nil)
        }
        .listRowBackground(Palette.card)
    }

    private func bookLabel(symbol: String, name: String, count: Int) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .foregroundStyle(Palette.tomato)
                .frame(width: 28)
            Text(name)
                .font(.heft(.headline, weight: .semibold))
                .foregroundStyle(Palette.ink)
            Spacer()
            Text("\(count)")
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .monospacedDigit()
        }
        .padding(.vertical, 4)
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

    private var items: [SavedRecipe] {
        recipes.filter { r in
            (bookID.map { r.cookbookIDs.contains($0) } ?? true) && RecipeSearch.matches(r, query)
        }
    }

    var body: some View {
        List {
            if items.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text(query.isEmpty ? T("books.empty") : T("books.search.none"))
                        .foregroundStyle(Palette.muted)
                    if query.isEmpty {
                        Button {
                            nav.showAdd = true
                        } label: {
                            Label(T("home.empty.button"), systemImage: "plus")
                        }
                        .foregroundStyle(Palette.tomato)
                    }
                }
                .listRowBackground(Palette.card)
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
            }
            .listRowBackground(Palette.card)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle(title)
        .searchable(text: $query, prompt: T("books.search"))
    }
}
