import SwiftUI
import SwiftData
import PhotoCore

/// Kochbücher: je Buch die drei neuesten Rezepte als Kacheln mit Bild oder Foto, der Name öffnet das ganze Buch.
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
        }
    }

    /// Kopf wie bei Plan und Einkauf: kleine Zeile mit der Aktion rechts, darunter der Titel, dann die Suche.
    /// Eigenes Feld statt `searchable`: iOS 26 legt es sonst unten über die Rezepte.
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text(TN("books.count", recipes.count))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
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

    /// „Alle Rezepte  42 ›“, je Kochbuch eine Reihe Kacheln, zuletzt Rezepte ohne Buch.
    private var overview: some View {
        VStack(alignment: .leading, spacing: 30) {
            NavigationLink {
                RecipeListView(bookID: nil, title: T("books.all"))
            } label: {
                HStack(spacing: 8) {
                    Text(T("books.all"))
                        .font(Typo.rowTitle())
                    Spacer(minLength: 0)
                    Text(verbatim: "\(recipes.count)")
                        .font(Typo.body().monospacedDigit())
                        .foregroundStyle(Palette.sub)
                    Image(systemName: "chevron.right")
                        .font(.system(.footnote, design: .default, weight: .semibold))
                        .foregroundStyle(Palette.sub)
                }
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            ForEach(cookbooks) { book in
                bookSection(book)
            }
            let loose = recipes.filter { recipe in !cookbooks.contains { recipe.cookbookIDs.contains($0.id) } }
            if !loose.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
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

    /// Ein Kochbuch: „Sonntagsessen 3 ›“ (öffnet das ganze Buch), „…“ und die drei neuesten Rezepte.
    private func bookSection(_ book: Cookbook) -> some View {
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
            row(Array(list.prefix(3)))
        }
    }

    /// Bis zu drei Kacheln nebeneinander; bei sehr großer Schrift Zeilen. Ein leeres Buch zeigt einen freien Platz.
    @ViewBuilder
    private func row(_ list: [SavedRecipe]) -> some View {
        if list.isEmpty {
            HStack(spacing: 12) {
                Zeichen(width: 56)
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
            HStack(alignment: .top, spacing: 12) {
                ForEach(0..<3, id: \.self) { index in
                    if index < list.count {
                        NavigationLink { RecipeDetailView(recipe: list[index]) } label: { tile(list[index]) }
                            .buttonStyle(.plain)
                    } else {
                        Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                    }
                }
            }
        }
    }

    /// Kachel: dieselbe Komposition wie auf der Startseite (oder das Foto randvoll), darunter Minuten und Titel.
    private func tile(_ recipe: SavedRecipe) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if let photo = recipe.photo {
                    FotoKachel(image: photo, zutaten: recipe.zutaten)
                } else {
                    RoundedRectangle(cornerRadius: Look.radius, style: .continuous)
                        .fill(Palette.tile)
                        .overlay(alignment: .bottom) {
                            StilllebenBild(recipe.zutaten, ground: Palette.tile, companions: 4).padding(.bottom, 4)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
                }
            }
            .frame(height: 92)
            Text(recipe.minutes.map { T("common.minutes", $0) } ?? " ")
                .font(Typo.small().monospacedDigit())
                .foregroundStyle(Palette.sub)
                .lineLimit(1)
                .padding(.top, 8)
            FittedTitle(recipe.title, size: 16, lines: 2)
                .multilineTextAlignment(.leading)
                .padding(.top, 1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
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
