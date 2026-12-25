import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste der Lücken: Vorschläge aus der Wochen-Ampel, Tausch-Ideen aus den Fotos, eigene Einträge.
struct ShoppingView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \ShoppingItem.createdAt) private var items: [ShoppingItem]
    @Query private var plates: [Plate]
    @Query private var logs: [SupplementLog]

    @State private var newItem = ""
    @FocusState private var typing: Bool

    private var targets: NutrientTargets { targetsStore.current }
    private var week: WeekStatus { WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targets) }
    private var open: [ShoppingItem] { items.filter { !$0.done } }
    private var done: [ShoppingItem] { items.filter(\.done) }
    private var suggestions: [GapFoods.Food] {
        GapFoods.suggestions(for: week, perGap: 2, skipping: Set(open.map(\.foodID)).union(targets.ownedFoods))
    }

    var body: some View {
        NavigationStack {
            List {
                summarySection
                if !suggestions.isEmpty { suggestionSection }
                ForEach(groups, id: \.title) { group in
                    Section(group.title) {
                        ForEach(group.items) { item in row(item) }
                            .onDelete { offsets in delete(group.items, at: offsets) }
                    }
                }
                addSection
                if !done.isEmpty {
                    Section {
                        ForEach(done) { item in row(item) }
                        Button(T("shop.clearDone"), role: .destructive) {
                            for item in done { context.delete(item) }
                            try? context.save()
                        }
                    } header: {
                        Text(T("shop.done", done.count))
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("tab.shop"))
            .toolbar {
                if !open.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: shareText) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(T("shop.share"))
                    }
                }
            }
        }
    }

    private struct ItemGroup {
        var title: String
        var items: [ShoppingItem]
    }

    /// Offene Einträge: erst die Lücken nach Nährstoff, dann Tausch-Ideen, dann eigene.
    private var groups: [ItemGroup] {
        var out: [ItemGroup] = []
        for nutrient in Nutrient.allCases {
            let list = open.filter { $0.source == "gap" && $0.nutrient == nutrient }
            if !list.isEmpty { out.append(ItemGroup(title: T("shop.for", nutrient.title), items: list)) }
        }
        let swaps = open.filter { $0.source == "swap" }
        if !swaps.isEmpty { out.append(ItemGroup(title: T("shop.swaps"), items: swaps)) }
        let own = open.filter { $0.source == "own" || ($0.source == "gap" && $0.nutrient == nil) }
        if !own.isEmpty { out.append(ItemGroup(title: T("shop.own"), items: own)) }
        return out
    }

    private var summarySection: some View {
        Section {
            HStack(spacing: 14) {
                Image(systemName: "cart.fill")
                    .font(.title2)
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 50, height: 50)
                    .background(theme.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(open.isEmpty ? T("shop.empty.title") : T("shop.openCount", open.count))
                        .font(theme.font(.headline, weight: .bold))
                    Text(week.gaps.isEmpty ? T("shop.noGaps") : T("shop.gaps", week.gaps.map(\.nutrient.title).formatted(.list(type: .and))))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var suggestionSection: some View {
        Section {
            ForEach(suggestions) { food in
                Button {
                    add(food)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "plus.circle.fill").foregroundStyle(food.nutrient.tint).font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(food.title).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                            Text(food.detail).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(food.nutrient.title).font(.caption2.weight(.bold)).foregroundStyle(food.nutrient.tint)
                    }
                }
            }
            Button(T("shop.addAll")) {
                suggestions.forEach(add)
            }
            .font(theme.font(.subheadline, weight: .semibold))
        } header: {
            Text(T("shop.suggestions"))
        } footer: {
            Text(T("shop.suggestions.footer"))
        }
    }

    private var addSection: some View {
        Section(T("shop.addOwn")) {
            HStack {
                TextField(T("shop.placeholder"), text: $newItem)
                    .focused($typing)
                    .submitLabel(.done)
                    .onSubmit(addOwn)
                Button(action: addOwn) {
                    Image(systemName: "plus.circle.fill").font(.title3)
                }
                .disabled(newItem.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel(T("shop.addOwn"))
            }
        }
    }

    private func row(_ item: ShoppingItem) -> some View {
        Button {
            withAnimation(.snappy) {
                item.done.toggle()
                item.doneAt = item.done ? .now : nil
            }
            try? context.save()
            if item.done { Haptics.success() }
            Achievements.evaluate(context: context, badges: badges, targets: targets)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.done ? theme.accent : .secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .strikethrough(item.done)
                        .foregroundStyle(item.done ? Color.secondary : Color.primary)
                    if !item.detail.isEmpty {
                        Text(item.detail).font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if let nutrient = item.nutrient {
                    Circle().fill(nutrient.tint).frame(width: 10, height: 10)
                        .accessibilityLabel(nutrient.title)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var shareText: String {
        ([T("shop.shareTitle")] + open.map { "• " + $0.title + ($0.detail.isEmpty ? "" : " (\($0.detail))") }).joined(separator: "\n")
    }

    private func add(_ food: GapFoods.Food) {
        context.insert(ShoppingItem(title: food.title, detail: food.detail, nutrient: food.nutrient, source: "gap", foodID: food.id))
        try? context.save()
        Haptics.tap()
    }

    private func addOwn() {
        let text = newItem.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        context.insert(ShoppingItem(title: text, nutrient: nil, source: "own"))
        try? context.save()
        newItem = ""
    }

    private func delete(_ list: [ShoppingItem], at offsets: IndexSet) {
        for index in offsets { context.delete(list[index]) }
        try? context.save()
    }
}
