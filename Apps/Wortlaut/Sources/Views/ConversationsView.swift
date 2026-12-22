import SwiftUI
import SwiftData
import PhotoCore

/// Startseite: große Überschrift, „Heute 2 Gespräche“, darunter die Gespräche nach Tagen mit ihrem Gesprächsband.
/// Alles steht an einer linken Kante (20 pt). Aufgenommen wird nur über den großen Knopf in der Menüleiste.
struct ConversationsView: View {
    @Binding var path: [Conversation]
    /// Anzahl der Gespräche, die nach einem Absturz gerettet wurden (0 = kein Hinweis).
    var rescued = 0
    var onDismissRescued: () -> Void = {}
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack(path: $path) {
            List {
                header.plainRow(top: 12, bottom: 6)
                if rescued > 0 { rescuedNote.plainRow(top: 6, bottom: 8) }
                if !core.purchases.hasAccess, !UserDefaults.standard.bool(forKey: "seedDemo") {
                    allowanceLine.plainRow(bottom: 6)
                }
                if conversations.isEmpty {
                    emptyState.plainRow(top: 60)
                }
                let longest = conversations.map(\.duration).max() ?? 1
                ForEach(days, id: \.day) { group in
                    Text(group.title)
                        .font(AppRecipe.Typo.gantari(15, .semibold, relativeTo: .subheadline))
                        .foregroundStyle(P.ink)
                        .accessibilityAddTraits(.isHeader)
                        .plainRow(top: 20, bottom: 2)
                    ForEach(group.items) { conversation in
                        Button { path.append(conversation) } label: {
                            ConversationRow(conversation: conversation, longest: longest)
                        }
                        .buttonStyle(.plain)
                        .plainRow()
                    }
                    .onDelete { offsets in delete(offsets.map { group.items[$0] }) }
                }
            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .navigationDestination(for: Conversation.self) { TranscriptView(conversation: $0) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("home.title")).paperTitle()
            if !conversations.isEmpty {
                Text(todayText).font(.body).foregroundStyle(P.ink)
            }
            Label(T("badge.onDevice"), systemImage: "lock")
                .font(.subheadline)
                .foregroundStyle(P.muted)
                .labelStyle(TintedIconLabel())
        }
    }

    private var todayText: String {
        let count = conversations.filter { Calendar.current.isDateInToday($0.createdAt) }.count
        switch count {
        case 0: return T("home.today.none")
        case 1: return T("home.today.one")
        default: return T("home.today", count)
        }
    }

    private var rescuedNote: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(rescued == 1 ? T("home.rescued.one") : T("home.rescued", rescued))
                    .font(.headline).foregroundStyle(P.ink)
                Text(T("home.rescued.body")).font(.subheadline).foregroundStyle(P.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(action: onDismissRescued) {
                Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                    .frame(width: 32, height: 32).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("rec.close"))
        }
        .paperCard()
    }

    /// Leerer Start: ein leeres Band und der Hinweis auf den Aufnahmeknopf.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 14) {
            ConversationBand(band: Band(spans: [Band.Span(start: 0, end: 22, voice: .first), Band.Span(start: 24, end: 33, voice: .me),
                                                Band.Span(start: 34, end: 60, voice: .first), Band.Span(start: 63, end: 78, voice: .me)],
                                        marks: [40], duration: 100))
            Text(T("home.empty.title")).paperHeading()
            Text(T("home.empty.body")).font(.body).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var allowanceLine: some View {
        let left = Allowance.leftThisWeek(dates: conversations.map(\.createdAt))
        return Button { core.isPaywallPresented = true } label: {
            Text(left == 1 ? T("home.left.one") : T("home.left", left))
                .font(.subheadline).foregroundStyle(P.muted)
                .underline()
                .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private struct DayGroup { let day: Date; let title: String; let items: [Conversation] }

    private var days: [DayGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: conversations) { calendar.startOfDay(for: $0.createdAt) }
        return grouped.keys.sorted(by: >).map { day in
            let title: String
            if calendar.isDateInToday(day) { title = T("day.today") }
            else if calendar.isDateInYesterday(day) { title = T("day.yesterday") }
            else { title = day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguageChoice.locale)) }
            return DayGroup(day: day, title: title, items: grouped[day] ?? [])
        }
    }

    private func delete(_ items: [Conversation]) {
        for item in items {
            if let url = item.audioURL { try? FileManager.default.removeItem(at: url) }
            context.delete(item)
        }
        try? context.save()
    }
}

/// Label mit Symbol in Kopiertinte.
struct TintedIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.foregroundStyle(AppRecipe.Palette.brick)
            configuration.title
        }
    }
}
