import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

/// Gerettet, Lauf 5 „Küchentisch“ (D29, Übernahme 1/2, Verbesserung 7): Monat als Oberzeile, Titel New York, grüner
/// Block mit großer Zahl (New York fett, Grün), „≈ 41 € nicht weggeworfen · Schätzung“ in einer Zeile, Balken „23 von 30“
/// und „Noch 7 bis zu deinem Monatsziel“; rechts das Glas mit Füllstand. Darunter die Woche als Balken mit Serie,
/// dann die Abzeichen als Medaillen. Weggeworfenes steht klein ganz unten.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \SavedRecipe.savedAt) private var recipes: [SavedRecipe]
    @Query private var pantry: [PantryItem]
    let onScan: () -> Void

    private var balance: Pantry.Balance { Pantry.balance(pantry) }
    private var cooked: [SavedRecipe] { recipes.filter { $0.cookedAt != nil } }
    private var monthItems: [PantryItem] { RescueGoal.monthItems(pantry) }
    private var goal: Int { RescueGoal.monthlyGoal(weekly: Achievements.weeklyGoal) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    KitchenHeader(overline: Date.now.formatted(.dateTime.month(.wide)), title: T("tab.progress"))
                        .padding(.bottom, 4)
                    savedBlock
                    if pantry.allSatisfy({ $0.usedAt == nil }) {
                        Text(T("progress.rescued.empty")).font(.subheadline).foregroundStyle(Kitchen.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    weekCard
                    badgeSection
                        .padding(.top, 8)
                    smallPrint
                        .padding(.top, 8)
                    SampleDataNote()
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Kitchen.background.ignoresSafeArea())
            .navigationTitle(T("tab.progress"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Gerettet-Block

    private var savedBlock: some View {
        let count = monthItems.count
        let value = Pantry.balance(monthItems).usedValue
        let fraction = RescueGoal.fraction(count: count, goal: goal)
        let names: [String] = monthItems.sorted { ($0.usedAt ?? .distantPast) > ($1.usedAt ?? .distantPast) }.map(\.name)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(count)")
                        .font(.system(size: 72, weight: .bold, design: .serif))
                        .tracking(-2)
                        .monospacedDigit()
                        .foregroundStyle(Kitchen.saved)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(count == 1 ? T("progress.rescued.one") : T("progress.rescued.count"))
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Kitchen.savedInk)
                        .fixedSize(horizontal: false, vertical: true)
                    if value > 0 {
                        Text(T("progress.month.value", LocalMoney.local(value)))
                            .font(.footnote)
                            .foregroundStyle(Kitchen.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                RescueGlass(fraction: fraction, names: names)
                    .frame(width: 130, height: 162)
            }
            HStack(spacing: 10) {
                ProgressLine(fraction: fraction, height: 6, tint: Kitchen.saved, track: Kitchen.saved.opacity(0.15))
                Text(T("progress.of", count, goal))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Kitchen.savedInk)
                    .monospacedDigit()
            }
            Text(RescueGoal.remainingText(count: count, goal: goal))
                .font(.footnote)
                .foregroundStyle(Kitchen.savedInk)
        }
        .padding(20)
        .background(
            LinearGradient(colors: [Kitchen.savedBlockTop, Kitchen.savedBlockBottom], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .accessibilityElement(children: .combine)
    }

    // MARK: Woche

    private var weekCard: some View {
        let counts: [Int] = RescueGoal.weekCounts(pantry)
        let letters: [String] = RescueGoal.weekdayLetters()
        let today = RescueGoal.todayIndex()
        let top = max(counts.max() ?? 0, 1)
        let total = counts.reduce(0, +)
        return KitchenBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("progress.week.title")).font(.subheadline.weight(.semibold)).foregroundStyle(Kitchen.ink)
                    Spacer(minLength: 8)
                    Text(FridgeNote.count(total)).font(.footnote).foregroundStyle(Kitchen.secondary)
                }
                HStack(alignment: .bottom, spacing: 12) {
                    ForEach(0..<7, id: \.self) { index in
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(index == today ? Kitchen.saved : Kitchen.saved.opacity(0.3))
                                .frame(height: max(6, 62 * CGFloat(counts[index]) / CGFloat(top)))
                            Text(letters[index])
                                .font(.caption2.weight(index == today ? .semibold : .regular))
                                .foregroundStyle(index == today ? Kitchen.ink : Kitchen.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 84, alignment: .bottom)
                .accessibilityHidden(true)
                Rectangle().fill(Kitchen.line).frame(height: 1)
                // Verbesserung 1: Serien-Flamme dunkelbraun, kein zweites Grün.
                Label {
                    Text(weekLine).font(.subheadline).foregroundStyle(Kitchen.ink)
                } icon: {
                    Image(systemName: "flame").foregroundStyle(Kitchen.ink)
                }
            }
        }
    }

    /// „Diese Woche 2 von 3 Reste-Gerichten · 2 Tage in Folge“ (laufende Serie, nicht die beste).
    private var weekLine: String {
        let week = T("progress.week.line", Achievements.cookedThisWeek(recipes), Achievements.weeklyGoal)
        let streak = Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current
        return streak >= 2 ? week + " · " + T("progress.streak.line", streak) : week
    }

    // MARK: Abzeichen

    /// Medaillen: Kreis mit Zeichnung; erreichte farbig, gesperrte mit Bild 40 % und Schloss, Name im selben Ton
    /// (Verbesserung 4). Darunter Datum oder Stand („2 von 5“). Erreichte zuerst, dann die nächsten.
    private var badgeSection: some View {
        let order: [Badge] = BadgeArt.ordered(badges.all, unlocked: Set(badges.unlocked.keys), counts: badgeCounts)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("progress.badges")).font(.subheadline.weight(.semibold)).foregroundStyle(Kitchen.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Text(T("progress.of", badges.unlocked.count, badges.all.count)).font(.footnote).foregroundStyle(Kitchen.secondary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 6) {
                    ForEach(order) { badge in
                        medal(badge)
                    }
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.vertical, 4)
            }
            .padding(.horizontal, -Kitchen.edge)
        }
    }

    private func medal(_ badge: Badge) -> some View {
        let on = badges.isUnlocked(badge.id)
        let sub: String = medalNote(badge, on: on)
        return VStack(spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(on ? BadgeArt.tint(badge.id) : Kitchen.neutralFill)
                    .overlay { Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 4) }
                    .overlay {
                        Image(BadgeArt.food(badge.id).warmAssetName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 42, height: 42)
                            .opacity(on ? 1 : 0.4)
                    }
                    .frame(width: 70, height: 70)
                    .shadow(color: .black.opacity(on ? 0.08 : 0), radius: 5, x: 0, y: 3)
                if !on {
                    Image(systemName: "lock")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Kitchen.secondary)
                        .frame(width: 24, height: 24)
                        .background(Kitchen.surface, in: Circle())
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                        .offset(x: 2, y: 2)
                }
            }
            .accessibilityHidden(true)
            Text(badge.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Text(sub)
                .font(.caption2)
                .foregroundStyle(Kitchen.secondary)
                .lineLimit(1)
        }
        .frame(width: 86)
        .accessibilityElement(children: .combine)
        .accessibilityHint(badge.detail)
    }

    private func medalNote(_ badge: Badge, on: Bool) -> String {
        if on, let date = badges.unlocked[badge.id] {
            return date.formatted(.dateTime.day().month(.abbreviated))
        }
        guard let step = BadgeProgress.step(badge.id, counts: badgeCounts) else { return "" }
        return T("progress.of", step.have, step.need)
    }

    /// Dieselben Zahlen wie `Achievements.evaluate`.
    private var badgeCounts: BadgeProgress.Counts {
        BadgeProgress.Counts(
            saved: recipes.count,
            cooked: cooked.count,
            rescued: cooked.reduce(0) { $0 + ($1.idea?.uses.count ?? 0) },
            week: Achievements.cookedThisWeek(recipes),
            goal: Achievements.weeklyGoal,
            streak: Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current
        )
    }

    // MARK: Kleingedrucktes

    /// D29: Gesamtzahl, Wert und Weggeworfenes klein unten, nicht gleichrangig mit dem Geretteten.
    private var smallPrint: some View {
        VStack(alignment: .leading, spacing: 6) {
            if balance.usedCount > 0 {
                line(T("progress.total", balance.usedCount), "leaf")
            }
            if balance.usedValue > 0 {
                line(T("progress.value", LocalMoney.local(balance.usedValue)), "eurosign")
            }
            if balance.wastedCount > 0 {
                line(balance.wastedCount == 1 ? T("progress.wasted.one") : T("progress.wasted", balance.wastedCount), "trash")
            }
        }
    }

    private func line(_ text: String, _ symbol: String) -> some View {
        Label {
            Text(text).font(.footnote).foregroundStyle(Kitchen.secondary)
        } icon: {
            Image(systemName: symbol).font(.footnote).foregroundStyle(Kitchen.secondary)
        }
    }
}

/// Zeichnung und Farbe je Abzeichen (Medaille aus Kreis und warmem Lebensmittel-Bild, kein eigenes PDF).
enum BadgeArt {
    static func food(_ id: String) -> FoodArt {
        switch id {
        case "first_scan": return .egg
        case "first_cook": return .rice
        case "cook_5": return .tomato
        case "cook_20": return .cheese
        case "rescue_25": return .greens
        case "week_goal": return .zucchini
        case "streak_3": return .carrot
        default: return .jar
        }
    }

    static func tint(_ id: String) -> Color {
        switch id {
        case "first_scan", "cook_20": return Kitchen.dynamic(0xFBEBD3, 0x3A2E1E)
        case "first_cook", "cook_5", "streak_3": return Kitchen.dynamic(0xF9E1D6, 0x3A2620)
        default: return Kitchen.dynamic(0xDDEFE2, 0x1F3326)
        }
    }

    /// Erreichte in der Reihenfolge der Liste, dann gesperrte nach Stand (am weitesten zuerst).
    static func ordered(_ all: [Badge], unlocked: Set<String>, counts: BadgeProgress.Counts) -> [Badge] {
        let done: [Badge] = all.filter { unlocked.contains($0.id) }
        let open: [Badge] = all.filter { !unlocked.contains($0.id) }
        let sorted: [Badge] = open.enumerated().sorted { a, b in
            let fa = BadgeProgress.step(a.element.id, counts: counts)?.fraction ?? 0
            let fb = BadgeProgress.step(b.element.id, counts: counts)?.fraction ?? 0
            return fa != fb ? fa > fb : a.offset < b.offset
        }.map { $0.element }
        return done + sorted
    }
}

/// Fortschrittslinie: Spur und Stand, Höhe und Farben wählbar (Gerettet: 6 pt Grün auf Grün 15 %).
struct ProgressLine: View {
    let fraction: Double
    var height: CGFloat = 2
    var tint: Color = Kitchen.ink
    var track: Color = Kitchen.line

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(tint).frame(width: geo.size.width * CGFloat(min(max(fraction, 0), 1)))
            }
        }
        .frame(height: height)
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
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
                    TextField(T("staples.title"), text: $staples, prompt: Text(T("staples.placeholder")).foregroundColor(Kitchen.placeholder),
                              axis: .vertical)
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
            // Lauf 5: derselbe Creme-Grund wie die App (die Liste des Kerns bringt sonst Grau), Fertig oben rechts (D31).
            .scrollContentBackground(.hidden)
            .background(Kitchen.background.ignoresSafeArea())
            .tint(Kitchen.ink)
            .navigationTitle(T("tab.profile"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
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

/// Nach dem Fragebogen (Design D5, Lauf 5 D19): Titel New York, leerer Kühlschrank als Zeichnung 220 pt
/// „Mach ein Foto, wir sortieren ein“, eine Zeile mit den Antworten, ein Knopf zur Kamera.
struct KitchenProfileView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("plan.title"))
                    .font(Kitchen.serifLarge)
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 24)
                    .accessibilityAddTraits(.isHeader)
                EmptyFridgeView(message: T("plan.fridge"))
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(Kitchen.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Kitchen.edge)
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
            .padding(.horizontal, Kitchen.edge)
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
