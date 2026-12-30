import SwiftUI
import Charts
import PhotoCore

/// "Dein Plan ist fertig": Ziel, Kalorien, Eiweiß und Weg dorthin, mit Animation.
struct PlanRevealView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    let onContinue: () -> Void

    @State private var appeared = false
    @State private var building = true
    /// D60 (Leitbild Nr. 28): Prozentzahl, die mit dem Ring mitläuft; verlängert die Wartezeit nicht.
    @State private var percent: Int = 0
    @State private var showsTargetEditor = false
    /// GP-0133 (Nr. 30): Wert, der gerade direkt auf dem Plan geändert wird (nur Stufe 2).
    @State private var editingField: NutritionGoalField?

    var body: some View {
        Group {
            if building {
                buildingView
            } else if let plan = planStore.plan {
                reveal(plan)
            } else {
                ProgressView()
            }
        }
        .screenBackground()
        .sheet(isPresented: $showsTargetEditor) {
            NavigationStack {
                SettingsDestination(page: .dailyTargets, anchor: nil)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("common.close")) { showsTargetEditor = false }
                        }
                    }
            }
        }
        .task {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            // Bildschirmfotos (`-shotStage`) ohne künstliche Wartezeit, sonst erwischt die Aufnahme den Lade-Moment.
            let isShot = UserDefaults.standard.object(forKey: "shotStage") != nil
            try? await Task.sleep(nanoseconds: isShot ? 200_000_000 : 2_400_000_000)
            Z2Motion.change { building = false }
            Haptics.success()
        }
    }

    /// Kurze Phase "Plan wird erstellt", damit das Ergebnis wie erarbeitet wirkt.
    private var buildingView: some View {
        VStack(spacing: 22) {
            ZStack {
                ProgressRing(progress: appeared ? 1 : 0.05, lineWidth: 12)
                    .animation(UIAccessibility.isReduceMotionEnabled ? nil : Animation.easeInOut(duration: 2.2), value: appeared)
                if NewSurface.isOn {
                    Text("\(percent) %")
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
            }
            .frame(width: 110, height: 110)
            Text(T("plan.building")).font(theme.font(.title3, weight: .semibold))
            VStack(alignment: .leading, spacing: 10) {
                let lines: [String] = [T("plan.building.1"), T("plan.building.2"), T("plan.building.3")]
                ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                    let done: Bool = !NewSurface.isOn || percent >= (index + 1) * 30
                    Label(line, systemImage: done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(Color.surfaceSecondary)
                        .font(.system(.subheadline))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { appeared = true }
        .task {
            guard NewSurface.isOn else { return }
            // In 2 s auf 100 (die Wartezeit selbst bleibt die bisherige).
            for step in 1...20 {
                try? await Task.sleep(nanoseconds: 100_000_000)
                withAnimation { percent = step * 5 }
            }
        }
    }

    /// Satz unter den Tageszielen: was die Trainingserfahrung geändert hat; beim Körperumbau (geführt, ohne Schutzfall)
    /// stattdessen, woher das Eiweiß kommt.
    private func planNoteKey(_ plan: GainPlan) -> String? {
        if RecompGoal.isActive(plan) && plan.style == .guided {
            // „Höhere Stufe“ nur, wenn sie auch gilt: Nach einer geänderten Angabe ist sie zunächst nur angeboten.
            return RecompGoal.raisesProtein(plan: plan, healthAnswer: LoseHealthCheck.answer()) && HealthProtein.offeredRaise(plan) == nil
                && !plan.own.contains(.protein)
                ? "recomp.protein" : "recomp.protein.kept"
        }
        return TrainingExperience.planNoteKey(plan.trainingExperience, goal: plan.goal)
    }

    private func reveal(_ plan: GainPlan) -> some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // GP-0133 (Nr. 3): in Stufe 2 mit dem Vornamen, wenn einer gespeichert ist.
                Text(Z2StartName.planTitle(name: ProfileName.current(), on: Z2Start.isOn()))
                    .font(theme.font(.largeTitle, weight: .bold)).padding(.top, 24)
                    .fixedSize(horizontal: false, vertical: true)
                // Halten: kein Zieldatum, das Ziel ist das jetzige Gewicht.
                Text(plan.isMaintaining ? T("all1.plan.subtitle.hold", plan.targetWeight.oneDecimal)
                     : T(plan.isLosing ? "all1.plan.subtitle.lose" : "plan.subtitle", plan.targetWeight.oneDecimal, plan.goalDate.shown(.dateTime.month(.wide).year())))
                    .font(theme.font(.title3))
                    .foregroundStyle(Color.surfaceSecondary)
                // GP-0038 (D209, Stufe 2): ein kurzer Satz mit Ziel, Eiweiß und Richtung vor den Zahlen. Nur Text.
                if Z2PlanSentence.isShown(), let sentence = Z2PlanSentence.text(plan: plan) {
                    Text(sentence)
                        .font(.system(.subheadline, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Körperumbau: die Zeile zum Ziel und ein sachlicher Satz (kein Versprechen), nie im Schutzfall.
                if RecompGoal.isActive(plan) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("recomp.line")).font(.system(.subheadline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("recomp.plan.subtitle")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                let editable: Bool = Z2PlanEdit.isEditable(plan: plan, on: Z2Start.isOn())
                SurfaceOrCard(padding: GPSpace.outer) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("plan.daily")).font(.system(.subheadline, weight: .semibold)).foregroundStyle(Color.surfaceSecondary)
                        // GP-0133 (Nr. 30): in Stufe 2 Werte direkt antippen zum Ändern (Rechnung wie Profil › Tagesziele).
                        if editable {
                            Z2PlanTargetsGrid(plan: plan) { field in editingField = field }
                        } else {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            CountUp(plan.kcalTarget, font: .system(size: 56, weight: .bold))
                                .foregroundStyle(.primary)
                            Text("kcal").font(theme.font(.title3, weight: .semibold)).foregroundStyle(Color.surfaceSecondary)
                        }
                        HStack(spacing: 10) {
                            GPMacroTile(nutrient: .protein, value: "\(plan.proteinTarget.whole) g")
                            GPMacroTile(nutrient: .carbs, value: "\(plan.carbsTarget.whole) g")
                            GPMacroTile(nutrient: .fat, value: "\(plan.fatTarget.whole) g")
                        }
                        }
                        SourceNote(.calculated, source: T(NewSurface.isOn ? NewSurfaceWording.planSourceKey(plan: plan) : "plan.source"))
                            .padding(.top, 4)
                        // Nachprüfung 28.12. (K6): sagen, warum das Ziel bei kleinem Bedarf höher liegt als üblich.
                        if let need = plan.needBelowLowestTarget() {
                            Text(T("gp408.plan.floor", need.whole, plan.kcalTarget.whole))
                                .font(.footnote)
                                .foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        // Trainingserfahrung (Nr. 7): sagen, was die Antwort am Plan geändert hat.
                        // Körperumbau: Eiweiß kommt von der höheren Stufe, nicht aus der Erfahrung; das steht dann da.
                        if let noteKey = planNoteKey(plan) {
                            Label(T(noteKey), systemImage: "dumbbell")
                                .font(.footnote)
                                .foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 2)
                        }
                        // Neue Oberfläche: sagen, wo man die Zahlen später ändert (Branchenstandard „Plan anpassbar“).
                        // Nicht im Schutzfall, dort sind Ziele bewusst gesperrt.
                        if NewSurface.isOn && !Protection.showsSafetyNote(plan: plan) && !editable {
                            // D42 (Leitbild Nr. 30): Werte gleich hier anpassen, auf der vorhandenen Tagesziel-Seite.
                            Button { showsTargetEditor = true } label: {
                                Label(T("ns.plan.adjustNow"), systemImage: "slider.horizontal.3")
                                    .font(.footnote.weight(.semibold))
                            }
                            .padding(.top, 2)
                            Text(T("ns.plan.editLater"))
                                .font(.footnote)
                                .foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                // Nachprüfung 28.12. (K3): Schwangerschaft, Stillzeit, Diabetes …: bei jedem Ziel vorher ärztlich klären.
                // N5, N6: dieselbe Angabe (`HealthNote`) wie später auf den Ziel-Seiten, bei jeder Antwort sichtbar und änderbar.
                HealthNote().id("health")
                // N8: eigenes Tagesziel gegen den neuen Vorschlag, wenn der Fragebogen noch einmal lief.
                OwnTargetQuestions()

                // GP-0133 (Nr. 30): Mikronährstoffe zum Aufklappen, nicht im Schutzfall und nicht zahlenarm.
                if Z2PlanMicros.shows(plan: plan, on: Z2Start.isOn()) {
                    SurfaceOrCard(padding: GPSpace.outer) {
                        Z2PlanMicrosCard(plan: plan)
                    }
                }

                // GP-0066 (D236, Stufe 2 Nr. 30): „Deine Angaben“ unter den Zielwerten. Nur Anzeige gespeicherter Angaben,
                // im Schutzfall ohne Zeilen (siehe `Z2PlanFacts`).
                if Z2PlanFacts.isShown(), !Z2PlanFacts.rows(plan: plan).isEmpty {
                    SurfaceOrCard(padding: GPSpace.outer) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("s2.plan.facts.title")).font(.system(.subheadline, weight: .semibold)).foregroundStyle(Color.surfaceSecondary)
                            ForEach(Z2PlanFacts.rows(plan: plan), id: \.labelKey) { row in
                                HStack(alignment: .firstTextBaseline, spacing: 10) {
                                    Text(T(row.labelKey)).foregroundStyle(Color.surfaceSecondary)
                                    Spacer(minLength: 8)
                                    Text(row.value).font(.system(.subheadline, weight: .semibold))
                                        .multilineTextAlignment(.trailing)
                                }
                                .font(.system(.subheadline))
                                .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                if !plan.isMaintaining {
                SurfaceOrCard(padding: GPSpace.outer) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T(plan.isLosing ? "all1.plan.path.lose" : "plan.path", PlanRevealUnits.paceText(plan.weeklyGainKg)))
                            .font(.system(.subheadline, weight: .semibold))
                        Chart {
                            // Gerade Rechenlinie, kein erwarteter Körperverlauf: beschriftet als „Plan“ (Urteil Astra 2).
                            LineMark(x: .value("t", plan.startDate), y: .value("kg", Units.displayMass(plan.startWeight)))
                                .annotation(position: .top, alignment: .leading) {
                                    Text(T("chart.plan")).font(.caption.weight(.semibold)).foregroundStyle(Color.surfaceSecondary)
                                }
                            LineMark(x: .value("t", plan.goalDate), y: .value("kg", Units.displayMass(plan.targetWeight)))
                            PointMark(x: .value("t", plan.goalDate), y: .value("kg", Units.displayMass(plan.targetWeight)))
                                .symbolSize(120)
                                .annotation(position: .top) {
                                    Text(Units.massText(plan.targetWeight)).font(.caption.weight(.bold))
                                }
                        }
                        .foregroundStyle(GPData.weight)
                        .chartYScale(domain: .automatic(includesZero: false))
                        .frame(height: 140)
                        Text(T("plan.weeks", plan.weeksToGoal)).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    }
                }
                }

                // Erster Start und jeder neue Plan („Plan neu erstellen“): Hinweis in jedem Schutzfall (G-14).
                if Protection.showsSafetyNote(plan: plan) {
                    SafetyCard(protection: Protection(plan: plan)).id("safety")
                }

                MedicalDisclaimer()

                // „Vorhandene Sicherung einlesen“ steht seit F9 auf „Willkommen“ (`S-START`), vor dem Fragebogen.
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 32)
            // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite.
            .gpReadableWidth()
            .opacity(appeared ? 1 : 0)
        }
        // D71: Seitenhintergrund der neuen Oberfläche; sonst wie bisher.
        .background(NewSurface.isOn ? SurfaceStyle.current.background.color : Color.clear)
        // GP-0133: eigenes Blatt an der Plan-Ansicht (zwei Blätter am selben Knoten stören sich).
        .sheet(item: $editingField) { field in
            if let plan = planStore.plan {
                NewGoalValueSheet(field: field, current: NutritionGoalEdit.values(plan).value(field), plan: plan) { newValue in
                    guard let current = planStore.plan else { return }
                    planStore.plan = Z2PlanEdit.applying(field, newValue, to: current)
                }
            }
        }
        .onAppear {
            // Nur Bildschirmfotos: `-scrollTo safety` zeigt die Hilfe-Karte.
            if let target = ScreenshotSupport.scrollTarget {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { proxy.scrollTo(target, anchor: .center) }
            }
        }
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta"), action: onContinue)
                .surfacePrimaryButton()
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                // Fester Fuß wächst bei großer Schrift nur begrenzt mit, damit er den Inhalt nicht verdeckt.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .gpReadableWidth()
                .background(.bar)
        }
    }
}

/// Behutsamer Hinweis bei niedrigem BMI oder Essstörung: ärztliche Begleitung und Hilfe-Adressen.
/// Bei beiden Fällen stehen beide Sätze da.
struct SafetyCard: View {
    @Environment(\.theme) private var theme
    let protection: Protection
    @State private var showHelp = false

    var body: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("safety.title"), systemImage: "heart.fill")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(theme.accent)
                ForEach(protection.safetyTexts, id: \.self) { text in
                    Text(text)
                        .font(.system(.subheadline))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(T("safety.help")) { showHelp = true }
                    .surfaceSecondaryButton()
            }
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView() }
        }
    }
}

/// D91: Tempo pro Woche in der gewählten Einheit, bis zwei Nachkommastellen („0,25 kg“ oder „0,55 lb“).
enum PlanRevealUnits {
    static func paceText(_ kgPerWeek: Double, _ unit: Units.Mass = Units.mass) -> String {
        Units.displayMass(kgPerWeek, unit).formatted(.number.precision(.fractionLength(0...2))) + " " + Units.symbol(unit)
    }
}
