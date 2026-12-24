import SwiftUI
import SwiftData
import Charts
import PhotoCore

extension Spot {
    func facts(isTenant: Bool, sensitive: Bool, airingActive: Bool) -> SpotPlanner.Facts {
        let analysis = latestAnalysis, earlier = earlierAnalyses
        let needsPro = analysis.map {
            Rules.needsProfessional($0, sensitive: sensitive) || Rules.earlierNeedsProfessional(earlier, now: $0, sensitive: sensitive)
        }
        return SpotPlanner.Facts(
            checkCount: checks.count,
            causeAnswered: CauseCheck.answeredCount(causeAnswers),
            topCause: rankedCauses.first?.cause,
            airingActive: airingActive,
            diyAllowed: analysis.map { AppRecipe.mayRemoveSelf($0, earlier: earlier) } ?? false,
            needsPro: needsPro ?? false,
            isTenant: isTenant,
            landlordNotified: landlordNotifiedAt != nil,
            manualDone: doneSteps,
            isResolved: isResolved,
            checkDue: isCheckDue,
            growing: trend == .growing
        )
    }
}

/// Eine Stelle: Fotoverlauf, Entwicklung der Fläche, Ursachen und Fahrplan.
struct SpotDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(ReminderCenter.self) private var reminders
    /// Nur damit sich der Fahrplan neu zeichnet, wenn der Lüftungsplan ein- oder ausgeschaltet wird.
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
    @State private var showMeasure = false
    @State private var drawOn: SpotCheck?
    @State private var confirmDelete = false
    @State private var confirmResolve = false
    @State private var confirmPhotoDelete = false
    @State private var showEdit = false
    @State private var day = Date.now

    private var facts: SpotPlanner.Facts {
        spot.facts(isTenant: AppRecipe.isTenant, sensitive: AppRecipe.isSensitive, airingActive: airingActive || AiringLog.isInUse())
    }

    var body: some View {
        let _ = day
        page
        .confirmationDialog(T("spots.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("spots.delete"), role: .destructive, action: delete)
        } message: { Text(T("spots.delete.message")) }
        .confirmationDialog(T("spot.photo.delete.title", (selected?.date ?? .now).mediumDay), isPresented: $confirmPhotoDelete,
                            titleVisibility: .visible) {
            Button(T("spot.photo.delete"), role: .destructive, action: deletePhoto)
        } message: { Text(T("spot.photo.delete.message")) }
        .confirmationDialog(T("resolve.title"), isPresented: $confirmResolve, titleVisibility: .visible) {
            Button(T("step.resolve.cta"), action: resolve)
        } message: { Text(T("resolve.message")) }
        .onNewDay { day = .now }
        .onAppear(perform: prepare)
    }

    /// Getrennt von den Rückfragen, damit der Compiler die lange Kette in Teilen prüft.
    private var page: some View {
        scroll
        .wandBackground()
        .navigationTitle(spot.room.title)
        .navigationBarTitleDisplayMode(.inline)
        // Fester Hintergrund der Kopfleiste: beim Rollen schimmert sonst Inhalt unter dem Titel durch.
        .toolbarBackground(Style.paper, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .primaryAction) { menu } }
        .sheet(isPresented: $showEdit) { EditSpotSheet(spot: spot) { persist(); replan(ask: false) } }
        .sheet(isPresented: $showMeasure) {
            MeasureSheet { width, height in
                spot.latest?.setMeasured(widthCm: width, heightCm: height)
                Haptics.success()
                persist()
            }
            .presentationDetents([.medium])
        }
        .fullScreenCover(item: $drawOn) { check in DrawOnCheck(check: check) }
        .sheet(isPresented: $showCause) {
            CauseCheckView(spot: spot) { persist() }
        }
        .sheet(isPresented: $showLetter) {
            LetterView(spot: spot) { spot.landlordNotifiedAt = .now; persist() }
        }
        .sheet(isPresented: $showAir) { AirView(closes: true) }
        .sheet(isPresented: $showGuide) { RemovalGuideView(analysis: spot.latestAnalysis, earlier: spot.earlierAnalyses) }
    }

    private var menu: some View {
        Menu {
            Button { showLetter = true } label: { Label(T("spot.letter"), systemImage: "envelope") }
            Button { spot.remindsMe.toggle(); persist(); replan(ask: spot.remindsMe) } label: {
                Label(spot.remindsMe ? T("spot.remind.off") : T("spot.remind.on"), systemImage: spot.remindsMe ? "bell.slash" : "bell")
            }
            Button { showEdit = true } label: { Label(T("spot.edit"), systemImage: "pencil") }
            if !spot.isResolved {
                Button { confirmResolve = true } label: { Label(T("step.resolve.cta"), systemImage: "checkmark.circle") }
            }
            if spot.checks.count >= 2, selected != nil {
                Button(role: .destructive) { confirmPhotoDelete = true } label: { Label(T("spot.photo.delete"), systemImage: "photo") }
            }
            Button(role: .destructive) { confirmDelete = true } label: { Label(T("spots.delete"), systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis.circle").accessibilityLabel(T("a11y.more"))
        }
    }

    private func prepare() {
        selected = spot.latest
        if start == "pdf" { showLetter = true }
        // Nur für Bildschirmfotos (`-openSheet cause|guide|letter|pdf|edit|measure`).
        guard let sheet = ScreenshotSupport.openSheet else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            switch sheet {
            case "cause": showCause = true
            case "guide": showGuide = true
            case "letter", "pdf": showLetter = true
            case "edit": showEdit = true
            case "measure": showMeasure = true
            default: break
            }
        }
    }

    private var scroll: some View {
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if spot.checks.count >= 2, let first = spot.first, let last = spot.latest {
                    // Tippen auf ein älteres Foto vergleicht dieses mit dem neuesten, sonst das vorige mit dem neuesten.
                    let base = compareBase(last: last) ?? first
                    CompareCard(before: ComparePhoto(check: base), after: ComparePhoto(check: last)).id("compare")
                    OutlineRequest(checks: [base, last]) { drawOn = $0 }
                } else if let only = spot.latest {
                    KringelPhoto(image: only.photo.flatMap(UIImage.init(data:)), outline: only.outline, kind: spot.kind)
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
                    OutlineRequest(checks: [only]) { drawOn = $0 }
                }
                timeline
                sizeCard
                // Eine Kurve in cm² nur aus selbst gemessenen Werten; Schätzungen aus Fotos wären Scheinzahlen.
                if spot.checks.count >= 2, spot.checks.allSatisfy(\.isMeasured) { chart }
                causes
                ReportLabel(text: T("spot.plan"))
                RoadmapView(steps: roadmap)
                if spot.isResolved {
                    Button(T("spot.reopen"), action: reopen)
                        .buttonStyle(.chalkOutline)
                }
                Text(T("result.disclaimer")).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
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
    }

    private var trendNote: String? {
        guard let analysis = spot.latestAnalysis else { return nil }
        return Rules.urgencyTrendNote(Rules.urgency(analysis, sensitive: AppRecipe.isSensitive), trend: spot.trend)
    }

    private func compareBase(last: SpotCheck) -> SpotCheck? {
        if let selected, selected.id != last.id { return selected }
        return spot.timeline.dropLast().last
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            PageTitle(text: spot.label.isEmpty ? spot.kind.suspectedTitle : spot.label)
            Text(spot.label.isEmpty ? spot.room.title : "\(spot.room.title) · \(spot.kind.suspectedTitle)")
                .font(Style.text(16)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
            if let analysis = spot.latestAnalysis, !spot.isResolved {
                UrgencyLine(level: Rules.urgency(analysis, sensitive: AppRecipe.isSensitive),
                            reason: Rules.urgencyReason(analysis, sensitive: AppRecipe.isSensitive), trendNote: trendNote)
                    .padding(.top, 6)
            }
        }
    }

    /// Größe des neuesten Fotos: grob geschätzt oder selbst gemessen; Messen geht auch später noch.
    @ViewBuilder private var sizeCard: some View {
        if let last = spot.latest, last.areaCm2 > 0 {
            ReportCard(title: T("result.area")) {
                AreaMeter(areaCm2: last.areaCm2, measured: last.isMeasured)
                Button(last.isMeasured ? T("measure.again") : T("measure.open")) { showMeasure = true }
                    .font(Style.text(15, relativeTo: .subheadline, bold: true)).tint(Style.accentText)
                    .frame(minHeight: 44)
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
                                SpotThumb(check: check, kind: spot.kind, size: 76)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous)
                                            .strokeBorder(selected?.id == check.id ? Style.ink : .clear, lineWidth: 2)
                                    }
                                Text(check.date.shortDay)
                                    .font(theme.font(.caption, weight: .semibold))
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("a11y.check", check.date.mediumDay, check.areaText + ", " + check.areaSource))
                    }
                    if !spot.isResolved {
                        Button(action: onRecheck) {
                            VStack(spacing: 6) {
                                Image(systemName: "camera").font(.system(size: 20, weight: .regular))
                                Text(T("spot.recheck.short")).font(theme.font(.caption, weight: .semibold))
                            }
                            .foregroundStyle(Style.accentText)
                            .frame(width: 76, height: 76)
                            .background(Style.soft, in: RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("a11y.recheck", spot.title))
                    }
                }
            }
            if let next = spot.nextCheckAt, !spot.isResolved {
                Text(nextText(next))
                    .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if spot.remindsMe, reminders.isDenied { ReminderHint() }
            }
        }
    }

    /// Erinnerung nur zusagen, wenn iOS sie auch zustellt.
    private func nextText(_ date: Date) -> String {
        if spot.isCheckDue { return T("spot.next.due") }
        return spot.remindsMe && reminders.isAllowed ? T("spot.next.remind", date.dayAndMonth) : T("spot.next", date.dayAndMonth)
    }

    private var chart: some View {
        ReportCard(title: T("spot.chart")) {
            Chart(spot.timeline) { check in
                AreaMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(Style.kringel.opacity(0.15))
                LineMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(Style.kringel)
                PointMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(Style.kringel)
            }
            .chartYAxisLabel("cm²")
            .frame(height: 150)
            if let first = spot.first, let last = spot.latest,
               let change = Growth.percentChange(first.sample, last.sample) {
                Text(T("spot.chart.since", change > 0 ? "+\(change)" : "\(change)", first.date.mediumDay))
                    .font(theme.font(.footnote)).foregroundStyle(Style.mute)
            }
        }
    }

    private var causes: some View {
        let ranked = spot.rankedCauses
        let answered = CauseCheck.answeredCount(spot.causeAnswers)
        return ReportCard(title: T("result.causes")) {
            if ranked.isEmpty {
                Text(T("spot.causes.none")).font(theme.font(.subheadline)).foregroundStyle(Style.mute)
            } else {
                CauseBars(ranked: ranked)
                if let top = ranked.first {
                    Text(top.cause.fix).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(answered >= CauseCheck.minimumAnswered ? T("spot.causes.checked", "\(answered)") : T("spot.causes.unchecked"))
                .font(theme.font(.caption)).foregroundStyle(Style.mute)
            Button(answered > 0 ? T("spot.causes.edit") : T("spot.causes.start")) { showCause = true }
                .buttonStyle(.chalkOutline)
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
                                   detail: T("step.photo.d", spot.first?.date.mediumDay ?? "–"), state: state)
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
                let detail = spot.landlordNotifiedAt.map { T("step.landlord.done", $0.mediumDay) } ?? T("step.landlord.d")
                return RoadmapStep(id: id, title: T("step.landlord"), detail: detail, state: state,
                                   actionTitle: T("step.landlord.cta"), action: { showLetter = true },
                                   secondaryTitle: T("step.landlord.already"), secondaryAction: { spot.landlordNotifiedAt = .now; persist() })
            case "recheck":
                let next = spot.nextCheckAt?.mediumDay ?? "–"
                return RoadmapStep(id: id, title: T("step.recheck"), detail: T("step.recheck.d", next), state: state,
                                   actionTitle: T("step.recheck.cta"), action: onRecheck)
            default:
                return RoadmapStep(id: id, title: T("step.resolve"), detail: T("step.resolve.d"), state: state,
                                   actionTitle: T("step.resolve.cta"), action: { confirmResolve = true })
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
        reminders.cancel(spot: spot.id)
        Haptics.success()
        persist()
    }

    /// Wieder öffnen heißt auch: wieder ein Kontrollfoto planen.
    private func reopen() {
        spot.reopen()
        let days = spot.latestAnalysis.map { Rules.recheckDays($0, sensitive: AppRecipe.isSensitive) } ?? 7
        spot.nextCheckAt = Calendar.current.date(byAdding: .day, value: days, to: .now)
        persist()
        replan(ask: false)
    }

    private func replan(ask: Bool) {
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let center = reminders
        Task { if ask { _ = await center.enable(spots: all) } else { await center.sync(spots: all) } }
    }

    private func persist() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let readings = (try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0
        Achievements.evaluate(spots: all, readings: readings, badges: badges)
    }

    private func deletePhoto() {
        guard let check = selected else { return }
        selected = nil
        spot.remove(check, from: context)
        persist()
        selected = spot.latest
    }

    private func delete() {
        reminders.cancel(spot: spot.id)
        // Erst schließen, dann löschen: Sonst zeichnet sich diese Seite noch einmal mit einer gelöschten Stelle.
        let context = self.context, spot = self.spot
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            context.delete(spot)
            try? context.save()
        }
    }
}

/// Raum und Namen einer Stelle ändern.
struct EditSpotSheet: View {
    @Environment(\.dismiss) private var dismiss
    let spot: Spot
    let onSave: () -> Void
    @State private var room: Room
    @State private var label: String

    init(spot: Spot, onSave: @escaping () -> Void) {
        self.spot = spot
        self.onSave = onSave
        _room = State(initialValue: spot.room)
        _label = State(initialValue: spot.label)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ReportLabel(text: T("save.room"))
                    RoomGrid(room: $room)
                    ReportLabel(text: T("save.label"))
                    TextField(T("save.label.placeholder"), text: $label)
                        .font(Style.text())
                        .softCard(padding: 14)
                }
                .padding(Style.gutter)
            }
            .wandBackground()
            .navigationTitle(T("spot.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        spot.roomRaw = room.rawValue
                        spot.label = label.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }
}

/// Anleitung zum Entfernen einer kleinen Fläche (aus dem letzten Befund).
struct RemovalGuideView: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: MoldAnalysis?
    var earlier: [MoldAnalysis] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let analysis, AppRecipe.mayRemoveSelf(analysis, earlier: earlier) {
                        RemovalSteps(removal: analysis.removal)
                    } else {
                        Text(AppRecipe.householdKnown ? T("guide.none") : T("guide.unknownHousehold")).font(Style.text()).foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(20)
            }
            .wandBackground()
            .navigationTitle(T("step.remove"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }
}
