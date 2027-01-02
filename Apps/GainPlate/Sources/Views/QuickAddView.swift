import SwiftUI
import SwiftData
import PhotoCore

/// Reiter im Blatt „Eintragen“ (Vorlage MacroFactor, eigene Gestaltung): ein Blatt für alle Wege ohne Umweg.
enum LogTab: String, CaseIterable, Identifiable {
    case scan, search, ai, quick, library
    var id: String { rawValue }

    var title: String {
        switch self {
        case .scan: return T("log.tab.scan")
        case .search: return T("log.tab.search")
        case .ai: return T("log.tab.ai")
        case .quick: return T("log.tab.quick")
        case .library: return T("log.tab.library")
        }
    }

    var symbol: String {
        switch self {
        case .scan: return "barcode.viewfinder"
        case .search: return "magnifyingglass"
        case .ai: return "camera"
        case .quick: return "number"
        case .library: return "books.vertical"
        }
    }

    /// Eine Zeile „wozu“ unter der Methodenleiste.
    var purpose: String {
        switch self {
        case .scan: return T("astra2.tab.scan.d")
        case .search: return T("astra2.tab.search.d")
        case .ai: return T("astra2.tab.ai.d")
        case .quick: return T("astra2.tab.quick.d")
        case .library: return T("astra2.tab.library.d")
        }
    }

    /// Erster Reiter: vom Strichcode-Knopf „Scannen“, sonst „Suchen“. Nur für Bildschirmfotos: `-logTab quick`,
    /// und `-scrollTo dishes` öffnet „Bibliothek“ (Meine Gerichte). Liest UserDefaults direkt (ohne Hauptthread-Bindung).
    static func initial(for start: QuickAddView.Start) -> LogTab {
        if let raw = UserDefaults.standard.string(forKey: "logTab"), let tab = LogTab(rawValue: raw) { return tab }
        if UserDefaults.standard.string(forKey: "scrollTo") == "dishes" { return .library }
        // „Von Hand eintragen“ aus Tagesgrenze, Premium-Erklärung oder Fehler: gleich die eigenen Zahlen.
        if start == .manual { return .quick }
        if start == .barcode { return .scan }
        if start == .estimate { return .ai }
        // „+“ im Tagebuch (Start „all“): der zuletzt benutzte Weg, sonst Suchen. Suche mit Tastatur bleibt Suchen.
        if start == .all { return lastUsed() ?? .search }
        return .search
    }

    /// Schlüssel für den zuletzt benutzten Reiter (nur auf diesem Gerät).
    static let lastKey = "gain.log.lastTab"

    /// Zuletzt benutzter Reiter, nil wenn noch keiner gewählt wurde.
    static func lastUsed(_ defaults: UserDefaults = .standard) -> LogTab? {
        defaults.string(forKey: lastKey).flatMap { LogTab(rawValue: $0) }
    }

    /// Merkt sich den gewählten Reiter für das nächste Öffnen.
    static func remember(_ tab: LogTab, _ defaults: UserDefaults = .standard) {
        defaults.set(tab.rawValue, forKey: lastKey)
    }
}

/// Ein Blatt zum Eintragen (`EI`): oben „Für: Tag · Platz ▾“, Uhrzeit, „x / Ziel kcal“ und Schließen, darunter die
/// Reiter Scannen, Suchen, Foto/KI, Schnell und Bibliothek. Alle bisherigen Wege (Strichcode, Etikett, Suche,
/// Beschreiben, eigene Zahlen, Extras, Meine Gerichte, Favoriten) sind hier, dazu der Foto-Ablauf über `LogSheetRouter`.
/// Gebucht wird nur über `Booking.commit` (Buchungsvertrag V1). Im Modus „für Planung auswählen“ bucht nichts:
/// „Auswählen“ gibt die Wahl an den Planungs-Editor zurück.
struct QuickAddView: View {
    /// Womit das Blatt startet: alles, Suche mit Tastatur, gleich die Strichcode-Kamera (Eingabefeld auf „Heute“) oder
    /// die eigenen Zahlen (`manual`, Weg ohne KI nach Tagesgrenze, fehlendem Zugang oder Fehler, `NoEstimateWay`).
    enum Start: String, Identifiable {
        /// `estimate` (GP-0370): Reiter Foto/KI mit Speisekarte, Packung und Text.
        case all, search, barcode, manual, estimate
        var id: String { rawValue }
    }

    /// Eine Buchung, die auf die Antwort im Konfliktfall wartet (V2).
    private struct PendingBooking {
        let meals: [Meal]
        let close: Bool
        let asPlate: Bool
    }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    private let start: Start
    /// Rettungsweg nach missglückter Foto-Auswertung (G-16): Uhrzeit des Versuchs; das Blatt startet bei „Suchen“.
    private let rescueDate: Date?
    /// Planungs-Editor: die Wahl geht hierhin zurück, nichts wird gebucht.
    private let onPick: ((Meal) -> Void)?
    /// „Gegessen eintragen“ an einer Planposition mit Werten: Portion gleich zum Bestätigen.
    private let initialPortion: PortionDraft?
    @State private var tab: LogTab
    @State private var steps = PageSteps()
    @State private var draft: BookingDraft
    @State private var toast: String?
    @State private var showPlate = false
    @State private var portion: PortionDraft?
    @State private var didOpenPortion = false
    @State private var conflict: BookingConflict?
    @State private var pending: PendingBooking?
    @State private var adjustSum: SheetDay?
    @State private var planningFuture = false
    /// Neue Gestaltung „Mahlzeiten“: Weg zu den eingebauten Gerichten, für dieselbe Mahlzeit.
    private let offersDishList: Bool
    @State private var showDishList = false
    private var plate: PlateDraft { PlateDraft.shared }

    /// - Parameters:
    ///   - day: Tag aus dem Tagebuch (G-25); nie ein künftiger Tag im Modus eintragen.
    ///   - slotID: Mahlzeitenplatz („+“ an einem Platz im Tagebuch).
    ///   - mode: `.pick` = für Planung auswählen (bucht nie).
    ///   - planItemID, planDay: Planposition, die mit dieser Buchung erledigt wird.
    init(start: Start = .all, rescueDate: Date? = nil, day: Date? = nil, slotID: String? = nil, time: Date? = nil,
         mode: BookingMode = .log, planItemID: UUID? = nil, planDay: Date? = nil, initialPortion: PortionDraft? = nil,
         offersDishList: Bool = false, onPick: ((Meal) -> Void)? = nil) {
        self.offersDishList = offersDishList
        self.start = start
        self.rescueDate = rescueDate
        self.onPick = onPick
        self.initialPortion = initialPortion
        // Paket P7: Diktat von der Uhr wartet → gleich „Foto · Text“, Uhrzeit des Diktats (nur beim freien Eintragen).
        let voice: WatchVoiceNote? = (mode == .log && rescueDate == nil && day == nil && slotID == nil && time == nil
                                      && planItemID == nil && initialPortion == nil) ? WatchVoiceInbox.peek() : nil
        _tab = State(initialValue: rescueDate == nil ? (voice == nil ? LogTab.initial(for: start) : .ai) : .search)
        let chosenTime: Date? = rescueDate ?? time ?? voice?.date
        let booking = BookingDraft(day: day, slotID: slotID, time: chosenTime, mode: mode, planItemID: planItemID, planDay: planDay)
        _draft = State(initialValue: booking)
    }

    private var isPicking: Bool { draft.mode == .pick }

    /// „Für einen künftigen Tag planen“ im Kopf (nur beim freien Eintragen).
    private var planFutureAction: (() -> Void)? {
        if draft.isFixed { return nil }
        return { planningFuture = true }
    }
    private var date: Date { draft.date }

    private var dayMeals: [Meal] { meals.on(draft.day) }
    private var target: Double { planStore.plan?.kcalTarget(on: draft.day) ?? 2500 }

    var body: some View {
        NavigationStack(path: $steps.path) {
            VStack(spacing: 0) {
                if rescueDate != nil { rescueNote }
                BookingHeader(onPlanFuture: planFutureAction)
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                tabBar
                Divider()
                if offersDishList, !isPicking, tab == .search || tab == .library { dishListRow }
                content
            }
            .sheet(isPresented: $showDishList) {
                NewSearchSheet(onFinished: { dismiss() }, initialTab: .dishes, day: draft.day, slotID: draft.slotID)
            }
            .onChange(of: tab) { _, new in LogTab.remember(new) }
            .pageSteps()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                // Teller nur beim Eintragen; beim Planen wird genau eine Sache ausgewählt.
                if !isPicking {
                    PlateBar(collecting: Binding(get: { plate.collecting }, set: { plate.collecting = $0 }), items: plate.items) {
                        showPlate = true
                    }
                }
            }
            .sheet(isPresented: $showPlate) {
                PlateSheet(items: Binding(get: { plate.items }, set: { plate.items = $0 }),
                           onLogSeparately: logPlateSeparately, onLogTogether: logPlateTogether) {
                    plate.clear()
                }
            }
            .sheet(item: $portion) { item in
                PortionConfirmSheet(draft: item) { meal in insert(meal, close: true) }
            }
            .sheet(item: $adjustSum) { target in
                DaySummarySheet(day: target.day)
            }
            .sheet(isPresented: $planningFuture) {
                // Derselbe Planungs-Editor wie im Tagebuch und unter „Feste Mahlzeiten“ (G-44).
                PlanMealEditor(route: .new(from: .logSheet, day: PlanEditorRoute.tomorrow(), slotID: draft.slotID))
            }
            .bookingConflictDialog($conflict, onBook: { resolution in
                guard let waiting = pending else { return }
                pending = nil
                book(waiting.meals, close: waiting.close, asPlate: waiting.asPlate, resolution: resolution)
            }, onAdjustSum: { day in
                pending = nil
                adjustSum = SheetDay(day: day)
            })
            .task {
                // Nur Bildschirmfotos: `-shotPlate YES` legt die letzten drei verschiedenen Einträge auf den Teller.
                if ScreenshotSupport.showsPlate, plate.items.isEmpty {
                    let logged = meals.filter { !$0.isDaySummary }
                    let picks = LogHistory.recent(names: logged.map(\.name), dates: logged.map(\.date), limit: 3).map { logged[$0] }
                    for meal in picks { plate.add(meal, day: draft.day, slotID: draft.slotID) }
                    showPlate = !plate.items.isEmpty
                }
                // „Zum Teller“ im Foto-Ergebnis: der Teller ist gleich offen.
                if plate.openRequested {
                    plate.openRequested = false
                    showPlate = !plate.items.isEmpty
                }
                // Paket P1 Nr. 7: Einstellung „Erst auf den Teller sammeln“.
                if EntryPrefs.plateFirst(), !isPicking, plate.items.isEmpty { plate.collecting = true }
                if let initialPortion, !didOpenPortion {
                    didOpenPortion = true
                    portion = initialPortion
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.bold))
                            .frame(width: 32, height: 32)
                            .background(Color(uiColor: .secondarySystemBackground), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                }
                ToolbarItem(placement: .principal) {
                    // Zahlenarm und Schutzfall: kein Zähler (keine Summe, kein Ziel; Schutzmatrix V3).
                    if isPicking {
                        planningBadge
                    } else if EntryNumbers.inRows(plan: planStore.plan, fewNumbers: fewNumbers) {
                        counter
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    // Zeit-Knopf: Uhrzeit des Eintrags am gewählten Tag (heute nie später als jetzt).
                    if !isPicking {
                        DatePicker(T("log.time"), selection: Binding(get: { draft.time }, set: { draft.setTime($0) }),
                                   displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .accessibilityLabel(T("log.time"))
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if let toast {
                    Label(toast, systemImage: "checkmark.circle.fill")
                        .font(GPText.section.font)
                        .lineLimit(2)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.regularMaterial, in: Capsule())
                        .padding(.horizontal, 20)
                        // Über der Teller-Leiste.
                        .padding(.bottom, 76)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .environment(draft)
        .environment(steps)
        // Ganz deckend: ohne halbe Höhe scheint „Heute“ nicht mehr durch (Urteil Runde 1, Punkt 8).
        .presentationDetents([.large])
        // Ruhiger, deckender Hintergrund statt durchscheinendem Glas (Gegenprüfung 3).
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
    }

    /// Nach einem Fehler beim Foto: ruhig sagen, was passiert ist und dass die Uhrzeit bleibt (G-16).
    private var rescueNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("rescue.title"), systemImage: "wifi.exclamationmark")
                .font(GPText.section.font)
            Text(T("rescue.body", date.shown(date: .omitted, time: .shortened)))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Z2Motion.change { tab = .quick }
                Haptics.tick()
            } label: {
                Label(T("rescue.quick"), systemImage: "bolt")
                    .font(GPText.section.font)
                    .frame(minHeight: 44)
            }
            .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    /// Für Planung auswählen: statt Zähler nur ein Hinweis. Geplantes zählt nicht, also auch kein „x / Ziel“.
    private var planningBadge: some View {
        Label(T("book4.pick.badge"), systemImage: "calendar.badge.clock")
            .font(GPText.section.font)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(uiColor: .secondarySystemBackground), in: Capsule())
    }

    /// „640 / 2.870 kcal“ für den Tag des Eintrags; zählt nach jedem „+“ sofort mit. Mit Schätzungen im Tag
    /// „ca. 1.600 / 3.210 kcal“, gerundet wie im Tagebuch (Prüfer 2.12.2026, Punkt 2).
    private var counter: some View {
        let eaten: Double = dayMeals.totals.kcal
        let estimate: Bool = dayMeals.hasEstimates
        return Text(ApproxDisplay.counterText(eaten: eaten, target: target, estimate: estimate))
            .font(GPText.section.font.monospacedDigit())
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(uiColor: .secondarySystemBackground), in: Capsule())
            .overlay { Capsule().strokeBorder(GPNutrient.kcal.color.opacity(0.35), lineWidth: 1) }
            .accessibilityLabel(ApproxDisplay.counterA11y(eaten: eaten, target: target, estimate: estimate))
    }

    /// Zu den eingebauten Gerichten, für Tag und Mahlzeit dieses Blatts.
    private var dishListRow: some View {
        Button { showDishList = true } label: {
            HStack(spacing: 8) {
                Text(T("z2b.meals.dishes"))
                    .font(.body)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Methodenleiste (G-44, Gegenlesen Aufgaben-2): alle fünf Wege auf einen Blick, ohne seitliches Rollen, jeder mit
    /// Namen statt nur Symbol; darunter in einer Zeile, wozu der gewählte Weg da ist („Foto · Text“ = KI-Schätzung aus
    /// Foto, Beschreibung oder Link; „Zahlen“ = eigene Zahlen und feste Extras, früher nur ein Blitz).
    private var tabBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                ForEach(LogTab.allCases) { item in
                    tabButton(item)
                }
            }
            Text(tab.purpose)
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private func tabButton(_ item: LogTab) -> some View {
        let on: Bool = tab == item
        return Button {
            Z2Motion.change { tab = item }
            Haptics.tick()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: item.symbol)
                    .font(.body.weight(.semibold))
                Text(item.title)
                    .font(GPText.caption.font)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .gpChoice(on)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityHint(item.purpose)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .scan:
            LogScanTab(date: date) { meal in insert(meal, close: true) }
        case .search:
            LogSearchTab(date: date, focusOnStart: start == .search) { meal, close in insert(meal, close: close) }
        case .ai:
            LogAITab(date: date, showsModes: !isPicking, onPhoto: startPhoto,
                     onBook: { list, asPlate in insertConfirmed(list, asPlate: asPlate) },
                     onWay: { way in showWay(way) }) { meal in insert(meal, close: true) }
        case .quick:
            if Z2QuickEntry.isOn() {
                Z2QuickEntryView(date: date) { meal in insert(meal, close: true) }
            } else {
                LogQuickTab(date: date) { meal in insert(meal, close: true) }
            }
        case .library:
            LogLibraryTab(date: date) { meal, close in insert(meal, close: close) }
        }
    }

    /// Weg ohne KI (Tagesgrenze, kein Zugang, Fehler bei „Beschreiben“): im selben Blatt zum passenden Reiter.
    private func showWay(_ way: NoEstimateWay) {
        Z2Motion.change { tab = way.tab }
        Haptics.tick()
    }

    /// Foto-Ablauf des Kerns: Blatt schließen, `RootView` öffnet danach die Kamera mit Tag und Platz dieses Entwurfs.
    private func startPhoto() {
        // Planen: Ein Foto zeigt, was jetzt auf dem Teller liegt. Geplantes kommt über Beschreiben, Suche oder Bibliothek.
        if isPicking {
            showToast(T("plan3.noPhoto"))
            return
        }
        LogTab.remember(.ai)
        PhotoTarget.set(day: draft.day, slotID: draft.slotID)
        LogSheetRouter.shared.wantsPhoto = true
        dismiss()
    }

    /// Ein Eintrag ist gewählt. Planen: zurückgeben, nichts buchen. Teller: sammeln. Sonst genau einmal buchen; „+“ in
    /// Listen lässt das Blatt offen (mehrere Dinge nacheinander) und zeigt kurz, wo es gelandet ist.
    private func insert(_ meal: Meal, close: Bool) {
        if isPicking {
            // „Auswählen“ bucht nie (V1): die Wahl geht an den Planungs-Editor.
            onPick?(meal)
            Haptics.tick()
            dismiss()
            return
        }
        if plate.collecting {
            // Teller: erst sammeln, eingetragen wird nach dem Prüfen.
            plate.add(meal, day: draft.day, slotID: draft.slotID)
            Haptics.tick()
            showToast(T("lib7.plate.added", meal.name))
            return
        }
        // Buchungsregel (G-24): Doppeltipp bucht einmal; der Ersatzweg nach einem Foto ohne Ergebnis bucht unter dem
        // Schlüssel desselben Entwurfs, damit ein spätes Ergebnis keine zweite Buchung erzeugt.
        guard BookingGuard.shared.claimTap(meal.bookingTapKey) else { return }
        if let key = ScanRescue.shared.rescueKey {
            guard BookingGuard.shared.claimDraft(key) else { return }
            ScanRescue.shared.rescueKey = nil
        }
        request([meal], close: close, asPlate: false)
    }

    /// Bestätigte Treffer aus Speisekarte oder Packungen (48, 49): gesammelt wie andere Einträge, sonst genau einmal
    /// gebucht (Buchungsvertrag V1). Beim Planen gibt es die Foto-Arten nicht.
    private func insertConfirmed(_ list: [Meal], asPlate: Bool) {
        guard !list.isEmpty, !isPicking else { return }
        if plate.collecting {
            for meal in list { plate.add(meal, day: draft.day, slotID: draft.slotID) }
            Haptics.tick()
            return
        }
        guard let first = list.first, BookingGuard.shared.claimTap(first.bookingTapKey) else { return }
        request(list, close: true, asPlate: asPlate)
    }

    /// Konfliktfall am Zieltag zuerst klären (V2), sonst gleich buchen.
    private func request(_ list: [Meal], close: Bool, asPlate: Bool) {
        let kind = DayConflict.check(dayMeals: meals.on(draft.day))
        if kind != .none {
            pending = PendingBooking(meals: list, close: close, asPlate: asPlate)
            conflict = BookingConflict(kind: kind, day: draft.day)
            return
        }
        book(list, close: close, asPlate: asPlate, resolution: .none)
    }

    private func book(_ list: [Meal], close: Bool, asPlate: Bool, resolution: Booking.Resolution) {
        let booked = Booking.commit(list, day: draft.day, slotID: draft.slotID, date: draft.date,
                                    planItemID: draft.planItemID, planDay: draft.planDay, asPlate: asPlate,
                                    resolution: resolution, context: context)
        guard !booked.isEmpty else { return }
        if !UndoBar.isActive() { Haptics.success() }  // GP-0085 (D255): Stufe 2 meldet das Speichern über Z2Haptics
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        if asPlate {
            plate.clear()
            showPlate = false
            // Erst das Teller-Blatt schließen, dann das Blatt „Eintragen“.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { dismiss() }
        } else if close || draft.planItemID != nil {
            dismiss()
        } else {
            let slot = MealSlots.title(forID: draft.slotID, in: MealSlots.load())
            showToast(T("book4.added", booked.first?.name ?? "", slot))
        }
    }

    private func showToast(_ text: String) {
        Z2Motion.change { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            if toast == text { Z2Motion.change { toast = nil } }
        }
    }

    /// Teller: jedes Teil als eigener Eintrag (zusammen rückgängig zu machen), dann Blatt zu.
    private func logPlateSeparately() {
        // Doppeltipp auf „Ins Tagebuch eintragen“: Der Teller ist nach dem ersten Tipp leer, es bucht nichts zweimal.
        guard !plate.items.isEmpty else { return }
        let list = Plate.separate(plate.items, date: draft.date)
        plate.items = []
        request(list, close: true, asPlate: true)
    }

    /// Teller: alles als eine Mahlzeit mit Zutaten, dann Blatt zu.
    private func logPlateTogether(_ name: String) {
        guard !plate.items.isEmpty else { return }
        let meal = Plate.combined(plate.items, name: name, date: draft.date)
        plate.items = []
        request([meal], close: true, asPlate: true)
    }
}

/// Eine Zeile Nährwerte wie bei MacroFactor: „250 kcal · E 20 · F 8 · K 25“ (Gramm). Nur feste Zahlen.
struct MacroLine: View {
    let kcal: Double
    let protein: Double
    let fat: Double
    let carbs: Double

    var body: some View {
        Text(T("log.macros", kcal.whole, protein.whole, fat.whole, carbs.whole))
            .font(GPText.caption.font.monospacedDigit())
            .foregroundStyle(Color.surfaceSecondary)
    }
}

/// „+“ rechts in einer Zeile: trägt mit einem Tipp ein.
struct QuickPlusButton: View {
    @Environment(\.theme) private var theme
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
                .frame(width: 32, height: 32)
                .background(Color(uiColor: .tertiarySystemFill), in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(T("log.plus.a11y", label))
    }
}

/// Zeile für eine schon gegessene Mahlzeit (Verlauf, Lebensmittel): Name, Werte wie im Tagebuch, „+“.
struct LoggedMealRow: View {
    let meal: Meal
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Text(meal.name).lineLimit(2)
                if meal.isEstimate {
                    // Eine Schätzung bleibt eine Spanne, auch im Verlauf.
                    Text("\(meal.kcalText) · \(meal.proteinCompact) \(T("macro.proteinShort"))")
                        .font(GPText.caption.font.monospacedDigit())
                        .foregroundStyle(Color.surfaceSecondary)
                } else {
                    MacroLine(kcal: meal.kcal, protein: meal.protein, fat: meal.fat, carbs: meal.carbs)
                }
                OriginLabel(meal: meal)
            }
            Spacer(minLength: 4)
            QuickPlusButton(label: meal.name, action: onAdd)
        }
    }
}

// MARK: - Suchen

/// Suche: zuerst der eigene Verlauf (zuletzt Eingetragenes), dann Open Food Facts mit vier Werten je Portion und „+“.
struct LogSearchTab: View {
    let date: Date
    let focusOnStart: Bool
    let onAdd: (Meal, Bool) -> Void

    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]
    @Query(sort: \OwnFood.name) private var ownFoods: [OwnFood]
    @Query(sort: \OwnDish.created, order: .reverse) private var dishes: [OwnDish]
    @State private var query = ScreenshotSupport.foodSearch ?? ""
    @State private var results: [FoodProduct] = []
    @State private var state: FoodLookupSection.LookupState = .idle
    /// Suchwort der letzten Suche: die Meldung „Nichts gefunden“ nennt es.
    @State private var searchedQuery = ""
    @State private var selected: FoodProduct?
    @State private var didStart = false
    @State private var hiddenSuggestions = TimeSuggestions.hidden()
    @State private var amountFood: OwnFood?
    @State private var amountDish: OwnDish?
    /// „+“ an Favorit, Verlauf oder Vorschlag: erst die Portion bestätigen (Fassung 2, G-24).
    @State private var portion: PortionDraft?
    @FocusState private var searchFocused: Bool

    private var language: String { Locale.current.language.languageCode?.identifier ?? "de" }

    /// Ohne nachträgliche Tagessummen aus dem Tagebuch: die sind kein Lebensmittel.
    private var history: [Meal] {
        let logged = meals.filter { !$0.isDaySummary }
        return LogHistory.recent(names: logged.map(\.name), dates: logged.map(\.date), query: query).map { logged[$0] }
    }

    /// „Passt zu dieser Uhrzeit“: aus dem eigenen Verlauf zur gewählten Uhrzeit (nicht im Schutzfall).
    private var suggestions: [Meal] {
        guard query.isEmpty, Protection.showsTimeSuggestions(plan: planStore.plan) else { return [] }
        let logged = meals.filter { !$0.isDaySummary }
        return TimeSuggestions.pick(names: logged.map(\.name), dates: logged.map(\.date), at: date, hidden: hiddenSuggestions)
            .map { logged[$0] }
    }

    private var matchingFoods: [OwnFood] {
        query.isEmpty ? [] : ownFoods.filter { LibrarySearch.matches($0.displayName, query: query) }
    }

    private var matchingDishes: [OwnDish] {
        query.isEmpty ? [] : dishes.filter { LibrarySearch.matches($0.name, query: query) }
    }

    var body: some View {
        Form {
            searchField
            if query.isEmpty && !favorites.isEmpty {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(FavoriteOrder.sorted(favorites)) { favorite in
                                FavoriteChip(favorite: favorite) { portion = FavoriteTap.portion(for: favorite, date: date) }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                } header: {
                    Text(T("log.lib.favorites"))
                } footer: {
                    Text(T(Stage2Wording.key("lib7.search.favorites.footer")))
                }
            }
            if !suggestions.isEmpty {
                Section {
                    ForEach(suggestions) { meal in
                        LoggedMealRow(meal: meal) { portion = PortionDraft(meal: meal.repeated(at: date)) }
                            .swipeActions {
                                Button(T("lib7.suggest.hide")) {
                                    TimeSuggestions.hide(meal.name)
                                    hiddenSuggestions = TimeSuggestions.hidden()
                                }
                                .tint(.gray)
                            }
                    }
                } header: {
                    Text(T("lib7.suggest.title", date.shown(date: .omitted, time: .shortened)))
                } footer: {
                    Text(T("lib7.suggest.footer"))
                }
            }
            if !matchingFoods.isEmpty || !matchingDishes.isEmpty {
                Section(T("lib7.search.mine")) {
                    ForEach(matchingFoods) { food in
                        LibraryRow(symbol: "carrot", title: food.displayName, detail: food.per100Text,
                                   onOpen: { amountFood = food },
                                   onAdd: { amountFood = food })
                    }
                    ForEach(matchingDishes) { dish in
                        LibraryRow(symbol: dish.displaySymbol, title: dish.name, detail: dish.libraryDetail, note: dish.libraryNote,
                                   onOpen: { amountDish = dish },
                                   onAdd: { amountDish = dish })
                    }
                }
            }
            searchResults
        }
        .sheet(item: $amountFood) { food in
            AmountSheet.food(food) { grams in onAdd(food.meal(grams: grams, date: date), true) }
        }
        .sheet(item: $amountDish) { dish in
            AmountSheet.dish(dish) { grams in onAdd(dish.meal(grams: grams, date: date), true) }
        }
        .sheet(item: $selected) { product in
            PortionSheet(product: product) { grams in onAdd(product.diaryMeal(amount: grams, date: date), true) }
        }
        .sheet(item: $portion) { item in
            PortionConfirmSheet(draft: item) { meal in onAdd(meal, false) }
        }
        .onAppear {
            guard !didStart else { return }
            didStart = true
            if focusOnStart {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { searchFocused = true }
            }
        }
        .task {
            // Nur Bildschirmfotos: `-foodSearch Skyr` sucht gleich los (echte Daten von Open Food Facts),
            // `-logDetail YES` öffnet danach den ersten Treffer mit allen Nährwerten.
            if !query.isEmpty, results.isEmpty {
                await search()
                if UserDefaults.standard.bool(forKey: "logDetail") { selected = results.first }
            }
        }
    }

    private var searchField: some View {
            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Color.surfaceSecondary)
                    TextField(T("food.placeholder"), text: $query)
                        .focused($searchFocused)
                        .submitLabel(.search)
                        .autocorrectionDisabled()
                        .onSubmit { Task { await search() } }
                    if state == .loading { ProgressView() }
                }
                switch state {
                case .empty: hint(T("food.empty.query", searchedQuery))
                case .notFound: hint(T("food.notFound"))
                case .offline: hint(T("food.offline"))
                case .idle, .loading: EmptyView()
                }
            } footer: {
                if results.isEmpty { Text(T("log.search.footer")) }
            }
    }

    @ViewBuilder
    private var searchResults: some View {
            if !history.isEmpty {
                Section(query.isEmpty ? T("log.recent") : T("log.recentMatches")) {
                    ForEach(history) { meal in
                        LoggedMealRow(meal: meal) { portion = PortionDraft(meal: meal.repeated(at: date)) }
                    }
                }
            }
            // Paket P2: Grundlebensmittel ohne Netz (USDA), beim Tippen, vor Open Food Facts.
            BasicFoodSection(query: query) { selected = $0 }
            if !results.isEmpty {
                Section {
                    ForEach(results.prefix(20)) { product in
                        ProductRow(product: product,
                                   onOpen: { selected = product },
                                   // „+“ öffnet die Portion zum Bestätigen, nie blind buchen (Fassung 2, G-24).
                                   onAdd: { selected = product })
                    }
                } header: {
                    Text(T("log.database"))
                } footer: {
                    Text(T("food.footer"))
                }
            }
    }

    private func hint(_ text: String) -> some View {
        Text(text).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
    }

    private func search() async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.count >= 2 else { return }
        searchedQuery = q
        state = .loading
        do {
            // Eine Strichcode-Nummer im Suchfeld wird direkt nachgeschlagen.
            if OpenFoodFacts.isValidBarcode(q) {
                let product = try await OpenFoodFacts.product(code: q, language: language)
                guard searchedQuery == q else { return }
                results = [product]
                selected = product
            } else {
                let found = try await OpenFoodFacts.search(q, language: language, region: Locale.current.region?.identifier)
                // Inzwischen wurde etwas anderes gesucht: Die alte Antwort überschreibt die neue nicht.
                guard searchedQuery == q else { return }
                results = found
            }
            state = results.isEmpty ? .empty : .idle
        } catch OpenFoodFacts.LookupError.notFound {
            guard searchedQuery == q else { return }
            results = []
            state = .notFound
        } catch {
            guard searchedQuery == q else { return }
            results = []
            state = .offline
        }
    }
}

/// Treffer aus Open Food Facts: Name, Marke, vier Werte für eine Portion (laut Packung, sonst 100 g) und „+“.
struct ProductRow: View {
    let product: FoodProduct
    let onOpen: () -> Void
    let onAdd: () -> Void

    var body: some View {
        let grams = product.defaultGrams
        let a = product.amount(grams: grams)
        HStack(spacing: 8) {
            Button(action: onOpen) {
                // Paket P2: Symbol je Lebensmittel und Nutri-Score (neutral, ohne Farbe).
                HStack(spacing: 10) {
                    FoodIconView(symbol: FoodIcons.symbol(for: product), label: FoodIcons.label(for: product))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(product.name).foregroundStyle(.primary).lineLimit(2)
                        MacroLine(kcal: a.kcal, protein: a.protein, fat: a.fat, carbs: a.carbs)
                        HStack(spacing: 6) {
                            Text(product.brand.isEmpty ? product.amountText(grams) : "\(product.brand) · \(product.amountText(grams))")
                                .font(GPText.caption.font)
                                .foregroundStyle(Color.surfaceSecondary)
                            NutriScoreBadge(grade: product.nutriScore)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("log.product.hint"))
            QuickPlusButton(label: product.name, action: onAdd)
        }
    }
}

// MARK: - Scannen

/// Scannen: Strichcode oder Nährwert-Etikett direkt im Blatt, darunter die Nummer zum Eintippen.
struct LogScanTab: View {
    enum Mode: String, CaseIterable, Identifiable {
        case barcode, label
        var id: String { rawValue }
        var title: String { self == .barcode ? T("log.scan.barcode") : T("log.scan.label") }
    }

    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @Query(sort: \OwnFood.name) private var ownFoods: [OwnFood]
    /// Eigene Berichtigungen von Strichcode-Werten (nur auf diesem iPhone, Entscheidung 2.12.2026).
    @Query private var corrections: [ProductCorrection]
    let date: Date
    let onAdd: (Meal) -> Void
    /// Kamera abgelehnt (V1): eigener Zustand, Nummer eintippen bleibt.
    @FocusState private var codeFocused: Bool

    /// Neues eigenes Lebensmittel aus einem unbekannten Strichcode (G-26).
    struct NewFood: Identifiable {
        let id = UUID()
        let draft: OwnFoodDraft
    }

    @State private var mode: Mode = .barcode
    @State private var code = ""
    @State private var state: FoodLookupSection.LookupState = .idle
    @State private var selected: FoodProduct?
    /// Eigenes Lebensmittel zum Code gefunden oder eben angelegt: Menge wählen.
    @State private var ownFood: OwnFood?
    /// Strichcode, den weder die eigenen Lebensmittel noch Open Food Facts kennen.
    @State private var unknownCode: String?
    @State private var newFood: NewFood?
    @State private var savedFood: OwnFood?
    /// Neuer Wert = Kamera neu starten (nach „nicht gefunden“ oder wenn die Mengen-Auswahl ohne Eintrag zugeht).
    @State private var scannerToken = UUID()

    private var language: String { Locale.current.language.languageCode?.identifier ?? "de" }

    var body: some View {
        Form {
            Section {
                Picker(T("log.scan.mode"), selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                camera
                Text(mode == .barcode ? T("log.scan.barcodeHint") : T("label.hint"))
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Section {
                HStack {
                    Image(systemName: "keyboard").foregroundStyle(Color.surfaceSecondary)
                    TextField(T("log.code.placeholder"), text: $code)
                        .keyboardType(.numberPad)
                        .focused($codeFocused)
                        .onSubmit { Task { await lookup(code) } }
                    if state == .loading { ProgressView() }
                }
                Button(T("log.code.lookup")) { Task { await lookup(code) } }
                    .disabled(!OpenFoodFacts.isValidBarcode(code.trimmingCharacters(in: .whitespaces)) || state == .loading)
                switch state {
                case .notFound: hint(T("food.notFound"))
                case .offline: hint(T("food.offline"))
                case .idle, .loading, .empty: EmptyView()
                }
                if state == .notFound || state == .offline {
                    Button(T("log.scan.again")) {
                        state = .idle
                        unknownCode = nil
                        scannerToken = UUID()
                    }
                }
            } header: {
                Text(T("log.code.title"))
            } footer: {
                Text(T("food.footer"))
            }
            if let unknownCode { createSection(unknownCode) }
        }
        .sheet(item: $selected, onDismiss: { scannerToken = UUID() }) { product in
            PortionSheet(scanned: product) { shown, grams in onAdd(shown.diaryMeal(amount: grams, date: date)) }
        }
        .sheet(item: $ownFood, onDismiss: { scannerToken = UUID() }) { food in
            AmountSheet.food(food) { grams in onAdd(food.meal(grams: grams, date: date)) }
        }
        .sheet(item: $newFood, onDismiss: {
            // Gespeichert: gleich die Menge wählen; die gemerkte Portion („1 Riegel = 45 g“) steht als Knopf bereit.
            if let food = savedFood {
                savedFood = nil
                unknownCode = nil
                state = .idle
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { ownFood = food }
            }
        }) { request in
            NavigationStack {
                OwnFoodEditor(food: nil, draft: request.draft, isPage: false) { saved in savedFood = saved }
            }
        }
        .onChange(of: mode) { _, new in
            state = .idle
            if new == .barcode { unknownCode = nil }
            scannerToken = UUID()
        }
        .onAppear {
            // Nur Bildschirmfotos (Aufgabe a, `-taskShot a-portion`): Code erkannt, Portion für den Platz offen.
            guard ScreenshotSupport.taskShot == "a-portion", selected == nil else { return }
            code = TaskShots.scanCode
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { selected = TaskShots.scanProduct }
        }
    }

    /// Unbekannter Strichcode (G-26): selbst anlegen, mit Code, oder die Werte gleich vom Etikett lesen.
    private func createSection(_ code: String) -> some View {
        Section {
            Button {
                newFood = NewFood(draft: BarcodeOutcome.newFoodDraft(code: code))
            } label: {
                Label(T("g25.unknown.create"), systemImage: "square.and.pencil")
            }
            if BarcodeScanner.isAvailable && mode == .barcode {
                Button {
                    mode = .label
                    unknownCode = code
                } label: {
                    Label(T("g25.unknown.label"), systemImage: "text.viewfinder")
                }
            }
        } header: {
            Text(T("g25.unknown.title", code))
        } footer: {
            Text(T("g25.unknown.d"))
        }
    }

    @ViewBuilder
    private var camera: some View {
        if BarcodeScanner.isAvailable && CameraGate.access == .denied {
            // Kamera ist aus (V1, auch für den Scanner): erlauben oder die Nummer eintippen.
            VStack(alignment: .leading, spacing: 10) {
                Label(T("book4.cam.title"), systemImage: "camera.badge.ellipsis")
                    .font(GPText.section.font)
                Text(T("book4.cam.scanner.body"))
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Button(T("book4.cam.typeNumber")) { codeFocused = true }
                        .buttonStyle(.borderedProminent)
                        .tint(theme.accent)
                    Button(T("book4.cam.settings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(.bordered).tint(Color.primary)
                }
                .font(GPText.body.font)
            }
            .padding(.vertical, 6)
        } else if BarcodeScanner.isAvailable {
            Group {
                if mode == .barcode {
                    BarcodeScanner { found in
                        code = found
                        Task { await lookup(found) }
                    }
                } else {
                    LabelScanner { values in
                        // Etikett zu einem unbekannten Strichcode: als eigenes Lebensmittel mit Code anlegen (G-26).
                        if let unknownCode {
                            newFood = NewFood(draft: BarcodeOutcome.newFoodDraft(code: unknownCode, label: values))
                        } else {
                            selected = .fromLabel(values)
                        }
                    }
                }
            }
            .id(scannerToken)
            .overlay(alignment: .topTrailing) {
                if mode == .barcode { TorchButton() }
            }
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
        } else {
            // Simulator oder ältere Geräte: keine Live-Kamera, die Nummer lässt sich unten eintippen.
            VStack(spacing: 10) {
                Image(systemName: mode == .barcode ? "barcode.viewfinder" : "text.viewfinder")
                    .font(.largeTitle)
                    .foregroundStyle(Color.surfaceSecondary)
                Text(T("log.scan.unavailable"))
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 180)
        }
    }

    private func hint(_ text: String) -> some View {
        Text(text).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
    }

    private func lookup(_ raw: String) async {
        let value = OwnFoodBarcode.normalized(raw)
        // Zuerst die eigenen Lebensmittel (G-26): einmal angelegt, wird der Code danach sofort erkannt, auch ohne Netz.
        switch BarcodeOutcome.first(code: value, ownBarcodes: ownFoods.map(\.barcode)) {
        case .invalid:
            return
        case .ownFood(let index):
            guard ownFoods.indices.contains(index) else { return }
            state = .idle
            unknownCode = nil
            ownFood = ownFoods[index]
            Haptics.success()
            return
        case .lookUp:
            break
        }
        state = .loading
        do {
            let found = try await OpenFoodFacts.product(code: value, language: language)
            state = .idle
            unknownCode = nil
            // Eigene Berichtigung zu diesem Code gilt vor den Werten der Datenbank („von dir berichtigt“).
            selected = ProductCorrections.apply(stored: corrections, to: found)
            Haptics.success()
        } catch OpenFoodFacts.LookupError.notFound {
            state = .notFound
            unknownCode = value
            Haptics.warning()
        } catch {
            state = .offline
            unknownCode = value
        }
    }
}

// MARK: - Foto/KI

/// Foto/KI: der Foto-Ablauf (Kamera, bis zu vier Fotos, ehrliche Spanne) und „Beschreiben“ per Text.
struct LogAITab: View {
    @Environment(\.theme) private var theme
    let date: Date
    /// Weitere Foto-Arten (48, 49); beim Planen aus.
    let showsModes: Bool
    let onPhoto: () -> Void
    /// Bestätigte Treffer und ob sie eine Mahlzeit bilden.
    let onBook: ([Meal], Bool) -> Void
    /// Wege ohne KI (von Hand, Strichcode, Suche), wenn keine Schätzung möglich ist.
    var onWay: ((NoEstimateWay) -> Void)? = nil
    let onAdd: (Meal) -> Void

    var body: some View {
        Form {
            Section {
                Button(action: onPhoto) {
                    Label(T("log.ai.photo"), systemImage: "camera.fill")
                }
                // GP-0372: derselbe Hauptknopf wie überall (vorher Pillenform mit blauem Zeichen auf Blau).
                .surfacePrimaryButton()
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                VStack(alignment: .leading, spacing: 6) {
                    tip("viewfinder", T("log.ai.tip1"))
                    tip("hand.raised", T("log.ai.tip2"))
                    tip("questionmark.bubble", T("log.ai.tip3"))
                }
                .padding(.vertical, 4)
            } header: {
                Text(T("log.ai.photoTitle"))
            }
            if showsModes {
                PhotoModeSection(date: date, onBook: onBook, onWay: onWay)
            }
            TextEntrySection(onWay: onWay) { analysis, text in
                addEstimate(analysis, text: text)
            }
            // Gericht aus Link (Entscheidung 2.12.2026): eine Portion, geschätzt aus dem Namen des Links, mit „ca.“.
            TextEntrySection(link: true, onWay: onWay) { analysis, text in
                addEstimate(analysis, text: text)
            }
        }
        .surfaceFormBackground()
    }

    /// Text- oder Link-Schätzung als Eintrag mit Spanne (angezeigt eine Zahl mit „ca.“).
    private func addEstimate(_ analysis: MealAnalysis, text: String) {
        let t = analysis.total
        let span: PlateSpan = MealEstimate.plateSpan(for: analysis)
        let name: String = analysis.mealName.isEmpty ? text : analysis.mealName
        let meal = Meal(date: date, name: name, kcal: MealEstimate.rounded(t.kcal),
                        protein: t.protein, carbs: t.carbs, fat: t.fat, confidence: span.shown.rawValue, items: analysis.items,
                        origin: .text, kcalLow: span.low, kcalHigh: span.high, proteinLow: span.proteinLow, proteinHigh: span.proteinHigh)
        // Eigene Eiweiß-Stufe wie in der Anzeige (Tagebuch-Einzelansicht).
        meal.proteinConfidence = span.proteinShown.rawValue
        onAdd(meal)
    }

    private func tip(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol).font(.footnote).foregroundStyle(Color.surfaceSecondary)
        }
    }
}

// MARK: - Schnell

/// Schnell: eigene Zahlen (kcal, Eiweiß, Fett, Kohlenhydrate) und die festen Extras.
struct LogQuickTab: View {
    @Environment(BookingDraft.self) private var booking: BookingDraft?
    let date: Date
    let onAdd: (Meal) -> Void

    @State private var name = ""
    @State private var kcal: Double?
    @State private var protein: Double?
    @State private var fat: Double?
    @State private var carbs: Double?
    @State private var alcohol: Double?
    /// Feld „Alkohol“ an oder aus. Der Schalter liegt seit der Entscheidung vom 30.11.2026 (33, D-33) nur unter
    /// App und Daten › Eintragen; hier wird nur gelesen. Aus: wie bisher vier Werte.
    @AppStorage(NutrientPrefs.alcoholFieldKey) private var tracksAlcohol = false

    /// Kalorien aus den eingegebenen Werten (4 / 4 / 9 / 7 kcal je Gramm), solange keine eigene Zahl dasteht.
    private var computedKcal: Double {
        NutrientPrefs.kcal(protein: protein ?? 0, carbs: carbs ?? 0, fat: fat ?? 0, alcohol: tracksAlcohol ? (alcohol ?? 0) : 0)
    }

    /// Häufige Extras: kcal und Eiweiß aus `Resources/Ingredients.json` (USDA, Messlatte Nr. 38), siehe `QuickPresets`.
    private let presets: [(String, Double, Double)] = QuickPresets.all

    var body: some View {
        Form {
            Section {
                TextField(T("result.name"), text: $name)
                numberField(T("macro.kcal"), value: $kcal, unit: Units.energySymbol)
                numberField(T("macro.protein"), value: $protein, unit: "g")
                numberField(T("macro.fat"), value: $fat, unit: "g")
                numberField(T("macro.carbs"), value: $carbs, unit: "g")
                if tracksAlcohol {
                    numberField(T("nutr.alcohol"), value: $alcohol, unit: "g")
                }
                if kcal == nil, computedKcal > 0 {
                    Button(T("nutrx.quick.fromMacros", computedKcal.whole)) { kcal = computedKcal }
                        .font(GPText.body.font)
                }
                Button(BookingLabel.confirm(booking, fallback: T("quick.add"))) {
                    // Ein gemeinsamer Weg mit Stufe 2 (`Z2QuickEntry.meal`, D279): keine zweite Wahrheit.
                    let meal = Z2QuickEntry.meal(date: date, name: name, kcalShown: kcal, protein: protein, carbs: carbs, fat: fat,
                                                 alcohol: alcohol, tracksAlcohol: tracksAlcohol, defaultName: T("quick.defaultName"))
                    onAdd(meal)
                }
                .fontWeight(.semibold)
                .disabled((kcal ?? 0) <= 0)
            } header: {
                Text(T("quick.custom"))
            } footer: {
                Text(T("log.quick.footer") + " " + (tracksAlcohol ? T("nutrx.quick.alcoholFooter") : T(Stage2Wording.key("dec5.quick.alcoholWhere"))))
            }
            Section(T("quick.presets")) {
                ForEach(presets, id: \.0) { preset in
                    Button {
                        onAdd(Meal(date: date, name: preset.0, kcal: preset.1, protein: preset.2, origin: .list))
                    } label: {
                        HStack {
                            Text(preset.0)
                            Spacer()
                            Text(Units.energyText(preset.1) + " · \(preset.2.whole) g").foregroundStyle(Color.surfaceSecondary).font(GPText.body.font)
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
        }
    }

    private func numberField(_ title: String, value: Binding<Double?>, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(Color.surfaceSecondary)
        }
    }
}

// MARK: - Bibliothek

/// Favorit als Knopf in der Suche: Name und Werte, ein Tipp trägt die gemerkte Portion ein.
struct FavoriteChip: View {
    let favorite: FavoriteMeal
    let onAdd: () -> Void

    var body: some View {
        Button(action: onAdd) {
            VStack(alignment: .leading, spacing: 2) {
                Text(favorite.name).font(GPText.section.font).lineLimit(1)
                Text("\(favorite.kcalText) · \(favorite.proteinCompact) \(T("macro.proteinShort"))")
                    .font(GPText.caption.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary).lineLimit(1)
            }
            .frame(maxWidth: 200, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("log.plus.a11y", favorite.name))
    }
}

/// Bibliothek beim Eintragen (`EI#Meine`): alles, was du dir gemerkt oder angelegt hast, zum AUSWÄHLEN.
/// Favoriten (feste Portionen), eigene Lebensmittel (mit Menge eintragen) und Meine Gerichte (Portion oder Gramm nach
/// dem Kochen). Gepflegt wird unter Plan › Eigene Lebensmittel und Gerichte (`PL-EIG`, F8): „Verwalten“ führt dorthin,
/// „Bearbeiten“ öffnet denselben Editor (`PL-LM`, `PL-GER`). Anlegen, Kopieren, Löschen und Ordnen liegen nur dort.
struct LogLibraryTab: View {
    enum Part: String, CaseIterable, Identifiable {
        case favorites, foods, dishes
        var id: String { rawValue }
        var title: String {
            switch self {
            case .favorites: return T("log.lib.favorites")
            case .foods: return T("lib7.part.foods")
            case .dishes: return T("dish.title")
            }
        }

        /// Wozu der Teil da ist (eine Zeile unter der Auswahl).
        var purpose: String {
            switch self {
            case .favorites: return T("lib7.part.favorites.purpose")
            case .foods: return T("lib7.part.foods.purpose")
            case .dishes: return T("lib7.part.dishes.purpose")
            }
        }

        /// Erster Teil: Favoriten. Nur für Bildschirmfotos: `-scrollTo dishes` öffnet Meine Gerichte,
        /// `-libPart foods` einen bestimmten Teil.
        static var initial: Part {
            if let raw = UserDefaults.standard.string(forKey: "libPart"), let part = Part(rawValue: raw) { return part }
            if UserDefaults.standard.string(forKey: "scrollTo") == "dishes" { return .dishes }
            return .favorites
        }
    }

    @Environment(\.modelContext) private var context
    /// Pfad des Stapels, in dem diese Seite liegt (`PageSteps`).
    @Environment(PageSteps.self) private var steps: PageSteps?
    let date: Date
    let onAdd: (Meal, Bool) -> Void

    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]
    @Query(sort: \OwnFood.name) private var foods: [OwnFood]
    @Query(sort: \OwnDish.created, order: .reverse) private var dishes: [OwnDish]
    @State private var part: Part = Part.initial
    @State private var query = ""
    @State private var amountFood: OwnFood?
    @State private var amountDish: OwnDish?
    /// „+“ an Favorit, Gericht-Portion oder Verlauf: erst die Portion bestätigen, nie blind buchen (V1).
    @State private var portion: PortionDraft?

    private var ordered: [FavoriteMeal] { FavoriteOrder.sorted(favorites) }
    private var favoriteKeys: Set<String> { Set(favorites.map(\.key)) }

    /// Packungs- und Etikett-Einträge, je Name der jüngste.
    private var loggedFoods: [Meal] {
        let packaged = meals.filter { !$0.isDaySummary && ($0.origin == .package || $0.origin == .label) }
        return LogHistory.recent(names: packaged.map(\.name), dates: packaged.map(\.date), query: query, limit: 50)
            .map { packaged[$0] }
    }

    private var searching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        Form {
            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Color.surfaceSecondary)
                    TextField(T("lib7.search.placeholder"), text: $query).autocorrectionDisabled()
                    if searching {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(Color.surfaceSecondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                    }
                }
                if !searching {
                    Picker(T("log.lib.part"), selection: $part) {
                        ForEach(Part.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
            } footer: {
                Text(searching ? T("lib7.search.footer") : part.purpose)
            }
            Section {
                Button {
                    // „Verwalten“ → `PL-EIG` mit dem passenden Filter.
                    steps?.open(.ownLibrary(manageFilter))
                } label: {
                    PurposeRow(title: T("own4.ei.manage"), purpose: T(Stage2Wording.key("own4.ei.manage.d")), systemImage: "books.vertical")
                }
                .buttonStyle(.plain)
            }
            if searching {
                searchSections
            } else {
                switch part {
                case .favorites: favoritesSection
                case .foods: foodsSections
                case .dishes: dishesSection
                }
            }
        }
        .sheet(item: $amountFood) { food in
            AmountSheet.food(food) { grams in onAdd(food.meal(grams: grams, date: date), true) }
        }
        .sheet(item: $amountDish) { dish in
            AmountSheet.dish(dish) { grams in onAdd(dish.meal(grams: grams, date: date), true) }
        }
        .sheet(item: $portion) { item in
            PortionConfirmSheet(draft: item) { meal in onAdd(meal, false) }
        }
        .task {
            // Nur Bildschirmfotos: `-editDish YES` öffnet das erste Gericht zum Bearbeiten.
            if ScreenshotSupport.editsDish, let dish = dishes.first { steps?.open(.editDish(dish)) }
        }
    }

    // MARK: Favoriten

    private var favoritesSection: some View {
        Section {
            if favorites.isEmpty {
                Text(T("log.lib.favorites.empty")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            ForEach(ordered) { favorite in
                favoriteRow(favorite)
            }
        } header: {
            Text(T("log.lib.favorites"))
        } footer: {
            Text(T("lib7.favorites.footer"))
        }
    }

    private func favoriteRow(_ favorite: FavoriteMeal) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Text(favorite.name).lineLimit(2)
                Text("\(favorite.kcalText) · \(favorite.proteinCompact) \(T("macro.proteinShort"))")
                    .font(GPText.caption.font.monospacedDigit())
                    .foregroundStyle(Color.surfaceSecondary)
            }
            Spacer(minLength: 4)
            QuickPlusButton(label: favorite.name) { portion = FavoriteTap.portion(for: favorite, date: date) }
        }
    }

    // MARK: Eigene Lebensmittel

    @ViewBuilder
    private var foodsSections: some View {
        Section {
            if foods.isEmpty {
                Text(T("lib7.foods.empty")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            ForEach(foods) { food in foodRow(food) }
        } header: {
            Text(T("lib7.foods.mine"))
        } footer: {
            Text(T("lib7.foods.footer"))
        }
        Section {
            if loggedFoods.isEmpty {
                Text(T("log.lib.foods.empty")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            ForEach(loggedFoods) { meal in loggedRow(meal) }
        } header: {
            Text(T("lib7.foods.logged"))
        } footer: {
            Text(T("lib7.foods.logged.footer"))
        }
    }

    private func foodRow(_ food: OwnFood) -> some View {
        let starred = favoriteKeys.contains(Favorites.key(food.defaultMealName))
        return LibraryRow(symbol: "carrot", title: food.displayName, detail: food.per100Text, note: food.sourceNote,
                          starred: starred,
                          onOpen: { amountFood = food },
                          onAdd: { amountFood = food })
            .contextMenu {
                // „Bearbeiten“ öffnet denselben Editor wie unter Plan (`PL-LM`).
                Button { steps?.open(.editFood(food)) } label: { Label(T("lib7.edit"), systemImage: "pencil") }
                Button { toggleFavorite(food.meal(grams: food.defaultGrams, date: date)) } label: {
                    Label(starred ? T("fav.remove") : T("fav.add"), systemImage: starred ? "star.slash" : "star")
                }
            }
            .swipeActions(edge: .trailing) {
                Button { steps?.open(.editFood(food)) } label: { Label(T("lib7.edit"), systemImage: "pencil") }
            }
            .swipeActions(edge: .leading) {
                Button { toggleFavorite(food.meal(grams: food.defaultGrams, date: date)) } label: {
                    Label(starred ? T("fav.remove") : T("fav.add"), systemImage: starred ? "star.slash" : "star")
                }
                .tint(.yellow)
            }
    }

    private func loggedRow(_ meal: Meal) -> some View {
        LoggedMealRow(meal: meal) { portion = PortionDraft(meal: meal.repeated(at: date)) }
            .contextMenu {
                if let draft = OwnFoodDraft.from(meal: meal) {
                    Button {
                        steps?.open(.newFood(draft))
                    } label: {
                        Label(T("lib7.foods.saveAsOwn"), systemImage: "square.and.pencil")
                    }
                }
            }
    }

    // MARK: Meine Gerichte

    private var dishesSection: some View {
        Section {
            if dishes.isEmpty {
                Text(T("dish.empty")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            ForEach(dishes) { dish in dishRow(dish) }
        } header: {
            Text(T("dish.title"))
        } footer: {
            Text(T("lib7.dishes.footer"))
        }
        .id("dishes")
    }

    private func dishRow(_ dish: OwnDish) -> some View {
        let starred = favoriteKeys.contains(Favorites.key(dish.name))
        return LibraryRow(symbol: dish.displaySymbol, title: dish.name, detail: dish.libraryDetail, note: dish.libraryNote,
                          starred: starred,
                          onOpen: { open(dish) },
                          onAdd: { open(dish) })
            .contextMenu {
                // „Bearbeiten“ öffnet denselben Editor wie unter Plan (`PL-GER`).
                Button { steps?.open(.editDish(dish)) } label: { Label(T("lib7.edit"), systemImage: "pencil") }
                Button { toggleFavorite(dish.portionMeal(date: date)) } label: {
                    Label(starred ? T("fav.remove") : T("fav.add"), systemImage: starred ? "star.slash" : "star")
                }
            }
            .swipeActions(edge: .trailing) {
                Button { steps?.open(.editDish(dish)) } label: { Label(T("lib7.edit"), systemImage: "pencil") }
            }
            .swipeActions(edge: .leading) {
                Button { toggleFavorite(dish.portionMeal(date: date)) } label: {
                    Label(starred ? T("fav.remove") : T("fav.add"), systemImage: starred ? "star.slash" : "star")
                }
                .tint(.yellow)
            }
    }

    // MARK: Suche über alles

    @ViewBuilder
    private var searchSections: some View {
        let favs = ordered.filter { LibrarySearch.matches($0.name, query: query) }
        let ownFoods = foods.filter { LibrarySearch.matches($0.displayName, query: query) }
        let ownDishes = dishes.filter { LibrarySearch.matches($0.name, query: query) }
        let logged = loggedFoods
        if favs.isEmpty && ownFoods.isEmpty && ownDishes.isEmpty && logged.isEmpty {
            Section {
                Text(T("lib7.search.none")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
        }
        if !favs.isEmpty {
            Section(T("log.lib.favorites")) {
                ForEach(favs) { favorite in favoriteRow(favorite) }
            }
        }
        if !ownFoods.isEmpty {
            Section(T("lib7.foods.mine")) {
                ForEach(ownFoods) { food in foodRow(food) }
            }
        }
        if !ownDishes.isEmpty {
            Section(T("dish.title")) {
                ForEach(ownDishes) { dish in dishRow(dish) }
            }
        }
        if !logged.isEmpty {
            Section(T("lib7.foods.logged")) {
                ForEach(logged) { meal in loggedRow(meal) }
            }
        }
    }

    // MARK: Aktionen

    /// Gericht antippen: mit Gramm eintragen, wenn das Gewicht bekannt ist, sonst gleich eine Portion.
    private func open(_ dish: OwnDish) {
        if dish.totalGrams > 0 {
            amountDish = dish
        } else {
            portion = PortionDraft(meal: dish.portionMeal(date: date))
        }
    }

    private func toggleFavorite(_ meal: Meal) {
        Favorites.toggle(meal, favorites: favorites, in: context)
        Haptics.tick()
    }

    /// Filter in `PL-EIG` passend zum offenen Teil.
    private var manageFilter: OwnLibrary.Filter {
        switch part {
        case .favorites: return .favorites
        case .foods: return .foods
        case .dishes: return .dishes
        }
    }
}
