import SwiftUI
import SwiftData
import PhotoCore

/// Kochbücher (Safranfaden): Karte „Alle Rezepte“ mit großer Zahl, eigene Kochbücher mit großen leichten Zahlen zum Aufklappen
/// (anlegen, umbenennen, löschen), Suche über Titel und Zutaten.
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
    /// Aufgeklappte Kochbücher.
    @State private var expanded: Set<UUID> = []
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
                                .foregroundStyle(Palette.sub)
                                .flatRow()
                        }
                        ForEach(results) { recipe in
                            NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
                                .flatRow(rule: true)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .screenBg()
            .navigationTitle(T("tab.cookbooks"))
            .searchable(text: $query, prompt: T("books.search"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        nameText = ""
                        showNew = true
                    } label: {
                        Label(T("books.new"), systemImage: "plus")
                            .labelStyle(.titleAndIcon)
                            .font(Typo.note().weight(.semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(minHeight: 44)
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

    /// Karte „Alle Rezepte · auch ohne Kochbuch“ mit großer Zahl, darunter die Kochbücher (Name, zwei Beispielrezepte,
    /// große leichte Zahl, Aufklapp-Pfeil); aufgeklappt drei Rezepte mit Dauer und „Alle 12 öffnen“.
    private var booksSection: some View {
        Section {
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("books.all"))
                            .font(Typo.rowTitle())
                            .foregroundStyle(Palette.ink)
                        Text(T("books.all.sub"))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                    }
                    Spacer(minLength: 0)
                    BigNumber("\(recipes.count)", size: 44)
                }
                .frame(minHeight: 64)
                .accessibilityElement(children: .combine)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 36, bottom: 8, trailing: 32))
            .listRowBackground(
                RoundedRectangle(cornerRadius: Look.radius, style: .continuous)
                    .fill(Palette.card)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 2)
            )
            .listRowSeparator(.hidden)
            ForEach(cookbooks) { book in
                bookRows(book)
            }
            Text(T("books.footer"))
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
                .listRowInsets(EdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        }
    }

    /// Ein Kochbuch: Kopfzeile (aufklappen) und aufgeklappt bis zu drei Rezepte + „Alle öffnen“.
    @ViewBuilder
    private func bookRows(_ book: Cookbook) -> some View {
        let list = recipes.filter { $0.cookbookIDs.contains(book.id) }
        let open = expanded.contains(book.id)
        Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) {
                if open { expanded.remove(book.id) } else { expanded.insert(book.id) }
            }
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(book.name)
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !list.isEmpty {
                        Text(list.prefix(2).map(\.title).joined(separator: ", "))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                BigNumber("\(list.count)", size: 34)
                Image(systemName: open ? "chevron.up" : "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.sub)
            }
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(open ? .isSelected : [])
        .flatRow(rule: true)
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
        if open {
            let shown = Array(list.prefix(3))
            ForEach(Array(shown.enumerated()), id: \.element.id) { index, recipe in
                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    HStack {
                        Text(recipe.title)
                            .font(Typo.body())
                            .foregroundStyle(Palette.ink)
                            .lineLimit(2)
                        Spacer(minLength: 8)
                        if let m = recipe.minutes {
                            Text(T("common.minutes", m))
                                .font(Typo.small())
                                .foregroundStyle(Palette.sub)
                        }
                    }
                    .frame(minHeight: 40)
                }
                .softRow(top: index == 0, bottom: false)
            }
            NavigationLink {
                RecipeListView(bookID: book.id, title: book.name)
            } label: {
                Text(list.isEmpty ? T("books.empty") : T("books.openAll", list.count))
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(list.isEmpty ? Palette.sub : Palette.ink)
                    .frame(minHeight: 40)
            }
            .softRow(top: shown.isEmpty, bottom: true)
        }
    }

    private var recentSection: some View {
        Section {
            ForEach(Array(recipes.prefix(10))) { recipe in
                NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe) }
                    .flatRow(rule: true)
            }
        } header: {
            Text(T("home.recent"))
                .font(Typo.rowTitle())
                .foregroundStyle(Palette.ink)
                .textCase(nil)
                .padding(.top, 8)
                .padding(.leading, 4)
        }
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
                        .foregroundStyle(Palette.sub)
                    if query.isEmpty {
                        Button {
                            nav.showAdd = true
                        } label: {
                            Label(T("home.empty.button"), systemImage: "plus")
                        }
                        .font(Typo.button())
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 48)
                    }
                }
                .flatRow()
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

    /// Listenzeile auf ruhiger Aufklapp-Fläche (oben bzw. unten gerundet).
    func softRow(top: Bool, bottom: Bool) -> some View {
        self
            .listRowInsets(EdgeInsets(top: 2, leading: 36, bottom: 2, trailing: 36))
            .listRowSeparator(.hidden)
            .listRowBackground(
                UnevenRoundedRectangle(topLeadingRadius: top ? 14 : 0, bottomLeadingRadius: bottom ? 14 : 0,
                                       bottomTrailingRadius: bottom ? 14 : 0, topTrailingRadius: top ? 14 : 0,
                                       style: .continuous)
                    .fill(Palette.soft)
                    .padding(.horizontal, 20)
                    .padding(.bottom, bottom ? 8 : 0)
            )
    }
}
