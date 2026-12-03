import SwiftUI
import SwiftData
import PhotoCore

// Paket P4: Bewegung im Tagebuch (Nr. 19, 20) und Übertrag nicht gegessener kcal (Nr. 22).
// Bewegung ändert das Tagesziel nie; im Schutzfall gibt es den Bereich nicht (`ExerciseRules`).

/// Abschnitt „Bewegung“ im Tagebuch (Liste nach Plätzen): Einträge des Tages, „Bewegung eintragen“ und, wenn
/// eingeschaltet, der Übertrag vom Vortag als Hinweis.
struct ExerciseDiarySection: View {
    let day: Date

    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \ExerciseEntry.date) private var entries: [ExerciseEntry]
    @State private var showAdd = false

    /// Nur Bildschirmfotos: `-p4SeedExercise YES` legt heute zwei Beispiele an (`seedForScreenshot`).
    static let seedShotKey = "p4SeedExercise"

    private var gate: GateState { GateState.current(plan: planStore.plan) }
    private var isFuture: Bool { Calendar.current.startOfDay(for: day) > Calendar.current.startOfDay(for: .now) }

    var body: some View {
        if ExerciseRules.showsSection(gate) && !isFuture {
            let state = gate
            let dayEntries = ExerciseRules.entries(entries, on: day)
            let showsKcal = ExerciseRules.showsKcal(state)
            // Übertrag vom Vortag als eigener Hinweis, getrennt von der Bewegung (kein „durch Sport verdient“).
            if let plan = planStore.plan, showsKcal, Rollover.extra(on: day, plan: plan) > 0 {
                Section {
                    Label(T("p4.rollover.diary", Int(Rollover.extra(on: day, plan: plan))), systemImage: "arrow.uturn.forward")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                ForEach(dayEntries) { entry in
                    ExerciseRow(entry: entry, showsKcal: showsKcal)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                context.delete(entry)
                                try? context.save()
                            } label: {
                                Label(T("p4.ex.delete"), systemImage: "trash")
                            }
                        }
                }
                Button {
                    showAdd = true
                } label: {
                    Label(T("p4.ex.add"), systemImage: "plus.circle")
                }
                .tint(theme.accent)
                .sheet(isPresented: $showAdd) {
                    ExerciseAddSheet(day: day, showsKcal: showsKcal)
                }
            } header: {
                Text(T("p4.ex.title")).textCase(nil)
            } footer: {
                Text(showsKcal ? T("p4.ex.footer") : T("p4.ex.footer.noNumbers"))
            }
        }
    }

    /// Nur Bildschirmfotos (`-p4SeedExercise YES`): heute zwei Beispiele, eines davon aus Apple Health.
    static func seedForScreenshot(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: seedShotKey) else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let existing = (try? context.fetch(FetchDescriptor<ExerciseEntry>())) ?? []
        guard ExerciseRules.entries(existing, on: today).isEmpty else { return }
        let morning = calendar.date(bySettingHour: 7, minute: 30, second: 0, of: today) ?? today
        let evening = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: today) ?? today
        context.insert(ExerciseEntry(date: morning, kind: .walking, minutes: 30, intensity: .moderate,
                                     kcal: ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 30, weightKg: 70)))
        context.insert(ExerciseEntry(date: evening, kind: .strength, minutes: 45, intensity: .vigorous,
                                     kcal: 290, source: ExerciseEntry.healthSource, healthID: "shot"))
        try? context.save()
    }
}

/// Eine Zeile „Bewegung“: Art, Minuten, Stärke, kcal mit „ca.“ (nur mit Zahlen), Herkunft Apple Health.
struct ExerciseRow: View {
    let entry: ExerciseEntry
    let showsKcal: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.kindValue.symbol)
                .frame(width: 28)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.kindValue.title)
                HStack(spacing: 6) {
                    Text(T("p4.ex.row.minutes", Int(entry.minutes.rounded())))
                    Text("·")
                    Text(entry.intensityValue.title)
                    if entry.isFromHealth {
                        Text("·")
                        Text(T("p4.ex.fromHealth"))
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            if showsKcal && entry.kcal > 0 {
                Text(T("p4.ex.kcal", Int(entry.kcal.rounded())))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Blatt „Bewegung eintragen“: Art, Dauer, Stärke, Uhrzeit. Die kcal werden geschätzt (MET), nie dem Ziel zugerechnet.
struct ExerciseAddSheet: View {
    let day: Date
    let showsKcal: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var kind: ExerciseKind = .walking
    @State private var minutes: Int = 30
    @State private var intensity: ExerciseIntensity = .moderate
    @State private var time: Date = .now

    private var weightKg: Double { weights.first?.kg ?? planStore.plan?.startWeight ?? ExerciseMET.fallbackKg }
    private var estimate: Double {
        ExerciseMET.kcal(kind: kind, intensity: intensity, minutes: Double(minutes), weightKg: weightKg)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("p4.ex.kind"), selection: $kind) {
                        ForEach(ExerciseKind.allCases) { k in
                            Label(k.title, systemImage: k.symbol).tag(k)
                        }
                    }
                    Stepper(value: $minutes, in: 5...Int(ExerciseMET.maxMinutes), step: 5) {
                        LabeledContent(T("p4.ex.duration"), value: T("p4.ex.minutesValue", minutes))
                    }
                    DatePicker(T("p4.ex.time"), selection: $time, displayedComponents: .hourAndMinute)
                }
                Section {
                    Picker(T("p4.ex.intensity"), selection: $intensity) {
                        ForEach(ExerciseIntensity.allCases) { i in
                            Text(i.title).tag(i)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text(T("p4.ex.intensity"))
                } footer: {
                    Text(T("p4.ex.intensity.help"))
                }
                if showsKcal {
                    Section {
                        Text(T("p4.ex.estimate", Int(estimate.rounded())))
                            .monospacedDigit()
                    } footer: {
                        Text(T("p4.ex.estimate.note"))
                    }
                } else {
                    Section {
                        EmptyView()
                    } footer: {
                        Text(T("p4.ex.footer.noNumbers"))
                    }
                }
            }
            .navigationTitle(T("p4.ex.sheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("p4.ex.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("p4.ex.save")) { save() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        let calendar = Calendar.current
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        let date = calendar.date(bySettingHour: parts.hour ?? 12, minute: parts.minute ?? 0, second: 0,
                                 of: calendar.startOfDay(for: day)) ?? day
        context.insert(ExerciseEntry(date: date, kind: kind, minutes: Double(minutes), intensity: intensity, kcal: estimate))
        try? context.save()
        Haptics.success()
        dismiss()
    }
}

/// Karte „Übertrag auf morgen“ im Wochenbudget (nicht im Schutzfall: dort zeigt das Wochenbudget nur den Hinweis).
struct RolloverCard: View {
    let plan: GainPlan

    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @AppStorage(RolloverSettings.enabledKey) private var enabled = false

    var body: some View {
        if !Protection(plan: plan).isActive {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("p4.rollover.title"), systemImage: "arrow.uturn.forward")
                        .font(theme.font(.headline, weight: .semibold))
                    Toggle(isOn: Binding(
                        get: { enabled && Rollover.allowed(plan: plan) },
                        set: { on in
                            enabled = on
                            Rollover.refresh(context: context, plan: plan)
                        }
                    )) {
                        Text(T("p4.rollover.toggle"))
                    }
                    .tint(theme.accent)
                    .disabled(!Rollover.allowed(plan: plan))
                    Text(T("p4.rollover.detail", Int(Rollover.cap)))
                        .font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if plan.isLosing {
                        Text(T("p4.rollover.lose"))
                            .font(.footnote).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if enabled {
                        let today = Rollover.extra(on: .now, plan: plan)
                        Text(today > 0 ? T("p4.rollover.today", Int(today)) : T("p4.rollover.rules"))
                            .font(.footnote).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}
