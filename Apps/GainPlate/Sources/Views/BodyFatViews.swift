import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Kleiner Kopf für Körper-Karten: Titel mit Zeichen und darunter eine Zeile „wozu“ (roter Faden, Wunsch des Inhabers).
struct BodyCardHeader: View {
    @Environment(\.theme) private var theme
    let title: String
    let systemImage: String
    let purpose: String
    var trailing: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline) {
                Label(title, systemImage: systemImage)
                    .font(theme.font(.headline, weight: .semibold))
                Spacer()
                if let trailing {
                    Text(trailing).font(.caption).foregroundStyle(Color.surfaceSecondary)
                }
            }
            Text(purpose)
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Körperfett im Fortschritt (Zeilen 4 und 157): letzter Wert, wie gemessen, Veränderung und Kurve.
/// Nur eingetragene oder aus Apple Health übernommene Werte; GainPlate schätzt Körperfett nie aus Fotos.
struct BodyFatCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \BodyFatEntry.date) private var entries: [BodyFatEntry]
    @State private var showSheet = false

    // Paket P9 (G-A13): in jedem Schutzfall keine Veränderung und keine Kurve als Erfolg.
    private var showsChanges: Bool { Protection.showsMeasureProgress(plan: planStore.plan) }

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                BodyCardHeader(title: T("bodyx.fat.title"), systemImage: "percent",
                               purpose: Protection.promptsMeasuring(plan: planStore.plan) ? T("bodyx.fat.purpose") : T("p9.fat.purpose"),
                               trailing: entries.last?.date.shown(date: .abbreviated, time: .omitted))
                if let last = entries.last {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(T("bodyx.fat.value", last.percent.oneDecimal))
                            .font(theme.font(.title, weight: .bold)).monospacedDigit()
                        Text(methodText(last)).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        Spacer()
                        if showsChanges, entries.count > 1,
                           let change = BodyMath.change(first: entries.first?.percent, last: last.percent) {
                            Text(T("bodyx.fat.change", (change >= 0 ? "+" : "") + change.oneDecimal))
                                .font(.subheadline.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    if showsChanges, entries.count >= 2 { chart }
                    NavigationLink {
                        BodyFatHistoryView()
                    } label: {
                        Label(T("bodyx.fat.all"), systemImage: "list.bullet")
                            .font(.subheadline.weight(.semibold))
                            .frame(minHeight: 36)
                    }
                    .tint(theme.accent)
                } else {
                    Text(Protection.promptsMeasuring(plan: planStore.plan) ? T("bodyx.fat.empty") : T("p9.fat.empty"))
                        .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button {
                    showSheet = true
                } label: {
                    Label(T("bodyx.fat.add"), systemImage: "plus").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
            }
        }
        .sheet(isPresented: $showSheet) {
            BodyFatEntrySheet(initial: entries.last?.percent ?? 18, method: BodyFatMethod(rawValue: entries.last?.method ?? "") ?? .scale)
        }
    }

    private func methodText(_ entry: BodyFatEntry) -> String {
        entry.source == "health" ? T("bodyx.fromHealth") : (BodyFatMethod(rawValue: entry.method) ?? .other).title
    }

    private var chart: some View {
        Chart {
            ForEach(entries) { entry in
                LineMark(x: .value("Tag", entry.date), y: .value("%", entry.percent))
                    .foregroundStyle(GPData.weight)
                    .interpolationMethod(.monotone)
                PointMark(x: .value("Tag", entry.date), y: .value("%", entry.percent))
                    .foregroundStyle(GPData.weight)
                    .symbolSize(24)
            }
        }
        .chartYScale(domain: .automatic(includesZero: false))
        // Paket P5 (Nr. 28): verschieben und zoomen.
        .chartZoomPan(start: entries.first?.date ?? .now, end: entries.last?.date ?? .now)
        .frame(height: 140)
        .accessibilityLabel(T("bodyx.fat.title"))
    }
}

/// Körperfett eintragen: Prozent, Messweg und Tag. Nie aus einem Foto.
struct BodyFatEntrySheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var percent: Double
    @State private var method: BodyFatMethod
    @State private var date = Date()

    init(initial: Double, method: BodyFatMethod) {
        _percent = State(initialValue: min(max((initial * 2).rounded() / 2, BodyMath.bodyFatRange.lowerBound), BodyMath.bodyFatRange.upperBound))
        _method = State(initialValue: method)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Spacer()
                        Text(percent.oneDecimal)
                            .font(.system(size: 52, weight: .bold, design: theme.fontDesign))
                            .monospacedDigit()
                            .contentTransition(.numericText(value: percent))
                        Text("%").font(theme.font(.title2, weight: .semibold)).foregroundStyle(Color.surfaceSecondary)
                        Spacer()
                    }
                    Stepper(value: $percent, in: BodyMath.bodyFatRange, step: 0.1) {
                        Text(T("bodyx.fat.title"))
                    }
                    Slider(value: $percent, in: BodyMath.bodyFatRange, step: 0.5).tint(theme.accent)
                } footer: {
                    Text(T("bodyx.fat.noPhoto"))
                }
                Section {
                    Picker(T("bodyx.fat.method"), selection: $method) {
                        ForEach(BodyFatMethod.allCases) { Text($0.title).tag($0) }
                    }
                    DatePicker(T("weight.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                } footer: {
                    Text(T("bodyx.fat.hint"))
                }
            }
            .navigationTitle(T("bodyx.fat.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        EntryService(context: context).addBodyFat(date: date, percent: percent, method: method)
                        Haptics.success()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.large])
    }
}

/// Alle Körperfett-Werte, neueste oben, zum Löschen mit Wischen.
struct BodyFatHistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \BodyFatEntry.date, order: .reverse) private var entries: [BodyFatEntry]

    /// Gelöschtes verschwindet sofort und lässt sich noch zurückholen (`UndoBar`).
    private var shown: [BodyFatEntry] { entries.filter { !UndoBar.shared.hides($0) } }

    /// GP-0388: wie bei den Wiegungen mit „Rückgängig“ statt endgültig beim Wischen.
    private func remove(_ removed: [BodyFatEntry]) {
        if UndoBar.isActive() {
            Z2Motion.change { UndoBar.deleteLater(removed, text: T("gp388.bodyFat.removed"), in: context) }
        } else {
            EntryService(context: context).removeAllAndSave(removed)
        }
    }

    var body: some View {
        List {
            Section {
                ForEach(shown) { entry in
                    LabeledContent {
                        Text(T("bodyx.fat.value", entry.percent.oneDecimal)).monospacedDigit()
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.date.shown(date: .abbreviated, time: .omitted))
                            Text(entry.source == "health" ? T("bodyx.fromHealth") : (BodyFatMethod(rawValue: entry.method) ?? .other).title)
                                .font(.caption).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                }
                .onDelete { offsets in
                    remove(offsets.map { shown[$0] })
                }
            } footer: {
                Text(T("bodyx.fat.history.footer"))
            }
        }
        .navigationTitle(T("bodyx.fat.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Ganzkörper-Seite je Tag (Zeile 161): Gewicht, Körperfett, alle Maße und (falls eingeschaltet) Periode eines Tages.
struct BodyDayView: View {
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \BodyFatEntry.date) private var fats: [BodyFatEntry]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    @Query(sort: \CycleDay.day) private var cycleDays: [CycleDay]
    @AppStorage(BodyMath.cycleEnabledKey) private var cycleEnabled = false
    @State private var day: Date

    init(day: Date = .now) {
        _day = State(initialValue: day)
    }

    /// Tage mit irgendeiner Messung, neueste zuerst (Sprungliste).
    private var measuredDays: [Date] {
        let all = weights.map(\.date) + fats.map(\.date) + measures.map(\.date)
        return Array(Set(all.map { Calendar.app.startOfDay(for: $0) })).sorted(by: >)
    }

    private var snapshot: BodyDaySnapshot {
        BodyDaySnapshot.make(day: day, weights: weights.map { (date: $0.date, kg: $0.kg) },
                             bodyFat: fats.map { (date: $0.date, percent: $0.percent) },
                             measures: measures.map { (date: $0.date, values: $0.allValues) },
                             cycleDays: cycleEnabled ? cycleDays.map(\.day) : [])
    }

    var body: some View {
        let s = snapshot
        List {
            Section {
                DatePicker(T("bodyx.day.pick"), selection: $day, in: ...Date(), displayedComponents: .date)
                if !measuredDays.isEmpty {
                    Menu {
                        ForEach(measuredDays.prefix(20), id: \.self) { d in
                            Button(d.shown(date: .abbreviated, time: .omitted)) { day = d }
                        }
                    } label: {
                        Label(T("bodyx.day.jump"), systemImage: "calendar.badge.clock")
                    }
                }
            } footer: {
                Text(T("bodyx.day.purpose"))
            }
            if s.isEmpty {
                Section { Text(T("bodyx.day.empty")).foregroundStyle(Color.surfaceSecondary) }
            } else {
                Section {
                    if let kg = s.weightKg { LabeledContent(T("bodyx.day.weight"), value: Units.massText(kg)) }
                    if let fat = s.bodyFat { LabeledContent(T("bodyx.fat.title"), value: T("bodyx.fat.value", fat.oneDecimal)) }
                    if s.periodLogged { LabeledContent(T("bodyx.cycle.title"), value: T("bodyx.day.period")) }
                }
                if !s.measures.isEmpty {
                    Section(T("measure.title")) {
                        ForEach(MeasureChange.Part.allCases.filter { s.measures[$0] != nil }) { part in
                            LabeledContent(part.title, value: Units.lengthText(s.measures[part] ?? 0))
                        }
                    }
                }
            }
        }
        .navigationTitle(T("bodyx.day.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
