import SwiftUI
import SwiftData
import PhotoCore

/// Startseite: große Überschrift, „Heute 2 Gespräche“, darunter die Gespräche nach Tagen mit ihrem Gesprächsband.
/// Alles steht an einer linken Kante (20 pt). Aufgenommen wird nur über den großen Knopf in der Menüleiste.
struct ConversationsView: View {
    @Binding var path: [Conversation]
    /// Was nach einem Absturz gerettet wurde (leer = kein Hinweis).
    var rescued = Rescue.Report()
    var onRetryRescue: () -> Void = {}
    var onDismissRescued: () -> Void = {}
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openPlus) private var openPlus
    /// Vor dem Löschen wird gefragt: Der Ton lässt sich nicht zurückholen.
    @State private var toDelete: Conversation?
    @State private var deleteFailed = false
    @State private var now = Date.now
    @State private var pack = SpeechPack()
    /// Das Angebot stand schon da: Dann sagt die Karte auch, dass das Paket geladen ist.
    @State private var packWasOffered = false
    @AppStorage("wortlaut.packOfferClosed") private var isPackOfferClosed = false
    @AppStorage("wortlaut.language") private var language = ""
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack(path: $path) {
            List {
                header.plainRow(top: 12, bottom: 6)
                if rescued != Rescue.Report() { rescuedNote.plainRow(top: 6, bottom: 8) }
                if showsAllowance {
                    allowanceLine.plainRow(bottom: 6)
                }
                if showsPack { packNote.plainRow(top: 6, bottom: 8) }
                if conversations.isEmpty {
                    emptyState.plainRow(top: 44)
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
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button { toDelete = conversation } label: { Label(T("transcript.delete"), systemImage: "trash") }
                                .tint(P.danger)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .coversStatusBar()
            .keepsToday($now)
            .task(id: conversations.isEmpty ? "" : recognitionLanguage) { await checkPack() }
            .onChange(of: pack.isOffered) { _, isOffered in if isOffered { packWasOffered = true } }
            .navigationDestination(for: Conversation.self) { TranscriptView(conversation: $0) }
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("transcript.delete.title"), isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }),
                                titleVisibility: .visible, presenting: toDelete) { item in
                Button(T("transcript.delete.confirm"), role: .destructive) { delete(item) }
            }
            .alert(T("me.delete.failed"), isPresented: $deleteFailed) { Button(T("common.ok")) {} }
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
        let count = conversations.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: now) }.count
        switch count {
        case 0: return T("home.today.none")
        case 1: return T("home.today.one")
        default: return T("home.today", count)
        }
    }

    private var rescuedNote: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 10) {
                if rescued.rescued > 0 {
                    note(rescued.rescued == 1 ? T("home.rescued.one") : T("home.rescued", rescued.rescued), T("home.rescued.body"))
                }
                if rescued.waiting > 0 {
                    note(T("rescue.waiting.title"), T("rescue.waiting.body"))
                    Button(T("common.retry"), action: onRetryRescue)
                        .buttonStyle(.plain)
                        .font(.subheadline.weight(.semibold)).foregroundStyle(P.brick)
                        .frame(minHeight: 36)
                }
                if rescued.lost > 0 { note(T("rescue.lost.title"), T("rescue.lost.body")) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            closeButton(onDismissRescued)
        }
        .paperCard()
    }

    private func closeButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                .frame(width: 44, height: 44, alignment: .topTrailing).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("rec.close"))
    }

    // MARK: Sprachpaket (ab iOS 26)

    private var recognitionLanguage: String { language.isEmpty ? Recorder.preferredLanguage : language }

    /// Nach der ersten Aufnahme einmal anbieten; geschlossen bleibt es weg (unter „Ich“ steht es weiter).
    private var showsPack: Bool {
        !isPackOfferClosed && !conversations.isEmpty && (pack.isOffered || (packWasOffered && pack.state == .ready))
    }

    private var packNote: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                if pack.state == .ready {
                    Text(T("pack.done")).font(.body).foregroundStyle(P.ink)
                } else {
                    note(T("pack.title"), T("pack.body"))
                    SpeechPackButton(pack: pack)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            closeButton { isPackOfferClosed = true }
        }
        .paperCard()
    }

    private func checkPack() async {
        let defaults = UserDefaults.standard
        // Bildschirmfotos: nur mit `-shotPack YES`.
        if defaults.bool(forKey: "seedDemo") {
            if defaults.bool(forKey: "shotPack") { pack = SpeechPack(state: .available) }
            return
        }
        guard !conversations.isEmpty, !isPackOfferClosed else { return }
        await pack.check(recognitionLanguage)
    }

    private func note(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.headline).foregroundStyle(P.ink)
            Text(detail).font(.subheadline).foregroundStyle(P.muted)
        }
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
            // Drei Handgriffe, die über eine gute Abschrift entscheiden.
            VStack(alignment: .leading, spacing: 0) {
                Text(T("home.tips")).font(AppRecipe.Typo.gantari(15, .semibold, relativeTo: .subheadline)).foregroundStyle(P.ink)
                    .padding(.bottom, 4)
                ForEach(Array([T("home.tip.1"), T("home.tip.2"), T("home.tip.3")].enumerated()), id: \.offset) { index, tip in
                    if index > 0 { Rectangle().fill(P.line).frame(height: 1) }
                    Text(tip).font(.body).foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 12)
                }
            }
            .padding(.top, 26)
        }
    }

    /// In den vollen Beispieldaten hätte der Nutzer Plus, dort fehlt die Zeile. `-demoCount 2` zeigt sie.
    private var showsAllowance: Bool {
        let defaults = UserDefaults.standard
        return !core.purchases.hasAccess && (!defaults.bool(forKey: "seedDemo") || defaults.integer(forKey: "demoCount") > 0)
    }

    private var allowanceLine: some View {
        let left = Allowance.leftThisWeek(dates: Allowance.counted(conversations.map(\.createdAt), logged: Allowance.logged()), now: now)
        return Button(action: openPlus) {
            Text(left == 0 ? T("home.left.none") : left == 1 ? T("home.left.one") : T("home.left", left))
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
            DayGroup(day: day, title: DayText.title(day, now: now), items: grouped[day] ?? [])
        }
    }

    private func delete(_ item: Conversation) {
        // Dasselbe Gespräch kann in einem anderen Bereich offen sein.
        NotificationCenter.default.post(name: Removal.willDelete, object: nil)
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            deleteFailed = !Removal.delete([item], context: context)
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
