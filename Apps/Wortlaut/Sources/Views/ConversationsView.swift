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
    @Environment(\.colorScheme) private var scheme
    /// Vor dem Löschen wird gefragt: Der Ton lässt sich nicht zurückholen.
    @State private var toDelete: Conversation?
    @State private var deleteFailed = false
    @State private var now = AppClock.now
    @State private var pack = SpeechPack()
    /// Das Angebot stand schon da: Dann sagt die Karte auch, dass das Paket geladen ist.
    @State private var packWasOffered = false
    @AppStorage("wortlaut.packOfferClosed") private var isPackOfferClosed = false
    @AppStorage("wortlaut.language") private var language = ""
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
                homeTitle.frame(maxWidth: .infinity, alignment: .leading)
                Button(action: onImport) { HeadIcon(symbol: "square.and.arrow.down") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("home.import"))
                    .accessibilityIdentifier("home.import")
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
            if let highlight {
                SoundThread(band: band, ring: highlight.time, lane: ConversationBand.quietLane) {
                    VStack(alignment: .leading, spacing: 4) {
                        ThreadCaption(name: highlight.speaker.map { Speaker.display($0) } ?? T("home.unnamed"),
                                      detail: highlight.isMarked ? T("home.marked") : nil, isUnnamed: highlight.speaker == nil)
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

    /// Leerer Start: Das Foto zeigt den ersten Handgriff (iPhone in die Mitte), darunter, wo es losgeht und was gratis ist,
    /// dann drei Handgriffe für eine gute Abschrift.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Unten bündig und nur oben beschnitten: Das iPhone auf dem Tisch muss zu sehen sein.
            Color.clear.aspectRatio(353 / 200, contentMode: .fit)
                .overlay(alignment: .bottom) { Image("Gespraech").resizable().scaledToFill() }
                // Im Dunkeln blendet das helle Zimmer sonst; das schwarze iPhone muss erkennbar bleiben.
                .overlay { Color.black.opacity(scheme == .dark ? 0.12 : 0) }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityHidden(true)
            Text(T("home.empty.title"))
                .typo(28, .semibold, relativeTo: .title).foregroundStyle(P.ink)
                .bigTitle()
                .padding(.top, 14)
            Text(T("home.empty.body")).font(.body).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            Button(action: onImport) {
                Text(T("home.import"))
                    .font(.body.weight(.semibold)).foregroundStyle(P.ink)
                    .underline()
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showsAllowance { allowanceLine }
            Text(T("home.tips")).typo(19, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                .keepsWordsWhole()
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, showsAllowance ? 8 : 20)
            tip("mic", T("home.tip.1"))
            tipLine
            tip("iphone.slash", T("home.tip.2"))
            tipLine
            tip("flag", T("home.tip.3"))
        }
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
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var tipLine: some View { Rectangle().fill(P.line).frame(height: 1).padding(.leading, 40) }

    /// In den vollen Beispieldaten hätte der Nutzer Plus, dort fehlt die Zeile. `-demoCount 2` zeigt sie.
    private var showsAllowance: Bool {
        !core.purchases.hasPlus && !DemoData.showsPlus
    }

    private var allowanceLine: some View {
        let left = Allowance.leftThisWeek(dates: Allowance.counted(conversations.map(\.countedAt), logged: Allowance.logged()), now: now)
        return Button(action: openPlus) {
            Text(left == 0 ? T("home.left.none") : left == 1 ? T("home.left.one") : T("home.left", left))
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
            deleteFailed = !Removal.delete([item], context: context)
        }
    }
}
