import SwiftUI
import SwiftData
import PhotoCore

// F5 der Navigationskarte 4.1: die zentrale Schutzprüfung (`ProtectionGate`) an alle Ausgaben angeschlossen.
// Hier: Neuladen bei jedem Wechsel, die zahlenarme Ansicht `AD-ZAHL`, das bewusste Schutzende in `AD-ES`,
// der Hinweis „nur lesen“ bei Zielsperre und die neutrale Zeile nach einem gesperrten Direktlink.

// MARK: - Wechsel aktualisiert alles (V3 Nr. 5)

/// Hängt an `RootView`: Jeder Wechsel des Zustands (Schutzfall, zahlenarm, Pause, Sperre, wenig Appetit) lädt Widgets
/// neu, plant Mitteilungen neu oder löscht sie und setzt die Schnellaktionen. Offene Seiten zeichnen sich über
/// `@AppStorage` und `PlanStore` selbst neu; die Uhr bekommt ihren Stand über `DeviceSync`.
struct ProtectionRefresh: ViewModifier {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(ProtectionDefaults.lockNumbersKey) private var lockNumbers = ProtectionDefaults.lockNumbers
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()

    private var gate: GateState {
        // `fewNumbers` und `checkSettingsData` werden gelesen, damit SwiftUI bei jeder Änderung neu prüft.
        _ = fewNumbers
        _ = checkSettingsData
        return GateState.current(plan: planStore.plan)
    }

    func body(content: Content) -> some View {
        let state: GateState = gate
        let key: String = state.refreshKey + (lockNumbers ? "L" : "-")
        return content
            .task(id: key) {
                await Self.apply(gate: state, lockNumbersStored: lockNumbers, plan: planStore.plan)
            }
    }

    /// Widgets, Mitteilungen und Schnellaktionen auf den Zustand bringen.
    @MainActor
    static func apply(gate: GateState, lockNumbersStored: Bool, plan: GainPlan?) async {
        let calm: Bool = gate.protection
        let numberFree: Bool = !ProtectionGate.showsNumbers(.homeWidget, gate)
        let lock: Bool = ProtectionGate.lockScreenNumbers(stored: lockNumbersStored, gate)
        GainWidget.writeCalm(calm, to: GainWidget.store)
        GainWidget.writeNumbers(numberFree: numberFree, lockNumbers: lock, to: GainWidget.store)
        GainWidget.store.reloadWidgets()
        QuickActions.install(plan: plan)
        await MealReminders.refresh(plan: plan)
    }
}

extension View {
    func protectionRefresh() -> some View { modifier(ProtectionRefresh()) }
}

// MARK: - AD-ZAHL Zahlenarme Ansicht

/// App und Daten › Darstellung › „Zahlenarme Ansicht“ (E-31): keine Kalorien- und Nährstoffzahlen, keine Reste und
/// Differenzen; Gewicht nur auf der Seite Gewicht. Im Schutzfall fest an.
struct FewNumbersView: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    private var protection: Bool { Protection(plan: planStore.plan).isActive }

    var body: some View {
        SimpleSettingsPage(page: .fewNumbers) {
            Section {
                if protection {
                    LabeledContent(T("prot4.zahl.toggle"), value: T("prot4.zahl.fixed"))
                } else {
                    Toggle(T("prot4.zahl.toggle"), isOn: $fewNumbers)
                }
            } footer: {
                Text(protection ? T("prot4.zahl.fixed.d") : T("prot4.zahl.toggle.d"))
            }
            Section {
                previewRow(title: T("prot4.zahl.preview.today"), normal: T("prot4.zahl.preview.today.n"),
                           calm: T("prot4.zahl.preview.today.z"))
                previewRow(title: T("prot4.zahl.preview.diary"), normal: T("prot4.zahl.preview.diary.n"),
                           calm: T("prot4.zahl.preview.diary.z"))
                previewRow(title: T("prot4.zahl.preview.progress"), normal: T("prot4.zahl.preview.progress.n"),
                           calm: T("prot4.zahl.preview.progress.z"))
            } header: {
                Text(T("prot4.zahl.preview"))
            } footer: {
                Text(T("prot4.zahl.where"))
            }
        }
    }

    /// Vorher und nachher nebeneinander, damit klar ist, was sich ändert.
    private func previewRow(title: String, normal: String, calm: String) -> some View {
        let on: Bool = fewNumbers || protection
        return VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline.weight(.semibold))
            Text(on ? calm : normal)
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - AD-ES mit bewusstem Schutzende

/// App und Daten › Hilfe › „Unterstützung bei Essstörung“: die Hilfe-Angebote aus dem Kern. Im Schutzfall unten das
/// bewusste Schutzende (V3 Nr. 5): doppelt bestätigt; danach gelten wieder die eigenen Einstellungen, eingeschaltet wird
/// nichts, was nicht vorher an war.
struct EDHelpPage: View {
    @Environment(PlanStore.self) private var planStore
    @State private var askEnd = false

    var body: some View {
        HelpResourcesView()
            .safeAreaInset(edge: .bottom) {
                if Protection(plan: planStore.plan).isActive {
                    VStack(spacing: 4) {
                        Button(T("prot4.end.button")) { askEnd = true }
                            .font(.footnote.weight(.semibold))
                            .buttonStyle(.bordered).tint(Color.primary)
                        Text(T("prot4.end.d"))
                            .font(.caption2)
                            .foregroundStyle(Color.surfaceSecondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(.bar)
                }
            }
            .confirmationDialog(T("prot4.end.confirm"), isPresented: $askEnd, titleVisibility: .visible) {
                Button(T("prot4.end.confirm.yes"), role: .destructive) {
                    if let plan = planStore.plan { planStore.plan = ProtectionGate.endingProtection(plan) }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("prot4.end.confirm.d"))
            }
    }
}

extension ProtectionGate {
    /// Bewusstes Schutzende in `AD-ES`: beide Schutz-Merker aus. Andere gespeicherte Einstellungen bleiben, wie sie
    /// waren; was im Schutzfall gesperrt war, gilt danach wieder nur, wenn es vorher an war.
    static func endingProtection(_ plan: GainPlan) -> GainPlan {
        var ended = plan
        ended.lowBMI = false
        ended.edCaution = false
        return ended
    }
}

// MARK: - Sperre: nur lesen, mit Grund

/// Oben in `PL-ZIEL`, `PL-TZ` und `PL-ZB`, solange das Ziel gesperrt ist (B5): warum nur lesen, und wo die Sperre steht.
struct GoalLockNotice: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(T("prot4.lock.title"), systemImage: "lock.fill")
                .font(.subheadline.weight(.semibold))
            Text(T("prot4.lock.d"))
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            NavigationLink {
                GoalModeView()
            } label: {
                Text(T("prot4.lock.open")).font(.footnote.weight(.semibold))
            }
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Gesperrter oder unbekannter Direktlink

/// Ruhige Zeile auf Heute, wenn ein Direktlink auf ein gesperrtes oder unbekanntes Ziel zeigte (C4): kein Fehler,
/// keine gesperrte Ausgabe, nur ein Satz und „Schließen“.
struct DeepLinkNoticeRow: View {
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "info.circle")
                .foregroundStyle(Color.surfaceSecondary)
                .accessibilityHidden(true)
            Text(T("prot4.link.neutral"))
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button(T("common.close"), action: onClose)
                .font(.footnote.weight(.semibold))
                .buttonStyle(.borderless)
        }
        .padding(12)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Ruhiger Satz statt einer gesperrten Ausgabe

/// Wo ein Platz leer bliebe (V3 Nr. 3): ein ruhiger Satz mit Hilfe-Verknüpfung.
struct ProtectedPlaceholder: View {
    let text: String
    @State private var showHelp = false

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("prot4.help.link")) { showHelp = true }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.borderless)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
        }
    }
}

// MARK: - AD-WIDG Zahlen auf dem Sperrbildschirm

/// App und Daten › Widgets: Sperrbildschirm ab Werk ohne Zahlen (V4); Zahlen nur nach Wahl und nur, wenn der Zustand sie
/// erlaubt; der Schalter gilt auch für die Komplikationen der Uhr (GP-0163). In der zahlenarmen Ansicht und im Schutzfall
/// zeigt „Dein Tag“ statt Zahlen „Eintragen“; die Knöpfe „Nochmal“ und „+1 Glas“ (großes Widget, „Schnell eintragen“)
/// bleiben, aber ohne Mahlzeitnamen und ohne Gläserzahl; der Name wird dann gar nicht erst in der App-Gruppe abgelegt.
struct WidgetNumbersSection: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.lockNumbersKey) private var lockNumbers = ProtectionDefaults.lockNumbers
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    var body: some View {
        let gate: GateState = GateState.current(plan: planStore.plan)
        Section {
            if gate.numberFree {
                Text(T("prot4.widget.calm"))
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Toggle(T("prot4.widget.lock"), isOn: $lockNumbers)
            }
        } footer: {
            Text(T("prot4.widget.lock.d"))
        }
    }
}

// MARK: - FS-ESS zahlenarm: Tage statt Zahlen

/// Essverlauf in der zahlenarmen Ansicht und im Schutzfall (V3): die letzten sieben Tage als „eingetragen“,
/// „teilweise“ oder „nichts eingetragen“, ohne Zahlen, ohne „noch offen“ und ohne Ziel-Linie.
struct FoodDaysCalmCard: View {
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    private var days: [Date] {
        let calendar = Calendar.current
        let today: Date = calendar.startOfDay(for: .now)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
    }

    var body: some View {
        let logged: Set<Date> = Set(meals.map { Calendar.current.startOfDay(for: $0.date) })
        let incomplete: Set<String> = DayCompleteness.incompleteDays(DayCompleteness.load())
        VStack(alignment: .leading, spacing: 10) {
            GPSectionTitle(T("casc3.prog.food"))
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("prot4.food.calm.d")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(days, id: \.self) { day in
                        HStack {
                            Text(day.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)))
                                .font(.subheadline)
                            Spacer(minLength: 8)
                            Text(word(day, logged: logged, incomplete: incomplete))
                                .font(.subheadline)
                                .foregroundStyle(Color.surfaceSecondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }

    private func word(_ day: Date, logged: Set<Date>, incomplete: Set<String>) -> String {
        guard logged.contains(day) else { return T("prot4.food.none") }
        if incomplete.contains(DayCompleteness.dayKey(day)) { return T("prot4.food.partial") }
        return T("prot4.food.logged")
    }
}

// MARK: - FS-NAE hinter der Schutzprüfung

/// Nährstoffe (`FS-NAE`): im Schutzfall ausgeblendet, zahlenarm ohne Zahlen (V3). Sonst die Nährstoff-Übersicht.
struct GatedNutrientsPage: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    var body: some View {
        let gate: GateState = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
        let display: GateDisplay = ProtectionGate.display(.nutrients, gate)
        if display.showsNumbers {
            NutrientOverviewView()
        } else {
            ScrollView {
                ProtectedPlaceholder(text: display == .hidden ? T("prot4.nutrients.protected") : T("prot4.nutrients.calm"))
                    .padding(20)
            }
            .navigationTitle(T("prot4.nutrients.title"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
