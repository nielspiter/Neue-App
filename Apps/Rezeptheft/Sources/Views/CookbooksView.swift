import SwiftUI
import SwiftData
import PhotoCore

/// Kochbücher als Regal: je Buch ein Brett, darauf seine Rezepte als Gläser (oder Fotos) zum Durchschieben.
/// Suche über Titel und Zutaten; „…“ am Brett zum Umbenennen und Löschen.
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
    @AppStorage(RecipeSort.storageKey) private var sortRaw = RecipeSort.newest.rawValue

    private var results: [SavedRecipe] {
        let found = recipes.filter { RecipeSearch.matches($0, query) }
        return RecipeSort.resolve(sortRaw, for: recipes).apply(found)
    }

    private var searching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                if searching {
                    found
                } else if recipes.isEmpty && cookbooks.isEmpty {
                    EmptyShelf(title: T("books.none"), text: T("books.none.text")) {
                        Button(T("home.empty.button")) { nav.showAdd = true }
                            .buttonStyle(FilledButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                } else {
                    shelves
                }
            }
            .screenBg()
            .navigationTitle(T("tab.cookbooks"))
            .searchable(text: $query, prompt: T("books.search"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        nameText = ""
                        showNew = true
                    } label: {
                        Text(T("books.new"))
                            .font(Typo.bodyBold())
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
                Text(verbatim: (deleting.map { $0.name + "\n" } ?? "") + T("books.delete.message"))
            }
        }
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

    /// „Alle Rezepte · 42“, je Kochbuch ein Brett, zuletzt das Brett mit den neuesten Rezepten.
    private var shelves: some View {
        VStack(alignment: .leading, spacing: 30) {
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                HStack(spacing: 8) {
                    Text(T("books.all.count", recipes.count))
                        .font(Typo.rowTitle())
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(.footnote, design: .default, weight: .semibold))
                        .foregroundStyle(Palette.sub)
                }
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            ForEach(cookbooks) { book in
                bookShelf(book)
            }
            let loose = recipes.filter { recipe in !cookbooks.contains { recipe.cookbookIDs.contains($0.id) } }
            if !loose.isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("books.loose"))
                        .font(Typo.section())
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, 20)
                    row(Array(loose.prefix(12)))
                }
            }
            Text(T("books.footer"))
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
        }
        .padding(.bottom, 28)
    }

    /// Ein Kochbuch: Name (öffnet das ganze Buch), „…“ und das Brett mit den neuesten Rezepten.
    private func bookShelf(_ book: Cookbook) -> some View {
        let list = recipes.filter { $0.cookbookIDs.contains(book.id) }
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 0) {
                NavigationLink {
                    RecipeListView(bookID: book.id, title: book.name)
                } label: {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(book.name)
                            .font(Typo.section())
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(TN("books.count", list.count))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
            .padding(.horizontal, 20)
            row(Array(list.prefix(12)))
        }
    }

    /// Gläser auf dem Brett, darunter die Namen. Ein leeres Buch zeigt einen freien Platz.
    private func row(_ list: [SavedRecipe]) -> some View {
        let width: CGFloat = 82
        let column: CGFloat = typeSize.isAccessibilitySize ? 190 : 104
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .jarBase, spacing: 10) {
                if list.isEmpty {
                    VStack(alignment: .leading, spacing: 5) {
                        JarView.empty(width: width)
                            .alignmentGuide(.jarBase) { $0[.bottom] }
                        Text(T("books.empty"))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                            .padding(.top, 8)
                    }
                }
                ForEach(list) { recipe in
                    NavigationLink {
                        RecipeDetailView(recipe: recipe)
                    } label: {
                        VStack(alignment: .leading, spacing: 0) {
                            RecipeJar(recipe: recipe, width: width)
                                .alignmentGuide(.jarBase) { $0[.bottom] }
                            Text(recipe.title)
                                .font(Typo.note().weight(.medium))
                                .foregroundStyle(Palette.ink)
                                .lineLimit(2)
                                .minimumScaleFactor(0.85)
                                .multilineTextAlignment(.leading)
                                .padding(.top, 13)
                            if !recipe.person.isEmpty {
                                Text(T("detail.from", recipe.person))
                                    .font(Typo.small())
                                    .foregroundStyle(Palette.sub)
                                    .lineLimit(1)
                            }
                        }
                        .frame(width: column, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .background(alignment: Alignment(horizontal: .leading, vertical: .jarBase)) {
                // Das Brett reicht über den ganzen Bildschirm, auch bei wenigen Gläsern.
                ShelfBoard(bleed: 0)
                    .frame(width: 4000)
                    .offset(x: -1000)
                    .alignmentGuide(.jarBase) { $0[.top] }
            }
        }
        .scrollClipDisabled()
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

private extension VerticalAlignment {
    /// Unterkante der Gläser = Oberkante des Bretts.
    struct JarBase: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat { context[.bottom] }
    }

    static let jarBase = VerticalAlignment(JarBase.self)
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
                if query.isEmpty {
                    EmptyShelf(title: T("books.empty"), text: T("books.empty.text")) {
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
}
