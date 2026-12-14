import SwiftUI
import SwiftData
import PhotoCore

/// Startseite nach Start-B1: Knopf „Aufnahme starten“ oben, „Weiter mitschreiben“, Gespräche nach Tagen mit Textanfang.
struct ConversationsView: View {
    @Binding var path: [Conversation]
    let onRecord: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    header
                    recordButton
                    if let last = conversations.first { continueCard(last) }
                    if !core.purchases.hasAccess, !conversations.isEmpty { allowanceLine }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(P.paper)

                if conversations.isEmpty {
                    EmptyStateView(systemImage: "text.bubble", title: T("home.empty.title"), message: T("home.empty.body"))
                        .listRowBackground(P.paper)
                        .listRowSeparator(.hidden)
                }
                ForEach(days, id: \.day) { group in
                    Section {
                        ForEach(group.items) { conversation in
                            NavigationLink(value: conversation) { ConversationRow(conversation: conversation) }
                                .listRowBackground(P.paper)
                        }
                        .onDelete { offsets in delete(offsets.map { group.items[$0] }) }
                    } header: {
                        Text(group.title).font(.footnote.weight(.bold)).foregroundStyle(P.muted)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .navigationDestination(for: Conversation.self) { TranscriptView(conversation: $0) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(T("home.title")).paperTitle()
            Spacer()
            OnDeviceBadge()
        }
        .padding(.top, 8)
    }

    private var recordButton: some View {
        Button(action: onRecord) {
            Label(T("home.record"), systemImage: "mic.fill")
                .font(.system(.title3, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(.white)
                .background(P.brick, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func continueCard(_ conversation: Conversation) -> some View {
        Button { path = [conversation] } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.continue")).font(.footnote).foregroundStyle(P.muted)
                    Text(conversation.title).font(.headline).foregroundStyle(P.ink).lineLimit(2)
                }
                Spacer()
                Text(T("home.open"))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(P.fir, in: Capsule())
            }
            .paperCard(padding: 12)
        }
        .buttonStyle(.plain)
    }

    private var allowanceLine: some View {
        let left = Allowance.leftThisWeek(dates: conversations.map(\.createdAt))
        return Button { core.isPaywallPresented = true } label: {
            Text(left == 1 ? T("home.left.one") : T("home.left", left))
                .font(.footnote).foregroundStyle(P.muted)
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
            else { title = day.formatted(.dateTime.weekday(.wide).day().month(.wide)) }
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

/// Zeile eines Gesprächs: Ordner-Punkt, Titel, Dauer, Textanfang.
struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(conversation.folder.map { Color(hex: FolderPalette.hex[$0.colorIndex % FolderPalette.hex.count]) } ?? AppRecipe.Palette.line)
                .frame(width: 9, height: 9)
                .padding(.top, 6)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(conversation.title).font(.headline).foregroundStyle(AppRecipe.Palette.ink).lineLimit(1)
                    Spacer()
                    Text(TimeText.clock(conversation.duration)).font(.subheadline).monospacedDigit()
                        .foregroundStyle(AppRecipe.Palette.muted)
                }
                if !conversation.preview.isEmpty {
                    Text(conversation.preview).font(.subheadline).foregroundStyle(AppRecipe.Palette.muted).lineLimit(2)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

/// Kleines Schild „Nur auf diesem iPhone“.
struct OnDeviceBadge: View {
    var body: some View {
        Label(T("badge.onDevice"), systemImage: "lock.fill")
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppRecipe.Palette.fir)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .overlay(Capsule().stroke(AppRecipe.Palette.fir, lineWidth: 1))
    }
}
