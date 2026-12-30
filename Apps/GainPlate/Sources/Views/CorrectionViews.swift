import SwiftUI
import SwiftData
import PhotoCore

/// Mehrere ausgewählte Einträge verschieben (G-27): auf einen Tag bis heute, Uhrzeiten wie im Original oder ab einer
/// gewählten Uhrzeit. Werte, Herkunft und Spannen bleiben; gezählt wird danach am neuen Tag.
struct DiaryMoveManySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let meals: [Meal]
    let onDone: () -> Void
    @State private var day: Date
    @State private var mode: DiaryCopy.TimeMode = .keep
    @State private var start: Date
    @State private var dayAsk = DayAsk()

    init(meals: [Meal], initialDay: Date, onDone: @escaping () -> Void) {
        self.meals = meals
        self.onDone = onDone
        let today = Calendar.app.startOfDay(for: .now)
        _day = State(initialValue: min(Calendar.app.startOfDay(for: initialDay), today))
        _start = State(initialValue: DiaryMoveMany.movable(meals).first?.date ?? .now)
    }

    private var movable: [Meal] { DiaryMoveMany.movable(meals) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label(T("g27.move.count", movable.count), systemImage: "checkmark.circle")
                } footer: {
                    Text(T("g27.move.purpose"))
                }
                Section(T("g27.move.day")) {
                    DatePicker(T("g27.move.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                Section {
                    Picker(T("plan3.paste.time"), selection: $mode) {
                        Text(T("plan3.paste.keep")).tag(DiaryCopy.TimeMode.keep)
                        Text(T("plan3.paste.start")).tag(DiaryCopy.TimeMode.start)
                    }
                    .pickerStyle(.segmented)
                    if mode == .start {
                        DatePicker(T("plan3.paste.startAt"), selection: $start, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text(T("plan3.paste.time"))
                } footer: {
                    Text(T("g27.move.timeHint"))
                }
            }
            .navigationTitle(T("g27.move.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("g27.move.short")) {
                        // Nur wenn etwas neu auf den Tag kommt; Verschieben innerhalb des Tages ändert keine Summe.
                        let arrives: Bool = movable.contains { !Calendar.app.isDate($0.date, inSameDayAs: day) }
                        dayAsk.ask(days: arrives ? [day] : [], in: context) { resolution in move(resolution, arrives: arrives) }
                    }
                    .disabled(movable.isEmpty)
                }
            }
            .dayAsk(dayAsk)
        }
    }

    private func move(_ resolution: Booking.Resolution, arrives: Bool) {
        if arrives { _ = DayConflict.clear(day, resolution: resolution, in: context) }
        Z2Motion.change(.snappy) {
            DiaryMoveMany.move(meals, onto: day, mode: mode, start: start, in: context)
        }
        Haptics.success()
        onDone()
        dismiss()
    }
}

/// Einzelansicht (G-26, G-27): Tag, Uhrzeit und Menge eines gegessenen Eintrags getrennt ändern. Die Menge in Gramm
/// rechnet alles neu (kcal, Makros, Spannen, Posten, weitere Nährwerte).
struct MealWhenAmountSection: View {
    @Environment(\.modelContext) private var context
    @Bindable var meal: Meal
    /// `false`: nur Tag und Uhrzeit (die Menge steht dann unter „Andere Menge“, `OtherAmountSection`).
    var showsAmount: Bool = true
    @State private var grams: Double?
    @State private var dayAsk = DayAsk()
    @State private var dayTaken = false

    var body: some View {
        Section {
            DatePicker(T("g27.detail.day"), selection: Binding(
                get: { meal.date },
                set: { setDay($0) }
            ), in: ...Date.now, displayedComponents: .date)
            .dayAsk(dayAsk)
            .alert(T("book4.conflict.title"), isPresented: $dayTaken) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("book4.conflict.sumMove.msg"))
            }
            DatePicker(T("detail.time"), selection: Binding(
                get: { meal.date },
                set: { meal.date = MealTimeEdit.setting(time: $0, keepingDayOf: meal.date); EntryService(context: context).save() }
            ), displayedComponents: .hourAndMinute)
            if showsAmount, !meal.isDaySummary, let current = meal.amountGrams {
                // Foto- oder Text-Schätzung: Menge auf 10 g gerundet und mit „ca.“ (Prüfer 2.12.2026, Punkt 4).
                let estimate: Bool = meal.isEstimate
                HStack {
                    Text(T("g26.amount"))
                    Spacer()
                    if estimate {
                        Text(T("gp2.ca")).foregroundStyle(Color.surfaceSecondary)
                    }
                    TextField(ApproxDisplay.amountField(current, estimate: estimate).oneDecimal, value: $grams,
                              format: .number.precision(.fractionLength(0...1)))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 90)
                        .onSubmit(applyGrams)
                    Text(meal.name.contains(" ml)") ? "ml" : "g").foregroundStyle(Color.surfaceSecondary)
                }
                Button(T("g26.amount.apply"), action: applyGrams)
                    .disabled(!canApply(current: current))
            }
        } header: {
            Text(T("g27.detail.when"))
        } footer: {
            Text(!showsAmount || meal.amountGrams == nil || meal.isDaySummary ? T("g27.detail.when.d") : T("g26.amount.d"))
        }
        .onAppear { if grams == nil { grams = shownAmount } }
        // Anteil oder Menge woanders berichtigt: das Feld folgt (sonst stünde dort noch die alte Menge).
        .onChange(of: meal.amountGrams) { _, _ in grams = shownAmount }
    }

    /// Anderer Tag: Hat er schon eine Summe, fragt die App. Eine Tagessumme selbst zieht nur auf einen leeren Tag um.
    private func setDay(_ day: Date) {
        let target: Date = MealTimeEdit.setting(day: day, keepingTimeOf: meal.date)
        if meal.isDaySummary, !Calendar.app.isDate(target, inSameDayAs: meal.date),
           !DayConflict.meals(on: target, in: context).isEmpty {
            dayTaken = true
            return
        }
        dayAsk.move(meal, to: target, in: context)
    }

    /// Menge im Feld: Schätzung auf 10 g gerundet, sonst mit einer Nachkommastelle.
    private var shownAmount: Double? {
        guard let current = meal.amountGrams else { return nil }
        return ApproxDisplay.amountField(current, estimate: meal.isEstimate)
    }

    /// „Menge übernehmen“ erst nach einer echten Änderung (der gerundete Startwert rechnet nichts um).
    private func canApply(current: Double) -> Bool {
        let entered: Double = grams ?? 0
        guard ApproxDisplay.amountChanged(entered: entered, current: current, estimate: meal.isEstimate) else { return false }
        return AmountChange.factor(from: current, to: entered) != nil
    }

    private func applyGrams() {
        guard let grams, grams > 0 else { return }
        guard let current = meal.amountGrams, canApply(current: current) else { return }
        Z2Motion.change(.snappy) { meal.setAmount(grams: grams) }
        EntryService(context: context).save()
        Haptics.success()
    }
}

/// „Andere Menge“ (Gegenlesen Aufgaben-2, Bild 19e): eingeklappt unter dem Anteil vom servierten Teller. Darin die
/// Menge in Gramm und die Umrechnung relativ zum jetzigen Eintrag (½ × … 2 ×). Kein eigener Übernehmen-Knopf: Die
/// Gramm gelten, sobald das Feld verlassen wird; gespeichert wird mit dem einen „Speichern“ oben.
struct OtherAmountSection: View {
    @Environment(\.modelContext) private var context
    @Bindable var meal: Meal
    @State private var expanded = false
    @State private var grams: Double?
    @FocusState private var gramsFocused: Bool

    var body: some View {
        Section {
            DisclosureGroup(isExpanded: $expanded) {
                if let current = meal.amountGrams {
                    gramsRow(current)
                }
                factorRow
                Text(T("detail.amount.footer"))
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("astra2.amount.other"))
                    Text(T("astra2.amount.other.d"))
                        .font(.caption)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .onAppear { if grams == nil { grams = shownAmount } }
        .onChange(of: meal.amountGrams) { _, _ in grams = shownAmount }
        .onChange(of: gramsFocused) { _, focused in
            if !focused { applyGrams() }
        }
        .onDisappear(perform: applyGrams)
    }

    private func gramsRow(_ current: Double) -> some View {
        let estimate: Bool = meal.isEstimate
        return HStack {
            Text(T("g26.amount"))
            Spacer()
            if estimate {
                Text(T("gp2.ca")).foregroundStyle(Color.surfaceSecondary)
            }
            TextField(ApproxDisplay.amountField(current, estimate: estimate).oneDecimal, value: $grams,
                      format: .number.precision(.fractionLength(0...1)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
                .focused($gramsFocused)
            Text(meal.name.contains(" ml)") ? "ml" : "g").foregroundStyle(Color.surfaceSecondary)
        }
    }

    private var factorRow: some View {
        HStack(spacing: 8) {
            ForEach(Meal.correctionFactors, id: \.self) { factor in
                Button {
                    Haptics.tick()
                    let before = MealSnapshot(meal)
                    Z2Motion.change(.snappy) { meal.scaleAmount(by: factor) }
                    EntryService(context: context).save()
                    // D199: Stufe 2 bietet nach dem Ändern „Menge geändert · Rückgängig“ an.
                    UndoBar.mealAmountChanged(meal, before: before)
                } label: {
                    Text(PortionScale.label(factor))
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Color.secondary.opacity(0.12), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("detail.amount.a11y", PortionScale.label(factor)))
            }
        }
    }

    private var shownAmount: Double? {
        guard let current = meal.amountGrams else { return nil }
        return ApproxDisplay.amountField(current, estimate: meal.isEstimate)
    }

    /// Erst eine echte Änderung rechnet um (der gerundete Startwert ändert nichts).
    private func applyGrams() {
        guard let grams, grams > 0, let current = meal.amountGrams else { return }
        guard ApproxDisplay.amountChanged(entered: grams, current: current, estimate: meal.isEstimate) else { return }
        guard AmountChange.factor(from: current, to: grams) != nil else { return }
        let before = MealSnapshot(meal)
        Z2Motion.change(.snappy) { meal.setAmount(grams: grams) }
        EntryService(context: context).save()
        UndoBar.mealAmountChanged(meal, before: before)
    }
}

/// Was nach einem Tipp auf „Oft gegessen“, einen Favoriten, den Verlauf oder das „+“ gebucht werden soll, noch ohne Buchung.
struct PortionDraft: Identifiable {
    let id = UUID()
    let values: MealValues
    let date: Date

    init(meal: Meal, date: Date? = nil) {
        values = MealValues(meal)
        self.date = date ?? meal.date
    }
}

/// Portion bestätigen (Fassung 2, G-24): „Alles“ ist vorausgewählt, „Etwa die Hälfte“ oder „Menge ändern“; erst
/// „Eintragen“ bucht, genau einmal.
struct PortionConfirmSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BookingDraft.self) private var booking: BookingDraft?
    let draft: PortionDraft
    let onConfirm: (Meal) -> Void
    @State private var share: EatenShare = .all
    @State private var factor: Double = 1
    @State private var booked = false

    private var chosen: Double { share == .custom ? factor : share.factor }
    private var preview: Meal { PortionConfirm.meal(draft.values, factor: chosen, at: draft.date) }

    var body: some View {
        NavigationStack {
            Form {
                if booking != nil {
                    Section { BookingHeader() }
                }
                Section {
                    Text(draft.values.name).font(theme.font(.headline, weight: .semibold))
                    Picker(T("g24.portion.eaten"), selection: $share) {
                        ForEach(EatenShare.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if share == .custom {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(PortionConfirm.factors, id: \.self) { f in
                                    Button(PortionScale.label(f)) {
                                        factor = f
                                        Haptics.tick()
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(abs(factor - f) < 0.001 ? theme.accent : .secondary)
                                    .font(.subheadline.monospacedDigit())
                                }
                            }
                        }
                    }
                } footer: {
                    Text(T("g24.portion.d"))
                }
                if Protection.showsQuickPickNumbers(plan: planStore.plan) {
                    Section {
                        LabeledContent(T("macro.kcal"), value: preview.kcalText)
                        LabeledContent(T("macro.protein"), value: preview.proteinText)
                    }
                    .monospacedDigit()
                }
                // Paket P1 Nr. 5: dieselbe Mahlzeit mit dieser Menge als weiteren Favoriten merken.
                if share == .custom { P1FavoriteAmountButton(meal: preview, factor: chosen) }
            }
            .navigationTitle(T("g24.portion.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(BookingLabel.confirm(booking, fallback: T("quick.add"))) {
                        // Doppeltipp bucht nicht zweimal.
                        guard !booked else { return }
                        booked = true
                        let meal = preview
                        // Anteil von serviert (V1): „Etwa die Hälfte“ = 0,5; eine geänderte Menge bleibt ganz gegessen.
                        meal.servedShare = share == .half ? 0.5 : 1
                        onConfirm(meal)
                        dismiss()
                    }
                    .disabled(booked)
                }
            }
        }
        .presentationDetents([.medium, .large])
        // Deckend: Menge und Buchung auf ruhiger Fläche, nichts scheint durch (Urteil Aufgaben-1, Bild 13b).
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
    }
}
