import SwiftUI
import PhotoCore

/// „Bericht“: die Kilometer des Zeitraums groß, ihre Aufteilung als Band, darunter die Liste dessen, was fürs Finanzamt noch
/// fehlt (jede Zeile führt zur Stelle), dann „PDF teilen“ und die Versiegelung des Buchs.
/// Lesen und Exportieren gespeicherter Fahrten geht immer, auch ohne Abo.
struct ReportView: View {
    @Environment(LogbookStore.self) private var store
    /// Index in `periods` (0–2 Vormonate, 3 laufender Monat, 4 Jahr, 5 frei); nil = laufender Monat.
    @Binding var choice: Int?
    @Binding var sheet: Sheet?
    /// Wechselt den Reiter („inbox“, „trips“).
    var openTab: (String) -> Void = { _ in }
    /// Vormonat in `periods` (für die Berichts-Erinnerung am Monatsanfang).
    static let previousMonthIndex = 2
    @State private var pdfURL: URL?
    @State private var csvURL: URL?
    @State private var isVisible = false
    /// Freier Zeitraum („Zeitraum wählen“ in der Leiste): Vorjahr oder von–bis.
    @State private var custom: ReportBuilder.Period?
    @State private var pickingPeriod = false

    /// Drei Vormonate, laufender Monat, Jahr.
    private var periods: [(label: String, period: ReportBuilder.Period)] {
        let now = Date()
        let cal = Calendar.current
        var result: [(String, ReportBuilder.Period)] = []
        for back in stride(from: 3, through: 0, by: -1) {
            let date = cal.date(byAdding: .month, value: -back, to: now) ?? now
            result.append((date.monthShort, ReportBuilder.month(containing: date)))
        }
        result.append((T("report.year"), ReportBuilder.year(containing: now)))
        if let custom { result.append((T("report.custom.short"), custom)) }
        return result.map { (label: $0.0, period: $0.1) }
    }

    var body: some View {
        // Tageswechsel: Monate und Fristen neu.
        let _ = store.dayStamp
        let all = periods
        let index = min(choice ?? 3, all.count - 1)
        let period = all[index].period
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let list = ReportBuilder.trips(store.trips, vehicleID: vehicle.id, period: period)
        let gaps = ReportBuilder.gaps(store.trips, vehicleID: vehicle.id, period: period)
        let totals = Rules.totals(list, in: period.interval)
        let check = TaxCheck(list, gaps: gaps)
        let readingDone = store.readings.contains { $0.vehicleID == vehicle.id && period.interval.holds(Date(timeIntervalSince1970: $0.time)) }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PeriodTabs(labels: all.map { $0.label }, selected: index, fromEnd: true,
                               extra: (title: T("report.custom.title"), action: { pickingPeriod = true })) { i in
                        choice = i
                        pdfURL = nil
                        csvURL = nil
                    }
                    summary(period: period, list: list, gaps: gaps, totals: totals)
                        .padding(.top, 10)
                    checkList(check, readingDone: readingDone, period: period)
                        .padding(.top, 28)
                    shareButtons(vehicle: vehicle)
                        .padding(.top, 24)
                    seal
                        .padding(.top, 32)
                    Text(T("report.disclaimer")).weg(.note).foregroundStyle(W.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 20)
                }
                .wegMargin()
                .padding(.top, 8)
                .padding(.bottom, 48)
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
                    choice = 5
                    pdfURL = nil
                    csvURL = nil
                }
            }
            .onChange(of: "\(index)-\(store.chain.entries.count)-\(vehicle.id)-\(custom?.title ?? "")-\(store.dayStamp)") { _, _ in
                if isVisible { prepareFiles() } else { pdfURL = nil; csvURL = nil }
            }
        }
    }

    private func prepareFiles() {
        let all = periods
        let period = all[min(choice ?? 3, all.count - 1)].period
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let list = ReportBuilder.trips(store.trips, vehicleID: vehicle.id, period: period)
        pdfURL = ReportBuilder.file(ReportBuilder.pdf(store: store, vehicle: vehicle, period: period), name: fileName(period, "pdf"))
        csvURL = ReportBuilder.file(ReportBuilder.csvFile(trips: list), name: fileName(period, "csv"))
    }

    // MARK: Kilometer

    private func summary(period: ReportBuilder.Period, list: [Trip], gaps: [OdometerGap], totals: [Purpose: Double]) -> some View {
        let sum: Double = totals.values.reduce(0, +)
        let active = list.filter { !$0.deleted }
        let sorted: Int = active.filter { $0.purpose != nil }.count
        let number = Text(sum.kmShort).font(W.font(.display)).foregroundColor(W.fg)
        let unit = Text(verbatim: "\u{00A0}" + T("unit.km")).font(W.font(.section)).foregroundColor(W.fg)
        return VStack(alignment: .leading, spacing: 0) {
            Text(period.title.capitalizedFirst).weg(.section).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            (number + unit)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(sortedLine(sorted, of: active.count)).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            KilometerBand(parts: byPurpose(totals, active: active, gaps: gaps))
                .padding(.top, 14)
                .padding(.bottom, 4)
            ForEach([Purpose.business, .commute, .privat]) { purpose in
                purposeRow(purpose, km: totals[purpose, default: 0], sum: sum)
            }
        }
    }

    private func sortedLine(_ sorted: Int, of count: Int) -> String {
        sorted == count ? TN("report.sorted", sorted) : T("report.sortedOf", sorted, count)
    }

    /// Band nach Zweck zusammengefasst; was noch offen ist oder fehlt, bleibt gelb bzw. leer am Ende sichtbar.
    private func byPurpose(_ totals: [Purpose: Double], active: [Trip], gaps: [OdometerGap]) -> [BandPart] {
        var parts: [BandPart] = []
        for purpose in [Purpose.business, .commute, .privat] {
            let km: Double = totals[purpose, default: 0]
            if km > 0 { parts.append(.trip(km: km, purpose: purpose)) }
        }
        let open: Double = active.filter(\.isOpen).reduce(0) { $0 + $1.distance }
        if open > 0 { parts.append(.trip(km: open, purpose: nil)) }
        let driven: Double = parts.reduce(0) { $0 + $1.km }
        let missing: Double = gaps.reduce(0) { $0 + $1.km }
        if missing > 0 && driven > 0 { parts.append(.gap(km: min(missing, driven * 2 / 3))) }
        return parts
    }

    private func purposeRow(_ purpose: Purpose, km: Double, sum: Double) -> some View {
        let share: Double = sum > 0 ? km / sum : 0
        let percent: String = share.formatted(.percent.precision(.fractionLength(0)).locale(WegLanguage.locale))
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Rectangle().fill(purpose.fill).frame(width: 12, height: 12)
                .accessibilityHidden(true)
            Text(T(purpose.titleKey)).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(T("report.km", km.kmShort)).weg(.cellFigure).foregroundStyle(W.fg)
                .fixedSize()
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { WegRule() }
        .accessibilityElement(children: .combine)
        .accessibilityValue(percent)
    }

    // MARK: Was noch fehlt

    private func checkList(_ check: TaxCheck, readingDone: Bool, period: ReportBuilder.Period) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(check.isEmpty ? T("report.needs.none") : T("report.needs")).weg(.section).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
            if check.unsorted > 0 {
                needRow(TN("report.needs.open", check.unsorted)) { openTab("inbox") }
            }
            if check.incomplete > 0 {
                needRow(TN("report.needs.incomplete", check.incomplete)) { openTab("inbox") }
            }
            if check.gaps > 0 {
                needRow(TN("report.needs.gaps", check.gaps)) { openTab("trips") }
            }
            if !readingDone {
                needRow(T("report.needs.reading"), urgent: false) { sheet = .odometer }
            }
        }
    }

    /// Gelbes Quadrat = fehlt; ohne = guter Rat. Tippen führt dorthin, wo es sich erledigen lässt.
    private func needRow(_ text: String, urgent: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Rectangle().fill(urgent ? W.ac2 : Color.clear)
                    .overlay(Rectangle().strokeBorder(urgent ? Color.clear : W.stroke, lineWidth: 1.5))
                    .frame(width: 12, height: 12)
                    .accessibilityHidden(true)
                Text(text).weg(.body).foregroundStyle(W.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                WegChevron()
            }
            .padding(.vertical, 12)
            .overlay(alignment: .bottom) { WegRule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Teilen und Siegel

    @ViewBuilder
    private func shareButtons(vehicle: Vehicle) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let pdfURL {
                ShareLink(item: pdfURL) { Text(T("report.share.pdf.tax")) }
                    .buttonStyle(WegButtonStyle())
            } else {
                Button {} label: { Text(T("report.preparing")) }
                    .buttonStyle(WegButtonStyle())
                    .disabled(true)
            }
            Text(T("report.pdf.detail", vehicle.name)).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if let csvURL {
                ShareLink(item: csvURL) {
                    Text(T("report.share.csv.tax")).weg(.bodyStrong).underline().foregroundStyle(W.fg)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Versiegelung: So viele Einträge, keiner nachträglich verändert, dazu die Prüfsumme zum Vergleichen mit dem PDF.
    private var seal: some View {
        let entries = store.chain.entries
        let changes = entries.filter { $0.corrects != nil && ($0.reason ?? "") != T("reason.classified") }.count
        let hash = String(store.headHash.prefix(8)).uppercased()
        let grouped = hash.count == 8 ? "\(hash.prefix(4)) \(hash.suffix(4))" : hash
        let intact: Bool = store.chainProblem == nil
        let ink: Color = intact ? W.ac : W.danger
        let lines: String = T("report.seal.hash", grouped.keptTogether) + " · " + TN("report.seal.changes", changes)
        return VStack(alignment: .leading, spacing: 4) {
            Text(intact ? TN("report.seal.ok", entries.count) : T("error.chain")).weg(.rowTitle).foregroundStyle(ink)
            if intact {
                Text(lines).weg(.note).monospacedDigit().foregroundStyle(W.fg)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 2)
        .padding(.leading, 14)
        // Heftrand des Buchs: durchgehend, solange nichts verändert wurde.
        .overlay(alignment: .leading) { Rectangle().fill(ink).frame(width: 4) }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func fileName(_ period: ReportBuilder.Period, _ ext: String) -> String {
        let safe = period.title.replacingOccurrences(of: " ", with: "-").replacingOccurrences(of: "/", with: "-")
        return "\(T("report.file"))-\(safe).\(ext)"
    }
}

/// Was im Zeitraum fürs Finanzamt noch fehlt.
struct TaxCheck: Equatable, Sendable {
    /// Fahrten ohne Zweck.
    let unsorted: Int
    /// Eingeordnet, aber Pflichtangaben fehlen.
    let incomplete: Int
    let gaps: Int

    init(_ trips: [Trip], gaps: [OdometerGap]) {
        let active = trips.filter { !$0.deleted }
        unsorted = active.filter(\.isOpen).count
        incomplete = active.filter { $0.purpose != nil && !Rules.missing($0).isEmpty }.count
        self.gaps = gaps.count
    }

    var isEmpty: Bool { unsorted == 0 && incomplete == 0 && gaps == 0 }
}

/// Freier Berichtszeitraum: Vorjahr mit einem Tipp oder „von – bis“ (z. B. abweichendes Wirtschaftsjahr).
struct PeriodPicker: View {
    let onPick: (ReportBuilder.Period) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var from: Date = Calendar.current.date(byAdding: .month, value: -3, to: Date()) ?? Date()
    @State private var to = Date()

    var body: some View {
        let cal = Calendar.current
        let lastYear = cal.date(byAdding: .year, value: -1, to: Date()) ?? Date()
        NavigationStack {
            Form {
                Section {
                    Button(T("report.custom.lastYear", String(cal.component(.year, from: lastYear)))) {
                        pick(ReportBuilder.year(containing: lastYear))
                    }
                }
                Section(T("report.custom.range")) {
                    DatePicker(T("report.custom.from"), selection: $from, in: ...Date(), displayedComponents: .date)
                    DatePicker(T("report.custom.to"), selection: $to, in: ...Date(), displayedComponents: .date)
                    Button(T("report.custom.apply")) { pick(ReportBuilder.custom(from: from, to: to)) }
                }
            }
            .wegForm()
            .navigationTitle(T("report.custom.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func pick(_ period: ReportBuilder.Period) {
        onPick(period)
        dismiss()
    }
}
