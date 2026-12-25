import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Mappe: alle Arbeiten als ihre eigenen Blätter, nach Fach; offene Lesungen zuerst.
struct FolderView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    @State private var learnerFilter: Learner?
    /// Nur für Bildschirmfotos (`-shotDetail YES`): neueste Arbeit gleich öffnen.
    @State private var shotDetail: Correction?
    /// Arbeit, die gerade gelöscht werden soll (Nachfrage nennt ihren Namen).
    @State private var pendingDelete: Correction?
    let onScan: () -> Void

    private var shown: [Correction] {
        guard let learnerFilter = Learner.effectiveFilter(learnerFilter, count: learnerCount) else { return corrections }
        return corrections.filter { $0.learner == learnerFilter }
    }

    private var columns: [GridItem] {
        let one = GridItem(.flexible(), spacing: 16, alignment: .top)
        return typeSize >= .accessibility1 ? [one] : [one, one]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if corrections.isEmpty { empty } else { shelves }
            }
            .screenBackground()
            .navigationTitle(T("tab.folder"))
            // Kein schwebender Foto-Knopf über Listen und Einstellungen (verdeckt sonst Inhalt).
            .hidesShellScanButton()
            .toolbar {
                if !corrections.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(T("scan.short"), action: onScan)
                            .font(.system(.body, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .accessibilityLabel(T("home.scan"))
                    }
                }
            }
            .toolbar {
                if learnerCount > 1 {
                    ToolbarItem(placement: .topBarTrailing) { LearnerFilterMenu(selection: $learnerFilter) }
                }
            }
            .navigationDestination(item: $shotDetail) { CorrectionDetailView(correction: $0) }
            .alert(T("detail.delete.named", pendingDelete?.displayTitle ?? ""), isPresented: deleteAsked, presenting: pendingDelete) { item in
                // Erinnerung zur gelöschten Arbeit abbestellen (Rotstift-P6).
                Button(T("detail.delete"), role: .destructive) { FollowUp.delete([item], in: context) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { _ in
                Text(T("detail.delete.body"))
            }
            .onAppear {
                guard ScreenshotSupport.opensDetail, shotDetail == nil else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shotDetail = ScreenshotSupport.detail(from: corrections) }
            }
        }
    }

    private var deleteAsked: Binding<Bool> {
        Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 18) {
            LinedPaper(ratio: 0.56, lines: 6)
                .overlay {
                    Text(T("folder.empty.title"))
                        .font(.note(.title2)).foregroundStyle(Color(hex: 0x3A3D44))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 70)
                }
                .padding(.horizontal, -20)
            Text(T("folder.empty.body")).font(theme.font(.body))
                .fixedSize(horizontal: false, vertical: true)
            Button(T("home.scan"), action: onScan).buttonStyle(.primary)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var shelves: some View {
        let open = shown.filter { !$0.isSettled }
        let settled = shown.filter(\.isSettled)
        let subjects = SubjectCapsules.order(settled.map(\.subject))
        return VStack(alignment: .leading, spacing: 28) {
            // Alle offenen Lesungen gesammelt oben, damit man sie nach mehreren Arbeiten am Stück abarbeitet.
            if !open.isEmpty { section(T("folder.open", open.count), items: open) }
            ForEach(subjects, id: \.self) { subject in
                section(subject.title, items: settled.filter { $0.subject == subject })
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    private func section(_ title: String, items: [Correction]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title)
            LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                ForEach(items) { correction in
                    NavigationLink { CorrectionDetailView(correction: correction) } label: {
                        WorkTile(correction: correction, showLearner: learnerCount > 1)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) { pendingDelete = correction } label: {
                            Label(T("detail.delete"), systemImage: "trash")
                        }
                    }
                    .accessibilityAction(named: Text(T("detail.delete"))) { pendingDelete = correction }
                }
            }
        }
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
            Text(selection?.title ?? T("learner.all")).font(.system(.body, weight: .semibold)).foregroundStyle(Color.primary)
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
                VStack(alignment: .leading, spacing: 28) {
                    // Das Lernziel steht auf „Heute“; hier Verlauf je Kind und Fach.
                    // Fächer als Kapseln statt Segmentschalter: „Sachkunde“ ganz lesbar, feste Reihenfolge (Rotstift-D17).
                    if subjectsAvailable.count > 1 {
                        SubjectCapsules(subjects: subjectsAvailable, selection: $subjectFilter)
                    }
                    if counted.count < 2 { waiting } else { chart }
                    if !shown.isEmpty {
                        errors
                        recurringCard
                        subjects
                    }
                    links
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
            // Kein schwebender Foto-Knopf über Listen und Einstellungen (verdeckt sonst Inhalt).
            .hidesShellScanButton()
            .navigationDestination(isPresented: $showCollection) { MistakeCollectionView(corrections: forLearner, initialSubject: collectionSubject) }
            .toolbar {
                if learnerCount > 1 {
                    ToolbarItem(placement: .topBarTrailing) { LearnerFilterMenu(selection: $learnerFilter) }
                }
            }
        }
    }

    /// Noch zu wenig für einen Verlauf: leeres Heftblatt mit einem Satz und dem Knopf.
    private var waiting: some View {
        VStack(alignment: .leading, spacing: 14) {
            LinedPaper(ratio: 0.42, lines: 4).padding(.horizontal, -20)
            Text(T("progress.empty.title")).font(.system(.title2, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            Text(T("progress.empty.body")).font(theme.font(.body)).foregroundStyle(Color.subtleText)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("home.scan"), action: onScan).buttonStyle(.primary)
        }
    }

    /// Fehler-Sammlung und Abzeichen als ruhige Zeilen.
    private var links: some View {
        VStack(alignment: .leading, spacing: 0) {
            HomeDivider()
            if !shown.isEmpty {
                Button { collectionSubject = subjectFilter; showCollection = true } label: {
                    MarginLinkLabel(title: T("collection.title"), detail: T("collection.teaser")).padding(.vertical, 14)
                }
                .buttonStyle(.plain)
                HomeDivider()
            }
            NavigationLink { BadgesPage(store: badges) } label: {
                MarginLinkLabel(title: T("progress.badges"),
                                detail: T("progress.badges.count", badges.unlocked.count, badges.all.count)).padding(.vertical, 14)
            }
            .buttonStyle(.plain)
            HomeDivider()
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
        FlatBlock {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(T("progress.chart"))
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
                            .foregroundStyle(Color.primary.opacity(0.35))
                            .interpolationMethod(.linear)
                        PointMark(x: .value(T("progress.date"), correction.createdAt),
                                  y: .value(T("progress.percent"), correction.percent))
                            .foregroundStyle(AppRecipe.coral)
                            .symbolSize(70)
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
                        AxisValueLabel { Text("\(value.as(Int.self) ?? 0)\u{00A0}%") }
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
        let list = Insights.subjects(shown)
        return VStack(alignment: .leading, spacing: 6) {
            if !list.isEmpty { SectionHeader(T("progress.subjects")) }
            ForEach(list) { summary in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(summary.subject.title).font(theme.font(.body, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 12)
                        Text(summary.average.percentText).font(theme.font(.body, weight: .semibold)).monospacedDigit()
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(Color.hairline)
                            Rectangle().fill(Color.primary).frame(width: geo.size.width * CGFloat(min(max(summary.average / 100, 0), 1)))
                        }
                    }
                    .frame(height: 3)
                    .accessibilityHidden(true)
                    Text(subjectDetail(summary))
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func subjectDetail(_ summary: Insights.SubjectSummary) -> String {
        let count = summary.count == 1 ? T("progress.count.one") : T("progress.count", summary.count)
        guard let trend = summary.trend, abs(trend) >= 1 else { return count }
        let amount = abs(trend).points
        return count + " · " + (trend > 0 ? T("progress.trend.up", amount) : T("progress.trend.down", amount))
    }

    @ViewBuilder
    private var recurringCard: some View {
        let items = Array(Insights.recurring(shown).prefix(5))
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                SectionHeader(T("progress.recurring"))
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { offset, item in
                        MarginRow(divider: offset < items.count - 1) {
                            MarkGlyph(kind: .cross, variant: offset % 3, size: 20, gentle: true).accessibilityHidden(true)
                        } content: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.text).font(theme.font(.body, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                                Text(T("progress.recurring.works", item.works)).font(.system(.subheadline))
                                    .foregroundStyle(Color.subtleText).monospacedDigit()
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var errors: some View {
        let counts = Insights.errorCounts(shown)
        if let top = counts.first {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(T("progress.errors"))
                // Markenzeichen Strichliste mit Bezugsgröße („7 von 23 Aufgaben“ statt nur „7×“).
                let graded = max(Insights.gradedTaskCount(shown), counts.prefix(4).map(\.1).max() ?? 0)
                ForEach(Array(counts.prefix(4).enumerated()), id: \.offset) { _, entry in
                    VStack(alignment: .leading, spacing: 6) {
                        let line = typeSize >= .accessibility1
                            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
                        line {
                            Text(entry.0.title)
                                .font(theme.font(.body, weight: .semibold))
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(T("progress.errors.of", entry.1, graded))
                                .font(.system(.subheadline)).foregroundStyle(Color.subtleText).monospacedDigit()
                        }
                        TallyMarks(count: entry.1)
                    }
                    .accessibilityElement(children: .combine)
                }
                Text(top.0.advice).font(.note())
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(T("progress.errors.tip", top.0.title) + ": " + top.0.advice)
            }
        }
    }
}

/// Abzeichen als ruhige Liste am Rand: geschafft mit Haken, sonst leer – ohne Schlösser und Glanz.
struct BadgesPage: View {
    let store: BadgeStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(store.all) { badge in
                    let done = store.isUnlocked(badge.id)
                    MarginRow(divider: badge.id != store.all.last?.id) {
                        if done { MarkGlyph(kind: .check, size: 22).accessibilityHidden(true) } else { Color.clear.frame(width: 22, height: 22) }
                    } content: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(badge.title).font(.system(.body, weight: done ? .semibold : .regular))
                                .foregroundStyle(done ? Color.primary : Color.subtleText)
                            Text(badge.detail).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(done ? T("a11y.done") : T("a11y.notdone"))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .hidesShellScanButton()
        .navigationTitle(T("progress.badges"))
        .navigationBarTitleDisplayMode(.inline)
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
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .help, .legal, .privacy]),
                             onDeleteAllData: deleteAll) {
                Section {
                    NavigationLink { grading } label: {
                        SettingsValueLabel(title: T("profile.grading"), value: scale.wrappedValue.title)
                    }
                    NavigationLink { learners } label: {
                        SettingsValueLabel(title: T("profile.learners.header"), value: "\(max(1, learnerCount))")
                    }
                    Picker(selection: $language) {
                        Text(T("profile.language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    } label: {
                        Text(T("profile.language")).foregroundStyle(Color.primary)
                    }
                    .tint(Color.subtleText)
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                        .foregroundStyle(Color.primary)
                }
            }
            .tint(Color.primary)
            .navigationTitle(T("tab.profile"))
            // Kein schwebender Foto-Knopf über Listen und Einstellungen (verdeckt sonst Inhalt).
            .hidesShellScanButton()
        }
    }

    /// Unterseite Notenschlüssel.
    private var grading: some View {
        List {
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
        }
        .navigationTitle(T("profile.grading"))
        .navigationBarTitleDisplayMode(.inline)
        .hidesShellScanButton()
    }

    /// Unterseite Lernprofile.
    private var learners: some View {
        List {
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
            } header: {
                Text(T("profile.learners.header"))
            } footer: {
                Text(T("profile.learners.footer"))
            }
        }
        .navigationTitle(T("profile.learners.header"))
        .navigationBarTitleDisplayMode(.inline)
        .hidesShellScanButton()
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

/// Zeile der Einstellungen: Name links, Wert rechts in Grau; bei großer Schrift untereinander.
struct SettingsValueLabel: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let value: String

    var body: some View {
        let layout = typeSize >= .accessibility1
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        layout {
            Text(title).foregroundStyle(Color.primary)
            if typeSize < .accessibility1 { Spacer(minLength: 8) }
            Text(value).foregroundStyle(Color.subtleText)
                .multilineTextAlignment(typeSize >= .accessibility1 ? .leading : .trailing)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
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
                            Capsule().fill(AppRecipe.coral).frame(width: 2, height: 18)
                        }
                    }
                    if inGroup == 5 {
                        Capsule().fill(AppRecipe.coral).frame(width: 28, height: 2).rotationEffect(.degrees(-24))
                    }
                }
            }
            if count > 20 {
                Text("+\(count - 20)").font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
            }
        }
        .frame(height: 20)
        .accessibilityHidden(true)
    }
}
