import SwiftUI
import SwiftData
import PhotoCore

/// Mappe: alle Arbeiten nach Fach, offene Stellen zuerst. Links das Kurzbild je Aufgabe, rechts die ersten Heftzeilen.
struct FolderView: View {
    @Environment(\.modelContext) private var context
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    @State private var learnerFilter: Learner?
    @State private var path: [Correction] = []
    /// Arbeit, die gerade gelöscht werden soll (Nachfrage nennt ihren Namen).
    @State private var pendingDelete: Correction?
    let onScan: () -> Void

    private var shown: [Correction] {
        guard let learnerFilter = Learner.effectiveFilter(learnerFilter, count: learnerCount) else { return corrections }
        return corrections.filter { $0.learner == learnerFilter }
    }

    var body: some View {
        NavigationStack(path: $path) {
            MarginPage(showsFoot: corrections.isEmpty) {
                PageTitle(T("tab.folder")) { trailing }
            } lined: {
                if corrections.isEmpty { empty } else { shelves }
            } foot: {
                Button(T("home.scan"), action: onScan).buttonStyle(InkButtonStyle())
            }
            .rootPage()
            .navigationDestination(for: Correction.self) { CorrectionDetailView(correction: $0) }
            .alert(T("detail.delete.named", pendingDelete?.displayTitle ?? ""), isPresented: deleteAsked, presenting: pendingDelete) { item in
                // Erinnerung zur gelöschten Arbeit abbestellen (Rotstift-P6).
                Button(T("detail.delete"), role: .destructive) { FollowUp.delete([item], in: context) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { _ in
                Text(T("detail.delete.body"))
            }
            .task {
                // Nur für Bildschirmfotos (`-shotDetail YES`): gleich eine Arbeit öffnen.
                guard ScreenshotSupport.opensDetail, path.isEmpty else { return }
                try? await Task.sleep(for: .milliseconds(500))
                if let work = ScreenshotSupport.detail(from: corrections) { path = [work] }
            }
        }
    }

    @ViewBuilder private var trailing: some View {
        if !corrections.isEmpty {
            HStack(spacing: 18) {
                if learnerCount > 1 { LearnerFilterMenu(selection: $learnerFilter) }
                Button(T("scan.short"), action: onScan)
                    .buttonStyle(.plain)
                    .sized(17, .semibold)
                    .foregroundStyle(Color.ink)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .contentShape(Rectangle())
                    .accessibilityLabel(T("home.scan"))
            }
        }
    }

    private var deleteAsked: Binding<Bool> {
        Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })
    }

    private var empty: some View {
        MarginRow(vertical: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("folder.empty.title")).sized(27, .semibold).wraps()
                Text(T("folder.empty.body")).sized(17).foregroundStyle(Color.subtleText).wraps()
            }
        }
    }

    private var shelves: some View {
        let open = shown.filter { !$0.isSettled }
        let settled = shown.filter(\.isSettled)
        let subjects = SubjectCapsules.order(settled.map(\.subject))
        return VStack(alignment: .leading, spacing: 0) {
            // Alle offenen Stellen gesammelt oben, damit man sie nach mehreren Arbeiten am Stück abarbeitet.
            if !open.isEmpty { section(open.count == 1 ? T("folder.open.one") : T("folder.open", open.count), items: open) }
            ForEach(subjects, id: \.self) { subject in
                section(subject.title, items: settled.filter { $0.subject == subject })
            }
        }
        .padding(.bottom, 24)
    }

    private func section(_ title: String, items: [Correction]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 0) { BlockTitle(title) }
                .padding(.top, 18)
                .padding(.bottom, 4)
            ForEach(items) { correction in
                NavigationLink(value: correction) { WorkRow(correction: correction, showLearner: learnerCount > 1) }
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

/// Eine Arbeit in der Mappe: Kurzbild am Rand, Thema, Datum und Stand, daneben die ersten Heftzeilen.
struct WorkRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let correction: Correction
    var showLearner = false

    var body: some View {
        let large = typeSize.isLarge
        let analysis = correction.analysis
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        HStack(alignment: .top, spacing: 0) {
            MiniBars(kinds: MiniBars.kinds(of: analysis)).padding(.top, 14)
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(correction.displayTitle.keepingSlashTogether).sized(17, .semibold).foregroundStyle(Color.ink).wraps()
                    Text(WorkRow.caption(correction, analysis)).sized(15).foregroundStyle(Color.subtleText).wraps()
                    if showLearner {
                        Label(correction.learner.title, systemImage: correction.learner.symbol)
                            .sized(13).foregroundStyle(Color.subtleText)
                    }
                    if let note { Text(note).sized(13).foregroundStyle(Color.subtleText).wraps() }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                SheetThumb(correction: correction)
            }
            .padding(.leading, Raster.textInset(large: large))
            .padding(.trailing, Raster.side)
            .padding(.vertical, 11)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „12. Nov. · 4 von 6“, freie Texte „26. Okt. · 6 Fehler“, offene Arbeiten nennen die offene Stelle.
    static func caption(_ correction: Correction, _ analysis: CorrectionAnalysis?) -> String {
        let day = correction.createdAt.shortDay
        guard let analysis else { return day }
        if analysis.isOpenWork {
            let count = analysis.shownTextReview?.corrections.count ?? 0
            return day + " · " + (count == 1 ? T("text.count.one") : T("text.count", count))
        }
        let score = day + " · " + T("row.score", analysis.correctCount, analysis.gradedCount)
        return analysis.openCount > 0 ? score + " · " + T("state.open") : score
    }

    private var note: String? {
        if correction.excludedTasks > 0 {
            return correction.excludedTasks == 1 ? T("excluded.one") : T("excluded.many", correction.excludedTasks)
        }
        return FollowUp.isComplete(correction) ? T("row.done") : nil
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
            Text(selection?.title ?? T("learner.all")).sized(17, .semibold).foregroundStyle(Color.ink).frame(minHeight: 44)
        }
        .accessibilityLabel(T("learner.filter"))
    }
}

