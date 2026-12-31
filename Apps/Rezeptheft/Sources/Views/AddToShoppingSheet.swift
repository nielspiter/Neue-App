import SwiftUI
import SwiftData
import PhotoCore

/// Abhakfeld im Grundstil (32 × 32, Radius 10): Rand mit 3:1-Kontrast; abgehakt dunkel gefüllt.
struct CheckBox: View {
    let checked: Bool
    var size: CGFloat = Look.check

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * Look.checkRadius / Look.check, style: .continuous)
        ZStack {
            shape.fill(checked ? Palette.ink : Palette.bg)
            shape.strokeBorder(checked ? Color.clear : Palette.checkLine, lineWidth: Look.border)
            if checked {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(Palette.onPrimary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// „Zur Einkaufsliste“ von der Rezeptseite (ohne Plan): Portionen wählen, einzelne Zutaten abwählen,
/// dann steht das Rezept auf der Liste dieser Woche. Steht es schon dort, wird der Eintrag geändert (nicht verdoppelt).
struct AddToShoppingSheet: View {
    let recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var staples: [PantryStaple]
    @Query private var listed: [ShoppingRecipe]
    @Environment(AppNav.self) private var nav
    @Query private var entries: [PlanEntry]
    @State private var servings: Int
    /// Abgewählte Zeilen (Index in `recipe.ingredients`).
    @State private var off: Set<Int>
    @State private var prepared = false
    @State private var saved = false
    @State private var saveFailed = false

    /// `preSkipped`: Zeilen, die auf der Rezeptseite schon abgehakt wurden („habe ich schon“).
    init(recipe: SavedRecipe, servings: Int, preSkipped: Set<Int>) {
        self.recipe = recipe
        _servings = State(initialValue: max(1, servings))
        _off = State(initialValue: preSkipped)
    }

    private var weekStart: Date { nav.thisWeek }

    /// Steht das Rezept diese Woche auch im Plan? Dann zählen seine Zutaten zweimal.
    private var planned: Bool {
        let days = DayKey.week(from: weekStart)
        return entries.contains { $0.recipeID == recipe.id && days.contains($0.key) }
    }

    private var existing: ShoppingRecipe? {
        ShoppingBuilder.extras(listed, weekStart: weekStart).first { $0.recipeID == recipe.id }
    }

    private var stapleKeys: Set<String> { Set(staples.map(\.currentKey)) }

    private var factor: Double { Double(servings) / Double(max(1, recipe.servings)) }

    /// Eine Zeile: Index in `recipe.ingredients`, Anzeige (umgerechnet) und ob sie zum Vorrat („Habe ich immer“) gehört.
    private struct Row: Identifiable {
        let id: Int
        let line: IngredientLine
        let staple: Bool
    }

    private var rows: [Row] {
        let keys = stapleKeys
        let f = factor
        var out: [Row] = []
        for (index, line) in recipe.ingredientRows.enumerated() {
            // „Für den Teig:“, „180 °C 60 Min.“ und Allergiehinweise sind nichts zum Kaufen.
            if !line.isFood { continue }
            out.append(Row(id: index, line: line.scaled(by: f), staple: keys.contains(line.key)))
        }
        return out
    }

    private var chosenCount: Int {
        rows.filter { !$0.staple && !off.contains($0.id) }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .center, spacing: 16) {
                        RezeptBild(recipe: recipe, width: 72)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recipe.title)
                                .titleStyle()
                                .accessibilityAddTraits(.isHeader)
                            Text(T("tolist.week", WeekLabel.range(weekStart)))
                                .font(Typo.note())
                                .foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if planned {
                        Text(T("tolist.planned"))
                            .font(Typo.note())
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .softFill(Palette.tile)
                    }
                    if recipe.servingsKnown {
                        servingsRow
                    } else {
                        Text(T("detail.servings.unknown"))
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ingredientCard
                    if existing != nil {
                        Button {
                            remove()
                        } label: {
                            Text(T("tolist.remove"))
                                .font(Typo.bodyBold())
                                .foregroundStyle(Palette.error)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(saved)
                    }
                }
                .rollEnde()
                .padding(20)
            }
            .screenBg()
            .festerFuss {
                Button {
                    save()
                } label: {
                    Text(chosenCount == 0 ? T("tolist.none") : TN("tolist.add", chosenCount))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .buttonStyle(FilledButtonStyle())
                .disabled(saved || chosenCount == 0)
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 10)
            }
            .navigationTitle(T("tolist.title"))
            .navigationBarTitleDisplayMode(.inline)
            .saveFailedAlert(isPresented: $saveFailed)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
            .onAppear(perform: prepare)
        }
        .tint(Palette.ink)
    }

    /// Portionen: − 4 +.
    private var servingsRow: some View {
        HStack(spacing: 4) {
            Text(T("detail.servings.label"))
                .font(Typo.rowTitle())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 6)
            MengenWahl("\(servings)", less: T("detail.servings.less"), more: T("detail.servings.more"),
                       canLess: servings > 1, canMore: servings < 50, spoken: TN("common.servings", servings),
                       onLess: { servings -= 1 }, onMore: { servings += 1 })
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var ingredientCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("tolist.choose"))
                .font(Typo.section())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 8)
            if recipe.ingredients.isEmpty {
                Hairline()
                Text(T("detail.ingredients.none"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .padding(.vertical, 10)
            }
            ForEach(rows) { row in
                Hairline()
                ingredientRow(row.id, line: row.line, staple: row.staple)
            }
        }
    }

    private func ingredientRow(_ index: Int, line: IngredientLine, staple: Bool) -> some View {
        let on = !staple && !off.contains(index)
        return Button {
            guard !staple else { return }
            Haptics.tick()
            if off.contains(index) { off.remove(index) } else { off.insert(index) }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                ZutatIcon(line.name.isEmpty ? line.raw : line.name, unit: line.unit, faded: !on)
                VStack(alignment: .leading, spacing: 2) {
                    let amount = IngredientFormat.amount(line)
                    if !amount.isEmpty {
                        Text(amount)
                            .font(Typo.amount())
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                    Text(IngredientFormat.name(line))
                        .font(Typo.body())
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if staple {
                        Text(T("shop.staples.title"))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                    }
                }
                Spacer(minLength: 0)
                CheckBox(checked: on)
            }
            .foregroundStyle(on ? Palette.ink : Palette.sub)
            .padding(.vertical, 8)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(staple)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    // MARK: Aktionen

    /// Steht das Rezept schon auf der Liste, dessen Portionen und Abwahl übernehmen (einmal beim Öffnen).
    private func prepare() {
        guard !prepared else { return }
        prepared = true
        guard let entry = existing else { return }
        servings = max(1, entry.servings)
        let skipped = Set(entry.skipped)
        off = Set(recipe.ingredients.indices.filter { skipped.contains(recipe.ingredients[$0]) })
    }

    private func save() {
        guard !saved else { return }
        saved = true
        let skipped = recipe.ingredients.indices.filter { off.contains($0) }.map { recipe.ingredients[$0] }
        if let entry = existing {
            entry.servings = max(1, servings)
            entry.skipped = skipped
        } else {
            context.insert(ShoppingRecipe(recipeID: recipe.id, weekStart: weekStart, servings: servings, skipped: skipped))
        }
        guard context.sichern() else {
            saved = false
            saveFailed = true
            return
        }
        Haptics.success()
        dismiss()
    }

    private func remove() {
        guard !saved, let entry = existing else { return }
        saved = true
        context.delete(entry)
        guard context.sichern() else {
            saved = false
            saveFailed = true
            return
        }
        Haptics.tick()
        dismiss()
    }
}
