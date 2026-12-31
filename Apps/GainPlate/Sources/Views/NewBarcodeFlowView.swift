import SwiftUI
import SwiftData
import PhotoCore

/// Paket P11: der eine Strichcode-Weg der neuen Oberfläche. Kamera, dann eine Ergebnis-Karte wie beim Foto (Name,
/// Kalorien, drei Nährwerte für die gewählte Menge, Menge, Mahlzeit, „Eintragen“). Unbekannter Code: Werte vom Etikett
/// lesen oder von Hand anlegen. Ohne Netz: klarer Hinweis und Handeingabe. Gebucht wird über `Booking.commit`
/// (derselbe Weg wie im Blatt „Hinzufügen“), gerechnet über `NewBarcodeLogic`.
struct NewBarcodeFlowView: View {
    /// GP-0214: große Anzeigezahl wächst mit der eingestellten Schriftgröße (vorher feste 44 pt).
    @ScaledMetric(relativeTo: .largeTitle) private var gp214Big44: CGFloat = 44
    /// D156: Eingabefeld wächst mit der Schrift.
    @ScaledMetric(relativeTo: .title2) private var gramsFieldWidth: CGFloat = 100
    /// Nach dem Eintragen: auch das Blatt „Eintragen“ darunter schließen.
    var onFinished: () -> Void = {}
    /// GP-0371 (P12): Tag, für den eingetragen wird (auf „Heute“ gewählt); nil = heute.
    var day: Date? = nil

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \OwnFood.name) private var ownFoods: [OwnFood]
    @Query private var corrections: [ProductCorrection]
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Quelle der Werte: Datenbank-Produkt (ggf. von dir berichtigt) oder eigenes Lebensmittel.
    enum Source {
        case product(FoodProduct)
        case own(OwnFood)
    }

    enum Phase {
        case scanning
        case loading
        case result(Source)
        case failed(code: String, failure: NewBarcodeLogic.Failure)
        case label(code: String)
    }

    /// Anfrage für den Editor „Eigenes Lebensmittel“, Code und ggf. Etikett-Werte schon eingetragen.
    struct ManualRequest: Identifiable {
        let id = UUID()
        let draft: OwnFoodDraft
    }

    @State private var phase: Phase = .scanning
    /// D64 (Leitbild Nr. 70): Einweisung einmal groß mit „Alles klar“, danach nur klein.
    @AppStorage(NewSurfacePrefs.barcodeIntroKey) private var introSeen = false
    /// „Gestaltung zum Testen“ (`LookVariant`), nur in Testfassungen.
    @AppStorage(LookVariant.defaultsKey) private var lookVariant = LookVariant.classic.rawValue
    @State private var code = ""
    @State private var invalidCode = false
    @State private var scannerToken = UUID()
    @State private var grams: Double?
    @State private var slots: [MealSlotDef] = MealSlots.load()
    @State private var slotID: String
    @State private var manual: ManualRequest?
    @State private var savedFood: OwnFood?
    @State private var conflict: BookingConflict?
    @State private var pendingMeal: Meal?
    @State private var adjustSum: SheetDay?
    @FocusState private var codeFocused: Bool

    init(day: Date? = nil, onFinished: @escaping () -> Void = {}) {
        self.day = day
        self.onFinished = onFinished
        _slotID = State(initialValue: Z2EntryDay.draft(day: day).slotID)
        // GP-0056: nur Bildschirmfotos (`-shotErrorState barcode|barcodeOffline`), ab Werk wirkungslos.
        if let failure = Z2ErrorStates.shotBarcodeFailure() {
            _phase = State(initialValue: .failed(code: "4001234567890", failure: failure))
        }
    }

    private var language: String { Locale.current.language.languageCode?.identifier ?? "de" }
    private var cameraAvailable: Bool { BarcodeScanner.isAvailable && CameraGate.access != .denied }

    var body: some View {
        NavigationStack {
            ZStack {
                style.background.color.ignoresSafeArea()
                content
            }
            .navigationTitle(T("np11.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
        .sheet(item: $manual, onDismiss: {
            // Gespeichert: gleich die Menge wählen, wie im Blatt „Hinzufügen“.
            if let food = savedFood {
                savedFood = nil
                show(.own(food))
            }
        }) { request in
            NavigationStack {
                OwnFoodEditor(food: nil, draft: request.draft, isPage: false) { saved in savedFood = saved }
            }
        }
        .sheet(item: $adjustSum) { target in
            DaySummarySheet(day: target.day)
        }
        .bookingConflictDialog($conflict, onBook: { resolution in
            guard let waiting = pendingMeal else { return }
            pendingMeal = nil
            book(waiting, resolution: resolution)
        }, onAdjustSum: { day in
            pendingMeal = nil
            adjustSum = SheetDay(day: day)
        })
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .scanning:
            scanning
        case .loading:
            VStack(spacing: style.spacing.m) {
                ProgressView()
                Text(T("np11.loading"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
        case .result(let source):
            resultCard(source)
        case .failed(let failedCode, let failure):
            if LookVariant.isBold(lookVariant), Z2ErrorStates.isOn() {
                Z2BarcodeUnknownPage(code: failedCode, kind: Z2ErrorStates.kind(for: failure), options: optionList(failure)) { option in
                    choose(option, code: failedCode)
                }
            } else {
                failedCard(code: failedCode, failure: failure)
            }
        case .label(let labelCode):
            labelScan(code: labelCode)
        }
    }

    // MARK: Kamera

    private var scanning: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Z2EntryDayNote(day: day)
                camera
                if introSeen {
                    Text(T("np11.scan.hint"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(alignment: .leading, spacing: style.spacing.s) {
                        Label(T("ns.barcode.intro.title"), systemImage: "barcode.viewfinder")
                            .font(.headline)
                            .foregroundColor(style.primaryText.color)
                        Text(T("np11.scan.hint"))
                            .font(.subheadline)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("ns.barcode.intro.ok")) { introSeen = true }
                            .buttonStyle(SurfaceSecondaryButtonStyle())
                    }
                    .surfaceCard()
                }
                numberEntry
            }
            .padding(style.spacing.m)
        }
    }

    @ViewBuilder
    private var camera: some View {
        if BarcodeScanner.isAvailable && CameraGate.access == .denied {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Label(T("book4.cam.title"), systemImage: "camera.badge.ellipsis")
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                Text(T("book4.cam.scanner.body"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("book4.cam.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceCard()
        } else if BarcodeScanner.isAvailable {
            BarcodeScanner { found in
                code = found
                Task { await lookup(found) }
            }
            .id(scannerToken)
            .overlay(alignment: .topTrailing) { TorchButton() }
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
        } else {
            VStack(spacing: style.spacing.s) {
                Image(systemName: "barcode.viewfinder")
                    .font(.largeTitle)
                    .foregroundColor(style.secondaryText.color)
                Text(T("log.scan.unavailable"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 160)
            .surfaceCard()
        }
    }

    private var numberEntry: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            HStack(spacing: style.spacing.s) {
                Image(systemName: "keyboard")
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
                TextField(T("log.code.placeholder"), text: $code)
                    .keyboardType(.numberPad)
                    .focused($codeFocused)
                    .onSubmit { Task { await lookup(code) } }
            }
            .frame(minHeight: 44)
            .surfaceCard()
            if invalidCode {
                Text(T("np11.invalid"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
            }
            Button(T("log.code.lookup")) { Task { await lookup(code) } }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(!OpenFoodFacts.isValidBarcode(OwnFoodBarcode.normalized(code)))
        }
    }

    // MARK: Etikett

    private func labelScan(code labelCode: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                if BarcodeScanner.isAvailable {
                    LabelScanner { values in
                        manual = ManualRequest(draft: BarcodeOutcome.newFoodDraft(code: labelCode, label: values))
                    }
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
                }
                Text(T("label.hint"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("np11.again")) { restart() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
        }
    }

    // MARK: Unbekannt oder ohne Netz

    private func failedCard(code failedCode: String, failure: NewBarcodeLogic.Failure) -> some View {
        // GP-0056 (D226): in Stufe 2 eigene Texte mit klarem nächsten Schritt (`Z2ErrorStates`).
        let kind: Z2ErrorKind? = Z2ErrorStates.isOn() ? Z2ErrorStates.kind(for: failure) : nil
        return ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                VStack(alignment: .leading, spacing: style.spacing.s) {
                    if let kind {
                        Image(systemName: Z2ErrorStates.symbol(kind))
                            .font(.title2)
                            .foregroundColor(style.secondaryText.color)
                            .accessibilityHidden(true)
                    }
                    Text(kind.map { T(Z2ErrorStates.titleKey($0)) } ?? (failure == .offline ? T("np11.offline.title") : T("np11.unknown.title")))
                        .font(.title3.weight(.bold))
                        .foregroundColor(style.primaryText.color)
                    Text(kind.map { T(Z2ErrorStates.bodyKey($0, barcode: true)) } ?? (failure == .offline ? T("np11.offline.body") : T("np11.unknown.body")))
                        .font(.subheadline)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("np11.unknown.code", failedCode))
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(style.secondaryText.color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                VStack(spacing: style.spacing.s) {
                    ForEach(optionList(failure), id: \.self) { option in
                        optionButton(option, code: failedCode, primary: option == optionList(failure).first)
                    }
                }
            }
            .padding(style.spacing.m)
        }
    }

    private func optionList(_ failure: NewBarcodeLogic.Failure) -> [NewBarcodeLogic.Option] {
        NewBarcodeLogic.options(for: failure, cameraAvailable: cameraAvailable)
    }

    @ViewBuilder
    private func optionButton(_ option: NewBarcodeLogic.Option, code failedCode: String, primary: Bool) -> some View {
        let title: String = optionTitle(option)
        let action: () -> Void = { choose(option, code: failedCode) }
        if primary {
            Button(title, action: action).buttonStyle(SurfacePrimaryButtonStyle())
        } else {
            Button(title, action: action).buttonStyle(SurfaceSecondaryButtonStyle())
        }
    }

    private func choose(_ option: NewBarcodeLogic.Option, code failedCode: String) {
        switch option {
        case .readLabel:
            phase = .label(code: failedCode)
        case .enterByHand:
            manual = ManualRequest(draft: BarcodeOutcome.newFoodDraft(code: failedCode))
        case .retry:
            Task { await lookup(failedCode) }
        case .scanAgain:
            restart()
        }
    }

    private func optionTitle(_ option: NewBarcodeLogic.Option) -> String {
        if Z2ErrorStates.isOn() { return T(Z2ErrorStates.buttonKey(Z2ErrorStates.step(for: option))) }
        switch option {
        case .readLabel: return T("g25.unknown.label")
        case .enterByHand: return T("np11.hand")
        case .retry: return T("np11.retry")
        case .scanAgain: return T("np11.again")
        }
    }

    // MARK: Ergebnis-Karte

    private func resultCard(_ source: Source) -> some View {
        let effective: Double? = effectiveGrams
        let shown: NewBarcodeLogic.Amount = amount(of: source, grams: effective ?? 0)
        return ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Z2EntryDayNote(day: day)
                VStack(alignment: .leading, spacing: style.spacing.s) {
                    Text(name(of: source))
                        .font(.title3.weight(.bold))
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    if stage2Card {
                        // GP-0082 (D252): Stufe 2 zeigt denselben Kopf wie das Foto-Ergebnis.
                        NewMealSummaryHeader(kcal: shown.kcal, protein: shown.protein, carbs: shown.carbs, fat: shown.fat,
                                             isEstimate: false,
                                             kcalDelta: Z2BarcodeResult.kcalDelta(grams: effective, values: shown,
                                                                                   baseValues: amount(of: source, grams: baseGrams(of: source))),
                                             missing: missing(in: source))
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                            Text(shown.kcal.whole)
                                .font(.system(size: gp214Big44, weight: .bold, design: .rounded))
                                .z2NumberLine(minScale: 0.6)
                                .monospacedDigit()
                                .foregroundColor(style.kcalAccent.color)
                            Text(T("np11.kcalUnit"))
                                .font(.headline)
                                .foregroundColor(style.secondaryText.color)
                        }
                        macroTiles(shown, missing: missing(in: source))
                        if let note = MissingMacros.note(missing(in: source)) {
                            Text(note)
                                .font(.footnote)
                                .foregroundColor(style.secondaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    // GP-0057 (D227): im Schutzfall ohne die zusätzlichen Spalten „Je 100 g“ und „Deine Menge“.
                    if NewBarcodeLogic.showsCompareColumns(stage2: isStage2, gate: GateState.current(plan: planStore.plan)) {
                        compareColumns(source, shown: shown)
                    }
                    Text(sourceNote(source))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()

                amountCard(source)
                slotCard

                Button(T("np11.add")) { requestBooking(source) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .disabled(effective == nil)
                Button(T("np11.again")) { restart() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
        }
    }

    private func macroTiles(_ shown: NewBarcodeLogic.Amount, missing: Set<SurfaceMacro>) -> some View {
        // GP-0053 (D223): nur Stufe 2 und nur bei den größten Schriftstufen untereinander; sonst unverändert.
        let stacked: Bool = isStage2 && typeSize.isAccessibilitySize
        let tiles = ForEach(style.macroOrder, id: \.self) { macro in
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Circle().fill(style.accent(for: macro).color).frame(width: 10, height: 10)
                Text(MissingMacros.text(macro, in: missing, else: T("np11.macroG", macroValue(macro, shown))))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(stacked ? nil : 1)
                    .minimumScaleFactor(0.7)
                    .foregroundColor(style.primaryText.color)
                Text(macroName(macro))
                    .font(.caption)
                    .lineLimit(stacked ? nil : 1)
                    .minimumScaleFactor(0.7)
                    .foregroundColor(style.secondaryText.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        return Group {
            if stacked {
                VStack(spacing: style.spacing.s) { tiles }
            } else {
                HStack(spacing: style.spacing.s) { tiles }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var isStage2: Bool { SurfaceStyle.isStage2() }

    /// GP-0082 (D252): neue Oberfläche und Stufe 2, nur über `SurfaceStyle.isStage2`.
    private var stage2Card: Bool { Z2BarcodeResult.isOn() }

    private func baseGrams(of source: Source) -> Double {
        Z2BarcodeResult.baseGrams(servingGrams: servingGrams(of: source))
    }

    /// Stufe 2: „Je 100 g“ neben „Deine Menge“, ohne Ampel und ohne Wertung.
    private func compareColumns(_ source: Source, shown: NewBarcodeLogic.Amount) -> some View {
        let symbol: String = unitSymbol(of: source)
        let per100: NewBarcodeLogic.Amount = amount(of: source, grams: 100)
        let absent: Set<SurfaceMacro> = missing(in: source)
        let mine: String = effectiveGrams.map { amountText(of: source, grams: $0) } ?? "–"
        func column(_ title: String, _ value: NewBarcodeLogic.Amount) -> some View {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(title).font(.caption.weight(.semibold)).foregroundColor(style.secondaryText.color)
                Text("\(value.kcal.whole) \(T("np11.kcalUnit"))").font(.subheadline.weight(.semibold)).monospacedDigit()
                ForEach(style.macroOrder, id: \.self) { macro in
                    Text("\(macroName(macro)) \(MissingMacros.text(macro, in: absent, else: T("np11.macroG", macroValue(macro, value))))")
                        .font(.caption).monospacedDigit()
                }
            }
            .foregroundColor(style.primaryText.color)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: style.spacing.m) {
                column(T("s2.barcode.per100", symbol), per100)
                column(T("s2.barcode.yourAmount"), shown)
            }
            VStack(alignment: .leading, spacing: style.spacing.s) {
                column(T("s2.barcode.per100", symbol), per100)
                column(T("s2.barcode.yourAmount"), shown)
            }
        }
        .padding(style.spacing.s)
        .background(style.background.color.opacity(0.6), in: RoundedRectangle(cornerRadius: style.cardRadius))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("s2.barcode.compare.a11y", name(of: source), symbol,
                              "\(per100.kcal.whole) \(T("np11.kcalUnit"))", "\(shown.kcal.whole) \(T("np11.kcalUnit")), \(mine)"))
    }

    /// Menge vom letzten Mal aus dem lokalen Verlauf (nur Stufe 2); nil für ein noch nie eingetragenes Produkt.
    private func lastGrams(of source: Source) -> Double? {
        guard isStage2 else { return nil }
        let productName: String
        switch source {
        case .product(let product): productName = product.name
        case .own(let food): productName = food.name
        }
        let history = meals.map { meal in
            NewBarcodeLogic.HistoryEntry(name: meal.name, grams: meal.items.first?.grams ?? 0, date: meal.date, origin: meal.origin)
        }
        return NewBarcodeLogic.lastAmount(productName: productName, history: history)
    }

    private func macroValue(_ macro: SurfaceMacro, _ shown: NewBarcodeLogic.Amount) -> String {
        switch macro {
        case .protein: return shown.protein.oneDecimal
        case .carbs: return shown.carbs.oneDecimal
        case .fat: return shown.fat.oneDecimal
        }
    }

    private func macroName(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        }
    }

    private func amountCard(_ source: Source) -> some View {
        let symbol: String = unitSymbol(of: source)
        let serving: Double? = servingGrams(of: source)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("food.amount"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
            HStack(spacing: style.spacing.s) {
                Button {
                    grams = NewBarcodeLogic.stepped(grams ?? 100, up: false)
                    Haptics.tick()
                } label: {
                    Image(systemName: "minus.circle.fill").font(.title)
                        // DA-0027: Stufe 2 mindestens 44 x 44 pt Tippfläche.
                        .frame(minWidth: isStage2 ? 44 : nil, minHeight: isStage2 ? 44 : nil)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("np11.less"))
                Spacer(minLength: 0)
                TextField("100", value: $grams, format: .number.precision(.fractionLength(0...1)))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .font(.title2.weight(.bold).monospacedDigit())
                    .frame(width: gramsFieldWidth)
                Text(symbol)
                    .font(.headline)
                    .foregroundColor(style.secondaryText.color)
                Spacer(minLength: 0)
                Button {
                    grams = NewBarcodeLogic.stepped(grams ?? 100, up: true)
                    Haptics.tick()
                } label: {
                    Image(systemName: "plus.circle.fill").font(.title)
                        .frame(minWidth: isStage2 ? 44 : nil, minHeight: isStage2 ? 44 : nil)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("np11.more"))
            }
            .foregroundColor(style.primaryText.color)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: style.spacing.s) {
                    ForEach(Array(NewBarcodeLogic.choices(servingGrams: serving, lastGrams: lastGrams(of: source)).enumerated()), id: \.offset) { _, choice in
                        let selected: Bool = NewBarcodeLogic.isSelected(choice, grams: effectiveGrams ?? 0)
                        Button(choiceLabel(choice, source: source)) {
                            grams = choice.grams
                            Haptics.tick()
                        }
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, style.spacing.m)
                        .frame(minHeight: isStage2 ? 44 : 40)
                        .foregroundColor(selected ? style.primaryButtonText.color : style.primaryText.color)
                        .background(selected ? style.primaryButtonFill.color : style.secondaryButtonFill.color, in: Capsule())
                        .overlay(Capsule().stroke(style.cardBorder.color, lineWidth: 1))
                        // DA-0027: nur Stufe 2 sagt zusätzlich „ausgewählt“.
                        .accessibilityAddTraits(isStage2 && selected ? .isSelected : [])
                    }
                }
            }
            // GP-0082 (D252, Stufe 2): wie im Foto-Ergebnis Weniger/Passt/Mehr und eine Summenzeile.
            if stage2Card {
                let base: Double = baseGrams(of: source)
                Z2NudgeRow(itemName: name(of: source), selected: Z2BarcodeResult.selection(base: base, amount: grams),
                           enabled: base > 0) { pick in
                    Haptics.tick()
                    grams = Z2BarcodeResult.amount(base: base, step: pick)
                }
                Z2ItemSumRow(sum: Z2BarcodeResult.sum(grams: effectiveGrams, values: amount(of: source, grams: effectiveGrams ?? 0)), showsNumbers: true,
                             unit: symbol)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func choiceLabel(_ choice: NewBarcodeLogic.Choice, source: Source) -> String {
        let text: String = amountText(of: source, grams: choice.grams)
        switch choice.kind {
        case .lastTime: return T("s2.barcode.lastTime", text)
        case .serving:
            let named: String = servingName(of: source)
            return named.isEmpty ? T("food.serving", text) : T("np11.serving.named", named, text)
        case .twoServings: return T("food.servings2")
        case .hundred: return text
        }
    }

    private var slotCard: some View {
        HStack {
            Text(T("np11.slot"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
            Spacer(minLength: style.spacing.s)
            Picker(T("np11.slot"), selection: $slotID) {
                ForEach(slots) { slot in
                    Text(MealSlots.title(slot)).tag(slot.id)
                }
            }
            .pickerStyle(.menu)
            .tint(style.primaryText.color)
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .surfaceCard()
    }

    // MARK: Werte je Quelle

    private var effectiveGrams: Double? {
        guard let grams, grams > 0, grams.isFinite else { return nil }
        return NewBarcodeLogic.clamp(grams)
    }

    private func name(of source: Source) -> String {
        switch source {
        case .product(let product): return product.displayName
        case .own(let food): return food.displayName
        }
    }

    private func servingGrams(of source: Source) -> Double? {
        switch source {
        case .product(let product): return product.servingGrams
        case .own(let food): return food.hasServing ? food.servingGrams : nil
        }
    }

    private func servingName(of source: Source) -> String {
        switch source {
        case .product: return ""
        case .own(let food): return food.servingName
        }
    }

    /// K4: Nährwerte, die die Packung nicht nennt. Eigene Lebensmittel haben immer eigene Zahlen.
    private func missing(in source: Source) -> Set<SurfaceMacro> {
        switch source {
        case .product(let product): return product.missing
        case .own: return []
        }
    }

    private func unitSymbol(of source: Source) -> String {
        switch source {
        case .product(let product): return product.unit.symbol
        case .own(let food): return food.unit.symbol
        }
    }

    private func amountText(of source: Source, grams value: Double) -> String {
        switch source {
        case .product(let product): return product.amountText(value)
        case .own(let food): return food.amountText(value)
        }
    }

    private func sourceNote(_ source: Source) -> String {
        switch source {
        case .product(let product):
            return product.isUserCorrected ? T("np11.source.corrected") : T("np11.source.package")
        case .own:
            return T("np11.source.own")
        }
    }

    private func amount(of source: Source, grams value: Double) -> NewBarcodeLogic.Amount {
        switch source {
        case .product(let product):
            return NewBarcodeLogic.scaled(NewBarcodeLogic.Per100(kcal: product.kcal100, protein: product.protein100,
                                                                 carbs: product.carbs100, fat: product.fat100), grams: value)
        case .own(let food):
            let v: Nutrients = food.values(grams: value)
            return NewBarcodeLogic.Amount(kcal: v.kcal, protein: v.protein, carbs: v.carbs, fat: v.fat)
        }
    }

    private func makeMeal(_ source: Source, grams value: Double, date: Date) -> Meal {
        switch source {
        case .product(let product): return product.diaryMeal(amount: value, date: date)
        case .own(let food): return food.meal(grams: value, date: date)
        }
    }

    // MARK: Ablauf

    private func show(_ source: Source) {
        switch source {
        case .product(let product): grams = NewBarcodeLogic.defaultGrams(servingGrams: product.servingGrams)
        case .own(let food): grams = NewBarcodeLogic.defaultGrams(servingGrams: food.hasServing ? food.servingGrams : nil)
        }
        phase = .result(source)
    }

    private func restart() {
        code = ""
        invalidCode = false
        grams = nil
        scannerToken = UUID()
        phase = .scanning
    }

    private func lookup(_ raw: String) async {
        switch NewBarcodeLogic.step(code: raw, ownBarcodes: ownFoods.map(\.barcode)) {
        case .invalid:
            invalidCode = true
        case .ownFood(let index):
            // Eigene Lebensmittel zuerst: geht auch ohne Netz.
            guard ownFoods.indices.contains(index) else { return }
            invalidCode = false
            Haptics.success()
            show(.own(ownFoods[index]))
        case .lookUp(let digits):
            invalidCode = false
            phase = .loading
            do {
                let found = try await OpenFoodFacts.product(code: digits, language: language)
                Haptics.success()
                // Eigene Berichtigung zu diesem Code gilt vor den Werten der Datenbank.
                show(.product(ProductCorrections.apply(stored: corrections, to: found)))
            } catch OpenFoodFacts.LookupError.notFound {
                Haptics.warning()
                phase = .failed(code: digits, failure: .unknown)
            } catch {
                phase = .failed(code: digits, failure: .offline)
            }
        }
    }

    /// Wie im Blatt „Hinzufügen“: Doppeltipp bucht einmal, Konfliktfälle am Zieltag zuerst klären.
    private func requestBooking(_ source: Source) {
        guard let value = effectiveGrams else { return }
        let target = Z2EntryDay.draft(day: day, slotID: slotID)
        let bookingDay: Date = target.day
        let meal: Meal = makeMeal(source, grams: value, date: target.date)
        guard BookingGuard.shared.claimTap(meal.bookingTapKey) else { return }
        let kind: DayConflict = DayConflict.check(dayMeals: meals.on(bookingDay))
        if kind != .none {
            pendingMeal = meal
            conflict = BookingConflict(kind: kind, day: bookingDay)
            return
        }
        book(meal, resolution: .none)
    }

    private func book(_ meal: Meal, resolution: Booking.Resolution) {
        let draft = Z2EntryDay.draft(day: day, slotID: slotID)
        let booked: [Meal] = Booking.commit([meal], day: draft.day, slotID: draft.slotID, date: draft.date,
                                            resolution: resolution, context: context)
        guard !booked.isEmpty else { return }
        if !UndoBar.isActive() { Haptics.success() }  // GP-0085 (D255): Stufe 2 meldet das Speichern über Z2Haptics
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        dismiss()
        onFinished()
    }
}
