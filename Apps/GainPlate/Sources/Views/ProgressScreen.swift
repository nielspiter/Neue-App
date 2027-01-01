import SwiftUI
import SwiftData
import Charts
import PhotoCore
import PhotoCoreHealth

/// Fortschritt (Navigationskarte Fassung 3, B4, mit dem Urteil zur Karte): wirkt es?
/// Direkt auf dem Reiter: Gewicht als Trend mit Grundlage (Hauptaktion „Gewicht eintragen“), der Wochen-Abgleich mit
/// „Grundlage ansehen“ und der Essverlauf (kcal, Eiweiß, Kohlenhydrate, Fett, Nährstoff-Übersicht). Darunter ruhig
/// gruppiert, mit Zweck-Zeile und Inhaltsangabe statt Zählern: Körper, Verbrauch und Bilanz, Bewegung und Gewohnheiten,
/// Zeiträume und Berichte, Weg und Abzeichen. Jede frühere Karte ist dort erreichbar; nichts ist entfallen.
struct ProgressScreen: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var path = NavigationPath()

    /// Zentrale Schutzprüfung (F5) für den Reiter: Essverlauf zahlenarm, Gruppen ohne gesperrte Ausgaben.
    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: GPSpace.section) {
                        PurposeHeader(text: T("casc3.prog.purpose"))
                        WeightHeaderCard()
                        // Körperumbau: Maße und Fotos gleich unter dem Gewicht (nie im Schutzfall).
                        if RecompGoal.isActive(planStore.plan) { RecompProgressCard().id("recomp") }
                        WeeklyCheckCard()
                        if ProtectionGate.showsNumbers(.foodHistory, gate) {
                            InsightsSection(metrics: [.kcal, .protein, .carbs, .fat], title: T("casc3.prog.food"),
                                            showsNutrientCard: true, showsReviewLink: false)
                                .id("food")
                        } else {
                            // Zahlenarm und Schutzfall (V3): Tage als eingetragen / teilweise, keine Zahlen, keine Ziel-Linie.
                            FoodDaysCalmCard().id("food")
                        }
                        groups.id("groups")
                    }
                    .padding(.horizontal, GPSpace.outer)
                    .padding(.top, GPSpace.tight)
                    .padding(.bottom, GPSpace.section)
                    // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite.
                    .gpReadableWidth()
                }
                .onAppear {
                    applyScreenshotState()
                    // Nur für Bildschirmfotos (`-scrollTo weekly`), wenn keine Unterseite geöffnet wird.
                    if path.isEmpty, let target = ScreenshotSupport.scrollTarget {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { reader.scrollTo(target, anchor: .top) }
                    }
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
            .progressDestinations()
        }
    }

    /// Weitere Auswertungen: wenige Gruppen, jede mit Zweck-Zeile und was drin ist.
    private var groups: some View {
        let areas: [ProgressArea] = ProgressArea.groups(for: gate)
        return VStack(alignment: .leading, spacing: GPSpace.tight) {
            GPSectionTitle(T("casc3.prog.more"))
            // Gruppierte Liste (Etappe 2): eine Fläche, Zeilen mit Trennlinien.
            VStack(spacing: 0) {
            ForEach(Array(areas.enumerated()), id: \.offset) { index, area in
                if index > 0 { GroupedDivider() }
                NavigationLink(value: area) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: GPSpace.row) {
                            VStack(alignment: .leading, spacing: 4) {
                                PurposeRow(title: area.title, purpose: area.purpose, systemImage: area.systemImage)
                                Text(area.contents)
                                    .font(GPText.caption.font)
                                    .foregroundStyle(Color.surfaceSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.leading, 38)
                            }
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .padding(.horizontal, GPSpace.outer)
                    .padding(.vertical, GPSpace.row)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            }
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
        }
    }

    /// Nur Bildschirmfotos: gleich die passende Unterseite öffnen (`-progressArea`, `-openInsight`, `-openNutrients`,
    /// `-openReview`, `-showWeighIns`). Im Schutzfall nur erlaubte Einblicke.
    private func applyScreenshotState() {
        guard path.isEmpty else { return }
        var next = NavigationPath()
        if let area = ScreenshotSupport.progressArea {
            next.append(area)
        } else if ScreenshotSupport.showsWeighIns {
            next.append(ProgressArea.weight)
        } else if ScreenshotSupport.opensReview {
            next.append(ProgressArea.review)
        }
        if let metric = ScreenshotSupport.openInsight,
           Protection.insightMetrics(plan: planStore.plan).contains(metric) {
            next.append(metric)
        } else if ScreenshotSupport.opensNutrients {
            next.append(ProgressPage.nutrients)
            if let key = ScreenshotSupport.openNutrient, NutrientCatalog.spec(key) != nil,
               ProtectionGate.display(.nutrients, gate).showsNumbers {
                next.append(NutrientKeyItem(id: key))
            }
        } else if ScreenshotSupport.opensReview {
            next.append(ProgressPage.yearReview)
        }
        if !next.isEmpty { path = next }
    }
}

/// Gewicht eintragen, auch für einen früheren Tag; mit `entry` eine vorhandene Wiegung berichtigen oder löschen (G-21).
struct WeightEntrySheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges

    @State private var kg: Double
    @State private var date = Date()
    /// Vorhandene Wiegung, die berichtigt wird; `nil` = neue Wiegung.
    private let entry: WeightEntry?
    /// Ergebnis des Health-Abrufs: Stand des übernommenen Werts oder ein Hinweis, dass nichts kam.
    @State private var healthNote: String?
    @State private var readingHealth = false
    /// Nach dem Speichern (F-A 4): Datum der gespeicherten Wiegung; dann immer „Im Wochen-Abgleich ansehen“.
    @State private var savedDate: Date?
    @State private var showBasis = false
    /// GP-0128 (D290): Stufe 2: Speichern hat nicht geklappt; die Eingaben bleiben, die Karte bietet „Nochmal“.
    @State private var saveFailed = false
    /// GP-0355 (H29): Foto, das mit dieser Wiegung als Fortschrittsfoto gespeichert wird (freiwillig).
    @State private var photoJPEG: Data?

    init(initial: Double, entry: WeightEntry? = nil) {
        self.entry = entry
        if let entry {
            _kg = State(initialValue: (entry.kg * 10).rounded() / 10)
            _date = State(initialValue: entry.date)
        } else {
            // GP-0083 (D253): Stufe 2 belegt mit dem letzten Wert auf 0,1 vor, sonst wie bisher auf 0,5.
            _kg = State(initialValue: Z2WeightEntry.isOn() ? Z2WeightEntry.startKg(last: initial) : (initial * 2).rounded() / 2)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let savedDate {
                    savedView(savedDate)
                } else if Z2ProgressTen.isOn() {
                    // GP-0355 (H29): Rädchen und Foto brauchen mehr Höhe; so bleibt „Sichern“ auch im halben Blatt erreichbar.
                    ScrollView { editor }
                } else {
                    editor
                }
            }
            .navigationTitle(entry == nil ? T("weight.add") : T("weight.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if savedDate == nil { Button(T("common.cancel")) { dismiss() } }
                }
            }
            .navigationDestination(isPresented: $showBasis) {
                WeeklyBasisScreen(highlight: savedDate)
            }
        }
        .presentationDetents([.medium, .large])
        // GP-0083 (D253): Stufe 2 zeigt die eine Rückgängig-Leiste auch in diesem Blatt; sonst unverändert.
        .undoBarInSheet()
        // Paket P7 (Nr. 37): auf dem iPad ein kompaktes Formular in der Mitte statt einer großen Seite.
        .gpFormSheet()
        // Deckende, ruhige Lesefläche (Gegenlesen Aufgaben-2, Bilder 20a/20c): nichts scheint durch.
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
        .onAppear {
            applyTaskScreenshot()
            // Nur für Bildschirmfotos (`-weighSaved YES`, `-weighBasis YES`): Zustand nach dem Speichern.
            guard ScreenshotSupport.showsWeighSaved, savedDate == nil else { return }
            savedDate = Date()
            if ScreenshotSupport.opensWeighSavedBasis { showBasis = true }
        }
    }

    /// Nur Bildschirmfotos (Aufgabe c, `-taskShot c-edit|c-saved|c-basis`): vorgestern gewählt, danach dieselbe Wiegung
    /// wirklich gespeichert und in der Grundlage markiert.
    private func applyTaskScreenshot() {
        guard entry == nil, savedDate == nil, let shot = ScreenshotSupport.taskShot, shot.hasPrefix("c-") else { return }
        // `c-outside` (Bild 24i): eine Wiegung außerhalb des Prüfzeitraums, mit Datum und Grund in der Grundlage.
        let target: Date = shot == "c-outside" ? TaskDays.outsideWeighDay(now: .now) : TaskShots.weighDate
        date = target
        kg = TaskShots.weighKg
        guard shot != "c-edit" else { return }
        let all: [WeightEntry] = (try? context.fetch(FetchDescriptor<WeightEntry>())) ?? []
        if !all.contains(where: { abs($0.date.timeIntervalSince(target)) < 1 }) {
            EntryService(context: context).addWeight(date: target, kg: TaskShots.weighKg)
        }
        savedDate = target
        if shot == "c-basis" || shot == "c-outside" { showBasis = true }
    }

    /// Ausgang von `FS-WIEG`: gespeichert, Trend und Abgleich neu gerechnet. Weiter immer „Im Wochen-Abgleich ansehen“
    /// (`FS-ABG-GR` mit dieser Wiegung markiert, auch außerhalb der Prüfwoche); „Fertig“ führt zurück.
    private func savedView(_ date: Date) -> some View {
        VStack(spacing: 18) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color.surfaceSecondary)
                .accessibilityHidden(true)
            Text(T("prot4.weigh.saved", date.shown(date: .abbreviated, time: .omitted)))
                .font(GPText.section.font)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("prot4.weigh.saved.d"))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                showBasis = true
            } label: {
                Text(T("prot4.weigh.toBasis")).frame(maxWidth: .infinity)
            }
            .surfacePrimaryButton()
            Button(T("prot4.weigh.done")) { dismiss() }
                .font(GPText.section.font)
                .frame(minHeight: 44)
            Spacer()
        }
        .padding(24)
    }

    private var editor: some View {
            VStack(spacing: 24) {
                if Z2WeightEntry.isOn() && Z2ProgressTen.isOn() {
                    // GP-0355 Stufe 3 (H29): Rädchen mit kg/lb-Umschalter (Fortschritt ab Werk der Testversion).
                    Z2WeightWheel(kg: $kg)
                } else if Z2WeightEntry.isOn() {
                    // GP-0083 (D253): Stufe 2: großes Feld mit −/+ 0,1.
                    Z2WeightField(kg: $kg)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Units.massNumber(kg))
                            .font(.system(size: 60, weight: .bold, design: theme.fontDesign))
                            .monospacedDigit()
                            .contentTransition(.numericText(value: kg))
                        Text(Units.massSymbol).font(theme.font(.title2, weight: .semibold)).foregroundStyle(Color.surfaceSecondary)
                    }
                    HStack(spacing: 18) {
                        stepper("minus", -0.1)
                        Slider(value: $kg, in: 35...200, step: 0.1).tint(Color.primary)
                        stepper("plus", 0.1)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    DatePicker(T("weight.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                    // Wochentag und „vorgestern“ direkt am Datum (Urteil Aufgaben-1, Aufgabe c).
                    Text(TaskDays.chosenText(date))
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // GP-0355 (H29): Foto zur Wiegung, freiwillig, nur bei einer neuen Wiegung und nie im Schutzfall.
                if entry == nil, Z2ProgressTen.isOn(), ProtectionGate.shows(.bodyPhotos, GateState.current(plan: planStore.plan)) {
                    Z2WeightPhotoField(jpeg: $photoJPEG)
                }
                if HealthReader.isAvailable { healthButton }
                Text(T("weight.hint")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary).multilineTextAlignment(.center)
                Spacer()
                if saveFailed { Z2SaveFailedCard { saveWeight() } }
                Button(T("common.save")) { saveWeight() }
                .surfacePrimaryButton()
                if let entry {
                    Button(T("common.delete"), role: .destructive) {
                        EntryService(context: context).removeAndSave(entry)
                        Haptics.success()
                        dismiss()
                    }
                    .font(GPText.section.font)
                    .frame(minHeight: 44)
                }
            }
            .padding(24)
    }

    private func saveWeight() {
        let stored: Date = date
        if Z2WeightEntry.isOn() {
            // GP-0083 (D253): Stufe 2: Rückgängig über die eine Leiste. GP-0128 (D290): Fehler zeigt eine ehrliche Karte.
            let value = Z2WeightEntry.storedKg(kg: kg)
            let state = Z2WeightEntry.commit(existing: entry, date: stored, kg: value, in: context)
            Z2Motion.change { saveFailed = state == .failed }
            guard state == .saved else { return }
        } else {
            let value = (kg * 10).rounded() / 10
            EntryService(context: context).saveWeight(existing: entry, date: stored, kg: value)
        }
        // GP-0355 (H29): Gewicht und Foto zusammen; das Foto bekommt das Datum der Wiegung und bleibt auf dem iPhone.
        if entry == nil, let jpeg = photoJPEG {
            if !Z2WeightPhoto.attach(jpeg, date: stored, in: context) {
                // Die Wiegung ist gesichert, das Foto nicht: sagen und noch einmal versuchen lassen.
                Self.retryPhoto(jpeg, date: stored, in: context)
            }
            photoJPEG = nil
        }
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        withAnimation(.snappy) { savedDate = stored }
    }

    private static func retryPhoto(_ jpeg: Data, date: Date, in context: ModelContext) {
        SaveTrouble.tell(bodyKey: "photos.failed") {
            if !Z2WeightPhoto.attach(jpeg, date: date, in: context) { retryPhoto(jpeg, date: date, in: context) }
        }
    }

    /// Letztes Gewicht aus Apple Health übernehmen (nur lesen, nur auf Tippen). Der Wert landet wie ein
    /// selbst eingetragener nur im Verlauf auf dem iPhone und wird nirgends hin gesendet.
    private var healthButton: some View {
        VStack(spacing: 6) {
            Button {
                Task { await readFromHealth() }
            } label: {
                Label(T("weight.health"), systemImage: "heart.text.square")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered).tint(Color.primary)
            .disabled(readingHealth)
            if let healthNote {
                Text(healthNote).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary).multilineTextAlignment(.center)
            }
        }
    }

    private func readFromHealth() async {
        readingHealth = true
        defer { readingHealth = false }
        guard let reading = await HealthReader.latestBodyMass(), (35...200).contains(reading.value) else {
            healthNote = T("weight.health.none")
            return
        }
        withAnimation(.snappy) { kg = (reading.value * 10).rounded() / 10 }
        date = min(reading.date, Date())
        healthNote = T("weight.health.taken", reading.date.shown(date: .abbreviated, time: .omitted))
        Haptics.success()
    }

    private func stepper(_ symbol: String, _ delta: Double) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.snappy) { kg = min(max(kg + delta, 35), 200) }
        } label: {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .frame(width: 46, height: 46)
                .background(Color(uiColor: .tertiarySystemFill), in: Circle())
                .foregroundStyle(.primary)
        }
        .buttonRepeatBehavior(.enabled)
    }
}

/// „Wie funktioniert der Abgleich?“: vier einfache Sätze, nur ohne Schutzfall erreichbar.
struct WeeklyCheckExplainer: View {
    @Environment(\.dismiss) private var dismiss

    private var steps: [String] { [T("weekly.how.1"), T("weekly.how.2"), T("weekly.how.3"), T("weekly.how.4")] }

    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(steps.enumerated()), id: \.offset) { item in
                    Label {
                        Text(item.element)
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "\(item.offset + 1).circle.fill")
                    }
                }
            }
            .navigationTitle(T("weekly.how"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("weekly.how.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        // Deckende, ruhige Lesefläche (Gegenlesen Aufgaben-2, Bilder 20a/20c): nichts scheint durch.
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
    }
}
