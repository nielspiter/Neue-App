import SwiftUI
import SwiftData
import Charts
import PhotoCore

extension Spot {
    func facts(isTenant: Bool, sensitive: Bool, householdKnown: Bool = true, airingActive: Bool) -> SpotPlanner.Facts {
        let decision = decision(sensitive: sensitive, householdKnown: householdKnown)
        var done = doneSteps
        // Zählt der Haken „Fachleute“ nicht mehr, steht der Schritt auch im Fahrplan neu an.
        if decision?.awaitsProfessional == true { done.remove("pro") }
        return SpotPlanner.Facts(
            checkCount: checks.count,
            causeAnswered: CauseCheck.answeredCount(causeAnswers),
            topCause: rankedCauses.first?.cause,
            airingActive: airingActive,
            diyAllowed: decision?.allowsSelfRemoval ?? false,
            needsPro: decision?.needsProfessional ?? false,
            isTenant: isTenant,
            landlordNotified: landlordNotifiedAt != nil,
            manualDone: done,
            isResolved: isResolved,
            checkDue: isCheckDue || latest?.isRated == false,
            growing: trend == .growing
        )
    }
}

/// Eine Stelle: Vergleich mit Schieber, Dringlichkeit, nächster Schritt (auch Fachleute), Fotoverlauf, Ursachen und Fahrplan.
struct SpotDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(ReminderCenter.self) private var reminders
    /// Nur damit sich der Fahrplan neu zeichnet, wenn der Lüftungsplan ein- oder ausgeschaltet wird.
    @AppStorage(AiringLog.activeKey) private var airingActive = false

    @Bindable var spot: Spot
    /// Stelle, deren Mängelanzeige sich gleich öffnen soll (nach „Speichern und Mängelanzeige“).
    @Binding var letterFor: UUID?
    let onRecheck: () -> Void
    /// Auswertung eines Fotos nachholen, das ohne Netz gespeichert wurde.
    let onRate: (SpotCheck) -> Void

    private enum CauseSheet: String, Identifiable { case questions, correct; var id: String { rawValue } }
    @State private var causeSheet: CauseSheet?
    @State private var showLetter = false
    @State private var showAir = false
    @State private var showGuide = false
    @State private var selected: SpotCheck?
    @State private var showMeasure = false
    @State private var drawOn: SpotCheck?
    @State private var confirmResolve = false
    @State private var confirmReopen = false
    @State private var confirmFixed = false
    @State private var showEdit = false
    @State private var dating: SpotCheck?
    @State private var day = Date.now

    private var decision: RemovalDecision? { AppRecipe.decision(for: spot) }

    private var facts: SpotPlanner.Facts {
        spot.facts(isTenant: AppRecipe.isTenant, sensitive: AppRecipe.isSensitive, householdKnown: AppRecipe.householdKnown, airingActive: airingActive || AiringLog.isInUse())
    }

    var body: some View {
        let _ = day
        statements
        .confirmationDialog(T("resolve.title"), isPresented: $confirmResolve, titleVisibility: .visible) {
            Button(T("step.resolve.cta"), action: resolve)
        } message: { Text(T("resolve.message")) }
        .onNewDay { day = .now }
        .onAppear(perform: prepare)
        .onChange(of: letterFor, initial: true) { _, wanted in
            guard wanted == spot.id else { return }
            letterFor = nil
            showLetter = true
        }
    }

    /// Ausdrückliche Angaben: Stelle wieder da, Ursache behoben.
    private var statements: some View {
        page
        .confirmationDialog(T("reopen.title"), isPresented: $confirmReopen, titleVisibility: .visible) {
            Button(T("reopen.yes")) { reopen(returned: true) }
            Button(T("reopen.no")) { reopen(returned: false) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("reopen.message")) }
        .confirmationDialog(T("water.fixed.title"), isPresented: $confirmFixed, titleVisibility: .visible) {
            Button(T("water.fixed.cta")) {
                spot.markCauseFixed()
                if persist() { Haptics.success() }
            }
            // Führt zu den Fragen: Dort lässt sich genau die falsche Antwort berichtigen.
            if spot.hasWaterHintFromAnswers { Button(T("cc.change.wrong")) { causeSheet = .correct } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("water.fixed.message")) }
    }

    /// Getrennt von den Rückfragen, damit der Compiler die lange Kette in Teilen prüft.
    private var page: some View {
        scroll
        .wandBackground()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        // Fester Hintergrund der Kopfleiste: beim Rollen schimmert sonst Inhalt unter dem Titel durch.
        .toolbarBackground(Style.paper, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                if !letterIsNext { Button(T("spot.letter")) { showLetter = true } }
                menu
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !spot.isResolved {
                BottomBar {
                    Button { onRecheck() } label: {
                        Label(typeSize.isAccessibilitySize ? T("spots.recheck") : T("home.due.button"), systemImage: "camera")
                    }
                    .buttonStyle(.chalkPrimary)
                    .accessibilityLabel(T("a11y.recheck", spot.title))
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditSpotSheet(spot: spot) {
                guard persist() else { return false }
                replan(ask: false)
                return true
            }
        }
        .sheet(item: $dating) { check in
            PhotoDateSheet(value: ScreenshotSupport.openSheet == "date" ? nil : check.photoDate) { check.photoDate = $0; persist() }.presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showMeasure) {
            MeasureSheet { width, height in
                spot.latestRated?.setMeasured(widthCm: width, heightCm: height)
                if persist() { Haptics.success() }
            }
            .presentationDetents([.medium])
        }
        .fullScreenCover(item: $drawOn) { check in DrawOnCheck(check: check) }
        .sheet(item: $causeSheet) { sheet in
            CauseCheckView(spot: spot, correcting: sheet == .correct) { persist() }
        }
        .sheet(isPresented: $showLetter) {
            LetterView(spot: spot) {
                spot.landlordNotifiedAt = .now
                return persist()
            }
        }
        .sheet(isPresented: $showAir) { AirView(closes: true) }
        .sheet(isPresented: $showGuide) { RemovalGuideView(decision: decision) }
    }

    private var menu: some View {
        Menu {
            Button { spot.remindsMe.toggle(); persist(); replan(ask: spot.remindsMe) } label: {
                Label(spot.remindsMe ? T("spot.remind.off") : T("spot.remind.on"), systemImage: spot.remindsMe ? "bell.slash" : "bell")
            }
            Button { showEdit = true } label: { Label(T("spot.edit"), systemImage: "pencil") }
            if let photo = selected ?? spot.latest {
                Button { dating = photo } label: { Label(T("photo.date.change"), systemImage: "calendar") }
            }
            if spot.mayResolve {
                Button { confirmResolve = true } label: { Label(T("step.resolve.cta"), systemImage: "checkmark.circle") }
            }
            if spot.checks.count >= 2, selected != nil {
                Button(role: .destructive, action: deletePhoto) { Label(T("spot.photo.delete"), systemImage: "photo") }
            }
            Button(role: .destructive, action: delete) { Label(T("spots.delete"), systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis.circle").accessibilityLabel(T("a11y.more"))
        }
    }

    private func prepare() {
        selected = spot.latest
        // Nur für Bildschirmfotos (`-openSheet cause|wrong|fixed|undo|reopen|date|guide|letter|pdf|edit|measure|removephoto`).
        guard let sheet = ScreenshotSupport.openSheet else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            switch sheet {
            case "cause", "wrong": causeSheet = .questions
            case "correct": causeSheet = .correct
            case "fixed": confirmFixed = true
            case "undo": spot.markCauseFixed()
            case "reopen": confirmReopen = true
            case "date": dating = spot.latest
            case "guide": showGuide = true
            case "letter", "pdf": showLetter = true
            case "edit": showEdit = true
            case "measure": showMeasure = true
            case "removephoto": deletePhoto()
            default: break
            }
        }
    }

    private var scroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // In den größten Schriften schiebt der Vergleich die Dringlichkeit weit nach unten: dann steht sie davor.
                if typeSize.isAccessibilitySize { header }
                if let pair = comparePair {
                    VStack(alignment: .leading, spacing: 10) {
                        CompareCard(before: ComparePhoto(check: pair.base), after: ComparePhoto(check: pair.last), showsVerdict: false,
                                    grows: FreshPhoto.shared.id == pair.last.id ? pair.last.id : nil)
                        OutlineRequest(checks: [pair.base, pair.last]) { drawOn = $0 }
                    }
                } else if let only = spot.latest {
                    VStack(alignment: .leading, spacing: 10) {
                        WallPicture(image: only.photo.flatMap(UIImage.init(data:)), outline: only.outline, kind: spot.kind)
                            .frame(height: 240)
                            .padding(.horizontal, -Style.gutter)
                        Text(T("spots.trend.single")).font(Style.heading(22, relativeTo: .title2)).foregroundStyle(Style.ink)
                        Text(T("spots.single.note")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        OutlineRequest(checks: [only]) { drawOn = $0 }
                    }
                }
                if !typeSize.isAccessibilitySize { header }
                unratedCard
                timeline
                sizeCard
                // Eine Kurve in cm² nur aus selbst gemessenen Werten; Schätzungen aus Fotos wären Scheinzahlen.
                if spot.checks.count >= 2, spot.checks.allSatisfy(\.isMeasured) { chart }
                causes
                ReportCard(title: T("spot.plan")) { RoadmapView(steps: roadmap) }
                if spot.isResolved {
                    Button(T("spot.reopen")) { confirmReopen = true }
                        .buttonStyle(.chalkOutline)
                }
                Text(T("result.disclaimer")).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            .softTopEdge()
        }
        .softScroll()
        .softBottomEdge()
    }

    /// Zur Miete, Fachleute nötig und noch nicht gemeldet: Dann steht die Mängelanzeige als Knopf unter der Warnung statt oben in der Leiste.
    private var letterIsNext: Bool { facts.letterIsNext }

    /// Fotos des Vergleichs: Tippen auf ein älteres Foto vergleicht dieses mit dem neuesten, sonst das vorige mit dem neuesten.
    private var comparePair: (base: SpotCheck, last: SpotCheck)? {
        guard spot.checks.count >= 2, let first = spot.first, let last = spot.latest else { return nil }
        return (compareBase(last: last) ?? first, last)
    }

    @ViewBuilder private var verdict: some View {
        if let pair = comparePair {
            VerdictText(comparison: Growth.compare(pair.base.sample, pair.last.sample), since: pair.base.date,
                        change: Growth.percentChange(pair.base.sample, pair.last.sample))
            // Der gewählte Vergleich darf nicht ruhiger klingen als das Urteil über die ganze Reihe.
            if let judged = spot.strictest, judged.base.id != pair.base.id, judged.comparison.trend == .growing {
                Text(spot.trendLine).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.warn)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var trendNote: String? {
        decision.flatMap { Rules.urgencyTrendNote($0.urgency, trend: spot.trend) }
    }

    private func compareBase(last: SpotCheck) -> SpotCheck? {
        if let selected, selected.id != last.id { return selected }
        return spot.strictest?.base
    }

    /// Welche Stelle, ein Urteil (die Dringlichkeit, als Einziges farbig), was der Vergleich zeigt, dann die Warnung mit ihrem Knopf.
    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(spot.title).font(Style.heading(17)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if spot.isResolved || spot.latestAnalysis == nil {
                    Text(spot.resolvedAt.map { T("spots.resolvedOn", $0.shortDay) } ?? spot.kind.suspectedTitle)
                        .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let decision, !spot.isResolved {
                let level = decision.urgency
                UrgencyLine(level: level, statement: level.statement(spot.kind),
                            reason: decision.urgencyReason, trendNote: trendNote)
                // In den größten Schriften steht die Warnung vor dem Vergleich, sonst rutscht sie unter den Rand.
                if !typeSize.isAccessibilitySize { verdict }
                if spot.showsReturn {
                    Text(T("spots.trend.returned")).font(Style.heading(17)).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
                }
                NextStepBox(decision: decision)
                if letterIsNext { Button(T("spot.letter")) { showLetter = true }.buttonStyle(.chalkOutline) }
                if typeSize.isAccessibilitySize { verdict }
            } else {
                verdict
            }
        }
    }

    /// Fotos, die ohne Auswertung gespeichert wurden: Sie lässt sich hier nachholen.
    @ViewBuilder private var unratedCard: some View {
        if let waiting = spot.unrated.last {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("unrated.title", waiting.date.dayAndMonth)).font(Style.heading(17)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("unrated.rate")) { onRate(waiting) }.buttonStyle(.chalkOutline)
            }
            .softCard(padding: 14)
        }
    }

    /// Größe des neuesten Fotos: grob geschätzt oder selbst gemessen; Messen geht auch später noch.
    @ViewBuilder private var sizeCard: some View {
        if let last = spot.latestRated, last.areaCm2 > 0 {
            ReportCard(title: T("result.area")) {
                AreaMeter(areaCm2: last.areaCm2, measured: last.isMeasured)
                Button { showMeasure = true } label: { TextLink(text: last.isMeasured ? T("measure.again") : T("measure.open")) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// Alle Fotos nebeneinander; Tippen vergleicht das gewählte oben mit dem neuesten.
    private var timeline: some View {
        ReportCard(title: T("spot.timeline", "\(spot.checks.count)")) {
            KringelStrip(checks: spot.timeline, selected: selected?.id) { check in selected = check; Haptics.tick() }
            if spot.checks.contains(where: { !$0.isDateConfirmed }) {
                Button { dating = spot.timeline.first { !$0.isDateConfirmed } } label: { TextLink(text: T("photo.date.unverified")) }
                    .buttonStyle(.plain)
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
                    .foregroundStyle(Style.ink.opacity(0.08))
                LineMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(Style.ink)
                PointMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.area"), check.areaCm2))
                    .foregroundStyle(Style.ink)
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
            Button(answered > 0 ? T("spot.causes.edit") : T("spot.causes.start")) { causeSheet = .questions }
                .buttonStyle(.chalkOutline)
            // Den Hinweis auf Wasser hebt nur diese ausdrückliche Angabe auf, nie ein neues Foto oder ein „Nein“.
            if spot.hasWaterHint {
                Text(T("water.fixed.note")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("water.fixed.cta")) { confirmFixed = true }.buttonStyle(.chalkOutline)
            }
            if let fixed = spot.causeFixedAt {
                Text(T("water.fixed.done", fixed.mediumDay)).font(theme.font(.caption)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Button { spot.undoCauseFixed(); Haptics.tick(); persist() } label: { TextLink(text: T("water.fixed.undo")) }
                    .buttonStyle(.plain)
            }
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
                                   actionTitle: T("step.cause.cta"), action: { causeSheet = .questions })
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
                let detail = spot.landlordNotifiedAt.map { T("step.landlord.done", $0.mediumDay) }
                    ?? T(spot.kind == .waterDamage ? "step.landlord.water" : "step.landlord.d")
                return RoadmapStep(id: id, title: T("step.landlord"), detail: detail, state: state,
                                   actionTitle: T("step.landlord.cta"), action: { showLetter = true },
                                   secondaryTitle: T("step.landlord.already"), secondaryAction: { spot.landlordNotifiedAt = .now; persist() })
            case "recheck":
                let next = spot.nextCheckAt?.mediumDay ?? "–"
                return RoadmapStep(id: id, title: T("step.recheck"), detail: T("step.recheck.d", next), state: state,
                                   actionTitle: T("step.recheck.cta"), action: onRecheck)
            default:
                return RoadmapStep(id: id, title: T("step.resolve"), detail: T("step.resolve.d"), state: state,
                                   actionTitle: spot.mayResolve ? T("step.resolve.cta") : nil, action: spot.mayResolve ? { confirmResolve = true } : nil)
            }
        }
    }

    private func markDone(_ id: String) {
        if id == "pro" { spot.markProfessionalVisit(sensitive: AppRecipe.isSensitive) } else { spot.doneSteps.insert(id) }
        if persist() { Haptics.success() }
    }

    private func resolve() {
        spot.resolvedAt = .now
        spot.nextCheckAt = nil
        // Nicht gespeichert: Die Stelle ist noch offen, also bleibt auch ihre Erinnerung.
        guard persist() else { return }
        reminders.cancel(spot: spot.id)
        Haptics.success()
    }

    /// Wieder öffnen heißt auch: wieder ein Kontrollfoto planen.
    private func reopen(returned: Bool) {
        spot.reopen(returned: returned)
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

    /// Gibt zurück, ob es gespeichert ist. Wenn nicht, gilt der Stand von vorher.
    @discardableResult
    private func persist() -> Bool {
        spot.dropOutdatedVisit()
        // Wer weiterarbeitet, hat sich gegen das Zurücknehmen entschieden.
        UndoCenter.shared.clear()
        guard context.keep() else { return false }
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let readings = (try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0
        Achievements.evaluate(spots: all, readings: readings, badges: badges)
        return true
    }

    private func deletePhoto() {
        guard let check = selected else { return }
        selected = nil
        withAnimation(Moves.soft) { _ = SpotStore.delete(check, of: spot, context: context) }
        selected = spot.latest
    }

    private func delete() {
        // Erst schließen, dann löschen: Sonst zeichnet sich diese Seite noch einmal mit einer gelöschten Stelle.
        let context = self.context, spot = self.spot, reminders = self.reminders
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(Moves.soft) { SpotStore.delete(spot, context: context, reminders: reminders) }
        }
    }
}

/// Raum und Namen einer Stelle ändern.
struct EditSpotSheet: View {
    @Environment(\.dismiss) private var dismiss
    let spot: Spot
    /// Sagt, ob es gespeichert ist. Wenn nicht, bleibt das Blatt mit den Eingaben offen.
    let onSave: () -> Bool
    @State private var room: Room?
    @State private var label: String

    init(spot: Spot, onSave: @escaping () -> Bool) {
        self.spot = spot
        self.onSave = onSave
        _room = State(initialValue: spot.room)
        _label = State(initialValue: spot.label)
    }

    private var hasChanges: Bool { room != spot.room || label != spot.label }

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
            .interactiveDismissDisabled(hasChanges)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { DraftCancel(hasChanges: hasChanges) }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        if let room { spot.roomRaw = room.rawValue }
                        spot.label = label.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard onSave() else { return }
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
    let decision: RemovalDecision?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let decision, decision.allowsSelfRemoval {
                        RemovalSteps(removal: decision.analysis.removal)
                    } else {
                        Text(decision?.blockedText ?? T("guide.none")).font(Style.text()).foregroundStyle(Style.ink)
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
