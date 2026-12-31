import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste: füllt die leeren Plätze. Erst die Liste, dann Vorschläge je leerem Platz, darunter der Wochenteller mit den Plätzen, die sie füllt. Ohne Einträge steht der Teller groß oben.
struct ShoppingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(DayClock.self) private var clock
    @Query(sort: \ShoppingItem.createdAt) private var items: [ShoppingItem]
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query private var logs: [SupplementLog]

    let onScan: () -> Void

    @State private var newItem = ""
    @FocusState private var typing: Bool
    @State private var pageEnd: CGFloat = 0

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var targets: NutrientTargets { targetsStore.current }
    /// Bei größter Schrift rollen die hohen Zeilen wie gewohnt durch.
    private var lineLimit: CGFloat? { isLarge || pageEnd == 0 ? nil : pageEnd }
    private var open: [ShoppingItem] { items.filter { !$0.done } }
    private var done: [ShoppingItem] { items.filter(\.done) }

    var body: some View {
        let plate = WeekPlate(plates: plates, logs: logs, targets: targets, weekOf: clock.now)
        let ideas = GapFoods.suggestions(for: plate.week, perGap: 2, skipping: Set(open.map(\.foodID)).union(targets.ownedFoods))
        List {
            Group {
                header.listRowSeparator(.hidden)
                if items.isEmpty {
                    picture(plate, isLead: true).listRowSeparator(.hidden)
                    if isNew(plate) { firstStep.listRowSeparator(.hidden) }
                }
                ForEach(open + done) { item in
                    row(item)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { delete(item) } label: { Label(T("common.delete"), systemImage: "trash") }
                        }
                }
                ownRow
                if !done.isEmpty {
                    Button(T("shop.clearDone")) { context.remove(done) }
                        .buttonStyle(PillButtonStyle())
                        .padding(.vertical, 10)
                        .listRowSeparator(.hidden)
                }
                if !ideas.isEmpty { suggestions(ideas) }
                if !items.isEmpty { picture(plate, isLead: false).listRowSeparator(.hidden) }
                SmallPrint(T("shop.source")).padding(.vertical, 16).listRowSeparator(.hidden)
            }
            .listRowInsets(EdgeInsets(top: 0, leading: Gruen.margin, bottom: 0, trailing: Gruen.margin))
            .listRowBackground(Gruen.page)
            .alignmentGuide(.listRowSeparatorTrailing) { $0.width }
            .listRowSeparatorTint(Gruen.line)
        }
        .listStyle(.plain)
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { pageEnd = $0 }
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Gruen.page.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(PlateStory.shopping(open: open.count))
            if !open.isEmpty {
                ShareLink(item: shareText) { RoundSymbol(systemImage: "square.and.arrow.up") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("shop.share"))
            }
        }
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    private func plateView(_ plate: WeekPlate, isLead: Bool) -> PlateView {
        let radius: CGFloat = isLarge ? 94 : isLead ? 104 : 72
        // Noch nie etwas eingetragen: ein Beispielteller statt grauer Felder.
        if isNew(plate) { return SamplePlate.pale(radius: radius) }
        let wanted = Set(open.compactMap(\.nutrient)).filter { (plate.levels[$0] ?? 0) < 2 }
        return plate.view(radius: radius, plus: wanted, plusRadius: isLead ? 14 : 11, plusAt: isLead ? 0.8 : 0.78)
    }

    private func isNew(_ plate: WeekPlate) -> Bool { plates.isEmpty && plate.isBlank }

    /// Vor der ersten Mahlzeit gibt es keine Vorschläge: Hier steht, wie sie entstehen, und gleich der Knopf dazu.
    private var firstStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("shop.first"))
                .foregroundStyle(Gruen.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("next.scan"), action: onScan).buttonStyle(PlateButtonStyle())
        }
        .padding(.bottom, 10)
    }

    @ViewBuilder
    private func picture(_ plate: WeekPlate, isLead: Bool) -> some View {
        let view = plateView(plate, isLead: isLead)
        if isLarge {
            view.frame(maxWidth: .infinity).padding(.vertical, 20)
        } else if isNew(plate) {
            ExamplePlate(radius: isLead ? (pageEnd > 700 ? 160 : 118) : 104)
                .padding(.top, isLead ? 6 : 16)
                .padding(.bottom, 14)
        } else {
            NamedPlate(plate: view, nameFont: (isLead ? Font.subheadline : .footnote).weight(.semibold))
                .padding(.top, isLead ? 6 : 12)
                .padding(.bottom, isLead ? 10 : 6)
        }
    }

    private func row(_ item: ShoppingItem) -> some View {
        Button {
            withAnimation(.snappy) {
                item.done.toggle()
                item.doneAt = item.done ? AppClock.now : nil
            }
            guard context.keep() else { return }
            if item.done { Haptics.success() }
            Achievements.evaluate(context: context, badges: badges, targets: targets)
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 12) {
                CheckDot(on: item.done).padding(.top, isLarge ? 14 : 0)
                RowText(title: item.title, detail: detail(item), struck: item.done)
                Spacer(minLength: 8)
                if !isLarge, item.source != "own" { FoodThumb(id: item.foodID) }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(item.done ? [.isButton, .isSelected] : .isButton)
    }

    private func detail(_ item: ShoppingItem) -> String {
        guard let nutrient = item.nutrient else { return item.done ? T("shop.bought") : "" }
        if item.done { return nutrient.title + ", " + T("shop.bought") }
        if item.detail.isEmpty { return nutrient.title }
        // Die Zeile sagt immer, für welchen Platz sie gedacht ist.
        let namesIt = item.detail.localizedCaseInsensitiveContains(nutrient.title)
        return namesIt ? item.detail : nutrient.title + ", " + item.detail
    }

    private var ownRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "plus").font(.system(size: 18, weight: .medium)).frame(width: 28).accessibilityHidden(true)
            TextField(T("shop.addOwn"), text: $newItem, prompt: Text(T("shop.addOwn")).foregroundStyle(Gruen.ink))
                .focused($typing)
                .submitLabel(.done)
                .onSubmit(addOwn)
            if !newItem.trimmingCharacters(in: .whitespaces).isEmpty {
                Button(T("shop.add"), action: addOwn).buttonStyle(PillButtonStyle())
            }
        }
        .foregroundStyle(Gruen.ink)
        .padding(.vertical, 4)
        .frame(minHeight: 52)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
    }

    /// Vorschläge zu den leeren Plätzen: je Nährstoff ein Titel, darunter die Lebensmittel mit einem kleinen Plus.
    @ViewBuilder
    private func suggestions(_ ideas: [GapFoods.Food]) -> some View {
        ForEach(groups(ideas)) { group in
            PartTitle(T("shop.for", group.nutrient.inSentence))
                .padding(.top, 26)
                .padding(.bottom, 2)
                .modifier(WholeLine(limit: lineLimit))
                .listRowSeparator(.hidden)
            ForEach(group.foods) { food in
                ideaRow(food)
                    .modifier(WholeLine(limit: lineLimit, slack: 6))
                    .listRowSeparator(food.id == group.foods.last?.id ? .hidden : .visible, edges: .bottom)
            }
        }
        if ideas.count > 1 {
            Button(T("shop.addAll")) { ideas.forEach(add) }
                .buttonStyle(PillButtonStyle())
                .modifier(WholeLine(limit: lineLimit))
                .padding(.top, 12)
                .listRowSeparator(.hidden)
        }
    }

    private func ideaRow(_ food: GapFoods.Food) -> some View {
        Button { add(food) } label: {
            HStack(spacing: 12) {
                Text(food.title)
                    .foregroundStyle(Gruen.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !isLarge { FoodThumb(id: food.id, size: 36) }
                Image(systemName: "plus")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Gruen.ink)
                    .frame(width: 28)
            }
            .padding(.vertical, 6)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(food.title)
        .accessibilityHint(T("week.addToList"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { add(food) }
    }

    private struct IdeaGroup: Identifiable {
        let nutrient: Nutrient
        let foods: [GapFoods.Food]
        var id: Nutrient { nutrient }
    }

    /// Je Nährstoff eine Gruppe, größte Lücke zuerst.
    private func groups(_ ideas: [GapFoods.Food]) -> [IdeaGroup] {
        var order: [Nutrient] = []
        for food in ideas where !order.contains(food.nutrient) { order.append(food.nutrient) }
        return order.map { nutrient in
            IdeaGroup(nutrient: nutrient, foods: ideas.filter { $0.nutrient == nutrient })
        }
    }

    private var shareText: String {
        ([T("shop.shareTitle")] + open.map { "• " + $0.title + ($0.detail.isEmpty ? "" : " (\($0.detail))") }).joined(separator: "\n")
    }

    private func add(_ food: GapFoods.Food) {
        context.insert(ShoppingItem(title: food.title, detail: food.detail, nutrient: food.nutrient, source: "gap", foodID: food.id))
        if context.keep() { Haptics.tap() }
    }

    private func addOwn() {
        let text = newItem.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        context.insert(ShoppingItem(title: text, nutrient: nil, source: "own"))
        // Nur ein gesicherter Eintrag leert das Feld: Sonst wäre das Getippte weg.
        if context.keep() { newItem = "" }
    }

    private func delete(_ item: ShoppingItem) {
        context.remove([item])
    }
}
