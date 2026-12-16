import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: alle Prüfungen nach Tagen, mit Ampel-Filter und Wochen-Übersicht.
struct HistoryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \FoodCheck.date, order: .reverse) private var checks: [FoodCheck]
    @State private var filter: Verdict?

    let onScan: () -> Void
    let onOpen: (FoodCheck) -> Void

    private var filtered: [FoodCheck] {
        guard let filter else { return checks }
        return checks.filter { $0.verdict == filter || (filter == .avoid && $0.verdict == .unclear) }
    }

    private struct DayGroup: Identifiable {
        let id: Date
        let items: [FoodCheck]
    }

    private var days: [DayGroup] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: filtered) { calendar.startOfDay(for: $0.date) }
        return groups.keys.sorted(by: >).map { DayGroup(id: $0, items: groups[$0] ?? []) }
    }

    var body: some View {
        Group {
            Group {
                if checks.isEmpty {
                    EmptyStateView(systemImage: "fork.knife.circle", title: T("history.empty.title"),
                                   message: T("history.empty.body"), actionTitle: T("home.scan.button"), action: onScan)
                } else {
                    List {
                        Section { summary.listRowInsets(EdgeInsets()).listRowBackground(Color.clear) }
                        ForEach(days) { group in
                            let items = group.items
                            Section(group.id.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))) {
                                ForEach(items) { check in
                                    Button { onOpen(check) } label: { row(check) }
                                        .buttonStyle(.plain)
                                }
                                .onDelete { offsets in delete(items, offsets) }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.history"))
            .toolbar {
                if !checks.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: ShareSummary.history(checks)) {
                            Label(T("history.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }

    private var summary: some View {
        let lastWeek = checks.filter { $0.date > Date.now.addingTimeInterval(-7 * 86_400) }
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                count(.ok, lastWeek)
                count(.caution, lastWeek)
                count(.avoid, lastWeek)
            }
            Text(T("history.week", lastWeek.count))
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
            Picker(T("history.filter"), selection: $filter) {
                Text(T("history.all")).tag(Verdict?.none)
                Text(Verdict.ok.short).tag(Verdict?.some(.ok))
                Text(Verdict.caution.short).tag(Verdict?.some(.caution))
                Text(Verdict.avoid.short).tag(Verdict?.some(.avoid))
            }
            .pickerStyle(.segmented)
        }
        .padding(.vertical, 6)
    }

    private func count(_ verdict: Verdict, _ list: [FoodCheck]) -> some View {
        let number = list.filter { $0.verdict == verdict || (verdict == .avoid && $0.verdict == .unclear) }.count
        return VStack(spacing: 4) {
            Text("\(number)")
                .font(.system(.title, design: theme.fontDesign, weight: .bold))
                .foregroundStyle(verdict.color)
                .monospacedDigit()
            Text(verdict.short)
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }

    private func row(_ check: FoodCheck) -> some View {
        HStack(spacing: 12) {
            Group {
                if let data = check.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    check.verdict.color.opacity(0.18)
                        .overlay(Image(systemName: "fork.knife").foregroundStyle(check.verdict.color))
                }
            }
            .frame(width: 52, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(alignment: .bottomTrailing) {
                VerdictDot(verdict: check.verdict, size: 20).offset(x: 5, y: 5)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(check.dishName.isEmpty ? T("history.unnamed") : check.dishName)
                    .font(theme.font(.body, weight: .semibold))
                    .lineLimit(1)
                Text(check.analysis?.verdictReason ?? "")
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 4)
            Text(check.date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguage.locale)))
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private func delete(_ items: [FoodCheck], _ offsets: IndexSet) {
        for index in offsets { context.delete(items[index]) }
        try? context.save()
    }
}

/// Gespeicherte Prüfung ansehen.
struct CheckDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let check: FoodCheck

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let analysis = check.analysis {
                        CheckDetailContent(analysis: analysis, verdict: check.verdict,
                                           photo: check.photo.flatMap { UIImage(data: $0) },
                                           answers: .constant(check.answers), editable: false)
                    }
                    if check.week > 0 {
                        Label(T("history.detail.week", check.week, check.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale))),
                              systemImage: "calendar")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    BauchSourceNote()
                }
                .padding(20)
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
                if let analysis = check.analysis {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: ShareSummary.text(analysis, verdict: check.verdict, answers: check.answers)) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(T("share.button"))
                    }
                }
                ToolbarItem(placement: .destructiveAction) {
                    Button(T("history.delete"), systemImage: "trash", role: .destructive) {
                        context.delete(check)
                        try? context.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
