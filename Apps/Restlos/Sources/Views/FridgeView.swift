import SwiftUI
import SwiftData
import PhotoCore

/// Kühlschrank: Was heute weg muss, kippt über die Kante ins Rot. Alles andere steht darunter, das Fälligste zuerst.
struct FridgeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(FridgeView.open) private var items: [PantryItem]
    @Query(filter: #Predicate<SavedRecipe> { $0.cookedAt == nil }, sort: \SavedRecipe.savedAt, order: .reverse)
    private var recipes: [SavedRecipe]
    let onScan: () -> Void
    let onProfile: () -> Void

    @State private var editing: PantryItem?
    @State private var cooking: SavedRecipe?
    @State private var showAdd = false
    @State private var showsAll = false
    @ScaledMetric(relativeTo: .largeTitle) private var titelBreite: CGFloat = 212

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var due: [PantryItem] { items.filter { $0.daysLeft() <= 0 } }
    private var later: [PantryItem] { items.filter { $0.daysLeft() > 0 } }
    private var rot: CGFloat { Kante.rotBreite(gross: isLarge) }

    /// Fälliges steht immer da, vom Rest nur das Nächste. Fleisch und Fisch bleiben mit ihrem Hinweis immer sichtbar.
    private var shownLater: [PantryItem] {
        let later = self.later
        let limit = max(2, 4 - due.count)
        guard !showsAll, later.count > limit + 1 else { return later }
        let kept = later.enumerated().filter { $0.offset < limit || $0.element.category == "meat_fish" }
        return kept.map(\.element)
    }

    /// Nächstes Rezept: nutzt das Fälligste, passt zu Ernährung und Allergie, nichts Verdorbenes.
    private var next: SavedRecipe? { RecipeChoice.best(recipes, items: items) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    ForEach(due) { item in dueRow(item, isFirst: item.persistentModelID == due.first?.persistentModelID) }
                }
                .background(alignment: .trailing) {
                    // Größte Schrift: Der Name braucht die ganze Breite, das Rot steht als „heute“ darunter.
                    if !due.isEmpty, !isLarge { Kante.rot.frame(width: rot).accessibilityHidden(true) }
                }
                ForEach(shownLater) { item in row(item) }
                if shownLater.count < later.count { allButton }
                if items.isEmpty { empty } else { ending }
            }
            .padding(.bottom, 20)
        }
        .seite()
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .fullScreenCover(item: $editing) { item in ItemPage(item: item).schriftgrenze() }
        .fullScreenCover(item: $cooking) { recipe in RecipeDetailView(saved: recipe).schriftgrenze() }
        .sheet(isPresented: $showAdd) { AddItemSheet().presentationDetents([.medium, .large]).schriftgrenze() }
        .onAppear(perform: openForScreenshots)
    }

    /// Was noch im Kühlschrank ist, das Fälligste zuerst. Ausgeschrieben, damit der Übersetzer die Typen nicht raten muss.
    private static var open: FetchDescriptor<PantryItem> {
        let isOpen = #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }
        let order: [SortDescriptor<PantryItem>] = [SortDescriptor(\PantryItem.useBy), SortDescriptor(\PantryItem.name)]
        return FetchDescriptor<PantryItem>(predicate: isOpen, sortBy: order)
    }

    // MARK: Kopf

    @ViewBuilder
    private var header: some View {
        if isLarge {
            // Größte Schrift: Das fällige Wort steht im ersten Bild, darum entfällt die Überschrift, sobald etwas fällig ist.
            VStack(alignment: .leading, spacing: 8) {
                profileButton(onRed: false)
                if due.isEmpty { Titel(text: title) }
            }
            .padding(.horizontal, Kante.rand)
            .padding(.top, 8)
        } else {
            HStack(alignment: .top, spacing: 0) {
                Titel(text: title).frame(maxWidth: titelBreite, alignment: .leading)
                Spacer(minLength: 0)
                profileButton(onRed: !due.isEmpty)
            }
            .padding(.horizontal, Kante.rand)
            .padding(.top, 8)
        }
    }

    /// Ist nichts fällig, sagt die Überschrift genau das.
    private var title: String { T(due.isEmpty && !items.isEmpty ? "fridge.title.none" : "fridge.title") }

    private func profileButton(onRed: Bool) -> some View {
        RunderKnopf(symbol: "person", label: T("tab.profile"), aufRot: onRed, action: onProfile)
    }

    // MARK: Zeilen

    private func dueRow(_ item: PantryItem, isFirst: Bool) -> some View {
        Button { editing = item } label: { FaelligZeile(item: item, isFirst: isFirst) }
            .buttonStyle(.plain)
            .modifier(ItemActions(item: item, onEdit: { editing = item }))
    }

    private func row(_ item: PantryItem) -> some View {
        Button { editing = item } label: {
            VStack(alignment: .leading, spacing: 0) {
                FachZeile(name: item.name, rechts: Tage.kurz(item.daysLeft()),
                          haupt: item.persistentModelID == items.first?.persistentModelID ? 34 : nil)
                if item.category == "meat_fish" {
                    Warnung(text: T("pantry.meatWarn")).padding(.horizontal, Kante.rand).padding(.top, 6)
                }
            }
        }
        .buttonStyle(.plain)
        .modifier(ItemActions(item: item, onEdit: { editing = item }))
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            LeeresBrett(wort: T("pantry.empty.title"), text: T("pantry.empty.body"))
            addButton.padding(.top, 25)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var ending: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("fridge.hint")).font(.footnote).foregroundStyle(Kante.grau)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Kante.rand)
                .padding(.top, 10)
            addButton.padding(.top, 14)
            if isLarge, let next, let idea = next.idea {
                recipeLine(idea).padding(.horizontal, Kante.rand).padding(.top, 16)
                photoButton.padding(.horizontal, Kante.rand).padding(.top, 16)
            }
        }
    }

    private var allButton: some View {
        Button { withAnimation(.easeInOut(duration: 0.25)) { showsAll = true } } label: {
            HStack(spacing: 12) {
                Text(T("fridge.all", items.count)).font(.body.weight(.semibold))
                Spacer(minLength: 0)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Kante.grau).accessibilityHidden(true)
            }
            .padding(.horizontal, Kante.rand)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var addButton: some View {
        // Danach ist die ganze Liste offen, damit das Ergänzte zu sehen ist.
        Button {
            showsAll = true
            showAdd = true
        } label: {
            Label(T("fridge.add"), systemImage: "plus")
                .font(.body.weight(.semibold))
                // Schrift oben in der Tippfläche: So bleibt darunter Luft bis zur Linie der festen Leiste.
                .frame(minHeight: 48, alignment: .top)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Kante.rand)
    }

    // MARK: Fuß

    /// Bleibt stehen, während die Liste rollt.
    private var footer: some View {
        let datei = isLarge ? nil : next?.idea.flatMap { Beispielbild.datei($0) }
        return VStack(alignment: .leading, spacing: 0) {
            if datei != nil || items.count > 6 || isLarge { Linie() }
            if let datei, let next, let idea = next.idea { dish(datei, next, idea) }
            Group {
                if let next, let idea = next.idea {
                    if isLarge {
                        cookButton(next)
                    } else {
                        // Neben dem Foto steht der Satz schon.
                        if datei == nil { rescueLine(idea) }
                        HStack(spacing: 10) {
                            smallPhotoButton
                            KochKnopf(rezept: idea.title, zusatz: cookDetail(idea)) { cooking = next }
                        }
                    }
                } else {
                    Button(action: onScan) { Label(T("scan.title"), systemImage: "camera") }
                        .buttonStyle(KantenKnopf())
                }
            }
            .padding(.horizontal, Kante.rand)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .background(Kante.grund)
        .weicherRand(isLarge)
    }

    /// Was gerettet wird und daneben der ganze Teller, auf dem schwarzen Rezeptbrett direkt über dem Kochknopf.
    private func dish(_ datei: String, _ recipe: SavedRecipe, _ idea: RecipeIdea) -> some View {
        // Auf kleinen iPhones flacher, damit von der Liste genug zu sehen bleibt. Die Fotos sind 3 zu 2.
        let hoehe: CGFloat = UIScreen.main.bounds.height < 700 ? 84 : 108
        let word = RecipeOrder.rescued(idea, items.map(\.faellig)).first
        return Button { cooking = recipe } label: {
            VStack(spacing: 0) {
                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(word.map { Rettung.satz($0.name) } ?? T("result.recipes.title"))
                            .font(.subheadline).foregroundStyle(Kante.grau)
                        if let word { Text(word.name).font(.title3.weight(.semibold)).lineLimit(2) }
                    }
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.leading)
                    .padding(.leading, Kante.rand)
                    .padding(.vertical, 10)
                    Spacer(minLength: 0)
                    GerichtFoto(datei: datei, hoehe: hoehe, klein: true).frame(width: hoehe * 1.5)
                }
                .frame(height: hoehe, alignment: .bottom)
                Brett(farbe: Kante.tinte)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(idea.title)
    }

    private func recipeLine(_ idea: RecipeIdea) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(idea.title).font(isLarge ? .title2.weight(.semibold) : .title3.weight(.semibold)).lineLimit(isLarge ? nil : 2)
            Text(RecipeOrder.line(idea, items.map(\.faellig))).font(.subheadline).foregroundStyle(Kante.grau)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// „Das rettet deinen Reis vom Vortag“, aus den echten Vorräten. Ohne bald Fälliges steht hier nichts.
    @ViewBuilder
    private func rescueLine(_ idea: RecipeIdea) -> some View {
        if let first = RecipeOrder.rescued(idea, items.map(\.faellig)).first {
            (Text(Rettung.satz(first.name) + " ") + Text(first.name).fontWeight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 12)
        }
    }

    /// „Jetzt kochen, 20 Min, alles da“.
    private func cookDetail(_ idea: RecipeIdea) -> String {
        T("recipe.start") + ", " + RecipeOrder.line(idea, items.map(\.faellig), namesRescued: false)
    }

    private var smallPhotoButton: some View {
        Button(action: onScan) { Image(systemName: "camera").font(.system(size: 21, weight: .semibold)).frame(minHeight: 48) }
            .buttonStyle(KantenKnopf(hell: true))
            .frame(width: 64)
            .accessibilityLabel(T("scan.title"))
    }

    private var photoButton: some View {
        Button(action: onScan) { Label(T("fridge.photo"), systemImage: "camera") }
            .buttonStyle(KantenKnopf(hell: true))
            .accessibilityLabel(T("scan.title"))
    }

    private func cookButton(_ recipe: SavedRecipe) -> some View {
        Button(T("recipe.start")) { cooking = recipe }.buttonStyle(KantenKnopf())
    }

    /// Nur für Bildschirmfotos: `-openItem YES` öffnet die Zutat mit einem Tag, `-openRecipe overview|cook|eaten` das nächste Rezept.
    private func openForScreenshots() {
        #if DEBUG
        let defaults = UserDefaults.standard
        guard !Self.didOpen else { return }
        Task { @MainActor in
            // Beispieldaten entstehen beim ersten Erscheinen der Hauptseite.
            try? await Task.sleep(nanoseconds: 700_000_000)
            guard !Self.didOpen else { return }
            let stored = ((try? context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.useBy)]))) ?? []).filter(\.isOpen)
            if defaults.bool(forKey: "openItem") {
                Self.didOpen = true
                editing = stored.first { $0.daysLeft() == 1 } ?? stored.first
            } else if defaults.string(forKey: "openRecipe") != nil {
                Self.didOpen = true
                let saved = (try? context.fetch(FetchDescriptor<SavedRecipe>())) ?? []
                cooking = RecipeChoice.best(saved.filter { $0.cookedAt == nil }, items: stored)
            }
        }
        #endif
    }

    @MainActor private static var didOpen = false
}

/// Fällige Zeile. Das Erste kippt groß und fett über die Kante, weitere kippen in der Größe der Liste.
private struct FaelligZeile: View {
    let item: PantryItem
    let isFirst: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var gross: CGFloat = 41
    @ScaledMetric(relativeTo: .title2) private var klein: CGFloat = 21

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var rot: CGFloat { Kante.rotBreite(gross: false) }
    private var tage: String { Tage.kurz(item.daysLeft()) }

    var body: some View {
        if isLarge { gerade } else { gekippt }
    }

    /// Größte Schrift: Das Wort steht gerade und ganz im Seitenrand.
    private var gerade: some View {
        VStack(alignment: .leading, spacing: 0) {
            FachZeile(name: item.name, rechts: tage, brett: isFirst ? 8 : 1, haupt: isFirst ? 41 : nil, rot: true)
            if item.category == "meat_fish" {
                Warnung(text: T("pantry.meatWarn")).padding(.horizontal, Kante.rand).padding(.top, 8)
            }
        }
        .padding(.bottom, 14)
        .contentShape(Rectangle())
    }

    private var gekippt: some View {
        VStack(alignment: .leading, spacing: 0) {
            KippWort(name: item.name, groesse: isFirst ? gross : klein, kante: rot, hoechsterUeberstand: isFirst ? 95 : 64, grad: isFirst ? 8 : 6,
                     weight: isFirst ? .semibold : .regular)
                .padding(.top, isFirst ? 32 : 18)
            Brett(dicke: isFirst ? 8 : 1).padding(.trailing, rot)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                if item.category == "meat_fish" { Warnung(text: T("pantry.meatWarn")).padding(.leading, Kante.rand) }
                Spacer(minLength: 8)
                Text(tage).font(.body.weight(.semibold)).foregroundStyle(Color.white)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
                    .frame(width: rot)
            }
            .padding(.top, 20)
            .padding(.bottom, 14)
        }
        .contentShape(Rectangle())
    }
}

/// Gegessen, weggeworfen, zwei Tage länger: für VoiceOver als Aktionen, sonst durch langes Drücken.
private struct ItemActions: ViewModifier {
    @Environment(\.modelContext) private var context
    let item: PantryItem
    let onEdit: () -> Void

    func body(content: Content) -> some View {
        content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityHint(T("pantry.edit.hint"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onEdit() }
            .accessibilityAction(named: Text(T("pantry.used"))) { PantryActions.mark(item, used: true, context: context) }
            .accessibilityAction(named: Text(T("pantry.wasted"))) { PantryActions.mark(item, used: false, context: context) }
            .accessibilityAction(named: Text(T("pantry.extend"))) { PantryActions.extend(item, context: context) }
            .contextMenu {
                Button { PantryActions.mark(item, used: true, context: context) } label: { Label(T("pantry.used"), systemImage: "checkmark") }
                Button { PantryActions.extend(item, context: context) } label: { Label(T("pantry.extend"), systemImage: "calendar.badge.plus") }
                Button { PantryActions.mark(item, used: false, context: context) } label: { Label(T("pantry.wasted"), systemImage: "trash") }
            }
    }

    private var label: String {
        var parts = [item.name, Tage.lang(item.daysLeft())]
        if !item.amount.isEmpty { parts.insert(item.amount, at: 1) }
        if item.isEstimate { parts.append(T("days.estimated")) }
        if item.category == "meat_fish" { parts.append(T("pantry.meatWarn")) }
        return parts.joined(separator: ", ")
    }
}

/// Was mit einer Zutat geschieht. Immer mit Speichern und neu geplanter Erinnerung.
@MainActor
enum PantryActions {
    static func mark(_ item: PantryItem, used: Bool, context: ModelContext) {
        withAnimation {
            if used { item.usedAt = .now; Haptics.success() } else { item.discardedAt = .now; Haptics.tap() }
        }
        save(context)
    }

    static func extend(_ item: PantryItem, context: ModelContext) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            item.useBy = Calendar.current.date(byAdding: .day, value: 2, to: max(item.useBy, .now)) ?? item.useBy
            item.isEstimate = false
        }
        Haptics.tick()
        save(context)
    }

    static func save(_ context: ModelContext) {
        try? context.save()
        Task { await PantryReminder.refresh(context: context) }
    }
}

/// Tage als Text.
enum Tage {
    /// „heute“, „1 Tag“, „5 Tage“, „drüber“.
    static func kurz(_ days: Int) -> String {
        if days < 0 { return T("days.over") }
        if days == 0 { return T("days.today") }
        return days == 1 ? T("days.short.one") : T("days.short", days)
    }

    /// „noch 5 Tage“.
    static func lang(_ days: Int) -> String {
        if days < 0 { return T("days.over") }
        if days == 0 { return T("days.today") }
        return days == 1 ? T("days.one") : T("days.n", days)
    }
}

extension PantryItem {
    var faellig: Faellig { Faellig(name: name, days: daysLeft()) }
}

/// Welches gespeicherte Rezept als Nächstes dran ist.
@MainActor
enum RecipeChoice {
    static func isSafe(_ idea: RecipeIdea) -> Bool {
        let answers = OnboardingStore.load()
        let allergies = answers.list("allergies").filter { $0 != "none" }
        return DietCheck.conflicts(in: idea, diet: answers["diet"]).isEmpty && AllergyCheck.hits(in: idea, allergies: allergies).isEmpty
    }

    /// Verdorbenes Fleisch oder verdorbener Fisch, das dieses Rezept nutzen würde.
    static func expired(_ idea: RecipeIdea, items: [PantryItem]) -> [PantryItem] {
        items.filter { item in item.isOpen && item.isUnsafe() && idea.uses.contains { Pantry.matches($0, item.name) } }
    }

    static func best(_ recipes: [SavedRecipe], items: [PantryItem]) -> SavedRecipe? {
        let things = items.map(\.faellig)
        var byTitle: [String: SavedRecipe] = [:]
        var ideas: [RecipeIdea] = []
        for recipe in recipes {
            guard let idea = recipe.idea, byTitle[idea.title] == nil, !RecipeOrder.used(idea, things).isEmpty,
                  isSafe(idea), expired(idea, items: items).isEmpty else { continue }
            byTitle[idea.title] = recipe
            ideas.append(idea)
        }
        return RecipeOrder.sorted(ideas, things).first.flatMap { byTitle[$0.title] }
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
