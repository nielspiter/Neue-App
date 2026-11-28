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
                    TidyMeter(score: space.afterScore ?? space.beforeScore, compact: true)
                    Text(space.isFinished
                         ? T("spaces.row.done", space.beforeScore, space.afterScore ?? space.beforeScore)
                         : T("space.progress", Int((space.progress * 100).rounded())))
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

/// Ein Raum mit Aufgaben, den vier Kisten und Vorher/Nachher.
struct SpaceDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dismiss) private var dismiss
    @Bindable var space: Space
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void

    @State private var section = 0
    @State private var confirmDelete = false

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
                scoreRow
                Picker(T("space.view"), selection: $section) {
                    Text(T("space.tasks")).tag(0)
                    Text(T("space.boxes")).tag(1)
                }
                .pickerStyle(.segmented)
                if section == 0 { tasksList } else { boxes }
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
                        space.afterScore = nil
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
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // Export ist immer frei: Liste der vier Kisten als Text (z. B. für die Spenden-Abgabe).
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
    }

    private var scoreRow: some View {
        HStack(spacing: 10) {
            LightStat(value: "\(space.beforeScore)", label: T("compare.before"))
            LightStat(value: space.afterScore.map { "\($0)" } ?? "–", label: T("compare.after"))
            LightStat(value: "\(Int((space.progress * 100).rounded())) %", label: T("space.done.label"))
        }
        .padding(14)
        .cardSurface()
    }

    private var tasksList: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(space.tasks) { task in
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
                            Text(T("task.meta", task.minutes, task.zone)).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if !task.isDone && task.id == space.nextTask?.id {
                            Button { onStart(space) } label: { Image(systemName: "play.fill") }
                                .buttonStyle(.primary).frame(width: 54)
                                .accessibilityLabel(T("home.next.start", min(task.minutes, AppRecipe.sessionMinutes)))
                        }
                    }
                }
            }
        }
    }

    private var boxes: some View {
        VStack(alignment: .leading, spacing: 14) {
            FourBoxesBar(items: space.items)
            ForEach(Decision.allCases) { decision in
                let items = space.items.filter { $0.decision == decision }
                if !items.isEmpty {
                    SectionHeader(decision.title, trailing: "\(items.filter(\.isDone).count)/\(items.count)")
                    Card(padding: 14) {
                        VStack(spacing: 0) {
                            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                                ItemRow(item: item, currency: space.currency,
                                        onToggle: { toggle(item) }, onChange: { change(item, to: $0) })
                                if index < items.count - 1 { Divider() }
                            }
                        }
                    }
                }
            }
            if Tally.soldValue(space.items) > 0 {
                Text(T("space.sold", Money.format(Tally.soldValue(space.items), currency: space.currency)))
                    .font(.caption).foregroundStyle(.secondary)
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

    private func toggle(_ item: PlanItem) {
        var items = space.items
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isDone.toggle()
        space.items = items
        save()
    }

    private func change(_ item: PlanItem, to decision: Decision) {
        var items = space.items
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].decision = decision
        if decision != .sell { items[index].valueLow = 0; items[index].valueHigh = 0 }
        space.items = items
        save()
    }

    private func save() {
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
