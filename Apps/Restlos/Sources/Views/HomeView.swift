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
            let ra = a.idea.map { Pantry.rescueCount($0, urgent: urgent) } ?? 0
            let rb = b.idea.map { Pantry.rescueCount($0, urgent: urgent) } ?? 0
            return ra != rb ? ra < rb : a.savedAt < b.savedAt
        }
    }

    /// Hinweis auf der Zeile der Empfehlung (z. B. „Allergie-Prüfung eingeschränkt“), sonst `nil`.
    static func note(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> String? {
        recipe.warnings(diet: diet, allergies: allergies).first
    }
}

/// Start und Vorrat in einem (Design D1, D2): Titel nennt, was heute weg muss, darunter der offene Kühlschrank,
/// darunter der Knopf „Daraus etwas kochen“.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var items: [PantryItem]
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    let onScan: () -> Void
    var onOpenProfile: () -> Void = {}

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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(.system(size: 34, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundStyle(Color.readableSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if items.isEmpty {
                        EmptyFridgeView(height: 320, message: T("fridge.empty"))
                    } else {
                        FridgeView(items: items,
                                   onSelect: { selected = $0 },
                                   onUsed: { mark($0, used: true) },
                                   onWasted: { mark($0, used: false) },
                                   onExtend: extend)
                    }
                    Button(action: onScan) {
                        Label(items.isEmpty ? T("scan.title") : T("home.cook"), systemImage: "camera")
                    }
                    .buttonStyle(KitchenPrimaryButtonStyle())
                    .accessibilityHint(T("home.cook.hint"))
                    if let openRecipe {
                        NavigationLink { RecipeDetailView(saved: openRecipe) } label: { savedRow(openRecipe) }
                            .buttonStyle(.plain)
                    }
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 24)
                .id(day)
            }
            .background(Kitchen.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onOpenProfile) {
                        Image(systemName: "person.crop.circle").font(.title3)
                    }
                    .accessibilityLabel(T("tab.profile"))
                }
            }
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
            .sheet(isPresented: $showAdd) { AddPantryItemSheet().presentationDetents([.medium]) }
            .sheet(item: $editing) { item in EditPantryItemSheet(item: item).presentationDetents([.medium]) }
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
                    Text(T("home.free", core.gate.freeScansLeft)).foregroundStyle(Color.readableSecondary)
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Kitchen.ink)
            if !items.isEmpty {
                Text(T("pantry.hint")).font(.footnote).foregroundStyle(Color.readableSecondary)
                DisclosureGroup(T("pantry.dates.title")) {
                    Text(T("pantry.dates.body")).font(.footnote).foregroundStyle(Color.readableSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.footnote.weight(.semibold))
                .tint(Kitchen.ink)
            }
            SampleDataNote()
        }
    }

    private func savedRow(_ recipe: SavedRecipe) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(T("home.saved")).font(.caption.weight(.semibold)).foregroundStyle(Color.readableSecondary)
                Text(recipe.title).font(.body.weight(.semibold)).foregroundStyle(.primary).lineLimit(2)
                if let idea = recipe.idea {
                    Text(T("recipe.meta.uses", idea.minutes, NameList.joined(idea.uses, limit: 2)))
                        .font(.footnote).foregroundStyle(Color.readableSecondary).lineLimit(1)
                }
                let profile = RecipeSafety.profile()
                if let note = HomeRecommendation.note(recipe, diet: profile.diet, allergies: profile.allergies) {
                    Label(note, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(Color.readableSecondary)
        }
        .padding(16)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Kitchen.glass, lineWidth: 1) }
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

/// Rezept als Karte: echtes Foto 3:2 (oder ohne Foto höchstens drei Zutaten als Zeichnung direkt auf der Karte),
/// Titel 22, „15 Min. · verbraucht Reis, Spinat“.
struct RecipeCard: View {
    let recipe: SavedRecipe
    var rescues: Int = 0
    /// Passt nicht mehr zu Ernährung oder Allergien (neu geprüft, `RecipeSafety.warnings`).
    var warning: String? = nil

    /// Lauf 4, D12: ohne Foto keine 16:10-Fläche mehr, nur eine Zeichnungsreihe von 76 pt auf einem Glasboden.
    static let photoAspect: CGFloat = 3 / 2
    static let photoRadius: CGFloat = 16
    static let drawingHeight: CGFloat = 76
    static let figureLimit = 3
    static let figureWidth: CGFloat = 84

    /// Zutaten, die ohne Foto als Zeichnung erscheinen (höchstens drei).
    static func figures(_ uses: [String]) -> [String] {
        Array(uses.prefix(figureLimit))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            picture
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(recipe.title).font(.system(size: 22, weight: .semibold)).foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    if recipe.cookedAt != nil {
                        Label(T("recipe.cooked"), systemImage: "checkmark")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Kitchen.ink)
                    }
                }
                if let idea = recipe.idea {
                    Text(T("recipe.meta.uses", idea.minutes, NameList.joined(idea.uses, limit: 3)))
                        .font(.subheadline).foregroundStyle(Color.readableSecondary)
                }
                if rescues > 0 && recipe.cookedAt == nil {
                    Text(rescues == 1 ? T("recipe.rescues.one") : T("recipe.rescues", rescues))
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Kitchen.today)
                }
                if let warning {
                    Label(warning, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Kitchen.glass, lineWidth: 1) }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var picture: some View {
        if let data = recipe.photo, let image = UIImage(data: data) {
            Color.clear
                .frame(maxWidth: .infinity)
                .aspectRatio(Self.photoAspect, contentMode: .fit)
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: Self.photoRadius, style: .continuous))
        } else {
            // Ohne Foto: die verwendeten Zutaten als Zeichnung direkt auf der weißen Karte, darunter ein Glasboden.
            let uses: [String] = Self.figures(recipe.idea?.uses ?? [])
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 4) {
                    ForEach(Array(uses.enumerated()), id: \.offset) { _, use in
                        FoodFigure(name: use, category: Pantry.guessCategory(use), width: Self.figureWidth)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: Self.drawingHeight, maxHeight: Self.drawingHeight, alignment: .topLeading)
                Capsule().fill(Kitchen.glass).frame(maxWidth: .infinity).frame(height: 2)
            }
            .accessibilityHidden(true)
        }
    }
}
