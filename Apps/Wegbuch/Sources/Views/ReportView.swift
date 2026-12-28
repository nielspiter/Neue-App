import SwiftUI
import PhotoCore

/// Welcher Zeitraum im Bericht gezeigt wird.
enum ReportChoice: Hashable, Sendable {
    /// So viele Monate zurück (0 = laufender Monat).
    case month(Int)
    case year
    /// Selbst gewählter Zeitraum.
    case custom

    /// Monate zur Auswahl: der laufende und höchstens zwei davor, aber keiner vor dem ersten Eintrag im Buch.
    static func months(since first: Date?, now: Date, calendar: Calendar = .current) -> [Int] {
        guard let first, let from = calendar.dateInterval(of: .month, for: first)?.start,
              let current = calendar.dateInterval(of: .month, for: now)?.start else { return [0] }
        let back: Int = calendar.dateComponents([.month], from: from, to: current).month ?? 0
        return Array((0...min(max(back, 0), 2)).reversed())
    }
}

/// „Bericht“: was im Buch steht, wie viel gefahren wurde und wo noch etwas fehlt, Woche für Woche als Band. Darunter, was
/// fürs Finanzamt zu tun ist (jede Zeile führt zur Stelle), dann „PDF teilen“ und die Versiegelung. Alles rollt.
/// Lesen und Exportieren gespeicherter Fahrten geht immer, auch ohne Abo.
struct ReportView: View {
    @Environment(LogbookStore.self) private var store
    /// nil = laufender Monat.
    @Binding var choice: ReportChoice?
    @Binding var sheet: Sheet?
    /// Wechselt den Reiter („inbox“, „trips“).
    var openTab: (String) -> Void = { _ in }
    @State private var pdfURL: URL?
    @State private var csvURL: URL?
    @State private var isVisible = false
    /// Freier Zeitraum: Vorjahr oder von–bis.
    @State private var custom: ReportBuilder.Period?
    @State private var pickingPeriod = false
    /// Blatt mit allen Abschnitten, in denen Tacho und Fahrten auseinanderliegen.
    @State private var showingDifferences = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Erster Eintrag des gezeigten Fahrzeugs (Fahrt oder abgelesener Stand).
    private var firstEntry: Date? {
        let id = store.activeVehicleID
        let times: [Double] = store.trips.filter { $0.vehicleID == id }.map(\.startTime)
            + store.readings.filter { $0.vehicleID == id }.map(\.time)
        return times.min().map { Date(timeIntervalSince1970: $0) }
    }

    private var months: [Int] { ReportChoice.months(since: firstEntry, now: WegClock.now) }

    /// Die Wahl, soweit es sie gerade gibt.
    private var current: ReportChoice {
        switch choice {
        case .month(let back): return months.contains(back) ? .month(back) : .month(0)
        case .year: return .year
        case .custom: return custom == nil ? .month(0) : .custom
        case .none: return .month(0)
        }
    }

    private func date(back: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: -back, to: WegClock.now) ?? WegClock.now
    }

    private var period: ReportBuilder.Period {
        switch current {
        case .month(let back): return ReportBuilder.month(containing: date(back: back))
        case .year: return ReportBuilder.year(containing: WegClock.now)
        case .custom: return custom ?? ReportBuilder.month(containing: WegClock.now)
        }
    }

    var body: some View {
        // Tageswechsel: Monate und Fristen neu.
        let _ = store.dayStamp
        let period = self.period
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let facts = ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval)
        let gaps = facts.gaps
        let readingDone = store.readings.contains { $0.vehicleID == vehicle.id && period.interval.holds(Date(timeIntervalSince1970: $0.time)) }
        NavigationStack {
            VStack(spacing: 0) {
                Text(T("tab.report")).wegTitle()
                    .wegMargin()
                    .frame(minHeight: 44)
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        periodPills
                        summary(period: period, facts: facts).padding(.top, 8)
                        checkList(facts, gaps: gaps).padding(.top, 18)
                        shareButtons.padding(.top, 14)
                        // Größte Schrift: Summe, was fehlt und „PDF teilen“ zuerst, das Bild danach.
                        if typeSize.isAccessibilitySize {
                            band(period: period, facts: facts).padding(.top, 14)
                        }
                        if !readingDone {
                            // Guter Rat, keine fehlende Pflichtangabe: deshalb nicht in der Liste.
                            WegRow(T("report.needs.reading")) { sheet = .odometer }.padding(.top, 6)
                        }
                        seal.padding(.top, 28)
                        Text(T("report.pdf.detail", vehicle.name)).wegNote().padding(.top, 20)
                        Text(T("rules.report", RuleSource.checked)).wegNote().padding(.top, 12)
                        Text(T("report.disclaimer")).wegNote().padding(.top, 12)
                    }
                    .wegMargin()
                    .padding(.bottom, 24)
                }
                .defaultScrollAnchor(WegShot.showsEnd ? .bottom : nil)
            }
            .wegScreen()
            .wegStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.report"))
            // PDF und Tabelle vorbereiten, damit „Teilen“ sofort geht.
            .onAppear {
                isVisible = true
                prepareFiles()
            }
            .onDisappear { isVisible = false }
            .sheet(isPresented: $pickingPeriod) {
                PeriodPicker { period in
                    custom = period
                    select(.custom)
                }
            }
            .sheet(isPresented: $showingDifferences) { DifferencesPage(spans: facts.differences, period: period.title) }
            .task { await openForShot() }
            .onChange(of: "\(period.title)-\(store.chain.entries.count)-\(vehicle.id)-\(store.dayStamp)") { _, _ in
                if isVisible { prepareFiles() } else { pdfURL = nil; csvURL = nil }
            }
        }
    }

    private func select(_ next: ReportChoice) {
        choice = next
        pdfURL = nil
        csvURL = nil
        Haptics.tick()
    }

    private func prepareFiles() {
        let period = self.period
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let facts = ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval)
        pdfURL = ReportBuilder.file(ReportBuilder.pdf(store: store, vehicle: vehicle, period: period), name: fileName(period, "pdf"))
        csvURL = ReportBuilder.file(ReportBuilder.csvFile(facts: facts, vehicle: vehicle), name: fileName(period, "csv"))
    }

    // MARK: Zeitraum

    private var periodPills: some View {
        FlowLayout(spacing: 4) {
            ForEach(months, id: \.self) { back in
                pill(date(back: back).monthShort, on: current == .month(back)) { select(.month(back)) }
            }
            pill(T("report.year"), on: current == .year) { select(.year) }
            pill(T("report.period"), on: current == .custom) { pickingPeriod = true }
        }
        .padding(.top, 4)
    }

    private func pill(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).weg(.note)
                .foregroundStyle(on ? W.bg : W.fg)
                .lineLimit(1)
                .padding(.horizontal, 15)
                .frame(minHeight: 44)
                .background(on ? W.fg : W.soft, in: Capsule(style: .continuous))
                .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? [.isSelected] : [])
    }

    // MARK: Kilometer

    private func summary(period: ReportBuilder.Period, facts: ReportFacts) -> some View {
        let sum: RoadSum = facts.sum
        let active = facts.trips.filter { !$0.deleted }
        return VStack(alignment: .leading, spacing: 0) {
            if current == .custom { Text(period.title.capitalizedFirst).wegSection() }
            Text(T("report.km", sum.inBook.kmShort)).weg(.display).foregroundStyle(W.fg)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(sumLine(sum, active: active)).wegNote()
            if !typeSize.isAccessibilitySize { band(period: period, facts: facts) }
        }
    }

    /// Woche für Woche als Band und die Kilometer je Fahrtart.
    private func band(period: ReportBuilder.Period, facts: ReportFacts) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            RoadRows(rows: Rules.roadRows(facts.trips.filter { !$0.deleted }, gaps: facts.gaps, in: period.interval))
                .padding(.top, 12)
                .padding(.bottom, 12)
            figures(facts.sum)
        }
    }

    /// „im Buch, von 215 km gefahren“; ist alles im Buch, die Zahl der Fahrten. Was fehlt, steht in der Liste darunter.
    private func sumLine(_ sum: RoadSum, active: [Trip]) -> String {
        let rest: String = sum.driven > sum.inBook ? T("report.driven", sum.driven.kmShort) : TN("report.sorted", active.count)
        return T("report.inBook") + ", " + rest
    }

    /// Kilometer je Fahrtart nebeneinander (eng genug für „Domicile-travail“, sonst rutscht „PDF teilen“ unter die Leiste); wo die Wörter nicht passen, untereinander.
    private func figures(_ sum: RoadSum) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Purpose.allCases) { purpose in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("report.km", sum.booked[purpose, default: 0].kmShort)).weg(.figure).foregroundStyle(W.fg)
                        HStack(spacing: 5) {
                            RoadMark(kind: .booked(purpose), width: 10)
                            Text(T(purpose.titleKey)).weg(.note).foregroundStyle(W.fg)
                        }
                    }
                    .fixedSize()
                    .accessibilityElement(children: .combine)
                    if purpose != Purpose.allCases.last { Spacer(minLength: 8) }
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Purpose.allCases) { purpose in
                    HStack(spacing: 10) {
                        RoadMark(kind: .booked(purpose))
                        Text(T(purpose.titleKey)).weg(.body)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(T("report.km", sum.booked[purpose, default: 0].kmShort)).weg(.cellFigure).fixedSize()
                    }
                    .foregroundStyle(W.fg)
                    .padding(.vertical, 8)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: Was noch fehlt

    /// Was zu tun ist, als Aufforderung. Gelb = Angabe fehlt, leer mit Rand = Kilometer fehlen. Tippen führt dorthin.
    private func checkList(_ facts: ReportFacts, gaps: [OdometerGap]) -> some View {
        let check: TaxCheck = facts.check
        return VStack(alignment: .leading, spacing: 0) {
            // Keine Aufgabe, nur eine Auskunft: deshalb ohne Zeichen und über der Überschrift. Ist die Summe ein Prüfpunkt, steht sie dort.
            if !facts.differenceKm.isEmpty && check.driftKm == 0 {
                WegRow(T("report.difference"), value: ReportBuilder.differenceValue(facts.differenceKm)) { showingDifferences = true }
                    .padding(.bottom, check.isEmpty ? 0 : 14)
            }
            if facts.isComplete {
                Text(T("report.needs.none")).wegSection()
            } else if !check.isEmpty {
                Text(T("report.needs")).wegSection()
            }
            if check.unsorted > 0 {
                WegRow(TN("report.needs.open", check.unsorted), value: T("report.km", check.unsortedKm.kmShort), mark: .open) { openTab("inbox") }
            }
            if check.incomplete > 0 {
                WegRow(TN("report.needs.incomplete", check.incomplete), value: T("report.km", check.incompleteKm.kmShort), mark: .open) {
                    openTab("inbox")
                }
            }
            if check.gaps > 0 {
                WegRow(TN("report.needs.gaps", check.gaps), value: T("report.km", check.gapKm.kmShort), mark: .hole) {
                    // Eine einzige Lücke gleich schließen, sonst in „Fahrten“ auswählen.
                    if gaps.count == 1, let gap = gaps.first { sheet = .closing(gap, trips: store.trips) } else { openTab("trips") }
                }
            }
            if check.conflicts > 0 {
                WegRow(TN("report.needs.conflicts", check.conflicts), sub: T("report.conflicts.sum"), mark: .open) { openTab("trips") }
            }
            if check.overlaps > 0 {
                WegRow(TN("report.needs.overlaps", check.overlaps), mark: .open) { openTab("trips") }
            }
            if check.deviations > 0 {
                WegRow(TN("report.needs.deviations", check.deviations), mark: .open) { openTab("trips") }
            }
            if check.driftKm != 0 {
                WegRow(T("report.needs.drift"), value: ReportBuilder.differenceValue([check.driftKm]), mark: .open) {
                    showingDifferences = true
                }
            }
            if check.plateMissing {
                WegRow(T("report.needs.plate"), mark: .open) { openTab("more") }
            }
        }
    }

    /// Nur für Bildschirmfotos (`-shotOpen differences`).
    private func openForShot() async {
        #if DEBUG
        guard UserDefaults.standard.string(forKey: "shotOpen") == "differences" else { return }
        try? await Task.sleep(nanoseconds: 600_000_000)
        showingDifferences = true
        #endif
    }

    // MARK: Teilen und Siegel

    /// Steht direkt unter der Liste dessen, was fehlt, damit niemand ein lückenhaftes PDF für vollständig hält.
    private var shareButtons: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            if let pdfURL {
                ShareLink(item: pdfURL) { Text(T("report.share.pdf")) }
                    .buttonStyle(WegButtonStyle())
            } else {
                Button(T("report.preparing")) {}
                    .buttonStyle(WegButtonStyle())
                    .disabled(true)
            }
            if let csvURL {
                ShareLink(item: csvURL) { Text(T("report.share.csv")) }
                    .buttonStyle(WegButtonStyle(kind: .soft))
                    .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 126)
            }
        }
    }

    /// Versiegelung: So viele Einträge, keiner nachträglich verändert, dazu die Prüfsumme zum Vergleichen mit dem PDF.
    private var seal: some View {
        let entries = store.chain.entries
        let changes = entries.filter { $0.corrects != nil && ($0.reason ?? "") != T("reason.classified") }.count + store.restoredCount
        let hash = String(store.headHash.prefix(8)).uppercased()
        let grouped = hash.count == 8 ? "\(hash.prefix(4)) \(hash.suffix(4))" : hash
        let intact: Bool = store.chainProblem == nil
        let ink: Color = intact ? W.acText : W.danger
        let lines: String = T("report.seal.hash", grouped.keptTogether) + ", " + TN("report.seal.changes", changes)
        return VStack(alignment: .leading, spacing: 4) {
            Text(intact ? TN("report.seal.ok", entries.count) : T("error.chain")).weg(.section).foregroundStyle(ink)
            if intact {
                Text(lines).weg(.note).foregroundStyle(W.fg)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 2)
        .padding(.leading, 20)
        // Durchgehender Balken, solange nichts verändert wurde; gleiches Zeichen wie bei den Änderungen einer Fahrt.
        .overlay(alignment: .leading) { Capsule().fill(intact ? W.ac : W.danger).frame(width: 6).accessibilityHidden(true) }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func fileName(_ period: ReportBuilder.Period, _ ext: String) -> String {
        let safe = period.title.replacingOccurrences(of: " ", with: "-").replacingOccurrences(of: "/", with: "-")
        return "\(T("report.file"))-\(safe).\(ext)"
    }
}

/// Unterschiede zum Tacho, Abschnitt für Abschnitt, dieselben wie im PDF.
private struct DifferencesPage: View {
    let spans: [StandSpan]
    let period: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        WegPage(T("report.difference"), note: period.capitalizedFirst, onLeave: { dismiss() }) {
            LazyVStack(alignment: .leading, spacing: 0) {
                Text(T("difference.why")).weg(.body).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
                ForEach(Array(spans.filter { abs($0.difference) >= 0.05 }.enumerated()), id: \.offset) { _, span in
                    row(span)
                }
            }
            .wegMargin()
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    private func row(_ span: StandSpan) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(span.gap.localEnd.dayYear).weg(.body).foregroundStyle(W.fg)
                Text(ReportBuilder.differenceText(span)).wegNote()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(ReportBuilder.differenceValue([span.difference])).weg(.cellFigure).foregroundStyle(W.fg).fixedSize()
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { WegRule() }
        .accessibilityElement(children: .combine)
    }
}

/// Freier Berichtszeitraum: Vorjahr mit einem Tipp oder „von – bis“ (z. B. abweichendes Wirtschaftsjahr).
struct PeriodPicker: View {
    let onPick: (ReportBuilder.Period) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var from: Date = Calendar.current.date(byAdding: .month, value: -3, to: WegClock.now) ?? WegClock.now
    @State private var to = WegClock.now

    var body: some View {
        let cal = Calendar.current
        let lastYear = cal.date(byAdding: .year, value: -1, to: WegClock.now) ?? WegClock.now
        WegPage(T("report.custom.title"), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                picker(T("report.custom.from"), $from)
                picker(T("report.custom.to"), $to)
                WegRow(T("report.custom.lastYear", String(cal.component(.year, from: lastYear)))) {
                    pick(ReportBuilder.year(containing: lastYear))
                }
            }
            .wegMargin()
            .padding(.top, 12)
        } foot: {
            Button(T("report.custom.apply")) { pick(ReportBuilder.custom(from: from, to: to)) }
                .buttonStyle(WegButtonStyle())
        }
        .presentationDetents([.medium, .large])
    }

    private func picker(_ title: String, _ date: Binding<Date>) -> some View {
        DatePicker(selection: date, in: ...WegClock.now, displayedComponents: .date) {
            Text(title).weg(.body).foregroundStyle(W.fg)
        }
        .tint(W.ac)
        .environment(\.locale, WegLanguage.locale)
        .frame(minHeight: 62)
        .overlay(alignment: .bottom) { WegRule() }
    }

    private func pick(_ period: ReportBuilder.Period) {
        onPick(period)
        dismiss()
    }
}
