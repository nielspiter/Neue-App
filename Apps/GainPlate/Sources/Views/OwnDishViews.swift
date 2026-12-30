import SwiftUI
import SwiftData
import PhotoCore

extension OwnDish {
    var displaySymbol: String { symbol.isEmpty ? "fork.knife" : symbol }

    /// „1 von 4 Portionen · 575 kcal · 30 g Eiweiß“ bzw. mit Gewicht nach dem Kochen „je 100 g …“.
    var libraryDetail: String {
        let p = perPortion
        return T("lib7.dish.detail", "\(portions)", p.kcal.whole, p.protein.whole)
    }

    var libraryNote: String {
        cookedGrams > 0 ? T("lib7.dish.note.cooked", cookedGrams.whole) : ""
    }
}

/// Symbole zur Auswahl für ein Gericht (nur Erkennung in der Liste).
enum DishSymbols {
    static let all = ["fork.knife", "frying.pan", "takeoutbag.and.cup.and.straw", "cup.and.saucer", "mug",
                      "birthday.cake", "carrot", "fish", "leaf", "flame"]
}

/// Gericht anlegen oder ändern: Zutaten aus Suche, Strichcode, eigenen Lebensmitteln, anderen Gerichten (verschachtelt),
/// schon Eingetragenem oder eigenen Zahlen; Zutaten verschieben und Menge ändern; Gewicht nach dem Kochen.
struct OwnDishEditor: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme

    /// Vorhandenes Gericht (ändern) oder nil (neu).
    let dish: OwnDish?

    @State private var name: String
    @State private var portions: Int
    @State private var items: [MealItem]
    @State private var cookedGrams: Double?
    @State private var symbol: String
    @State private var link: String
    @State private var manualName = ""
    @State private var manualGrams: Double?
    @State private var manualKcal: Double?
    @State private var manualProtein: Double?
    @State private var manualCarbs: Double?
    @State private var manualFat: Double?
    @State private var confirmDelete = false
    /// F8: „Verträglich“ (E-08), „Quelle hinzufügen (Link)“ (79) und „Als Datei teilen“ (76b).
    @State private var tolerable: Bool
    @State private var showsLinkField: Bool
    @State private var sharing = false
    /// Zubereitungsschritte (P3 Nr. 16), mit eigener Kennung je Zeile, damit Ziehen und Löschen die richtige trifft.
    @State private var steps: [StepDraft]
    /// Stand beim Öffnen; weicht die Eingabe davon ab, fragt „Abbrechen“ nach.
    @State private var start: String?

    struct StepDraft: Identifiable, Equatable {
        let id = UUID()
        var text: String
    }

    init(dish: OwnDish? = nil, prefill: [MealItem] = [], prefillName: String = "") {
        self.dish = dish
        _name = State(initialValue: dish?.name ?? prefillName)
        _portions = State(initialValue: dish?.portions ?? (prefill.isEmpty ? 2 : 1))
        _items = State(initialValue: dish?.items ?? prefill)
        _cookedGrams = State(initialValue: (dish?.cookedGrams ?? 0) > 0 ? dish?.cookedGrams : nil)
        _symbol = State(initialValue: dish?.symbol ?? "")
        _link = State(initialValue: dish?.link ?? "")
        _tolerable = State(initialValue: dish?.tolerable ?? false)
        _showsLinkField = State(initialValue: !(dish?.link ?? "").isEmpty)
        _steps = State(initialValue: (dish?.steps ?? []).map { StepDraft(text: $0) })
    }

    private var entered: String {
        let texts: [String] = [name, symbol, link, "\(portions)", "\(tolerable)", manualName]
        let numbers: [Double] = [cookedGrams ?? -1, manualGrams ?? -1, manualKcal ?? -1, manualProtein ?? -1, manualCarbs ?? -1, manualFat ?? -1]
        let parts: [String] = items.map { "\($0.name) \($0.grams)" }
        return (texts + numbers.map { "\($0)" } + parts + steps.map(\.text)).joined(separator: "|")
    }
    private var hasChanges: Bool { start != nil && start != entered }

    private var total: Nutrients { OwnDishMath.total(items) }
    private var portion: Nutrients { OwnDishMath.portion(items, portions: portions) }
    private var rawGrams: Double { items.reduce(0) { $0 + max($1.grams, 0) } }
    private var finalGrams: Double { (cookedGrams ?? 0) > 0 ? (cookedGrams ?? 0) : rawGrams }

    private var legacyForm: some View {
        ScrollViewReader { proxy in
        Form {
            Section {
                TextField(T("dish.name"), text: $name)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(DishSymbols.all, id: \.self) { s in
                            let chosen = (symbol.isEmpty ? "fork.knife" : symbol) == s
                            Button {
                                symbol = s
                                Haptics.tick()
                            } label: {
                                Image(systemName: s)
                                    .font(.body)
                                    .frame(width: 40, height: 40)
                                    .foregroundStyle(chosen ? theme.onAccent : Color.primary)
                                    .background(chosen ? theme.accent : Color(uiColor: .tertiarySystemFill), in: Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(chosen ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 2)
                }
            } footer: {
                Text(T("lib7.dish.purpose"))
            }
            Section {
                if items.isEmpty {
                    Text(T("dish.noItems")).foregroundStyle(Color.surfaceSecondary)
                }
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                            Text(T("log.macros", item.kcal.whole, item.protein.whole, item.fat.whole, item.carbs.whole))
                                .font(.caption.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        }
                        Spacer()
                        if item.grams > 0 {
                            TextField("g", value: gramsBinding(index), format: .number.precision(.fractionLength(0)))
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 64)
                                .monospacedDigit()
                            Text("g").foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                }
                .onDelete { items.remove(atOffsets: $0) }
                // Reihenfolge direkt in der Liste: gedrückt halten und ziehen (83, kein eigener „Ordnen“-Weg).
                .onMove { items = FavoriteOrder.reordered(items, from: $0, to: $1) }
            } header: {
                Text(T("dish.items"))
            } footer: {
                if items.count > 1 {
                    Text(T("own4.ger.reorder"))
                } else if !items.isEmpty {
                    Text(T("lib7.dish.items.footer"))
                }
            }
            Section {
                NavigationLink {
                    IngredientPicker(excluding: dish) { item in
                        items.append(item)
                        Haptics.tick()
                    }
                } label: {
                    Label(T("lib7.dish.fromLibrary"), systemImage: "books.vertical")
                }
            } footer: {
                Text(T("lib7.dish.fromLibrary.footer"))
            }
            FoodLookupSection { product, amount in
                items.append(product.item(amount: amount))
                Haptics.tick()
            }
            Section {
                TextField(T("dish.manual.name"), text: $manualName)
                TextField(T("dish.manual.grams"), value: $manualGrams, format: .number).keyboardType(.decimalPad)
                TextField(T("dish.manual.kcal100"), value: $manualKcal, format: .number).keyboardType(.decimalPad)
                TextField(T("dish.manual.protein100"), value: $manualProtein, format: .number).keyboardType(.decimalPad)
                TextField(T("lib7.dish.manual.carbs100"), value: $manualCarbs, format: .number).keyboardType(.decimalPad)
                TextField(T("lib7.dish.manual.fat100"), value: $manualFat, format: .number).keyboardType(.decimalPad)
                Button(T("dish.manual.add")) {
                    items.append(OwnDishMath.item(name: manualName.isEmpty ? T("dish.manual.defaultName") : manualName,
                                                  grams: manualGrams ?? 0, kcal100: manualKcal ?? 0, protein100: manualProtein ?? 0,
                                                  carbs100: manualCarbs ?? 0, fat100: manualFat ?? 0))
                    manualName = ""; manualGrams = nil; manualKcal = nil; manualProtein = nil; manualCarbs = nil; manualFat = nil
                    Haptics.tick()
                }
                .disabled((manualGrams ?? 0) <= 0 || (manualKcal ?? 0) <= 0)
            } header: {
                Text(T("dish.manual"))
            }
            // `PL-GER#Portionen`: Portionen und „Fertiges Gesamtgewicht“ direkt bei der Portionsausbeute (78).
            Section {
                Stepper(value: $portions, in: 1...24) {
                    LabeledContent(T("dish.portions"), value: "\(portions)")
                }
                HStack {
                    Text(T("own4.ger.cooked"))
                    Spacer()
                    TextField(T("lib7.dish.cooked.placeholder"), value: $cookedGrams, format: .number.precision(.fractionLength(0)))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 90)
                    Text("g").foregroundStyle(Color.surfaceSecondary)
                }
                if rawGrams > 0 {
                    LabeledContent(T("lib7.dish.raw"), value: "\(rawGrams.whole) g")
                }
                if finalGrams > 0 {
                    LabeledContent(T("lib7.dish.portionWeight"), value: "\((finalGrams / Double(portions)).whole) g")
                }
            } header: {
                Text(T("own4.ger.portions"))
            } footer: {
                Text(T("lib7.dish.cooked.footer"))
            }
            .id("portions")
            if !items.isEmpty {
                Section {
                    LabeledContent(T("dish.total"), value: "\(total.kcal.whole) kcal · \(total.protein.whole) g")
                    LabeledContent(T("dish.perPortion"), value: "\(portion.kcal.whole) kcal · \(portion.protein.whole) g")
                    if finalGrams > 0 {
                        let f = 100 / finalGrams
                        LabeledContent(T("lib7.dish.per100cooked"), value: "\((total.kcal * f).whole) kcal · \((total.protein * f).whole) g")
                    }
                } footer: {
                    Text(T("dish.footer"))
                }
                .monospacedDigit()
            }
            stepsSection
            // `PL-GER#Quelle`: „Quelle hinzufügen (Link)“ merkt nur den Link (79); Zutaten liest GainPlate nicht daraus.
            Section {
                if showsLinkField {
                    TextField(T("lib7.dish.link"), text: $link)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    if let url = URL(string: link.trimmingCharacters(in: .whitespaces)), url.scheme?.hasPrefix("http") == true {
                        Link(destination: url) { Label(T("lib7.dish.link.open"), systemImage: "safari") }
                    }
                } else {
                    Button {
                        showsLinkField = true
                    } label: {
                        Label(T("own4.ger.addLink"), systemImage: "link")
                    }
                }
            } header: {
                Text(T("own4.ger.source"))
            } footer: {
                Text(T("own4.ger.addLink.d"))
            }
            Section {
                Toggle(T("own4.eig.tolerable"), isOn: $tolerable)
            } footer: {
                Text(T("own4.eig.tolerable.d"))
            }
            if let dish {
                Section {
                    Button {
                        EntryService(context: context).duplicateOwnDish(dish, copyName: T("lib7.copyName", dish.name))
                        Haptics.success()
                        dismiss()
                    } label: {
                        Label(T("lib7.duplicate"), systemImage: "plus.square.on.square")
                    }
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        Label(T("common.delete"), systemImage: "trash")
                    }
                }
            }
        }
        .onAppear {
            // Nur Bildschirmfotos (`-scrollTo steps`): gleich bei der Zubereitung.
            guard ScreenshotSupport.scrollTarget == "steps" else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { proxy.scrollTo("steps", anchor: .top) }
        }
        }
    }

    /// GP-0047 (D217): neue Oberfläche mit Stufe 2 zeigt das Karten-Formular, sonst bleibt das alte Formular.
    private var useNewForm: Bool { OwnFormRules.usesNewForm() }

    var body: some View {
        Group {
            if useNewForm { newForm } else { legacyForm }
        }
        .navigationTitle(dish == nil ? (useNewForm ? T("gp47.dish.title") : T("dish.new")) : T("lib7.dish.edit"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !useNewForm {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }.disabled(items.isEmpty)
                }
            }
            if dish != nil {
                ToolbarItem(placement: .secondaryAction) {
                    // Menü „Als Datei teilen“ (76b) mit Vorschau; geteilt wird der gespeicherte Stand.
                    Button { sharing = true } label: {
                        Label(T("own4.share.menu"), systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .keepsDraft(hasChanges, isPage: true)
        .sheet(isPresented: $sharing) {
            if let dish { OwnShareSheet(object: .dish(dish)) }
        }
        .onAppear {
            if start == nil { start = entered }
            if ScreenshotSupport.opensShare, dish != nil, !sharing {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { sharing = true }
            }
        }
        .confirmationDialog(T("lib7.dish.deleteAsk"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive) {
                let service = EntryService(context: context)
                if let dish { service.remove(dish) }
                service.save()
                dismiss()
            }
        }
    }

    // MARK: Neue Oberfläche (GP-0047, D217)

    /// Karten statt Liste, Zahlenfelder mit Einheit, Hauptknopf unten. Gleiche Felder, Prüfungen und Speicherung wie das alte Formular.
    private var newForm: some View {
        let style = SurfaceStyle.current
        return ScrollViewReader { proxy in
        Form {
            Section {
                TextField(T("dish.name"), text: $name).frame(minHeight: 44)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(DishSymbols.all, id: \.self) { s in
                            let chosen = (symbol.isEmpty ? "fork.knife" : symbol) == s
                            Button {
                                symbol = s
                                Haptics.tick()
                            } label: {
                                Image(systemName: s)
                                    .font(.body)
                                    .frame(width: 44, height: 44)
                                    .foregroundStyle(chosen ? style.primaryButtonText.color : style.primaryText.color)
                                    .background(chosen ? style.primaryButtonFill.color : style.cardBorder.color, in: Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(s)
                            .accessibilityAddTraits(chosen ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 2)
                }
            } header: {
                Text(T("gp47.dish.header"))
            } footer: {
                Text(T("lib7.dish.purpose"))
            }
            .newFormCard()
            Section {
                if items.isEmpty {
                    Text(T("dish.noItems")).foregroundStyle(Color.surfaceSecondary)
                }
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                            Text(T("log.macros", item.kcal.whole, item.protein.whole, item.fat.whole, item.carbs.whole))
                                .font(.caption.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        }
                        Spacer()
                        if item.grams > 0 {
                            TextField("g", value: gramsBinding(index), format: .number.precision(.fractionLength(0)))
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 64, height: 44)
                                .monospacedDigit()
                                .accessibilityLabel("\(item.name), g")
                            Text("g").foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    .frame(minHeight: 44)
                }
                .onDelete { items.remove(atOffsets: $0) }
                .onMove { items = FavoriteOrder.reordered(items, from: $0, to: $1) }
            } header: {
                Text(T("dish.items"))
            } footer: {
                if items.count > 1 {
                    Text(T("own4.ger.reorder"))
                } else if !items.isEmpty {
                    Text(T("lib7.dish.items.footer"))
                }
            }
            .newFormCard()
            Section {
                NavigationLink {
                    IngredientPicker(excluding: dish) { item in
                        items.append(item)
                        Haptics.tick()
                    }
                } label: {
                    Label(T("lib7.dish.fromLibrary"), systemImage: "books.vertical")
                        .frame(minHeight: 44, alignment: .leading)
                }
            } footer: {
                Text(T("lib7.dish.fromLibrary.footer"))
            }
            .newFormCard()
            FoodLookupSection { product, amount in
                items.append(product.item(amount: amount))
                Haptics.tick()
            }
            .newFormCard()
            Section {
                TextField(T("dish.manual.name"), text: $manualName).frame(minHeight: 44)
                NewUnitField(title: T("gp47.dish.manual.amount"), value: $manualGrams, unit: "g")
                NewUnitField(title: T("gp47.dish.manual.kcal"), value: $manualKcal, unit: "kcal / 100 g")
                NewUnitField(title: T("macro.protein"), value: $manualProtein, unit: "g / 100 g")
                NewUnitField(title: T("macro.carbs"), value: $manualCarbs, unit: "g / 100 g")
                NewUnitField(title: T("macro.fat"), value: $manualFat, unit: "g / 100 g")
                Button {
                    addManualItem()
                } label: {
                    Text(T("dish.manual.add")).frame(maxWidth: .infinity, minHeight: 44)
                }
                .disabled(!OwnFormRules.canAddManualItem(grams: manualGrams, kcal100: manualKcal))
            } header: {
                Text(T("dish.manual"))
            } footer: {
                Text(T("gp47.dish.manual.optional"))
            }
            .newFormCard()
            Section {
                Stepper(value: $portions, in: OwnFormRules.portionRange) {
                    LabeledContent(T("dish.portions"), value: "\(portions)")
                }
                .frame(minHeight: 44)
                NewUnitField(title: T("own4.ger.cooked"), value: $cookedGrams, unit: "g", decimals: 0...0, decimalKeyboard: false)
                if rawGrams > 0 {
                    LabeledContent(T("lib7.dish.raw"), value: "\(rawGrams.whole) g")
                }
                if finalGrams > 0 {
                    LabeledContent(T("lib7.dish.portionWeight"), value: "\((finalGrams / Double(portions)).whole) g")
                }
            } header: {
                Text(T("own4.ger.portions"))
            } footer: {
                Text(T("lib7.dish.cooked.footer"))
            }
            .newFormCard()
            if !items.isEmpty {
                Section {
                    LabeledContent(T("dish.total"), value: "\(total.kcal.whole) kcal · \(total.protein.whole) g")
                    LabeledContent(T("dish.perPortion"), value: "\(portion.kcal.whole) kcal · \(portion.protein.whole) g")
                    if finalGrams > 0 {
                        let f = 100 / finalGrams
                        LabeledContent(T("lib7.dish.per100cooked"), value: "\((total.kcal * f).whole) kcal · \((total.protein * f).whole) g")
                    }
                } footer: {
                    Text(T("dish.footer"))
                }
                .monospacedDigit()
                .newFormCard()
            }
            stepsSection
                .newFormCard()
            Section {
                if showsLinkField {
                    TextField(T("lib7.dish.link"), text: $link)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .frame(minHeight: 44)
                    if let url = URL(string: link.trimmingCharacters(in: .whitespaces)), url.scheme?.hasPrefix("http") == true {
                        Link(destination: url) { Label(T("lib7.dish.link.open"), systemImage: "safari") }
                    }
                } else {
                    Button {
                        showsLinkField = true
                    } label: {
                        Label(T("own4.ger.addLink"), systemImage: "link")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                }
            } header: {
                Text(T("own4.ger.source"))
            } footer: {
                Text(T("own4.ger.addLink.d"))
            }
            .newFormCard()
            Section {
                Toggle(T("own4.eig.tolerable"), isOn: $tolerable).frame(minHeight: 44)
            } footer: {
                Text(T("own4.eig.tolerable.d"))
            }
            .newFormCard()
            if let dish {
                Section {
                    Button {
                        EntryService(context: context).duplicateOwnDish(dish, copyName: T("lib7.copyName", dish.name))
                        Haptics.success()
                        dismiss()
                    } label: {
                        Label(T("lib7.duplicate"), systemImage: "plus.square.on.square")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        Label(T("common.delete"), systemImage: "trash")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                }
                .newFormCard()
            }
        }
        .newFormPage()
        .safeAreaInset(edge: .bottom) {
            NewFormMainButton(title: T("common.save"), enabled: OwnFormRules.canSaveDish(itemCount: items.count),
                              hint: OwnFormRules.dishHintKey(OwnFormRules.dishIssue(itemCount: items.count)).map { T($0) },
                              action: save)
        }
        .tint(style.primaryButtonFill.color)
        .onAppear {
            guard ScreenshotSupport.scrollTarget == "steps" else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { proxy.scrollTo("steps", anchor: .top) }
        }
        }
    }

    private func addManualItem() {
        items.append(OwnDishMath.item(name: manualName.isEmpty ? T("dish.manual.defaultName") : manualName,
                                      grams: manualGrams ?? 0, kcal100: manualKcal ?? 0, protein100: manualProtein ?? 0,
                                      carbs100: manualCarbs ?? 0, fat100: manualFat ?? 0))
        manualName = ""; manualGrams = nil; manualKcal = nil; manualProtein = nil; manualCarbs = nil; manualFat = nil
        Haptics.tick()
    }

    /// Zubereitung (P3 Nr. 16): Schritte frei schreiben, gedrückt halten und ziehen zum Sortieren, wischen zum Löschen.
    /// Für VoiceOver und alle ohne Ziehen gibt es je Schritt „nach oben“ und „nach unten“ als Aktion.
    private var stepsSection: some View {
        Section {
            ForEach($steps) { $step in
                let number: Int = (steps.firstIndex { $0.id == step.id } ?? 0) + 1
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(number).")
                        .monospacedDigit()
                        .foregroundStyle(Color.surfaceSecondary)
                    TextField(T("p3.steps.placeholder"), text: $step.text, axis: .vertical)
                        .lineLimit(1...6)
                }
                .accessibilityElement(children: .contain)
                .accessibilityAction(named: T("p3.steps.up")) { moveStep(step.id, by: -1) }
                .accessibilityAction(named: T("p3.steps.down")) { moveStep(step.id, by: 1) }
            }
            .onDelete { steps.remove(atOffsets: $0) }
            .onMove { steps = FavoriteOrder.reordered(steps, from: $0, to: $1) }
            if steps.count < OwnDishSteps.maxCount {
                Button {
                    steps.append(StepDraft(text: ""))
                    Haptics.tick()
                } label: {
                    Label(T("p3.steps.add"), systemImage: "plus")
                }
            }
        } header: {
            Text(T("p3.steps.title"))
        } footer: {
            Text(steps.count > 1 ? T("p3.steps.reorder") : T("p3.steps.footer"))
        }
        .id("steps")
    }

    private func moveStep(_ id: UUID, by offset: Int) {
        guard let index = steps.firstIndex(where: { $0.id == id }) else { return }
        let target: Int = index + offset
        guard steps.indices.contains(target) else { return }
        steps.swapAt(index, target)
    }

    /// Menge einer Zutat ändern: Werte gehen anteilig mit (0 oder leer wird ignoriert).
    private func gramsBinding(_ index: Int) -> Binding<Double?> {
        Binding(
            get: { index < items.count ? items[index].grams.rounded() : nil },
            set: { value in
                guard let value, value > 0, index < items.count else { return }
                items[index] = items[index].scaled(toGrams: value)
            }
        )
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? T("dish.defaultName") : trimmed
        EntryService(context: context).saveOwnDish(existing: dish, name: finalName, portions: portions, items: items) { target in
            target.cookedGrams = max(cookedGrams ?? 0, 0)
            target.symbol = symbol
            target.link = link.trimmingCharacters(in: .whitespacesAndNewlines)
            target.tolerable = tolerable
            target.steps = steps.map(\.text)
        }
        Haptics.success()
        dismiss()
    }
}

/// Zutat aus der Bibliothek wählen: eigene Lebensmittel, andere Gerichte (ein Gericht im Gericht) oder schon Eingetragenes.
struct IngredientPicker: View {
    enum Source: String, CaseIterable, Identifiable {
        case foods, dishes, logged
        var id: String { rawValue }
        var title: String {
            switch self {
            case .foods: return T("lib7.part.foods")
            case .dishes: return T("dish.title")
            case .logged: return T("lib7.picker.logged")
            }
        }
    }

    @Environment(\.dismiss) private var dismiss
    @Query(sort: \OwnFood.name) private var foods: [OwnFood]
    @Query(sort: \OwnDish.created, order: .reverse) private var dishes: [OwnDish]
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    /// Das Gericht, das gerade bearbeitet wird: kann nicht seine eigene Zutat sein.
    let excluding: OwnDish?
    let onPick: (MealItem) -> Void

    @State private var source: Source = .foods
    @State private var query = ""
    @State private var amountFood: OwnFood?
    @State private var amountDish: OwnDish?
    @State private var picked = false

    private var shownFoods: [OwnFood] { foods.filter { LibrarySearch.matches($0.displayName, query: query) } }
    private var shownDishes: [OwnDish] {
        dishes.filter { $0.persistentModelID != excluding?.persistentModelID && LibrarySearch.matches($0.name, query: query) }
    }
    /// Schon Eingetragenes mit festen Werten (keine KI-Schätzung, keine Tagessumme), je Name der jüngste.
    private var logged: [Meal] {
        let fixed = meals.filter { !$0.isDaySummary && !$0.isEstimate }
        return LogHistory.recent(names: fixed.map(\.name), dates: fixed.map(\.date), query: query, limit: 40).map { fixed[$0] }
    }

    var body: some View {
        Form {
            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Color.surfaceSecondary)
                    TextField(T("lib7.search.placeholder"), text: $query).autocorrectionDisabled()
                }
                Picker(T("log.lib.part"), selection: $source) {
                    ForEach(Source.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
            } footer: {
                Text(source == .logged ? T("lib7.picker.logged.footer") : T("lib7.picker.footer"))
            }
            Section {
                switch source {
                case .foods:
                    if shownFoods.isEmpty { empty }
                    ForEach(shownFoods) { food in
                        LibraryRow(symbol: "carrot", title: food.displayName, detail: food.per100Text,
                                   onOpen: { amountFood = food }, onAdd: { amountFood = food })
                    }
                case .dishes:
                    if shownDishes.isEmpty { empty }
                    ForEach(shownDishes) { dish in
                        LibraryRow(symbol: dish.displaySymbol, title: dish.name, detail: dish.libraryDetail, note: dish.libraryNote,
                                   onOpen: { amountDish = dish }, onAdd: { amountDish = dish })
                    }
                case .logged:
                    if logged.isEmpty { empty }
                    ForEach(logged) { meal in
                        LoggedMealRow(meal: meal) {
                            onPick(MealItem(name: meal.name, grams: meal.items.reduce(0) { $0 + max($1.grams, 0) },
                                            kcal: meal.kcal, protein: meal.protein, carbs: meal.carbs, fat: meal.fat))
                            dismiss()
                        }
                    }
                }
            }
        }
        .navigationTitle(T("lib7.dish.fromLibrary"))
        .navigationBarTitleDisplayMode(.inline)
        // Erst zurück zum Gericht, wenn die Mengen-Auswahl ganz zu ist.
        .sheet(item: $amountFood, onDismiss: closeIfPicked) { food in
            AmountSheet.food(food, confirmTitle: T("lib7.picker.take")) { grams in
                onPick(food.item(grams: grams))
                picked = true
            }
        }
        .sheet(item: $amountDish, onDismiss: closeIfPicked) { dish in
            AmountSheet.dish(dish, confirmTitle: T("lib7.picker.take")) { grams in
                onPick(dish.ingredient(grams: grams))
                picked = true
            }
        }
    }

    private func closeIfPicked() {
        if picked { dismiss() }
    }

    private var empty: some View {
        Text(T("lib7.search.none")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
    }
}
