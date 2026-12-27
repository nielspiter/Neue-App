import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

/// Gerettet (Design D4): eine große Zahl, darunter die geretteten Dinge als kleine Zeichnungen, eine Zeile Geld
/// (Schätzung), eine Zeile Woche und Serie, dann die Abzeichen. Jede Angabe steht nur einmal.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \SavedRecipe.savedAt) private var recipes: [SavedRecipe]
    @Query private var pantry: [PantryItem]
    let onScan: () -> Void

    private var balance: Pantry.Balance { Pantry.balance(pantry) }
    private var cooked: [SavedRecipe] { recipes.filter { $0.cookedAt != nil } }
    /// Zuletzt Gerettetes zuerst.
    private var rescuedItems: [PantryItem] {
        pantry.filter { $0.usedAt != nil }.sorted { ($0.usedAt ?? .distantPast) > ($1.usedAt ?? .distantPast) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(balance.usedCount)")
                            .font(.system(size: 56, weight: .light))
                            .monospacedDigit()
                            .foregroundStyle(Kitchen.ink)
                        Text(balance.usedCount == 1 ? T("progress.rescued.one") : T("progress.rescued.count"))
                            .font(.title3.weight(.semibold))
                    }
                    .accessibilityElement(children: .combine)
                    if rescuedItems.isEmpty {
                        Text(T("progress.rescued.empty")).font(.subheadline).foregroundStyle(Color.readableSecondary)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(alignment: .bottom, spacing: 10) {
                                ForEach(rescuedItems.prefix(12)) { item in
                                    FoodFigure(name: item.name, category: item.category)
                                }
                            }
                        }
                        Capsule().fill(Kitchen.glass).frame(height: 2)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        if balance.usedValue > 0 {
                            line(T("progress.value", LocalMoney.local(balance.usedValue)), "eurosign")
                        }
                        if balance.wastedCount > 0 {
                            line(balance.wastedCount == 1 ? T("progress.wasted.one") : T("progress.wasted", balance.wastedCount), "trash")
                        }
                        line(weekLine, "calendar")
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Kitchen.background.ignoresSafeArea())
            .navigationTitle(T("tab.progress"))
        }
    }

    /// „Diese Woche 2 von 3 Reste-Gerichten · 2 Tage in Folge“ (laufende Serie, nicht die beste).
    private var weekLine: String {
        let week = T("progress.week.line", Achievements.cookedThisWeek(recipes), Achievements.weeklyGoal)
        let streak = Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current
        return streak >= 2 ? week + " · " + T("progress.streak.line", streak) : week
    }

    private func line(_ text: String, _ symbol: String) -> some View {
        Label {
            Text(text).font(.subheadline)
        } icon: {
            Image(systemName: symbol).foregroundStyle(Kitchen.ink)
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(RestlosKeys.reminder) private var reminder = false
    @AppStorage(Staples.key) private var staples = ""
    @Query private var pantryItems: [PantryItem]
    @Query private var savedRecipes: [SavedRecipe]
    @Query private var shoppingItems: [ShoppingItem]
    @State private var reminderDenied = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    ShareLink(item: KitchenExport.make(pantry: pantryItems, recipes: savedRecipes, shopping: shoppingItems), preview: SharePreview("Restlos.csv")) {
                        Label(T("export.button"), systemImage: "square.and.arrow.up")
                    }
                    .disabled(pantryItems.isEmpty && savedRecipes.isEmpty && shoppingItems.isEmpty)
                } footer: {
                    Text(T("export.footer"))
                }
                Section {
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                    Toggle(T("profile.reminder"), isOn: Binding(get: { reminder }, set: { on in
                        Task {
                            if on {
                                reminder = await PantryReminder.enable(context: context)
                                if !reminder { reminderDenied = true }
                            } else {
                                await PantryReminder.disable(context: context)
                                reminder = false
                            }
                        }
                    }))
                    // Abgelehnt: iOS fragt nicht noch einmal. Weg in die iPhone-Einstellungen zeigen.
                    if reminderDenied {
                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        } label: {
                            Label(T("result.pantry.remind.settings"), systemImage: "gear")
                        }
                    }
                } header: {
                    Text(T("profile.kitchen"))
                } footer: {
                    Text(reminderDenied ? T("profile.reminder.denied") : T("profile.reminder.footer"))
                }
                Section {
                    TextField(T("staples.placeholder"), text: $staples, axis: .vertical)
                        .lineLimit(2...5)
                    if Staples.parse(staples).isEmpty {
                        Button(T("staples.suggest")) { staples = T("staples.defaults") }
                    }
                } header: {
                    Text(T("staples.title"))
                } footer: {
                    Text(T("staples.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .task {
                // Erlaubnis in iOS entzogen? Dann zeigt der Schalter „aus“.
                await PantryReminder.syncWithSystem(context: context)
                reminder = UserDefaults.standard.bool(forKey: RestlosKeys.reminder)
                let settings = await UNUserNotificationCenter.current().notificationSettings()
                reminderDenied = NotificationHint.needsSettings(settings.authorizationStatus)
            }
        }
    }

    /// Alles, was die App speichert: Rezepte (mit Fotos), Vorrat, Einkaufsliste, Abzeichen, Grundvorrat, Erinnerungen.
    /// Gespeichertes über `RestlosData.deleteModels` (getestet in `testDeleteAllWipesEveryOwnKey`).
    private func deleteAll() {
        RestlosData.deleteModels(in: context)
        badges.reset()
        reminder = false
        staples = ""
        // Zuletzt: entfernt die Schlüssel ganz (auch die eben geleerten), siehe Test `testDeleteAllWipesEveryOwnKey`.
        RestlosData.wipeDefaults()
        Task { await PantryReminder.removeAll() }
    }
}

/// Nach dem Fragebogen (Design D5): leerer Kühlschrank „Mach ein Foto, wir sortieren ein“, eine Zeile mit den
/// Antworten, ein Knopf zur Kamera.
struct KitchenProfileView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("plan.title"))
                    .font(.system(size: 34, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 24)
                EmptyFridgeView(height: 320, message: T("plan.fridge"))
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(Color.readableSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 22)
        }
        .background(Kitchen.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Button {
                    core.wantsImmediateScan = true
                    onContinue()
                } label: {
                    Label(T("scan.title"), systemImage: "camera")
                }
                .buttonStyle(KitchenPrimaryButtonStyle())
                Button(T("plan.later"), action: onContinue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .background(Kitchen.background)
        }
    }

    /// „2 Personen · 30 Min. · alles · ohne Laktose“
    private var summary: String {
        let people = answers.int("servings") ?? 2
        var parts = [people == 1 ? T("plan.people.one") : T("plan.people", people), T("recipe.minutes", answers.int("time") ?? 30), dietText]
        let list = answers.list("allergies").filter { $0 != "none" }
        if !list.isEmpty { parts.append(T("plan.without", list.map { T("q.allergies.\($0)") }.joined(separator: ", "))) }
        return parts.joined(separator: " · ")
    }

    private var dietText: String {
        switch answers["diet"] {
        case "vegetarian": return T("q.diet.vegetarian")
        case "vegan": return T("q.diet.vegan")
        default: return T("plan.diet.all")
        }
    }
}
