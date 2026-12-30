import SwiftUI
import SwiftData
import PhotoCore

/// GP-0119: Ideen auf „Heute“ der neuen Oberfläche (Stufe 2), als Karte unter der Eintragsliste.
/// Dieselbe Auswahl wie die alte Tageskarte (`TodayIdeas`, `NewTodayIdeas.state`): höchstens zwei, eigene Speisen zuerst,
/// dann die feste Liste. Antippen öffnet das vorhandene Mengen-Blatt (`PortionConfirmSheet`); erst dort wird eingetragen.
/// „Heute nichts vorschlagen“ gilt bis morgen, „Pause“ über „…“. Im Schutzfall gibt es keine Karte.
/// Farben und Maße nur über `SurfaceStyle.current`.
struct NewTodayIdeasCard: View {
    /// Alle Einträge (für „Oft gegessen“) und die des gezeigten Tages (für die Lücke).
    let allMeals: [Meal]
    let dayMeals: [Meal]
    let isToday: Bool
    let stage2: Bool
    /// Zahlenarme Ansicht: Namen ohne kcal und Eiweiß.
    let showsNumbers: Bool

    @Environment(\.modelContext) private var context
    @State private var dayAsk = DayAsk()
    @Environment(PlanStore.self) private var planStore
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    @AppStorage(TodayIdeas.pausedKey) private var ideasPaused = false
    @AppStorage(TodayIdeas.skipDayKey) private var ideasSkippedDay = ""
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]
    @Query(sort: \OwnFood.name) private var ownFoods: [OwnFood]
    @Query(sort: \OwnDish.created, order: .reverse) private var ownDishes: [OwnDish]
    @State private var portion: PortionDraft?

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var plan: GainPlan? { planStore.plan }
    private var protection: Protection { Protection(plan: plan) }
    private var withinBudget: Bool { (plan?.currentPhase ?? .gain) != .gain }

    private var state: NewTodayIdeas.State {
        // Schutzfall und Stufe 1 zuerst, damit dort nichts gerechnet wird.
        guard stage2, isToday, Protection.allowsFoodSuggestions(plan: plan) else { return .hidden }
        let targets = DayTargets.make(plan: plan, on: .now)
        let totals: Nutrients = dayMeals.totals
        let appetite: String? = plan?.appetite
        let tolerableFirst: Bool = ProtectionGate.tolerableFirst(
            GateState(protection: protection.isActive, littleAppetite: appetite == "hard"))
        let own = TodayIdeas.ownCandidates(favorites: favorites, meals: allMeals, ownFoods: ownFoods,
                                           ownDishes: ownDishes, tolerableFirst: tolerableFirst)
        let list = TodayIdeas.list(remainingKcal: targets.kcal - totals.kcal,
                                   remainingProtein: targets.protein - totals.protein, appetite: appetite,
                                   excluding: FoodExclusion.decode(exclusionsRaw), withinBudget: withinBudget)
        return NewTodayIdeas.state(stage2: stage2, isToday: isToday, own: own, list: list,
                                   remainingKcal: targets.kcal - totals.kcal, withinBudget: withinBudget,
                                   paused: ideasPaused, skippedDay: skippedDay, protection: protection)
    }

    /// Für Bildschirmfotos (`-shotIdeasSkipped YES`) heute, ohne etwas zu speichern (wie die alte Karte).
    private var skippedDay: String {
        ScreenshotSupport.ideasSkipped ? TodayIdeas.dayKey(.now) : ideasSkippedDay
    }

    var body: some View {
        switch state {
        case .hidden:
            EmptyView()
        case .ideas(let ideas):
            ideasCard(ideas)
                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                .sheet(item: $portion) { draft in
                    PortionConfirmSheet(draft: draft) { meal in
                        dayAsk.log(meal, afterSheet: true, in: context)
                    }
                }
                .dayAsk(dayAsk)
        case .skipped:
            quietLine(text: T("ideas.skipped"), button: T("ideas.showAgain")) {
                ideasSkippedDay = ""
            }
            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        case .paused:
            // Die Feineinstellungen stehen auf der neuen Oberfläche nicht als Zeile: darum hier wieder einschalten.
            quietLine(text: T("ideas.new.paused"), button: T("ideas.new.resume")) {
                ideasPaused = false
            }
            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        }
    }

    private var rowInsets: EdgeInsets {
        EdgeInsets(top: style.spacing.s, leading: style.spacing.m, bottom: style.spacing.s, trailing: style.spacing.m)
    }

    // MARK: Karte mit Ideen

    private func ideasCard(_ ideas: [TodayIdeas.Idea]) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            HStack(spacing: style.spacing.s) {
                Text(withinBudget ? T("all1.ideas.fits") : T("ideas.new.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: style.spacing.s)
                // Pause jederzeit erreichbar (G-19).
                Menu {
                    Button { pause() } label: { Label(T("ideas.pause"), systemImage: "pause.circle") }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.secondaryText.color)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("ideas.more"))
            }
            VStack(spacing: 0) {
                ForEach(Array(ideas.enumerated()), id: \.element.id) { offset, idea in
                    if offset > 0 { Divider() }
                    ideaRow(idea)
                }
            }
            Button {
                skipToday()
            } label: {
                Text(T("ideas.skipToday"))
                    .z2WrapLine(2, minScale: 0.8)
            }
            .buttonStyle(SurfaceSecondaryButtonStyle())
            if showsNumbers {
                Text(ideas.contains { !$0.isOwn } ? T("ideas.new.source") : T("ideas.new.sourceOwn"))
                    .font(.caption)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func ideaRow(_ idea: TodayIdeas.Idea) -> some View {
        Button {
            open(idea)
        } label: {
            HStack(spacing: style.spacing.m) {
                Image(systemName: idea.drinkable ? "cup.and.saucer.fill" : (idea.isOwn ? "star" : "fork.knife"))
                    .font(.headline)
                    .foregroundColor(style.secondaryText.color)
                    .frame(width: 40, height: 40)
                    .background(style.background.color, in: RoundedRectangle(cornerRadius: style.buttonRadius))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(idea.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    if showsNumbers {
                        Text("+\(idea.kcal.whole) kcal · +\(idea.protein.whole) g \(T("macro.proteinShort"))")
                            .font(.footnote.monospacedDigit())
                            .foregroundColor(style.secondaryText.color)
                    } else if idea.isOwn {
                        Text(T("ideas.own"))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                    }
                }
                Spacer(minLength: style.spacing.s)
                Image(systemName: "plus.circle")
                    .font(.title3)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2Spoken.idea(name: idea.name, kcal: Int(idea.kcal.rounded()),
                                          protein: Int(idea.protein.rounded()), isOwn: idea.isOwn,
                                          showsNumbers: showsNumbers))
        .accessibilityHint(T("ideas.new.hint"))
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Ruhige Zeile (heute keine Ideen, pausiert)

    private func quietLine(text: String, button: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: style.spacing.s) {
            Text(text)
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: style.spacing.s)
            Button(button) {
                Haptics.tick()
                Z2Motion.change(.snappy) { action() }
            }
            .font(.footnote.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .frame(minHeight: 44)
            .buttonStyle(.borderless)
        }
        .surfaceCard()
    }

    // MARK: Aktionen

    private func open(_ idea: TodayIdeas.Idea) {
        guard let meal = TodayIdeas.booking(for: idea, favorites: favorites, meals: allMeals, ownFoods: ownFoods,
                                            ownDishes: ownDishes) else { return }
        Haptics.tick()
        portion = PortionDraft(meal: meal, date: .now)
    }

    private func skipToday() {
        Haptics.tick()
        Z2Motion.change(.snappy) { ideasSkippedDay = TodayIdeas.dayKey(.now) }
    }

    private func pause() {
        Haptics.tick()
        Z2Motion.change(.snappy) { ideasPaused = true }
    }
}
