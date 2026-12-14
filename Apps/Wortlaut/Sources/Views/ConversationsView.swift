import SwiftUI
import SwiftData
import PhotoCore

/// Startseite nach Start-Empfehlung (Variante 2): große Überschrift mit Schild „Nur hier“, breiter Korallen-Knopf
/// „Aufnahme starten“, darunter die Gratis-Zeile, Karte „Zuletzt aufgenommen“ und die Gespräche nach Tagen.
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
                    if !core.purchases.hasAccess { allowanceLine }
                    if let last = conversations.first { latestCard(last) }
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
                                .listRowBackground(P.card)
                        }
                        .onDelete { offsets in delete(offsets.map { group.items[$0] }) }
                    } header: {
                        Text(group.title)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(P.muted)
                            .textCase(nil)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .navigationDestination(for: Conversation.self) { TranscriptView(conversation: $0) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(T("home.title")).paperTitle()
            Spacer()
            OnDeviceBadge()
        }
        .padding(.top, 8)
        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
    }

    private var recordButton: some View {
        Button {
            Haptics.tap()
            onRecord()
        } label: {
            Label(T("home.record"), systemImage: "mic.fill")
                .font(.system(.headline, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 50)
                .foregroundStyle(.white)
                .background(P.brick, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
    }

    private func latestCard(_ conversation: Conversation) -> some View {
        Button { path = [conversation] } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.continue")).font(.caption).foregroundStyle(P.muted)
                    Text(conversation.title).font(.headline).foregroundStyle(P.ink).lineLimit(2)
                    Text(latestMeta(conversation)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                }
                Spacer(minLength: 8)
                Text(T("home.open"))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(P.onFir)
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(P.fir, in: Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard(padding: 12)
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
    }

    private func latestMeta(_ conversation: Conversation) -> String {
        var parts = [TimeText.clock(conversation.duration)]
        if let folder = conversation.folder { parts.append(folder.name) }
        return parts.joined(separator: " · ")
    }

    private var allowanceLine: some View {
        let left = Allowance.leftThisWeek(dates: conversations.map(\.createdAt))
        return Button { core.isPaywallPresented = true } label: {
            Text(left == 1 ? T("home.left.one") : T("home.left", left))
                .font(.footnote).foregroundStyle(P.muted)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 4, trailing: 4))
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

extension FolderPalette {
    /// Farbe eines Ordners (feste Palette); ohne Ordner die Linienfarbe.
    static func color(_ folder: Folder?) -> Color {
        guard let folder else { return AppRecipe.Palette.line }
        return Color(hex: hex[abs(folder.colorIndex) % hex.count])
    }
}

/// Zeile eines Gesprächs: Ordner-Punkt, Titel, Dauer rechts, eine Zeile Textanfang.
struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(FolderPalette.color(conversation.folder))
                .frame(width: 9, height: 9)
                .padding(.top, 6)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(conversation.title).font(.headline).foregroundStyle(AppRecipe.Palette.ink).lineLimit(1)
                    Spacer(minLength: 8)
                    Text(TimeText.clock(conversation.duration)).font(.subheadline).monospacedDigit()
                        .foregroundStyle(AppRecipe.Palette.muted)
                }
                if !conversation.preview.isEmpty {
                    Text(conversation.preview).font(.subheadline).foregroundStyle(AppRecipe.Palette.muted).lineLimit(1)
                }
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

/// Kleines Schild „Nur hier“ (VoiceOver liest „Nur auf diesem iPhone“).
struct OnDeviceBadge: View {
    var body: some View {
        Label(T("badge.here"), systemImage: "lock")
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppRecipe.Palette.ink)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(AppRecipe.Palette.card, in: Capsule())
            .overlay(Capsule().stroke(AppRecipe.Palette.line, lineWidth: 1))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("badge.onDevice"))
    }
}
