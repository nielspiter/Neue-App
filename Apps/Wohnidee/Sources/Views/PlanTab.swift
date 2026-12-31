import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Fahrplan“: alle offenen Schritte über alle Räume, oder dieselben Sachen als Einkaufsliste.
struct PlanTab: View {
    let rooms: [SavedRoom]
    let onOpen: (SavedRoom) -> Void
    let onNew: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var mode: Mode
    /// Räume, deren erledigte Schritte aufgeklappt sind.
    @State private var expanded: Set<UUID> = []
    @State private var editing: StepTarget?
    @State private var viewing: StepTarget?
    /// Schritt, der nach dem Preis abgehakt wird.
    @State private var paying: StepTarget?
    /// Sache aus der Einkaufsliste, die nach dem Preis als gekauft gilt.
    @State private var buying: StepTarget?
    @State private var question: KaufFrage?
    @State private var showsBought = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    enum Mode: String { case steps, shopping }

    init(rooms: [SavedRoom], onOpen: @escaping (SavedRoom) -> Void, onNew: @escaping () -> Void) {
        self.rooms = rooms
        self.onOpen = onOpen
        self.onNew = onNew
        _mode = State(initialValue: UserDefaults.standard.string(forKey: "shotPlan") == "einkauf" ? .shopping : .steps)
    }

    var body: some View {
        NavigationStack {
            if rooms.isEmpty, LookVariant.shown(lookRaw) == .bold {
                FahrplanBeispiel(mode: mode, onNew: onNew)
            } else {
                page
            }
        }
        .sheet(item: $editing) { target in StepEditor(target: target, onDone: saveChanges) }
        .sheet(item: $viewing) { target in SchrittBlatt(target: target, onChange: saveChanges) }
        .sheet(item: $paying) { target in
            BezahltBlatt(target: target) { if let index = target.index { toggle(target.room, index) } }
        }
        .sheet(item: $buying) { target in BezahltBlatt(target: target, ticksStep: false, onDone: saveChanges) }
        .kaufRueckfrage($question, onChange: saveChanges)
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                GrundrissTitle(title: T("tab.plan"))
                if rooms.isEmpty {
                    empty
                } else {
                    Umschalter(options: [(value: Mode.steps, title: T("plan.mode.steps")), (value: Mode.shopping, title: T("plan.mode.shopping"))], selection: $mode)
                        .accessibilityElement(children: .contain)
                        .accessibilityIdentifier("plan.mode")
                    if let undoRoom = rooms.first(where: { $0.id == SchrittPapierkorb.shared.eintrag?.roomID }) {
                        SchrittZurueck(room: undoRoom, onChange: saveChanges)
                    }
                    switch mode {
                    case .steps: steps
                    case .shopping: shopping
                    }
                }
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 4)
            .padding(.bottom, PremiumMetrics.section)
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarShield()
        .grundrissScreen()
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            LeererSucher().clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
            Text(T("plan.empty.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
            Button(T("ideas.new"), action: onNew).buttonStyle(.grundriss)
        }
    }

    // MARK: Schritte

    @ViewBuilder private var steps: some View {
        let open = rooms.filter { !$0.isFinished }.sorted { $0.lastWorkedAt > $1.lastWorkedAt }
        ForEach(open, id: \.id) { roomSteps($0) }
        finishedList
    }

    private func roomSteps(_ room: SavedRoom) -> some View {
        let changes = room.proposal?.changes ?? []
        let done = room.done
        let rest = changes.indices.filter { !done.contains($0) }
        let finished = changes.indices.filter { done.contains($0) }
        return VStack(alignment: .leading, spacing: 0) {
            roomHeader(room, state: changes.isEmpty ? "" : T("plan.progress", finished.count, changes.count))
            Budgetstrecke(changes: changes, budget: room.budget, done: done, selected: rest.first, isSlim: true)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .padding(.top, typeSize.isAccessibilitySize ? 14 : 0)
                .padding(.bottom, 6)
            if changes.isEmpty {
                Button { editing = StepTarget(room: room) } label: { Label(T("step.add"), systemImage: "plus") }
                    .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
            } else if rest.isEmpty {
                Button(T("plan.after.next")) { onOpen(room) }
                    .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
            }
            ForEach(rest, id: \.self) { stepRow(room, $0, changes[$0], isDone: false, isNow: $0 == rest.first) }
            if !finished.isEmpty {
                ErledigtZeile(count: finished.count, isOpen: isExpanded(room.id))
                if expanded.contains(room.id) {
                    ForEach(finished, id: \.self) { stepRow(room, $0, changes[$0], isDone: true) }
                }
            }
        }
    }

    private func stepRow(_ room: SavedRoom, _ index: Int, _ change: InteriorProposal.Change, isDone: Bool, isNow: Bool = false) -> some View {
        VStack(spacing: 0) {
            StepRow(change: change, number: index + 1, isDone: isDone, isNow: isNow, photo: room.stageImage,
                    onToggle: { check(room, index) }, onOpen: { viewing = StepTarget(room: room, index: index) })
            Hairline()
        }
    }

    private func isExpanded(_ id: UUID) -> Binding<Bool> {
        Binding(get: { expanded.contains(id) }, set: { isOn in
            if isOn { expanded.insert(id) } else { expanded.remove(id) }
        })
    }

    /// Name des Raums, rechts „2 von 5 erledigt“.
    private func roomHeader(_ room: SavedRoom, state: String = "") -> some View {
        Button { onOpen(room) } label: {
            AdaptiveRow {
                Text(room.name).font(Grundriss.heading)
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    if !state.isEmpty { Text(state).font(Grundriss.note) }
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).accessibilityHidden(true)
                }
                .foregroundStyle(Grundriss.mute)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var finishedList: some View {
        let finished = rooms.filter(\.isFinished)
        if !finished.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Abschnitt(T("plan.finished.list"))
                ForEach(finished, id: \.id) { roomHeader($0) }
            }
        }
    }

    // MARK: Einkauf

    @ViewBuilder private var shopping: some View {
        let open = ShoppingList.open(rooms)
        let bought = ShoppingList.bought(rooms)
        if open.isEmpty, bought.isEmpty {
            Text(T("shop.empty")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        if !open.isEmpty {
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("shop.sum")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    Text(ShoppingList.estimate(open)).font(Grundriss.bigFigure).tracking(-1.6).lineLimit(1).minimumScaleFactor(0.5)
                    if let openLine = ShoppingList.unpricedLine(open) { Text(openLine).font(Grundriss.noteStrong).foregroundStyle(Grundriss.ink) }
                    Text(T("shop.estimates")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                ShareLink(item: ShoppingList.text(open)) { RundZeichen(symbol: "square.and.arrow.up") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("shop.share"))
            }
        }
        ForEach(ShoppingList.grouped(open)) { part in
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: part.group.symbol)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Grundriss.ink)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Grundriss.card))
                        .accessibilityHidden(true)
                    Abschnitt(part.group.title)
                }
                .padding(.bottom, 4)
                ForEach(part.entries) { entry in shoppingRow(entry, isBought: false) }
            }
        }
        if !bought.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ErledigtZeile(count: bought.count, title: T("shop.bought.count", bought.count), isOpen: $showsBought)
                if showsBought {
                    ForEach(bought) { entry in shoppingRow(entry, isBought: true) }
                    Text(T("shop.paid.hint")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }
            }
        }
    }

    private func shoppingRow(_ entry: ShoppingEntry, isBought: Bool) -> some View {
        VStack(spacing: 0) {
            EinkaufZeile(entry: entry, isBought: isBought,
                    onToggle: { toggleBought(entry, isBought: isBought) },
                    // Gekauftes: gleich dorthin, wo der Preis steht. Offenes: erst Maße und Suchwörter.
                    onEdit: {
                        let target = StepTarget(room: entry.room, index: entry.index)
                        if isBought { editing = target } else { viewing = target }
                    })
            Hairline()
        }
    }

    // MARK: Ändern

    /// Beim Kaufen einmal nach dem Preis fragen; beim Zurücknehmen nur, wenn dabei ein eingetragener Betrag verloren geht.
    private func toggleBought(_ entry: ShoppingEntry, isBought: Bool) {
        if !isBought, entry.room.asksForPrice(entry.index) {
            buying = StepTarget(room: entry.room, index: entry.index)
            return
        }
        if isBought {
            if entry.room.asksBeforeUnbuying(entry.index) {
                question = KaufFrage(room: entry.room, index: entry.index, isReopening: false)
                return
            }
            entry.room.takeBack(at: entry.index)
        } else {
            entry.room.recordPrice(nil, at: entry.index)
        }
        saveChanges()
    }

    private func check(_ room: SavedRoom, _ index: Int) {
        if !room.done.contains(index), room.asksForPrice(index) {
            paying = StepTarget(room: room, index: index)
        } else if room.asksBeforeReopening(index) {
            question = KaufFrage(room: room, index: index, isReopening: true)
        } else {
            toggle(room, index)
        }
    }

    private func toggle(_ room: SavedRoom, _ index: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            if room.toggleStep(index) {
                Haptics.success()
                core.notePositiveMoment()
            }
        }
        saveChanges()
    }

    private func saveChanges() {
        Speicher.sichern(context)
        Achievements.evaluate(rooms: rooms, badges: badges)
    }
}
