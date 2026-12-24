import SwiftUI
import PhotoCore

/// „Bericht“: Monatsleiste, Summenkarte (Kilometer groß, darunter ein Balken aus Geschäftlich, Arbeitsweg und Privat),
/// Kilometer je Zweck, Hinweiskarte, „PDF teilen“ und Tabelle, Karte zum Buch (Prüfsumme, Änderungen).
/// Lesen und Exportieren gespeicherter Fahrten geht immer, auch ohne Abo.
struct ReportView: View {
    @Environment(LogbookStore.self) private var store
    /// Index in `periods` (0–2 Vormonate, 3 laufender Monat, 4 Jahr, 5 frei); nil = laufender Monat.
    @Binding var choice: Int?
    /// Vormonat in `periods` (für die Berichts-Erinnerung am Monatsanfang).
    static let previousMonthIndex = 2
    @State private var pdfURL: URL?
    @State private var csvURL: URL?
    @State private var isVisible = false
    /// Freier Zeitraum („…“ in der Leiste): Vorjahr oder von–bis.
    @State private var custom: ReportBuilder.Period?
    @State private var pickingPeriod = false
    @Environment(\.dynamicTypeSize) private var typeSize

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
        let totals = Rules.totals(list, in: period.interval)
        let sum = totals.values.reduce(0, +)
        let open = list.filter(\.isOpen).count
        let sorted = list.filter { !$0.deleted && $0.purpose != nil }.count
        let readingDone = store.readings.contains { $0.vehicleID == vehicle.id && period.interval.holds(Date(timeIntervalSince1970: $0.time)) }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: W.cardGap) {
                    VStack(alignment: .leading, spacing: 8) {
                        WegHeader(title: T("tab.report"))
                        periodBar(all.map { $0.label }, selected: index)
                    }
                    summary(period: period, sorted: sorted, totals: totals, sum: sum)
                    legend(totals: totals, sum: sum)
                    // Hinweise gesammelt in einer ruhigen Zeile statt einzelner Punkt-Zeilen.
                    notice([
                        (done: readingDone, text: T("report.check.reading", period.title)),
                        (done: open == 0, text: open == 0 ? T("report.check.allSorted") : TN("report.openWarning", open))
                    ])
                    shareButtons(vehicle: vehicle)
                        .padding(.top, 8)
                    seal
                    Text(T("report.disclaimer")).weg(.note).foregroundStyle(W.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                }
                .wegMargin()
                .padding(.top, 16)
                // Luft über der Menüleiste: auch die letzte Karte und der Hinweis lassen sich ganz darüber schieben.
                .padding(.bottom, 100)
            }
            // Karten laufen über der Menüleiste weich aus statt mit harter Kante.
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [W.bg.opacity(0), W.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: 20)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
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

    // MARK: Teile

    /// Monatsleiste: der gewählte Zeitraum in Kobalt mit kleinem Strich darunter; „…“ öffnet den freien Zeitraum.
    /// Bei sehr großer Schrift seitlich zu verschieben, damit kein Wort schrumpft.
    @ViewBuilder
    private func periodBar(_ labels: [String], selected: Int) -> some View {
        if typeSize.isAccessibilitySize {
            ScrollView(.horizontal, showsIndicators: false) {
                periodRow(labels, selected: selected).fixedSize()
            }
            .defaultScrollAnchor(.trailing)
        } else {
            periodRow(labels, selected: selected)
        }
    }

    private func periodRow(_ labels: [String], selected: Int) -> some View {
        HStack(spacing: typeSize.isAccessibilitySize ? 24 : 0) {
            ForEach(Array(labels.enumerated()), id: \.offset) { i, label in
                let active = i == selected
                Button {
                    if choice != i { Haptics.tick() }
                    choice = i
                    pdfURL = nil
                    csvURL = nil
                } label: {
                    VStack(spacing: 6) {
                        Text(label)
                            .weg(.body)
                            .fontWeight(active ? .semibold : .regular)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundStyle(active ? W.ac : W.mute)
                        Capsule(style: .continuous)
                            .fill(active ? W.ac : Color.clear)
                            .frame(width: 20, height: 4)
                            .accessibilityHidden(true)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(active ? [.isSelected] : [])
            }
            Button { pickingPeriod = true } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .light))
                    .foregroundStyle(W.mute)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("report.custom.title"))
        }
    }

    /// Summenkarte: eingeordnete Kilometer groß, „Dezember 2026 · 3 Fahrten eingeordnet“ und der Balken je Zweck.
    private func summary(period: ReportBuilder.Period, sorted: Int, totals: [Purpose: Double], sum: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(sum.kmShort).weg(.display).foregroundStyle(W.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(T("unit.km")).weg(.body).foregroundStyle(W.mute)
            }
            .accessibilityElement(children: .combine)
            Text(period.title + " · " + TN("report.sorted", sorted)).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            SplitBar(totals: totals, sum: sum)
                .padding(.top, 16)
        }
        .wegCard()
    }

    /// Kilometer je Zweck als drei schlichte Zeilen in einer Karte (Marke · Zweck · km; Anteil nur für VoiceOver).
    private func legend(totals: [Purpose: Double], sum: Double) -> some View {
        let purposes: [Purpose] = [.business, .commute, .privat]
        return VStack(spacing: 0) {
            ForEach(Array(purposes.enumerated()), id: \.element) { index, purpose in
                if index > 0 { WegRule().padding(.leading, 44) }
                legendRow(purpose, km: totals[purpose, default: 0], sum: sum)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .wegFrame()
    }

    private func legendRow(_ purpose: Purpose, km: Double, sum: Double) -> some View {
        let name = Text(T(purpose.titleKey)).weg(.body).foregroundStyle(W.fg)
        let value = Text(T("report.km", km.kmShort))
            .font(.system(.body, design: .rounded, weight: purpose == .business ? .semibold : .regular))
            .monospacedDigit().foregroundStyle(W.fg)
        return HStack(alignment: .center, spacing: 14) {
            PurposeFill(purpose: purpose)
                .frame(width: 12, height: 12)
                .clipShape(Circle())
                .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    name.fixedSize()
                    Spacer(minLength: 8)
                    value.fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    name
                    value
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .frame(minHeight: 56)
        .accessibilityElement(children: .combine)
        .accessibilityValue(shareText(km, of: sum))
    }

    private func shareText(_ km: Double, of sum: Double) -> String {
        let share: Double = sum > 0 ? km / sum : 0
        return share.formatted(.percent.precision(.fractionLength(0)).locale(WegLanguage.locale))
    }

    private var seal: some View {
        let entries = store.chain.entries
        let changes = entries.filter { $0.corrects != nil && ($0.reason ?? "") != T("reason.classified") }.count
        let hash = String(store.headHash.prefix(8)).uppercased()
        let grouped = hash.count == 8 ? "\(hash.prefix(4)) \(hash.suffix(4))" : hash
        return HStack(alignment: .center, spacing: 12) {
            Image(systemName: "lock")
                .font(.system(size: 20, weight: .light))
                .foregroundStyle(store.chainProblem == nil ? W.fg : W.danger)
            VStack(alignment: .leading, spacing: 2) {
                if store.chainProblem == nil {
                    Text(TN("report.seal.ok", entries.count)).weg(.noteStrong)
                    Text(T("report.seal.hash", grouped) + " · " + TN("report.seal.changes", changes))
                        .weg(.note).monospacedDigit()
                } else {
                    Text(T("error.chain")).weg(.noteStrong).foregroundStyle(W.danger)
                }
            }
            .foregroundStyle(W.fg)
            Spacer(minLength: 0)
        }
        .wegCard(padding: 18)
        .accessibilityElement(children: .combine)
    }

    /// Eine ruhige Hinweiskarte: ein Statuspunkt (Kobalt mit Haken, wenn alles erledigt ist,
    /// sonst hell getönt) und die Punkte darunter; erledigte grau, offene in Grundfarbe.
    private func notice(_ items: [(done: Bool, text: String)]) -> some View {
        let allDone = items.allSatisfy { $0.done }
        let label = items.map { ($0.done ? T("a11y.done") : T("a11y.open")) + ": " + $0.text }.joined(separator: ". ")
        return HStack(alignment: .top, spacing: 12) {
            // Ruhig: erledigt = Kobalt mit Haken, sonst helle Kobalt-Tönung mit Ausrufezeichen (kein Gelb).
            ZStack {
                Circle().fill(allDone ? W.ac : W.acTint)
                Image(systemName: allDone ? "checkmark" : "exclamationmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(allDone ? W.onAc : W.ac)
            }
            .frame(width: 18, height: 18)
            .padding(.top, 1)
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    Text(item.text).weg(.body).foregroundStyle(item.done ? W.mute : W.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .wegCard(padding: 18)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    @ViewBuilder
    private func shareButtons(vehicle: Vehicle) -> some View {
        VStack(spacing: 12) {
            if let pdfURL {
                ShareLink(item: pdfURL) {
                    shareLabel(T("report.share.pdf.tax"), symbol: "square.and.arrow.up", style: .button)
                }
                .buttonStyle(WegButtonStyle(kind: .sign))
            } else {
                Button {} label: { shareLabel(T("report.preparing"), symbol: nil, style: .button) }
                    .buttonStyle(WegButtonStyle(kind: .sign))
                    .disabled(true)
            }
            if let csvURL {
                ShareLink(item: csvURL) {
                    shareLabel(T("report.share.csv.tax"), symbol: nil, style: .bodyStrong)
                        .padding(.vertical, 8)
                }
                .buttonStyle(WegButtonStyle(kind: .frame))
            }
            Text(T("report.pdf.detail", vehicle.name)).weg(.note).foregroundStyle(W.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)
        }
    }

    private func shareLabel(_ title: String, symbol: String?, style: WegType) -> some View {
        HStack(spacing: 10) {
            if let symbol { Image(systemName: symbol).font(.system(size: 17, weight: .regular)) }
            Text(title).weg(style).multilineTextAlignment(.center)
        }
    }

    private func fileName(_ period: ReportBuilder.Period, _ ext: String) -> String {
        let safe = period.title.replacingOccurrences(of: " ", with: "-").replacingOccurrences(of: "/", with: "-")
        return "\(T("report.file"))-\(safe).\(ext)"
    }
}

/// Balken der eingeordneten Kilometer: Geschäftlich, Arbeitsweg, Privat (12 pt hoch, Farben wie in der Liste darunter).
struct SplitBar: View {
    let totals: [Purpose: Double]
    let sum: Double

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                ForEach([Purpose.business, .commute, .privat]) { purpose in
                    let share: Double = sum > 0 ? totals[purpose, default: 0] / sum : 0
                    if share > 0 {
                        PurposeFill(purpose: purpose)
                            .frame(width: max(0, (geo.size.width - 4) * share))
                    }
                }
            }
        }
        .frame(height: 12)
        .background(W.line)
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
