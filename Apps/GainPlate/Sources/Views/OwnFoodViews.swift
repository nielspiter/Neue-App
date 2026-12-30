import SwiftUI
import SwiftData
import PhotoCore

/// GP-0010 (D188): Mindesthöhe der Schnellwahl-Knöpfe auf der neuen Oberfläche (Apple-Richtwert 44 pt).
enum QuickPickMetrics {
    static let minHeight: CGFloat = 44
}

/// Knopf für eine Menge in der Mengen-Auswahl („1 Portion“, „100 g“, „Ganzes Gericht“).
struct AmountPreset: Hashable {
    let label: String
    let amount: Double
}

/// Menge wählen für ein eigenes Lebensmittel oder ein Gericht: Gramm eintippen oder Knopf, Werte rechnen sofort mit.
/// Feste Werte (aus eigenen Zahlen, Etikett oder Zutaten), keine Schätzung.
struct AmountSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(BookingDraft.self) private var booking: BookingDraft?
    let title: String
    let unit: String
    let presets: [AmountPreset]
    let footer: String
    let confirmTitle: String
    let values: (Double) -> Nutrients
    let onAdd: (Double) -> Void
    @State private var amount: Double?
    /// D56: Ausgangsmenge für die Plakette am Kopf.
    private let initialAmount: Double

    init(title: String, unit: String, initial: Double, presets: [AmountPreset], footer: String,
         confirmTitle: String = T("quick.add"), values: @escaping (Double) -> Nutrients, onAdd: @escaping (Double) -> Void) {
        self.title = title
        self.unit = unit
        self.presets = presets
        self.footer = footer
        self.confirmTitle = confirmTitle
        self.values = values
        self.onAdd = onAdd
        _amount = State(initialValue: initial)
        initialAmount = initial
    }

    private var current: Nutrients { values(amount ?? 0) }
    /// Bucht dieses Blatt ins Tagebuch (Standard-Knopf)? Dann mit Kopf „Für: …“ und Buchungs-Wort (V1).
    private var isBooking: Bool { booking != nil && confirmTitle == T("quick.add") }
    private var buttonTitle: String { isBooking ? BookingLabel.confirm(booking, fallback: confirmTitle) : confirmTitle }

    var body: some View {
        NavigationStack {
            Form {
                if isBooking {
                    Section { BookingHeader() }
                }
                // Neue Oberfläche (D34): oben die Werte groß wie im Leitbild, rechnen beim Tippen sofort mit.
                if NewSurface.isOn {
                    Section {
                        NewMealSummaryHeader(kcal: current.kcal, protein: current.protein, carbs: current.carbs,
                                             fat: current.fat, isEstimate: false,
                                             kcalDelta: current.kcal - values(initialAmount).kcal)
                            .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                    }
                }
                Section {
                    Text(title).font(theme.font(.headline, weight: .semibold))
                    HStack {
                        Text(T("food.amount"))
                        Spacer()
                        TextField("100", value: $amount, format: .number.precision(.fractionLength(0...1)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 90)
                        Text(unit).foregroundStyle(Color.surfaceSecondary)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(presets, id: \.self) { preset in
                                let chosen: Bool = abs((amount ?? 0) - preset.amount) < 0.01
                                Button {
                                    amount = preset.amount
                                    Haptics.tick()
                                } label: {
                                    // D146: mindestens 44 Punkte hoch antippbar auf der neuen Oberfläche.
                                    Text(preset.label).frame(minHeight: NewSurface.isOn ? QuickPickMetrics.minHeight : nil)
                                }
                                .buttonStyle(.bordered)
                                .tint(chosen ? (NewSurface.isOn ? SurfaceStyle.current.primaryText.color : theme.accent) : .secondary)
                                .font(.subheadline)
                                .accessibilityAddTraits(chosen ? .isSelected : [])
                            }
                        }
                    }
                } footer: {
                    Text(footer)
                }
                // Paket P1: Haushaltsmaße und „nach Makros“ setzen die Menge darüber.
                P1AmountTools(itemID: "own-" + title, servingGrams: nil, unitSymbol: unit, per100: values(100),
                              grams: $amount)
                if !NewSurface.isOn {
                    Section {
                        LabeledContent(T("macro.kcal"), value: "\(current.kcal.whole) kcal")
                        LabeledContent(T("macro.protein"), value: "\(current.protein.oneDecimal) g")
                        LabeledContent(T("macro.carbs"), value: "\(current.carbs.oneDecimal) g")
                        LabeledContent(T("macro.fat"), value: "\(current.fat.oneDecimal) g")
                    }
                    .monospacedDigit()
                }
            }
            .navigationTitle(T("food.portion"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(buttonTitle) {
                        onAdd(amount ?? 0)
                        dismiss()
                    }
                    .disabled((amount ?? 0) <= 0)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

extension AmountSheet {
    /// Mengen-Auswahl für ein eigenes Lebensmittel.
    static func food(_ food: OwnFood, confirmTitle: String = T("quick.add"), onAdd: @escaping (Double) -> Void) -> AmountSheet {
        var presets: [AmountPreset] = []
        if food.hasServing {
            let portion = food.servingName.isEmpty ? T("lib7.serving.one") : food.servingName
            // D100 (Leitbild Nr. 62): auf der neuen Oberfläche auch halbe und anderthalb Portionen wie in D53.
            if NewSurface.isOn {
                presets.append(AmountPreset(label: T("ns.portion.half"), amount: (food.servingGrams / 2).rounded()))
            }
            presets.append(AmountPreset(label: "\(portion) (\(food.amountText(food.servingGrams)))", amount: food.servingGrams))
            if NewSurface.isOn {
                presets.append(AmountPreset(label: T("ns.portion.oneHalf"), amount: (food.servingGrams * 1.5).rounded()))
            }
            presets.append(AmountPreset(label: T("food.servings2"), amount: food.servingGrams * 2))
        }
        presets.append(AmountPreset(label: food.amountText(100), amount: 100))
        return AmountSheet(title: food.displayName, unit: food.unit.symbol, initial: food.defaultGrams, presets: presets,
                           footer: T("lib7.food.amountFooter"), confirmTitle: confirmTitle,
                           values: { food.values(grams: $0) }, onAdd: onAdd)
    }

    /// Mengen-Auswahl für ein Gericht in Gramm des fertigen Gerichts.
    static func dish(_ dish: OwnDish, confirmTitle: String = T("quick.add"), onAdd: @escaping (Double) -> Void) -> AmountSheet {
        let portion = dish.portionGrams.rounded()
        var presets: [AmountPreset] = []
        // D102: halbe Portion auf der neuen Oberfläche, wie bei eigenen Lebensmitteln (D100).
        if NewSurface.isOn && portion >= 20 {
            presets.append(AmountPreset(label: T("ns.portion.half"), amount: (portion / 2).rounded()))
        }
        presets.append(AmountPreset(label: T("lib7.dish.onePortion", portion.whole), amount: portion))
        if dish.portions > 1 {
            presets.append(AmountPreset(label: T("lib7.dish.whole", dish.totalGrams.whole), amount: dish.totalGrams.rounded()))
        }
        presets.append(AmountPreset(label: "100 g", amount: 100))
        return AmountSheet(title: dish.name, unit: "g", initial: portion, presets: presets,
                           footer: dish.cookedGrams > 0 ? T("lib7.dish.amountFooter.cooked", dish.cookedGrams.whole)
                                                        : T("lib7.dish.amountFooter.raw"),
                           confirmTitle: confirmTitle, values: { dish.values(grams: $0) }, onAdd: onAdd)
    }
}

/// „Ordnen“ / „Fertig“ für Listen, die sich verschieben lassen.
struct ReorderButton: View {
    @Binding var editMode: EditMode

    var body: some View {
        Button(editMode.isEditing ? T("lib7.reorder.done") : T("lib7.reorder")) {
            withAnimation { editMode = editMode.isEditing ? .inactive : .active }
        }
        .font(.footnote.weight(.semibold))
        .textCase(nil)
    }
}

/// Zeile der Bibliothek: Symbol, Name, Werte, Stern für Favoriten und „+“.
struct LibraryRow: View {
    @Environment(\.theme) private var theme
    let symbol: String
    let title: String
    let detail: String
    var note: String = ""
    var starred: Bool = false
    let onOpen: () -> Void
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onOpen) {
                HStack(spacing: 10) {
                    Image(systemName: symbol)
                        .font(.subheadline)
                        .foregroundStyle(Color.surfaceSecondary)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 4) {
                            Text(title).foregroundStyle(.primary).lineLimit(2)
                            if starred {
                                Image(systemName: "star.fill").font(.caption2).foregroundStyle(theme.accent)
                                    .accessibilityLabel(T("fav.badge"))
                            }
                        }
                        Text(detail).font(.caption.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        if !note.isEmpty {
                            Text(note).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            QuickPlusButton(label: title, action: onAdd)
        }
    }
}

extension OwnFood {
    /// „Je 100 g: 368 kcal · E 13 · F 6 · K 60“.
    var per100Text: String {
        T("lib7.food.per100", unit.symbol, kcal100.whole, protein100.oneDecimal, fat100.oneDecimal, carbs100.oneDecimal)
    }

    var sourceNote: String {
        switch source {
        case "label": return T("lib7.food.source.label")
        case "copy": return T("lib7.food.source.copy")
        case OwnFoodPhoto.source: return T("p2.ai.sourceNote")
        default: return T("lib7.food.source.own")
        }
    }
}

/// Eigenes Lebensmittel anlegen oder ändern: Werte je 100 g oder je Portion, von Hand oder vom Etikett gelesen.
struct OwnFoodEditor: View {
    enum Basis: String, CaseIterable, Identifiable {
        case per100, perPortion
        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    /// Vorhandenes Lebensmittel (ändern) oder nil (neu).
    let food: OwnFood?
    /// Gespeichert: neues Lebensmittel zurückgeben (z. B. als Zutat übernehmen).
    var onSaved: ((OwnFood) -> Void)?
    /// Steht der Editor allein in einem Blatt, hat er immer ein „Abbrechen“; als aufgeschobene Seite erst nach einer Änderung.
    private let isPage: Bool

    @State private var name: String
    @State private var brand: String
    @State private var basis: Basis = .per100
    @State private var kcal: Double?
    @State private var protein: Double?
    @State private var carbs: Double?
    @State private var fat: Double?
    @State private var servingGrams: Double?
    @State private var servingName: String
    @State private var isLiquid: Bool
    @State private var source: String
    /// Strichcode der Packung (G-26): Scannt man ihn später, findet GainPlate dieses Lebensmittel zuerst.
    @State private var barcode: String
    @State private var showLabel = false
    @State private var confirmDelete = false
    /// „Verträglich“ (E-08) und „Als Datei teilen“ (76a).
    @State private var tolerable: Bool
    @State private var sharing = false
    /// Stand beim Öffnen; weicht die Eingabe davon ab, fragt „Abbrechen“ nach.
    @State private var start: String?

    init(food: OwnFood?, draft: OwnFoodDraft? = nil, isPage: Bool = true, onSaved: ((OwnFood) -> Void)? = nil) {
        self.food = food
        self.isPage = isPage
        self.onSaved = onSaved
        let d = draft ?? food?.draft ?? OwnFoodDraft()
        _name = State(initialValue: d.name)
        _brand = State(initialValue: d.brand)
        _kcal = State(initialValue: d.per100.kcal > 0 ? (d.per100.kcal * 10).rounded() / 10 : nil)
        _protein = State(initialValue: d.per100.kcal > 0 ? (d.per100.protein * 10).rounded() / 10 : nil)
        _carbs = State(initialValue: d.per100.kcal > 0 ? (d.per100.carbs * 10).rounded() / 10 : nil)
        _fat = State(initialValue: d.per100.kcal > 0 ? (d.per100.fat * 10).rounded() / 10 : nil)
        _servingGrams = State(initialValue: d.servingGrams > 0 ? d.servingGrams : nil)
        _servingName = State(initialValue: d.servingName)
        _isLiquid = State(initialValue: d.isLiquid)
        _source = State(initialValue: d.source)
        _barcode = State(initialValue: d.barcode)
        _tolerable = State(initialValue: food?.tolerable ?? false)
    }

    private var entered: String {
        let texts: [String] = [name, brand, servingName, barcode, basis.rawValue, "\(isLiquid)", "\(tolerable)"]
        let numbers: [Double] = [kcal ?? -1, protein ?? -1, carbs ?? -1, fat ?? -1, servingGrams ?? -1]
        return texts.joined(separator: "|") + "|" + numbers.map { "\($0)" }.joined(separator: "|")
    }
    private var hasChanges: Bool { start != nil && start != entered }

    private var unit: String { isLiquid ? "ml" : "g" }
    private var enteredValues: Nutrients { Nutrients(kcal: kcal ?? 0, protein: protein ?? 0, carbs: carbs ?? 0, fat: fat ?? 0) }

    /// Werte je 100 g, wie gespeichert wird.
    private var per100: Nutrients {
        basis == .per100 ? enteredValues : OwnFoodMath.per100(fromPortion: enteredValues, grams: servingGrams ?? 0)
    }

    private var canSave: Bool {
        OwnFormRules.canSaveFood(kcal: kcal, perPortion: basis == .perPortion, servingGrams: servingGrams)
    }

    private var legacyForm: some View {
        Form {
            Section {
                TextField(T("lib7.food.name"), text: $name)
                TextField(T("lib7.food.brand"), text: $brand)
                Toggle(T("lib7.food.liquid"), isOn: $isLiquid)
                HStack {
                    Image(systemName: "barcode").foregroundStyle(Color.surfaceSecondary)
                        .accessibilityHidden(true)
                    TextField(T("g25.food.barcode"), text: $barcode)
                        .keyboardType(.numberPad)
                        .accessibilityLabel(T("g25.food.barcode"))
                }
            } footer: {
                Text(barcode.isEmpty ? T("lib7.food.purpose") : T("g25.food.barcode.d"))
            }
            if BarcodeScanner.isAvailable {
                Section {
                    Button {
                        showLabel = true
                    } label: {
                        Label(T("lib7.food.scanLabel"), systemImage: "text.viewfinder")
                    }
                } footer: {
                    Text(T("lib7.food.scanLabel.footer"))
                }
            }
            // Paket P2 (Nr. 14): Werte per KI aus Fotos von Vorderseite und Etikett, danach hier prüfen.
            OwnFoodPhotoSection { draft in applyPhoto(draft) }
            Section {
                Picker(T("lib7.food.basis"), selection: $basis) {
                    Text(T("lib7.food.basis.per100", unit)).tag(Basis.per100)
                    Text(T("lib7.food.basis.portion")).tag(Basis.perPortion)
                }
                .pickerStyle(.segmented)
                numberField(T("macro.kcal"), value: $kcal, unit: "kcal")
                numberField(T("macro.protein"), value: $protein, unit: "g")
                numberField(T("macro.carbs"), value: $carbs, unit: "g")
                numberField(T("macro.fat"), value: $fat, unit: "g")
            } header: {
                Text(T("lib7.food.values"))
            } footer: {
                if canSave && !OwnFoodMath.isPlausible(per100) {
                    Label(T("lib7.food.implausible"), systemImage: "exclamationmark.triangle")
                }
            }
            Section {
                TextField(T("lib7.food.servingName"), text: $servingName)
                numberField(T("lib7.food.servingGrams"), value: $servingGrams, unit: unit)
            } header: {
                Text(T("lib7.food.serving"))
            } footer: {
                Text(basis == .perPortion ? T("lib7.food.serving.needed") : T("lib7.food.serving.footer"))
            }
            if canSave {
                Section(T("lib7.food.result")) {
                    LabeledContent(T("lib7.food.result.per100", unit),
                                   value: T("log.macros", per100.kcal.whole, per100.protein.whole, per100.fat.whole, per100.carbs.whole))
                    if let g = servingGrams, g > 0 {
                        let p = OwnFoodMath.amount(per100: per100, grams: g)
                        LabeledContent(T("lib7.food.result.portion", g.oneDecimal, unit),
                                       value: T("log.macros", p.kcal.whole, p.protein.whole, p.fat.whole, p.carbs.whole))
                    }
                }
                .monospacedDigit()
            }
            Section {
                Toggle(T("own4.eig.tolerable"), isOn: $tolerable)
            } footer: {
                Text(T("own4.eig.tolerable.d"))
            }
            if let food {
                Section {
                    Button {
                        duplicate(food)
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
    }

    /// GP-0047 (D217): neue Oberfläche mit Stufe 2 zeigt das Karten-Formular, sonst bleibt das alte Formular.
    private var useNewForm: Bool { OwnFormRules.usesNewForm() }

    var body: some View {
        Group {
            if useNewForm { newForm } else { legacyForm }
        }
        .navigationTitle(food == nil ? (useNewForm ? T("gp47.food.title") : T("lib7.food.new")) : T("lib7.food.edit"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !useNewForm {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }.disabled(!canSave)
                }
            }
            if food != nil {
                ToolbarItem(placement: .secondaryAction) {
                    // Menü „Als Datei teilen“ (76a) mit Vorschau; geteilt wird der gespeicherte Stand.
                    Button { sharing = true } label: {
                        Label(T("own4.share.menu"), systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .keepsDraft(hasChanges, isPage: isPage)
        .onAppear { if start == nil { start = entered } }
        .sheet(isPresented: $sharing) {
            if let food { OwnShareSheet(object: .food(food)) }
        }
        .confirmationDialog(T("lib7.food.deleteAsk"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive) {
                let service = EntryService(context: context)
                if let food { service.remove(food) }
                service.save()
                dismiss()
            }
        }
        .sheet(isPresented: $showLabel) {
            NavigationStack {
                LabelScanner { values in
                    applyLabel(values)
                    showLabel = false
                }
                .ignoresSafeArea()
                .navigationTitle(T("label.scan"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { showLabel = false } }
                }
                .safeAreaInset(edge: .bottom) {
                    Text(T("label.hint")).font(.footnote).padding(12)
                        .frame(maxWidth: .infinity)
                        .background(.regularMaterial)
                }
            }
        }
    }

    // MARK: Neue Oberfläche (GP-0047, D217)

    /// Karten statt Liste, Zahlenfelder mit Einheit, Hauptknopf unten. Gleiche Felder, Prüfungen und Speicherung wie das alte Formular.
    private var newForm: some View {
        let style = SurfaceStyle.current
        return Form {
            Section {
                TextField(T("lib7.food.name"), text: $name).frame(minHeight: 44)
                TextField(T("lib7.food.brand"), text: $brand).frame(minHeight: 44)
                Toggle(T("lib7.food.liquid"), isOn: $isLiquid).frame(minHeight: 44)
                HStack {
                    Image(systemName: "barcode").foregroundStyle(Color.surfaceSecondary)
                        .accessibilityHidden(true)
                    TextField(T("g25.food.barcode"), text: $barcode)
                        .keyboardType(.numberPad)
                        .frame(minHeight: 44)
                        .accessibilityLabel(T("g25.food.barcode"))
                }
            } header: {
                Text(T("gp47.food.header"))
            } footer: {
                Text(barcode.isEmpty ? T("lib7.food.purpose") : T("g25.food.barcode.d"))
            }
            .newFormCard()
            if BarcodeScanner.isAvailable {
                Section {
                    Button {
                        showLabel = true
                    } label: {
                        Label(T("lib7.food.scanLabel"), systemImage: "text.viewfinder")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                } footer: {
                    Text(T("lib7.food.scanLabel.footer"))
                }
                .newFormCard()
            }
            OwnFoodPhotoSection { draft in applyPhoto(draft) }
                .newFormCard()
            Section {
                Picker(T("lib7.food.basis"), selection: $basis) {
                    Text(T("lib7.food.basis.per100", unit)).tag(Basis.per100)
                    Text(T("lib7.food.basis.portion")).tag(Basis.perPortion)
                }
                .pickerStyle(.segmented)
                NewUnitField(title: T("macro.kcal"), value: $kcal, unit: "kcal")
                NewUnitField(title: T("macro.protein"), value: $protein, unit: "g")
                NewUnitField(title: T("macro.carbs"), value: $carbs, unit: "g")
                NewUnitField(title: T("macro.fat"), value: $fat, unit: "g")
            } header: {
                Text(T("lib7.food.values"))
            } footer: {
                if OwnFormRules.showsImplausibleHint(canSave: canSave, per100: per100) {
                    Label(T("lib7.food.implausible"), systemImage: "exclamationmark.triangle")
                }
            }
            .newFormCard()
            Section {
                TextField(T("lib7.food.servingName"), text: $servingName).frame(minHeight: 44)
                NewUnitField(title: T("lib7.food.servingGrams"), value: $servingGrams, unit: unit)
            } header: {
                Text(T("lib7.food.serving"))
            } footer: {
                Text(basis == .perPortion ? T("lib7.food.serving.needed") : T("lib7.food.serving.footer"))
            }
            .newFormCard()
            if canSave {
                Section(T("lib7.food.result")) {
                    LabeledContent(T("lib7.food.result.per100", unit),
                                   value: T("log.macros", per100.kcal.whole, per100.protein.whole, per100.fat.whole, per100.carbs.whole))
                    if let g = servingGrams, g > 0 {
                        let p = OwnFoodMath.amount(per100: per100, grams: g)
                        LabeledContent(T("lib7.food.result.portion", g.oneDecimal, unit),
                                       value: T("log.macros", p.kcal.whole, p.protein.whole, p.fat.whole, p.carbs.whole))
                    }
                }
                .monospacedDigit()
                .newFormCard()
            }
            Section {
                Toggle(T("own4.eig.tolerable"), isOn: $tolerable).frame(minHeight: 44)
            } footer: {
                Text(T("own4.eig.tolerable.d"))
            }
            .newFormCard()
            if let food {
                Section {
                    Button {
                        duplicate(food)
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
            NewFormMainButton(
                title: T("common.save"), enabled: canSave,
                hint: OwnFormRules.foodHintKey(OwnFormRules.foodIssue(kcal: kcal, perPortion: basis == .perPortion,
                                                                      servingGrams: servingGrams)).map { T($0) },
                action: save)
        }
        .tint(style.primaryButtonFill.color)
    }

    private func numberField(_ title: String, value: Binding<Double?>, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number.precision(.fractionLength(0...1)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(Color.surfaceSecondary)
        }
    }

    private func applyLabel(_ v: NutritionLabel.Values) {
        basis = .per100
        kcal = v.kcal
        protein = v.protein
        carbs = v.carbs
        fat = v.fat
        // Paket P1: Portion laut Etikett übernehmen, wenn noch keine eingetragen ist.
        if let serving = v.servingGrams, (servingGrams ?? 0) <= 0 { servingGrams = serving }
        source = "label"
        Haptics.success()
    }

    /// Paket P2: Werte aus den Fotos übernehmen. Schon eingetippter Name und Marke bleiben stehen.
    private func applyPhoto(_ d: OwnFoodDraft) {
        basis = .per100
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { name = d.name }
        kcal = d.per100.kcal
        protein = d.per100.protein
        carbs = d.per100.carbs
        fat = d.per100.fat
        if d.servingGrams > 0, (servingGrams ?? 0) <= 0 {
            servingGrams = d.servingGrams
            if servingName.isEmpty { servingName = d.servingName }
        }
        if d.isLiquid { isLiquid = true }
        source = d.source
        Haptics.success()
    }

    private var currentDraft: OwnFoodDraft {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return OwnFoodDraft(name: trimmed.isEmpty ? T("lib7.food.defaultName") : trimmed,
                            brand: brand.trimmingCharacters(in: .whitespacesAndNewlines), per100: per100,
                            servingGrams: servingGrams ?? 0,
                            servingName: servingName.trimmingCharacters(in: .whitespacesAndNewlines),
                            isLiquid: isLiquid, source: source, barcode: OwnFoodBarcode.normalized(barcode))
    }

    private func save() {
        let d = currentDraft
        let saved = EntryService(context: context).saveOwnFood(existing: food, draft: d, tolerable: tolerable)
        Haptics.success()
        onSaved?(saved)
        dismiss()
    }

    private func duplicate(_ food: OwnFood) {
        EntryService(context: context).duplicateOwnFoodFromEditor(food, copyName: T("lib7.copyName", food.name))
        Haptics.success()
        dismiss()
    }
}
