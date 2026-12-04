import SwiftUI
import SwiftData
import PhotoCore

/// Erste Karte auf „Heute“: eine Ess-Entscheidung statt eines zweiten Foto-Knopfs (Prüfung 30.11.).
/// Oben in einer Zeile, was noch fehlt (gerundet, mit „etwa“; als Spanne, solange Schätzungen drin sind), darunter eine kleine Idee
/// aus höchstens zweien (G-19): eigene Speisen (Favoriten, „Oft gegessen“) zuerst, dann die feste Liste. „Andere Idee“ wechselt,
/// „Als gegessen eintragen“ und gleich gewichtet „Heute nichts vorschlagen“ stehen nebeneinander; „Pause“ jederzeit über „…“.
/// Ist das Ziel erreicht oder wahrscheinlich erreicht, drängt die Karte nicht zu mehr Essen.
/// Schutz geht vor Tageskarte (G-14): In einem Schutzfall gibt es weder Rest-kcal noch Idee noch „Als gegessen eintragen“,
/// nur eine ruhige Karte mit Hinweis und Hilfe. Eintragen geht weiter über Foto, Suche und Text.
struct TodayNextStepCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core

    /// Mahlzeiten des gezeigten Tages.
    let meals: [Meal]
    let kcalTarget: Double
    let proteinTarget: Double
    let appetite: String?
    let streak: Int
    /// Kleiner Zweitweg zum Foto. Auf „Heute“ `nil`: dort ist der Mittelknopf der einzige Foto-Zugang
    /// (Navigationskarte Fassung 3, Grundsatz 6).
    var onScan: (() -> Void)? = nil
    /// Schutzfall aus dem Plan; `.none` zeigt die normale Karte.
    var protection: Protection = .none
    /// Halten, Definieren, Abnehmen: Ideen nur, was noch ganz ins Tagesziel passt (Budget), statt aufzufüllen.
    var withinBudget: Bool = false

    /// „Das esse ich nicht“ aus dem Profil: nie als Idee vorschlagen (G-A19).
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    /// Ideen pausiert (G-19): bleibt, bis sie im Profil wieder eingeschaltet werden.
    @AppStorage(TodayIdeas.pausedKey) private var ideasPaused = false
    /// „Heute nichts vorschlagen“: Tag, an dem es gewählt wurde.
    @AppStorage(TodayIdeas.skipDayKey) private var ideasSkippedDay = ""
    /// Eigene Speisen zuerst (G-19): Favoriten und „Oft gegessen“.
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]
    @Query(sort: \Meal.date, order: .reverse) private var allMeals: [Meal]
    /// E-08: als „Verträglich“ markierte eigene Lebensmittel und Gerichte (gepflegt in `PL-EIG`).
    @Query(sort: \OwnFood.name) private var ownFoods: [OwnFood]
    @Query(sort: \OwnDish.created, order: .reverse) private var ownDishes: [OwnDish]
    @State private var ideaIndex = 0
    @State private var showHelp = false
    @State private var booked: BookedEntry?

    var body: some View {
        let totals = meals.totals
        let span = meals.kcalSpan
        let state = NextStepState.make(total: totals.kcal, low: span.low, high: span.high, target: kcalTarget)
        VStack(alignment: .leading, spacing: 8) {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 12) {
                    if protection.isActive {
                        protectedContent
                    } else {
                        switch state {
                        case .open:
                            openContent(totals: totals, span: span)
                        case .likely:
                            doneContent(icon: "checkmark.seal", title: T("nextcard.likely"), detail: T("nextcard.likely.d"))
                        case .reached:
                            doneContent(icon: "checkmark.seal.fill", title: T("nextcard.reached"), detail: T("nextcard.reached.d"))
                        }
                    }
                }
            }
            if let booked {
                UndoBanner(text: T("nextcard.booked", booked.name)) {
                    booked.undo(in: context)
                    Haptics.tap()
                    withAnimation(.snappy) { self.booked = nil }
                }
            }
            statusRow
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView() }
        }

        .task(id: booked?.token) {
            guard booked != nil else { return }
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            withAnimation(.snappy) { booked = nil }
        }
    }

    // MARK: Noch offen

    @ViewBuilder
    private func openContent(totals: Nutrients, span: (low: Double, high: Double)) -> some View {
        // Eine Zeile statt Zahl plus Spanne darunter (Prüfung 30.11.): gerundet, nie genauer als die Schätzung.
        heading(icon: "fork.knife", title: remainingTitle(totals: totals, span: span))
        // Halten, Definieren, Abnehmen: „Was passt heute noch?“ aus leichten Ideen statt Auffüll-Ideen.
        let list = withinBudget
            ? FillUpFood.budgetRanked(remainingKcal: kcalTarget - totals.kcal,
                                      excluding: FoodExclusion.decode(exclusionsRaw))
            : FillUpFood.ranked(remainingKcal: kcalTarget - totals.kcal,
                                remainingProtein: proteinTarget - totals.protein,
                                appetite: appetite,
                                excluding: FoodExclusion.decode(exclusionsRaw))
        let ideas = TodayIdeas.shows(paused: ideasPaused, skippedDay: skippedDay, protection: protection)
            ? TodayIdeas.pick(own: ownCandidates, list: list, remainingKcal: kcalTarget - totals.kcal,
                              withinBudget: withinBudget)
            : []
        if let food = TodayIdeas.current(ideas, index: ideaIndex) {
            Divider()
            HStack {
                Text(food.isOwn ? T("ideas.own") : T(withinBudget ? "all1.ideas.fits" : "nextcard.idea"))
                    .font(GPText.caption.font).foregroundStyle(.secondary)
                Spacer(minLength: 8)
                // Pause jederzeit erreichbar, ohne Umweg ins Profil (G-19).
                Menu {
                    Button { pauseIdeas() } label: { Label(T("ideas.pause"), systemImage: "pause.circle") }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 44, height: 32)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("ideas.more"))
            }
            HStack(spacing: 12) {
                Image(systemName: food.drinkable ? "cup.and.saucer.fill" : (food.isOwn ? "star" : "fork.knife"))
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .frame(width: 40, height: 40)
                    .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(food.name).font(GPText.section.font)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("+\(food.kcal.whole) kcal · +\(food.protein.whole) g \(T("macro.proteinShort"))")
                        .font(GPText.body.font.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            if appetite == "hard", food.drinkable {
                Text(T("nextcard.drinkHint")).font(GPText.caption.font).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Gleich gewichtet nebeneinander: eintragen oder heute nichts vorschlagen (G-19, Gegenlesen Rang 3).
            HStack(spacing: 10) {
                Button {
                    eat(food)
                } label: {
                    Label(T("nextcard.eat"), systemImage: "checkmark")
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .buttonStyle(.secondary)
                Button {
                    skipToday()
                } label: {
                    Text(T("ideas.skipToday"))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .buttonStyle(.secondary)
            }
            HStack(spacing: 8) {
                if ideas.count > 1 {
                    Button {
                        withAnimation(.snappy) { ideaIndex += 1 }
                        Haptics.tick()
                    } label: {
                        Label(T("nextcard.other"), systemImage: "arrow.triangle.2.circlepath")
                            .frame(minHeight: 44)
                    }
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                }
                Spacer(minLength: 8)
                photoLink
            }
            if !food.isOwn { SourceNote(.calculated, source: T("fill.source")) }
        } else if ideasPaused || skippedDay == TodayIdeas.dayKey(.now) {
            // Ruhig sagen, warum keine Idee kommt, und wie sie zurückkommt.
            HStack(spacing: 8) {
                Text(ideasPaused ? T("ideas.paused") : T("ideas.skipped"))
                    .font(GPText.caption.font).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !ideasPaused {
                    Button(T("ideas.showAgain")) { ideasSkippedDay = "" }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.primary)
                        .frame(minHeight: 44)
                }
            }
            photoLink
        } else {
            photoLink
        }
    }

    /// Tag von „Heute nichts vorschlagen“; für Bildschirmfotos (`-shotIdeasSkipped YES`) heute, ohne etwas zu speichern.
    private var skippedDay: String {
        ScreenshotSupport.ideasSkipped ? TodayIdeas.dayKey(.now) : ideasSkippedDay
    }

    /// Favoriten zuerst, dann „Oft gegessen“ (ohne doppelte Namen); Zahlen wie gespeichert.
    /// Wenig Appetit (E-08, V3): verträglich markierte eigene Speisen zuerst, auch zusammen mit zahlenarm.
    private var tolerableFirst: Bool {
        ProtectionGate.tolerableFirst(GateState(protection: protection.isActive, littleAppetite: appetite == "hard"))
    }

    private var ownCandidates: [TodayIdeas.Own] {
        let favs: [TodayIdeas.Own] = favorites.map {
            TodayIdeas.Own(id: "fav:" + $0.key, name: $0.name, kcal: $0.kcal, protein: $0.protein)
        }
        let frequent: [TodayIdeas.Own] = allMeals.frequent.map {
            TodayIdeas.Own(id: "meal:" + $0.id.uuidString, name: $0.name, kcal: $0.kcal, protein: $0.protein)
        }
        guard tolerableFirst else { return favs + frequent }
        var tolerable: Set<String> = Set(favorites.filter(\.tolerable).map { "fav:" + $0.key })
        var extra: [TodayIdeas.Own] = []
        for food in ownFoods where food.tolerable {
            let values: Nutrients = food.values(grams: food.defaultGrams)
            let id: String = "food:" + food.name
            tolerable.insert(id)
            extra.append(TodayIdeas.Own(id: id, name: food.defaultMealName, kcal: values.kcal, protein: values.protein))
        }
        for dish in ownDishes where dish.tolerable {
            let portion: Nutrients = dish.perPortion
            let id: String = "dish:" + dish.name
            tolerable.insert(id)
            extra.append(TodayIdeas.Own(id: id, name: dish.name, kcal: portion.kcal, protein: portion.protein))
        }
        return OwnLibrary.ordered(favs + extra + frequent, tolerable: tolerable, tolerableFirst: true)
    }

    /// Der Eintrag zu einer Idee: eigene Speise wie gespeichert (Herkunft und Spanne wandern mit), sonst aus der Liste.
    private func booking(for idea: TodayIdeas.Idea) -> Meal? {
        switch idea.source {
        case .own(let id):
            if id.hasPrefix("food:") {
                let name = String(id.dropFirst(5))
                guard let food = ownFoods.first(where: { $0.name == name }) else { return nil }
                return food.meal(grams: food.defaultGrams)
            }
            if id.hasPrefix("dish:") {
                let name = String(id.dropFirst(5))
                return ownDishes.first { $0.name == name }?.portionMeal()
            }
            if id.hasPrefix("fav:") {
                let key = String(id.dropFirst(4))
                return favorites.first { $0.key == key }?.booking()
            }
            let uuid = String(id.dropFirst(5))
            return allMeals.first { $0.id.uuidString == uuid }?.repeated()
        case .list(let id):
            guard let food = FillUpFood.find(id) else { return nil }
            return Meal(name: food.name, kcal: food.kcal, protein: food.protein, origin: .list)
        }
    }

    private func skipToday() {
        Haptics.tick()
        withAnimation(.snappy) {
            ideasSkippedDay = TodayIdeas.dayKey(.now)
            ideaIndex = 0
        }
    }

    private func pauseIdeas() {
        Haptics.tick()
        withAnimation(.snappy) {
            ideasPaused = true
            ideaIndex = 0
        }
    }

    private func remainingTitle(totals: Nutrients, span: (low: Double, high: Double)) -> String {
        switch NextStepState.remaining(target: kcalTarget, total: totals.kcal, low: span.low, high: span.high,
                                       hasEstimates: meals.hasEstimates) {
        case .about(let kcal): return T("nextcard.remaining.approx", kcal.whole)
        case .range:
            // Eine Zahl mit „ca.“ statt einer Spanne (Entscheidung Niels 2.12.2026).
            let open: Double = max(ApproxDisplay.kcal(kcalTarget - totals.kcal), ApproxDisplay.kcalFineStep)
            return T("nextcard.remaining.approx", open.whole)
        }
    }

    // MARK: Schutzfall

    /// Ruhige Karte ohne Zahlen bis zum Ziel und ohne Essens-Idee; Hinweis wie beim Start und der Weg zur Hilfe.
    @ViewBuilder
    private var protectedContent: some View {
        heading(icon: "heart", title: T("protect.today.title"))
        Text(T("protect.today.d")).font(GPText.body.font).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        ForEach(protection.safetyTexts, id: \.self) { text in
            Text(text).font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        }
        HStack(spacing: 8) {
            Button(T("safety.help")) { showHelp = true }
                .buttonStyle(.bordered)
                .tint(Color.primary)
            Spacer(minLength: 8)
            photoLink
        }
    }

    // MARK: Ziel erreicht oder wahrscheinlich erreicht

    @ViewBuilder
    private func doneContent(icon: String, title: String, detail: String) -> some View {
        heading(icon: icon, title: title)
        Text(detail).font(GPText.body.font).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func heading(icon: String, title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 44, height: 44)
                .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("nextcard.label")).font(GPText.caption.font).foregroundStyle(.secondary)
                Text(title).font(GPText.section.font)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Kleiner Zweitweg zum Foto; der starke Foto-Einstieg ist der Knopf in der Menüleiste.
    @ViewBuilder
    private var photoLink: some View {
        if let onScan {
            Button(action: onScan) {
                HStack(spacing: 6) {
                    Label(T("nextcard.photo"), systemImage: "camera")
                    // Ohne Test und Premium ein kleines Zeichen; der Tipp zeigt die Erklärung (`PremiumGate`).
                    if PremiumGate.showsMark(hasAccess: PremiumGate.hasAccess(core),
                                             gate: GateState(protection: protection.isActive)) {
                        PremiumMark()
                    }
                }
                .frame(minHeight: 44)
            }
            .font(GPText.body.font)
            .foregroundStyle(.secondary)
        }
    }

    /// Serie und Gratis-Fotos: weiter da, aber leise unter der Karte statt in der ersten Zeile. Seit dem Bezahlmodell
    /// vom 30.11.2026 gibt es keine Gratis-Fotos außerhalb des Tests (`PremiumGate.freeEstimates == 0`): dann kein Zähler.
    @ViewBuilder
    private var statusRow: some View {
        // Ohne Gratis-Fotos (freeScans 0 oder aufgebraucht) keine Zeile „0 Gratis-Fotos“.
        let hasFree: Bool = core.gate.freeScans > 0 && core.gate.freeScansLeft > 0
        let showsFree: Bool = PremiumGate.freeEstimates > 0 && hasFree && !core.purchases.hasAccess
        // Faire Tagesgrenze (2.12.2026): erst kurz vorher ein freundlicher Satz mit den kostenlosen Wegen daneben.
        let inTrial: Bool = TrialStatus.isInTrial
        let used: Int = EstimateQuota.standard.usedToday()
        let showsCap: Bool = PremiumGate.hasAccess(core) && PremiumGate.showsCapHint(usedToday: used, inTrial: inTrial)
        let left: Int = max(0, PremiumGate.cap(inTrial: inTrial) - used)
        if showsCap {
            Label(left > 0 ? T("nextcard.cap", left) : T("pay5.cap"), systemImage: "camera")
                .font(GPText.caption.font)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 4)
        }
        if streak > 0 || showsFree {
            HStack(spacing: 16) {
                if streak > 0 {
                    Label(streak == 1 ? T("nextcard.streak.one") : T("nextcard.streak", streak), systemImage: "flame")
                }
                if showsFree {
                    Label(T("nextcard.free", core.gate.freeScansLeft), systemImage: "camera")
                }
            }
            .font(GPText.caption.font)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
        }
    }

    private func eat(_ idea: TodayIdeas.Idea) {
        guard let meal = booking(for: idea) else { return }
        context.insert(meal)
        try? context.save()
        Haptics.success()
        let entry = BookedEntry(meal)
        withAnimation(.snappy) {
            ideaIndex = 0
            booked = entry
        }
    }
}

/// Kleine Leiste nach einem Eintrag mit einem Tipp: „Shake eingetragen · Rückgängig“. Verschwindet nach einigen Sekunden.
struct UndoBanner: View {
    @Environment(\.theme) private var theme
    let text: String
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.primary)
                .accessibilityHidden(true)
            Text(text).font(.footnote.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button(action: onUndo) {
                Text(T("nextcard.undo")).font(GPText.section.font)
                    .frame(minHeight: 44)
            }
            .foregroundStyle(.primary)
        }
        .padding(.horizontal, GPSpace.outer)
        .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
