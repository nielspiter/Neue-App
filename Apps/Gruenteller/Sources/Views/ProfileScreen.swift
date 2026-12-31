import SwiftUI
import SwiftData
import PhotoCore

/// Ich: der Teller mit deinen Richtwerten, B12, Erinnerungen, Einkaufstag, Angaben und die Einstellungen des Kerns.
struct ProfileScreen: View {
    private enum Page: String, Hashable { case reminders, person, settings }

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @AppStorage("gruen.rem.supplement") private var supplementReminder = false
    @AppStorage("gruen.rem.shopping") private var shoppingReminder = false
    @AppStorage("gruen.rem.blood") private var bloodReminder = false
    @AppStorage("gruen.bloodCheckDone") private var bloodCheckDone = false
    @AppStorage(MealReminder.settingKey) private var mealReminder = false
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query private var logs: [SupplementLog]

    /// Einkaufstag (1 = Sonntag … 7 = Samstag, 0 = keiner). Früher im Fragebogen gefragt, jetzt nur hier.
    @AppStorage("gruen.shopDay") private var shopDay = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var path: [Page] = []
    @State private var pageEnd: CGFloat = 0
    @State private var notificationsOff = false
    @Environment(\.openURL) private var openURL

    private var shopWeekday: Int { shopDay > 0 ? shopDay : (OnboardingStore.load().int("shopDay") ?? 0) }
    private var targets: NutrientTargets { targetsStore.current }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("me.title"))
                    Text(T("me.sub")).font(.subheadline).foregroundStyle(Gruen.mute).padding(.top, 4)
                        .fixedSize(horizontal: false, vertical: true)
                    if typeSize.isAccessibilitySize {
                        targetList.padding(.top, 16)
                    } else {
                        TargetPlate(targets: targets, radius: 112).padding(.top, 10)
                    }
                    // Gleich unter den Zahlen: So steht der Hinweis beim Öffnen ganz da und nicht halb hinter der Leiste.
                    SmallPrint(T("disclaimer")).padding(.top, 12)
                    if targets.stage != nil { NoteCard(T("care.pregnant") + " " + T("care.dha")).padding(.top, 14) }
                    rows.padding(.top, 14)
                }
                .padding(.horizontal, Gruen.margin)
                .padding(.top, 4)
                .padding(.bottom, 28)
            }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { pageEnd = $0 }
            .background(Gruen.page.ignoresSafeArea())
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .reminders: remindersPage
                case .person: personPage
                case .settings: settingsPage
                }
            }
            .onAppear {
                // Nur für Bildschirmfotos: gleich eine Unterseite öffnen.
                if path.isEmpty, let shot = UserDefaults.standard.string(forKey: "shotPage").flatMap(Page.init(rawValue:)) { path = [shot] }
            }
        }
    }

    private var targetList: some View {
        VStack(spacing: 0) {
            ForEach(Nutrient.plateOrder) { nutrient in
                HStack(spacing: 16) {
                    MiniPlate(nutrient: nutrient, level: 0, size: 54)
                    RowText(title: nutrient.title, detail: nutrient.format(targets.daily[nutrient]))
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
                Rule()
            }
        }
    }

    // MARK: Zeilen

    /// Unter dem Text einer Zeile sind rund 14 Punkt Luft; erst wenn der Text selbst abgeschnitten wäre, bleibt sie weg.
    private var line: WholeLine {
        let end: CGFloat? = typeSize.isAccessibilitySize || pageEnd == 0 ? nil : pageEnd
        return WholeLine(limit: end, slack: 12)
    }

    private var rows: some View {
        VStack(spacing: 0) {
            Toggle(isOn: supplementBinding(.b12)) {
                Text(T(targets.b12Weekly ? "me.b12.weekly" : "me.b12")).foregroundStyle(Gruen.ink)
            }
            .tint(Gruen.switchOn)
            // Der Schalter ragte sonst 2 Punkte über den Rand der übrigen Zeilen.
            .padding(.trailing, 2)
            .padding(.vertical, 6)
            .frame(minHeight: 52)
            .modifier(line)
            Rule()
            link(.reminders, T("profile.reminders"), reminderText)
            Rule()
            shopDayRow.modifier(line)
            Rule()
            link(.person, T("me.person"), personText)
            Rule()
            link(.settings, T("me.settings"), "")
            if LookVariant.isTestBuild {
                Rule()
                lookRow.modifier(line)
            }
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung der Woche.
    private var lookRow: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            FlexRow {
                Text(T("look.title")).foregroundStyle(Gruen.ink).multilineTextAlignment(.leading)
            } trailing: {
                HStack(spacing: 8) {
                    Text(chosen.title).foregroundStyle(Gruen.mute)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Gruen.mute).accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("look.title"))
        .accessibilityValue(chosen.title)
        .accessibilityIdentifier("profile.lookVariant")
    }

    private func link(_ page: Page, _ title: String, _ value: String) -> some View {
        Button { path.append(page) } label: {
            FlexRow {
                Text(title).foregroundStyle(Gruen.ink).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            } trailing: {
                HStack(spacing: 8) {
                    Text(value).foregroundStyle(Gruen.mute).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Gruen.mute).accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .modifier(line)
    }

    private var shopDayRow: some View {
        Menu {
            Picker(T("profile.shopDay"), selection: Binding(get: { shopWeekday }, set: { setShopDay($0) })) {
                Text(T("profile.shopDay.none")).tag(0)
                ForEach([2, 3, 4, 5, 6, 7, 1], id: \.self) { day in
                    Text(TextLanguage.calendar.weekdaySymbols[day - 1]).tag(day)
                }
            }
        } label: {
            FlexRow {
                Text(T("profile.shopDay")).foregroundStyle(Gruen.ink)
            } trailing: {
                HStack(spacing: 8) {
                    Text(shopWeekday > 0 ? TextLanguage.calendar.weekdaySymbols[shopWeekday - 1] : T("profile.shopDay.none"))
                        .foregroundStyle(Gruen.mute)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Gruen.mute).accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var reminderText: String {
        if supplementReminder { return T(targets.b12Weekly ? "me.rem.weekly" : "me.rem.daily") }
        return T(shoppingReminder || mealReminder || bloodReminder ? "me.rem.on" : "me.rem.off")
    }

    private var personText: String {
        let weight = T("me.weight", Int(targets.weightKg.rounded()))
        guard let year = OnboardingStore.load().int("birthYear") else { return weight }
        return weight + ", " + T("me.age", AgeGate.age(birthYear: year, now: AppClock.now))
    }

    private func setShopDay(_ day: Int) {
        shopDay = day
        if day == 0 {
            // Auch eine alte Antwort aus dem Fragebogen gilt dann nicht mehr.
            var answers = OnboardingStore.load()
            answers.values["shopDay"] = nil
            OnboardingStore.save(answers)
            shoppingReminder = false
        }
        Task { await updateShoppingReminder(shoppingReminder) }
    }

    private func supplementBinding(_ supplement: Supplement) -> Binding<Bool> {
        Binding(
            get: { targets.supplements.contains(supplement) },
            set: { on in
                var next = targets
                var list = next.supplements.filter { $0 != supplement }
                if on { list.append(supplement) }
                next.supplements = Supplement.allCases.filter { list.contains($0) }
                targetsStore.targets = next
            }
        )
    }

    // MARK: Unterseiten

    private var remindersPage: some View {
        Form {
            Section {
                Toggle(T("profile.rem.supplement"), isOn: $supplementReminder)
                    .onChange(of: supplementReminder) { _, on in Task { await updateSupplementReminder(on) } }
                if shopWeekday > 0 {
                    Toggle(T("profile.rem.shopping"), isOn: $shoppingReminder)
                        .onChange(of: shoppingReminder) { _, on in Task { await updateShoppingReminder(on) } }
                }
                Toggle(T("profile.rem.meal"), isOn: $mealReminder)
                    .onChange(of: mealReminder) { _, on in Task { await updateMealReminder(on) } }
                Toggle(T("profile.rem.blood"), isOn: $bloodReminder)
                    .onChange(of: bloodReminder) { _, on in Task { await updateBloodReminder(on) } }
            } footer: {
                Text(T(shopWeekday > 0 ? "profile.reminders.footer" : "me.rem.shopHint")).foregroundStyle(Gruen.mute)
            }
            .listRowBackground(Gruen.row)
            if notificationsOff {
                Section {
                    Text(T("me.rem.denied")).foregroundStyle(Gruen.ink)
                    Button(T("me.rem.settings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .foregroundStyle(Gruen.ink)
                    .underline()
                }
                .listRowBackground(Gruen.row)
            }
        }
        .modifier(SubPage(title: T("profile.reminders")))
    }

    /// Der Teller oben antwortet auf jede Einstellung: Was eine Ergänzung deckt, wird voll; Protein und Eisen ändern ihre Zahl.
    private var personPage: some View {
        Form {
            if !typeSize.isAccessibilitySize {
                Section {
                    VStack(spacing: 12) {
                        TargetPlate(targets: targets, radius: 104, covered: Set(targets.supplements.map(\.covers)))
                        Text(T("me.person.legend"))
                            .font(.footnote)
                            .foregroundStyle(Gruen.mute)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
            }
            supplementSection
            targetSection
            Section {
                Button(T("profile.redo")) { OnboardingStore.reset() }.foregroundStyle(Gruen.ink)
            }
            .listRowBackground(Gruen.row)
        }
        .modifier(SubPage(title: T("me.person")))
    }

    private var supplementSection: some View {
        Section {
            ForEach(Supplement.allCases) { supplement in
                Toggle(supplement.title, isOn: supplementBinding(supplement))
                if supplement == .b12, targets.supplements.contains(.b12) { weeklyToggle }
            }
        } header: {
            Text(T("profile.supplements"))
        } footer: {
            Text(T("profile.supplements.footer")).foregroundStyle(Gruen.mute)
        }
        .listRowBackground(Gruen.row)
    }

    private var weeklyToggle: some View {
        Toggle(T("profile.b12weekly"), isOn: Binding(
            get: { targets.b12Weekly },
            set: { on in
                var next = targets
                next.b12Weekly = on
                targetsStore.targets = next
                if supplementReminder { Task { await updateSupplementReminder(true) } }
            }
        ))
    }

    private var targetSection: some View {
        Section {
            Stepper(value: dailyBinding(\.protein), in: 30...250, step: 5) {
                RowText(title: Nutrient.protein.title, detail: T("plan.perDay", Nutrient.protein.format(targets.daily.protein)))
            }
            Stepper(value: dailyBinding(\.iron), in: 5...40, step: 1) {
                RowText(title: Nutrient.iron.title, detail: T("plan.perDay", Nutrient.iron.format(targets.daily.iron)))
            }
            if typeSize.isAccessibilitySize {
                // Ohne Teller stehen die übrigen Richtwerte als Zeilen da.
                ForEach([Nutrient.calcium, .iodine, .b12, .omega3]) { nutrient in
                    RowText(title: nutrient.title, detail: T("plan.perDay", nutrient.format(targets.daily[nutrient])))
                }
            }
        } header: {
            Text(T("profile.targets"))
        } footer: {
            Text(T("plan.source")).foregroundStyle(Gruen.mute)
        }
        .listRowBackground(Gruen.row)
    }

    private var settingsPage: some View {
        CoreSettingsView(layout: Self.settingsLayout, onDeleteAllData: deleteAll) {
            Section { storedRow }.listRowBackground(Gruen.row)
        }
        // So ruhig wie die Woche: nur Worte, keine Zeichen vor jeder Zeile.
        .labelStyle(.titleOnly)
        .modifier(SubPage(title: T("me.settings.title")))
    }

    /// Überschriften nur, wo eine neue Sache beginnt; Gesundheit und Rechtliches schließen ohne eigene an.
    private static let settingsLayout = CoreSettingsLayout(order: [.app, .subscription, .privacy, .health, .help, .legal],
                                                           titles: [.health: "", .legal: ""])

    /// Was auf dem iPhone liegt: wie viele Mahlzeiten gespeichert sind.
    private var storedRow: some View {
        RowText(title: plates.count == 1 ? T("me.stored.one") : T("me.stored", plates.count), detail: T("me.stored.d"))
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
    }

    private func dailyBinding(_ key: WritableKeyPath<NutrientAmounts, Double>) -> Binding<Double> {
        Binding(
            get: { targets.daily[keyPath: key] },
            set: { value in
                var next = targets
                next.daily[keyPath: key] = value
                targetsStore.targets = next
            }
        )
    }

    // MARK: Erinnerungen

    /// Fragt erst beim Einschalten. Bei Nein sagt die Seite, was fehlt und wo man es ändert, statt den Schalter nur zurückzustellen.
    private func allowed() async -> Bool {
        let ok = await Reminders.requestPermission()
        notificationsOff = !ok
        return ok
    }

    private func updateSupplementReminder(_ on: Bool) async {
        Reminders.cancel(["gruen.supplement"])
        guard on else { return }
        guard await allowed() else { supplementReminder = false; return }
        if targetsStore.current.b12Weekly {
            await Reminders.scheduleWeekly(id: "gruen.supplement", weekday: 1, hour: 9, title: "Grünteller", body: T("rem.supplement.weekly"))
        } else {
            await Reminders.scheduleDaily(id: "gruen.supplement", hour: 8, minute: 30, title: "Grünteller", body: T("rem.supplement"))
        }
    }

    /// Am Abend vor dem Einkaufstag (Wochentag: 1 = Sonntag … 7 = Samstag).
    private func updateShoppingReminder(_ on: Bool) async {
        Reminders.cancel([ShoppingReminder.id])
        guard on, shopWeekday > 0 else { return }
        guard await allowed() else { shoppingReminder = false; return }
        let gap = ShoppingReminder.gap(entries: plates.entries, supplements: logs.taken, targets: targets)
        await ShoppingReminder.refresh(gap: gap, owned: targets.ownedFoods)
    }

    private func updateMealReminder(_ on: Bool) async {
        if on, !(await allowed()) { mealReminder = false }
        await MealReminder.refresh(todayDates: plates.on(AppClock.now).map(\.date))
    }

    private func updateBloodReminder(_ on: Bool) async {
        Reminders.cancel(["gruen.blood"])
        guard on else { return }
        guard await allowed() else { bloodReminder = false; return }
        await Reminders.scheduleOnce(id: "gruen.blood", afterDays: 180, hour: 10, title: "Grünteller", body: T("rem.blood"))
    }

    private func deleteAll() {
        // Sonst holte „Rückgängig“ gelöschte Daten zurück.
        UndoCenter.shared.clear()
        try? context.deleteEach(Plate.self)
        try? context.deleteEach(SupplementLog.self)
        try? context.deleteEach(ShoppingItem.self)
        try? context.save()
        PlatePhotos.clear()
        targetsStore.targets = nil
        badges.reset()
        supplementReminder = false
        shoppingReminder = false
        bloodReminder = false
        bloodCheckDone = false
        mealReminder = false
        shopDay = 0
        UserDefaults.standard.removeObject(forKey: FirstOffer.key)
        LookVariant.reset()
        Reminders.cancel(["gruen.supplement", "gruen.shopping", "gruen.blood", MealReminder.id])
    }
}

/// Unterseiten mit Formular: zarter Grund, Zeilen auf Porzellan, überall gleich.
private struct SubPage: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let title: String

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(Gruen.ground.ignoresSafeArea())
            .toggleStyle(SwitchToggleStyle(tint: Gruen.switchOn))
            .closingHeader(title) { dismiss() }
            .background { SwipeBack() }
    }
}
