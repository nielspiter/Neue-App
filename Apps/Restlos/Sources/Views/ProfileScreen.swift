import SwiftUI
import SwiftData
import PhotoCore

/// Ich: was immer da ist, Küchenangaben, Erinnerung, Export; darunter Abo, Datenschutz, Hilfe und Rechtliches aus dem Kern.
struct ProfileScreen: View {
    let onClose: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("restlos.reminder") private var reminder = false
    @AppStorage(Staples.key) private var staples = ""
    @Query private var pantryItems: [PantryItem]
    @Query private var savedRecipes: [SavedRecipe]
    @State private var answers = OnboardingStore.load()
    @State private var showStaples = false
    @ScaledMetric(relativeTo: .title2) private var wordSize: CGFloat = 27

    var body: some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
            staplesSection
            kitchenSection
            exportSection
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .seite()
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack(spacing: 12) {
                RunderKnopf(symbol: "chevron.left", label: CoreText.current("common.back"), action: onClose)
                Text(T("tab.profile")).font(.headline).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Kante.rand)
            .padding(.vertical, 8)
            .background(Kante.grund)
        }
        .sheet(isPresented: $showStaples) { StaplesSheet().schriftgrenze() }
    }

    // MARK: Immer da

    private var staplesSection: some View {
        let words = Kante.zeilen(Staples.parse(staples), groesse: wordSize, platz: Kante.breite - 2 * Kante.rand - 24)
        return Section {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Titel(text: T("staples.title"))
                    Spacer(minLength: 12)
                    Button { showStaples = true } label: {
                        Text(T(words.isEmpty ? "staples.enter" : "staples.change"))
                            .font(.body.weight(.semibold))
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Kante.rand)
                ForEach(Array(words.enumerated()), id: \.offset) { _, line in
                    FachZeile(name: line, rechts: "", brett: 0)
                    // Dieselbe Linie wie in der Liste darunter.
                    Color(uiColor: .separator).frame(height: 1 / UIScreen.main.scale)
                        .padding(.horizontal, Kante.rand)
                        .accessibilityHidden(true)
                }
                if words.isEmpty { Brett().padding(.top, 40) }
                Text(T("staples.short")).font(.subheadline).foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 12)
            }
            .padding(.bottom, 12)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
            .listRowBackground(Kante.grund)
        }
    }

    // MARK: Küche

    private var kitchenSection: some View {
        Section {
            choice("diet", T("profile.row.diet"), [("all", T("q.diet.all")), ("vegetarian", T("q.diet.vegetarian")), ("vegan", T("q.diet.vegan"))], standard: "all")
            allergyMenu
            choice("servings", T("profile.row.servings"),
                   [("1", T("q.servings.1")), ("2", T("q.servings.2")), ("4", T("q.servings.4")), ("6", T("q.servings.6"))], standard: "2")
            choice("time", T("profile.row.time"), [("15", T("q.time.15")), ("30", T("q.time.30")), ("60", T("q.time.60"))], standard: "30")
            choice("skill", T("profile.row.skill"),
                   [("beginner", T("q.skill.beginner")), ("intermediate", T("q.skill.intermediate")), ("advanced", T("q.skill.advanced"))],
                   standard: "intermediate")
            choice("goal", T("profile.row.goal"), [("2", T("q.goal.2")), ("3", T("q.goal.3")), ("5", T("q.goal.5"))], standard: "3")
            Toggle(isOn: $reminder) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("profile.reminder"))
                    Text(T("profile.reminder.sub")).font(.subheadline).foregroundStyle(Kante.grau)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            // Knöpfe im Dunkeln weiß: Der Schalter braucht dann eine graue Fläche, sonst verschwindet sein Kreis.
            .tint(Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.5, alpha: 1) : UIColor(red: 0.063, green: 0.071, blue: 0.09, alpha: 1) }))
            .onChange(of: reminder) { _, on in setReminder(on) }
            // Der Schalter endet mit dem letzten Buchstaben von „Ändern“.
            .padding(.trailing, 2)
            .linieImRand()
        } header: {
            Text(T("profile.kitchen")).listRowInsets(EdgeInsets(top: 0, leading: Kante.rand, bottom: 0, trailing: Kante.rand))
        }
        // Gleicher Rand wie „Immer da“ darüber.
        .listRowInsets(EdgeInsets(top: 8, leading: Kante.rand, bottom: 8, trailing: Kante.rand))
        .listRowBackground(Kante.grund)
    }

    private func save(_ id: String, _ value: String) {
        // Frisch laden: So geht keine Antwort verloren, die diese Seite nicht zeigt.
        var fresh = OnboardingStore.load()
        fresh[id] = value
        OnboardingStore.save(fresh)
        answers = fresh
    }

    private func choice(_ id: String, _ title: String, _ options: [(id: String, title: String)], standard: String) -> some View {
        Picker(title, selection: Binding(get: { answers[id] ?? standard }, set: { save(id, $0) })) {
            ForEach(options, id: \.id) { option in Text(option.title).tag(option.id) }
        }
        .pickerStyle(.menu)
        .tint(Kante.grau)
        .frame(minHeight: 44)
        .linieImRand()
    }

    private static let allergyIDs = ["gluten", "lactose", "nuts", "eggs", "fish"]
    private var allergies: [String] { answers.list("allergies").filter { $0 != "none" } }

    private var allergyMenu: some View {
        Menu {
            ForEach(Self.allergyIDs, id: \.self) { id in
                Toggle(T("q.allergies.\(id)"), isOn: Binding(
                    get: { allergies.contains(id) },
                    set: { on in
                        let chosen = Self.allergyIDs.filter { $0 == id ? on : allergies.contains($0) }
                        save("allergies", chosen.isEmpty ? "none" : chosen.joined(separator: ","))
                    }
                ))
            }
        } label: {
            HStack(spacing: 5) {
                Text(T("profile.row.allergies")).foregroundStyle(Kante.tinte)
                Spacer(minLength: 0)
                Text(allergies.isEmpty ? T("q.allergies.none") : allergies.map { T("q.allergies.\($0)") }.joined(separator: ", "))
                    .multilineTextAlignment(.trailing)
                Image(systemName: "chevron.up.chevron.down").font(.footnote.weight(.medium)).accessibilityHidden(true)
            }
            .foregroundStyle(Kante.grau)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .menuActionDismissBehavior(.disabled)
        .linieImRand()
    }

    private func setReminder(_ on: Bool) {
        Task { @MainActor in
            Reminders.cancel(["restlos.evening"])
            if on {
                if await Reminders.requestPermission() {
                    await Reminders.scheduleDaily(id: "restlos.evening", hour: 17, minute: 30, title: "Restlos", body: T("rem.evening"))
                } else {
                    reminder = false
                }
            }
            await PantryReminder.refresh(context: context)
        }
    }

    // MARK: Export

    private var exportSection: some View {
        Section {
            ShareLink(item: KitchenExport.make(pantry: pantryItems, recipes: savedRecipes), preview: SharePreview("Restlos.csv")) {
                Label(T("export.button"), systemImage: "square.and.arrow.up").frame(minHeight: 44)
            }
            .disabled(pantryItems.isEmpty && savedRecipes.isEmpty)
            .frame(maxWidth: .infinity, alignment: .leading)
            .linieImRand()
        } footer: {
            Text(T("export.footer")).listRowInsets(EdgeInsets(top: 8, leading: Kante.rand, bottom: 8, trailing: Kante.rand))
        }
        .listRowInsets(EdgeInsets(top: 8, leading: Kante.rand, bottom: 8, trailing: Kante.rand))
        .listRowBackground(Kante.grund)
    }

    private func deleteAll() {
        try? context.deleteEach(SavedRecipe.self)
        try? context.deleteEach(PantryItem.self)
        try? context.deleteEach(ShoppingItem.self)
        try? context.save()
        badges.reset()
        reminder = false
        staples = ""
        Reminders.cancel(["restlos.evening", PantryReminder.id, "restlos.timer"])
    }
}

private extension View {
    /// Die Trennlinie der Liste geht von Seitenrand zu Seitenrand; sonst beginnt sie erst neben dem Zeichen und läuft rechts darüber hinaus.
    func linieImRand() -> some View {
        alignmentGuide(.listRowSeparatorLeading) { $0[HorizontalAlignment.leading] }
            .alignmentGuide(.listRowSeparatorTrailing) { $0[HorizontalAlignment.trailing] }
    }
}

/// Immer da: eine Zeile Text, mit Komma getrennt.
private struct StaplesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Staples.key) private var staples = ""
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(text: T("staples.title"), size: 28)
                TextField(T("staples.placeholder"), text: $staples, axis: .vertical)
                    .font(.title3)
                    .lineLimit(2...8)
                    .focused($focused)
                    .padding(.vertical, 16)
                Linie()
                Text(T("staples.footer")).font(.subheadline).foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                if Staples.parse(staples).isEmpty {
                    Button(T("staples.suggest")) { staples = T("staples.defaults") }
                        .buttonStyle(KantenKnopf(hell: true))
                        .padding(.top, 16)
                }
                Button(T("common.done")) { dismiss() }.buttonStyle(KantenKnopf()).padding(.top, 16)
            }
            .padding(Kante.rand)
            .padding(.top, 8)
        }
        .foregroundStyle(Kante.tinte)
        .background(Kante.grund.ignoresSafeArea())
        .onAppear { focused = !staples.isEmpty }
    }
}

/// Nach dem Fragebogen: das Küchenprofil auf Brettern.
struct KitchenProfileView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(text: T("profile.ready.title")).padding(.horizontal, Kante.rand).padding(.top, 48)
                Text(T("profile.ready.sub")).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand).padding(.top, 8).padding(.bottom, 16)
                row(dietText, T("profile.row.diet"))
                row(allergiesText, T("profile.row.allergies"))
                row(servingsText, T("profile.row.servings"))
                row(T("recipe.minutes", answers.int("time") ?? 30), T("profile.row.time"))
                row(T("profile.row.goalValue", answers.int("goal") ?? 3), T("profile.row.goal"))
                Text(T("profile.ready.fact")).font(.subheadline).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand).padding(.top, 24)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 20)
        }
        .seite()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("scan.title"), action: onContinue)
                .buttonStyle(KantenKnopf())
                .padding(.horizontal, Kante.rand)
                .padding(.vertical, 12)
                .background(Kante.grund)
        }
        .onAppear { Haptics.success() }
    }

    private func row(_ value: String, _ title: String) -> some View {
        FachZeile(name: value, rechts: title).accessibilityElement(children: .combine)
    }

    private var servingsText: String { T("q.servings.\(answers["servings"] ?? "2")") }

    private var dietText: String {
        switch answers["diet"] {
        case "vegetarian": return T("q.diet.vegetarian")
        case "vegan": return T("q.diet.vegan")
        default: return T("q.diet.all")
        }
    }

    private var allergiesText: String {
        let list = answers.list("allergies").filter { $0 != "none" }
        return list.isEmpty ? T("q.allergies.none") : list.map { T("q.allergies.\($0)") }.joined(separator: ", ")
    }
}
