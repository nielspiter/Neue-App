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

/// „Bericht“: was im Buch steht, wie viel gefahren wurde und wo noch etwas fehlt, Woche für Woche als Band. Darunter die
/// Liste dessen, was fürs Finanzamt offen ist (jede Zeile führt zur Stelle), die Versiegelung und unten „PDF teilen“.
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
    @State private var contentEnd: CGFloat = 0
    @State private var footTop: CGFloat = .greatestFiniteMagnitude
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
        let list = ReportBuilder.trips(store.trips, vehicleID: vehicle.id, period: period)
        let gaps = ReportBuilder.gaps(store.trips, vehicleID: vehicle.id, period: period)
        let check = TaxCheck(list, gaps: gaps)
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
                        summary(period: period, list: list, gaps: gaps).padding(.top, 12)
                        checkList(check, readingDone: readingDone).padding(.top, 24)
                        if typeSize.isAccessibilitySize { shareButtons(check).padding(.top, 24) }
                        seal.padding(.top, 28)
                        Text(T("report.pdf.detail", vehicle.name)).wegNote().padding(.top, 20)
                        Text(T("report.disclaimer")).wegNote().padding(.top, 12)
                    }
                    .wegMargin()
                    .padding(.bottom, 24)
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { contentEnd = $0 }
                }
                .defaultScrollAnchor(WegShot.showsEnd ? .bottom : nil)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if !typeSize.isAccessibilitySize { foot(check) }
                }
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
        choice = next
        pdfURL = nil
        csvURL = nil
        Haptics.tick()
    }

    private func prepareFiles() {
        let period = self.period
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let list = ReportBuilder.trips(store.trips, vehicleID: vehicle.id, period: period)
        pdfURL = ReportBuilder.file(ReportBuilder.pdf(store: store, vehicle: vehicle, period: period), name: fileName(period, "pdf"))
        csvURL = ReportBuilder.file(ReportBuilder.csvFile(trips: list), name: fileName(period, "csv"))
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
                .foregroundStyle(on ? W.bg : W.mute)
                .lineLimit(1)
                .padding(.horizontal, 15)
                .frame(minHeight: 44)
                .background(on ? W.fg : Color.clear, in: Capsule(style: .continuous))
                .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? [.isSelected] : [])
    }

    // MARK: Kilometer

    private func summary(period: ReportBuilder.Period, list: [Trip], gaps: [OdometerGap]) -> some View {
        let sum = RoadSum(list, gaps: gaps)
        let active = list.filter { !$0.deleted }
        return VStack(alignment: .leading, spacing: 0) {
            if current == .custom { Text(period.title.capitalizedFirst).wegSection() }
            Text(T("report.km", sum.inBook.kmShort)).weg(.display).foregroundStyle(W.fg)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(T("report.inBook")).weg(.bodyStrong).foregroundStyle(W.fg)
            Text(sumLine(sum, active: active)).wegNote().padding(.top, 2)
            RoadRows(rows: Rules.roadRows(active, gaps: gaps, in: period.interval))
                .padding(.top, 16)
                .padding(.bottom, 16)
            figures(sum)
        }
    }

    /// „von 215 km gefahren, 9 von 12 Fahrten eingeordnet“; ist alles im Buch, nur die Zahl der Fahrten.
    private func sumLine(_ sum: RoadSum, active: [Trip]) -> String {
        let done: Int = active.filter { RoadKind($0) != .open }.count
        let trips: String = done == active.count ? TN("report.sorted", done) : T("report.sortedOf", done, active.count)
        return sum.driven > sum.inBook ? T("report.driven", sum.driven.kmShort) + ", " + trips : trips
    }

    /// Kilometer je Fahrtart nebeneinander; wo die Wörter nicht passen, untereinander.
    private func figures(_ sum: RoadSum) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Purpose.allCases) { purpose in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("report.km", sum.booked[purpose, default: 0].kmShort)).weg(.figure).foregroundStyle(W.fg)
                        HStack(spacing: 7) {
                            RoadMark(kind: .booked(purpose), width: 14)
                            Text(T(purpose.titleKey)).weg(.note).foregroundStyle(W.fg)
                        }
                    }
                    .fixedSize()
                    .accessibilityElement(children: .combine)
                    if purpose != Purpose.allCases.last { Spacer(minLength: 18) }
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

    /// Gelb = Angabe fehlt, leer mit Rand = Kilometer fehlen, ohne Zeichen = guter Rat. Tippen führt dorthin.
    private func checkList(_ check: TaxCheck, readingDone: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(check.isEmpty ? T("report.needs.none") : T("report.needs")).wegSection()
            if check.unsorted > 0 {
                WegRow(TN("report.needs.open", check.unsorted), value: T("report.km", check.unsortedKm.kmShort), mark: .open) { openTab("inbox") }
            }
            if check.incomplete > 0 {
                WegRow(TN("report.needs.incomplete", check.incomplete), value: T("report.km", check.incompleteKm.kmShort), mark: .open) {
                    openTab("inbox")
                }
            }
            if check.gaps > 0 {
                WegRow(TN("report.needs.gaps", check.gaps), value: T("report.km", check.gapKm.kmShort), mark: .hole) { openTab("trips") }
            }
            if !readingDone {
                WegRow(T("report.needs.reading")) { sheet = .odometer }
            }
        }
    }

    // MARK: Teilen und Siegel

    private func foot(_ check: TaxCheck) -> some View {
        shareButtons(check)
            .wegMargin()
            .padding(.vertical, 12)
            .background(W.bg)
            .overlay(alignment: .top) { if contentEnd > footTop + 25 { WegRule() } }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { footTop = $0 }
    }

    /// Was noch offen ist, steht direkt über dem Teilen, damit niemand ein lückenhaftes PDF für vollständig hält.
    private func shareButtons(_ check: TaxCheck) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return VStack(alignment: .leading, spacing: 8) {
            if !check.isEmpty { Text(TN("report.openPoints", check.count)).wegNote() }
            layout {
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
    }

    /// Versiegelung: So viele Einträge, keiner nachträglich verändert, dazu die Prüfsumme zum Vergleichen mit dem PDF.
    private var seal: some View {
        let entries = store.chain.entries
        let changes = entries.filter { $0.corrects != nil && ($0.reason ?? "") != T("reason.classified") }.count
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

/// Was im Zeitraum fürs Finanzamt noch fehlt.
struct TaxCheck: Equatable, Sendable {
    /// Fahrten ohne Fahrtart.
    let unsorted: Int
    /// Eingeordnet, aber Pflichtangaben fehlen.
    let incomplete: Int
    let gaps: Int
    let unsortedKm: Double
    let incompleteKm: Double
    let gapKm: Double

    init(_ trips: [Trip], gaps: [OdometerGap]) {
        let active = trips.filter { !$0.deleted }
        let open = active.filter(\.isOpen)
        let partial = active.filter { $0.purpose != nil && !Rules.missing($0).isEmpty }
        unsorted = open.count
        incomplete = partial.count
        self.gaps = gaps.count
        unsortedKm = open.reduce(0) { $0 + $1.distance }
        incompleteKm = partial.reduce(0) { $0 + $1.distance }
        gapKm = gaps.reduce(0) { $0 + $1.km }
    }

    /// Alle offenen Punkte zusammen.
    var count: Int { unsorted + incomplete + gaps }

    var isEmpty: Bool { unsorted == 0 && incomplete == 0 && gaps == 0 }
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
