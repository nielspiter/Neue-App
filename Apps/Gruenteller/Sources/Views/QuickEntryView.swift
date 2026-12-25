import SwiftUI
import SwiftData
import PhotoCore

/// Mahlzeit ohne Foto eintragen: in einem Satz beschreiben oder in der Tabelle suchen.
/// Rechnet nur mit der Tabelle auf dem Gerät, schickt nichts weg und kostet keine Auswertung.
struct QuickEntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges

    @State private var sentence = ""
    @State private var query = ""
    @State private var picks: [String: Double] = [:]
    @State private var order: [String] = []
    @State private var fromSentence: Set<String> = []
    @State private var when = AppClock.now
    @Query(sort: \Plate.date, order: .reverse) private var history: [Plate]

    /// Zuletzt gegessene Teller, je Name nur einmal: mit einem Tipp noch einmal eintragen.
    private var recent: [Plate] {
        var seen = Set<String>()
        return history.filter { seen.insert($0.name.lowercased()).inserted }.prefix(6).map { $0 }
    }

    /// Nur für Bildschirmfotos: ein Beispielsatz, damit die Liste schon gefüllt ist.
    var prefill: String = ""

    private var targets: NutrientTargets { targetsStore.current }
    private var picked: [(QuickFood, Double)] {
        order.compactMap { id in QuickFoods.food(id).map { ($0, picks[id] ?? 1) } }
    }
    private var total: NutrientAmounts { QuickFoods.total(picked) }
    private var results: [QuickFood] {
        Array(QuickFoods.search(query).filter { picks[$0.id] == nil }.prefix(query.isEmpty ? 6 : 12))
    }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    if !recent.isEmpty && order.isEmpty {
                        Section {
                            ForEach(recent) { plate in
                                Button {
                                    again(plate)
                                } label: {
                                    HStack(spacing: 12) {
                                        PlateThumb(plate: plate, size: 36)
                                        Text(plate.name).foregroundStyle(Gruen.ink).multilineTextAlignment(.leading)
                                        Spacer(minLength: 8)
                                        Image(systemName: "plus").foregroundStyle(Gruen.ink).accessibilityHidden(true)
                                    }
                                    .contentShape(Rectangle())
                                }
                            }
                        } header: {
                            Text(T("quick.recent"))
                        } footer: {
                            Text(T("quick.recent.footer"))
                        }
                    }
                    Section {
                        DatePicker(T("quick.when"), selection: $when, in: ...AppClock.now)
                    }
                    Section {
                        TextField(T("quick.sentence.ph"), text: $sentence, axis: .vertical)
                            .lineLimit(2...4)
                            .onChange(of: sentence) { _, text in applySentence(text) }
                    } header: {
                        Text(T("quick.sentence"))
                    } footer: {
                        Text(T("quick.sentence.footer"))
                    }

                    Section {
                        TextField(T("quick.search.ph"), text: $query)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        ForEach(results) { food in
                            Button {
                                add(food.id, manual: true)
                            } label: {
                                HStack(spacing: 12) {
                                    RowText(title: food.title, detail: food.portion)
                                    Spacer(minLength: 8)
                                    Image(systemName: "plus").foregroundStyle(Gruen.ink).accessibilityHidden(true)
                                }
                                .contentShape(Rectangle())
                            }
                        }
                    } header: {
                        Text(T("quick.search"))
                    }

                    if !order.isEmpty {
                        Section {
                            ForEach(order, id: \.self) { id in
                                if let food = QuickFoods.food(id) { pickedRow(food) }
                            }
                            .onDelete { offsets in
                                for index in offsets {
                                    picks[order[index]] = nil
                                    fromSentence.remove(order[index])
                                }
                                order.remove(atOffsets: offsets)
                            }
                        } header: {
                            Text(T("quick.picked"))
                        }

                        Section {
                            ForEach(Nutrient.allCases) { nutrient in
                                let level = NutrientInsight.level(for: total[nutrient] / max(targets.daily[nutrient], 0.0001))
                                HStack(spacing: 12) {
                                    MiniPlate(nutrient: nutrient, level: level.fill, size: 30)
                                    Text(nutrient.title).foregroundStyle(Gruen.ink)
                                    Spacer(minLength: 8)
                                    Text(T("level.\(level.rawValue)")).foregroundStyle(Gruen.mute)
                                }
                                .accessibilityElement(children: .combine)
                            }
                        } header: {
                            Text(T("quick.result"))
                        } footer: {
                            Text(T("quick.source"))
                        }
                    }
                }
                .listRowBackground(Gruen.soft)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden)
            .background(Gruen.page.ignoresSafeArea())
            .onAppear {
                if !prefill.isEmpty && sentence.isEmpty { sentence = prefill }
            }
            .navigationTitle(T("quick.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("quick.save"), action: save).disabled(order.isEmpty)
                }
            }
        }
    }

    private func pickedRow(_ food: QuickFood) -> some View {
        let amount = picks[food.id] ?? 1
        return Stepper(value: Binding(get: { amount }, set: { picks[food.id] = $0 }), in: 0.5...4, step: 0.5) {
            RowText(title: food.title, detail: T("quick.portions", amount.formatted(.number.precision(.fractionLength(0...1))), food.portion))
        }
    }

    private func add(_ id: String, manual: Bool) {
        guard picks[id] == nil else { return }
        picks[id] = 1
        order.append(id)
        if manual { query = "" } else { fromSentence.insert(id) }
        Haptics.tap()
    }

    /// Hält die Liste passend zum Satz: neue Treffer kommen dazu, gelöschte Wörter nehmen ihren Eintrag wieder heraus.
    private func applySentence(_ text: String) {
        let matched = Set(QuickFoods.match(text).map(\.id))
        for id in fromSentence where !matched.contains(id) {
            picks[id] = nil
            order.removeAll { $0 == id }
            fromSentence.remove(id)
        }
        for food in QuickFoods.match(text) where picks[food.id] == nil {
            add(food.id, manual: false)
        }
    }

    /// Gleichen Teller noch einmal, ohne neue Auswertung (zum gewählten Zeitpunkt).
    private func again(_ plate: Plate) {
        context.insert(Plate(date: when, name: plate.name, amounts: plate.amounts, confidence: plate.confidence,
                             veganStatus: plate.veganStatus, photo: plate.photo, swaps: plate.swaps,
                             plantNames: plate.plantNames, source: plate.source))
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, targets: targets)
        dismiss()
    }

    private func save() {
        let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? picked.map { $0.0.title }.formatted(.list(type: .and)) : trimmed
        context.insert(Plate(
            date: when, name: name, amounts: total, confidence: "medium", veganStatus: "vegan",
            plantNames: picked.filter { $0.0.isPlant }.map { $0.0.title }, source: "table"
        ))
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, targets: targets)
        dismiss()
    }
}
