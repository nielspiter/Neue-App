import SwiftUI
import SwiftData
import PhotoCore

/// Vergleich: zwei Fotos derselben Zone überblenden oder nebeneinander, darunter alle Checks als Haarfelder,
/// die Termine und was sich in der Zeit geändert hat.
struct TimelineScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @Query(sort: \Treatment.start, order: .reverse) private var treatments: [Treatment]

    let now: Date
    let onCheck: () -> Void

    enum Mode: String, CaseIterable, Identifiable {
        case blend, side
        var id: String { rawValue }
        var title: String { T("timeline.mode.\(rawValue)") }
    }

    @State private var zone: HairZone = .hairline
    @State private var beforeID: UUID?
    @State private var afterID: UUID?
    @State private var blend: Double = 1
    @State private var mode: Mode = .blend
    @State private var showImport = false
    @State private var showAddTreatment = false
    @State private var report: ReportFile?
    @State private var makingReport = false
    @State private var reportFailed = false

    private struct ReportFile: Identifiable {
        let url: URL
        var id: String { url.path }
    }

    /// Checks mit Foto dieser Zone; nur daraus lässt sich wählen.
    private var choices: [HairCheck] { checks.filter { $0.zonePhoto(zone) != nil } }

    /// Gewähltes Paar, immer in zeitlicher Folge; ohne Auswahl der Vorschlag aus `HairMath`.
    private var pair: (before: HairCheck, after: HairCheck)? {
        guard let standard = HairMath.comparePair(checks, zone: zone) else { return nil }
        let list = choices
        let first = list.first { $0.id == beforeID } ?? standard.before
        let second = list.first { $0.id == afterID } ?? standard.after
        guard first !== second else { return standard }
        return first.date <= second.date ? (first, second) : (second, first)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if checks.isEmpty {
                        empty
                    } else {
                        controls
                        comparison
                        history.padding(.top, 40)
                    }
                    schedule.padding(.top, 40)
                    changes.padding(.top, 40)
                    tools.padding(.top, 32)
                    Text(T("timeline.private")).font(.footnote).foregroundStyle(Ink.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 20)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .inkPage()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $report) { file in
                ShareSheet(items: [file.url]).presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showImport) { ImportPhotosSheet().presentationBackground(Ink.page) }
            .sheet(isPresented: $showAddTreatment) {
                AddTreatmentSheet { name, start in
                    context.insert(Treatment(name: name, start: start))
                    try? context.save()
                }
                .presentationBackground(Ink.page)
            }
            .alert(T("report.failed"), isPresented: $reportFailed) {
                Button(T("common.ok"), role: .cancel) {}
            }
        }
    }

    // MARK: Oben

    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("timeline.empty.title")).headline()
            Haarfeld(levels: [:]).padding(.top, 26)
            Text(T("timeline.empty.none")).font(.body).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 20)
            Button(T("today.first.cta"), action: onCheck).buttonStyle(InkButton(signal: true))
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: 20) {
                ForEach(HairZone.allCases) { item in
                    Button { zone = item } label: {
                        Text(item.title)
                            .font(.body.weight(zone == item ? .semibold : .regular))
                            .foregroundStyle(zone == item ? Ink.text : Ink.muted)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(zone == item ? .isSelected : [])
                    .accessibilityIdentifier("zone.\(item.rawValue)")
                }
            }
            Picker(T("timeline.mode"), selection: $mode) {
                ForEach(Mode.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .frame(minHeight: 36)
            .padding(.bottom, 16)
        }
    }

    @ViewBuilder private var comparison: some View {
        if let pair {
            photos(pair.before, pair.after)
                .padding(.horizontal, -24)
            if mode == .blend {
                Slider(value: $blend, in: 0...1)
                    .tint(Ink.text)
                    .frame(minHeight: 44)
                    .padding(.top, 8)
                    .accessibilityLabel(T("timeline.blend.a11y"))
                    .accessibilityIdentifier("timeline.blend")
            }
            dates(pair.before, pair.after).padding(.top, mode == .blend ? 0 : 12)
            Text(sentence(pair.before, pair.after)).font(.body).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        } else {
            VStack(alignment: .leading, spacing: 14) {
                if let only = choices.first {
                    photo(only).padding(.horizontal, -24)
                    Text(T("timeline.empty.one")).font(.body).foregroundStyle(Ink.text)
                } else {
                    photo(nil).padding(.horizontal, -24)
                    Text(T("timeline.noZone.body", zone.title)).font(.body).foregroundStyle(Ink.text)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func photo(_ check: HairCheck?) -> some View {
        ZonePhoto(data: check?.zonePhoto(zone), cornerRadius: 0)
            .aspectRatio(4.0 / 5.0, contentMode: .fit)
    }

    @ViewBuilder private func photos(_ before: HairCheck, _ after: HairCheck) -> some View {
        switch mode {
        case .blend:
            photo(before).overlay { photo(after).opacity(blend) }
        case .side:
            HStack(spacing: 2) {
                photo(before)
                photo(after)
            }
        }
    }

    private func dates(_ before: HairCheck, _ after: HairCheck) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            dateMenu(T("timeline.before"), selected: before) { choose(before: $0.id, after: after.id) }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            dateMenu(T("timeline.after"), selected: after) { choose(before: before.id, after: $0.id) }
        }
    }

    private func choose(before: UUID, after: UUID) {
        beforeID = before
        afterID = after
    }

    private func dateMenu(_ title: String, selected: HairCheck, choose: @escaping (HairCheck) -> Void) -> some View {
        Menu {
            ForEach(choices) { check in
                Button(check.date.mediumDay) { choose(check) }
            }
        } label: {
            HStack(spacing: 6) {
                Text(selected.date.shortDay).font(.body.weight(.medium))
                Image(systemName: "chevron.down").font(.caption.weight(.semibold))
            }
            .foregroundStyle(Ink.text)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("\(title): \(selected.date.fullDay)")
    }

    /// Ein Satz unter dem Bild: Sind die Fotos vergleichbar, und was hat sich in dieser Zone getan?
    private func sentence(_ before: HairCheck, _ after: HairCheck) -> String {
        let weeks = T("timeline.weeks", HairMath.weeksBetween(before.date, after.date))
        if before.isImported || after.isImported { return T("timeline.imported") + " " + weeks }
        guard before.countsForTrend, after.countsForTrend else { return T("timeline.notComparable") + " " + weeks }
        guard let old = HairMath.heldLevels(of: before, in: checks)[zone],
              let new = HairMath.heldLevels(of: after, in: checks)[zone] else { return weeks }
        let change = new == old ? T("timeline.same") : new > old ? T("timeline.denser") : T("timeline.thinner")
        return change + " " + weeks
    }

    // MARK: Alle Checks

    private var history: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("timeline.all")).sectionTitle().padding(.bottom, 14)
            ForEach(Array(checks.reversed())) { check in
                NavigationLink {
                    CheckDetailView(check: check)
                } label: {
                    CheckRow(check: check, story: HairMath.story(of: check, in: checks))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Termine

    @ViewBuilder private var schedule: some View {
        if let plan = planStore.plan {
            let dates = plan.currentDates(now: now)
            let real = checks.filter { !$0.isImported }.map(\.date)
            let done = HairPlan.doneDates(dates, checks: real)
            let next = plan.nextCheck(after: HairMath.lastCheck(checks)?.date)
            VStack(alignment: .leading, spacing: 18) {
                Text(T("plan.road")).sectionTitle()
                PlanDots(dates: dates, done: done, current: dates.indices.first { !done.contains($0) && dates[$0] >= now.addingTimeInterval(-7 * 86_400) })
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
            ForEach(treatments) { item in
                TreatmentRow(item: item, now: now) {
                    item.end = max(now, item.start)
                    try? context.save()
                } onDelete: {
                    context.delete(item)
                    try? context.save()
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
            if !checks.isEmpty {
                Button(action: makeReport) { LinkRow(title: makingReport ? T("report.making") : T("report.share")) }
                    .buttonStyle(.plain)
                    .disabled(makingReport)
                    .accessibilityIdentifier("report.open")
            }
            Hairline()
        }
    }

    /// PDF erst auf Tipp erzeugen: Mit vielen Fotos dauert das einen Moment.
    private func makeReport() {
        makingReport = true
        Task { @MainActor in
            await Task.yield()
            if let url = HairReport.makePDF(checks: checks, treatments: treatments.reversed()) {
                report = ReportFile(url: url)
            } else {
                reportFailed = true
            }
            makingReport = false
        }
    }
}

/// Zeile je Check: Datum, kurzes Urteil und das kleine Haarfeld. So ist der Verlauf auf einen Blick zu sehen.
struct CheckRow: View {
    let check: HairCheck
    let story: HairMath.Story?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PairRow(title: check.date.mediumDay, value: story?.verdict.short ?? T("import.row"))
            if let story {
                Haarfeld(levels: story.levels, previous: story.previous, height: 66)
                    .padding(.bottom, 14)
                if let reason = check.trendExclusion {
                    Text(reason).font(.subheadline).foregroundStyle(Ink.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 14)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("timeline.open.hint"))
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
    let onSave: (String, Date) -> Void
    @State private var name = ""
    @State private var start = Date.now

    private var cleaned: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        SheetFrame(title: T("treat.add"), button: T("common.save"), disabled: cleaned.isEmpty, onClose: { dismiss() }, onButton: {
            onSave(String(cleaned.prefix(80)), start)
            dismiss()
        }) {
            InkField(label: T("treat.name"), placeholder: T("treat.name.p"), text: $name)
            DatePicker(T("treat.start"), selection: $start, in: ...Date.now, displayedComponents: .date)
                .font(.body)
                .tint(Ink.text)
            Text(T("treat.sheet.foot")).font(.subheadline).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
