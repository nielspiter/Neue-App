import SwiftUI
import SwiftData
import Charts
import PhotoCore

extension Spot {
    func facts(isTenant: Bool, sensitive: Bool, airingActive: Bool) -> SpotPlanner.Facts {
        let analysis = latestAnalysis
        return SpotPlanner.Facts(
            checkCount: checks.count,
            causeAnswered: CauseCheck.answeredCount(causeAnswers),
            topCause: rankedCauses.first?.cause,
            airingActive: airingActive,
            diyAllowed: analysis.map { Rules.diyRemovalAllowed($0, sensitive: sensitive) } ?? false,
            needsPro: analysis.map { Rules.needsProfessional($0, sensitive: sensitive) } ?? false,
            isTenant: isTenant,
            landlordNotified: landlordNotifiedAt != nil,
            manualDone: doneSteps,
            isResolved: isResolved
        )
    }
}

/// Eine Stelle: Fotoverlauf, Entwicklung der Fläche, Ursachen und Fahrplan.
struct SpotDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @AppStorage(AiringLog.activeKey) private var airingActive = false

    @Bindable var spot: Spot
    let onRecheck: () -> Void
    /// Aus dem Verlauf geöffnet mit „Früher und heute vergleichen“ (`compare`) oder „PDF-Bericht“ (`pdf`).
    var start: String? = nil

    @State private var showCause = false
    @State private var showLetter = false
    @State private var showAir = false
    @State private var showGuide = false
    @State private var selected: SpotCheck?

    private var facts: SpotPlanner.Facts {
        spot.facts(isTenant: AppRecipe.isTenant, sensitive: AppRecipe.isSensitive, airingActive: airingActive)
    }

    var body: some View {
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                timeline
                if spot.checks.count >= 2, let first = spot.first, let last = spot.latest {
                    // Tippen auf ein älteres Foto vergleicht dieses mit dem neuesten, sonst das erste mit dem neuesten.
                    CompareCard(before: compareBase(first: first, last: last), after: last).id("compare")
                    // Eine Kurve in cm² nur aus selbst gemessenen Werten; Schätzungen aus Fotos wären Scheinzahlen.
                    if spot.checks.allSatisfy(\.isMeasured) { chart }
                }
                causes
                ReportLabel(text: T("spot.plan"))
                RoadmapView(steps: roadmap)
                if spot.isResolved {
                    Button(T("spot.reopen")) { spot.resolvedAt = nil; persist() }
                        .buttonStyle(.secondary)
                }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .task {
            // Nur für Bildschirmfotos (`-shotFocus compare`): zum Vergleich der Fotos rollen.
            guard ScreenshotSupport.focus == "compare" || start == "compare" else { return }
            try? await Task.sleep(for: .milliseconds(400))
            reader.scrollTo("compare", anchor: .top)
        }
        }
        .screenBackground()
        .navigationTitle(spot.room.title)
        .navigationBarTitleDisplayMode(.inline)
        // Fester Hintergrund der Kopfleiste: beim Rollen schimmert sonst Inhalt unter dem Titel durch.
        .toolbarBackground(Color(.systemBackground), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { showLetter = true } label: { Label(T("spot.letter"), systemImage: "envelope") }
                    Button(role: .destructive) { delete() } label: { Label(T("spots.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle").accessibilityLabel(T("a11y.more"))
                }
            }
        }
        .sheet(isPresented: $showCause) {
            CauseCheckView(spot: spot) { persist() }
        }
        .sheet(isPresented: $showLetter) {
            LetterView(spot: spot) { spot.landlordNotifiedAt = .now; persist() }
        }
        .sheet(isPresented: $showAir) { AirView() }
        .sheet(isPresented: $showGuide) { RemovalGuideView(analysis: spot.latestAnalysis) }
        .onAppear {
            selected = spot.latest
            if start == "pdf" { showLetter = true }
            // Nur für Bildschirmfotos (`-openSheet cause|guide|letter|pdf`).
            if let sheet = ScreenshotSupport.openSheet {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    switch sheet {
                    case "cause": showCause = true
                    case "guide": showGuide = true
                    case "letter", "pdf": showLetter = true
                    default: break
                    }
                }
            }
        }
    }

    private var trendNote: String? {
        guard let analysis = spot.latestAnalysis else { return nil }
        return Rules.urgencyTrendNote(Rules.urgency(analysis, sensitive: AppRecipe.isSensitive), trend: spot.trend)
    }

    private func compareBase(first: SpotCheck, last: SpotCheck) -> SpotCheck {
        if let selected, selected.id != last.id { return selected }
        return first
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let photo = (selected ?? spot.latest)?.photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(maxWidth: .infinity).frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .accessibilityHidden(true)
            }
            ReportLabel(text: spot.kind.suspectedTitle)
            Text(spot.latestAnalysis?.finding.title ?? spot.title)
                .font(theme.heading(.title2)).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                Label(spot.title, systemImage: spot.room.symbol)
                    .font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                Spacer()
                // Steht die Entwicklung schon im Satz zur Dringlichkeit, nicht noch einmal daneben.
                if trendNote == nil { TrendTag(trend: spot.trend) }
            }
            if let analysis = spot.latestAnalysis {
                let level = Rules.urgency(analysis, sensitive: AppRecipe.isSensitive)
                UrgencyLine(level: level, reason: Rules.urgencyReason(analysis, sensitive: AppRecipe.isSensitive),
                            trendNote: Rules.urgencyTrendNote(level, trend: spot.trend))
            }
        }
    }

    /// Alle Fotos als Leiste; Tippen zeigt das Foto oben.
    private var timeline: some View {
        VStack(alignment: .leading, spacing: 10) {
            ReportLabel(text: T("spot.timeline", "\(spot.checks.count)"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(spot.timeline) { check in
                        Button { selected = check; Haptics.tick() } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                SpotThumb(photo: check.photo, kind: spot.kind, size: 76)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 6)
                                            .strokeBorder(selected?.id == check.id ? theme.accent : .clear, lineWidth: 3)
                                    }
                                Text(check.date.formatted(.dateTime.day().month(.abbreviated)))
                                    .font(theme.font(.caption, weight: .semibold))
                                Text(check.areaText).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                Text(check.areaSource).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                    .frame(width: 76, alignment: .leading).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("a11y.check", check.date.formatted(date: .abbreviated, time: .omitted), check.areaText + ", " + check.areaSource))
                    }
                    if !spot.isResolved {
                        Button(action: onRecheck) {
                            VStack(spacing: 6) {
                                Image(systemName: "camera.fill").font(.system(size: 20, weight: .bold))
                                Text(T("spot.recheck.short")).font(theme.font(.caption, weight: .semibold))
                            }
                            .foregroundStyle(theme.accent)
                            .frame(width: 76, height: 76)
                            .background(RoundedRectangle(cornerRadius: 6).strokeBorder(theme.accent, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("a11y.recheck", spot.title))
                    }
                }
            }
            if let next = spot.nextCheckAt, !spot.isResolved {
                Label(T("spot.next", next.formatted(date: .abbreviated, time: .omitted)), systemImage: "calendar")
                    .font(theme.font(.footnote)).foregroundStyle(spot.isCheckDue ? theme.accentSecondary : .secondary)
            }
        }
    }

    private var chart: some View {
        ReportCard(title: T("spot.chart")) {
            Chart(spot.timeline) { check in
                AreaMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(theme.accent.opacity(0.15))
                LineMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(theme.accent)
                PointMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(theme.accent)
            }
            .chartYAxisLabel("cm²")
            .frame(height: 150)
            if let first = spot.first, let last = spot.latest,
               let change = Growth.percentChange(previous: first.areaCm2, latest: last.areaCm2,
                                                 previousMeasured: first.isMeasured, latestMeasured: last.isMeasured) {
                Text(T("spot.chart.since", change > 0 ? "+\(change)" : "\(change)", first.date.formatted(date: .abbreviated, time: .omitted)))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    private var causes: some View {
        let ranked = spot.rankedCauses
        let answered = CauseCheck.answeredCount(spot.causeAnswers)
        return ReportCard(title: T("result.causes")) {
            if ranked.isEmpty {
                Text(T("spot.causes.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            } else {
                CauseBars(ranked: ranked)
                if let top = ranked.first {
                    Text(top.cause.fix).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(answered >= CauseCheck.minimumAnswered ? T("spot.causes.checked", "\(answered)") : T("spot.causes.unchecked"))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
            Button { showCause = true } label: {
                Label(answered > 0 ? T("spot.causes.edit") : T("spot.causes.start"), systemImage: "checklist")
            }
            .buttonStyle(.secondary)
        }
    }

    private var roadmap: [RoadmapStep] {
        let facts = self.facts
        let done = SpotPlanner.completed(facts)
        let current = SpotPlanner.current(facts)
        let analysis = spot.latestAnalysis
        return SpotPlanner.steps(facts).map { id in
            let state: RoadmapStep.Status = done.contains(id) ? .done : (id == current ? .current : .upcoming)
            switch id {
            case "photo":
                return RoadmapStep(id: id, title: T("step.photo"),
                                   detail: T("step.photo.d", spot.first?.date.formatted(date: .abbreviated, time: .omitted) ?? "–"), state: state)
            case "cause":
                return RoadmapStep(id: id, title: T("step.cause"), detail: T("step.cause.d"), state: state,
                                   actionTitle: T("step.cause.cta"), action: { showCause = true })
            case "air":
                return RoadmapStep(id: id, title: T("step.air"), detail: T("step.air.d"), state: state,
                                   actionTitle: T("step.air.cta"), action: { showAir = true })
            case "pro":
                let trade = analysis?.professional.trade ?? ""
                return RoadmapStep(id: id, title: T("step.pro"),
                                   detail: trade.isEmpty ? T("step.pro.d") : T("step.pro.trade", trade), state: state,
                                   actionTitle: T("step.done"), action: { markDone(id) })
            case "remove":
                return RoadmapStep(id: id, title: T("step.remove"), detail: T("step.remove.d"), state: state,
                                   actionTitle: T("step.remove.cta"), action: { showGuide = true },
                                   secondaryTitle: T("step.done"), secondaryAction: { markDone(id) })
            case "landlord":
                let detail = spot.landlordNotifiedAt.map { T("step.landlord.done", $0.formatted(date: .abbreviated, time: .omitted)) } ?? T("step.landlord.d")
                return RoadmapStep(id: id, title: T("step.landlord"), detail: detail, state: state,
                                   actionTitle: T("step.landlord.cta"), action: { showLetter = true },
                                   secondaryTitle: T("step.landlord.already"), secondaryAction: { spot.landlordNotifiedAt = .now; persist() })
            case "recheck":
                let next = spot.nextCheckAt?.formatted(date: .abbreviated, time: .omitted) ?? "–"
                return RoadmapStep(id: id, title: T("step.recheck"), detail: T("step.recheck.d", next), state: state,
                                   actionTitle: T("step.recheck.cta"), action: onRecheck)
            default:
                return RoadmapStep(id: id, title: T("step.resolve"), detail: T("step.resolve.d"), state: state,
                                   actionTitle: T("step.resolve.cta"), action: resolve)
            }
        }
    }

    private func markDone(_ id: String) {
        var steps = spot.doneSteps
        steps.insert(id)
        spot.doneSteps = steps
        Haptics.success()
        persist()
    }

    private func resolve() {
        spot.resolvedAt = .now
        spot.nextCheckAt = nil
        Reminders.cancel(["wandklar.recheck.\(spot.id.uuidString)"])
        Haptics.success()
        persist()
    }

    private func persist() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let readings = (try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0
        Achievements.evaluate(spots: all, readings: readings, badges: badges)
    }

    private func delete() {
        Reminders.cancel(["wandklar.recheck.\(spot.id.uuidString)"])
        context.delete(spot)
        try? context.save()
        dismiss()
    }
}

/// Anleitung zum Entfernen einer kleinen Fläche (aus dem letzten Befund).
struct RemovalGuideView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let analysis: MoldAnalysis?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let analysis, Rules.diyRemovalAllowed(analysis, sensitive: AppRecipe.isSensitive) {
                        Text(T("result.remove.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        ReportCard(title: T("result.remove")) { NumberedList(items: analysis.removal.steps) }
                        if !analysis.removal.materials.isEmpty {
                            ReportCard(title: T("result.materials")) { BulletList(items: analysis.removal.materials, symbol: "bag") }
                        }
                        if !analysis.removal.avoid.isEmpty {
                            ReportCard(title: T("result.avoid"), tint: .red) { BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: .red) }
                        }
                    } else {
                        Text(T("guide.none")).font(theme.font(.body)).foregroundStyle(.secondary)
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("step.remove"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }
}
