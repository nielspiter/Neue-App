import SwiftUI
import SwiftData
import PhotoCore

/// GP-0132 (Nr. 94): Abschnitt „Übertrag übriger Kalorien“ in Profil › Ich › Einstellungen (nur Stufe 2). Derselbe
/// Schalter wie im alten Wochenbudget (`RolloverCard`); im Schutzfall gar nicht da, beim Abnehmen aus mit Hinweis.
struct Z2RolloverSection: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @AppStorage(RolloverSettings.enabledKey) private var enabled = false
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    var body: some View {
        let plan: GainPlan? = planStore.plan
        let gate = GateState(status: CareStatus.current(plan: plan), fewNumbersChosen: fewNumbers,
                             planLocked: plan?.isGoalLocked ?? false)
        if Z2RolloverSetting.isShown(plan: plan, gate: gate), let plan {
            let allowed: Bool = Z2RolloverSetting.isEnabled(plan: plan)
            Section {
                Toggle(isOn: Binding(
                    get: { enabled && allowed },
                    set: { on in
                        enabled = on
                        Rollover.refresh(context: context, plan: plan)
                    }
                )) {
                    Text(T("gp132.rollover.toggle"))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .disabled(!allowed)
                .frame(minHeight: 44)
            } header: {
                Text(T("p4.rollover.title"))
            } footer: {
                Text(allowed ? T("p4.rollover.detail", Int(Z2RolloverSetting.cap)) : T("p4.rollover.lose"))
            }
        }
    }
}

/// GP-0132 (Nr. 106): Seite „PDF-Bericht“ in Profil › Support und Rechtliches. Zeitraum wählen, optional einen
/// Empfänger eintragen, dann teilen (Teilen-Blatt) oder als Mail-Entwurf öffnen. Nichts wird gesendet oder gespeichert,
/// auch der Empfänger nicht.
struct Z2SummaryReportView: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \ExerciseEntry.date) private var exercises: [ExerciseEntry]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var period: SummaryReport.Period = .month
    @State private var recipientText = ""
    @State private var showMail = false

    private var style: SurfaceStyle { SurfaceStyle.current }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                  planLocked: planStore.plan?.isGoalLocked ?? false)
    }

    var body: some View {
        let report = SummaryReport.make(meals: meals, weights: weights,
                                        exercises: exercises.map { (date: $0.date, minutes: $0.minutes) },
                                        plan: planStore.plan, gate: gate, period: period)
        let recipient: String? = SummaryReport.recipient(recipientText)
        let file = SummaryReportFile(report: report)
        let empty: Bool = meals.isEmpty && weights.isEmpty
        List {
            Section {
                Text(T(report.showsNumbers ? "gp132.report.intro" : "gp132.report.intro.calm"))
                    .font(.body)
                    .foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Section {
                Picker(T("gp132.report.period"), selection: $period) {
                    ForEach(SummaryReport.Period.allCases) { Text(T($0.titleKey)).tag($0) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } header: {
                Text(T("gp132.report.period"))
            }
            Section {
                TextField(T("gp132.report.recipient.placeholder"), text: $recipientText)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .frame(minHeight: 44)
                    .accessibilityLabel(T("gp132.report.recipient"))
            } header: {
                Text(T("gp132.report.recipient"))
            } footer: {
                Text(T("gp132.report.recipient.footer"))
            }
            Section {
                if let recipient, SummaryReportMailComposer.canSend {
                    Button {
                        showMail = true
                    } label: {
                        Label(T("gp132.report.mail"), systemImage: "envelope")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .disabled(empty)
                    .accessibilityHint(T("gp132.report.mail.hint", recipient))
                }
                ShareLink(item: file, preview: SharePreview(report.fileName)) {
                    Label(T("gp132.report.share"), systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .disabled(empty)
            } footer: {
                Text(T(empty ? "gp132.report.empty" : "gp132.report.footer"))
            }
        }
        .surfaceFormBackground()
        .navigationTitle(T("gp132.row.report"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showMail) {
            if let recipient {
                SummaryReportMailComposer(report: report, recipient: recipient)
                    .ignoresSafeArea()
            }
        }
    }
}
