import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch: alle Tage mit Summen, darunter die Mahlzeiten.
struct DiaryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    let onScan: () -> Void

    private var days: [(day: Date, meals: [Meal])] {
        let grouped = Dictionary(grouping: meals) { Calendar.current.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if meals.isEmpty {
                    EmptyStateView(systemImage: "book.closed.fill", title: T("diary.empty.title"), message: T("diary.empty.body"), actionTitle: T("next.scan"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(days, id: \.day) { entry in
                            Section {
                                ForEach(entry.meals) { meal in
                                    NavigationLink {
                                        MealDetailView(meal: meal)
                                    } label: {
                                        HStack(spacing: 12) {
                                            MealThumb(data: meal.photo, size: 44)
                                            VStack(alignment: .leading) {
                                                Text(meal.name).lineLimit(2)
                                                Text(meal.date.formatted(date: .omitted, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            Text("\(meal.kcal.whole) kcal").font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                                        }
                                    }
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            repeatMeal(meal, in: context)
                                        } label: {
                                            Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                                        }
                                        .tint(theme.accent)
                                    }
                                }
                                .onDelete { offsets in
                                    for index in offsets { context.delete(entry.meals[index]) }
                                }
                            } header: {
                                dayHeader(entry.day, totals: entry.meals.totals)
                            }
                        }
                    }
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.diary"))
        }
    }

    private func dayHeader(_ day: Date, totals: Nutrients) -> some View {
        let target = planStore.plan?.kcalTarget ?? 0
        let reached = target > 0 && totals.kcal >= target
        return HStack {
            Text(day.formatted(.dateTime.weekday(.abbreviated).day().month()))
            Spacer()
            if reached { Image(systemName: "checkmark.seal.fill").foregroundStyle(theme.accent) }
            Text("\(totals.kcal.whole) kcal · \(totals.protein.whole) g").monospacedDigit()
        }
        .font(theme.font(.footnote, weight: .semibold))
    }
}

/// Einzelne Mahlzeit ansehen und Werte korrigieren.
struct MealDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var meal: Meal

    var body: some View {
        Form {
            if let data = meal.photo, let image = UIImage(data: data) {
                Section {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(height: 200).frame(maxWidth: .infinity).clipped()
                        .listRowInsets(EdgeInsets())
                }
            }
            Section(T("detail.values")) {
                TextField(T("result.name"), text: $meal.name)
                numberRow(T("macro.kcal"), value: $meal.kcal, unit: "kcal")
                numberRow(T("macro.protein"), value: $meal.protein, unit: "g")
                numberRow(T("macro.carbs"), value: $meal.carbs, unit: "g")
                numberRow(T("macro.fat"), value: $meal.fat, unit: "g")
                DatePicker(T("detail.time"), selection: $meal.date)
            }
            if !meal.items.isEmpty {
                Section(T("result.items")) {
                    ForEach(meal.items) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text("\(item.grams.whole) g · \(item.kcal.whole) kcal").foregroundStyle(.secondary).font(.subheadline)
                        }
                    }
                }
            }
            Section {
                Button {
                    repeatMeal(meal, in: context)
                    dismiss()
                } label: {
                    Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                }
            } footer: {
                Text(T("meal.again.hint"))
            }
            Section {
                Button(T("common.delete"), role: .destructive) {
                    context.delete(meal)
                    dismiss()
                }
            }
        }
        .navigationTitle(meal.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func numberRow(_ title: String, value: Binding<Double>, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(.secondary)
        }
    }
}

/// Schnell ohne Foto eintragen (z. B. Shake oder bekanntes Produkt).
struct QuickAddView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    @State private var name = ""
    @State private var kcal: Double?
    @State private var protein: Double?

    private let presets: [(String, Double, Double)] = [
        (T("quick.preset.shake"), 600, 35),
        (T("quick.preset.milk"), 130, 7),
        (T("quick.preset.nuts"), 180, 6),
        (T("quick.preset.pbtoast"), 290, 11)
    ]

    var body: some View {
        NavigationStack {
            Form {
                FoodLookupSection { product, grams in
                    let a = product.amount(grams: grams)
                    let item = MealItem(name: product.displayName, grams: grams, kcal: a.kcal, protein: a.protein, carbs: a.carbs, fat: a.fat)
                    // Werte von der Packung: „high“, nicht geschätzt.
                    insert(Meal(name: "\(product.name) (\(Int(grams)) g)", kcal: a.kcal, protein: a.protein,
                                carbs: a.carbs, fat: a.fat, confidence: "high", items: [item]))
                }
                TextEntrySection(
                    remainingKcal: (planStore.plan?.kcalTarget ?? 2500) - meals.on(.now).totals.kcal,
                    remainingProtein: (planStore.plan?.proteinTarget ?? 120) - meals.on(.now).totals.protein
                ) { analysis, text in
                    let t = analysis.total
                    insert(Meal(name: analysis.mealName.isEmpty ? text : analysis.mealName, kcal: t.kcal, protein: t.protein,
                                carbs: t.carbs, fat: t.fat, confidence: analysis.confidence, items: analysis.items))
                }
                Section(T("quick.presets")) {
                    ForEach(presets, id: \.0) { preset in
                        Button {
                            add(name: preset.0, kcal: preset.1, protein: preset.2)
                        } label: {
                            HStack {
                                Text(preset.0)
                                Spacer()
                                Text("\(preset.1.whole) kcal · \(preset.2.whole) g").foregroundStyle(.secondary).font(.subheadline)
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
                Section(T("quick.custom")) {
                    TextField(T("result.name"), text: $name)
                    TextField(T("macro.kcal"), value: $kcal, format: .number).keyboardType(.numberPad)
                    TextField(T("quick.proteinG"), value: $protein, format: .number).keyboardType(.numberPad)
                    Button(T("quick.add")) {
                        add(name: name.isEmpty ? T("quick.defaultName") : name, kcal: kcal ?? 0, protein: protein ?? 0)
                    }
                    .disabled((kcal ?? 0) <= 0)
                }
            }
            .navigationTitle(T("quick.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .presentationDetents(ScreenshotSupport.foodSearch == nil ? [.medium, .large] : [.large])
        // Ruhiger, deckender Hintergrund statt durchscheinendem Glas (Gegenprüfung 3).
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
    }

    private func add(name: String, kcal: Double, protein: Double) {
        insert(Meal(name: name, kcal: kcal, protein: protein))
    }

    private func insert(_ meal: Meal) {
        context.insert(meal)
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        dismiss()
    }
}
