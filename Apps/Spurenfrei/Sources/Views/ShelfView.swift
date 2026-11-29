import SwiftUI
import SwiftData
import PhotoCore

/// "Produkte": alle Prüfungen, filterbar, mit Hinweis auf Produkte, die man erneut prüfen sollte.
struct ShelfView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    let onScan: () -> Void

    enum Filter: String, CaseIterable, Identifiable {
        case all, avoid, nothing, saved
        var id: String { rawValue }
        var title: String { T("shelf.filter.\(rawValue)") }

        /// Gleiche Regel wie im Bericht: „Ohne Treffer“ nur bei vollständig gelesener Liste (Messlatte Nr. 37).
        func matches(_ verdict: Verdict) -> Bool {
            switch self {
            case .all, .saved: return true
            case .avoid: return verdict.level >= .traces
            case .nothing: return verdict.level == .nothingFound
            }
        }
    }

    @State private var filter: Filter = .all
    @State private var search = ""

    private var profile: AllergyProfile { person.profile }

    private var shown: [Check] {
        let profile = profile
        let key = Matching.key(search)
        return checks.filter { check in
            if !key.isEmpty && !Matching.key(check.brand + " " + check.displayName).contains(key) { return false }
            if filter == .saved { return check.isFavorite(for: person.id) }
            guard let analysis = check.analysis else { return filter == .all }
            let verdict = AllergenCheck.verdict(for: analysis, profile: profile)
            return filter.matches(verdict)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if checks.isEmpty {
                    EmptyStateView(systemImage: "square.stack.3d.up", title: T("shelf.empty.title"),
                                   message: T("shelf.empty.body"), actionTitle: T("scan.button"), action: onScan)
                } else {
                    list
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.shelf"))
            .toolbar {
                if !checks.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: exportText) {
                            Label(T("shelf.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }

    /// Export als Text: alle Prüfungen mit Urteil für die gewählte Person, gelesene Zutaten und Spuren-Satz.
    /// Frei, ohne Abo (Daten nie eingesperrt).
    private var exportText: String {
        let theme = theme
        var lines = [T("shelf.export.header", person.name, Date.now.formatted(date: .abbreviated, time: .omitted)), ""]
        for check in checks {
            guard let analysis = check.analysis, analysis.isUsable else { continue }
            let verdict = AllergenCheck.verdict(for: analysis, profile: profile)
            lines.append("• \(check.displayName) (\(check.date.formatted(date: .abbreviated, time: .omitted)))")
            lines.append("  " + VerdictStyle(verdict, theme: theme).title
                         + (verdict.hits.isEmpty ? "" : ": " + verdict.hits.map { "\($0.title) (\($0.status.title))" }.joined(separator: ", ")))
            if !analysis.ingredients.isEmpty {
                lines.append("  " + T("report.ingredients") + ": " + analysis.ingredients.map(\.text).joined(separator: ", "))
            }
            let traces = analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal
            if !traces.isEmpty { lines.append("  " + traces) }
        }
        lines.append("")
        lines.append(T("shelf.export.footer"))
        return lines.joined(separator: "\n")
    }

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PersonPicker(people: people, activeID: $activeID)
                stats
                let due = ShelfInsights.dueForRecheck(checks)
                if !due.isEmpty && search.isEmpty && filter == .all {
                    SectionHeader(T("shelf.recheck"), trailing: "\(due.count)")
                    Text(T("shelf.recheck.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    ForEach(due) { check in
                        HStack(spacing: 10) {
                            NavigationLink { CheckDetailView(check: check) } label: { CheckRow(check: check, profile: profile) }
                                .buttonStyle(.plain)
                        }
                    }
                    Button(action: onScan) { Label(T("shelf.recheck.action"), systemImage: "arrow.triangle.2.circlepath") }
                        .buttonStyle(.secondary)
                }
                Picker(T("shelf.filter"), selection: $filter) {
                    ForEach(Filter.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.top, 6)
                if shown.isEmpty {
                    Text(T("shelf.noMatch")).font(theme.font(.subheadline)).foregroundStyle(.secondary).padding(.vertical, 20)
                }
                ForEach(shown) { check in
                    NavigationLink { CheckDetailView(check: check) } label: { CheckRow(check: check, profile: profile) }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) { delete(check) } label: { Label(T("common.delete"), systemImage: "trash") }
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 110) // Platz für die schwebende Menüleiste
        }
        .searchable(text: $search, prompt: T("shelf.search"))
    }

    private var stats: some View {
        let profile = profile
        let verdicts = checks.compactMap { $0.analysis.map { AllergenCheck.verdict(for: $0, profile: profile) } }
        return HStack(spacing: 10) {
            StatTile(value: "\(checks.count)", label: T("shelf.stat.checks"), systemImage: "text.viewfinder")
            StatTile(value: "\(verdicts.filter { $0.level >= .traces }.count)", label: T("shelf.stat.avoid"), systemImage: "xmark.octagon")
            StatTile(value: "\(ShelfInsights.recheckedProducts(checks))", label: T("shelf.stat.rechecked"), systemImage: "arrow.triangle.2.circlepath")
        }
    }

    private func delete(_ check: Check) {
        context.delete(check)
        try? context.save()
    }
}

/// Eine gespeicherte Prüfung, neu bewertet mit dem aktuellen Profil.
struct CheckDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var all: [Check]
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    let check: Check

    @State private var confirmDelete = false
    @State private var correcting = false

    var body: some View {
        ScrollView {
            if let analysis = check.analysis {
                let previous = ShelfInsights.previous(of: check, in: all)
                VStack(alignment: .leading, spacing: 18) {
                    PersonPicker(people: people, activeID: $activeID)
                    CheckReport(
                        analysis: analysis, profile: person.profile,
                        productName: check.productName, brand: check.brand,
                        photos: check.photo.flatMap(UIImage.init(data:)).map { [$0] } ?? [],
                        changes: previous.flatMap { $0.analysis }.map { ShelfInsights.changes(from: $0, to: analysis, custom: person.profile.custom) },
                        previousDate: previous?.date,
                        comparable: previous?.analysis.map { ShelfInsights.comparable($0, analysis) } ?? true,
                        personName: person.isMe ? nil : person.name,
                        onCorrect: analysis.kind == .label ? { correcting = true } : nil
                    )
                    Text(T("detail.date", check.date.formatted(date: .long, time: .shortened)))
                        .font(.footnote).foregroundStyle(.secondary)
                    if ShelfInsights.daysSince(check.date) >= ShelfInsights.recheckDays && check.kind == .label {
                        Label(T("detail.old"), systemImage: "clock.arrow.circlepath")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(FindingStatus.traces.color)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110) // Platz für die schwebende Menüleiste
            }
        }
        .screenBackground()
        .navigationTitle(check.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                FavoriteButton(check: check)
            }
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }
                    .accessibilityLabel(T("common.delete"))
            }
        }
        .sheet(isPresented: $correcting) {
            if let analysis = check.analysis {
                CorrectionView(photo: check.photo.flatMap(UIImage.init(data:)), analysis: analysis) { new in
                    check.update(new)
                    try? context.save()
                }
            }
        }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive) {
                context.delete(check)
                try? context.save()
                dismiss()
            }
        }
    }
}
