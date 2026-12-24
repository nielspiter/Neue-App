import SwiftUI
import SwiftData
import PhotoCore

/// Kochbücher (Safranfaden, Runde 2): „Alle Rezepte · 42“ als normale Zeile, je Kochbuch ein Stapel aus den zwei zuletzt
/// gespeicherten Gerichten des Buchs (Zeichnung oder Foto), Name, „12 Rezepte · Zuletzt: Shakshuka“, Pfeil zum Aufklappen
/// (anlegen, umbenennen, löschen); Suche über Titel und Zutaten.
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
                        let styles = results.dishStyles
                        ForEach(results) { recipe in
                            NavigationLink { RecipeDetailView(recipe: recipe) } label: {
                                RecipeRow(recipe: recipe, style: styles[recipe.id])
                            }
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

    /// „Alle Rezepte · 42“ als normale Zeile, darunter die Kochbücher.
    private var booksSection: some View {
        Section {
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                HStack(spacing: 12) {
                    Text(T("books.all.count", recipes.count))
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: 52)
                .accessibilityElement(children: .combine)
            }
            .flatRow()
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

    /// Stapel eines Kochbuchs: die zwei zuletzt gespeicherten Gerichte (verschieden gefärbt); leer: das Zeichen des Buchs.
    @ViewBuilder
    private func stack(_ book: Cookbook, list: [SavedRecipe]) -> some View {
        let newest = Array(list.sorted { $0.createdAt > $1.createdAt }.prefix(2))
        if newest.isEmpty {
            Image(systemName: book.symbol)
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(Palette.sub)
                .frame(width: 48, height: 48)
                .background(Circle().fill(Palette.soft))
                .accessibilityHidden(true)
        } else {
            DishStack(styles: DishArt.avoidingRepeats(newest.map(\.dishStyle)))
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
            HStack(spacing: 14) {
                if !typeSize.isAccessibilitySize {
                    stack(book, list: list)
                        .frame(width: 74, alignment: .leading)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(book.name)
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(bookLine(list))
                        .font(Typo.small())
                        .foregroundStyle(Palette.sub)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: open ? "chevron.up" : "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.sub)
            }
            .frame(minHeight: 64)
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
                    .frame(minHeight: 44)
                }
                .softRow(top: index == 0, bottom: false)
            }
            NavigationLink {
                RecipeListView(bookID: book.id, title: book.name)
            } label: {
                Text(list.isEmpty ? T("books.empty") : TN("books.openAll", list.count))
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(list.isEmpty ? Palette.sub : Palette.ink)
                    .frame(minHeight: 44)
            }
            .softRow(top: shown.isEmpty, bottom: true)
        }
    }

    /// „12 Rezepte · Zuletzt: Shakshuka“.
    private func bookLine(_ list: [SavedRecipe]) -> String {
        guard let latest = list.max(by: { $0.createdAt < $1.createdAt }) else { return TN("books.count", 0) }
        return TN("books.count", list.count) + " · " + T("books.latest", latest.title)
    }

    private var recentSection: some View {
        let shown = Array(recipes.prefix(10))
        let styles = shown.dishStyles
        return Section {
            ForEach(shown) { recipe in
                NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe, style: styles[recipe.id]) }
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
        let styles = items.dishStyles
        return List {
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
                NavigationLink { RecipeDetailView(recipe: recipe) } label: { RecipeRow(recipe: recipe, style: styles[recipe.id]) }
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
