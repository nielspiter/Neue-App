import SwiftUI
import PhotoCore

/// Eigene Kategorien aus dem Profil: antippen zum Ändern, darunter eine neue.
struct OwnCategoriesView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var editing: Choice?

    /// Was das zweite Blatt zeigt; `category` leer = neu.
    private struct Choice: Identifiable {
        let id = UUID()
        var category: Category?
    }

    var body: some View {
        MRSheetPage(fits: true) {
            MRCloseHead(title: T("cat.own.title")) { dismiss() }
            Text(T("cat.own.use").mrTied).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 4).padding(.bottom, 8)
            ForEach(store.ownCategories) { category in
                Button { editing = Choice(category: category) } label: {
                    MRChoiceRow(title: category.title, value: "", glyph: .chevronRight, first: category == store.ownCategories.first)
                }
                .buttonStyle(.plain)
            }
            MRPlusRow(title: T("cat.own.new"), first: store.ownCategories.isEmpty) { editing = Choice() }
                .accessibilityIdentifier("addCategory")
        } foot: { EmptyView() }
        .sheet(item: $editing) { OwnCategoryView(category: $0.category) }
    }
}

/// Eine eigene Kategorie anlegen oder ändern: Name und Zeichen.
struct OwnCategoryView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var sign: String
    @State private var confirmDelete = false
    private let old: Category?
    private let onSaved: (Category) -> Void

    init(category: Category? = nil, onSaved: @escaping (Category) -> Void = { _ in }) {
        old = category
        self.onSaved = onSaved
        _name = State(initialValue: category?.own?.name ?? "")
        _sign = State(initialValue: category?.own?.sign ?? "")
    }

    private var wanted: Category? { Category.own(name: name, sign: sign) }
    private var hasChanges: Bool { name != (old?.own?.name ?? "") || sign != (old?.own?.sign ?? "") }
    private var taken: Bool { store.isTaken(wanted?.own?.name ?? "", except: old) }

    var body: some View {
        MRForm(fits: true, hasChanges: hasChanges, canSave: wanted != nil && !taken, onCancel: { dismiss() }, onSave: save) {
            MRTitle(old?.title ?? T("cat.own.new"), icons: 1)
        } content: {
            MRTextRow(title: T("cat.own.name"), prompt: T("edit.add"), text: $name, first: true)
            Menu {
                Button(T("cat.own.noSign")) { sign = "" }
                ForEach(Category.signs, id: \.self) { s in Button(s) { sign = s } }
            } label: { MRChoiceRow(title: T("cat.own.sign"), value: sign.isEmpty ? T("cat.own.noSign") : sign) }
            MRRule()
            Text(T(taken ? "cat.own.taken" : "cat.own.use").mrTied).mr(.link).foregroundStyle(taken ? MR.over : MR.sub).mrWrap().padding(.top, 12)
            if old != nil {
                Button { confirmDelete = true } label: { MRLink(T("cat.own.delete"), color: MR.over) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("deleteCategory")
                    .padding(.top, 8)
            }
        }
        .confirmationDialog(T("cat.own.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("cat.own.delete"), role: .destructive) {
                if let old { store.deleteCategory(old) }
                dismiss()
            }
        } message: {
            Text(T("cat.own.delete.message"))
        }
    }

    private func save() {
        guard let new = store.saveCategory(name: name, sign: sign, replacing: old) else { return }
        Haptics.success()
        onSaved(new)
        dismiss()
    }
}
