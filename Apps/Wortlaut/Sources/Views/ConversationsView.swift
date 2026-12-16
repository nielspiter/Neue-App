import SwiftUI
import SwiftData
import PhotoCore

/// Startseite nach Platz 1 (Start v3, Hellzeile v10): große Überschrift, Aufnahmefläche mit Zeilen-Zeichen und
/// Einwilligungs-Satz, Zeile „Nur auf diesem iPhone“, darunter die Gespräche nach Tagen an der Zeitspalte.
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
                    trustLine
                    if !core.purchases.hasAccess, !UserDefaults.standard.bool(forKey: "seedDemo") { allowanceLine }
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
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 12))
                        }
                        .onDelete { offsets in delete(offsets.map { group.items[$0] }) }
                    } header: {
                        Text(group.title)
                            .font(AppRecipe.Typo.gantari(15, .semibold, relativeTo: .subheadline))
                            .foregroundStyle(P.ink)
                            .textCase(nil)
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
        HStack(alignment: .lastTextBaseline) {
            Text(T("home.title")).paperTitle()
            Spacer()
            if !conversations.isEmpty {
                Text("\(conversations.count)").font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
            }
        }
        .padding(.top, 8)
        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
    }

    /// Aufnahmefläche: weiße Fläche mit Haarlinie, Titel, Zeilen-Zeichen-Knopf und Einwilligungs-Satz.
    private var recordButton: some View {
        Button {
            Haptics.tap()
            onRecord()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 12) {
                    Text(T("home.record"))
                        .font(AppRecipe.Typo.gantari(30, .semibold, relativeTo: .title))
                        .foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    RecordKey(size: 72)
                }
                Text(T("q.consent.sub")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard(padding: 18)
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
    }

    private var trustLine: some View {
        Label(T("badge.onDevice"), systemImage: "lock")
            .font(.subheadline)
            .foregroundStyle(P.muted)
            .labelStyle(TintedIconLabel())
            .listRowInsets(EdgeInsets(top: 2, leading: 6, bottom: 6, trailing: 4))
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

extension FolderPalette {
    /// Farbe eines Ordners (feste Palette); ohne Ordner die Linienfarbe.
    static func color(_ folder: Folder?) -> Color {
        guard let folder else { return AppRecipe.Palette.line }
        return Color(hex: hex[abs(folder.colorIndex) % hex.count])
    }
}

/// Zeile eines Gesprächs an der Zeitspalte: links die Uhrzeit, dann die feine Linie in Kopiertinte, rechts Titel,
/// Dauer in Minuten mit Ordner und die Sprecherspur (wer wann sprach).
struct ConversationRow: View {
    let conversation: Conversation
    private typealias P = AppRecipe.Palette

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Text(conversation.createdAt.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale)))
                .font(.subheadline.weight(.semibold)).monospacedDigit()
                .foregroundStyle(P.ink)
                .frame(width: 58, alignment: .trailing)
                .padding(.top, 10)
                .padding(.trailing, 12)
            VStack(alignment: .leading, spacing: 4) {
                Text(conversation.title).font(.headline).foregroundStyle(P.ink).lineLimit(2)
                Text(meta).font(.subheadline).foregroundStyle(P.muted).lineLimit(1)
                SpeakerStrip(segments: conversation.segments, duration: conversation.duration)
                    .frame(height: 6)
                    .padding(.top, 3)
            }
            .padding(.vertical, 10)
            .padding(.leading, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .leading) { Rectangle().fill(P.brick).frame(width: 1.5) }
        }
        .accessibilityElement(children: .combine)
    }

    private var meta: String {
        var parts = [T("folders.minutes", max(1, Int((conversation.duration / 60).rounded())))]
        if let folder = conversation.folder { parts.append(folder.name) }
        return parts.joined(separator: " · ")
    }
}

/// Sprecherspur: dünner Streifen, der zeigt, wer wann sprach (erste Stimme Kopiertinte, zweite fast schwarz, sonst grau).
/// Breite proportional zur Gesprächslänge (längstes Gespräch = volle Breite wäre zu unruhig, daher feste Breite).
struct SpeakerStrip: View {
    let segments: [Segment]
    let duration: Double

    var body: some View {
        let parts = Self.parts(segments)
        GeometryReader { geo in
            HStack(spacing: 3) {
                ForEach(parts.indices, id: \.self) { i in
                    Capsule()
                        .fill(Self.color(parts[i].voice))
                        .frame(width: max(4, (geo.size.width - CGFloat(parts.count - 1) * 3) * parts[i].share))
                }
            }
        }
        .accessibilityHidden(true)
    }

    /// Fasst aufeinanderfolgende Abschnitte derselben Stimme zusammen (höchstens 12 Stücke).
    static func parts(_ segments: [Segment]) -> [(voice: Int, share: CGFloat)] {
        var order: [String] = []
        var runs: [(voice: Int, length: Double)] = []
        for seg in segments {
            let key = seg.speaker ?? "?"
            if seg.speaker != nil, !order.contains(key) { order.append(key) }
            let voice = seg.speaker == nil ? 2 : min(2, order.firstIndex(of: key) ?? 2)
            let length = max(0.5, seg.end - seg.start)
            if let last = runs.last, last.voice == voice { runs[runs.count - 1].length += length } else { runs.append((voice: voice, length: length)) }
        }
        if runs.isEmpty { return [(voice: 2, share: 1)] }
        while runs.count > 12 {
            let i = runs.indices.dropLast().min { runs[$0].length + runs[$0 + 1].length < runs[$1].length + runs[$1 + 1].length } ?? 0
            runs[i].length += runs[i + 1].length
            runs.remove(at: i + 1)
        }
        let total = runs.reduce(0) { $0 + $1.length }
        return runs.map { (voice: $0.voice, share: CGFloat($0.length / total)) }
    }

    static func color(_ voice: Int) -> Color {
        switch voice {
        case 0: return AppRecipe.Palette.brick
        case 1: return AppRecipe.Palette.voice2
        default: return AppRecipe.Palette.voice3
        }
    }
}

/// Aufnahmeknopf mit dem Zeilen-Zeichen (senkrechter Strich + Punkt) auf Kopiertinte, Ecken 14 statt rund.
struct RecordKey: View {
    var size: CGFloat = 56

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
            .fill(AppRecipe.Palette.brick)
            .frame(width: size, height: size)
            .overlay(LineMark(height: size * 0.32).foregroundStyle(.white))
            .accessibilityHidden(true)
    }
}

/// Das Zeilen-Zeichen: senkrechter Strich (die Zeitspalte) und ein Punkt (das gesagte Wort).
struct LineMark: View {
    var height: CGFloat

    var body: some View {
        HStack(alignment: .bottom, spacing: height * 0.22) {
            Capsule().frame(width: max(2, height * 0.16), height: height)
            Circle().frame(width: height * 0.3, height: height * 0.3)
        }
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
