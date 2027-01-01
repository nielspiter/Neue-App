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
    static func months(since first: Date?, now: Date, calendar: Calendar = TextLanguage.calendar) -> [Int] {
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
    /// PDF oder Tabelle ließ sich nicht schreiben (Speicher voll).
    @State private var filesFailed = false
    @State private var isVisible = false
    /// Freier Zeitraum: Vorjahr oder von–bis.
    @State private var custom: ReportBuilder.Period?
    @State private var pickingPeriod = false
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

    private func date(back: Int) -> Date { Self.monthBack(back, from: WegClock.now) }

    /// Gregorianische Monate zurück: Ein islamischer Monat ist kürzer, sonst fiele ein Berichtsmonat doppelt oder gar nicht an.
    static func monthBack(_ back: Int, from now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .month, value: -back, to: now) ?? now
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
        let facts = ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval, checks: store.checks)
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
            .onChange(of: "\(period.title)-\(store.chain.entries.count)-\(vehicle.id)-\(store.dayStamp)") { _, _ in
                if isVisible { prepareFiles() } else { pdfURL = nil; csvURL = nil }
            }
        }
    }

    private func select(_ next: ReportChoice) {
        // Die Dateien erneuert `onChange`. Hier geleert, blieben sie beim zweiten Tipp auf denselben Zeitraum für immer „in Vorbereitung“.
        choice = next
        Haptics.tick()
    }

    private func prepareFiles() {
        let period = self.period
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let facts = ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval, checks: store.checks)
        pdfURL = ReportBuilder.file(ReportBuilder.pdf(store: store, vehicle: vehicle, period: period), name: fileName(period, "pdf"))
        csvURL = ReportBuilder.file(ReportBuilder.csvFile(facts: facts, vehicle: vehicle), name: fileName(period, "csv"))
        filesFailed = pdfURL == nil || csvURL == nil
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
            if check.driftKm == 0 && (!facts.differenceKm.isEmpty || facts.checked > 0) {
                WegRow(T("report.difference"), sub: ReportBuilder.checkedText(facts.checked, facts.checkedKm),
                       value: facts.differenceKm.isEmpty ? "" : ReportBuilder.differenceValue(facts.differenceKm)) {
                    sheet = .differences(period.interval, period.title, vehicleID: store.activeVehicleID)
                }
                    .padding(.bottom, check.isEmpty ? 0 : 14)
            }
            if let text = ReportBuilder.checkedTripsText(facts) {
                WegRow(text) { sheet = .deviations(period.interval, period.title, vehicleID: store.activeVehicleID) }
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
                WegRow(TN("report.needs.gaps", check.gaps), sub: check.allGapsMayBeMeasuring ? T("gap.maybe") : nil, value: T("report.km", check.gapKm.kmShort), mark: .hole) {
                    // Eine einzige Lücke gleich schließen, sonst in „Fahrten“ auswählen.
                    if gaps.count == 1, let gap = gaps.first { sheet = .closing(gap, trips: store.trips, vehicleID: store.activeVehicleID) } else { openTab("trips") }
                }
            }
            if check.conflicts > 0 {
                WegRow(TN("report.needs.conflicts", check.conflicts), sub: T("report.conflicts.sum"), mark: .open) { openTab("trips") }
            }
            if check.overlaps > 0 {
                WegRow(TN("report.needs.overlaps", check.overlaps), mark: .open) { openTab("trips") }
            }
            if check.deviations > 0 {
                WegRow(TN("report.needs.deviations", check.deviations), mark: .open) {
                    sheet = facts.deviations.isEmpty ? .differences(period.interval, period.title, vehicleID: store.activeVehicleID)
                        : .deviations(period.interval, period.title, vehicleID: store.activeVehicleID)
                }
            }
            if check.driftKm != 0 {
                WegRow(T("report.needs.drift"), sub: ReportBuilder.checkedText(facts.checked, facts.checkedKm),
                       value: ReportBuilder.differenceValue([check.driftKm]), mark: .open) {
                    sheet = .differences(period.interval, period.title, vehicleID: store.activeVehicleID)
                }
            }
            if check.plateMissing {
                WegRow(T("report.needs.plate"), mark: .open) { openTab("more") }
            }
        }
    }

    // MARK: Teilen und Siegel

    /// Steht direkt unter der Liste dessen, was fehlt, damit niemand ein lückenhaftes PDF für vollständig hält.
    private var shareButtons: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return VStack(alignment: .leading, spacing: 10) {
            if filesFailed { Text(T("report.failed")).wegNote(W.danger) }
            layout {
                if let pdfURL {
                    ShareLink(item: pdfURL) { Text(T("report.share.pdf")) }
                        .buttonStyle(WegButtonStyle())
                } else if filesFailed {
                    Button(T("report.retry"), action: prepareFiles)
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
            // Nur die Tabelle fehlt: Das PDF bleibt teilbar.
            if filesFailed, pdfURL != nil { WegTextButton(title: T("report.retry"), action: prepareFiles) }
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

/// Unterschiede zum Tacho, Abschnitt für Abschnitt, dieselben wie im PDF. Kleine lassen sich als Messabweichung bestätigen; bei
/// größeren hilft nur, die Fahrt nachzutragen oder den Stand zu berichtigen.
struct DifferencesPage: View {
    /// nil = ganzes Buch.
    let interval: DateInterval?
    let period: String
    let vehicleID: String
    /// Schließt das Blatt und öffnet das nächste.
    let onOpen: (Sheet) -> Void
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var editing: ReadingLine?

    private var spans: [StandSpan] {
        let all: [StandSpan] = interval.map {
            Rules.spans(store.trips, readings: store.readings, vehicleID: vehicleID, in: $0, checks: store.checks)
        } ?? Rules.spans(store.trips, readings: store.readings, vehicleID: vehicleID, checks: store.checks)
        // Neueste oben; was noch offen ist, zuerst.
        return all.filter { (abs($0.difference) >= 0.05) || ($0.isGap && $0.gap.mayBeMeasuring) }.sorted {
            ($0.checkedTime == nil ? 1 : 0, $0.gap.toTime) > ($1.checkedTime == nil ? 1 : 0, $1.gap.toTime)
        }
    }

    var body: some View {
        WegPage(T("report.difference"), note: period.capitalizedFirst, onLeave: { dismiss() }) {
            LazyVStack(alignment: .leading, spacing: 0) {
                Text(T("difference.why")).weg(.body).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
                if let error = store.lastError { Text(error).wegNote(W.danger).padding(.bottom, 10) }
                ForEach(Array(spans.enumerated()), id: \.offset) { _, span in row(span) }
                Text(T("difference.rule")).wegNote().padding(.top, 16)
            }
            .wegMargin()
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .sheet(item: $editing) { line in ReadingForm(line: line) }
    }

    private func row(_ span: StandSpan) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(span.gap.localEnd.dayYear).weg(.body).foregroundStyle(W.fg)
                    Text(ReportBuilder.differenceNote(span)).wegNote()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(ReportBuilder.differenceValue([span.gap.km])).weg(.cellFigure).foregroundStyle(W.fg).fixedSize()
            }
            .accessibilityElement(children: .combine)
            actions(span)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { WegRule() }
    }

    @ViewBuilder
    private func actions(_ span: StandSpan) -> some View {
        if span.checkedTime != nil {
            WegTextButton(title: T("undo.action")) { store.withdrawCheck(span, vehicleID: vehicleID) }
        } else {
            if span.section?.isCheckable ?? false {
                WegTextButton(title: T("difference.check")) {
                    if store.confirmDifference(span, vehicleID: vehicleID) { Haptics.tick() }
                }
            }
            // Zeigt der Tacho weniger als die Fahrten, fehlt keine Fahrt.
            if span.gap.km > 0 {
                if !span.isDoubled, let trip = Rules.nextToComplete(span.gap, trips: store.trips) {
                    WegTextButton(title: T("gap.stands")) { onOpen(trip.isOpen ? .edit(trip) : .complete(trip)) }
                }
                WegTextButton(title: T("difference.fill")) {
                    onOpen(span.gap.tripIDs.isEmpty ? .fillGap(span.gap.fromKm, span.gap.toKm) : .newTrip)
                }
            }
            if !span.isDoubled, let correct = correction(span) { WegTextButton(title: T("difference.correct"), action: correct) }
        }
    }

    /// Der Stand am Ende des Abschnitts: abgelesen eingetragen oder Beginn einer Fahrt.
    private func correction(_ span: StandSpan) -> (() -> Void)? {
        guard let section = span.section else { return nil }
        if let line = store.readingLines.first(where: {
            $0.reading.vehicleID == vehicleID && $0.reading.time == section.toTime && $0.reading.value == section.toKm
        }) {
            return { editing = line }
        }
        guard let trip = store.trips.first(where: {
            !$0.deleted && $0.vehicleID == vehicleID
                && (($0.startTime == section.toTime && $0.odoStart == section.toKm) || ($0.endTime == section.toTime && $0.odoEnd == section.toKm))
        }) ?? store.trips.first(where: { $0.id == (span.gap.beforeTripID ?? span.gap.afterTripID) }) else { return nil }
        return { onOpen(.edit(trip)) }
    }
}

/// „Tacho stimmt, Messung war ungenau“ zu einer Fahrt, oder diese Angabe zurücknehmen.
struct MeasureCheckButton: View {
    @Environment(LogbookStore.self) private var store
    let trip: Trip

    var body: some View {
        if let found = Rules.kmDeviation(trip, trips: store.trips, readings: store.readings), !trip.isOpen {
            if Rules.measureCheckTime(trip, measured: found.measured) != nil {
                WegTextButton(title: T("undo.action")) { store.withdrawMeasure(trip.id) }
            } else {
                WegTextButton(title: T("trip.check")) {
                    if store.confirmMeasure(trip.id) { Haptics.tick() }
                }
            }
        }
    }
}

/// Fahrten, deren Tacho deutlich von der Messung abweicht: berichtigen, oder angeben, dass der Tacho stimmt. Offene zuerst.
struct DeviationsPage: View {
    /// nil = ganzes Buch.
    let interval: DateInterval?
    let period: String
    let vehicleID: String
    /// Schließt das Blatt und öffnet das nächste.
    let onOpen: (Sheet) -> Void
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private var doubts: [TripDoubt] {
        let all: [TripDoubt] = Rules.kmDoubts(store.trips, readings: store.readings, vehicleID: vehicleID).filter { doubt in
            doubt.isPoint && (interval?.holds(doubt.trip.localStart) ?? true)
        }
        return all.reversed().filter(\.isOpen) + all.reversed().filter { !$0.isOpen }
    }

    var body: some View {
        WegPage(T("inbox.deviating"), note: period.capitalizedFirst, onLeave: { dismiss() }) {
            LazyVStack(alignment: .leading, spacing: 0) {
                if let error = store.lastError { Text(error).wegNote(W.danger).padding(.bottom, 10) }
                ForEach(doubts, id: \.trip.id) { doubt in row(doubt) }
                Text(T("trip.check.rule")).wegNote().padding(.top, 16)
            }
            .wegMargin()
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    private func row(_ doubt: TripDoubt) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            VStack(alignment: .leading, spacing: 2) {
                Text(doubt.trip.localStart.dayYear + ", " + TripText.route(doubt.trip)).weg(.body).foregroundStyle(W.fg)
                Text(T("trip.deviation.detail", doubt.odo.kmShort, doubt.measured.kmShort)).wegNote()
                if let time = doubt.checkedTime { Text(T("trip.checked", Date(timeIntervalSince1970: time).dayYear)).wegNote() }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            WegTextButton(title: T("trip.check.fix")) { onOpen(.edit(doubt.trip)) }
            MeasureCheckButton(trip: doubt.trip)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { WegRule() }
    }
}

/// Freier Berichtszeitraum: Vorjahr mit einem Tipp oder „von – bis“ (z. B. abweichendes Wirtschaftsjahr).
struct PeriodPicker: View {
    let onPick: (ReportBuilder.Period) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var from: Date = TextLanguage.calendar.date(byAdding: .month, value: -3, to: WegClock.now) ?? WegClock.now
    @State private var to = WegClock.now

    var body: some View {
        let cal = TextLanguage.calendar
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
