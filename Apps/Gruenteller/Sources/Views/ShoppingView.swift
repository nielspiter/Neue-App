import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste: füllt die leeren Plätze. Jede Zeile zeigt mit einem kleinen Teller, für welches Feld sie gedacht ist; erst die
/// Liste, darunter der Wochenteller mit den Plätzen, die sie füllt. Ohne Einträge steht der Teller groß oben.
struct ShoppingView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \ShoppingItem.createdAt) private var items: [ShoppingItem]
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query private var logs: [SupplementLog]

    @State private var newItem = ""
    @FocusState private var typing: Bool

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var targets: NutrientTargets { targetsStore.current }
    private var open: [ShoppingItem] { items.filter { !$0.done } }
    private var done: [ShoppingItem] { items.filter(\.done) }

    var body: some View {
        let plate = WeekPlate(plates: plates, logs: logs, targets: targets)
        let ideas = GapFoods.suggestions(for: plate.week, perGap: 2, skipping: Set(open.map(\.foodID)).union(targets.ownedFoods))
        List {
            Group {
                header.listRowSeparator(.hidden)
                if items.isEmpty { picture(plate, isLead: true).listRowSeparator(.hidden) }
                ForEach(open + done) { item in
                    row(item, level: item.nutrient.flatMap { plate.levels[$0] })
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { delete(item) } label: { Label(T("common.delete"), systemImage: "trash") }
                        }
                }
                ownRow
                if !done.isEmpty {
                    Button(T("shop.clearDone")) { done.forEach(delete) }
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
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Gruen.page.ignoresSafeArea())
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

    @ViewBuilder
    private func picture(_ plate: WeekPlate, isLead: Bool) -> some View {
        let wanted = Set(open.compactMap(\.nutrient)).filter { (plate.levels[$0] ?? 0) < 2 }
        let view = plate.view(radius: isLarge ? 94 : isLead ? 104 : 72, plus: wanted, plusRadius: isLead ? 14 : 11, plusAt: isLead ? 0.8 : 0.78)
        if isLarge {
            view.frame(maxWidth: .infinity).padding(.vertical, 20)
        } else {
            NamedPlate(plate: view, nameFont: (isLead ? Font.subheadline : .footnote).weight(.semibold))
                .padding(.top, isLead ? 6 : 12)
                .padding(.bottom, isLead ? 10 : 6)
        }
    }

    private func row(_ item: ShoppingItem, level: Int?) -> some View {
        Button {
            withAnimation(.snappy) {
                item.done.toggle()
                item.doneAt = item.done ? AppClock.now : nil
            }
            try? context.save()
            if item.done { Haptics.success() }
            Achievements.evaluate(context: context, badges: badges, targets: targets)
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 12) {
                CheckDot(on: item.done).padding(.top, isLarge ? 14 : 0)
                RowText(title: item.title, detail: detail(item), struck: item.done)
                Spacer(minLength: 8)
                if let nutrient = item.nutrient, !isLarge { MiniPlate(nutrient: nutrient, level: level ?? 0) }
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
        return item.done ? nutrient.title + ", " + T("shop.bought") : item.detail.isEmpty ? nutrient.title : item.detail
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

    /// Vorschläge zu den leeren Plätzen: der erste groß, weitere darunter, oder alle auf einmal.
    @ViewBuilder
    private func suggestions(_ ideas: [GapFoods.Food]) -> some View {
        VStack(spacing: 0) {
            ForEach(ideas) { food in
                FlexRow(minHeight: 60) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("shop.for", food.nutrient.inSentence)).font(.footnote).foregroundStyle(Gruen.mute)
                        Text(food.title).font(.body.weight(.semibold)).foregroundStyle(Gruen.ink)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                } trailing: {
                    Button(T("shop.add")) { add(food) }.buttonStyle(PillButtonStyle(onSoft: true))
                }
                .accessibilityElement(children: .combine)
                if food.id != ideas.last?.id { Rule() }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(Gruen.soft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.top, 14)
        .listRowSeparator(.hidden)
        if ideas.count > 1 {
            Button(T("shop.addAll")) { ideas.forEach(add) }
                .buttonStyle(PillButtonStyle())
                .padding(.top, 12)
                .listRowSeparator(.hidden)
        }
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

    private func delete(_ item: ShoppingItem) {
        context.delete(item)
        try? context.save()
    }
}
