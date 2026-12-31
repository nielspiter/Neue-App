import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Dein Teller teilt sich in sechs Felder. Voll heißt viel, klein heißt etwas, grau heißt noch Platz.
/// Darunter, was das Foto nicht sieht, dann Ideen, Mengen und Zutaten.
struct PlateResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Query private var shopping: [ShoppingItem]
    @Query private var logs: [SupplementLog]
    @Query private var plates: [Plate]

    let image: UIImage
    let analysis: PlateAnalysis
    let isDemo: Bool
    /// Leere Plätze der Woche, größte zuerst: danach sind die Ideen geordnet.
    var gaps: [Nutrient] = []
    /// Kreis der Kamera im Foto; ohne Angabe zählt die Bildmitte.
    var focusSquare: CGRect?
    let onDone: () -> Void
    let onRetake: () -> Void

    @State private var plateID = UUID()
    @State private var round: UIImage?
    /// Ausschnitt je Nährstoff mit der Zutat, die ihn vor allem liefert.
    @State private var sources: [Nutrient: UIImage] = [:]
    @State private var cut: CGFloat = 0
    @State private var portion: Double = 1
    @State private var name = ""
    @State private var saved = false
    @State private var savedID: UUID?
    @State private var addedSwaps: Set<String> = []
    @State private var showItems = false
    @State private var extras: Set<PlateExtra> = []
    /// Zuletzt angetippte Ergänzung, für die Überschrift „… ist jetzt dabei“.
    @State private var lastExtra: PlateExtra?
    /// Zutaten, die der Nutzer als „nicht auf dem Teller“ markiert hat (die KI hat sich geirrt).
    @State private var removedItems: Set<String> = []
    /// Was das Foto nicht erkannt hat: selbst aus der Tabelle ergänzt, mit der Zahl der Portionen.
    @State private var added: [AddedFood] = []
    @State private var showAdd = false
    @State private var showNumbers = false
    /// Der Nutzer hat B12 auf der Packung gesehen. Vorher zählt B12 aus dem Foto nicht.
    @State private var b12Confirmed = false
    @State private var saveFailed = false
    @State private var askDiscard = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var targets: NutrientTargets { targetsStore.current }
    /// Was heute außer diesem Teller gilt; nach dem Sichern zählt er selbst nicht doppelt.
    private var day: DayCover { WeekPlate.day(AppClock.now, without: savedID, plates: plates, logs: logs, targets: targets) }
    private var scaled: NutrientAmounts {
        PlateMath.counted(analysis: analysis, removing: removedItems, portion: portion, extras: extras, b12Confirmed: b12Confirmed,
                          added: added)
    }
    private var seaweed: Bool { PlateMath.hasSeaweed(analysis, removing: removedItems, added: added) }
    private var asksForB12: Bool { PlateMath.asksForB12(analysis: analysis, removing: removedItems) }
    private var swaps: [Swap] { PlateIdeas.sorted(analysis.swaps, gaps: gaps, supplements: targets.supplements) }
    private var insights: [NutrientInsight] {
        day.applied(to: NutrientInsight.make(
            total: scaled,
            items: analysis.items.filter { !removedItems.contains($0.id) },
            portion: portion, extras: extras, confidence: analysis.confidence, targets: targets,
            b12Confirmed: b12Confirmed, seaweed: seaweed, added: added
        ))
    }

    var body: some View {
        Group {
            if analysis.isFood { content } else { notFood }
        }
        .background(Gruen.page.ignoresSafeArea())
        .onAppear(perform: start)
        .saveAlert($saveFailed)
        .confirmationDialog(T("result.discard.title"), isPresented: $askDiscard, titleVisibility: .visible) {
            Button(T("result.discard.yes"), role: .destructive, action: onDone)
            Button(T("draft.keep"), role: .cancel) {}
        }
        .sheet(isPresented: $showAdd) {
            AddFoodView(added: added, extras: extras) { food in add(food) }
        }
    }

    private func start() {
        guard round == nil else { return }
        round = PlatePhotos.square(image, focus: focusSquare)
        name = analysis.mealName
        guard analysis.isFood else { return }
        showSources()
        extras = targets.defaultExtras
        #if DEBUG
        // Nur für Bildschirmfotos: Jodsalz ist schon angetippt.
        if UserDefaults.standard.bool(forKey: "shotSalt") {
            extras.insert(.iodisedSalt)
            lastExtra = .iodisedSalt
        }
        #endif
        if reduceMotion || UserDefaults.standard.bool(forKey: "shotScan") {
            cut = 1
        } else {
            withAnimation(.spring(response: 0.6, dampingFraction: 1).delay(0.3)) { cut = 1 }
            // Ein leiser Klick, wenn die Felder an ihrem Platz sind.
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 800_000_000)
                Haptics.tick()
            }
        }
    }

    /// Schneidet für jedes Feld die Stelle mit der stärksten Zutat aus. Kennt die Auswertung deren Lage nicht, bleibt das ganze Foto.
    private func showSources() {
        // Die Beispiel-Auswertung kennt nur ihr eigenes Foto; auf jedem anderen säße der Ausschnitt falsch.
        guard !isDemo || UserDefaults.standard.bool(forKey: "shotScan") else { return }
        let items = analysis.items.filter { !removedItems.contains($0.id) }
        sources = PlateSource.parts(items).mapValues { PlatePhotos.square(image, focus: PlateSource.square($0, in: image.size)) }
    }

    // MARK: Kein Essen

    private var notFood: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                closeButton.frame(maxWidth: .infinity, alignment: .trailing)
                PageTitle(T("result.notFood.title"))
                Text(T("result.notFood.body")).foregroundStyle(Gruen.ink)
                PlateView(radius: 130, whole: round, cut: 0)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .accessibilityHidden(true)
                SmallPrint(T("result.notFood.free"))
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 4)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar {
                Button(T("result.notFood.retake"), action: onRetake).buttonStyle(PlateButtonStyle())
            }
        }
    }

    // MARK: Ergebnis

    private var content: some View {
        let insights = self.insights
        let day = self.day
        let covered = day.covered
        let fields = PlateFill.plate(plateID, insights: insights, extras: PlateExtra.total(extras) + AddedFood.total(added), covered: covered)
        let words = fields.mapValues(\.word)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                if VeganStatus.needsCheck(analysis.veganStatus) { veganWarning.padding(.top, 14) }
                PageTitle(PlateStory.result(insights, covered: covered, added: lastExtra?.main)).padding(.top, 10)
                plate(fields, words: words, motifs: motifs(covered), gap: PlateStory.gap(insights, covered: covered))
                if let note = PlateStory.tickNote(insights, covered: covered) {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(Gruen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                ForEach(CareNotes.meal(scaled, seaweed: seaweed, targets: targets, day: day), id: \.self) { NoteCard($0).padding(.top, 12) }
                if let food = PlateStory.idea(insights, covered: covered, owned: targets.ownedFoods) { ideaRow(food).padding(.top, 10) }
                extrasSection.padding(.top, 16)
                if isDemo { DemoPill().padding(.top, 14) }
                details.padding(.top, 30)
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 4)
            .padding(.bottom, Gruen.tail)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { actions }
    }

    /// Was der Nutzer angegeben hat, als Bild: die abgehakte Ergänzung oder das Angetippte.
    private func motifs(_ covered: Set<Nutrient>) -> [Nutrient: FieldMotif] {
        var out: [Nutrient: FieldMotif] = [:]
        for nutrient in Nutrient.allCases {
            if covered.contains(nutrient) {
                out[nutrient] = FieldMotif.supplement(for: nutrient)
            } else {
                out[nutrient] = FieldMotif.top(nutrient, in: extras) ?? FieldMotif.top(nutrient, in: added.map { ($0.food, $0.portions) })
            }
        }
        return out
    }

    @ViewBuilder
    private func plate(_ fields: [Nutrient: PlateField], words: [Nutrient: String], motifs: [Nutrient: FieldMotif], gap: Nutrient?) -> some View {
        let view = PlateView(radius: isLarge ? 110 : 124, fields: fields, pictures: sources, motifs: motifs, whole: round,
                             plus: gap.map { [$0] } ?? [], cut: cut, words: words)
        if isLarge {
            view.frame(maxWidth: .infinity).padding(.vertical, 24)
            NutrientList(levels: fields.mapValues(\.level), words: words, order: Nutrient.plateOrder)
        } else {
            NamedPlate(plate: view, words: words).padding(.top, 12)
        }
    }

    /// Ein Vorschlag mit Menge, ohne Rollen zur Liste.
    private func ideaRow(_ food: GapFoods.Food) -> some View {
        let listed = shopping.contains { !$0.done && $0.foodID == food.id }
        return FlexRow(minHeight: 58) {
            RowText(title: food.title, detail: food.detail)
        } trailing: {
            Button(T(listed ? "result.swap.added" : "result.swap.add")) {
                context.insert(ShoppingItem(title: food.title, detail: food.detail, nutrient: food.nutrient, source: "gap", foodID: food.id))
                guard context.keep(tells: false) else { saveFailed = true; return }
                Haptics.success()
            }
            .buttonStyle(PillButtonStyle())
            .disabled(listed)
        }
    }

    private var closeButton: some View {
        Button {
            // Ein ungesichertes Ergebnis ginge samt Auswertung verloren: erst nachfragen.
            if analysis.isFood && !saved && !isDemo { askDiscard = true } else { onDone() }
        } label: { RoundSymbol(systemImage: "xmark") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
    }

    private var topBar: some View {
        // Bei großer Schrift ist der Hinweis mehrzeilig; der Knopf bleibt trotzdem oben.
        HStack(alignment: isLarge ? .top : .center, spacing: 12) {
            Text(status)
                .font(.subheadline)
                .foregroundStyle(Gruen.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            closeButton
        }
    }

    /// „Sieht vegan aus, gut erkannt“; ohne Vegan-Zusage nur, wie sicher das Foto erkannt ist.
    private var status: String {
        let certainty = T("result.conf.\(["high", "low"].contains(analysis.confidence) ? analysis.confidence : "medium")")
        return analysis.veganStatus == "vegan" ? T("vegan.ok") + ", " + certainty : certainty
    }

    /// Warnung zuerst: Tierisches oder Unklares steht vor allem anderen.
    private var veganWarning: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(T(analysis.veganStatus == "not_vegan" ? "vegan.not" : "vegan.unsure"), systemImage: "exclamationmark.triangle.fill")
                .font(.body.weight(.semibold))
            ForEach(analysis.veganFlags, id: \.self) { flag in
                Text("\(flag.item): \(flag.reason)").font(.subheadline)
            }
            Text(T("vegan.check")).font(.footnote).foregroundStyle(Gruen.mute)
        }
        .foregroundStyle(Gruen.ink)
        .fixedSize(horizontal: false, vertical: true)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Gruen.soft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Gruen.ink, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }

    /// Angereichertes sieht kein Foto: mit einem Tipp ergänzen, die App rechnet es auf dem Gerät dazu.
    private var extrasSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            PartTitle(T("extra.title")).padding(.bottom, 2)
            if asksForB12 {
                checkRow(T("extra.b12"), T("extra.b12.d"), on: b12Confirmed) { b12Confirmed.toggle() }
                Rule()
            }
            ForEach(PlateExtra.allCases) { extra in
                let on = extras.contains(extra)
                let detail = targets.uses(extra) ? extra.detail + ", " + T("extra.owned") : extra.detail
                checkRow(extra.title, detail, on: on) {
                    if on { extras.remove(extra) } else { extras.insert(extra) }
                    lastExtra = on ? nil : extra
                }
                if extra != PlateExtra.allCases.last { Rule() }
            }
        }
    }

    private func checkRow(_ title: String, _ detail: String, on: Bool, change: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(reduceMotion ? nil : .snappy) { change() }
        } label: {
            FlexRow(minHeight: 50) {
                HStack(spacing: 12) {
                    CheckDot(on: on)
                    Text(title).font(.body.weight(.medium)).foregroundStyle(Gruen.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } trailing: {
                Text(detail).font(.footnote).foregroundStyle(Gruen.mute)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Weiter unten

    private var details: some View {
        VStack(alignment: .leading, spacing: 30) {
            if !swaps.isEmpty { swapsSection }
            sharesSection
            if !analysis.absorptionTip.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    PartTitle(T("result.absorption"))
                    Text(analysis.absorptionTip).foregroundStyle(Gruen.ink).fixedSize(horizontal: false, vertical: true)
                }
            }
            portionSection
            itemsSection
            VStack(alignment: .leading, spacing: 6) {
                PartTitle(T("result.name"))
                TextField(T("result.name"), text: $name, axis: .vertical)
                    .submitLabel(.done)
                    .padding(14)
                    .background(Gruen.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                if !analysis.note.isEmpty { SmallPrint(analysis.note) }
            }
            VStack(alignment: .leading, spacing: 6) {
                SmallPrint(T("care.allergy"))
                SmallPrint(T("disclaimer"))
            }
        }
    }

    private var swapsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            PartTitle(T("result.swaps"))
            ForEach(swaps) { swap in
                let added = addedSwaps.contains(swap.id) || shopping.contains { $0.source == "swap" && $0.title == swap.to }
                FlexRow(minHeight: 62) {
                    RowText(title: swap.to, detail: swapDetail(swap))
                } trailing: {
                    Button(T(added ? "result.swap.added" : "result.swap.add")) { addSwap(swap) }
                        .buttonStyle(PillButtonStyle())
                        .disabled(added)
                }
                if swap.id != swaps.last?.id { Rule() }
            }
        }
    }

    private func swapDetail(_ swap: Swap) -> String {
        swap.from.isEmpty ? swap.gain : [T("result.swap.from", swap.from), swap.gain].joined(separator: ", ")
    }

    /// Je Nährstoff: Stufe in Worten, Grund und Sicherheit; Zahlen erst auf Wunsch und nur als Spanne.
    private var sharesSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlexRow {
                PartTitle(T("result.shares"))
            } trailing: {
                Button(T(showNumbers ? "result.numbers.hide" : "result.numbers.show")) {
                    withAnimation(reduceMotion ? nil : .snappy) { showNumbers.toggle() }
                }
                .buttonStyle(PillButtonStyle())
            }
            ForEach(insights, id: \.nutrient) { insight in
                HStack(alignment: .top, spacing: 12) {
                    MiniPlate(nutrient: insight.nutrient, level: insight.level.fill)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(insight.nutrient.title): \(insight.levelLabel)").font(.body.weight(.semibold)).foregroundStyle(Gruen.ink)
                        Text(reason(insight)).font(.footnote).foregroundStyle(Gruen.mute)
                        if showNumbers { Text(numbersText(insight)).font(.footnote.monospacedDigit()).foregroundStyle(Gruen.ink) }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 9)
                .accessibilityElement(children: .combine)
                Rule()
            }
            VStack(alignment: .leading, spacing: 4) {
                if showNumbers { SmallPrint(T("result.kcal", Int(scaled.kcal.rounded()))) }
                SmallPrint(T("result.shares.hint"))
                SmallPrint(targets.goalLine)
            }
            .padding(.top, 10)
        }
    }

    private func reason(_ insight: NutrientInsight) -> String {
        if insight.level == .unclear { return T("result.reason.unclear") }
        let source = insight.sources.isEmpty ? T("result.reason.none") : T("result.reason", insight.sources.formatted(.list(type: .and)))
        return source + ", " + insight.certainty.label
    }

    /// Zahlen nur, wo ein Foto sie hergibt (Eiweiß, Eisen) oder der Nutzer selbst etwas angehakt oder ergänzt hat.
    private func numbersText(_ insight: NutrientInsight) -> String {
        if insight.nutrient.photoEstimable { return T("result.range", insight.rangeText) }
        let own = PlateMath.ownAmount(insight, extras: extras, b12Confirmed: b12Confirmed, added: added)
        return own > 0 ? T("result.range.ticked", insight.nutrient.estimate(own)) : T("result.range.none")
    }

    private var portionSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                PartTitle(T("result.portion"))
                Text(portion.formatted(.percent.precision(.fractionLength(0)))).font(.body.weight(.semibold)).monospacedDigit()
                    .foregroundStyle(Gruen.ink)
            }
            Slider(value: $portion, in: 0.25...2.5, step: 0.25) { Text(T("result.portion")) }
                .tint(Gruen.ink)
            SmallPrint(T("result.portion.hint"))
        }
    }

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            recognisedItems
            ForEach(added) { item in
                addedRow(item)
                Rule()
            }
            Button(T("result.item.add")) { showAdd = true }
                .buttonStyle(PillButtonStyle())
                .padding(.top, 10)
        }
    }

    /// Ergänzte Zutat: Portionen ändern oder wieder herausnehmen.
    private func addedRow(_ item: AddedFood) -> some View {
        let food = item.food
        let portions = Binding<Double>(
            get: { added.first { $0.id == food.id }?.portions ?? item.portions },
            set: { value in
                guard let index = added.firstIndex(where: { $0.id == food.id }) else { return }
                added[index].portions = value
            }
        )
        return HStack(spacing: 8) {
            Stepper(value: portions, in: 0.5...4, step: 0.5) {
                RowText(title: food.title,
                        detail: T("quick.portions", item.portions.formatted(.number.precision(.fractionLength(0...1))), food.portion))
            }
            Button {
                Haptics.tick()
                withAnimation(reduceMotion ? nil : .snappy) { added.removeAll { $0.id == food.id } }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Gruen.ink)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("result.item.remove") + ": " + food.title)
        }
        .padding(.vertical, 6)
    }

    /// Jodsalz, angereicherter Drink und Leinöl stehen schon oben zum Antippen: Dort wird der Haken gesetzt, damit nichts doppelt zählt.
    private func add(_ food: QuickFood) {
        if let extra = PlateExtra.same(as: food.id) {
            extras.insert(extra)
            lastExtra = extra
        } else if !added.contains(where: { $0.id == food.id }) {
            added.append(AddedFood(food: food))
        }
    }

    private var recognisedItems: some View {
        DisclosureGroup(isExpanded: $showItems) {
            VStack(alignment: .leading, spacing: 0) {
                SmallPrint(T("result.items.hint")).padding(.vertical, 8)
                ForEach(analysis.items) { item in
                    itemRow(item)
                    Rule()
                }
            }
        } label: {
            Text(T("result.items", analysis.items.count))
                .font(.title3.weight(.semibold))
                .foregroundStyle(Gruen.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
        }
        .tint(Gruen.ink)
    }

    private func itemRow(_ item: PlateItem) -> some View {
        let removed = removedItems.contains(item.id)
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(item.name).strikethrough(removed).foregroundStyle(removed ? Gruen.mute : Gruen.ink)
                Text(T("amount.span", Certainty.medium.roughSpan(item.grams * portion, step: 5), "g"))
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(Gruen.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button {
                Haptics.tick()
                withAnimation(reduceMotion ? nil : .snappy) {
                    if removed { removedItems.remove(item.id) } else { removedItems.insert(item.id) }
                }
                showSources()
            } label: {
                Image(systemName: removed ? "arrow.uturn.backward" : "minus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Gruen.ink)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(removed ? "result.item.restore" : "result.item.remove") + ": " + item.name)
        }
        .padding(.vertical, 6)
    }

    // MARK: Sichern

    private var actions: some View {
        BottomBar {
            Button {
                if saved { onDone() } else { save() }
            } label: {
                if saved {
                    Label(T("result.saved"), systemImage: "checkmark")
                } else {
                    Text(T("result.save"))
                }
            }
            .buttonStyle(PlateButtonStyle())
        }
    }

    private func addSwap(_ swap: Swap) {
        context.insert(ShoppingItem(title: swap.to, detail: swap.gain, nutrient: swap.nutrientValue, source: "swap"))
        guard context.keep(tells: false) else { saveFailed = true; return }
        Haptics.success()
        addedSwaps.insert(swap.id)
        Achievements.evaluate(context: context, badges: badges, targets: targets)
    }

    private func save() {
        let amounts = scaled
        let plate = Plate(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? analysis.mealName : name,
            amounts: amounts,
            confidence: analysis.confidence,
            veganStatus: analysis.veganStatus,
            photo: ImagePrep.thumbnailJPEG(round ?? image),
            swaps: swaps,
            plantNames: analysis.items.filter { !removedItems.contains($0.id) }.map(\.name) + AddedFood.plants(added),
            b12Confirmed: amounts.b12 > 0,
            seaweed: seaweed
        )
        context.insert(plate)
        // Scheitert das Sichern, bleibt das Ergebnis mit allen Änderungen offen.
        guard context.keep(tells: false) else { saveFailed = true; return }
        savedID = plate.id
        Haptics.success()
        withAnimation(reduceMotion ? nil : .spring) { saved = true }
        Achievements.evaluate(context: context, badges: badges, targets: targets)
        Task {
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            onDone()
        }
    }
}

extension PlateExtra {
    /// Der Nährstoff, um den es bei dieser Ergänzung vor allem geht (für die Überschrift).
    var main: Nutrient {
        switch self {
        case .iodisedSalt: return .iodine
        case .fortifiedDrink: return .calcium
        case .linseedOil: return .omega3
        }
    }
}

/// Gespeicherter Teller: dieselben sechs Felder, noch einmal eintragen, Ideen, löschen.
struct PlateDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Query private var plates: [Plate]
    @Query private var logs: [SupplementLog]
    let plate: Plate

    @State private var again = false

    private var targets: NutrientTargets { targetsStore.current }
    /// Die Felder zeigen nur das Essen; der Tag entscheidet mit, ob Jod „unklar“ heißt.
    private var day: DayCover { WeekPlate.day(plate.date, without: plate.id, plates: plates, logs: logs, targets: targets) }
    private var insights: [NutrientInsight] {
        day.applied(to: NutrientInsight.make(total: plate.amounts, items: [], portion: 1, extras: [], confidence: plate.confidence,
                                             targets: targets, b12Confirmed: plate.b12Confirmed, seaweed: plate.seaweed))
    }

    /// Gleichen Teller noch einmal eintragen, ohne neues Foto und ohne neue Auswertung (spart eine Gratis-Analyse).
    private func eatAgain() {
        context.insert(plate.copy())
        guard context.keep() else { return }
        Haptics.success()
        again = true
        Achievements.evaluate(context: context, badges: badges, targets: targets)
    }

    private var note: String {
        var parts = [plate.date.formatted(Date.FormatStyle(date: .complete, time: .shortened).gregorian)]
        parts.append(T(plate.source == "table" ? "export.source.table" : "export.source.photo"))
        if plate.confidence == "low" { parts.append(T("row.uncertain")) }
        if VeganStatus.label(plate.veganStatus, source: plate.source) == T("vegan.own") { parts.append(T("vegan.own")) }
        return parts.joined(separator: ", ")
    }

    var body: some View {
        let photo = PlatePhotos.image(plate)
        let fields = PlateFill.plate(plate.id, insights: insights, hasPhoto: photo != nil)
        let words = fields.mapValues(\.word)
        let view = PlateView(radius: typeSize.isAccessibilitySize ? 110 : 130, fields: fields, motifs: plate.motifs(),
                             whole: photo, words: words)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(plate.name)
                SmallPrint(note).padding(.top, 4)
                if plate.needsVeganCheck {
                    Label(VeganStatus.label(plate.veganStatus, source: plate.source), systemImage: "exclamationmark.triangle.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Gruen.ink)
                        .padding(.top, 12)
                }
                if typeSize.isAccessibilitySize {
                    view.frame(maxWidth: .infinity).padding(.vertical, 24)
                } else {
                    NamedPlate(plate: view, words: words).padding(.top, 12)
                }
                VStack(spacing: 0) {
                    ForEach(insights, id: \.nutrient) { insight in
                        FlexRow(minHeight: 50) {
                            HStack(spacing: 12) {
                                MiniPlate(nutrient: insight.nutrient, level: insight.level.fill)
                                Text(insight.nutrient.title).font(.body.weight(.semibold)).foregroundStyle(Gruen.ink)
                            }
                        } trailing: {
                            Text(value(insight)).font(.subheadline).foregroundStyle(Gruen.mute)
                        }
                        .accessibilityElement(children: .combine)
                        Rule()
                    }
                }
                .padding(.top, 16)
                ForEach(CareNotes.meal(plate.amounts, seaweed: plate.seaweed, targets: targets, day: day), id: \.self) { NoteCard($0).padding(.top, 12) }
                changes.padding(.top, 24)
                Button(T(again ? "detail.again.done" : "detail.again")) { eatAgain() }
                    .buttonStyle(PlateButtonStyle())
                    .disabled(again)
                    .padding(.top, 20)
                SmallPrint(T("detail.again.hint")).padding(.top, 8)
                if !plate.swaps.isEmpty {
                    PartTitle(T("result.swaps")).padding(.top, 28)
                    ForEach(plate.swaps) { swap in
                        RowText(title: swap.to, detail: swap.gain).padding(.vertical, 10)
                        Rule()
                    }
                }
                Button(role: .destructive) {
                    guard context.remove(plate) else { return }
                    dismiss()
                } label: {
                    Text(T("common.delete"))
                }
                .buttonStyle(PlateButtonStyle(soft: true))
                .padding(.top, 24)
                SmallPrint(T("disclaimer")).padding(.top, 20)
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(Gruen.page.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Zeit und Menge lassen sich auch später noch berichtigen; die Woche rechnet sofort neu.
    private var changes: some View {
        VStack(alignment: .leading, spacing: 10) {
            PartTitle(T("detail.change"))
            DatePicker(T("quick.when"), selection: Binding(get: { plate.date }, set: { plate.date = min($0, AppClock.now); keep() }),
                       in: ...max(AppClock.now, plate.date))
                .foregroundStyle(Gruen.ink)
            Stepper(value: Binding(get: { plate.portionFactor }, set: { plate.portionFactor = $0; keep() }), in: 0.25...2.5, step: 0.25) {
                RowText(title: T("result.portion"), detail: plate.portionFactor.formatted(.percent.precision(.fractionLength(0))))
            }
        }
    }

    private func keep() {
        guard context.keep() else { return }
        Achievements.evaluate(context: context, badges: badges, targets: targets)
    }

    /// Stufe in Worten, bei Protein und Eisen dazu die Menge (aus dem Foto nur als Spanne).
    private func value(_ insight: NutrientInsight) -> String {
        guard insight.nutrient.photoEstimable, insight.amount > 0 else { return insight.levelLabel }
        return insight.levelLabel + ", " + insight.nutrient.shown(insight.amount, source: plate.source, confidence: plate.confidence)
    }
}
