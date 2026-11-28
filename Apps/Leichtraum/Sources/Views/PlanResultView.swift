import SwiftUI
import SwiftData
import PhotoCore

/// Was nach dem Ergebnis passieren soll.
enum ResultExit {
    case close
    case startSession(Space)
    case openSpace
}

/// Ergebnis: der kleine Ausmist-Plan für den fotografierten Raum, oder beim Nachher-Foto der Vergleich.
struct PlanResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let plan: DeclutterPlan
    let isDemo: Bool
    /// Gesetzt = Nachher-Foto für diesen Raum.
    let afterFor: Space?
    let onRetake: () -> Void
    let onDone: (ResultExit) -> Void

    @State private var space: Space?
    @State private var shown: DeclutterPlan?
    @State private var appeared = false
    @State private var celebrate = false

    var body: some View {
        NavigationStack {
            Group {
                let current = shown ?? plan
                if current.isUsable {
                    if let afterFor { afterContent(afterFor, current) } else { beforeContent(current) }
                } else {
                    EmptyStateView(systemImage: "viewfinder", title: T("result.none.title"),
                                   message: problemText(current), actionTitle: T("result.none.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(space == nil ? .close : .openSpace) }
                }
            }
            .overlay { if celebrate { ConfettiView().allowsHitTesting(false) } }
        }
        .onAppear(perform: saveOnce)
    }

    private func problemText(_ plan: DeclutterPlan) -> String {
        if !plan.space.summary.isEmpty { return plan.space.summary }
        switch plan.photoProblem {
        case "too_dark", "too_close", "blurry", "no_room": return T("result.none.\(plan.photoProblem)")
        default: return T("result.none.body")
        }
    }

    // MARK: Vorher

    private func beforeContent(_ plan: DeclutterPlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header(plan)
                if let first = (space?.tasks ?? plan.tasks).first(where: { !$0.isDone }) { nowCard(first) }
                zonesList(plan)
                tasksList(plan)
                itemsSection
                tipCard(plan)
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if let space, let next = space.nextTask {
                    Button { onDone(.startSession(space)) } label: {
                        Label(T("result.start", next.timerMinutes), systemImage: "timer")
                    }
                    .buttonStyle(.primary)
                }
                Button(T("result.later")) { onDone(.openSpace) }
                    .buttonStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.bar)
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2)) { appeared = true } }
    }

    private func header(_ plan: DeclutterPlan) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(height: 190).frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .overlay(alignment: .bottomLeading) {
                    Label(plan.space.name, systemImage: AppRecipe.spaceSymbol(plan.space.kind))
                        .font(theme.font(.subheadline, weight: .bold))
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
                        .padding(10)
                }
            Text(plan.space.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            if !plan.space.hiddenNote.isEmpty {
                Label(plan.space.hiddenNote, systemImage: "eye.slash")
                    .font(theme.font(.footnote))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius))
            }
        }
    }

    private func nowCard(_ task: PlanTask) -> some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("result.now")).font(.caption.weight(.bold)).foregroundStyle(theme.accent)
                Text(task.title).font(theme.font(.title2, weight: .bold))
                Label(T("task.meta", TimeText.range(task), task.zone), systemImage: "clock")
                    .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if !task.why.isEmpty {
                    Text(T("task.why", task.why)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
    }

    private func zonesList(_ plan: DeclutterPlan) -> some View {
        let current = (space?.tasks ?? plan.tasks).first { !$0.isDone }?.zone
        return VStack(alignment: .leading, spacing: 8) {
            SectionHeader(T("result.zones"))
            ForEach(Array(plan.zones.enumerated()), id: \.element) { index, zone in
                let isNow = zone.name == current
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(theme.font(.headline, weight: .bold))
                        .frame(width: 30, height: 30)
                        .background(isNow ? theme.accent : theme.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
                        .foregroundStyle(isNow ? theme.onAccent : theme.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(zone.name).font(theme.font(.subheadline, weight: .semibold))
                            if isNow { InfoPill(T("zone.now"), systemImage: "arrow.right.circle.fill", tint: theme.accent) }
                        }
                        Text(zone.note).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .opacity(isNow || current == nil ? 1 : 0.7)
            }
        }
    }

    private func tasksList(_ plan: DeclutterPlan) -> some View {
        let tasks = space?.tasks ?? plan.tasks
        let total = tasks.reduce(0) { $0 + $1.minutesMax }
        return VStack(alignment: .leading, spacing: 8) {
            SectionHeader(T("result.tasks"), trailing: T("result.tasks.total", total))
            ForEach(tasks) { task in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "circle").foregroundStyle(theme.accent).padding(.top, 2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.title).font(theme.font(.subheadline, weight: .semibold))
                        Text(T("task.meta", TimeText.range(task), task.zone)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var itemsSection: some View {
        let items = space?.items ?? plan.items
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(T("result.items"))
                Text(T("result.items.hint")).font(.caption).foregroundStyle(.secondary)
                PileCounter(items: items)
                Card(padding: 14) {
                    VStack(spacing: 0) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                            ItemDecisionRow(item: item, onDecide: { decide(item, $0) })
                            if index < items.count - 1 { Divider() }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func tipCard(_ plan: DeclutterPlan) -> some View {
        if !plan.storageTip.isEmpty || !plan.encouragement.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    if !plan.storageTip.isEmpty {
                        Label(plan.storageTip, systemImage: "archivebox").font(theme.font(.subheadline))
                    }
                    if !plan.encouragement.isEmpty {
                        Text(plan.encouragement).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: Nachher

    private func afterContent(_ target: Space, _ plan: DeclutterPlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                BeforeAfterSlider(before: target.beforePhoto, after: target.afterPhoto ?? ImagePrep.thumbnailJPEG(image), kind: target.kind)
                    .frame(height: 300)
                Text(target.isFinished ? T("after.finished", target.name) : T("after.title"))
                    .font(theme.font(.title2, weight: .bold))
                if !plan.changes.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("after.changes")).font(.caption.weight(.bold)).foregroundStyle(theme.accent)
                            ForEach(plan.changes, id: \.self) { change in
                                Label(change, systemImage: "checkmark.circle.fill").font(theme.font(.subheadline))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                HStack(spacing: 10) {
                    LightStat(value: "\(target.tasks.filter(\.isDone).count)", label: T("stat.tasksdone"))
                    LightStat(value: "\(target.letGoDone)", label: T("stat.letgo"))
                }
                .padding(14)
                .cardSurface()
                if !plan.tasks.isEmpty {
                    SectionHeader(T("after.left"))
                    ForEach(plan.tasks) { task in
                        Label(task.title, systemImage: "circle").font(theme.font(.subheadline))
                    }
                    Text(T("after.left.note")).font(.caption).foregroundStyle(.secondary)
                }
                if !plan.encouragement.isEmpty {
                    Text(plan.encouragement).font(theme.font(.headline, weight: .semibold)).foregroundStyle(theme.accent)
                }
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("after.done")) { onDone(.openSpace) }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
        }
    }

    // MARK: Speichern

    private func decide(_ item: PlanItem, _ decision: Decision) {
        guard let space else { return }
        var items = space.items
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].decision = items[index].decision == decision ? nil : decision
        space.items = items
        if decision == .keep && item.suggestion != .keep { AppRecipe.alwaysKeep.append(item.name) }
        try? context.save()
    }

    /// Im Demo-Modus gibt es für das Nachher-Foto ein eigenes Beispiel.
    private func demoAfter() -> DeclutterPlan? {
        guard isDemo, afterFor != nil,
              let url = Bundle.main.url(forResource: "DemoAfter", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(DeclutterPlan.self, from: data)
    }

    /// Ergebnis sofort speichern, damit nichts verloren geht.
    private func saveOnce() {
        guard space == nil else { return }
        let current = demoAfter() ?? plan
        shown = current
        guard current.isUsable else { return }
        let photo = ImagePrep.resized(image, maxSide: 1400).jpegData(compressionQuality: 0.72)
        if let target = afterFor {
            target.afterPhoto = photo
            target.changes = current.changes
            // Was noch übrig ist, kommt in den Plan des Raums.
            var tasks = target.tasks
            let known = Set(tasks.map(\.title))
            tasks.append(contentsOf: current.tasks.filter { !known.contains($0.title) })
            target.tasks = tasks
            if current.tasks.isEmpty {
                target.finishedAt = .now
                celebrate = true
                Haptics.success()
                core.notePositiveMoment()
            }
            space = target
        } else {
            let new = Space(plan: current, photo: photo)
            context.insert(new)
            space = new
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
