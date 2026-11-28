import SwiftUI
import SwiftData
import PhotoCore

/// Was nach dem Ergebnis passieren soll.
enum ResultExit {
    case close
    case startSession(Space)
    case openSpace
}

/// Ergebnis: der Ausmist-Plan für den fotografierten Raum, oder beim Nachher-Foto der Vergleich.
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
    @State private var appeared = false
    @State private var celebrate = false

    /// Im Demo-Modus gibt es für das Nachher-Foto ein eigenes Beispiel.
    private var shown: DeclutterPlan {
        guard isDemo, afterFor != nil,
              let url = Bundle.main.url(forResource: "DemoAfter", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let after = try? JSONDecoder().decode(DeclutterPlan.self, from: data) else { return plan }
        return after
    }

    var body: some View {
        NavigationStack {
            Group {
                if shown.isUsable {
                    if let afterFor { afterContent(afterFor) } else { beforeContent }
                } else {
                    EmptyStateView(systemImage: "viewfinder", title: T("result.none.title"),
                                   message: shown.space.summary.isEmpty ? T("result.none.body") : shown.space.summary,
                                   actionTitle: T("result.none.retake"), action: onRetake)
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

    // MARK: Vorher

    private var beforeContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                letGoCard
                if !shown.zones.isEmpty { zonesStrip }
                tasksCard
                itemsSection
                sideSale
                tipCard
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if let space, space.nextTask != nil {
                    Button { onDone(.startSession(space)) } label: {
                        Label(T("result.start", AppRecipe.sessionMinutes), systemImage: "timer")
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(height: 190).frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .overlay(alignment: .bottomLeading) {
                    Label(shown.space.name, systemImage: AppRecipe.spaceSymbol(shown.space.kind))
                        .font(theme.font(.subheadline, weight: .bold))
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
                        .padding(10)
                }
            HStack(alignment: .firstTextBaseline) {
                Text(T("result.lightness")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                Spacer()
                Text(T("result.score", shown.space.score)).font(theme.font(.headline, weight: .bold)).monospacedDigit()
            }
            TidyMeter(score: appeared ? shown.space.score : 0)
                .animation(.easeOut(duration: 0.8), value: appeared)
            InfoPill(T("conf.\(shown.space.confidenceKey)"), systemImage: "checkmark.shield", tint: shown.space.confidenceKey == "low" ? .orange : theme.accent)
            Text(shown.space.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
        }
    }

    private var letGoCard: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    CountUp(Double(shown.letGoCount), font: .system(size: 50, weight: .heavy, design: theme.fontDesign))
                        .foregroundStyle(theme.accent)
                    Text(T("result.letgo")).font(theme.font(.title3, weight: .bold))
                }
                FourBoxesBar(items: shown.items)
            }
        }
    }

    private var zonesStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(T("result.zones"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(shown.zones, id: \.self) { zone in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(zone.name).font(theme.font(.subheadline, weight: .bold)).lineLimit(1)
                            TidyMeter(score: zone.score, compact: true)
                            Text(zone.note).font(.caption).foregroundStyle(.secondary).lineLimit(3)
                        }
                        .frame(width: 170, alignment: .leading)
                        .padding(12)
                        .cardSurface()
                    }
                }
            }
        }
    }

    private var tasksCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(T("result.tasks"), trailing: T("result.tasks.total", shown.tasks.reduce(0) { $0 + $1.minutes }))
            ForEach(Array(shown.tasks.enumerated()), id: \.element.id) { index, task in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(theme.font(.headline, weight: .bold))
                        .frame(width: 30, height: 30)
                        .background(index == 0 ? theme.accent : theme.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
                        .foregroundStyle(index == 0 ? theme.onAccent : theme.accent)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(task.title).font(theme.font(.subheadline, weight: .semibold))
                        Text(T("task.meta", task.minutes, task.zone)).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .opacity(appeared ? 1 : 0)
                .offset(x: appeared ? 0 : 24)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.3 + Double(index) * 0.1), value: appeared)
            }
        }
    }

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(T("result.items"))
            Text(T("result.items.hint")).font(.caption).foregroundStyle(.secondary)
            Card(padding: 14) {
                VStack(spacing: 0) {
                    ForEach(Array(currentItems.enumerated()), id: \.element.id) { index, item in
                        ItemRow(item: item, currency: shown.currency, onChange: { change(item, to: $0) })
                        if index < currentItems.count - 1 { Divider() }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var sideSale: some View {
        let range = salesRange
        if range.high > 0 {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "tag.fill").foregroundStyle(DecisionColor.of(.sell, theme: theme))
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("result.sale", Money.range(PriceEstimate(low: range.low, typical: (range.low + range.high) / 2, high: range.high, currency: shown.currency))))
                        .font(theme.font(.subheadline, weight: .semibold))
                    Text(T("result.sale.note")).font(.caption).foregroundStyle(.secondary)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DecisionColor.of(.sell, theme: theme).opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius))
        }
    }

    @ViewBuilder
    private var tipCard: some View {
        if !shown.storageTip.isEmpty || !shown.encouragement.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    if !shown.storageTip.isEmpty {
                        Label(shown.storageTip, systemImage: "archivebox").font(theme.font(.subheadline))
                    }
                    if !shown.encouragement.isEmpty {
                        Text(shown.encouragement).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                    }
                }
            }
        }
    }

    // MARK: Nachher

    private func afterContent(_ target: Space) -> some View {
        let after = shown.space.score
        let gain = Tally.improvement(before: target.beforeScore, after: after)
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                BeforeAfterSlider(before: target.beforePhoto, after: target.afterPhoto ?? ImagePrep.thumbnailJPEG(image), kind: target.kind)
                    .frame(height: 300)
                Card(padding: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(gain > 0 ? T("after.gain", gain) : T("after.same"))
                            .font(theme.font(.title2, weight: .bold))
                        HStack {
                            LightStat(value: "\(target.beforeScore)", label: T("compare.before"))
                            Image(systemName: "arrow.right").foregroundStyle(.secondary)
                            LightStat(value: "\(after)", label: T("compare.after"))
                        }
                        TidyMeter(score: after)
                        Text(shown.space.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                }
                if !shown.tasks.isEmpty {
                    SectionHeader(T("after.left"))
                    ForEach(shown.tasks) { task in
                        Label(task.title, systemImage: "circle").font(theme.font(.subheadline))
                    }
                    Text(T("after.left.note")).font(.caption).foregroundStyle(.secondary)
                }
                if !shown.encouragement.isEmpty {
                    Text(shown.encouragement).font(theme.font(.headline, weight: .semibold)).foregroundStyle(theme.accent)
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

    private var currentItems: [PlanItem] { space?.items ?? shown.items }

    private var salesRange: (low: Double, high: Double) {
        currentItems.filter { $0.decision == .sell }.reduce((low: 0.0, high: 0.0)) { (low: $0.low + $1.valueLow, high: $0.high + $1.valueHigh) }
    }

    private func change(_ item: PlanItem, to decision: Decision) {
        guard let space else { return }
        var items = space.items
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].decision = decision
        if decision != .sell { items[index].valueLow = 0; items[index].valueHigh = 0 }
        space.items = items
        try? context.save()
        Haptics.tick()
    }

    /// Ergebnis sofort speichern, damit nichts verloren geht.
    private func saveOnce() {
        guard space == nil, shown.isUsable else { return }
        let photo = ImagePrep.resized(image, maxSide: 1400).jpegData(compressionQuality: 0.72)
        if let target = afterFor {
            target.afterPhoto = photo
            target.afterScore = shown.space.score
            // Was noch übrig ist, kommt in den Plan des Raums.
            var tasks = target.tasks
            let known = Set(tasks.map(\.title))
            tasks.append(contentsOf: shown.tasks.filter { !known.contains($0.title) })
            target.tasks = tasks
            if shown.tasks.isEmpty || shown.space.score >= 75 { target.finishedAt = .now }
            space = target
            if Tally.improvement(before: target.beforeScore, after: target.afterScore) > 0 {
                celebrate = true
                Haptics.success()
                core.notePositiveMoment()
            }
        } else {
            let new = Space(plan: shown, photo: photo)
            context.insert(new)
            space = new
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
