import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

// Der Vorrat selbst ist der Kühlschrank auf dem Start (HomeView, FridgeView). Hier: Blätter zum Ergänzen und Ändern,
// die Einkaufsliste und die Erinnerungen.

struct AddPantryItemSheet: View {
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
                        let trimmed = name.trimmingCharacters(in: .whitespaces)
                        let useBy = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
                        // Gruppe aus dem Namen: Hähnchen von Hand bekommt so auch die Warnung „zu verbrauchen bis“.
                        context.insert(PantryItem(name: trimmed, amount: amount, category: Pantry.guessCategory(trimmed),
                                                  useBy: useBy, estValue: 0))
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
struct EditPantryItemSheet: View {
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
                    Text(T("pantry.meatWarn.long")).font(.footnote).foregroundStyle(Kitchen.today)
                } else {
                    Text(T("pantry.edit.note")).font(.footnote).foregroundStyle(Color.readableSecondary)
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

/// Eigener Reiter „Einkauf“.
struct ShoppingScreen: View {
    var body: some View {
        NavigationStack {
            ShoppingList()
                .background(Kitchen.background.ignoresSafeArea())
                .navigationTitle(T("shopping.title"))
        }
    }
}

struct ShoppingList: View {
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
                    .foregroundStyle(Color.readableSecondary)
                    .listRowBackground(Color.clear)
            }
            if !open.isEmpty {
                SwiftUI.Section(T("shopping.open", open.count)) {
                    ForEach(open) { row($0) }
                        .onDelete { offsets in
                            let doomed = offsets.map { open[$0] }
                            doomed.forEach { context.delete($0) }
                            try? context.save()
                        }
                }
            }
            if !done.isEmpty {
                SwiftUI.Section {
                    ForEach(done) { row($0) }
                } header: {
                    HStack {
                        Text(T("shopping.done"))
                        Spacer()
                        Button(T("shopping.clear")) {
                            withAnimation { for item in done { context.delete(item) } }
                            try? context.save()
                        }
                        .font(.caption.weight(.semibold))
                        .textCase(nil)
                    }
                }
            }
            if UserDefaults.standard.bool(forKey: "seedDemo") {
                SwiftUI.Section { SampleDataNote() }.listRowBackground(Color.clear)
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
            try? context.save()
            Haptics.tap()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.done ? theme.accent : Color.readableSecondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name).strikethrough(item.done).foregroundStyle(item.done ? Color.readableSecondary : Color.primary)
                    if let recipe = item.fromRecipe {
                        Text(T("shopping.for", recipe)).font(.caption).foregroundStyle(Color.readableSecondary)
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
        try? context.save()
        newItem = ""
        focused = true
    }
}

// MARK: Erinnerungen

@MainActor
enum PantryReminder {
    /// Frühere Fassung plante nur eine Erinnerung unter dieser Kennung.
    static let legacyID = "restlos.useby"
    static let eveningID = "restlos.evening"

    /// Je Ding eine Erinnerung am Vortag und am Tag selbst um 17 Uhr (UseByPlan). Wird bei jedem Start, nach jeder
    /// Änderung am Vorrat und nach dem Kochen neu geplant.
    static func refresh(context: ModelContext) async {
        Reminders.cancel([legacyID])
        await DueReminders.cancelAll(group: UseByPlan.group)
        guard UserDefaults.standard.bool(forKey: RestlosKeys.reminder), await Reminders.isAuthorized() else { return }
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.useBy)]))) ?? []).filter(\.isOpen)
        let center = UNUserNotificationCenter.current()
        let defaults = UserDefaults.standard
        let batches = UseByPlan.plan(open, lastCatchUp: defaults.object(forKey: UseByPlan.catchUpKey) as? Date)
        // Nachholen höchstens einmal: Der Zeitpunkt wird gemerkt, danach zählt nur noch, was später dazukommt.
        if let catchUp = batches.first(where: \.isCatchUp) { defaults.set(catchUp.date, forKey: UseByPlan.catchUpKey) }
        for batch in batches {
            let body = UseByPlan.body(for: batch)
            guard !body.isEmpty else { continue }
            let content = UNMutableNotificationContent()
            content.title = T("rem.useby.title")
            content.body = body
            content.sound = .default
            content.threadIdentifier = UseByPlan.group
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: batch.date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: batch.id, content: content, trigger: trigger))
        }
    }

    /// Einschalten: fragt nach der Erlaubnis. Ohne Erlaubnis bleibt alles aus (nichts versprechen, was nicht kommt).
    @discardableResult
    static func enable(context: ModelContext) async -> Bool {
        guard await Reminders.requestPermission() else {
            UserDefaults.standard.set(false, forKey: RestlosKeys.reminder)
            return false
        }
        UserDefaults.standard.set(true, forKey: RestlosKeys.reminder)
        Reminders.cancel([eveningID])
        await Reminders.scheduleDaily(id: eveningID, hour: 17, minute: 30, title: "Restlos", body: T("rem.evening"))
        await refresh(context: context)
        return true
    }

    static func disable(context: ModelContext) async {
        UserDefaults.standard.set(false, forKey: RestlosKeys.reminder)
        Reminders.cancel([eveningID])
        await refresh(context: context)
    }

    /// Beim Start: Wurde die Erlaubnis in iOS entzogen, zeigt der Schalter „aus“ und nichts bleibt geplant.
    static func syncWithSystem(context: ModelContext) async {
        if UserDefaults.standard.bool(forKey: RestlosKeys.reminder), !(await Reminders.isAuthorized()) {
            await disable(context: context)
        } else {
            await refresh(context: context)
        }
    }

    /// Ist gerade wirklich eine Erinnerung möglich? (für Sätze wie „Restlos erinnert dich …“)
    static func isActive() async -> Bool {
        guard UserDefaults.standard.bool(forKey: RestlosKeys.reminder) else { return false }
        return await Reminders.isAuthorized()
    }

    /// „Alle Daten löschen“: geplante und schon zugestellte Mitteilungen weg.
    static func removeAll() async {
        Reminders.cancel([eveningID, legacyID, "restlos.timer"])
        await DueReminders.cancelAll(group: UseByPlan.group)
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
}
