import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Körpermaße im Fortschritt: die gewählten Stellen mit letztem Wert und Veränderung seit der ersten Messung, ohne rote
/// Zahlen. Ein Tipp auf eine Stelle öffnet Kurve und Vergleich zweier Tage (Zeilen 158–162 des Abgleichs).
struct MeasuresCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    @AppStorage(BodyMath.trackedKey) private var trackedRaw = ""
    @State private var showSheet = false

    private var tracked: [MeasureChange.Part] { BodyMath.decodeTracked(trackedRaw) }
    // Paket P9 (G-A13): in jedem Schutzfall keine Veränderung, keine Kurve, kein Vergleich als Erfolg.
    private var showsChanges: Bool { Protection.showsMeasureProgress(plan: planStore.plan) }

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                // Paket P9 (G-A13): im Schutzfall keine Aufforderung zum Messen, nur ein neutraler Satz.
                BodyCardHeader(title: T("measure.title"), systemImage: "ruler",
                               purpose: Protection.promptsMeasuring(plan: planStore.plan) ? T("bodyx.measure.purpose") : T("p9.measure.purpose"),
                               trailing: measures.last?.date.formatted(date: .abbreviated, time: .omitted))
                if measures.isEmpty {
                    Text(Protection.promptsMeasuring(plan: planStore.plan) ? T("measure.empty") : T("p9.measure.empty"))
                        .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(tracked) { part in
                            NavigationLink {
                                MeasureDetailView(part: part)
                            } label: {
                                tile(part)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                HStack(spacing: 16) {
                    NavigationLink {
                        TrackedMeasuresView()
                    } label: {
                        Label(T("bodyx.measure.choose"), systemImage: "checklist")
                    }
                    NavigationLink {
                        BodyDayView()
                    } label: {
                        Label(T("bodyx.day.title"), systemImage: "calendar")
                    }
                }
                .font(.subheadline.weight(.semibold))
                .tint(theme.accent)
                Button {
                    showSheet = true
                } label: {
                    Label(T("measure.add"), systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
            }
        }
        .sheet(isPresented: $showSheet) {
            MeasureEntrySheet(previous: measures.last, tracked: tracked)
        }
    }

    /// Letzter gemessener Wert der Stelle (nicht unbedingt aus der letzten Messung) und Veränderung seit dem ersten.
    @ViewBuilder
    private func tile(_ part: MeasureChange.Part) -> some View {
        let series = BodyMath.series(measures.map { (date: $0.date, cm: $0.value(part)) })
        let last = series.last?.cm ?? 0
        let diff = MeasureChange.diff(first: series.first?.cm ?? 0, last: last)
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(part.title).font(.caption).foregroundStyle(Color.surfaceSecondary).lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 2)
                Image(systemName: "chevron.right").font(.caption2.weight(.semibold)).foregroundStyle(.tertiary)
            }
            Text(last > 0 ? Units.lengthText(last) : "–")
                .font(theme.font(.title3, weight: .bold)).monospacedDigit()
            if showsChanges, let diff, series.count > 1 {
                Text(T("measure.since", diff >= 0 ? "+\(diff.oneDecimal)" : diff.oneDecimal))
                    .font(.caption.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Eine Messstelle im Verlauf (Zeilen 160 und 162): Kurve, Veränderung, zwei Tage frei wählbar vergleichen, alle Werte.
struct MeasureDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    let part: MeasureChange.Part
    @State private var fromDay: Date?
    @State private var toDay: Date?

    private var series: [(date: Date, cm: Double)] { BodyMath.series(measures.map { (date: $0.date, cm: $0.value(part)) }) }
    // Paket P9 (G-A13): in jedem Schutzfall keine Veränderung, keine Kurve, kein Vergleich als Erfolg.
    private var showsChanges: Bool { Protection.showsMeasureProgress(plan: planStore.plan) }

    var body: some View {
        let points = series
        List {
            Section {
                Text(part.howTo).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if points.isEmpty {
                Section { Text(T("bodyx.measure.none")).foregroundStyle(Color.surfaceSecondary) }
            } else {
                if showsChanges, points.count >= 2 {
                    Section {
                        Chart {
                            ForEach(Array(points.enumerated()), id: \.offset) { _, p in
                                LineMark(x: .value("Tag", p.date), y: .value(Units.lengthSymbol, Units.displayLength(p.cm)))
                                    .foregroundStyle(GPData.weight)
                                    .interpolationMethod(.monotone)
                                PointMark(x: .value("Tag", p.date), y: .value(Units.lengthSymbol, Units.displayLength(p.cm)))
                                    .foregroundStyle(GPData.weight)
                                    .symbolSize(24)
                            }
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        // Paket P5 (Nr. 28): verschieben und zoomen.
                        .chartZoomPan(start: points.first?.date ?? .now, end: points.last?.date ?? .now)
                        .frame(height: 180)
                        .padding(.vertical, 6)
                    } header: {
                        Text(T("bodyx.measure.curve"))
                    }
                    compareSection(points)
                }
                Section {
                    ForEach(Array(points.reversed().enumerated()), id: \.offset) { _, p in
                        LabeledContent(p.date.formatted(date: .abbreviated, time: .omitted), value: Units.lengthText(p.cm))
                            .monospacedDigit()
                    }
                    .onDelete(perform: delete)
                } header: {
                    Text(T("bodyx.measure.all"))
                } footer: {
                    Text(T("bodyx.measure.deleteHint"))
                }
            }
        }
        .navigationTitle(part.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Zwei Tage wählen (Vorgabe: erste und letzte Messung) und die Differenz sehen.
    @ViewBuilder
    private func compareSection(_ points: [(date: Date, cm: Double)]) -> some View {
        let days = points.map(\.date)
        let from = fromDay ?? days.first ?? .now
        let to = toDay ?? days.last ?? .now
        let a = BodyMath.value(on: from, in: points)
        let b = BodyMath.value(on: to, in: points)
        Section {
            Picker(T("bodyx.compare.from"), selection: Binding(get: { from }, set: { fromDay = $0 })) {
                ForEach(days, id: \.self) { Text($0.formatted(date: .abbreviated, time: .omitted)).tag($0) }
            }
            Picker(T("bodyx.compare.to"), selection: Binding(get: { to }, set: { toDay = $0 })) {
                ForEach(days, id: \.self) { Text($0.formatted(date: .abbreviated, time: .omitted)).tag($0) }
            }
            if let a, let b, let diff = MeasureChange.diff(first: a.cm, last: b.cm) {
                LabeledContent(T("bodyx.compare.diff"), value: Units.lengthText(diff, signed: true))
                    .font(.body.weight(.semibold)).monospacedDigit()
            }
        } header: {
            Text(T("bodyx.compare.title"))
        }
    }

    /// Wischen löscht den Wert dieser Stelle an dem Tag (die übrigen Stellen der Messung bleiben).
    private func delete(_ offsets: IndexSet) {
        let reversed = Array(series.reversed())
        let service = EntryService(context: context)
        for index in offsets {
            let date = reversed[index].date
            service.clearMeasure(part: part, on: date, in: measures)
        }
        service.save()
    }
}

/// Welche Maße verfolgt werden (Zeile 159). Gilt für Karte und Eintragen; gespeicherte Werte bleiben immer erhalten.
struct TrackedMeasuresView: View {
    @AppStorage(BodyMath.trackedKey) private var trackedRaw = ""

    var body: some View {
        let chosen = Set(BodyMath.decodeTracked(trackedRaw))
        List {
            // Paket P6 (Nr. 32): 24 Stellen, nach Gruppe von oben nach unten.
            ForEach(MeasureGroup.allCases) { group in
                Section {
                    ForEach(group.parts) { part in
                        toggle(part, chosen: chosen)
                    }
                } header: {
                    Text(group.title)
                } footer: {
                    if group == MeasureGroup.allCases.last {
                        Text(T("bodyx.measure.choose.footer"))
                    }
                }
            }
        }
        .navigationTitle(T("bodyx.measure.choose"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggle(_ part: MeasureChange.Part, chosen: Set<MeasureChange.Part>) -> some View {
        Toggle(isOn: Binding(
            get: { chosen.contains(part) },
            set: { on in
                var next = chosen
                if on { next.insert(part) } else { next.remove(part) }
                // Mindestens eine Stelle bleibt gewählt.
                if !next.isEmpty { trackedRaw = BodyMath.encodeTracked(next) }
            }
        )) {
            VStack(alignment: .leading, spacing: 2) {
                Text(part.title)
                Text(part.howTo).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Maße eintragen, vorbelegt mit der letzten Messung. Leere Felder zählen als „nicht gemessen“.
/// Eingabe in der gewählten Einheit (cm oder in), gespeichert in cm.
struct MeasureEntrySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let tracked: [MeasureChange.Part]
    @State private var values: [MeasureChange.Part: Double]
    @State private var showAll = false
    @State private var date = Date()

    init(previous: BodyMeasure?, tracked: [MeasureChange.Part]) {
        self.tracked = tracked
        var start: [MeasureChange.Part: Double] = [:]
        if let previous {
            for part in MeasureChange.Part.allCases where previous.value(part) > 0 {
                start[part] = (Units.displayLength(previous.value(part)) * 10).rounded() / 10
            }
        }
        _values = State(initialValue: start)
    }

    private var hasAny: Bool { values.values.contains { $0 > 0 } }
    private var others: [MeasureChange.Part] { MeasureChange.Part.allCases.filter { !tracked.contains($0) } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(tracked) { row($0) }
                    DatePicker(T("weight.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                } footer: {
                    Text(T("measure.hint"))
                }
                Section {
                    Toggle(T("bodyx.measure.showAll"), isOn: $showAll.animation())
                }
                // Paket P6 (Nr. 32): weitere Stellen nach Gruppe.
                if showAll {
                    ForEach(MeasureGroup.allCases) { group in
                        let parts: [MeasureChange.Part] = others.filter { $0.group == group }
                        if !parts.isEmpty {
                            Section(group.title) {
                                ForEach(parts) { row($0) }
                            }
                        }
                    }
                }
            }
            .navigationTitle(T("measure.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(!hasAny)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func save() {
        let entry = BodyMeasure(date: date)
        // Nur sichtbare Felder zählen: verfolgte Stellen und, wenn aufgeklappt, die übrigen.
        let visible = showAll ? MeasureChange.Part.allCases : tracked
        for part in visible {
            entry.set(part, clean(values[part]))
        }
        EntryService(context: context).addMeasure(entry)
        Haptics.success()
        dismiss()
    }

    private func row(_ part: MeasureChange.Part) -> some View {
        HStack {
            Text(part.title)
            Spacer()
            TextField("0", value: Binding(get: { values[part] }, set: { values[part] = $0 }),
                      format: .number.precision(.fractionLength(0...1)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            Text(Units.lengthSymbol).foregroundStyle(Color.surfaceSecondary)
        }
    }

    /// Nur sinnvolle Werte (10 bis 250 cm), sonst „nicht gemessen“.
    private func clean(_ v: Double?) -> Double {
        guard let v else { return 0 }
        let cm = Units.cm(fromDisplay: v)
        guard (10...250).contains(cm) else { return 0 }
        return (cm * 10).rounded() / 10
    }
}
