import SwiftUI
import SwiftData
import PhotoCore

/// Entwurf des Eintragen-Blatts. Bleibt beim Wegwischen erhalten (liegt in `RootView`), wird nach dem Speichern geleert.
struct EntryDraft: Equatable {
    var day: Date?
    var flow: Flow?
    var symptoms: Set<Symptom> = []
    var temperature: String = ""
    var note: String = ""

    var count: Int { symptoms.count + (flow == nil ? 0 : 1) + (temperatureValue == nil ? 0 : 1) + (note.isEmpty ? 0 : 1) }

    /// Basaltemperatur 34,0–42,0 °C, Komma oder Punkt.
    var temperatureValue: Double? {
        guard let v = Double(temperature.replacingOccurrences(of: ",", with: ".")), (34.0...42.0).contains(v) else { return nil }
        return v
    }

    static func from(_ log: DayLog?, day: Date) -> EntryDraft {
        guard let log else { return EntryDraft(day: day) }
        return EntryDraft(day: day, flow: log.flow, symptoms: log.symptoms,
                          temperature: log.temperature.map { $0.twoDecimals } ?? "", note: log.note)
    }
}

/// Eintragen (Entwurf Eintragen-A1): alle Gruppen als Chips auf einem Blatt, 1 Tipp je Merkmal, „Speichern (n)“.
struct EntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    let day: Date
    @Binding var draft: EntryDraft
    let onDone: () -> Void
    @State private var saving = false
    @State private var pickDay = false
    private let settings = CycleSettings.load()

    private var selectedDay: Date { draft.day ?? CycleMath.day(day) }
    @State private var showMore = false
    /// Zwei Stufen wie im Leitbild (Video-Auswertung 14.12.): Alltags-Gruppen immer, Kinderwunsch und Pille unter „Mehr“ –
    /// im Ziel Kinderwunsch steht Kinderwunsch oben und ist immer offen.
    private static let extra: Set<SymptomGroup> = [.fertility, .pill]
    private var groups: [SymptomGroup] {
        var g = SymptomGroup.allCases
        if settings.goal == .conceive, let i = g.firstIndex(of: .fertility) { g.remove(at: i); g.insert(.fertility, at: 0) }
        let alwaysOpen = showMore || draft.symptoms.contains { Self.extra.contains($0.group) }
        return g.filter { alwaysOpen || !Self.extra.contains($0) || (settings.goal == .conceive && $0 == .fertility) }
    }
    private var hasHiddenGroups: Bool { groups.count < SymptomGroup.allCases.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    group(T("group.flow")) {
                        ForEach(Flow.allCases) { f in
                            ToggleChip(title: f.title, isOn: draft.flow == f) {
                                draft.flow = draft.flow == f ? nil : f
                                Haptics.tick()
                            }
                        }
                    }
                    ForEach(groups) { g in
                        group(g.title) {
                            ForEach(g.symptoms) { s in
                                ToggleChip(title: s.title, isOn: draft.symptoms.contains(s), tint: g == .fertility ? Palette.sageText : Palette.garnet) {
                                    draft.symptoms = Symptom.toggle(s, in: draft.symptoms)
                                    Haptics.tick()
                                }
                            }
                        }
                        if g == .fertility { temperatureField }
                    }
                    if hasHiddenGroups {
                        Button { withAnimation(Motion.selectAnimation) { showMore = true } } label: {
                            Label(T("entry.more"), systemImage: "plus.circle")
                        }
                        .textRole(.bodyStrong)
                        .foregroundStyle(Palette.garnet)
                    }
                    VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
                        sectionTitle(T("entry.note"))
                        TextField(T("entry.note.placeholder"), text: $draft.note, axis: .vertical)
                            .lineLimit(2...5)
                            .padding(12)
                            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
                .padding(PremiumMetrics.outer)
                .padding(.bottom, 80)
            }
            .screenBackground()
            .safeAreaInset(edge: .bottom) { saveBar }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { onDone() } }
                ToolbarItem(placement: .principal) {
                    Button { pickDay = true } label: {
                        VStack(spacing: 0) {
                            Text(selectedDay == CycleMath.day(.now) ? T("entry.today", selectedDay.dayMonth) : selectedDay.shortDay)
                                .textRole(.bodyStrong).foregroundStyle(.primary)
                            Text(T("entry.changeDay")).textRole(.note).foregroundStyle(Color.readableSecondary)
                        }
                    }
                    .accessibilityLabel(T("entry.changeDay"))
                }
            }
            .sheet(isPresented: $pickDay) { dayPicker }
        }
        .onAppear {
            // Entwurf behalten; nur bei leerem Entwurf die Werte des gewünschten Tages laden.
            let d = CycleMath.day(day)
            loadIfNeeded(for: d, force: draft.day != d && draft.count == 0)
        }
    }

    private func group<C: View>(_ title: String, @ViewBuilder _ chips: () -> C) -> some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            sectionTitle(title)
            FlowRows { chips() }
        }
    }

    private func sectionTitle(_ t: String) -> some View {
        Text(t.uppercased(with: AppLanguageChoice.locale)).textRole(.note).fontWeight(.semibold).foregroundStyle(Color.readableSecondary)
            .accessibilityAddTraits(.isHeader)
    }

    private var temperatureField: some View {
        HStack {
            Image(systemName: "thermometer.medium").foregroundStyle(Palette.sageText)
            TextField(T("entry.temp.placeholder"), text: $draft.temperature)
                .keyboardType(.decimalPad)
            Text("°C").foregroundStyle(Color.readableSecondary)
        }
        .textRole(.body)
        .padding(12)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(alignment: .bottomLeading) {
            if !draft.temperature.isEmpty, draft.temperatureValue == nil {
                Text(T("entry.temp.invalid")).textRole(.note).foregroundStyle(Palette.garnet).offset(y: 22)
            }
        }
    }

    private var saveBar: some View {
        Button(action: save) {
            Label(draft.count > 0 ? T("entry.save.count", draft.count) : T("entry.save"), systemImage: "checkmark")
        }
        .buttonStyle(GarnetButtonStyle())
        .disabled(saving || draft.count == 0)
        .opacity(draft.count == 0 ? 0.5 : 1)
        .padding(.horizontal, PremiumMetrics.outer)
        .padding(.vertical, PremiumMetrics.tight)
        .background(.bar)
    }

    private var dayPicker: some View {
        NavigationStack {
            DatePicker(T("entry.changeDay"), selection: Binding(get: { selectedDay }, set: { loadIfNeeded(for: CycleMath.day($0), force: true) }),
                       in: CycleMath.add(-400, to: .now)...Date.now, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { pickDay = false } } }
        }
        .presentationDetents([.medium, .large])
    }

    /// Vorhandene Werte des Tages laden (nur wenn der Entwurf leer ist oder ein anderer Tag gewählt wurde).
    private func loadIfNeeded(for d: Date, force: Bool) {
        if draft.day == nil || force {
            draft = EntryDraft.from(Diary.log(for: d, in: context), day: d)
        }
    }

    private func save() {
        guard !saving else { return }
        saving = true
        let log = Diary.ensureLog(for: selectedDay, in: context)
        log.flow = draft.flow
        // Blutung (außer Schmierblutung) macht den Tag zum Periodentag; abwählen geht im Kalender („Periodentage bearbeiten“).
        if let f = draft.flow, f.countsAsPeriod { log.isPeriod = true }
        log.symptoms = draft.symptoms
        log.temperature = draft.temperatureValue
        log.note = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if log.isEmpty { context.delete(log) }
        try? context.save()
        if draft.symptoms.contains(.testPositive) {
            var s = CycleSettings.load()
            s.paused = true
            s.save()
        }
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
        draft = EntryDraft()
        onDone()
    }
}
