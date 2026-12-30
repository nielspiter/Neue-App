import SwiftUI
import SwiftData
import PhotoCore

/// Am Foto-Ergebnis eine nicht erkannte Zutat aus der Tabelle wählen. Rechnet auf dem Gerät und kostet keine Auswertung.
struct AddFoodView: View {
    @Environment(\.dismiss) private var dismiss
    let added: [AddedFood]
    let extras: Set<PlateExtra>
    let onAdd: (QuickFood) -> Void

    @State private var query = ""

    private var results: [QuickFood] { AddedFood.offers(query, added: added, extras: extras) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField(T("quick.search.ph"), text: $query)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    ForEach(results) { food in
                        Button {
                            Haptics.tap()
                            onAdd(food)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                RowText(title: food.title, detail: food.portion)
                                Spacer(minLength: 8)
                                Image(systemName: "plus").foregroundStyle(Gruen.ink).accessibilityHidden(true)
                            }
                            .contentShape(Rectangle())
                        }
                    }
                } footer: {
                    Text(results.isEmpty ? T("result.item.add.none", query) : T("quick.source"))
                }
                .listRowBackground(Gruen.row)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden)
            .background(Gruen.ground.ignoresSafeArea())
            .closingHeader(T("result.item.add"), top: 20) { dismiss() }
        }
    }
}

/// Gibt es etwas, das beim Schließen verloren ginge?
enum QuickDraft {
    static func hasContent(sentence: String, prefill: String = "", picked: Int) -> Bool {
        let text = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        return picked > 0 || (!text.isEmpty && sentence != prefill)
    }
}

/// Mahlzeit ohne Foto eintragen: in einem Satz beschreiben oder in der Tabelle suchen.
/// Rechnet nur mit der Tabelle auf dem Gerät, schickt nichts weg und kostet keine Auswertung.
struct QuickEntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges

    @State private var sentence = ""
    @State private var query = ""
    @State private var picks: [String: Double] = [:]
    @State private var order: [String] = []
    @State private var fromSentence: Set<String> = []
    @State private var reading = SentenceReading()
    /// Antwort auf „War das vegan?“; ohne Antwort wird der Teller als „bitte prüfen“ gesichert.
    @State private var isVegan = false
    @State private var when = AppClock.now
    @State private var saveFailed = false
    @State private var askDiscard = false
    /// Ein zweiter Tipp während des Schließens darf nichts doppelt eintragen.
    @State private var isKept = false
    @Query(sort: \Plate.date, order: .reverse) private var history: [Plate]
    @Query private var logs: [SupplementLog]

    /// Der Entwurf hat noch keinen gespeicherten Teller; die Kennung steht nur für „ohne Foto“.
    private static let draftID = UUID()

    /// Zuletzt gegessene Teller, je Name nur einmal: mit einem Tipp noch einmal eintragen.
    private var recent: [Plate] {
        var seen = Set<String>()
        return history.filter { seen.insert($0.name.lowercased()).inserted }.prefix(6).map { $0 }
    }

    /// Nur für Bildschirmfotos: ein Beispielsatz, damit die Liste schon gefüllt ist.
    var prefill: String = ""

    private var targets: NutrientTargets { targetsStore.current }
    private var hasDraft: Bool { QuickDraft.hasContent(sentence: sentence, prefill: prefill, picked: order.count) }
    private var picked: [(QuickFood, Double)] {
        order.compactMap { id in QuickFoods.food(id).map { ($0, picks[id] ?? 1) } }
    }
    private var total: NutrientAmounts { QuickFoods.total(picked) }
    private var results: [QuickFood] {
        Array(QuickFoods.search(query).filter { picks[$0.id] == nil }.prefix(query.isEmpty ? 4 : 12))
    }

    /// Heute schon Abgehaktes gilt auch hier als gedeckt, damit der Teller nicht nach B12 fragt.
    private var day: DayCover { WeekPlate.day(when, plates: history, logs: logs, targets: targets) }
    private var covered: Set<Nutrient> { day.covered }
    private var seaweed: Bool { order.contains("seaweed") }
    private var insights: [NutrientInsight] {
        day.applied(to: NutrientInsight.make(total: total, items: [], portion: 1, extras: [], confidence: "medium", targets: targets, seaweed: seaweed))
    }

    var body: some View {
        NavigationStack {
            List {
                sentenceSection
                if order.isEmpty {
                    if recent.isEmpty { exampleSection } else { recentSection }
                } else {
                    plateSection
                    pickedSection
                }
                searchSection
            }
            .scrollDismissesKeyboard(.interactively)
            .contentMargins(.bottom, order.isEmpty ? 0 : Gruen.tail, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .background(Gruen.ground.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !order.isEmpty {
                    BottomBar(ground: Gruen.ground) {
                        Button(T("result.save"), action: save).buttonStyle(PlateButtonStyle())
                    }
                }
            }
            .onAppear {
                if !prefill.isEmpty && sentence.isEmpty { sentence = prefill }
            }
            .closingHeader(T("quick.title"), top: 20) {
                if hasDraft { askDiscard = true } else { dismiss() }
            }
        }
        .interactiveDismissDisabled(hasDraft)
        .confirmationDialog(T("draft.title"), isPresented: $askDiscard, titleVisibility: .visible) {
            Button(T("draft.discard"), role: .destructive) { dismiss() }
            Button(T("draft.keep"), role: .cancel) {}
        }
        .saveAlert($saveFailed)
    }

    // MARK: Abschnitte

    private var sentenceSection: some View {
        Section {
            TextField(T("quick.sentence.ph"), text: $sentence, axis: .vertical)
                .lineLimit(2...4)
                .onChange(of: sentence) { _, text in applySentence(text) }
            DatePicker(T("quick.when"), selection: $when, in: ...AppClock.now)
            if !reading.animals.isEmpty {
                Toggle(isOn: $isVegan) {
                    RowText(title: T("quick.vegan.ask", reading.animals.joined(separator: ", ")), detail: T("quick.vegan.ask.d"))
                }
                .tint(Gruen.switchOn)
            }
        } header: {
            Text(T("quick.sentence"))
        } footer: {
            if !reading.unknown.isEmpty {
                Text(T("quick.unknown", reading.unknown.joined(separator: ", ")))
            } else if order.isEmpty {
                Text(T("quick.sentence.footer"))
            }
        }
        .listRowBackground(Gruen.row)
    }

    /// Noch nie etwas gegessen gemeldet: der blasse Beispielteller, wie er sich gleich füllt.
    private var exampleSection: some View {
        Section {
            SamplePlate.pale(radius: 92)
                .frame(maxWidth: .infinity)
                .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 8, trailing: 0))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        }
    }

    private var recentSection: some View {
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
        .listRowBackground(Gruen.row)
    }

    /// Der Teller füllt sich, während man schreibt: zuerst die Aussage, dann die sechs Felder.
    private var plateSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 14) {
                PartTitle(PlateStory.result(insights, covered: covered))
                mealPlate
                ForEach(CareNotes.meal(total, seaweed: seaweed, targets: targets, day: day), id: \.self) { NoteCard($0) }
            }
            // Luft nach oben: Die runde Ecke des Listenfelds schnitt sonst den ersten Buchstaben an („Viel“).
            .listRowInsets(EdgeInsets(top: 16, leading: 2, bottom: 0, trailing: 2))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
    }

    /// Je Feld die Zutat, die am meisten beiträgt, nebeneinander nie zweimal dieselbe.
    private var motifs: [Nutrient: FieldMotif] { FieldMotif.plate(picked, covered: covered) }

    @ViewBuilder
    private var mealPlate: some View {
        let insights = self.insights
        let fields = PlateFill.plate(Self.draftID, insights: insights, covered: covered, hasPhoto: false)
        let words = fields.mapValues(\.word)
        if typeSize.isAccessibilitySize {
            NutrientList(levels: fields.mapValues(\.level), words: words, order: Nutrient.plateOrder)
        } else {
            let gap = PlateStory.gap(insights, covered: covered)
            NamedPlate(plate: PlateView(radius: 104, fields: fields, motifs: motifs, plus: gap.map { [$0] } ?? [], plusRadius: 14,
                                        words: words),
                       words: words, nameFont: .subheadline.weight(.semibold))
        }
    }

    private var pickedSection: some View {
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
        } footer: {
            Text(T("quick.source"))
        }
        .listRowBackground(Gruen.row)
    }

    private var searchSection: some View {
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
        .listRowBackground(Gruen.row)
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
        let next = QuickFoods.read(text)
        if next.animals != reading.animals { isVegan = false }
        reading = next
        let matched = Set(next.foods.map(\.id))
        for id in fromSentence where !matched.contains(id) {
            picks[id] = nil
            order.removeAll { $0 == id }
            fromSentence.remove(id)
        }
        for food in next.foods where picks[food.id] == nil {
            add(food.id, manual: false)
        }
    }

    /// Gleichen Teller noch einmal, ohne neue Auswertung (zum gewählten Zeitpunkt).
    private func again(_ plate: Plate) {
        guard !isKept else { return }
        context.insert(plate.copy(date: when))
        guard context.keep(tells: false) else { saveFailed = true; return }
        isKept = true
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, targets: targets)
        dismiss()
    }

    private func save() {
        guard !isKept else { return }
        let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? picked.map { $0.0.title }.formatted(.list(type: .and)) : trimmed
        context.insert(Plate(
            date: when, name: name, amounts: total, confidence: "medium", veganStatus: reading.animals.isEmpty || isVegan ? "own" : "unsure",
            plantNames: picked.filter { $0.0.isPlant }.map { $0.0.title }, source: "table", b12Confirmed: total.b12 > 0, seaweed: seaweed
        ))
        guard context.keep(tells: false) else { saveFailed = true; return }
        isKept = true
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, targets: targets)
        dismiss()
    }
}
