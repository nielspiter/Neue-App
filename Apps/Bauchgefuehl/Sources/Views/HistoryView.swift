import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: alle Prüfungen nach Tagen, nach Urteil gefiltert, mit Wochen-Übersicht.
struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @Query(sort: \FoodCheck.date, order: .reverse) private var checks: [FoodCheck]
    @State private var filter: Verdict?

    /// `nil` nach dem Ende der Begleitung: kein Knopf, der ins Leere führt, und keine Aufforderung zu fotografieren.
    let onScan: (() -> Void)?
    let onOpen: (FoodCheck) -> Void

    static func emptyState(canScan: Bool) -> (message: String, action: String?) {
        canScan ? ("history.empty.body", "home.scan.button") : ("closing.entries.none", nil)
    }

    static func weekText(_ count: Int) -> String { count == 1 ? T("history.week.one") : T("history.week", count) }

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
                    let empty = Self.emptyState(canScan: onScan != nil)
                    EmptyStateView(systemImage: "fork.knife.circle", title: T("history.empty.title"),
                                   message: T(empty.message), actionTitle: empty.action.map { T($0) }, action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    List {
                        Section { summary.listRowInsets(EdgeInsets()).listRowBackground(Color.clear) }
                        ForEach(days) { group in
                            let items = group.items
                            Section(group.id.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale).gregorian)) {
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
            .passBackground()
            .navigationTitle(T("tool.checks"))
            .navigationBarTitleDisplayMode(.inline)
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
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    chip(nil)
                    chip(.ok)
                    chip(.caution)
                    chip(.avoid)
                }
            }
            .scrollIndicators(.hidden)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(T("history.filter"))
            Text(Self.weekText(checks.filter { $0.date > Date.now.addingTimeInterval(-7 * 86_400) }.count))
                .font(Pass.caption).foregroundStyle(Pass.mute)
        }
        .padding(.vertical, 6)
    }

    /// Dieselben drei Zeichen wie überall.
    private func chip(_ value: Verdict?) -> some View {
        let isOn = filter == value
        return Button { withAnimation(.snappy) { filter = value } } label: {
            HStack(spacing: 6) {
                if let value {
                    Image(systemName: value.symbol).foregroundStyle(isOn ? Pass.onButton : value.color).accessibilityHidden(true)
                }
                Text(value?.title ?? T("history.all"))
            }
            .font(Pass.body(15, bold: true, relativeTo: .subheadline))
            .foregroundStyle(isOn ? Pass.onButton : Pass.ink)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(isOn ? Pass.button : Pass.field, in: PassPill())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func row(_ check: FoodCheck) -> some View {
        HStack(spacing: 12) {
            Group {
                if let data = check.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Pass.field.overlay(Image(systemName: "fork.knife").foregroundStyle(Pass.mute))
                }
            }
            .frame(width: 52, height: 52)
            .clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(check.dishName.isEmpty ? T("history.unnamed") : check.dishName)
                    .font(Pass.body(17))
                    .foregroundStyle(Pass.ink)
                    .lineLimit(2)
                VerdictLabel(verdict: check.verdict)
            }
            Spacer(minLength: 4)
            Text(check.date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguage.locale).gregorian))
                .font(Pass.caption)
                .foregroundStyle(Pass.mute)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private func delete(_ items: [FoodCheck], _ offsets: IndexSet) {
        context.remove(offsets.map { items[$0] }, undo: undo)
        CachedResults.clear()
    }
}

/// Gespeicherte Prüfung ansehen.
struct CheckDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let check: FoodCheck

    /// Neue Gestaltung: derselbe kurze Hinweis fest am unteren Rand wie direkt nach dem Foto.
    private var showsNotice: Bool { LookVariant.shown(lookRaw) == .bold && !typeSize.isAccessibilitySize }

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
                        Text(T("history.detail.week", check.week, check.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian)))
                            .font(Pass.caption)
                            .foregroundStyle(Pass.mute)
                            .padding(.horizontal, Pass.side)
                    }
                    BauchSourceNote().padding(.horizontal, Pass.side)
                }
                // Der Inhalt der Prüfung bringt seinen Rand mit: Der Bauch liegt am Seitenrand an.
                .padding(.bottom, 20)
            }
            .safeAreaInset(edge: .bottom) {
                if showsNotice, let analysis = check.analysis {
                    EstimateNotice(analysis: analysis, verdict: check.verdict)
                        .padding(.horizontal, Pass.side)
                        .padding(.vertical, 6)
                        .background(Pass.background)
                }
            }
            .passBackground()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
                if let analysis = check.analysis {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: ShareSummary.text(analysis, verdict: check.verdict, answers: check.answers,
                                                          namesCondition: LookVariant.shown(lookRaw) == .bold)) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(T("share.button"))
                    }
                }
                ToolbarItem(placement: .destructiveAction) {
                    Button(T("history.delete"), systemImage: "trash", role: .destructive) {
                        context.remove([check], undo: undo)
                        CachedResults.clear()
                        dismiss()
                    }
                }
            }
        }
    }
}
