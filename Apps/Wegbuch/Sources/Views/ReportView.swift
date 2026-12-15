import SwiftUI
import PhotoCore

/// „Bericht“ – Aufbau aus Platz 1 „Monatsbogen mit Siegel“, Aussehen nach Design-Standard: Monatsumschalter als Pille,
/// Streckenband mit Summen (dienstliche Kilometer groß und leicht), Karte zur Kette (Prüfsumme, Änderungen), Abgabe-Stand,
/// Hauptknopf „PDF teilen“ als Pille in der Akzentfarbe, CSV als heller Knopf mit feiner Linie.
/// Lesen und Exportieren gespeicherter Fahrten geht immer, auch ohne Abo. Monat → Teilen = drei Tipps (PDF liegt bereit).
struct ReportView: View {
    @Environment(LogbookStore.self) private var store
    @State private var choice: Int?
    @State private var pdfURL: URL?
    @State private var csvURL: URL?
    @State private var isVisible = false
    /// Freier Zeitraum („…“ in der Leiste): Vorjahr oder von–bis.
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
        let all = periods
        let index = min(choice ?? 3, all.count - 1)
        let period = all[index].period
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let list = ReportBuilder.trips(store.trips, vehicleID: vehicle.id, period: period)
        let totals = Rules.totals(list, in: period.interval)
        let sum = totals.values.reduce(0, +)
        let open = list.filter(\.isOpen).count
        let sorted = list.filter { !$0.deleted && $0.purpose != nil }.count
        let readingDone = store.readings.contains { $0.vehicleID == vehicle.id && period.interval.contains(Date(timeIntervalSince1970: $0.time)) }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    WegHeader(title: T("tab.report"))
                    periodBar(all.map { $0.label }, selected: index)
                    summary(period: period, sorted: sorted, totals: totals, sum: sum, isYear: index == 4)
                    seal
                    VStack(spacing: 0) {
                        checkLine(done: readingDone, text: T("report.check.reading", period.title))
                        checkLine(done: open == 0, text: open == 0 ? T("report.check.allSorted") : T("report.openWarning", open))
                    }
                    Text(T("report.disclaimer")).weg(.note).foregroundStyle(W.mute)
                        .padding(.top, 6)
                    shareButtons(vehicle: vehicle)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .wegScreen()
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
            .onChange(of: "\(index)-\(store.chain.entries.count)-\(vehicle.id)-\(custom?.title ?? "")") { _, _ in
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
        csvURL = ReportBuilder.file(Data(ReportBuilder.csv(trips: list).utf8), name: fileName(period, "csv"))
    }

    // MARK: Teile

    private func periodBar(_ labels: [String], selected: Int) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(labels.enumerated()), id: \.offset) { i, label in
                Button {
                    if choice != i { Haptics.tick() }
                    choice = i
                    pdfURL = nil
                    csvURL = nil
                } label: {
                    Text(label)
                        .weg(.label)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(i == selected ? W.ac : W.mute)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(i == selected ? W.acTint : Color.clear, in: Capsule(style: .continuous))
                        .contentShape(Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(i == selected ? [.isSelected] : [])
            }
            Button { pickingPeriod = true } label: {
                WegIcon(kind: .more, size: 16)
                    .foregroundStyle(W.mute)
                    .frame(minWidth: 36, minHeight: 36)
                    .contentShape(Capsule(style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("report.custom.title"))
        }
        .padding(4)
        .background(W.card, in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
    }

    private func summary(period: ReportBuilder.Period, sorted: Int, totals: [Purpose: Double], sum: Double, isYear: Bool) -> some View {
        let business = totals[.business, default: 0]
        let share = sum > 0 ? Int((business / sum * 100).rounded()) : 0
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("report.sorted", period.title, sorted)).weg(.note).foregroundStyle(W.mute)
                Spacer(minLength: 8)
                Text(T("report.km", sum.kmShort)).weg(.noteStrong).monospacedDigit().foregroundStyle(W.fg)
            }
            SplitBar(totals: totals, sum: sum)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    figure(business, T("report.business.share", share), big: true)
                    Spacer(minLength: 8)
                    figure(totals[.commute, default: 0], T("purpose.commute"))
                    Spacer(minLength: 8)
                    figure(totals[.privat, default: 0], T("purpose.privat"), trailing: true)
                }
                VStack(alignment: .leading, spacing: 6) {
                    figure(business, T("report.business.share", share), big: true)
                    figure(totals[.commute, default: 0], T("purpose.commute"))
                    figure(totals[.privat, default: 0], T("purpose.privat"))
                }
            }
            PurposeLegend(withOpen: false)
        }
        .padding(16)
        .wegFrame()
    }

    private func figure(_ km: Double, _ label: String, big: Bool = false, trailing: Bool = false) -> some View {
        VStack(alignment: trailing ? .trailing : .leading, spacing: 0) {
            Text(km.kmShort).weg(big ? .display : .figure).monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label).weg(.note).foregroundStyle(W.mute)
        }
        .foregroundStyle(W.fg)
        .accessibilityElement(children: .combine)
    }

    private var seal: some View {
        let entries = store.chain.entries
        let changes = entries.filter { $0.corrects != nil && ($0.reason ?? "") != T("reason.classified") }.count
        let hash = String(store.headHash.prefix(8)).uppercased()
        let grouped = hash.count == 8 ? "\(hash.prefix(4)) \(hash.suffix(4))" : hash
        return HStack(alignment: .center, spacing: 12) {
            WegIcon(kind: .lock, size: 22)
                .foregroundStyle(store.chainProblem == nil ? W.fg : W.danger)
            VStack(alignment: .leading, spacing: 2) {
                if store.chainProblem == nil {
                    Text(T("report.seal.ok", entries.count)).weg(.noteStrong)
                    Text(T("report.seal.hash", grouped, changes)).weg(.note).monospacedDigit()
                } else {
                    Text(T("error.chain")).weg(.noteStrong).foregroundStyle(W.danger)
                }
            }
            .foregroundStyle(W.fg)
            Spacer(minLength: 0)
        }
        .padding(16)
        .wegFrame()
        .accessibilityElement(children: .combine)
    }

    private func checkLine(done: Bool, text: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                ZStack {
                    Circle().fill(done ? W.ac : W.ac2)
                    if done { WegIcon(kind: .check, size: 12).foregroundStyle(W.onAc) }
                }
                .frame(width: 18, height: 18)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 4 }
                Text(text).weg(.body).foregroundStyle(W.fg)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            WegRule()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel((done ? T("a11y.done") : T("a11y.open")) + ": " + text)
    }

    @ViewBuilder
    private func shareButtons(vehicle: Vehicle) -> some View {
        VStack(spacing: 8) {
            if let pdfURL {
                ShareLink(item: pdfURL) {
                    shareLabel(T("report.share.pdf.tax"), glyph: .share, style: .button)
                }
                .buttonStyle(WegButtonStyle(kind: .sign))
            } else {
                Button {} label: { shareLabel(T("report.preparing"), glyph: nil, style: .button) }
                    .buttonStyle(WegButtonStyle(kind: .sign))
                    .disabled(true)
            }
            if let csvURL {
                ShareLink(item: csvURL) {
                    shareLabel(T("report.share.csv.tax"), glyph: nil, style: .bodyStrong)
                }
                .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
            }
            Text(T("report.pdf.detail", vehicle.name)).weg(.note).foregroundStyle(W.mute)
        }
    }

    private func shareLabel(_ title: String, glyph: WegGlyphKind?, style: WegType) -> some View {
        HStack(spacing: 10) {
            if let glyph { WegIcon(kind: glyph, size: 20) }
            Text(title).weg(style).multilineTextAlignment(.center)
        }
    }

    private func fileName(_ period: ReportBuilder.Period, _ ext: String) -> String {
        let safe = period.title.replacingOccurrences(of: " ", with: "-").replacingOccurrences(of: "/", with: "-")
        return "\(T("report.file"))-\(safe).\(ext)"
    }
}

/// Streckenband: dienstlich voll, Arbeitsweg Schraffur, privat hell (feines, abgerundetes Band ohne Rahmen).
struct SplitBar: View {
    let totals: [Purpose: Double]
    let sum: Double

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                ForEach([Purpose.business, .commute, .privat]) { purpose in
                    let share = sum > 0 ? totals[purpose, default: 0] / sum : 0
                    PurposeFill(purpose: purpose)
                        .frame(width: geo.size.width * share)
                }
            }
        }
        .frame(height: 14)
        .background(W.bg)
        .clipShape(Capsule(style: .continuous))
        .accessibilityHidden(true)
    }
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
            .font(W.font(.body))
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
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
