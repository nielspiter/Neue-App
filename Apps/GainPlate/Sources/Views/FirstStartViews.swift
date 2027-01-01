import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

// Navigationskarte Fassung 4.1, Teil F Schritt 9: Willkommen (`S-START`), der eine Import (`AD-SICH-EIN`),
// das Datenblatt nach A 9 (`AD-DATEN`) und die Meldung „Eingelesen: Tagebuch bis …“ auf Heute.

// MARK: - Willkommen (`S-START`)

/// Steht vor dem Fragebogen des Kerns, ohne den Kern zu ändern: Solange der Kern beim Fragebogen steht, niemand ihn
/// begonnen hat und noch nichts gewählt ist, zeigt GainPlate „Willkommen“ mit „Neu starten“ und
/// „Vorhandene Sicherung einlesen“. Danach erscheint der Kern wie bisher.
struct FirstStartGate<Content: View>: View {
    @AppStorage(FirstStart.coreStageKey) private var stage = 0
    @AppStorage(FirstStart.chosenKey) private var chosen = false
    /// GP-0133 (Nr. 3): Seite „Vorname“ nach „Neu starten“ gezeigt (nur Stufe 2).
    @AppStorage(Z2StartName.askedKey) private var nameAsked = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        let index: Int = UserDefaults.standard.integer(forKey: FirstStart.coreIndexKey)
        let shotRun: Bool = UserDefaults.standard.string(forKey: "shotStage") != nil
        let welcome: Bool = FirstStart.showsWelcome(stage: stage, chosen: chosen, onboardingIndex: index,
                                                    forced: ScreenshotSupport.showsWelcome, screenshotRun: shotRun)
        if welcome {
            WelcomeStartView(onNewStart: {
                withAnimation(.easeInOut) { chosen = true }
            })
            .transition(.opacity)
        } else if Z2StartName.inFirstStart(on: Z2Start.isOn(), stage: stage, chosen: chosen, asked: nameAsked,
                                    onboardingIndex: index, screenshotRun: shotRun) {
            Z2StartNameView(onDone: {
                Z2Motion.change { nameAsked = true }
            })
        } else {
            content()
        }
    }
}

/// `S-START` Willkommen: „Neu starten“ → Fragebogen; „Vorhandene Sicherung einlesen“ → `AD-SICH-EIN` (Modus erster Start).
struct WelcomeStartView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    let onNewStart: () -> Void
    @State private var showRestore = false
    @State private var showDataSheet = false
    @Environment(\.dynamicTypeSize) private var typeSize

    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 36
    /// Gemessene Höhen der Texte über und unter dem Teller (`Z2WelcomeFit`).
    @State private var headHeight: CGFloat = 34
    @State private var titleHeight: CGFloat = 148
    @State private var detailsHeight: CGFloat = 120
    /// Alles passt auf die Seite: dann rollt nichts unter dem Fuß durch und er braucht keine Linie.
    @State private var showsAll = true
    private static let gap: CGFloat = 16
    private static let edge: CGFloat = 12
    /// Neue Gestaltung: Unten endet die Seite mit der leeren Tippfläche des Datenschutz-Verweises; der Rand darunter kommt dem Teller zugute.
    private var bottomEdge: CGFloat { isBold ? 0 : Self.edge }
    @AppStorage(LookVariant.defaultsKey) private var lookVariant = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.isBold(lookVariant) }

    private func fit(_ area: CGSize) -> Z2WelcomeFit {
        Z2WelcomeFit.make(room: area.height - Self.edge - bottomEdge, texts: headHeight + titleHeight + 2 * Self.gap,
                          details: detailsHeight + Self.gap, width: area.width - 40,
                          largest: isBold ? Z2WelcomeFit.boldLargest : Z2WelcomeFit.largest)
    }

    var body: some View {
        GeometryReader { area in
            let page: Z2WelcomeFit = fit(area.size)
            ScrollView {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: Self.gap) {
                        brandRow
                        demo(side: nil)
                        titleTexts
                        // GP-0388: Bei Bedienungshilfen-Größen steht nur der Hauptknopf fest unten; der Rest rollt mit.
                        startChoices.padding(.horizontal, 20)
                        details
                    }
                    .padding(.vertical, Self.edge)
                } else {
                    VStack(alignment: .leading, spacing: Self.gap) {
                        VStack(alignment: .leading, spacing: Self.gap) {
                            brandRow.z2OnHeight { headHeight = $0 }
                            demo(side: page.side)
                            titleTexts.z2OnHeight { titleHeight = $0 }
                        }
                        // Passt nicht alles, endet die erste Seite mit Abstand unter dem Satz, nie mitten in einer Zeile.
                        .frame(minHeight: page.showsAll ? nil : area.size.height - Self.edge, alignment: .top)
                        details.z2OnHeight { detailsHeight = $0 }
                    }
                    .padding(.top, Self.edge)
                    .padding(.bottom, bottomEdge)
                }
            }
            .scrollIndicatorsFlash(onAppear: true)
            .onChange(of: page.showsAll, initial: true) { _, new in showsAll = new }
        }
        .surfaceStatusBarCover()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if typeSize.isAccessibilitySize {
                // Wächst mit, ohne auf kleinen iPhones den Text zu verdecken.
                newStartButton.dynamicTypeSize(...DynamicTypeSize.accessibility1).surfaceFooter()
            } else {
                startButtons.surfaceFooter(showsLine: !showsAll)
            }
        }
        .screenBackground()
        .sheet(isPresented: $showRestore) {
            BackupImportFlow(mode: .firstStart)
        }
        .sheet(isPresented: $showDataSheet) {
            NavigationStack {
                DataSheetView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("common.close")) { showDataSheet = false }
                        }
                    }
            }
        }
        .onAppear {
            // Nur Bildschirmfotos (Aufgabe e, `-taskShot e-empty`): zweites, leeres iPhone.
            if ScreenshotSupport.emptiesDevice { TaskShots.emptyDevice(context: context, planStore: planStore) }
            // Nur Bildschirmfotos: `-shotRestore pick|preview` öffnet gleich den Import.
            if ScreenshotSupport.restoreShot != nil { showRestore = true }
        }
    }

    private var brandRow: some View {
        HStack(spacing: 10) {
            Z2AppMark(side: 34)
            Text(AppName.display)
                .font(.title3.weight(.semibold))
                .foregroundColor(SurfaceStyle.current.primaryText.color)
        }
        .padding(.horizontal, 20)
        .accessibilityElement(children: .combine)
    }

    /// D234: ruhige Vorführung, nur neue Oberfläche und Stufe 2.
    @ViewBuilder private func demo(side: CGFloat?) -> some View {
        if WelcomeDemo.isOn(defaults: .standard) { WelcomeDemoView(fittedSide: side) }
    }

    private var titleTexts: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("own4.start.title"))
                .font(.system(size: titleSize, weight: .semibold))
                .foregroundColor(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                // Zwei gleich lange Zeilen statt eines einzelnen letzten Worts.
                .frame(maxWidth: typeSize > .large ? .infinity : 300, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            Text(T("own4.start.purpose"))
                .font(.body)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(GainPrivacy.sentence)
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                showDataSheet = true
            } label: {
                Text(T("own4.page.dataSheet"))
                    .font(.footnote.weight(.semibold))
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .tint(theme.accent)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Hauptknopf, Sicherung und ein Satz zu dem, was kostet und was nicht.
    private var startButtons: some View {
        VStack(spacing: 6) {
            newStartButton
            startChoices
        }
    }

    private var newStartButton: some View {
        Button(T("own4.start.new"), action: onNewStart)
            .surfacePrimaryButton()
    }

    private var startChoices: some View {
        VStack(spacing: 6) {
            Button {
                showRestore = true
            } label: {
                Text(T("own4.start.restore"))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("own4.start.restore.d"))
            Text(T("gp374.welcome.price"))
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Der eine Import (`AD-SICH-EIN`)

/// Datei wählen → entsperren → Vorschau (Zeitraum, Einträge, Wiegungen, eigene Gerichte, Ziel) → „Wiederherstellen“
/// bzw. bei vorhandenen Daten „Ersetzen“ oder „Abbrechen“. Fehler (Datei ungültig, falscher Schlüssel) zeigen eine
/// Meldung, nichts wird geändert. Abbrechen geht in jedem Schritt ohne Verlust. Die Schutzprüfung gilt vor der ersten
/// Anzeige: aus dem jetzigen Zustand und dem Plan in der Sicherung zusammen (`BackupPreview.gate`).
struct BackupImportFlow: View {
    let mode: BackupImportMode

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    @State private var showImporter = false
    @State private var file: Data?
    @State private var password = ""
    @State private var payload: BackupPayload?
    @State private var error: String?
    @State private var confirmReplace = false
    @State private var done = false
    @State private var restoringPurchases = false
    @State private var purchasesNote: String?

    private var gate: GateState { GateState.current(plan: planStore.plan) }

    /// Liegt auf diesem iPhone schon etwas, das ersetzt würde?
    private var hasExistingData: Bool {
        let meals: Int = (try? context.fetchCount(FetchDescriptor<Meal>())) ?? 0
        let weights: Int = (try? context.fetchCount(FetchDescriptor<WeightEntry>())) ?? 0
        return meals > 0 || weights > 0 || planStore.plan != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                if done {
                    doneSections
                } else if let payload {
                    previewSections(payload)
                } else if file != nil {
                    unlockSection
                } else {
                    pickSection
                }
            }
            .navigationTitle(T("own4.page.restore"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !done {
                    ToolbarItem(placement: .cancellationAction) {
                        // Abbrechen ohne Verlust: bis „Wiederherstellen“ wurde nichts geschrieben.
                        Button(T("bk9.cancel")) { dismiss() }
                    }
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.gainplateBackup, .data]) { result in
                pick(result)
            }
            .confirmationDialog(T("own4.restore.replace"), isPresented: $confirmReplace, titleVisibility: .visible) {
                Button(T("own4.restore.replace"), role: .destructive) { restore() }
                Button(T("bk9.cancel"), role: .cancel) {}
            } message: {
                Text(T("bk9.replace.confirm"))
            }
            .onAppear(perform: applyScreenshotState)
        }
    }

    // MARK: Schritte

    private var pickSection: some View {
        Section {
            Text(T(mode == .firstStart ? "own4.restore.purpose.first" : "own4.restore.purpose.running"))
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                error = nil
                showImporter = true
            } label: {
                Label(T("own4.restore.pick"), systemImage: "doc")
            }
            if let error {
                Label(error, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } footer: {
            Text(T("own4.restore.pick.d"))
        }
    }

    private var unlockSection: some View {
        Section {
            SecureField(T("bk9.password"), text: $password)
                .textContentType(.password)
            Button(T("own4.restore.unlock")) { unlock() }
                .disabled(password.isEmpty)
            if let error {
                Label(error, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("own4.restore.other")) {
                file = nil
                password = ""
                error = nil
            }
            .font(.footnote)
        } header: {
            Text(T("own4.restore.unlock.title"))
        } footer: {
            Text(T("own4.restore.unlock.d"))
        }
    }

    @ViewBuilder
    private func previewSections(_ payload: BackupPayload) -> some View {
        let preview: BackupPreview = BackupPreview.make(payload, current: gate)
        let existingData: Bool = hasExistingData
        Section {
            ForEach(Array(preview.lines.enumerated()), id: \.offset) { _, line in
                LabeledContent(line.title, value: line.value)
            }
        } header: {
            Text(T("bk9.summary.title", preview.created.shown(date: .abbreviated, time: .shortened)))
        } footer: {
            // Schutz vor der ersten Anzeige (V3 Nr. 4): nur Mengen; eingelesene Einstellungen werden gefiltert.
            if preview.protection {
                Text(T("prot4.import.protected"))
            } else {
                Text(T("own4.restore.preview.d"))
            }
        }
        // Ein Abbruchweg: „Abbrechen“ oben. Bei vorhandenen Daten steht die Warnung vor „Ersetzen“, nicht darunter
        // (Urteil Aufgaben-1, Bild 14j).
        if existingData {
            Section {
                Label(T("astra1.restore.warning"), systemImage: "exclamationmark.triangle")
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("own4.restore.replace"), role: .destructive) { confirmReplace = true }
                    .font(.body.weight(.semibold))
            } footer: {
                Text(T("own4.restore.existing"))
            }
        } else {
            Section {
                Button(T("own4.restore.apply")) { restore() }
                    .font(.body.weight(.semibold))
            } footer: {
                Text(T("own4.restore.apply.d"))
            }
        }
        Section {
            Text(T("own4.restore.purchases"))
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        if let error {
            Section {
                Label(error, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var doneSections: some View {
        let finished: Bool = UserDefaults.standard.bool(forKey: RestoreNotice.doneKey)
        let lastDay: Double = UserDefaults.standard.double(forKey: RestoreNotice.storageKey)
        Section {
            Label(RestoreNotice.text(done: finished, lastDay: lastDay) ?? T("own4.restore.notice.empty"),
                  systemImage: "checkmark.circle")
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("own4.restore.toToday")) {
                TabRouter.shared.requestedTab = "today"
                dismiss()
            }
            .font(.body.weight(.semibold))
        } footer: {
            Text(T("own4.restore.done.d"))
        }
        Section {
            Text(T("own4.restore.purchases"))
                .font(.footnote)
                .fixedSize(horizontal: false, vertical: true)
            // Kein Kaufhinweis im Schutzfall (V3); „Käufe wiederherstellen“ bleibt dort unter Abo.
            if ProtectionGate.shows(.purchaseHints, gate) {
                Button(restoringPurchases ? T("own4.restore.purchases.busy") : T("own4.restore.purchases.button")) {
                    restorePurchases()
                }
                .disabled(restoringPurchases)
            }
            if let purchasesNote {
                Text(purchasesNote).font(.footnote).foregroundStyle(Color.surfaceSecondary)
            }
        }
    }

    // MARK: Aktionen

    private func pick(_ result: Result<URL, Error>) {
        error = nil
        guard case .success(let url) = result else {
            error = T("bk9.error.read")
            return
        }
        let scoped: Bool = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            error = T("bk9.error.read")
            return
        }
        // Schon vor dem Passwort erkennen, ob es überhaupt eine GainPlate-Sicherung ist.
        guard data.count > BackupCrypto.headerLength, data.prefix(BackupCrypto.magic.count) == BackupCrypto.magic else {
            error = BackupError.notABackup.message
            return
        }
        file = data
        password = ""
    }

    private func unlock() {
        guard let file else { return }
        error = nil
        do {
            payload = try BackupArchive.read(file, password: password)
        } catch let failure as BackupError {
            error = failure.message
        } catch {
            self.error = BackupError.damaged.message
        }
    }

    private func restore() {
        guard let payload else { return }
        let preview: BackupPreview = BackupPreview.make(payload, current: gate)
        // N7: Das Einlesen ersetzt auch die Gesundheits-Angabe; „trifft zu“ von diesem iPhone bleibt.
        let healthBefore: String? = HealthAnswer.current()
        // Offenes „Rückgängig“ gehört zu den alten Einträgen, die gleich ersetzt werden.
        UndoBar.shared.commitPending()
        MealUndo.shared.pending = nil
        do {
            try BackupArchive.restore(payload, into: context)
        } catch {
            // Zurückgerollt: auf diesem iPhone hat sich nichts geändert.
            self.error = ((error as? BackupError) ?? .damaged).message
            return
        }
        RestoreNotice.save(lastDay: preview.lastDay)
        // Paket P9 (G-A12): Zielgewicht der Sicherung gegen die letzte eingelesene Wiegung prüfen.
        let newest = FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\WeightEntry.date, order: .reverse)])
        let latestKg: Double? = (try? context.fetch(newest))?.first?.kg
        planStore.reloadFromStorage(currentKg: latestKg)
        HealthAnswer.reconcile(planStore: planStore, earlier: healthBefore)
        // Willkommen ist erledigt; mit Plan geht es direkt in die App (Heute), sonst weiter mit dem Fragebogen.
        UserDefaults.standard.set(true, forKey: FirstStart.chosenKey)
        if planStore.plan != nil {
            UserDefaults.standard.set(FirstStart.coreStageDone, forKey: FirstStart.coreStageKey)
        }
        // Eingelesene Einstellungen gelten erst nach der Schutzprüfung (Bilanz, Abzeichen, Wiege-Erinnerung).
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        let plan: GainPlan? = planStore.plan
        // Hatte dieses iPhone Essens-Erinnerungen und die Sicherung nicht, kämen sie sonst weiter, obwohl der Schalter aus ist.
        Reminders.cancel(MealReminders.ids + MealReminders.afterPauseMealIDs)
        Task { await MealReminders.refresh(plan: plan) }
        Haptics.success()
        if mode == .firstStart {
            TabRouter.shared.requestedTab = "today"
        }
        done = true
    }

    private func restorePurchases() {
        restoringPurchases = true
        Task { @MainActor in
            let outcome: Purchases.RestoreOutcome = await core.purchases.restorePurchases()
            restoringPurchases = false
            purchasesNote = Z2RestoreNote.key(outcome).map { T($0) }
        }
    }

    /// Nur Bildschirmfotos (Aufgabe e): `-shotRestore preview` zeigt die Vorschau mit Beispieldaten, `done` den Erfolg.
    private func applyScreenshotState() {
        guard let shot = ScreenshotSupport.restoreShot, payload == nil, !done else { return }
        switch shot {
        case "preview":
            file = Data(BackupCrypto.magic)
            payload = BackupPayload.screenshotSample()
        case "done":
            RestoreNotice.save(lastDay: Calendar.app.date(byAdding: .day, value: -1, to: .now))
            done = true
        default:
            break
        }
    }
}

extension BackupPayload {
    /// Beispiel für Bildschirmfotos: drei Wochen Tagebuch, einige Wiegungen, eigene Gerichte und der Plan, ohne echte
    /// Daten. Dieselbe Sicherung wird in Aufgabe e auch eingelesen (`TaskShots.restoreSample`).
    static func screenshotSample(now: Date = .now) -> BackupPayload {
        TaskShots.samplePayload(now: now)
    }
}

// MARK: - Meldung auf Heute

/// „Eingelesen: Tagebuch bis …“ nach dem Import (C0 `S-START`), mit dem Hinweis auf „Käufe wiederherstellen“.
struct RestoreNoticeRow: View {
    @AppStorage(RestoreNotice.doneKey) private var done = false
    @AppStorage(RestoreNotice.storageKey) private var lastDay: Double = 0

    var body: some View {
        if let text = RestoreNotice.text(done: done, lastDay: lastDay) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(text).font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("own4.restore.purchases"))
                        .font(.caption)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Button(T("common.close")) { RestoreNotice.clear() }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.borderless)
            }
            .padding(12)
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

// MARK: - Datenblatt (`AD-DATEN`, E-42, Wortlaut nach A 9)

struct DataSheetView: View {
    /// Die vier Wege nach außen (A 9), jeder nur auf deine Handlung.
    private let routes: [String] = ["photo", "search", "health", "share"]

    var body: some View {
        SimpleSettingsPage(page: .dataSheet) {
            Section {
                Text(T("own4.data.intro"))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(routes, id: \.self) { route in
                Section {
                    Text(T("own4.data.\(route).d"))
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                } header: {
                    Text(T("own4.data.\(route)"))
                }
            }
            Section {
                Text(T("own4.data.account"))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            } footer: {
                Text(GainPrivacy.steps)
            }
        }
    }
}

extension ScreenshotSupport {
    /// `-shotWelcome YES` (mit `-shotStage 0`): Willkommen statt Fragebogen (Bild 14i).
    nonisolated static var showsWelcome: Bool { UserDefaults.standard.bool(forKey: "shotWelcome") }
    /// `-shotRestore preview|done`: der Import gleich mit Vorschau bzw. Erfolg (Bilder 14j, 14k, Aufgabe e).
    nonisolated static var restoreShot: String? { UserDefaults.standard.string(forKey: "shotRestore") }
}
