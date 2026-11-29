import SwiftUI
import SwiftData
import PhotoCore

/// Alle Räume: in Arbeit oben, fertige unten.
struct SpacesView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    let onScan: () -> Void
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void
    /// Nur für Bildschirmfotos: direkt geöffneter Raum.
    @State private var shotSpace: Space?

    var body: some View {
        NavigationStack {
            Group {
                if spaces.isEmpty {
                    EmptyStateView(systemImage: "square.grid.3x3.topleft.filled", title: T("spaces.empty.title"),
                                   message: T("spaces.empty.body"), actionTitle: T("scan.title"), action: onScan)
                } else {
                    List {
                        let open = spaces.filter { !$0.isFinished }
                        let done = spaces.filter(\.isFinished)
                        if !open.isEmpty {
                            Section(T("spaces.open")) { ForEach(open) { row($0) } }
                        }
                        if !done.isEmpty {
                            Section(T("spaces.done")) { ForEach(done) { row($0) } }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.spaces"))
            .navigationDestination(item: $shotSpace) { space in
                SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter,
                                startSection: UserDefaults.standard.bool(forKey: "shotPiles") ? 1 : 0)
            }
            .task {
                guard let which = UserDefaults.standard.string(forKey: "shotSpace"), shotSpace == nil else { return }
                try? await Task.sleep(for: .milliseconds(300))
                shotSpace = spaces.first { which == "done" ? $0.isFinished : !$0.isFinished }
            }
        }
    }

    private func row(_ space: Space) -> some View {
        NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
            HStack(spacing: 12) {
                SpacePhoto(data: space.afterPhoto ?? space.beforePhoto, kind: space.kind, tidy: space.afterPhoto != nil)
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                VStack(alignment: .leading, spacing: 5) {
                    Text(space.name).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    ProgressView(value: space.progress).tint(theme.accent)
                    Text(space.isFinished
                         ? T("spaces.row.done", space.letGoDone)
                         : (space.currentZone.map { T("spaces.row.zone", $0) } ?? T("space.progress", Int((space.progress * 100).rounded()))))
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

/// Ein Raum: Zone für Zone, Aufgaben (änderbar), die vier Stapel und Vorher/Nachher.
struct SpaceDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dismiss) private var dismiss
    @Bindable var space: Space
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void
    /// Nur für Bildschirmfotos: 1 = gleich die Stapel zeigen.
    var startSection = 0

    @State private var section = 0
    @State private var confirmDelete = false
    @State private var addingTask = false
    @State private var newTaskTitle = ""
    @State private var renamingZone: String?
    @State private var newZoneName = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if space.afterPhoto != nil {
                    BeforeAfterSlider(before: space.beforePhoto, after: space.afterPhoto, kind: space.kind)
                        .frame(height: 260)
                } else {
                    SpacePhoto(data: space.beforePhoto, kind: space.kind)
                        .frame(height: 200).frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                }
                statsRow
                Picker(T("space.view"), selection: $section) {
                    Text(T("space.tasks")).tag(0)
                    Text(T("space.boxes")).tag(1)
                }
                .pickerStyle(.segmented)
                if section == 0 { tasksByZone } else { piles }
                if !space.storageTip.isEmpty {
                    Label(space.storageTip, systemImage: "archivebox").font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Button { onAfter(space) } label: {
                    Label(space.afterPhoto == nil ? T("space.after") : T("space.after.again"), systemImage: "rectangle.split.2x1.fill")
                }
                .buttonStyle(.secondary)
                if space.afterPhoto != nil {
                    Button(T("space.after.delete"), role: .destructive) {
                        space.afterPhoto = nil
                        space.changes = []
                        space.finishedAt = nil
                        try? context.save()
                    }
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
                }
                Button(T("space.delete"), role: .destructive) { confirmDelete = true }
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
        .screenBackground()
        .navigationTitle(space.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if startSection != 0 { section = startSection } }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // Export ist immer frei: Liste der vier Stapel als Text (z. B. für die Spenden-Abgabe).
                ShareLink(item: ExportText.boxes(for: space)) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel(T("space.share"))
            }
        }
        .confirmationDialog(T("space.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("space.delete"), role: .destructive) {
                // Erst zurück, dann löschen: so liest keine Ansicht mehr einen gelöschten Raum.
                let target = space
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    context.delete(target)
                    try? context.save()
                }
            }
        }
        .alert(T("task.add"), isPresented: $addingTask) {
            TextField(T("task.add.placeholder"), text: $newTaskTitle)
            Button(T("task.add.save")) { addTask() }
            Button(T("task.add.cancel"), role: .cancel) { newTaskTitle = "" }
        }
        .alert(T("zone.rename"), isPresented: Binding(get: { renamingZone != nil }, set: { if !$0 { renamingZone = nil } })) {
            TextField(T("zone.rename"), text: $newZoneName)
            Button(T("task.add.save")) { renameZone() }
            Button(T("task.add.cancel"), role: .cancel) { renamingZone = nil }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            LightStat(value: "\(space.tasks.filter(\.isDone).count)/\(space.tasks.count)", label: T("stat.tasksdone"))
            LightStat(value: "\(space.items.filter { $0.decision != nil }.count)/\(space.items.count)", label: T("stat.decided"))
            LightStat(value: "\(space.letGoDone)", label: T("stat.letgo"))
        }
        .padding(14)
        .cardSurface()
    }

    /// Aufgaben gruppiert nach Zone; die aktuelle Zone ist markiert.
    private var tasksByZone: some View {
        let zoneNames = orderedZones
        return VStack(alignment: .leading, spacing: 14) {
            if !space.hiddenNote.isEmpty {
                Label(space.hiddenNote, systemImage: "eye.slash")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            ForEach(zoneNames, id: \.self) { zone in
                let tasks = space.tasks.filter { $0.zone == zone }
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(zone.isEmpty ? T("zone.other") : zone).font(theme.font(.headline, weight: .bold))
                        if zone == space.currentZone {
                            InfoPill(T("zone.now"), systemImage: "arrow.right.circle.fill", tint: theme.accent)
                        }
                        Spacer()
                        if !zone.isEmpty {
                            Button {
                                newZoneName = zone
                                renamingZone = zone
                            } label: { Image(systemName: "pencil") }
                            .accessibilityLabel(T("zone.rename"))
                        }
                    }
                    ForEach(tasks) { task in taskCard(task) }
                }
            }
            Button {
                newTaskTitle = ""
                addingTask = true
            } label: { Label(T("task.add"), systemImage: "plus") }
            .buttonStyle(.secondary)
        }
    }

    private var orderedZones: [String] {
        var names: [String] = []
        for zone in space.zones.map(\.name) + space.tasks.map(\.zone) where !names.contains(zone) {
            if space.tasks.contains(where: { $0.zone == zone }) { names.append(zone) }
        }
        return names
    }

    private func taskCard(_ task: PlanTask) -> some View {
        Card(padding: 14) {
            HStack(alignment: .top, spacing: 12) {
                Button { toggle(task) } label: {
                    Image(systemName: task.isDone ? "checkmark.square.fill" : "square")
                        .font(.title3).foregroundStyle(task.isDone ? theme.accent : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(task.isDone ? T("item.undo") : T("task.mark"))
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title).font(theme.font(.subheadline, weight: .semibold))
                        .strikethrough(task.isDone)
                    Text(T("task.meta", TimeText.range(task), task.isOwn ? T("task.own") : task.zone))
                        .font(.caption).foregroundStyle(.secondary)
                    if !task.why.isEmpty && !task.isDone {
                        Text(T("task.why", task.why)).font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if !task.isDone && task.id == space.nextTask?.id {
                    Button { onStart(space) } label: { Image(systemName: "play.fill") }
                        .buttonStyle(.primary).frame(width: 54)
                        .accessibilityLabel(T("home.next.start", task.timerMinutes))
                }
            }
        }
        .contextMenu {
            if !task.isDone {
                Button { move(task, toFront: true) } label: { Label(T("task.first"), systemImage: "arrow.up.to.line") }
                Button { move(task, toFront: false) } label: { Label(T("task.later"), systemImage: "arrow.down.to.line") }
            }
            Button(role: .destructive) { remove(task) } label: { Label(T("task.remove"), systemImage: "trash") }
        }
    }

    private var piles: some View {
        VStack(alignment: .leading, spacing: 14) {
            PileCounter(items: space.items)
            Text(T("result.items.hint")).font(.caption).foregroundStyle(.secondary)
            Card(padding: 14) {
                VStack(spacing: 0) {
                    ForEach(Array(space.items.enumerated()), id: \.element.id) { index, item in
                        ItemDecisionRow(item: item, onDecide: { decide(item, $0) }, onToggleDone: { toggle(item) })
                        if index < space.items.count - 1 { Divider() }
                    }
                }
            }
        }
    }

    private func toggle(_ task: PlanTask) {
        var tasks = space.tasks
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isDone.toggle()
        space.tasks = tasks
        save()
    }

    /// Reihenfolge frei wählen: „Als Nächstes“ oder „Später“.
    private func move(_ task: PlanTask, toFront: Bool) {
        var tasks = space.tasks.filter { $0.id != task.id }
        if toFront { tasks.insert(task, at: 0) } else { tasks.append(task) }
        space.tasks = tasks
        Haptics.tick()
        save()
    }

    private func remove(_ task: PlanTask) {
        space.tasks = space.tasks.filter { $0.id != task.id }
        save()
    }

    private func addTask() {
        let title = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        newTaskTitle = ""
        guard !title.isEmpty else { return }
        var tasks = space.tasks
        let minutes = AppRecipe.sessionMinutes
        tasks.append(PlanTask(title: title, zone: space.currentZone ?? space.zones.first?.name ?? "",
                              minutesMin: max(1, minutes / 2), minutesMax: minutes, isOwn: true))
        space.tasks = tasks
        save()
    }

    private func renameZone() {
        guard let old = renamingZone else { return }
        renamingZone = nil
        let name = newZoneName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name != old else { return }
        space.zones = space.zones.map { var z = $0; if z.name == old { z.name = name }; return z }
        space.tasks = space.tasks.map { var t = $0; if t.zone == old { t.zone = name }; return t }
        space.items = space.items.map { var i = $0; if i.zone == old { i.zone = name }; return i }
        save()
    }

    private func toggle(_ item: PlanItem) {
        var items = space.items
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isDone.toggle()
        space.items = items
        save()
    }

    private func decide(_ item: PlanItem, _ decision: Decision) {
        var items = space.items
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].decision = items[index].decision == decision ? nil : decision
        if items[index].decision == nil { items[index].isDone = false }
        space.items = items
        if decision == .keep && item.suggestion != .keep { AppRecipe.alwaysKeep.append(item.name) }
        save()
    }

    private func save() {
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
