import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Schritte aus Apple Health (Zeilen 121 und 167): heute, Schnitt und Balken über 7 oder 30 Tage.
/// Nur zum Ansehen: Schritte ändern nie ein Ziel. Der Verbrauch kommt weiter aus Waage und Tagebuch (Zeile 172).
struct StepsCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(HealthSettings.readSteps) private var readSteps = false
    /// Schrittziel (E-34): ab Werk aus, im Schutzfall nie (`EverydayRules`).
    @AppStorage(EverydaySettings.stepGoalOnKey) private var stepGoalOn = EverydaySettings.stepGoalOn
    @AppStorage(EverydaySettings.stepGoalKey) private var stepGoal = EverydaySettings.stepGoal
    @State private var range = 7
    @State private var days: [HealthMerge.Reading] = []
    @State private var loaded = false

    var body: some View {
        if readSteps {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 12) {
                    BodyCardHeader(title: T("bodyx.steps.title"), systemImage: "figure.walk", purpose: T("bodyx.steps.purpose"))
                    let shown = Array(days.suffix(range))
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("bodyx.steps.today")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                            Text((days.last?.value ?? 0).whole).font(theme.font(.title, weight: .bold)).monospacedDigit()
                        }
                        Spacer()
                        if let avg = HealthMerge.averageSteps(shown) {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(T("bodyx.steps.avg")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                                Text(((avg / 10).rounded() * 10).whole).font(theme.font(.headline, weight: .semibold)).monospacedDigit()
                            }
                        }
                    }
                    if EverydayRules.showsStepGoal(stored: stepGoalOn, GateState.current(plan: planStore.plan)) {
                        Text(T("alltag.steps.goal", stepGoal)).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                    }
                    Picker(T("bodyx.steps.title"), selection: $range) {
                        Text(T("period.week")).tag(7)
                        Text(T("period.month")).tag(30)
                    }
                    .pickerStyle(.segmented)
                    if shown.contains(where: { $0.value > 0 }) {
                        Chart {
                            ForEach(Array(shown.enumerated()), id: \.offset) { _, d in
                                BarMark(x: .value("Tag", d.date, unit: .day), y: .value("Schritte", d.value))
                                    .foregroundStyle(Calendar.current.isDateInToday(d.date) ? theme.accent : Color.secondary.opacity(0.45))
                                    .cornerRadius(3)
                            }
                        }
                        .frame(height: 140)
                    } else if loaded {
                        Text(T("bodyx.steps.none")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("bodyx.steps.note")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .task {
                days = await HealthBridge.dailySteps(days: 30)
                loaded = true
            }
        }
    }
}

/// Einmaliges Angebot im Fortschritt (Zeile 2): Apple Health verbinden und Gewichte der letzten 30 Tage übernehmen.
/// Nur ohne Schutzfall, nur wenn Health da ist und noch nichts eingeschaltet wurde; „Nicht jetzt“ blendet es dauerhaft aus.
struct HealthOfferCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @AppStorage(HealthOfferCard.dismissedKey) private var dismissed = false
    @AppStorage(HealthSettings.readWeight) private var readWeight = false
    @State private var working = false

    static let dismissedKey = "gain.health.offerDismissed"

    var body: some View {
        if HealthBridge.isAvailable, !dismissed, !HealthSettings.anyOn, Protection.offersHealthImport(plan: planStore.plan) {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    BodyCardHeader(title: T("bodyx.offer.title"), systemImage: "heart.text.square", purpose: T("bodyx.offer.purpose"))
                    HStack {
                        Button {
                            Task { await connect() }
                        } label: {
                            Text(T("bodyx.offer.yes")).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(theme.accent)
                        .disabled(working)
                        Button(T("bodyx.offer.no")) { dismissed = true }
                            .buttonStyle(.bordered).tint(Color.primary)
                    }
                }
            }
        }
    }

    private func connect() async {
        working = true
        defer { working = false }
        readWeight = true
        _ = await HealthBridge.requestAccess()
        await HealthSync.run(context: context)
        dismissed = true
        Haptics.success()
    }
}

/// Apple Health im Profil (Zeilen 168–171, 173): jede Datenart einzeln, mit Richtung, und „Jetzt abgleichen“.
struct HealthSettingsView: View {
    @Environment(\.modelContext) private var context
    @AppStorage(HealthSettings.readSteps) private var readSteps = false
    /// GP-0116: aktive Energie (Karte „Verbrannt“ auf Heute).
    @AppStorage(HealthSettings.readActiveEnergy) private var readActiveEnergy = false
    @AppStorage(HealthSettings.readWeight) private var readWeight = false
    @AppStorage(HealthSettings.readBodyFat) private var readBodyFat = false
    // Paket P4: Trainings und Ernährung aus anderen Apps lesen (`HealthImport.swift`).
    @AppStorage(HealthImportSettings.readWorkouts) private var readWorkouts = false
    @AppStorage(HealthImportSettings.readNutrition) private var readNutrition = false
    @AppStorage(HealthSettings.writeNutrition) private var writeNutrition = false
    @AppStorage(HealthSettings.writeWeight) private var writeWeight = false
    @AppStorage(HealthSettings.lastSync) private var lastSync: Double = 0
    @State private var syncing = false
    @State private var resultText: String?
    /// GP-0116: „Verbrannte Kalorien zum Tagesziel“ (Antwort aus dem Fragebogen, ab Werk „Nein“).
    @State private var burnedToGoal = false

    var body: some View {
        List {
            Section {
                Text(T("bodyx.health.purpose")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if !HealthBridge.isAvailable {
                    Text(T("bodyx.health.unavailable")).font(.subheadline)
                }
            }
            if NewSurface.isOn {
                // D65: kurze Anleitung, wie man die Erlaubnis in den iPhone-Einstellungen später ändert.
                Section {
                    Label(T("ns.health.guide.step1"), systemImage: "1.circle")
                    Label(T("ns.health.guide.step2"), systemImage: "2.circle")
                    Label(T("ns.health.guide.step3"), systemImage: "3.circle")
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label(T("ns.health.guide.button"), systemImage: "gear")
                    }
                } header: {
                    Text(T("ns.health.guide.title"))
                } footer: {
                    Text(T("ns.health.guide.footer"))
                }
            }
            Section {
                toggle(T("bodyx.health.readSteps"), T("bodyx.health.readSteps.d"), "figure.walk", $readSteps)
                // Im Schutzfall nicht: keine Karte „Verbrannt“ und kein Bezug zum Tagesziel.
                if Z2Activity.isActive(), !Protection(plan: Rollover.storedPlan(defaults: .standard)).isActive {
                    toggle(T("gp116.health.readEnergy"), T("gp116.health.readEnergy.d"), "flame", $readActiveEnergy)
                }
                toggle(T("bodyx.health.readWeight"), T("bodyx.health.readWeight.d"), "scalemass", $readWeight)
                toggle(T("bodyx.health.readBodyFat"), T("bodyx.health.readBodyFat.d"), "percent", $readBodyFat)
                toggle(T("p4.health.readWorkouts"), T("p4.health.readWorkouts.d"), "figure.run", $readWorkouts)
                toggle(T("p4.health.readNutrition"), T("p4.health.readNutrition.d"), "fork.knife.circle", $readNutrition)
            } header: {
                Text(T("bodyx.health.read"))
            } footer: {
                Text(T("bodyx.health.read.footer"))
            }
            // GP-0116 (D47): dieselbe Wahl wie im Fragebogen; nur Stufe 2, nie im Schutzfall.
            // GP-0178: Wahl entfällt, solange verbrannte Kalorien nicht aufs Ziel zählen (Masterplan Nr. 1, E10).
            if Z2Activity.addsToGoal, Z2Activity.isActive(), HealthBridge.isAvailable, !Protection(plan: Rollover.storedPlan(defaults: .standard)).isActive {
                Section {
                    Toggle(isOn: Binding(
                        get: { burnedToGoal },
                        set: { on in
                            burnedToGoal = on
                            Task { @MainActor in Z2Activity.setOptedIn(on) }
                            if on && !readActiveEnergy {
                                readActiveEnergy = true
                                Task { _ = await HealthBridge.requestAccess() }
                            }
                        }
                    )) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("gp116.health.toGoal"))
                                Text(T("gp116.health.toGoal.d", Int(Z2Activity.maxBonusKcal))).font(.caption)
                                    .foregroundStyle(Color.surfaceSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        } icon: {
                            Image(systemName: "plus.forwardslash.minus")
                        }
                    }
                    .onAppear { burnedToGoal = Z2Activity.optedIn(OnboardingStore.load()) }
                }
            }
            Section {
                toggle(T("bodyx.health.writeNutrition"), T("bodyx.health.writeNutrition.d"), "fork.knife", $writeNutrition)
                toggle(T("bodyx.health.writeWeight"), T("bodyx.health.writeWeight.d"), "scalemass.fill", $writeWeight)
            } header: {
                Text(T("bodyx.health.write"))
            } footer: {
                Text(T("bodyx.health.write.footer"))
            }
            Section {
                Button {
                    Task { await syncNow() }
                } label: {
                    HStack {
                        Label(T("bodyx.health.sync"), systemImage: "arrow.triangle.2.circlepath")
                        Spacer()
                        if syncing { ProgressView() }
                    }
                }
                .disabled(syncing || !HealthSettings.anyOn || !HealthBridge.isAvailable)
                if let resultText {
                    Text(resultText).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                } else if lastSync > 0 {
                    Text(T("bodyx.health.last", Date(timeIntervalSince1970: lastSync).formatted(date: .abbreviated, time: .shortened)))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                }
            } footer: {
                Text(T("bodyx.health.sync.footer"))
            }
        }
        .surfaceFormBackground()
        .navigationTitle(T("bodyx.health.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggle(_ title: String, _ detail: String, _ symbol: String, _ value: Binding<Bool>) -> some View {
        Toggle(isOn: Binding(
            get: { value.wrappedValue },
            set: { on in
                value.wrappedValue = on
                // Erlaubnis gleich beim Einschalten erfragen, damit „Jetzt abgleichen“ danach etwas findet.
                if on { Task { _ = await HealthBridge.requestAccess() } }
            }
        )) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    Text(detail).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } icon: {
                Image(systemName: symbol)
            }
        }
        .disabled(!HealthBridge.isAvailable)
    }

    private func syncNow() async {
        syncing = true
        defer { syncing = false }
        _ = await HealthBridge.requestAccess()
        let result = await HealthSync.run(context: context)
        resultText = T("bodyx.health.done", result.weights, result.bodyFat)
        Haptics.success()
    }
}

/// Einheiten (Zeile 174): kg oder lb, cm oder in, kcal oder kJ. Gilt für Anzeige und Eingabe, gespeichert wird metrisch.
struct UnitsSettingsSection: View {
    @AppStorage(Units.massKey) private var mass = Units.Mass.kg.rawValue
    @AppStorage(Units.lengthKey) private var length = Units.Length.cm.rawValue
    @AppStorage(Units.energyKey) private var energy = Units.Energy.kcal.rawValue

    var body: some View {
        Section {
            Picker(T("bodyx.units.mass"), selection: $mass) {
                ForEach(Units.Mass.allCases) { Text(Units.symbol($0)).tag($0.rawValue) }
            }
            Picker(T("bodyx.units.length"), selection: $length) {
                ForEach(Units.Length.allCases) { Text(Units.symbol($0)).tag($0.rawValue) }
            }
            Picker(T("bodyx.units.energy"), selection: $energy) {
                ForEach(Units.Energy.allCases) { Text(Units.symbol($0)).tag($0.rawValue) }
            }
        } header: {
            Text(T("bodyx.units.title"))
        } footer: {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("bodyx.units.footer"))
                // D85: so sehen Zahlen mit der gewählten Einheit aus.
                Text(Units.previewLine(mass: Units.Mass(rawValue: mass) ?? .kg,
                                       length: Units.Length(rawValue: length) ?? .cm,
                                       energy: Units.Energy(rawValue: energy) ?? .kcal))
                    .monospacedDigit()
            }
        }
    }
}

/// Profil, Abschnitt „Körper“: welche Maße, Zyklus ein/aus, Apple Health. Jede Zeile mit einer Zeile „wozu“.
struct BodySettingsSection: View {
    @AppStorage(BodyMath.cycleEnabledKey) private var cycleEnabled = false

    var body: some View {
        Section {
            NavigationLink {
                HealthSettingsView()
            } label: {
                rowLabel(T("bodyx.health.title"), T("bodyx.health.row"), "heart.text.square")
            }
            NavigationLink {
                TrackedMeasuresView()
            } label: {
                rowLabel(T("bodyx.measure.choose"), T("bodyx.measure.row"), "ruler")
            }
            Toggle(isOn: $cycleEnabled) {
                rowLabel(T("bodyx.cycle.toggle"), T("bodyx.cycle.row"), "calendar.circle")
            }
        } header: {
            Text(T("bodyx.section"))
        }
    }

    private func rowLabel(_ title: String, _ detail: String, _ symbol: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(detail).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } icon: {
            Image(systemName: symbol)
        }
    }
}
