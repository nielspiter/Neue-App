import SwiftUI
import SwiftData
import PhotoCore

/// Welches gemerkte Rezept die Startseite empfiehlt (getestet). Lauf 5, J11: mit den heutigen Angaben neu geprüft, in
/// der Sprache des Rezepts. Passt eines nicht mehr zu Ernährung oder Allergien, wird es übersprungen; übrig bleibt
/// höchstens ein Hinweis wie „Allergie-Prüfung eingeschränkt“, der dann auf der Zeile steht.
enum HomeRecommendation {
    static func pick(_ recipes: [SavedRecipe], urgent: [String], diet: String?, allergies: [String]) -> SavedRecipe? {
        var fitting: [SavedRecipe] = []
        for recipe in recipes where recipe.cookedAt == nil {
            guard let idea = recipe.idea else { continue }
            if !RecipeSafety.isSafe(idea, diet: diet, allergies: allergies, language: recipe.recipeLanguage) { continue }
            fitting.append(recipe)
        }
        return fitting.max { a, b in
            // Lauf 6 (Q8): Abgleich in der Sprache des Rezepts.
            let ra = a.idea.map { Pantry.rescueCount($0, urgent: urgent, language: a.recipeLanguage) } ?? 0
            let rb = b.idea.map { Pantry.rescueCount($0, urgent: urgent, language: b.recipeLanguage) } ?? 0
            return ra != rb ? ra < rb : a.savedAt < b.savedAt
        }
    }

    /// Hinweis auf der Zeile der Empfehlung (z. B. „Allergie-Prüfung eingeschränkt“), sonst `nil`.
    static func note(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> String? {
        // Lauf 13 (AC1): ein Satz, auch wenn Allergie- und Ernährungs-Prüfung beide eingeschränkt sind.
        recipe.note(diet: diet, allergies: allergies)
    }
}

/// Lauf 7 (E4): Text hinter dem ⓘ am Fach „Hat Zeit“: Schätzung, Tippen, „Mindestens haltbar“ oder „zu verbrauchen“.
enum HomeInfo {
    static var text: String {
        [T("pantry.hint"), T("pantry.dates.title"), T("pantry.dates.body")].joined(separator: "\n\n")
    }
}

/// Start und Vorrat in einem, Lauf 5 „Küchentisch“: Datum als Oberzeile, rechts der grüne Hinweis „23 gerettet“ mit
/// Glas und das Profil (D28: in der Titelzeile statt schwebend), Titel in New York („Heute: Spinat und Reis“), darunter
/// der Kühlschrank in drei Fächern und der Knopf „Daraus etwas kochen“ schwebend über der Menüleiste.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var items: [PantryItem]
    /// Alles im Vorrat, auch Verbrauchtes: für „23 gerettet“ in diesem Monat (wie auf „Gerettet“).
    @Query private var allPantry: [PantryItem]
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    let onScan: () -> Void
    var onOpenProfile: () -> Void = {}
    var onOpenProgress: () -> Void = {}

    @State private var selected: PantryItem?
    @State private var editing: PantryItem?
    @State private var showAdd = false
    @State private var didShotEdit = false
    /// Nach Mitternacht neu zeichnen: „heute“ und die Böden hängen vom Datum ab.
    @State private var day = Calendar.current.startOfDay(for: .now)
    @Environment(\.scenePhase) private var scenePhase

    private var soonNames: [String] { Pantry.urgentNames(items) }
    /// Gemerktes, noch nicht gekochtes Rezept, das am meisten bald Fälliges nutzt und noch zu den Angaben passt.
    private var openRecipe: SavedRecipe? {
        let profile = RecipeSafety.profile()
        return HomeRecommendation.pick(recipes, urgent: soonNames, diet: profile.diet, allergies: profile.allergies)
    }

    private var savedThisMonth: Int { RescueGoal.monthItems(allPantry).count }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Lauf 10 (K2): 18 statt 22 pt zwischen den Fächern, damit mehr vom Kühlschrank über dem Knopf steht.
                VStack(alignment: .leading, spacing: 18) {
                    header
                    if items.isEmpty {
                        EmptyFridgeView(message: T("fridge.empty"))
                        // Lauf 12 (M6): „Etwas hinzufügen“ direkt unter der Karte; die Fläche darunter (vorher 270 pt leer)
                        // zeigt wie nach dem Fragebogen in drei Schritten, was nach dem Foto passiert.
                        footer
                        PlanHowCard()
                    } else {
                        FridgeView(items: items,
                                   onSelect: { selected = $0 },
                                   onUsed: { mark($0, used: true) },
                                   onWasted: { mark($0, used: false) },
                                   onExtend: extend,
                                   info: HomeInfo.text)
                    }
                    if let openRecipe {
                        NavigationLink { RecipeDetailView(saved: openRecipe) } label: { savedRow(openRecipe) }
                            .buttonStyle(.plain)
                    }
                    if !items.isEmpty { footer }
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.top, 8)
                // Lauf 7 (E4): Inhalt endet mit Abstand über der schwebenden Haupttaste. Lauf 12 (M3): Die Leiste rückt
                // das Scroll-Ende über die safeArea von iOS hoch, der Knopf mit Verlauf über `safeAreaInset` (unten am
                // ScrollView); hier nur noch die Luft dazu. Die 80 pt aus Lauf 11 zählten Leiste und Knopf doppelt und
                // wirkten ohnehin nur ganz unten, nicht im ungescrollten Bild.
                .padding(.bottom, Kitchen.endPadding)
                .id(day)
            }
            .background(Kitchen.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) { scanButton }
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(selected?.name ?? "", isPresented: Binding(get: { selected != nil }, set: { if !$0 { selected = nil } }),
                                titleVisibility: .visible, presenting: selected) { item in
                Button(T("pantry.used")) { mark(item, used: true) }
                Button(T("pantry.extend")) { extend(item) }
                Button(T("pantry.edit")) { editing = item }
                Button(T("pantry.wasted"), role: .destructive) { mark(item, used: false) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { item in
                Text(T("fridge.item.message", item.amount.isEmpty ? item.name : "\(item.name) · \(item.amount)"))
            }
            .sheet(isPresented: $showAdd) { AddPantryItemSheet() }
            .sheet(item: $editing) { item in EditPantryItemSheet(item: item) }
            // Nur für das Bildschirmfoto „4-vorrat-bearbeiten“ (`-shotEdit YES`): Blatt zum Ändern öffnen, sobald Daten da sind.
            .onChange(of: items.count, initial: true) { _, count in
                guard UserDefaults.standard.bool(forKey: "shotEdit"), !didShotEdit, count > 0 else { return }
                didShotEdit = true
                editing = items.first
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { day = Calendar.current.startOfDay(for: .now) }
            }
        }
    }

    /// Oberzeile Datum, rechts „23 gerettet“ (grün, kleines Glas) und Profil; Titel New York; ein Satz darunter.
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            KitchenHeader(overline: day.formatted(.dateTime.weekday(.wide).day().month(.wide)), title: title) {
                HStack(spacing: 8) {
                    if savedThisMonth > 0 {
                        Button(action: onOpenProgress) {
                            HStack(spacing: 5) {
                                JarShape()
                                    .stroke(Kitchen.savedText, lineWidth: 1.5)
                                    .frame(width: 10, height: 13)
                                    .accessibilityHidden(true)
                                Text(T("home.saved.chip", savedThisMonth))
                                    .font(.footnote.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(Kitchen.savedText)
                            .padding(.horizontal, 10)
                            .frame(minHeight: 26)
                            .background(Kitchen.savedFill, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Button(action: onOpenProfile) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(Kitchen.ink)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("tab.profile"))
                }
                .padding(.vertical, -10)
            }
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(Kitchen.secondary)
                .fixedSize(horizontal: false, vertical: true)
            SampleDataNote()
        }
    }

    /// Hauptknopf 56 pt, 20 pt Rand, schwebt über der Menüleiste; der Inhalt läuft weich darunter aus.
    private var scanButton: some View {
        Button(action: onScan) {
            Label(items.isEmpty ? T("scan.title") : T("home.cook"), systemImage: "camera")
        }
        // Lauf 12 (M3): eine Stufe flacher (50 pt) und im Creme-Dock über der Leiste statt zweiter schwerer Balken.
        .buttonStyle(KitchenPrimaryButtonStyle(compact: true))
        .accessibilityHint(T("home.cook.hint"))
        .padding(.horizontal, Kitchen.edge)
        // Lauf 8 (G6): Verlauf über dem Knopf, deckend dahinter und hinter der Menüleiste (`KitchenBottomFade`, Lauf 10: 40 pt).
        .padding(.top, KitchenBottomFade.fade)
        // Lauf 10 (K2): an die Menüleiste angedockt (4 pt) statt als zweite schwebende Ebene 12 pt darüber.
        .padding(.bottom, Kitchen.dockGap)
        .background { KitchenBottomFade() }
    }

    /// „Heute: Spinat“, „Abgelaufen: Reis“ oder beides (`Pantry.homeTitle`, getestet).
    private var title: String { Pantry.homeTitle(items) }

    /// D6: Der Titel nennt die Namen schon; der Untertitel wiederholt sie nicht (`Pantry.homeSubtitle`, getestet).
    private var subtitle: String { Pantry.homeSubtitle(items) }

    @ViewBuilder
    private var footer: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 18) {
                Button { showAdd = true } label: { Label(T("pantry.add"), systemImage: "plus") }
                if !core.purchases.hasAccess {
                    Spacer(minLength: 0)
                    Text(T("home.free", core.gate.freeScansLeft)).foregroundStyle(Kitchen.secondary)
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Kitchen.ink)
            // Lauf 7 (E4): Hinweis zu den Tagen und „Mindestens haltbar“ steht hinter dem ⓘ am Fach „Hat Zeit“
            // (`HomeInfo`), nicht mehr als Text, der unter der Menüleiste verschwand. Lauf 10 (K11): „Beispieldaten“
            // steht oben unter dem Titel.
        }
    }

    private func savedRow(_ recipe: SavedRecipe) -> some View {
        HStack(alignment: .center, spacing: 12) {
            DishThumbnail(title: recipe.title, photo: recipe.photo, size: 60)
            VStack(alignment: .leading, spacing: 3) {
                Text(T("home.saved").uppercased())
                    .font(.caption.weight(.semibold)).tracking(0.9).foregroundStyle(Kitchen.secondary)
                Text(recipe.title).font(.headline).foregroundStyle(Kitchen.ink).lineLimit(2)
                if let idea = recipe.idea {
                    Text(T("recipe.meta.uses", idea.minutes, NameList.joined(idea.uses, limit: 2)))
                        .font(.footnote).foregroundStyle(Kitchen.secondary).lineLimit(1)
                }
                let profile = RecipeSafety.profile()
                if let note = HomeRecommendation.note(recipe, diet: profile.diet, allergies: profile.allergies) {
                    KitchenNotice(text: note).padding(.top, 4)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.secondary)
        }
        .padding(12)
        .kitchenCard()
        .accessibilityElement(children: .combine)
    }

    private func mark(_ item: PantryItem, used: Bool) {
        withAnimation(.easeInOut(duration: 0.25)) {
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

/// Rezept als Karte (Lauf 5, D18): links ein gezeichnetes Gericht (oder das echte Foto) 84 pt auf Creme, rechts Titel
/// New York 20, „15 Min. · verbraucht Reis, Spinat“ und Kapseln mit je einer Bedeutung (grün rettet, blau fehlt).
struct RecipeCard: View {
    let recipe: SavedRecipe
    var rescues: Int = 0
    /// Passt nicht mehr zu Ernährung oder Allergien (neu geprüft, `RecipeSafety.warnings`).
    var warning: String? = nil
    /// Lauf 7 (E12): Wie viel ein gekochtes Rezept gerettet hat (seine Zutaten aus dem Vorrat), sonst 0.
    var rescued: Int = 0

    static let thumbnailSize: CGFloat = 84
    static let thumbnailRadius: CGFloat = 16
    /// Lauf 11 (K14-Rest): höchstens zwei Zeilen Titel. Lauf 12 (M4): Die Zeile „15 Min. · verbraucht …“ darf zwei Zeilen
    /// haben (vorher eine mit „…“: „verbraucht Zucchini, Eier un…“); der Titel reserviert keinen Platz mehr für eine
    /// zweite Zeile (das gab 30 pt Lücke bei einzeiligen Titeln). Die Karte ist so hoch wie ihr Inhalt.
    static let titleLines: Int = 2
    static let metaLines: Int = 2
    static let reservesTitleSpace: Bool = false

    /// Kapseln einer Karte: gekocht (neutral), rettet (grün), fehlt (blau) oder alles da (neutral). Getestet.
    static func pills(cooked: Bool, rescues: Int, missing: [String]) -> [(String, KitchenPill.Kind)] {
        pills(cooked: cooked, rescues: rescues, missing: missing, rescued: 0)
    }

    /// Lauf 7 (E12): Auf jeder Karte die grüne Kapsel: offen „Rettet 3“, gekocht „3 gerettet“.
    static func pills(cooked: Bool, rescues: Int, missing: [String], rescued: Int) -> [(String, KitchenPill.Kind)] {
        var out: [(String, KitchenPill.Kind)] = []
        if cooked {
            out.append((T("recipe.cooked"), .neutral))
            if rescued > 0 { out.append((T("recipe.rescuedDone", rescued), .saved)) }
            return out
        }
        if rescues > 0 { out.append((T("recipe.rescuesShort", rescues), .saved)) }
        if missing.isEmpty {
            out.append((T("recipe.allThere"), .neutral))
        } else {
            out.append((T("recipe.missingChip", NameList.joined(missing, limit: 2)), .missing))
        }
        return out
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Lauf 8 (G11): Gekocht: nur das Bild gedämpft, mit Häkchen; Titel und Kapseln bleiben voll lesbar.
            DishThumbnail(title: recipe.title, photo: recipe.photo, size: Self.thumbnailSize)
                .opacity(recipe.cookedAt != nil ? SavedRecipeSections.cookedOpacity : 1)
                .overlay(alignment: .bottomTrailing) {
                    if recipe.cookedAt != nil {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Kitchen.buttonText)
                            .frame(width: 24, height: 24)
                            .background(Kitchen.buttonFill, in: Circle())
                            .overlay { Circle().strokeBorder(Kitchen.surface, lineWidth: 2) }
                            .offset(x: 4, y: 4)
                            .accessibilityHidden(true)
                    }
                }
            VStack(alignment: .leading, spacing: 6) {
                // Lauf 12 (M4): Höhe am Inhalt (kein reservierter Platz), Meta bis zwei Zeilen statt „…“.
                Text(recipe.title)
                    .font(Kitchen.serifRecipe)
                    .foregroundStyle(Kitchen.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(Self.titleLines, reservesSpace: Self.reservesTitleSpace)
                    .fixedSize(horizontal: false, vertical: true)
                if let idea = recipe.idea {
                    Text(T("recipe.meta.uses", idea.minutes, NameList.joined(idea.uses, limit: 3)))
                        .font(.footnote).foregroundStyle(Kitchen.secondary)
                        .lineLimit(Self.metaLines)
                        .fixedSize(horizontal: false, vertical: true)
                }
                FlowLayout(spacing: 6) {
                    ForEach(Array(Self.pills(cooked: recipe.cookedAt != nil, rescues: rescues,
                                             missing: recipe.idea?.missing ?? [], rescued: rescued).enumerated()), id: \.offset) { _, pill in
                        KitchenPill(text: pill.0, systemImage: pillSymbol(pill.1), kind: pill.1)
                    }
                }
                .padding(.top, 2)
                if let warning {
                    KitchenNotice(text: warning)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .kitchenCard()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func pillSymbol(_ kind: KitchenPill.Kind) -> String? {
        switch kind {
        case .saved: return "leaf"
        case .missing: return nil
        case .neutral: return "checkmark"
        }
    }
}
