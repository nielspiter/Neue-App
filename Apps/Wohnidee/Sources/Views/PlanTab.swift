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

    enum Mode: String { case steps, shopping }

    init(rooms: [SavedRoom], onOpen: @escaping (SavedRoom) -> Void, onNew: @escaping () -> Void) {
        self.rooms = rooms
        self.onOpen = onOpen
        self.onNew = onNew
        _mode = State(initialValue: UserDefaults.standard.string(forKey: "shotPlan") == "einkauf" ? .shopping : .steps)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: T("tab.plan"))
                    if rooms.isEmpty {
                        empty
                    } else {
                        Picker(T("tab.plan"), selection: $mode) {
                            Text(T("plan.mode.steps")).tag(Mode.steps)
                            Text(T("plan.mode.shopping")).tag(Mode.shopping)
                        }
                        .pickerStyle(.segmented)
                        .accessibilityIdentifier("plan.mode")
                        switch mode {
                        case .steps: steps
                        case .shopping: shopping
                        }
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .softBottom()
            .toolbar(.hidden, for: .navigationBar)
            .statusBarShield()
            .grundrissScreen()
        }
        .sheet(item: $editing) { target in StepEditor(target: target, onDone: saveChanges) }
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
            roomHeader(room)
            EtappenBand(changes: changes, done: done, selected: rest.first, hasAfter: room.afterPhoto != nil)
                .padding(.bottom, 6)
            if changes.isEmpty {
                Button { editing = StepTarget(room: room) } label: {
                    Label(T("step.add"), systemImage: "plus").font(Grundriss.strong).foregroundStyle(Grundriss.accent)
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else if rest.isEmpty {
                Button { onOpen(room) } label: {
                    Text(T("plan.after.next")).font(Grundriss.strong).foregroundStyle(Grundriss.accent)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            ForEach(rest, id: \.self) { index in
                StepRow(change: changes[index], number: index + 1, image: room.photoImage, showsDetail: index == rest.first,
                        onToggle: { toggle(room, index) }, onEdit: { editing = StepTarget(room: room, index: index) })
                Hairline()
            }
            if !finished.isEmpty { doneSteps(room, changes, finished) }
        }
    }

    private func roomHeader(_ room: SavedRoom) -> some View {
        Button { onOpen(room) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(room.name).font(Grundriss.heading).multilineTextAlignment(.leading)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Grundriss.mute)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .frame(minHeight: PremiumMetrics.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func doneSteps(_ room: SavedRoom, _ changes: [InteriorProposal.Change], _ finished: [Int]) -> some View {
        let isExpanded = expanded.contains(room.id)
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                if isExpanded { expanded.remove(room.id) } else { expanded.insert(room.id) }
            }
        } label: {
            HStack(spacing: 6) {
                Text(T("plan.done.count", finished.count)).font(Grundriss.body)
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down").font(.footnote.weight(.semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(Grundriss.mute)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(isExpanded ? T("plan.done.hide") : T("plan.done.show"))
        .accessibilityIdentifier("plan.done.toggle")
        if isExpanded {
            ForEach(finished, id: \.self) { index in
                StepRow(change: changes[index], number: index + 1, image: room.photoImage, isDone: true, showsDetail: false,
                        onToggle: { toggle(room, index) }, onEdit: { editing = StepTarget(room: room, index: index) })
                Hairline()
            }
        }
    }

    @ViewBuilder private var finishedList: some View {
        let finished = rooms.filter(\.isFinished)
        if !finished.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(T("plan.finished.list"))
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
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("shop.sum")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    Text(T("result.approx", ShoppingList.estimate(open))).font(Grundriss.title2)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
                Spacer(minLength: 8)
                ShareLink(item: ShoppingList.text(open)) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Grundriss.accent)
                        .frame(width: 48, height: 48)
                }
                .accessibilityLabel(T("shop.share"))
            }
        }
        ForEach(rooms, id: \.id) { room in
            let mine = open.filter { $0.room.id == room.id }
            if !mine.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    Text(room.name).font(Grundriss.heading).accessibilityAddTraits(.isHeader).padding(.bottom, 4)
                    ForEach(mine) { entry in shoppingRow(entry, isBought: false) }
                }
            }
        }
        if !bought.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(T("shop.bought"))
                ForEach(bought) { entry in shoppingRow(entry, isBought: true) }
                Text(T("shop.paid.hint")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
        }
    }

    private func shoppingRow(_ entry: ShoppingEntry, isBought: Bool) -> some View {
        VStack(spacing: 0) {
            StepRow(change: entry.change, number: entry.index + 1, image: entry.room.photoImage, isDone: isBought, showsDetail: false,
                    toggleLabel: isBought ? T("shop.unmark") : T("shop.mark"),
                    onToggle: {
                        var change = entry.change
                        change.bought = !isBought
                        entry.room.replaceStep(at: entry.index, with: change)
                        saveChanges()
                    },
                    onEdit: { editing = StepTarget(room: entry.room, index: entry.index) })
            Hairline()
        }
    }

    // MARK: Ändern

    private func toggle(_ room: SavedRoom, _ index: Int) {
        if room.toggleStep(index) { core.notePositiveMoment() }
        saveChanges()
    }

    private func saveChanges() {
        try? context.save()
        Achievements.evaluate(rooms: rooms, badges: badges)
    }
}
