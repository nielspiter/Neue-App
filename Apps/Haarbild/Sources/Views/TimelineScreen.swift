import SwiftUI
import SwiftData
import PhotoCore

/// Vergleich: Zeilen sind Bereiche, Spalten die letzten drei Checks. Darunter alle Checks, die Termine
/// und was sich in der Zeit geändert hat. Zwei Checks im Großen zeigt `ComparePage`.
struct TimelineScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @Query(sort: \Treatment.start, order: .reverse) private var treatments: [Treatment]

    let now: Date
    let onCheck: () -> Void

    @State private var showCompare = false
    @State private var showImport = false
    @State private var showDetail = false
    @State private var showAddTreatment = false
    /// Zuletzt beendet oder gelöscht: bleibt stehen, bis man etwas anderes ändert.
    @State private var undo: TreatmentUndo?

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Checks, die für den Verlauf zählen, älteste zuerst.
    private var trend: [HairCheck] { checks.filter(\.countsForTrend) }
    /// Ein Streifen je Termin, wie auf „Heute“.
    private var strips: [HairCheck] { HairMath.strips(trend, plan: planStore.plan) }
    private var canCompare: Bool { HairZone.allCases.contains { HairMath.comparePair(checks, zone: $0) != nil } }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                GeometryReader { geo in
                    ScrollView {
                        PageStack(fold: isLarge ? nil : geo.size.height - 12) { page }
                            .padding(.top, 12)
                            .padding(.bottom, 24)
                    }
                }
                if !isLarge {
                    mainButton
                        .padding(.horizontal, Ink.margin)
                        .padding(.top, 10)
                        .padding(.bottom, 14)
                        .background(Ink.page)
                        .softEdge()
                }
            }
            .inkPage()
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(isPresented: $showCompare) { ComparePage() }
            .navigationDestination(isPresented: $showDetail) {
                if let check = checks.last { CheckDetailView(check: check) }
            }
            .onAppear {
                if ScreenshotSupport.showCompare, canCompare { showCompare = true }
                if ScreenshotSupport.showDetail, !checks.isEmpty { showDetail = true }
                switch ScreenshotSupport.sheet {
                case "import": showImport = true
                case "treat": showAddTreatment = true
                default: break
                }
            }
            .sheet(isPresented: $showImport) { ImportPhotosSheet().presentationBackground(Ink.page) }
            .sheet(isPresented: $showAddTreatment) {
                AddTreatmentSheet { name, start in
                    context.insert(Treatment(name: name, start: start))
                    return context.sichernOderMelden()
                }
                .presentationBackground(Ink.page)
            }
        }
    }

    @ViewBuilder private var page: some View {
        let story = strips.count > 1 ? strips.last.flatMap { HairMath.story(of: $0, in: checks) } : nil
        VStack(alignment: .leading, spacing: 10) {
            Text(title).headline()
            if checks.isEmpty {
                Text(T("timeline.empty.none")).font(.body).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Ink.margin)
        grid
        if let story, !StoryNotes.overview(story).isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(StoryNotes.overview(story), id: \.self) { Text($0).font(.body).foregroundStyle(Ink.text) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 14)
        }
        latestChange.padding(.horizontal, Ink.margin)
        if isLarge { mainButton.padding(.horizontal, Ink.margin).padding(.top, 16) }
        if !checks.isEmpty { history.padding(.horizontal, Ink.margin).padding(.top, 32) }
        schedule.padding(.horizontal, Ink.margin).padding(.top, 36)
        changes.padding(.horizontal, Ink.margin).padding(.top, 36)
        VStack(alignment: .leading, spacing: 0) {
            tools
            Text(T("timeline.private")).font(.footnote).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 32)
    }

    // MARK: Oben

    /// Der ganze Zeitraum seit dem Startbild, dasselbe Urteil wie auf „Heute“.
    private var title: String {
        guard let first = strips.first, let last = strips.last else { return T("timeline.empty.title") }
        guard first !== last, let story = HairMath.story(of: last, in: checks) else { return T("today.start.title") }
        if story.verdict == .first || story.isInterrupted { return story.title }
        return HairWords.overall(story.change, from: (story.startCheck ?? first).date, to: last.date)
    }

    /// Drei Spalten, neueste rechts. Solange es weniger Checks gibt, bleiben die Plätze rechts leer.
    private var columns: [HairCheck?] {
        var last: [HairCheck?] = strips.suffix(3).map { $0 }
        // Beginnt der Vergleich immer wieder neu, bleibt das allererste Startbild links stehen.
        if strips.count > 3, HairMath.isInterrupted(checks) { last[0] = strips.first }
        return last + Array(repeating: nil, count: 3 - last.count)
    }

    @ViewBuilder private var grid: some View {
        let columns = self.columns
        let newest = columns.lastIndex { $0 != nil } ?? 0
        let levels = columns[newest].map { HairMath.heldLevels(of: $0, in: checks) } ?? [:]
        HStack(spacing: 2) {
            ForEach(columns.indices, id: \.self) { index in
                Text(columns[index]?.date.shortDay ?? " ")
                    .font(.subheadline.weight(index == newest ? .semibold : .regular))
                    .foregroundStyle(index == newest ? Ink.text : Ink.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.trailing, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 14)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
        ForEach(HairZone.allCases) { zone in
            VStack(alignment: .leading, spacing: 0) {
                if isLarge {
                    // In größter Schrift genügt das Wort: Die Skala bräuchte eine eigene Zeile und sähe aus wie Striche.
                    PairRow(title: zone.title, value: levels[zone]?.label ?? " ", line: false, strong: true, stacked: true)
                        .padding(.horizontal, Ink.margin)
                        .padding(.top, 7)
                        .padding(.bottom, 4)
                } else {
                    LevelRow(title: zone.title, level: levels[zone])
                        .padding(.vertical, 2)
                        .padding(.horizontal, Ink.margin)
                        .padding(.top, zone == .hairline ? 14 : 9)
                        .padding(.bottom, 5)
                }
                HStack(spacing: 2) {
                    ForEach(columns.indices, id: \.self) { index in
                        cell(columns[index], zone: zone, isNewest: index == newest && index > 0)
                    }
                }
                .frame(height: 113)
                .padding(.horizontal, Ink.margin)
            }
        }
        SampleNote()
        if levels.values.contains(.medium) {
            MediumNote().padding(.horizontal, Ink.margin).padding(.top, 8)
        }
    }

    @ViewBuilder private func cell(_ check: HairCheck?, zone: HairZone, isNewest: Bool) -> some View {
        if let check {
            NavigationLink {
                CheckDetailView(check: check, zone: zone)
            } label: {
                ZStack(alignment: .leading) {
                    if let image = check.zoneImage(zone) { CropPhoto(image: image, crop: zone.tile) } else { Ink.slot }
                    if isNewest { Rectangle().fill(Ink.signal).frame(width: 3) }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel("\(zone.title), \(check.date.fullDay)")
            .accessibilityHint(T("timeline.open.hint"))
        } else {
            ZStack {
                Ink.slot
                if strips.isEmpty { ZoneOutline(zone: zone) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityHidden(true)
        }
    }

    private var latestChange: some View {
        Button { showAddTreatment = true } label: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    Text(latestText).foregroundStyle(Ink.text).lineLimit(1)
                    Spacer(minLength: 8)
                    Text(T("treat.enter")).fontWeight(.semibold).foregroundStyle(Ink.text).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(latestText).foregroundStyle(Ink.text)
                    Text(T("treat.enter")).fontWeight(.semibold).foregroundStyle(Ink.text)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.body)
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("treat.enter")
    }

    private var latestText: String {
        guard let item = treatments.first else { return T("treat.title") }
        return "\(item.name) " + (item.end.map { T("treat.until", $0.shortDay) } ?? T("treat.since", item.start.shortDay))
    }

    private var mainButton: some View {
        Button(canCompare ? T("timeline.compare") : checks.isEmpty ? T("today.first.cta") : T("today.due.cta"),
               action: { if canCompare { showCompare = true } else { onCheck() } })
            .buttonStyle(InkButton())
            .accessibilityIdentifier(canCompare ? "timeline.compare" : "timeline.check")
    }

    // MARK: Alle Checks

    private var history: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("timeline.all")).sectionTitle().padding(.bottom, 12)
            ForEach(Array(checks.reversed())) { check in
                NavigationLink {
                    CheckDetailView(check: check)
                } label: {
                    CheckRow(check: check, story: HairMath.story(of: check, in: checks))
                }
                .buttonStyle(.plain)
            }
            Hairline()
        }
    }

    // MARK: Termine

    @ViewBuilder private var schedule: some View {
        if let plan = planStore.plan {
            let half = HalfYear(plan: plan, checks: checks, now: now)
            let zone = half.zone(preferring: plan.focusZone)
            let next = plan.nextCheck(after: HairMath.scheduleDate(checks))
            VStack(alignment: .leading, spacing: 14) {
                Text(T("plan.road")).sectionTitle()
                VStack(spacing: 7) {
                    StripBand(images: half.images(zone), zone: zone, height: 84)
                    StripDates(dates: half.dates, newest: half.checks.lastIndex { $0 != nil })
                }
                .padding(.horizontal, -Ink.margin)
                Text(HairMath.daysUntil(next, now: now) <= 0 ? T("road.due") : T("road.next", next.longDay))
                    .font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Behandlungen und Änderungen

    private var changes: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("treat.title")).sectionTitle()
            Text(treatments.isEmpty ? T("treat.empty") : T("treat.foot")).font(.subheadline).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6).padding(.bottom, 14)
            if let undo {
                Text(undo.message).font(.subheadline).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("common.undo")) {
                    // Scheitert es, bleibt „Rückgängig“ stehen.
                    if undo.revert(in: context) { self.undo = nil } else { Sicherungsfehler.zeigen() }
                }
                .buttonStyle(InkTextButton())
                .accessibilityIdentifier("treat.undo")
                .padding(.bottom, 6)
            }
            ForEach(treatments) { item in
                TreatmentRow(item: item, now: now) {
                    let change = TreatmentUndo.stop(item, now: now)
                    if context.sichernOderMelden() { undo = change }
                } onDelete: {
                    let change = TreatmentUndo.delete(item, in: context)
                    if context.sichernOderMelden() { undo = change }
                }
            }
            Button { showAddTreatment = true } label: { LinkRow(title: T("treat.add")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("treat.add")
            Hairline()
        }
    }

    // MARK: Einlesen und Mitnehmen

    private var tools: some View {
        VStack(spacing: 0) {
            Button { showImport = true } label: { LinkRow(title: T("import.title")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("import.open")
            if !checks.isEmpty { ReportRow() }
            Hairline()
        }
    }
}

/// Öffnet den Bericht für die Praxis. Im Vergleich und unter „Ich“ gleich.
struct ReportRow: View {
    var value: String?
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @Query(sort: \Treatment.start) private var treatments: [Treatment]
    @State private var report: ReportFile?
    @State private var isMaking = false
    @State private var failed = false

    private struct ReportFile: Identifiable {
        let url: URL
        var id: String { url.path }
    }

    var body: some View {
        Button(action: make) { LinkRow(title: isMaking ? T("report.making") : T("report.share"), value: isMaking ? nil : value) }
            .buttonStyle(.plain)
            .disabled(isMaking || checks.isEmpty)
            .opacity(checks.isEmpty ? 0.5 : 1)
            .accessibilityIdentifier("report.open")
            .sheet(item: $report) { file in
                ShareSheet(items: [file.url]).presentationDetents([.medium, .large])
            }
            .alert(T("report.failed"), isPresented: $failed) {
                Button(T("common.ok"), role: .cancel) {}
            }
    }

    /// PDF erst auf Tipp erzeugen: Mit vielen Fotos dauert das einen Moment.
    private func make() {
        isMaking = true
        Task { @MainActor in
            await Task.yield()
            if let url = HairReport.makePDF(checks: checks, treatments: treatments) {
                report = ReportFile(url: url)
            } else {
                failed = true
            }
            isMaking = false
        }
    }
}

/// Zeile je Check: Datum und kurzes Urteil, dazu der Grund, wenn er nicht mitzählt.
struct CheckRow: View {
    let check: HairCheck
    let story: HairMath.Story?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LinkRow(title: check.date.mediumDay, value: story?.short ?? T("import.row"))
            if let reason = story == nil ? nil : check.trendExclusion ?? check.weakReason {
                Text(reason).font(.subheadline).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 14)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("timeline.open.hint"))
    }
}

/// Was an einer Behandlung zuletzt geändert wurde, damit man es zurücknehmen kann.
enum TreatmentUndo {
    case stopped(Treatment)
    case deleted(name: String, start: Date, end: Date?)

    static func stop(_ item: Treatment, now: Date) -> TreatmentUndo {
        item.end = max(now, item.start)
        return .stopped(item)
    }

    static func delete(_ item: Treatment, in context: ModelContext) -> TreatmentUndo {
        let undo = TreatmentUndo.deleted(name: item.name, start: item.start, end: item.end)
        context.delete(item)
        return undo
    }

    /// `false`, wenn das Sichern gescheitert ist. `write` gibt es nur für Tests.
    @discardableResult
    func revert(in context: ModelContext, write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        switch self {
        case .stopped(let item): item.end = nil
        case .deleted(let name, let start, let end): context.insert(Treatment(name: name, start: start, end: end))
        }
        return context.sichern(write)
    }

    var message: String {
        switch self {
        case .stopped(let item): return T("undo.treat.stopped", item.name)
        case .deleted(let name, _, _): return T("undo.treat.deleted", name)
        }
    }
}

struct TreatmentRow: View {
    let item: Treatment
    let now: Date
    let onStop: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name).font(.body).foregroundStyle(Ink.text)
                    Text(period).font(.subheadline).foregroundStyle(Ink.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Menu {
                    if item.isActive { Button(T("treat.stop"), action: onStop) }
                    Button(T("common.delete"), role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis").foregroundStyle(Ink.text).frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("treat.more", item.name))
            }
            .padding(.vertical, 10)
        }
    }

    private var period: String {
        if let end = item.end { return T("treat.range", item.start.mediumDay, end.mediumDay) }
        return T("treat.since", item.start.mediumDay)
    }
}

/// Neue Behandlung oder Pflege-Änderung festhalten.
struct AddTreatmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// `false`, wenn das Sichern gescheitert ist; dann bleibt das Blatt mit der Eingabe offen.
    let onSave: (String, Date) -> Bool
    @State private var name = ""
    @State private var start = Date.now

    private var cleaned: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        SheetFrame(title: T("treat.add"), button: T("common.save"), disabled: cleaned.isEmpty, onClose: { dismiss() }, onButton: {
            if onSave(String(cleaned.prefix(80)), start) { dismiss() }
        }) {
            InkField(label: T("treat.name"), placeholder: T("treat.name.p"), text: $name)
            DatePicker(T("treat.start"), selection: $start, in: ...Date.now, displayedComponents: .date)
                .font(.body)
                .tint(Ink.text)
            Text(T("treat.sheet.foot")).font(.subheadline).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .interactiveDismissDisabled(!cleaned.isEmpty)
    }
}
