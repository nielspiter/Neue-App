import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Mappe: alle korrigierten Arbeiten, nach Fach sortiert.
struct FolderView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    @State private var learnerFilter: Learner?
    /// Nur für Bildschirmfotos (`-shotDetail YES`): neueste Arbeit gleich öffnen.
    @State private var shotDetail: Correction?
    let onScan: () -> Void

    private var shown: [Correction] {
        guard let learnerFilter = Learner.effectiveFilter(learnerFilter, count: learnerCount) else { return corrections }
        return corrections.filter { $0.learner == learnerFilter }
    }

    private var subjects: [Subject] {
        Subject.allCases.filter { subject in shown.contains { $0.subject == subject } }
    }

    var body: some View {
        NavigationStack {
            Group {
                if corrections.isEmpty {
                    EmptyStateView(systemImage: "folder", title: T("folder.empty.title"), message: T("folder.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    List {
                        // Alle offenen Lesungen gesammelt oben, damit man sie nach mehreren Arbeiten am Stück abarbeitet.
                        let open = shown.filter { !$0.isSettled }
                        if !open.isEmpty {
                            Section {
                                ForEach(open) { correction in
                                    NavigationLink { CorrectionDetailView(correction: correction) } label: {
                                        CorrectionRow(correction: correction, showLearner: learnerCount > 1)
                                    }
                                }
                            } header: {
                                Label(T("folder.open", open.count), systemImage: "questionmark.circle")
                                    .font(.system(.footnote, weight: .semibold))
                                    .foregroundStyle(Color.coralText)
                            }
                        }
                        ForEach(subjects, id: \.self) { subject in
                            Section {
                                ForEach(shown.filter { $0.subject == subject }) { correction in
                                    NavigationLink { CorrectionDetailView(correction: correction) } label: {
                                        CorrectionRow(correction: correction, showLearner: learnerCount > 1)
                                    }
                                }
                                .onDelete { offsets in
                                    let items = shown.filter { $0.subject == subject }
                                    // Erinnerung zur gelöschten Arbeit abbestellen (Rotstift-P6).
                                    FollowUp.delete(offsets.map { items[$0] }, in: context)
                                }
                            } header: {
                                Label(subject.title, systemImage: subject.symbol)
                                    .font(.system(.footnote, weight: .semibold))
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.folder"))
            // Kein schwebender Foto-Knopf über Listen und Einstellungen (verdeckt sonst Inhalt).
            .hidesShellScanButton()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onScan) { Image(systemName: "camera.fill") }
                        .accessibilityLabel(T("scan.button"))
                }
            }
            .toolbar {
                if learnerCount > 1 {
                    ToolbarItem(placement: .topBarTrailing) { LearnerFilterMenu(selection: $learnerFilter) }
                }
            }
            .navigationDestination(item: $shotDetail) { CorrectionDetailView(correction: $0) }
            .onAppear {
                guard ScreenshotSupport.opensDetail, shotDetail == nil else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shotDetail = corrections.first }
            }
        }
    }
}

/// Zeile einer Arbeit in der Mappe.
struct CorrectionRow: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let correction: Correction
    var showLearner = false

    /// Ab den Bedienungshilfe-Schriftgrößen alles untereinander über die volle Breite (Rotstift-D2).
    private var large: Bool { typeSize >= .accessibility1 }

    var body: some View {
        HStack(spacing: 12) {
            // Ergebnis als Ring statt grauem Mini-Foto (Rotstift-D4).
            if !large { ScoreRing(correction: correction, size: 38) }
            VStack(alignment: .leading, spacing: 3) {
                Text((correction.topic.isEmpty ? correction.subject.title : correction.topic).keepingSlashTogether)
                    .font(theme.font(.headline, weight: .semibold)).lineLimit(large ? nil : 2)
                    .fixedSize(horizontal: false, vertical: true)
                let meta = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 6))
                meta {
                    if showLearner {
                        Image(systemName: correction.learner.symbol).foregroundStyle(theme.accentSecondary)
                    }
                    Text(correction.createdAt.shortDay)
                    if !large { Text("·") }
                    // Zeichen dicht am Wort statt Label-Abstand (Rotstift-D21), Meta-Zeile nie umbrochen.
                    if FollowUp.isComplete(correction) {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                            Text(T("row.done"))
                        }
                        .foregroundStyle(Color.verdictRight)
                    } else {
                        Text(T("row.open"))
                    }
                }
                .font(.system(.caption))
                .foregroundStyle(Color.subtleText)
                .lineLimit(large ? nil : 1)
                if correction.excludedTasks > 0 {
                    Text(correction.excludedTasks == 1 ? T("excluded.one") : T("excluded.many", correction.excludedTasks))
                        .font(.system(.caption))
                        .foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if large { trailingText }
            }
            Spacer(minLength: 4)
            if !large { trailingText }
        }
        .accessibilityElement(children: .combine)
    }

    /// Punkte rechts (die Note steht im Ring), solange offen „offen“.
    private var trailingLabel: String {
        if !correction.isSettled { return T("state.open.read") }
        if !correction.countsForProgress { return T("row.hints") }
        return T("task.points", correction.pointsAwarded.points, correction.pointsMax.points)
    }

    private var trailingText: some View {
        Text(trailingLabel)
            .font(.system(.caption, weight: .semibold)).monospacedDigit()
            .foregroundStyle(correction.isSettled ? Color.subtleText : Color.coralText)
    }
}

/// Auswahl des Lernprofils (Tier-Symbole, keine Namen).
struct LearnerFilterMenu: View {
    @Binding var selection: Learner?

    var body: some View {
        Menu {
            Picker(T("learner.filter"), selection: $selection) {
                Text(T("learner.all")).tag(Learner?.none)
                ForEach(Learner.active) { learner in
                    Label(learner.title, systemImage: learner.symbol).tag(Learner?.some(learner))
                }
            }
        } label: {
            Image(systemName: selection?.symbol ?? "person.2.fill")
        }
        .accessibilityLabel(T("learner.filter"))
    }
}

/// Lernstand: Verlauf der Ergebnisse, Fächer, häufigste Fehlerarten, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Query(sort: \Correction.createdAt) private var corrections: [Correction]
    @State private var learnerFilter: Learner?
    @State private var showCollection = ["collection", "sheet"].contains(ScreenshotSupport.open ?? "")
    @State private var collectionSubject: Subject?
    let onScan: () -> Void

    @State private var subjectFilter: Subject?
    // Notenschlüssel beobachten: Die gestrichelte Linie folgt einer Änderung im Profil sofort.
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(GradingScale.changeKey) private var scaleChange = 0

    /// Arbeiten, die im Verlauf zählen (feste Punkte, kein freier Text).
    private var counted: [Correction] { shown.filter(\.countsForProgress) }

    /// Kind (falls mehrere) und Fach wählbar; der Verlauf mischt Fächer nur bei „Alle“.
    private var forLearner: [Correction] {
        guard let learnerFilter = Learner.effectiveFilter(learnerFilter, count: learnerCount) else { return corrections }
        return corrections.filter { $0.learner == learnerFilter }
    }

    private var shown: [Correction] {
        // Fach nur, solange es dafür noch Arbeiten gibt (Lernprofil gewechselt, Arbeit gelöscht).
        guard let subjectFilter, subjectsAvailable.contains(subjectFilter) else { return forLearner }
        return forLearner.filter { $0.subject == subjectFilter }
    }

    private var subjectsAvailable: [Subject] {
        Subject.allCases.filter { subject in forLearner.contains { $0.subject == subject } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Das Lernziel steht auf „Heute“; hier Verlauf je Kind und Fach.
                    // Fächer als Kapseln statt Segmentschalter: „Sachkunde“ ganz lesbar, feste Reihenfolge (Rotstift-D17).
                    if subjectsAvailable.count > 1 {
                        SubjectCapsules(subjects: subjectsAvailable, selection: $subjectFilter)
                    }
                    if counted.count < 2 {
                        Card {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(T("progress.empty.title")).font(theme.heading(.headline))
                                Text(T("progress.empty.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                                Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                                    .buttonStyle(.secondary)
                            }
                        }
                    } else {
                        chart
                    }
                    if !shown.isEmpty {
                        Button { collectionSubject = subjectFilter; showCollection = true } label: {
                            Card {
                                HStack(spacing: 12) {
                                    // Große Schrift: Symbol weg, damit der Titel die ganze Breite hat (keine Trennung mitten im Wort).
                                    if typeSize < .accessibility1 {
                                        Image(systemName: "tray.full.fill").font(.title2).foregroundStyle(theme.accent)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(T("collection.title")).font(theme.font(.headline, weight: .semibold))
                                            .fixedSize(horizontal: false, vertical: true)
                                        Text(T("collection.teaser")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        subjects
                        recurringCard
                        errors
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
            // Kein schwebender Foto-Knopf über Listen und Einstellungen (verdeckt sonst Inhalt).
            .hidesShellScanButton()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onScan) { Image(systemName: "camera.fill") }
                        .accessibilityLabel(T("scan.button"))
                }
            }
            .navigationDestination(isPresented: $showCollection) { MistakeCollectionView(corrections: forLearner, initialSubject: collectionSubject) }
            .toolbar {
                if learnerCount > 1 {
                    ToolbarItem(placement: .topBarTrailing) { LearnerFilterMenu(selection: $learnerFilter) }
                }
            }
        }
    }

    /// Prozent, ab denen die schwächste bestandene Note beginnt.
    private var passLine: Double {
        _ = (scaleRaw, passMark, scaleChange)
        return GradingScale.current.passLine(passMark: GradingScale.currentPassMark)
    }
    /// Ohne Notensystem gibt es keine Bestehensgrenze.
    private var showsPassLine: Bool { GradingScale.current != .percent }

    /// Drei Datumsmarken (bei 10 %, Mitte und 90 % des Zeitraums), damit die Beschriftung am Rand nicht abgeschnitten wird.
    private var dateMarks: [Date] {
        let dates = counted.map(\.createdAt)
        guard let first = dates.min(), let last = dates.max() else { return [] }
        let span = last.timeIntervalSince(first)
        guard span > 0 else { return [first] }
        return [0.1, 0.5, 0.9].map { first.addingTimeInterval(span * $0) }
    }

    /// Anker der Datumsmarke: bei mehreren Marken die erste links bündig, die letzte rechts bündig an ihrem Strich, sonst mittig.
    static func dateLabelAnchor(index: Int, count: Int) -> UnitPoint {
        guard count > 1 else { return .top }
        if index == 0 { return .topLeading }
        if index == count - 1 { return .topTrailing }
        return .top
    }

    private var chart: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("progress.chart")).font(.system(.subheadline, weight: .semibold)).foregroundStyle(Color.subtleText)
                Chart {
                    // Linie aus dem gültigen Schlüssel: mit eigenem Schlüssel der Schule dessen Grenze (Rotstift-P8).
                    if showsPassLine {
                        RuleMark(y: .value(T("progress.pass"), passLine))
                            .foregroundStyle(Color.secondary.opacity(0.4))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    }
                    // Nur Arbeiten mit feststehendem Ergebnis; Messpunkte nicht glatt verbinden.
                    ForEach(counted) { correction in
                        LineMark(x: .value(T("progress.date"), correction.createdAt),
                                 y: .value(T("progress.percent"), correction.percent))
                            .foregroundStyle(theme.accentSecondary.opacity(0.5))
                            .interpolationMethod(.linear)
                        PointMark(x: .value(T("progress.date"), correction.createdAt),
                                  y: .value(T("progress.percent"), correction.percent))
                            .foregroundStyle(theme.accent)
                    }
                }
                .chartYScale(domain: 0...100)
                // Höchstens drei Datumsmarken, etwas vom Rand abgerückt: nichts wird abgeschnitten, auch bei großer Schrift (Rotstift-D2).
                // Die erste Marke hängt nach rechts, die letzte nach links an ihrem Strich (Rotstift-D13: sonst „19.…“ am Rand).
                .chartXAxis {
                    AxisMarks(values: dateMarks) { value in
                        AxisGridLine()
                        AxisValueLabel(anchor: ProgressScreen.dateLabelAnchor(index: value.index, count: value.count)) {
                            Text(value.as(Date.self) ?? .now, format: .dateTime.day().month(.defaultDigits))
                                .fixedSize()
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(values: [0, 50, 100]) { value in
                        AxisGridLine()
                        AxisValueLabel { Text("\(value.as(Int.self) ?? 0) %") }
                    }
                }
                .frame(height: 180)
                if showsPassLine {
                    Text(T("progress.pass.caption", passLine.points))
                        .font(.system(.caption)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if counted.contains(where: { $0.excludedTasks > 0 }) {
                    Text(T("progress.excluded")).font(.system(.caption)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var subjects: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("progress.subjects"))
            ForEach(Insights.subjects(shown)) { summary in
                Card(padding: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: summary.subject.symbol)
                            .font(.headline)
                            .foregroundStyle(theme.accentSecondary)
                            .frame(width: 30)
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(summary.subject.title).font(theme.font(.headline, weight: .semibold))
                                Spacer()
                                Text(summary.average.percentText).font(theme.font(.headline, weight: .semibold)).monospacedDigit()
                            }
                            ProgressView(value: summary.average, total: 100)
                                .tint(gradeColor(summary.average / 100))
                            HStack(spacing: 6) {
                                Text(summary.count == 1 ? T("progress.count.one") : T("progress.count", summary.count))
                                if let trend = summary.trend, abs(trend) >= 1 {
                                    Text("·")
                                    Label(trend > 0 ? T("progress.trend.up", abs(trend).points) : T("progress.trend.down", abs(trend).points),
                                          systemImage: trend > 0 ? "arrow.up.right" : "arrow.down.right")
                                        .foregroundStyle(trend > 0 ? Color.verdictRight : Color.coralText)
                                }
                            }
                            .font(.system(.caption))
                            .foregroundStyle(Color.subtleText)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder
    private var recurringCard: some View {
        let items = Insights.recurring(shown)
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(T("progress.recurring"))
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(items.prefix(5).enumerated()), id: \.offset) { _, item in
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Image(systemName: "arrow.triangle.2.circlepath").foregroundStyle(theme.accentSecondary)
                                Text(item.text).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 8)
                                Text(T("progress.recurring.works", item.works)).font(.system(.caption, weight: .semibold))
                                    .foregroundStyle(Color.subtleText).monospacedDigit()
                            }
                        }
                        Text(T("progress.recurring.tip")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var errors: some View {
        let counts = Insights.errorCounts(shown)
        if let top = counts.first {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(T("progress.errors"))
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        // Markenzeichen Strichliste mit Bezugsgröße (Abstimmung mit Astra: „7 von 23 Aufgaben“ statt nur „7×“).
                        let graded = max(Insights.gradedTaskCount(shown), counts.prefix(4).map(\.1).max() ?? 0)
                        ForEach(Array(counts.prefix(4).enumerated()), id: \.offset) { _, entry in
                            VStack(alignment: .leading, spacing: 6) {
                                let line = typeSize >= .accessibility1
                                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 10))
                                line {
                                    Label(entry.0.title, systemImage: entry.0.symbol)
                                        .font(theme.font(.subheadline))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    Text(T("progress.errors.of", entry.1, graded))
                                        .font(.system(.caption)).foregroundStyle(Color.subtleText).monospacedDigit()
                                }
                                TallyMarks(count: entry.1)
                            }
                            .accessibilityElement(children: .combine)
                        }
                        Divider()
                        Text(T("progress.errors.tip", top.0.title)).font(theme.font(.subheadline, weight: .semibold))
                        Text(top.0.advice).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

/// Profil mit Notenschlüssel, Lernprofilen und den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @AppStorage(AppSprache.key) private var language = ""
    // Eigene Schlüssel beobachten, damit Stepper und Hinweis nach dem Ändern im Notenschlüssel sofort stimmen.
    @AppStorage(GradingScale.changeKey) private var scaleChange = 0

    /// Ob ein eigener Schlüssel der Schule gilt; dann wirkt die Bestehensgrenze nicht (Rotstift-P8).
    private var usesCustomKey: Bool {
        _ = scaleChange
        return GradingScale.customLimits(for: scale.wrappedValue) != nil
    }

    private var scale: Binding<GradingScale> {
        Binding(get: { GradingScale(rawValue: scaleRaw) ?? GradingScale.current }, set: { scaleRaw = $0.rawValue })
    }

    private var pass: Double { passMark > 0 ? passMark : GradingScale.defaultPassMark }

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.scale"), selection: scale) {
                        ForEach(GradingScale.allCases) { Text($0.title).tag($0) }
                    }
                    if scale.wrappedValue.hasPassMark && usesCustomKey {
                        // Mit eigenem Schlüssel stehen die Grenzen im Schlüssel; ein Regler ohne Wirkung wäre irreführend.
                        Text(T("profile.pass.custom"))
                            .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if scale.wrappedValue.hasPassMark {
                        Stepper(value: Binding(get: { pass }, set: { passMark = $0 }), in: 40...60, step: 5) {
                            HStack {
                                Text(T("profile.pass"))
                                Spacer()
                                Text(pass.percentText).foregroundStyle(Color.subtleText).monospacedDigit()
                            }
                        }
                    }
                    NavigationLink(T("profile.key")) { GradingKeyView(scale: scale.wrappedValue, passMark: pass) }
                } header: {
                    Text(T("profile.grading"))
                } footer: {
                    Text(scale.wrappedValue.hasPassMark && !usesCustomKey ? T("profile.grading.footer") : T("profile.grading.footer.plain"))
                }
                Section {
                    Stepper(value: $learnerCount, in: 1...Learner.allCases.count) {
                        HStack {
                            Text(T("profile.learners"))
                            Spacer()
                            HStack(spacing: 4) {
                                ForEach(Learner.allCases.prefix(max(1, learnerCount))) { Image(systemName: $0.symbol) }
                            }
                            .foregroundStyle(Color.subtleText)
                        }
                    }
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.learners.header"))
                } footer: {
                    Text(T("profile.learners.footer"))
                }
                Section {
                    Picker(T("profile.language"), selection: $language) {
                        Text(T("profile.language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    }
                } footer: {
                    Text(T("profile.language.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
            // Kein schwebender Foto-Knopf über Listen und Einstellungen (verdeckt sonst Inhalt).
            .hidesShellScanButton()
        }
    }

    private func deleteAll() {
        // Erst alle Erinnerungen abbestellen (auch zu früher gelöschten Arbeiten) und das Lernziel-Protokoll leeren (Rotstift-P6).
        FollowUp.delete((try? context.fetch(FetchDescriptor<Correction>())) ?? [], in: context)
        FollowUp.cancelAllReminders()
        try? context.delete(model: Correction.self)
        try? context.save()
        badges.reset()
        scaleRaw = ""
        passMark = 0
        GradingScale.allCases.forEach { GradingScale.setCustomLimits(nil, for: $0) }
        learnerCount = 1
    }
}

/// Der ganze Notenschlüssel zum Nachsehen.
struct GradingKeyView: View {
    let scale: GradingScale
    let passMark: Double

    @State private var limits: [Double] = []
    @State private var custom = false

    var body: some View {
        List {
            if scale.isLinear {
                linearSection
            } else {
            Section {
                Toggle(T("key.custom"), isOn: Binding(get: { custom }, set: { on in
                    custom = on
                    if !on {
                        GradingScale.setCustomLimits(nil, for: scale)
                        limits = scale.defaultThresholds(passMark: passMark)
                    } else {
                        GradingScale.setCustomLimits(limits, for: scale)
                    }
                }))
            } footer: {
                Text(T("key.custom.footer"))
            }
            Section {
                ForEach(0...limits.count, id: \.self) { index in
                    row(index)
                }
            } footer: {
                Text(T("key.footer"))
            }
            }
        }
        .navigationTitle(scale.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            custom = GradingScale.customLimits(for: scale) != nil
            limits = scale.thresholds(passMark: passMark)
        }
    }

    /// Gleichmäßige Schlüssel haben keine Grenzen zum Einstellen: Erklärung und Beispiele statt einer Liste.
    private var linearSection: some View {
        Section {
            if scale != .percent {
                ForEach([100.0, 90, 75, 60, 50, 25, 0], id: \.self) { percent in
                    HStack {
                        Text(scale.grade(percent: percent).short).font(.system(.body, weight: .semibold)).monospacedDigit()
                        Spacer()
                        Text(percent.percentText).foregroundStyle(Color.subtleText).monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        } footer: {
            Text(scale.linearExplanation)
        }
    }

    @ViewBuilder
    private func row(_ index: Int) -> some View {
        let lower = index < limits.count ? limits[index] : 0
        let grade = scale.grade(percent: index < limits.count ? lower + 0.01 : 0, passMark: passMark)
        let label = HStack {
            Text("\(grade.value)")
                .font(.system(.body, design: .default).weight(.semibold))
                .frame(width: 32, alignment: .leading)
            Text(grade.word)
            Spacer()
            Text(index < limits.count ? T("key.from", lower.points) : T("key.below", (limits.last ?? 0).points))
                .foregroundStyle(Color.subtleText).monospacedDigit()
        }
        if custom && index < limits.count {
            let upper = index == 0 ? 100.0 : limits[index - 1] - 1
            let floor = index == limits.count - 1 ? 1.0 : limits[index + 1] + 1
            Stepper(value: Binding(get: { limits[index] }, set: { value in
                limits[index] = value
                GradingScale.setCustomLimits(limits, for: scale)
            }), in: floor...max(floor, upper), step: 1) { label }
        } else {
            label
        }
    }
}

/// Strichliste (Markenzeichen): je fünf Striche ein Bündel mit Querstrich, höchstens 20 gezeichnet, darüber „+n“.
struct TallyMarks: View {
    let count: Int

    var body: some View {
        let shown = min(count, 20)
        HStack(alignment: .center, spacing: 10) {
            ForEach(0..<((shown + 4) / 5), id: \.self) { group in
                let inGroup = min(5, shown - group * 5)
                ZStack {
                    HStack(spacing: 4) {
                        ForEach(0..<min(inGroup, 4), id: \.self) { _ in
                            Capsule().fill(Color.primary).frame(width: 1.6, height: 16)
                        }
                    }
                    if inGroup == 5 {
                        Capsule().fill(Color.primary).frame(width: 26, height: 1.6).rotationEffect(.degrees(-24))
                    }
                }
            }
            if count > 20 {
                Text("+\(count - 20)").font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
            }
        }
        .frame(height: 18)
        .accessibilityHidden(true)
    }
}
