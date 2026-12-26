import SwiftUI
import SwiftData
import PhotoCore

/// Einkauf: Was fehlt, hat einen leeren Kreis und steht oben. Gekauftes ist abgehakt und durchgestrichen.
struct ShoppingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \ShoppingItem.addedAt) private var items: [ShoppingItem]
    @State private var showAdd = false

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
                ForEach(open) { row($0) }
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
        VStack(alignment: .leading, spacing: 0) {
            FachZeile(name: item.name, rechts: "", haken: false)
            if let recipe = item.fromRecipe {
                Text(T("shopping.for", recipe)).font(.subheadline).foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, typeSize.isAccessibilitySize ? Kante.rand : 58)
                    .padding(.trailing, Kante.rand)
                    .padding(.vertical, 6)
            }
        }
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
