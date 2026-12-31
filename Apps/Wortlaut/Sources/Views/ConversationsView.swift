import SwiftUI
import SwiftData
import PhotoCore

/// Startseite: große Überschrift, darunter das neueste Gespräch mit Streifen und dem Satz, um den es ging, dann die älteren als
/// ruhige Zeilen, jede mit ihrem markierten Satz und ihrem eigenen kleinen Streifen. Alles steht an einer linken Kante (20 pt). Aufgenommen wird nur über „Aufnehmen“ in der Menüleiste.
struct ConversationsView: View {
    @Binding var path: NavigationPath
    /// Was nach einem Absturz gerettet wurde (leer = kein Hinweis).
    var rescued = Rescue.Report()
    var onRetryRescue: () -> Void = {}
    var onDismissRescued: () -> Void = {}
    /// „Tonaufnahme übernehmen“: eine Datei wählen.
    var onImport: () -> Void = {}
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openPlus) private var openPlus
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Vor dem Löschen wird gefragt: Der Ton lässt sich nicht zurückholen.
    @State private var toDelete: Conversation?
    @State private var deleteFailed = false
    @State private var now = AppClock.now
    @State private var pack = SpeechPack()
    /// Das Angebot stand schon da: Dann sagt die Karte auch, dass das Paket geladen ist.
    @State private var packWasOffered = false
    @AppStorage("wortlaut.packOfferClosed") private var isPackOfferClosed = false
    @AppStorage("wortlaut.language") private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]

    private typealias P = AppRecipe.Palette

    var body: some View {
        ScrollViewReader { proxy in
            list
                // Nur für Bildschirmfotos: `-shotScrolled YES` zeigt den Satz des neuesten Gesprächs ganz (größte Schrift).
                .task {
                    guard UserDefaults.standard.bool(forKey: "shotScrolled") else { return }
                    try? await Task.sleep(for: .milliseconds(500))
                    proxy.scrollTo("newest", anchor: .bottom)
                }
        }
    }

    private var list: some View {
        List {
            HStack(alignment: .center, spacing: 12) {
                homeTitle.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                // Auf der leeren Seite steht es ausgeschrieben als Zeile.
                if !conversations.isEmpty {
                    Button(action: onImport) { HeadIcon(symbol: "square.and.arrow.down") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("home.import"))
                        .accessibilityIdentifier("home.import")
                }
            }
            .plainRow(top: 12, bottom: 6)
            if rescued != Rescue.Report() { rescuedNote.plainRow(top: 6, bottom: 8) }
            if showsPack { packNote.plainRow(top: 6, bottom: 8) }
            if conversations.isEmpty {
                emptyState.plainRow(top: 6, bottom: 8)
            }
            if let newest = conversations.first {
                openButton(newest) { newestEntry(newest) }.plainRow(top: 16, bottom: 22).id("newest")
                ForEach(conversations.dropFirst()) { conversation in
                    openButton(conversation) { ConversationRow(conversation: conversation, now: now) }.plainRow()
                }
                if showsAllowance { allowanceLine.plainRow(top: conversations.count > 1 ? 10 : 0, bottom: 12) }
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
        .confirmationDialog(T("transcript.delete.title"), isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }),
                            titleVisibility: .visible, presenting: toDelete) { item in
            Button(T("transcript.delete.confirm"), role: .destructive) { delete(item) }
        }
        .alert(T("me.delete.failed"), isPresented: $deleteFailed) { Button(T("common.ok")) {} }
    }

    /// Wächst als einzige Hauptüberschrift bis zur größten Stufe mit: Darunter wächst auch der Satz so weit.
    private var homeTitle: some View {
        FitText(text: T("home.title"), size: 34, weight: .semibold, style: .largeTitle, inset: 56).foregroundStyle(P.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private func openButton<Row: View>(_ conversation: Conversation, @ViewBuilder label: () -> Row) -> some View {
        Button { path.append(conversation) } label: { label() }
            .buttonStyle(.plain)
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button { toDelete = conversation } label: { Image(systemName: "trash") }
                    .accessibilityLabel(T("transcript.delete"))
                    .tint(P.danger)
            }
    }

    /// Das neueste Gespräch: Der Faden führt von der markierten Stelle zu ihrem Satz.
    private func newestEntry(_ conversation: Conversation) -> some View {
        let band = BandCache.band(for: conversation)
        let highlight = BandCache.highlight(for: conversation)
        let clock = BandCache.highlightStart(for: conversation).map { TimeText.clock($0) }
        return VStack(alignment: .leading, spacing: 0) {
            ConversationHeading(conversation: conversation, now: now, isLarge: true)
            if !typeSize.isAccessibilitySize {
                HStack(alignment: .top, spacing: 12) {
                    BandLegend(people: BandCache.people(for: conversation))
                    Text(DurationText.full(conversation.duration)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                        .lineLimit(1).fixedSize()
                }
                .padding(.top, 4)
            }
            if let highlight, LookVariant.shown(lookRaw) == .bold {
                BubbleOverBand(band: band, time: highlight.time, caption: Self.caption(of: highlight, clock: clock),
                               text: BandCache.highlightWhole(for: conversation) ?? highlight.text, isMarked: highlight.isMarked)
                    .padding(.top, 12)
            } else if let highlight {
                SoundThread(band: band, ring: highlight.time, lane: ConversationBand.quietLane) {
                    VStack(alignment: .leading, spacing: 4) {
                        ThreadCaption(name: highlight.speaker.map { Speaker.display($0) } ?? T("home.unnamed"),
                                      detail: [clock, highlight.isMarked ? T("home.marked") : nil].compactMap { $0 }.joined(separator: ", "),
                                      isUnnamed: highlight.speaker == nil)
                        // Bei größter Schrift vier Zeilen: Darunter bleibt das nächste Gespräch angeschnitten zu sehen.
                        ThreadSentence(text: highlight.text, size: 26)
                            .lineLimit(typeSize.isAccessibilitySize ? 4 : nil)
                    }
                }
                .padding(.top, 15)
            } else {
                ConversationBand(band: band, lane: ConversationBand.quietLane).padding(.top, 15)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    /// „Dr. Brandt, 02:06, markiert“ über dem Satz in der Sprechblase. „markiert“ steht nur an einer markierten Stelle.
    static func caption(of highlight: Highlight, clock: String?) -> String {
        let name: String = highlight.speaker.map { Speaker.display($0) } ?? T("home.unnamed")
        let mark: String? = highlight.isMarked ? T("home.marked") : nil
        let parts: [String?] = [name, clock, mark]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }

    private var rescuedNote: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                if rescued.rescued > 0 {
                    note(rescued.rescued == 1 ? T("home.rescued.one") : T("home.rescued", rescued.rescued), T("home.rescued.body"))
                }
                if rescued.waiting > 0 {
                    // Ausführlich steht es im Gespräch selbst.
                    note(T("home.waiting.title"), T("home.waiting.body"))
                    Button(T("common.retry"), action: onRetryRescue)
                        .buttonStyle(.plain)
                        .font(.subheadline.weight(.semibold)).foregroundStyle(P.ink).underline()
                        .frame(minHeight: 44)
                }
                if rescued.lost > 0 { note(T("rescue.lost.title"), T("rescue.lost.body")) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topTrailing) { closeButton(onDismissRescued) }
        .paperCard()
    }

    private func closeButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                .iconSize()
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
        VStack(alignment: .leading, spacing: 2) {
            if pack.state == .ready {
                Text(T("pack.done")).font(.body).foregroundStyle(P.ink).padding(.trailing, Self.closeRoom)
            } else {
                note(T("home.pack.title"), T("home.pack.body"))
                SpeechPackButton(pack: pack)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topTrailing) { closeButton { isPackOfferClosed = true } }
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

    /// So viel Platz lässt die Titelzeile dem Kreuz; der Text darunter nutzt die ganze Breite.
    private static let closeRoom: CGFloat = 32

    private func note(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.headline).foregroundStyle(P.ink).padding(.trailing, Self.closeRoom)
            Text(detail).font(.subheadline).foregroundStyle(P.muted)
        }
    }

    /// Leerer Start: was zu tun ist, darunter an einem Beispiel, was daraus wird. Dann als Zeilen, was man sonst noch tun kann, und zuletzt
    /// drei Handgriffe für eine gute Abschrift. Linien und Pfeile haben nur die Zeilen zum Tippen.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("home.empty.title"))
                .typo(28, .semibold, relativeTo: .title).foregroundStyle(P.ink)
                .bigTitle()
            Text(T("home.empty.body")).font(.body).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            // In einer Karte, damit es niemand für ein eigenes Gespräch hält.
            ExampleThread(size: 20, isShort: true, lane: ConversationBand.quietLane, inset: 32)
                .paperCard(padding: 16)
                .padding(.top, 18)
            VStack(spacing: 0) {
                emptyRow(T("home.import"), action: onImport).accessibilityIdentifier("home.import")
                if showsAllowance {
                    Rectangle().fill(P.line).frame(height: 1)
                    emptyRow(allowanceText, action: openPlus)
                }
            }
            .overlay(alignment: .bottom) { Rectangle().fill(P.line).frame(height: 1) }
            .padding(.top, 8)
            Text(T("home.tips")).typo(19, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                .keepsWordsWhole()
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 22).padding(.bottom, 4)
            tip("mic", T("home.tip.1"))
            tip("iphone.slash", T("home.tip.2"))
            tip("flag", T("home.tip.3"))
        }
    }

    /// Zeile zum Tippen wie im Profil: links das Wort, rechts der Pfeil.
    private func emptyRow(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title).font(.body).foregroundStyle(P.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(P.muted).iconSize()
                    .frame(width: 16)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
        }
        // Zwei Knöpfe in einer Listenzeile: Ohne eigenen Stil löste jeder Tipp beide aus.
        .buttonStyle(.plain)
    }

    private func tip(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Group {
                if symbol == "flag" {
                    FlagKey().frame(width: 13, height: 20).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 3 }
                } else {
                    Image(systemName: symbol).font(.system(size: 19))
                }
            }
            .foregroundStyle(P.muted).frame(width: 24)
            .accessibilityHidden(true)
            Text(text).font(.body).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// In den vollen Beispieldaten hätte der Nutzer Plus, dort fehlt die Zeile. `-demoCount 2` zeigt sie.
    private var showsAllowance: Bool {
        !core.purchases.hasPlus && !DemoData.showsPlus
    }

    private var allowanceText: String {
        let left = Allowance.leftThisWeek(dates: Allowance.counted(conversations.map(\.countedAt), logged: Allowance.logged()), now: now)
        return left == 0 ? T("home.left.none") : left == 1 ? T("home.left.one") : T("home.left", left)
    }

    private var allowanceLine: some View {
        Button(action: openPlus) {
            Text(allowanceText)
                .font(.subheadline).foregroundStyle(P.muted)
                .underline()
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func delete(_ item: Conversation) {
        // Dasselbe Gespräch kann in einem anderen Bereich offen sein.
        NotificationCenter.default.post(name: Removal.willDelete, object: nil)
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            // Die Zeilen darunter rücken nach, statt zu springen.
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) { deleteFailed = !Removal.delete([item], context: context) }
        }
    }
}
