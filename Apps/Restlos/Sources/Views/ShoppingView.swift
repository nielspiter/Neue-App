import SwiftUI
import SwiftData
import PhotoCore

/// Einkauf: Was fehlt, hat einen leeren Kreis und steht oben, beim Rezept mit dem Foto des Gerichts auf dem schwarzen Brett. Gekauftes ist abgehakt und durchgestrichen.
struct ShoppingView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ShoppingItem.addedAt) private var items: [ShoppingItem]
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showAdd = false

    /// Was einem Rezept fehlt.
    private struct Gruppe: Identifiable {
        let id: String
        let items: [ShoppingItem]
    }

    private var groups: [Gruppe] {
        var titles: [String] = []
        for title in self.open.compactMap(\.fromRecipe) where !titles.contains(title) { titles.append(title) }
        return titles.map { title in Gruppe(id: title, items: self.open.filter { $0.fromRecipe == title }) }
    }

    /// Selbst Aufgeschriebenes, ohne Rezept.
    private var own: [ShoppingItem] { self.open.filter { $0.fromRecipe == nil } }

    private var open: [ShoppingItem] { items.filter { !$0.done } }
    private var done: [ShoppingItem] { items.filter(\.done) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Titel(text: T("shopping.title"))
                    Spacer(minLength: 12)
                    if !open.isEmpty {
                        ShareLink(item: open.map(\.name).joined(separator: "\n")) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 18, weight: .semibold))
                                .frame(width: 44, height: 44)
                                .background(Kante.flaeche, in: Circle())
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("shopping.share"))
                    }
                }
                .padding(.horizontal, Kante.rand)
                .padding(.top, 8)
                if items.isEmpty {
                    LeeresBrett(wort: T("shopping.empty.title"), text: T("shopping.empty"), voll: true)
                }
                ForEach(groups) { group in
                    dishHeader(group.id)
                    ForEach(group.items) { row($0) }
                }
                if !own.isEmpty {
                    VStack(alignment: .leading, spacing: 0) { ForEach(own) { row($0) } }
                        .padding(.top, groups.isEmpty ? 0 : 20)
                }
                if !done.isEmpty {
                    HStack {
                        Text(T("shopping.done")).foregroundStyle(Kante.grau)
                        Spacer(minLength: 12)
                        Button(action: clear) {
                            Text(T("shopping.clear")).font(.body.weight(.semibold)).frame(minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 30)
                    ForEach(done) { row($0) }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 20)
        }
        .seite()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button { showAdd = true } label: { Label(T("shopping.add"), systemImage: "plus") }
                .buttonStyle(KantenKnopf())
                .padding(.horizontal, Kante.rand)
                .padding(.vertical, 12)
                .background(Kante.grund)
        }
        .sheet(isPresented: $showAdd) { ShoppingAddSheet().presentationDetents([.medium]).schriftgrenze() }
    }

    /// „für Tomaten-Omelett“ neben dem Teller. Ohne passendes Foto steht nur der Name da.
    private func dishHeader(_ title: String) -> some View {
        let idea = recipes.first { $0.title == title }?.idea
        let datei = typeSize.isAccessibilitySize ? nil : idea.flatMap { Beispielbild.datei($0) }
        return GerichtZeile(titel: T("shopping.for", title), datei: datei, stark: true, pfeil: false)
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
    }

    private func row(_ item: ShoppingItem) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.3)) { item.done.toggle() }
            try? context.save()
        } label: {
            if item.done {
                FachZeile(name: item.name, rechts: "", haken: true, gedimmt: true, brett: 1, gestrichen: true)
            } else {
                openRow(item)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([item.name, item.fromRecipe.map { T("shopping.for", $0) }].compactMap { $0 }.joined(separator: ", "))
        .accessibilityValue(T(item.done ? "shopping.done" : "shopping.missing"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: Text(T("shopping.delete"))) { delete(item) }
        .contextMenu {
            Button(role: .destructive) { delete(item) } label: { Label(T("shopping.delete"), systemImage: "trash") }
        }
    }

    private func openRow(_ item: ShoppingItem) -> some View {
        FachZeile(name: item.name, rechts: "", haken: false)
            .contentShape(Rectangle())
    }

    private func delete(_ item: ShoppingItem) {
        withAnimation { context.delete(item) }
        try? context.save()
    }

    private func clear() {
        withAnimation { done.forEach { context.delete($0) } }
        try? context.save()
    }
}

/// Mehrere Sachen hintereinander aufschreiben: Die Eingabetaste schreibt auf, das Feld bleibt offen.
private struct ShoppingAddSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var added: [String] = []
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(text: T("shopping.add"), size: 28).padding(.bottom, 12)
                TextField(T("shopping.add.name"), text: $name)
                    .font(.title3)
                    .focused($focused)
                    .submitLabel(.next)
                    .onSubmit { if trimmed.isEmpty { dismiss() } else { add(); focused = true } }
                    .frame(minHeight: 56)
                Linie()
                if !added.isEmpty {
                    Text(T("shopping.added", added.joined(separator: ", "))).foregroundStyle(Kante.grau).padding(.top, 10)
                }
                Button(T("common.done")) {
                    if !trimmed.isEmpty { add() }
                    dismiss()
                }
                .buttonStyle(KantenKnopf())
                .padding(.top, 16)
            }
            .padding(Kante.rand)
            .padding(.top, 8)
        }
        .foregroundStyle(Kante.tinte)
        .background(Kante.grund.ignoresSafeArea())
        .onAppear { focused = true }
    }

    private func add() {
        context.insert(ShoppingItem(name: trimmed))
        try? context.save()
        added.append(trimmed)
        name = ""
        Haptics.tick()
    }
}
