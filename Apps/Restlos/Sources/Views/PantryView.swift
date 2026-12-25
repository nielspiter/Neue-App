import SwiftUI
import SwiftData
import PhotoCore

/// Vorrat und Einkaufsliste: was weg muss, was fehlt.
struct PantryView: View {
    enum Part: String, CaseIterable { case pantry, shopping }

    @Environment(\.theme) private var theme
    @State private var section: Part = .pantry
    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker(T("pantry.title"), selection: $section) {
                    Text(T("pantry.segment.pantry")).tag(Part.pantry)
                    Text(T("pantry.segment.shopping")).tag(Part.shopping)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)

                switch section {
                case .pantry: PantryList(onScan: onScan)
                case .shopping: ShoppingList()
                }
            }
            .screenBackground()
            .navigationTitle(section == .pantry ? T("pantry.title") : T("shopping.title"))
            .onAppear {
                if UserDefaults.standard.string(forKey: "pantrySection") == "shopping" { section = .shopping }
            }
        }
    }
}

// MARK: Vorrat

private struct PantryList: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var items: [PantryItem]
    let onScan: () -> Void
    @State private var showAdd = false
    @State private var editing: PantryItem?

    private func group(_ urgencies: [Pantry.Urgency]) -> [PantryItem] {
        items.filter { urgencies.contains(Pantry.urgency(daysLeft: $0.daysLeft())) }
    }

    var body: some View {
        Group {
            if items.isEmpty {
                EmptyStateView(systemImage: "refrigerator", title: T("pantry.empty.title"), message: T("pantry.empty.body"),
                               actionTitle: T("scan.title"), action: onScan)
                    .frame(maxHeight: .infinity)
            } else {
                List {
                    let urgent = group([.expired, .today])
                    let soon = group([.soon])
                    let fine = group([.fine])
                    if !urgent.isEmpty || !soon.isEmpty {
                        Button(action: onScan) {
                            Label(T("pantry.cookUrgent", (urgent + soon).count), systemImage: "camera.fill")
                        }
                        .buttonStyle(.primary)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    section(T("pantry.group.today"), urgent)
                    section(T("pantry.group.soon"), soon)
                    section(T("pantry.group.fine"), fine)
                    SwiftUI.Section {
                        DisclosureGroup(T("pantry.dates.title")) {
                            Text(T("pantry.dates.body")).font(.footnote).foregroundStyle(.secondary)
                        }
                        .font(theme.font(.subheadline, weight: .semibold))
                    } footer: {
                        Text(T("pantry.hint"))
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
                    .accessibilityLabel(T("pantry.add"))
            }
        }
        .sheet(isPresented: $showAdd) { AddPantryItemSheet().presentationDetents([.medium]) }
        .sheet(item: $editing) { item in EditPantryItemSheet(item: item).presentationDetents([.medium]) }
    }

    @ViewBuilder
    private func section(_ title: String, _ list: [PantryItem]) -> some View {
        if !list.isEmpty {
            SwiftUI.Section(title) {
                ForEach(list) { item in
                    Button { editing = item } label: { PantryRow(item: item) }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("pantry.edit.hint"))
                        .swipeActions(edge: .leading) {
                            Button { mark(item, used: true) } label: { Label(T("pantry.used"), systemImage: "checkmark") }
                                .tint(theme.accent)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { mark(item, used: false) } label: { Label(T("pantry.wasted"), systemImage: "trash") }
                            Button { extend(item) } label: { Label(T("pantry.extend"), systemImage: "calendar.badge.plus") }
                                .tint(.orange)
                        }
                        .contextMenu {
                            Button { mark(item, used: true) } label: { Label(T("pantry.used"), systemImage: "checkmark") }
                            Button { extend(item) } label: { Label(T("pantry.extend"), systemImage: "calendar.badge.plus") }
                            Button(role: .destructive) { mark(item, used: false) } label: { Label(T("pantry.wasted"), systemImage: "trash") }
                        }
                }
            }
        }
    }

    private func mark(_ item: PantryItem, used: Bool) {
        withAnimation {
            if used { item.usedAt = .now; Haptics.success() } else { item.discardedAt = .now; Haptics.tap() }
            try? context.save()
        }
        Task { await PantryReminder.refresh(context: context) }
    }

    private func extend(_ item: PantryItem) {
        item.useBy = Calendar.current.date(byAdding: .day, value: 2, to: max(item.useBy, .now)) ?? item.useBy
        try? context.save()
        Task { await PantryReminder.refresh(context: context) }
    }
}

struct PantryRow: View {
    @Environment(\.theme) private var theme
    let item: PantryItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: Pantry.symbol(for: item.category))
                .foregroundStyle(theme.accent)
                .frame(width: 30, height: 30)
                .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(theme.font(.body, weight: .semibold))
                if !item.amount.isEmpty {
                    Text(item.amount).font(.caption).foregroundStyle(.secondary)
                }
                if item.category == "meat_fish" {
                    Label(T("pantry.meatWarn"), systemImage: "exclamationmark.triangle.fill")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.red)
                }
            }
            Spacer()
            DaysLeftPill(daysLeft: item.daysLeft())
        }
        .accessibilityElement(children: .combine)
    }
}

/// "noch 2 Tage" mit Ampelfarbe.
struct DaysLeftPill: View {
    let daysLeft: Int

    private var urgency: Pantry.Urgency { Pantry.urgency(daysLeft: daysLeft) }

    private var color: Color {
        switch urgency {
        case .expired: return .red
        case .today: return .orange
        case .soon: return .yellow
        case .fine: return .green
        }
    }

    private var text: String {
        switch urgency {
        case .expired: return T("days.over")
        case .today: return T("days.today")
        default: return daysLeft == 1 ? T("days.one") : T("days.n", daysLeft)
        }
    }

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.18), in: Capsule())
            .foregroundStyle(urgency == .soon ? Color.primary : color)
    }
}

private struct AddPantryItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name = ""
    @State private var amount = ""
    @State private var days = 3

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("pantry.add.name"), text: $name)
                TextField(T("pantry.add.amount"), text: $amount)
                Stepper(days == 1 ? T("pantry.add.days.one") : T("pantry.add.days", days), value: $days, in: 0...60)
            }
            .navigationTitle(T("pantry.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        let useBy = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
                        context.insert(PantryItem(name: name.trimmingCharacters(in: .whitespaces), amount: amount,
                                                  category: "other", useBy: useBy, estValue: 0))
                        try? context.save()
                        Task { await PantryReminder.refresh(context: context) }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

/// Haltbarkeit und Menge frei ändern (die Schätzung aus dem Foto ist nur ein Vorschlag).
private struct EditPantryItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var item: PantryItem

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("pantry.add.name"), text: $item.name)
                TextField(T("pantry.add.amount"), text: $item.amount)
                DatePicker(T("pantry.edit.date"), selection: $item.useBy, displayedComponents: .date)
                if item.category == "meat_fish" {
                    Text(T("pantry.meatWarn.long")).font(.footnote).foregroundStyle(.red)
                } else {
                    Text(T("pantry.edit.note")).font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(T("pantry.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        try? context.save()
                        Task { await PantryReminder.refresh(context: context) }
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: Einkaufsliste

private struct ShoppingList: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \ShoppingItem.addedAt) private var items: [ShoppingItem]
    @State private var newItem = ""
    @FocusState private var focused: Bool

    private var open: [ShoppingItem] { items.filter { !$0.done } }
    private var done: [ShoppingItem] { items.filter(\.done) }

    var body: some View {
        List {
            SwiftUI.Section {
                HStack {
                    TextField(T("shopping.add"), text: $newItem)
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(add)
                    Button(action: add) { Image(systemName: "plus.circle.fill").font(.title3) }
                        .disabled(newItem.trimmingCharacters(in: .whitespaces).isEmpty)
                        .accessibilityLabel(T("shopping.addButton"))
                }
            }
            if items.isEmpty {
                Text(T("shopping.empty"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
            }
            if !open.isEmpty {
                SwiftUI.Section(T("shopping.open", open.count)) {
                    ForEach(open) { row($0) }
                        .onDelete { offsets in offsets.forEach { context.delete(open[$0]) } }
                }
            }
            if !done.isEmpty {
                SwiftUI.Section {
                    ForEach(done) { row($0) }
                } header: {
                    HStack {
                        Text(T("shopping.done"))
                        Spacer()
                        Button(T("shopping.clear")) { withAnimation { for item in done { context.delete(item) } } }
                            .font(.caption.weight(.semibold))
                            .textCase(nil)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .toolbar {
            if !open.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: open.map { "• \($0.name)" }.joined(separator: "\n"), subject: Text(T("shopping.title"))) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel(T("shopping.share"))
                }
            }
        }
    }

    private func row(_ item: ShoppingItem) -> some View {
        Button {
            withAnimation { item.done.toggle() }
            Haptics.tap()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.done ? theme.accent : .secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name).strikethrough(item.done).foregroundStyle(item.done ? .secondary : .primary)
                    if let recipe = item.fromRecipe {
                        Text(T("shopping.for", recipe)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(item.done ? .isSelected : [])
    }

    private func add() {
        let name = newItem.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        context.insert(ShoppingItem(name: name))
        newItem = ""
        focused = true
    }
}

// MARK: Erinnerung "bald verbrauchen"

@MainActor
enum PantryReminder {
    static let id = "restlos.useby"

    /// Eine einzige Erinnerung für das nächste Ding, das bald weg muss (am Vortag bzw. am Tag um 17 Uhr).
    static func refresh(context: ModelContext) async {
        Reminders.cancel([id])
        guard UserDefaults.standard.bool(forKey: "restlos.reminder"), await Reminders.isAuthorized() else { return }
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.useBy)]))) ?? []).filter(\.isOpen)
        let calendar = Calendar.current
        for item in open {
            let dayBefore = calendar.date(byAdding: .day, value: -1, to: item.useBy) ?? item.useBy
            for day in [dayBefore, item.useBy] {
                guard let at = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: day), at > .now else { continue }
                let names = open.filter { calendar.isDate($0.useBy, inSameDayAs: item.useBy) }.prefix(3).map(\.name)
                await Reminders.scheduleOnce(id: id, at: at, title: T("rem.useby.title"),
                                             body: T("rem.useby.body", names.joined(separator: ", ")))
                return
            }
        }
    }
}
