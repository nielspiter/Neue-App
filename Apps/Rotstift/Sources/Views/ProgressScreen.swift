import SwiftUI
import SwiftData
import PhotoCore

/// Lernstand: je Arbeit eine Spalte, je Aufgabe ein Kästchen, gelb = zweiter Blick lohnt sich. Darunter, was wiederkommt,
/// typische Fehler, Fächer, Fehler-Sammlung und Abzeichen.
struct ProgressScreen: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Query(sort: \Correction.createdAt) private var corrections: [Correction]
    @State private var learnerFilter: Learner?
    @State private var subjectFilter: Subject?
    @State private var path: [Route] = ["collection", "sheet"].contains(ScreenshotSupport.open ?? "") ? [.collection(nil)] : []
    let onScan: () -> Void

    enum Route: Hashable { case collection(Subject?), badges }

    /// Arbeiten, die im Verlauf zählen (feste Punkte, kein freier Text), älteste zuerst.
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
        NavigationStack(path: $path) {
            MarginPage(showsFoot: corrections.isEmpty) {
                PageTitle(T("tab.progress")) {
                    if learnerCount > 1 { LearnerFilterMenu(selection: $learnerFilter) }
                }
                if subjectsAvailable.count > 1 {
                    SubjectCapsules(subjects: subjectsAvailable, selection: $subjectFilter).padding(.bottom, 14)
                }
            } lined: {
                if counted.isEmpty { waiting } else { overview }
                if !shown.isEmpty {
                    recurring
                    errors
                    subjects
                }
                links
            } foot: {
                Button(T("home.scan"), action: onScan).buttonStyle(InkButtonStyle())
            }
            .rootPage()
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .collection(let subject): MistakeCollectionView(corrections: forLearner, initialSubject: subject)
                case .badges: BadgesPage(store: badges)
                }
            }
        }
    }

    /// Noch keine Arbeit mit festem Ergebnis: ein Satz statt leerer Kästchen.
    private var waiting: some View {
        MarginRow(vertical: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("progress.empty.title")).sized(27, .semibold).wraps()
                Text(T("progress.empty.body")).sized(17).foregroundStyle(Color.subtleText).wraps()
            }
        }
    }

    // MARK: Kästchen

    private var overview: some View {
        let columns = counted.map(WorkColumn.init)
        let right = columns.reduce(0) { $0 + $1.right }
        let total = columns.reduce(0) { $0 + $1.kinds.count }
        let texts = shown.filter { $0.isSettled && !$0.countsForProgress && $0.analysis?.isOpenWork == true }.count
        return VStack(alignment: .leading, spacing: 0) {
            MarginRow { BigNumber(number: String(right), word: T("score.of", total)) }
            WorkColumns(columns: columns)
            MarginRow(vertical: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("progress.legend")).wraps()
                    if texts > 0 { Text(texts == 1 ? T("progress.texts.one") : T("progress.texts", texts)).wraps() }
                    if counted.contains(where: { $0.excludedTasks > 0 }) { Text(T("progress.excluded")).wraps() }
                }
                .sized(15).foregroundStyle(Color.subtleText)
            }
        }
    }

    // MARK: Was wiederkommt

    @ViewBuilder private var recurring: some View {
        let items = Array(Insights.recurring(shown).prefix(5))
        if !items.isEmpty {
            MarginRow(vertical: 6) { BlockTitle(T("progress.recurring")) }.padding(.top, 12)
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                MarginRow(.label("\(item.works)×", current: true), vertical: 6) {
                    NavigationLink(value: Route.collection(subjectFilter)) {
                        MarginLinkLabel(title: item.text, detail: T("progress.recurring.works", item.works))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder private var errors: some View {
        let counts = Array(Insights.errorCounts(shown).prefix(4))
        if let top = counts.first {
            MarginRow(vertical: 6) { BlockTitle(T("progress.errors")) }.padding(.top, 12)
            ForEach(Array(counts.enumerated()), id: \.offset) { _, entry in
                MarginRow(vertical: 8) { errorRow(entry.0, count: entry.1) }
            }
            MarginRow(vertical: 8) {
                Text(top.0.advice).sized(15).foregroundStyle(Color.subtleText).wraps()
                    .accessibilityLabel(T("progress.errors.tip", top.0.title) + ": " + top.0.advice)
            }
        }
    }

    private func errorRow(_ kind: ErrorType, count: Int) -> some View {
        let graded = max(Insights.gradedTaskCount(shown), count)
        let layout = typeSize.isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        return layout {
            Text(kind.title).sized(17).wraps().frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 5) {
                // Ab zehn sagt nur noch die Zahl etwas.
                if count < 10 {
                    ForEach(0..<count, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 4, style: .continuous).fill(Color.marker).frame(width: 14, height: 14)
                    }
                }
                Text("\(count)").sized(15).monospacedDigit().foregroundStyle(Color.subtleText).frame(minWidth: 20, alignment: .trailing)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(kind.title + ", " + T("progress.errors.of", count, graded))
    }

    // MARK: Fächer und Wege

    @ViewBuilder private var subjects: some View {
        let list = Insights.subjects(shown)
        if !list.isEmpty {
            MarginRow(vertical: 6) { BlockTitle(T("progress.subjects")) }.padding(.top, 12)
            ForEach(list) { summary in
                MarginRow(vertical: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(summary.subject.title).sized(17).wraps()
                            Text(subjectDetail(summary)).sized(15).foregroundStyle(Color.subtleText).wraps()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(summary.average.percentText).sized(17).monospacedDigit()
                    }
                }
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

    private var links: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !shown.isEmpty {
                MarginRow(vertical: 8) {
                    NavigationLink(value: Route.collection(subjectFilter)) {
                        MarginLinkLabel(title: T("collection.title"), detail: T("collection.teaser"))
                    }
                }
            }
            MarginRow(vertical: 8) {
                NavigationLink(value: Route.badges) {
                    MarginLinkLabel(title: T("progress.badges"), detail: T("progress.badges.count", badges.unlocked.count, badges.all.count))
                }
            }
        }
        .buttonStyle(.plain)
        .padding(.top, 12)
        .padding(.bottom, 24)
    }
}

/// Eine Arbeit als Spalte aus Kästchen.
struct WorkColumn: Identifiable {
    let id: UUID
    let date: Date
    /// Je gewerteter Aufgabe: Nummer auf dem Blatt und ob sie stimmt.
    let kinds: [(number: String, right: Bool)]

    init(_ correction: Correction) {
        id = correction.id
        date = correction.createdAt
        kinds = (correction.analysis?.tasks ?? []).filter { !$0.excluded }.map { ($0.number, RightTasks.isRight($0)) }
    }

    var right: Int { kinds.filter(\.right).count }
    var wrongNumbers: [String] { kinds.filter { !$0.right }.map { $0.number.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }

    /// „12. November, 4 von 6 richtig, falsch: a und e“
    var spoken: String {
        let base = date.longDay + ", " + T("result.score", right, kinds.count)
        return wrongNumbers.isEmpty ? base : base + ", " + T("progress.column.wrong", RightTasks.list(wrongNumbers))
    }

    /// Kästchen 21 hoch; bei langen Arbeiten flacher, damit die Spalte höchstens 170 hoch wird.
    static func boxHeight(largest: Int) -> CGFloat {
        guard largest > 0 else { return 21 }
        return max(min(21, 170 / CGFloat(largest) - 3), 3)
    }
}

/// Spalten nebeneinander, unten bündig; die neueste steht rechts, ältere durch Wischen. Bei großer Schrift steht darunter
/// jede Arbeit noch einmal als Zeile.
struct WorkColumns: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let columns: [WorkColumn]

    private var boxHeight: CGFloat { WorkColumn.boxHeight(largest: columns.map(\.kinds.count).max() ?? 0) }

    var body: some View {
        let large = typeSize.isLarge
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { geo in
                let visible = CGFloat(min(max(columns.count, 3), 4))
                let width = (geo.size.width - 68 - Raster.side - 12 * (visible - 1)) / visible
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 12) {
                        ForEach(columns) { column in columnView(column, large: large).frame(width: max(width, 40)) }
                    }
                    .padding(.trailing, Raster.side)
                    .frame(minHeight: geo.size.height, alignment: .bottom)
                }
                .defaultScrollAnchor(columns.count > 4 ? .trailing : .leading)
                .padding(.leading, 68)
            }
            .frame(height: height(large: large))
            if large {
                ForEach(columns.reversed()) { column in
                    MarginRow(vertical: 8) { Text(column.spoken).sized(17).wraps() }.accessibilityHidden(true)
                }
            }
        }
    }

    private func height(large: Bool) -> CGFloat {
        let most = CGFloat(columns.map(\.kinds.count).max() ?? 0)
        return most * (boxHeight + 3) + (large ? 8 : 48)
    }

    private func columnView(_ column: WorkColumn, large: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 3) {
                ForEach(column.kinds.indices, id: \.self) { index in box(column.kinds[index]) }
            }
            if !large {
                VStack(alignment: .leading, spacing: 1) {
                    Text(column.date.shortDay).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.ink)
                    Text(T("row.score", column.right, column.kinds.count)).font(.system(size: 13)).foregroundStyle(Color.subtleText)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .monospacedDigit()
                .frame(height: 40, alignment: .bottomLeading)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(column.spoken)
    }

    private func box(_ kind: (number: String, right: Bool)) -> some View {
        RoundedRectangle(cornerRadius: min(6, boxHeight / 2), style: .continuous)
            .fill(kind.right ? Color.boxRight : Color.marker)
            .frame(height: boxHeight)
            .overlay {
                if !kind.right && boxHeight >= 14 {
                    Text(kind.number).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.onMarker).lineLimit(1)
                }
            }
    }
}

/// Abzeichen als ruhige Liste am Rand: geschafft mit Haken, sonst leer – ohne Schlösser und Glanz.
struct BadgesPage: View {
    let store: BadgeStore

    var body: some View {
        MarginPage {
            ForEach(store.all) { badge in
                let done = store.isUnlocked(badge.id)
                MarginRow(done ? .stepDone : nil, vertical: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(badge.title).sized(17, done ? .semibold : .regular).foregroundStyle(done ? Color.ink : Color.subtleText).wraps()
                        Text(badge.detail).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(done ? "" : T("a11y.notdone"))
            }
        }
        .childPage(T("progress.badges"))
    }
}
