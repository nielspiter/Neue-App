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
                // D27: Platzhalter in kräftigerem Warmgrau statt iOS-Hellgrau (1,7:1).
                TextField(T("pantry.add.name"), text: $name, prompt: Text(T("pantry.add.name")).foregroundColor(Kitchen.placeholder))
                TextField(T("pantry.add.amount"), text: $amount, prompt: Text(T("pantry.add.amount")).foregroundColor(Kitchen.placeholder))
                Stepper(days == 1 ? T("pantry.add.days.one") : T("pantry.add.days", days), value: $days, in: 0...60)
            }
            .kitchenSheet(height: 340)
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
                // D26: Felder als änderbar erkennbar (Stift), Platzhalter kräftiger (D27).
                HStack {
                    TextField(T("pantry.add.name"), text: $item.name, prompt: Text(T("pantry.add.name")).foregroundColor(Kitchen.placeholder))
                    Image(systemName: "pencil").foregroundStyle(Kitchen.secondary).accessibilityHidden(true)
                }
                HStack {
                    TextField(T("pantry.add.amount"), text: $item.amount, prompt: Text(T("pantry.add.amount")).foregroundColor(Kitchen.placeholder))
                    Image(systemName: "pencil").foregroundStyle(Kitchen.secondary).accessibilityHidden(true)
                }
                DatePicker(T("pantry.edit.date"), selection: $item.useBy, displayedComponents: .date)
                if item.category == "meat_fish" {
                    // Lauf 5: Hinweis mit Warnsymbol statt Rot (Rot bleibt „heute“).
                    Label(T("pantry.meatWarn.long"), systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.ink)
                } else {
                    Text(T("pantry.edit.note")).font(.footnote).foregroundStyle(Kitchen.secondary)
                }
            }
            .kitchenSheet(height: 420)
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
                .toolbarBackground(Kitchen.background, for: .navigationBar)
        }
    }
}

extension View {
    /// D26: Blatt so hoch wie sein Inhalt (größer ziehbar), fester Creme-Grund statt durchscheinendem Glas.
    func kitchenSheet(height: CGFloat) -> some View {
        scrollContentBackground(.hidden)
            .background(Kitchen.background.ignoresSafeArea())
            .presentationDetents([.height(height), .large])
            .presentationBackground(Kitchen.background)
            .presentationDragIndicator(.visible)
            .tint(Kitchen.ink)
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
                    TextField(T("shopping.add"), text: $newItem, prompt: Text(T("shopping.add")).foregroundColor(Kitchen.placeholder))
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
                    .foregroundStyle(Kitchen.secondary)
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
        .tint(Kitchen.ink)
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
                    .foregroundStyle(item.done ? Kitchen.ink : Kitchen.missing)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name).strikethrough(item.done).foregroundStyle(item.done ? Kitchen.secondary : Color.primary)
                    if let recipe = item.fromRecipe {
                        Text(T("shopping.for", recipe)).font(.caption).foregroundStyle(Kitchen.secondary)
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

/// Schutzschicht um die Mitteilungszentrale von iOS. In der App die echte (`SystemReminderCenter`), in Tests eine
/// Attrappe: So ist auch der Zweig „Erinnerungen an und erlaubt“ prüfbar, ohne dass der Simulator Mitteilungen erlaubt.
protocol ReminderCenter {
    func isAuthorized() async -> Bool
    func pendingIDs() async -> [String]
    func add(_ request: UNNotificationRequest) async
    func remove(_ ids: [String])
    func removeDelivered()
}

struct SystemReminderCenter: ReminderCenter {
    func isAuthorized() async -> Bool { await Reminders.isAuthorized() }

    func pendingIDs() async -> [String] {
        let requests: [UNNotificationRequest] = await UNUserNotificationCenter.current().pendingNotificationRequests()
        return requests.map { $0.identifier }
    }

    func add(_ request: UNNotificationRequest) async {
        try? await UNUserNotificationCenter.current().add(request)
    }

    func remove(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    func removeDelivered() {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
}

@MainActor
enum PantryReminder {
    /// Frühere Fassung plante nur eine Erinnerung unter dieser Kennung.
    static let legacyID = "restlos.useby"
    /// Frühere Fassung: tägliche Abendfrage um 17:30, auch an Tagen mit „bald verbrauchen“ um 17:00. Wird beim
    /// Neuplanen entfernt; jetzt einzelne Abendfragen nur an Tagen ohne andere Mitteilung (`UseByPlan.eveningDates`).
    static let eveningID = "restlos.evening"

    /// Je Ding eine Erinnerung am Vortag und am Tag selbst um 17 Uhr (UseByPlan), an den übrigen Tagen die Abendfrage.
    /// Wird bei jedem Start, nach jeder Änderung am Vorrat und nach dem Kochen neu geplant.
    static func refresh(context: ModelContext) async {
        await refresh(context: context, center: SystemReminderCenter(), defaults: UserDefaults.standard, now: Date())
    }

    static func refresh(context: ModelContext, center: any ReminderCenter, defaults: UserDefaults, now: Date) async {
        let prefix: String = "\(UseByPlan.group).due."
        let planned: [String] = await center.pendingIDs()
        center.remove([legacyID, eveningID] + planned.filter { $0.hasPrefix(prefix) })
        // Lauf 5, L8: Was vorher geplant war und vorbei ist, kam an. Kam heute schon eine Mitteilung, wird nicht nachgeholt.
        // Lauf 6 (Q1): Dasselbe gilt für die Abendfrage (17:00 zugestellt, um 17:10 neu geplant: heute keine um 17:30).
        let lastSent: Date? = UseByPlan.noteDelivered(now: now, defaults: defaults)
        guard defaults.bool(forKey: RestlosKeys.reminder), await center.isAuthorized() else {
            UseByPlan.remember(planned: [], defaults: defaults)
            return
        }
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.useBy)]))) ?? []).filter(\.isOpen)
        // Nachholen höchstens einmal: Der Zeitpunkt wird gemerkt, danach zählt nur noch, was später dazukommt.
        let batches: [UseByPlan.Batch] = UseByPlan.planAndRemember(open, now: now, defaults: defaults)
        var dates: [Date] = []
        for batch in batches {
            let body = UseByPlan.body(for: batch)
            guard !body.isEmpty else { continue }
            await center.add(request(id: batch.id, title: T("rem.useby.title"), body: body, at: batch.date))
            dates.append(batch.date)
        }
        for date in UseByPlan.eveningDates(after: batches, now: now, lastSent: lastSent) {
            await center.add(request(id: UseByPlan.eveningID(date), title: "Restlos", body: T("rem.evening"), at: date))
            dates.append(date)
        }
        UseByPlan.remember(planned: dates, defaults: defaults)
    }

    private static func request(id: String, title: String, body: String, at date: Date) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.threadIdentifier = UseByPlan.group
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }

    /// Einschalten: fragt nach der Erlaubnis. Ohne Erlaubnis bleibt alles aus (nichts versprechen, was nicht kommt).
    @discardableResult
    static func enable(context: ModelContext) async -> Bool {
        guard await Reminders.requestPermission() else {
            UserDefaults.standard.set(false, forKey: RestlosKeys.reminder)
            return false
        }
        UserDefaults.standard.set(true, forKey: RestlosKeys.reminder)
        await refresh(context: context)
        return true
    }

    static func disable(context: ModelContext) async {
        UserDefaults.standard.set(false, forKey: RestlosKeys.reminder)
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
        await removeAll(center: SystemReminderCenter())
    }

    static func removeAll(center: any ReminderCenter) async {
        let planned: [String] = await center.pendingIDs()
        let own: [String] = planned.filter { $0.hasPrefix("\(UseByPlan.group).due.") }
        center.remove([eveningID, legacyID, "restlos.timer"] + own)
        center.removeDelivered()
    }
}
