import SwiftUI
import SwiftData
import PhotoCore

/// Abschrift: großer Titel, darunter fest das Gesprächsband mit Zeiger, die Abspieltasten und die Reiter.
/// Beim Blättern wandert der Zeiger mit, ein Tipp ins Band springt an die Stelle. Links steht je Absatz nur die Zeit,
/// rechts der Name über dem Text; die senkrechte Linie trägt die Farbe der Stimme wie im Band.
struct TranscriptView: View {
    @Bindable var conversation: Conversation
    var startAt: Double?
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openPlus) private var openPlus
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @State private var player = Player()
    /// Einmal gelesen statt bei jedem Zeichnen (die Absätze liegen als JSON im Gespräch).
    @State private var segments: [Segment] = []
    @State private var gaps: [Gap] = []
    /// Frühere Fassungen, neueste zuerst.
    @State private var versions: [TranscriptVersion] = []
    /// Der Ton liegt noch in Teilstücken (Absturzschutz) und ist noch nicht zusammengesetzt.
    @State private var audioWaits = false
    @State private var isRestoring = false
    @State private var tab = Tab.text
    @State private var speakerFor: Segment?
    @State private var editing: Segment?
    @State private var renaming = false
    @State private var newTitle = ""
    @State private var confirmDelete = false
    @State private var shareItem: ShareFile?
    @State private var problem: String?
    @State private var summary = Work()
    @State private var confirmRedo = false
    @State private var paragraphToDelete: Segment?
    @State private var now = Date.now
    /// Abschreiben läuft weiter, wenn man diese Seite verlässt.
    private let work = TranscriptWork.shared
    @State private var scroll = ScrollMemory()

    enum Tab: Hashable { case text, summary, marked }
    private typealias P = AppRecipe.Palette
    private static let space = "transcript"
    /// Unterhalb dieser Höhe beginnt der gelesene Text (Band und Reiter stehen darüber fest).
    private static let readingLine: CGFloat = 190

    /// Läuft gerade etwas Längeres? `share` = Fortschritt 0…1.
    struct Work {
        var task: Task<Void, Never>?
        var share: Double = 0
        var isRunning: Bool { task != nil }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    titleBlock
                        .padding(.horizontal, AppRecipe.margin)
                        .padding(.bottom, 14)
                    Section {
                        VStack(alignment: .leading, spacing: 0) {
                            if isRewriting { redoProgress }
                            if audioWaits { waitingNote }
                            switch tab {
                            case .text: textList
                            case .marked: markedList
                            case .summary: summaryBlock
                            }
                        }
                        .padding(.horizontal, AppRecipe.margin)
                        .padding(.top, 10)
                        .padding(.bottom, 24)
                    } header: {
                        stickyHeader(proxy)
                    }
                }
                .background(GeometryReader { geo in
                    Color.clear.preference(key: ParagraphFrames.self,
                                           value: ParagraphFrames.Value(offset: geo.frame(in: .named(Self.space)).minY, frames: []))
                })
                .onPreferenceChange(ParagraphFrames.self) { value in follow(value) }
            }
            .coordinateSpace(name: Self.space)
            // Deckt den Bereich unter Uhr und Navigation ab, sonst scheint der Text dort beim Blättern durch.
            .overlay(alignment: .top) { Color.clear.frame(height: 1).background(P.paper, ignoresSafeAreaEdges: .top) }
            .onAppear {
                reload()
                player.load(conversation.audioURL, fallbackDuration: conversation.duration)
                // Direkt nach „Stopp“ liegen die Teilstücke noch kurz da; gewartet wird nur, wenn die Tondatei selbst nicht lesbar ist.
                audioWaits = (conversation.recordingID.map { RescueStore.standard.hasParts($0) } ?? false)
                    && conversation.audioURL.flatMap { RescueStore.readableLength(of: $0) } == nil
                prepareForScreenshots()
                // `-shotTime <Sekunden>` nur für Bildschirmfotos.
                let shot = UserDefaults.standard.double(forKey: "shotTime")
                if let target = startAt ?? (shot > 0 ? shot : nil) {
                    player.seek(to: target)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { jump(to: target, proxy) }
                }
            }
            .task(id: work.isRecording ? nil : work.messages[conversation.id]) { showWorkMessage() }
            .onChange(of: conversation.segmentsData) { _, _ in reload() }
            .onChange(of: conversation.gapsData) { _, _ in reload() }
        }
        .background(P.paper.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarItems }
        .toolbarRole(.editor)
        .keepsToday($now)
        .onDisappear {
            player.stop()
            summary.task?.cancel()
        }
        .onReceive(NotificationCenter.default.publisher(for: Player.stopAll)) { _ in player.pause() }
        .alert(problem ?? "", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button(T("common.ok")) {}
        }
        .sheet(isPresented: $confirmRedo) {
            RedoSheet(current: conversation.languageCode) { language in transcribeAgain(language) }
                .presentationDetents([.large])
        }
        .sheet(item: $speakerFor) { segment in
            SpeakerPicker(segment: segment, known: knownSpeakers) { name, scope in
                save(SpeakerScope.assign(name, to: segment.id, scope: scope, in: segments))
            }
            // Hoch genug für alle Zeilen, undurchsichtig, damit der Aufnahmeknopf nicht durchscheint.
            .presentationDetents([.fraction(0.65), .large])
            .presentationBackground(P.paper)
        }
        .sheet(item: $editing) { segment in
            EditSegmentView(text: segment.text) { text in correct(segment, text: text) } onDelete: { remove(segment) }
        }
        .sheet(item: $shareItem) { item in ShareSheet(url: item.url) }
        .alert(T("transcript.paragraph.title"), isPresented: Binding(get: { paragraphToDelete != nil }, set: { if !$0 { paragraphToDelete = nil } }),
               presenting: paragraphToDelete) { segment in
            Button(T("transcript.paragraph.delete"), role: .destructive) { remove(segment) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("transcript.paragraph.body"))
        }
        .alert(T("transcript.rename"), isPresented: $renaming) {
            TextField(T("transcript.rename.placeholder"), text: $newTitle)
            Button(T("common.save")) {
                let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { conversation.title = trimmed; persist() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("transcript.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("transcript.delete.confirm"), role: .destructive) { deleteConversation() }
        }
    }

    // MARK: Teile

    /// Großer Titel (Tipp benennt um) und „Gesundheit · Mo 14.12. · 09:10 · 19 Min.“.
    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(conversation.title)
                .font(AppRecipe.Typo.gantari(26, .semibold, relativeTo: .title))
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .onTapGesture { newTitle = conversation.title; renaming = true }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(T("transcript.rename"))
            Text(metaLine)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    private var metaLine: String {
        let date = conversation.createdAt
        var parts = [
            DayText.compact(date, now: now),
            date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale)),
            T("folders.minutes", max(1, Int((conversation.duration / 60).rounded())))
        ]
        if let folder = conversation.folder { parts.insert(folder.name, at: 0) }
        return parts.joined(separator: " · ")
    }

    /// Bleibt oben stehen: Gesprächsband, Abspieltasten und Reiter auf dem Seitengrund.
    private func stickyHeader(_ proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            PlayerBand(player: player, band: BandCache.band(for: conversation)) { jump(to: $0, proxy) }
            if !player.hasAudio {
                Text(conversation.audioFile.isEmpty ? T("player.noAudio") : audioWaits ? T("player.waiting") : T("player.missing"))
                    .font(.footnote).foregroundStyle(P.muted)
            }
            tabBar
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 4)
        .background(P.paper)
    }

    // MARK: Zeiger und Blättern

    /// Springt im Ton und im Text an eine Stelle.
    private func jump(to seconds: Double, _ proxy: ScrollViewProxy) {
        scroll.pausedUntil = .now.addingTimeInterval(0.8)
        player.seek(to: seconds)
        tab = .text
        guard let target = segments.last(where: { $0.start <= seconds + 0.01 }) ?? segments.first else { return }
        // Erst nach dem Neuzeichnen: Beim Wechsel aus „Markiert“ gibt es den Absatz sonst noch nicht.
        DispatchQueue.main.async {
            withAnimation(.easeInOut(duration: 0.25)) { proxy.scrollTo(target.id, anchor: UnitPoint(x: 0.5, y: 0.35)) }
        }
    }

    /// Der Zeiger folgt dem Blättern, solange nicht abgespielt wird.
    private func follow(_ value: ParagraphFrames.Value) {
        defer { scroll.offset = value.offset }
        guard tab == .text, !player.isPlaying, Date.now > scroll.pausedUntil,
              let last = scroll.offset, abs(value.offset - last) > 0.5 else { return }
        let reached = value.frames.filter { $0.top <= Self.readingLine }.max { $0.top < $1.top }
        guard let reached else { player.cue(to: 0); return }
        let share = min(1, max(0, (Self.readingLine - reached.top) / max(1, reached.height)))
        player.cue(to: reached.start + (reached.end - reached.start) * Double(share))
    }

    /// Reiter als Wörter, der gewählte fast schwarz und unterstrichen; darunter eine Haarlinie.
    private var tabBar: some View {
        VStack(spacing: 0) {
            // Bei großer Schrift passen drei Wörter nicht nebeneinander: dann seitlich schieben statt kürzen.
            ViewThatFits(in: .horizontal) {
                tabButtons
                ScrollView(.horizontal, showsIndicators: false) { tabButtons }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Rectangle().fill(P.line).frame(height: 1)
        }
    }

    private var tabButtons: some View {
        HStack(spacing: 20) {
            tabButton(T("transcript.tab.text"), .text)
            tabButton(T("transcript.tab.summary"), .summary)
            tabButton(markedTitle, .marked)
        }
    }

    private func tabButton(_ title: String, _ value: Tab) -> some View {
        let selected = tab == value
        return Button {
            tab = value
        } label: {
            Text(title)
                .font(AppRecipe.Typo.gantari(16, .semibold, relativeTo: .subheadline))
                .foregroundStyle(selected ? P.ink : P.muted)
                .lineLimit(1)
                .fixedSize()
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(selected ? P.ink : Color.clear).frame(height: 2)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? AccessibilityTraits.isSelected : AccessibilityTraits())
    }

    private var markedTitle: String {
        let count = segments.filter(\.marked).count
        return count > 0 ? T("transcript.tab.marked.n", count) : T("transcript.tab.marked")
    }

    @ViewBuilder
    private var textList: some View {
        if segments.isEmpty, !isRewriting {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("transcript.empty")).foregroundStyle(P.muted)
                if player.hasAudio {
                    Button(T("transcript.redo")) { confirmRedo = true }.buttonStyle(.primary)
                }
            }
            .padding(.top, 12)
        }
        if !segments.isEmpty, !hasNames { whoSpeaks }
        paragraphs(TranscriptEntry.list(segments, gaps: gaps))
    }

    private var hasNames: Bool { segments.contains { !($0.speaker ?? "").isEmpty } }

    /// Frisch aufgenommen: Eine Zeile statt „Wer?“ an jedem Absatz. Sobald ein Name vergeben ist, färbt sich das Band.
    private var whoSpeaks: some View {
        Button { speakerFor = segments.first } label: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { whoSpeaksTexts }
                VStack(alignment: .leading, spacing: 2) { whoSpeaksTexts }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.bottom, 4)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("transcript.whoSpeaks")
    }

    @ViewBuilder
    private var whoSpeaksTexts: some View {
        Text(T("transcript.whoSpeaks")).foregroundStyle(P.ink)
        Text(T("transcript.giveNames")).fontWeight(.semibold).foregroundStyle(P.brick)
    }

    private func paragraphs(_ shown: [TranscriptEntry]) -> some View {
        let named = hasNames
        let voices = Band.voices(in: segments)
        // Eigener LazyVStack: Bei stundenlangen Gesprächen wird nur gezeichnet, was zu sehen ist.
        return LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(shown) { entry in
                switch entry {
                case .paragraph(let segment): paragraph(segment, voice: Band.voice(of: segment, in: voices), named: named)
                case .gap(let gap):
                    GapRow(gap: gap, isFilling: work.isFilling(gap.id), canFill: player.hasAudio && !isBusy) { fill(gap) }
                }
            }
        }
    }

    private func paragraph(_ segment: Segment, voice: Band.Voice, named: Bool) -> some View {
        ParagraphRow(segment: segment, voice: voice, showsWho: named, player: player, onSpeaker: { speakerFor = segment })
            .background(GeometryReader { geo in
                let frame = geo.frame(in: .named(Self.space))
                Color.clear.preference(key: ParagraphFrames.self, value: ParagraphFrames.Value(offset: 0, frames: [
                    ParagraphFrames.Item(start: segment.start, end: segment.end, top: frame.minY, height: frame.height)
                ]))
            })
            .id(segment.id)
            .contextMenu {
                Button(segment.marked ? T("transcript.unmark") : T("transcript.mark"), systemImage: "flag") {
                    toggleMark(segment)
                }
                Button(T("transcript.speaker"), systemImage: "person.crop.circle") { speakerFor = segment }
                Button(T("transcript.edit"), systemImage: "pencil") { editing = segment }
                Button(T("transcript.copy"), systemImage: "doc.on.doc") { UIPasteboard.general.string = segment.text }
                Button(T("transcript.paragraph.delete"), systemImage: "trash", role: .destructive) { paragraphToDelete = segment }
            }
    }

    /// Zeit in der Randspalte mit zweistelligen Minuten („07:36“), ab einer Stunde „1:07:36“.
    static func columnTime(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    @ViewBuilder
    private var markedList: some View {
        let marked = segments.filter(\.marked)
        if marked.isEmpty {
            Text(T("transcript.marked.empty")).foregroundStyle(P.muted).padding(.top, 12)
        } else {
            paragraphs(marked.map(TranscriptEntry.paragraph))
        }
    }

    /// Nach einem Absturz bei vollem Speicher: Der Ton ist sicher, aber noch nicht abspielbar.
    private var waitingNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("rescue.waiting.title")).font(.headline).foregroundStyle(P.ink)
            Text(T("rescue.waiting.body")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(isRestoring ? T("rec.state.finishing") : T("common.retry")) { restoreAudio() }
                .font(.subheadline.weight(.semibold)).foregroundStyle(P.brick)
                .frame(minHeight: 36)
                .disabled(isRestoring)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperCard()
        .padding(.vertical, 10)
    }

    private var redoProgress: some View {
        VStack(alignment: .leading, spacing: 8) {
            let share = work.job?.share ?? 0
            Text(T("transcript.redo.working", Int((share * 100).rounded()))).font(.subheadline).monospacedDigit().foregroundStyle(P.ink)
            ProgressView(value: share).tint(P.brick)
            Button(T("common.cancel")) { work.cancel() }
                .font(.subheadline.weight(.semibold)).foregroundStyle(P.brick)
                .frame(minHeight: 36)
        }
        .paperCard()
        .padding(.vertical, 10)
    }

    @ViewBuilder
    private var summaryBlock: some View {
        if let text = conversation.summary, !text.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                if conversation.isSummaryOutdated == true {
                    Text(T("summary.outdated")).font(.subheadline).foregroundStyle(P.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(Array(SummaryLine.parse(text).enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        if line.isBullet {
                            Circle().fill(P.brick).frame(width: 6, height: 6).alignmentGuide(.firstTextBaseline) { $0[.bottom] + 3 }
                        }
                        Text(line.text)
                            .font(.body).monospacedDigit()
                            .fontWeight(line.isBullet ? .regular : .semibold)
                            .foregroundStyle(P.ink)
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Label(T("summary.onDevice"), systemImage: "lock").font(.footnote).foregroundStyle(P.muted)
                    .padding(.top, 8)
                if OnDeviceSummary.isAvailable {
                    Button(summary.isRunning ? summaryProgress : T("summary.again")) { makeSummary() }
                        .font(.subheadline.weight(.semibold)).foregroundStyle(P.brick)
                        .frame(minHeight: 36)
                        .disabled(summary.isRunning)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 10)
        } else if OnDeviceSummary.isAvailable {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("summary.available")).foregroundStyle(P.muted)
                Button {
                    makeSummary()
                } label: {
                    HStack {
                        if summary.isRunning { ProgressView().tint(P.onBrick) }
                        Text(summary.isRunning ? summaryProgress : T("summary.make"))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
                .disabled(summary.isRunning || segments.isEmpty)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
            .padding(.top, 8)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("summary.unavailable.title")).font(.headline).foregroundStyle(P.ink)
                Text(T("summary.unavailable.body")).font(.subheadline).foregroundStyle(P.muted)
                Button(T("summary.showMarked")) { tab = .marked }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(P.brick)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
            .padding(.top, 8)
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Section(T("export.title")) {
                    ForEach(ExportFormat.allCases) { format in
                        Button(format.title, systemImage: format.symbol) { share(format) }
                            .disabled(format == .audio && conversation.audioURL == nil)
                    }
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.body.weight(.medium))
                    .foregroundStyle(P.ink)
            }
            .accessibilityLabel(T("export.title"))
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button(T("transcript.rename"), systemImage: "pencil") { newTitle = conversation.title; renaming = true }
                if player.hasAudio, !isBusy {
                    Button(T("transcript.redo"), systemImage: "arrow.clockwise") { confirmRedo = true }
                }
                if !versions.isEmpty, !isBusy {
                    if versions.count == 1 {
                        Button(T("transcript.previous"), systemImage: "arrow.uturn.backward") { replace(with: versions[0]) }
                    } else {
                        Menu(T("transcript.previous"), systemImage: "arrow.uturn.backward") {
                            ForEach(Array(versions.enumerated()), id: \.offset) { _, version in
                                Button(Self.versionTitle(version, now: now)) { replace(with: version) }
                            }
                        }
                    }
                }
                Menu(T("transcript.moveTo")) {
                    Button(T("folders.none")) { conversation.folder = nil; persist() }
                    ForEach(folders) { folder in
                        Button(folder.name) { conversation.folder = folder; persist() }
                    }
                }
                Button(T("transcript.delete"), systemImage: "trash", role: .destructive) { confirmDelete = true }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.medium))
                    .foregroundStyle(P.ink)
            }
            .accessibilityLabel(T("common.more"))
        }
    }

    // MARK: Handlungen

    private var knownSpeakers: [String] {
        var seen = Set<String>()
        var names = [Speaker.me]
        seen.insert(names[0])
        for segment in segments {
            if let name = segment.speaker, !name.isEmpty, seen.insert(name).inserted { names.append(name) }
        }
        return names
    }

    private func update(_ segment: Segment, change: (inout Segment) -> Void) {
        var changed = segments
        guard let index = changed.firstIndex(where: { $0.id == segment.id }) else { return }
        change(&changed[index])
        save(changed)
    }

    /// An diesem Gespräch wird gerade geschrieben. (Läuft ein anderes, sagt das erst der Tipp.)
    private var isBusy: Bool { work.job.map { $0.id == conversation.id } ?? false }
    private var isRewriting: Bool { work.isRewriting(conversation.id) }

    /// Von Hand Korrigiertes lässt sich nicht neu erzeugen; der Vermerk schützt diese Fassung beim Neuschreiben.
    private func correct(_ segment: Segment, text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean != segment.text else { return }
        conversation.isHandEdited = true
        update(segment) { $0.text = clean }
    }

    private func remove(_ segment: Segment) {
        conversation.isHandEdited = true
        save(segments.filter { $0.id != segment.id })
    }

    private func toggleMark(_ segment: Segment) {
        let changed = Marks.toggle(segment.id, in: segments, times: conversation.markTimes)
        conversation.markTimes = changed.times
        save(changed.segments)
    }

    /// „Heute, 14:05“ oder „22. Dez., 14:05, von Hand korrigiert“.
    static func versionTitle(_ version: TranscriptVersion, now: Date) -> String {
        guard let saved = version.savedAt else { return T("transcript.version.older") }
        let time = saved.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale))
        let when = DayText.short(saved, now: now) + ", " + time
        return version.isHandEdited == true ? T("transcript.version.byHand", when) : when
    }

    private func save(_ changed: [Segment]) {
        segments = changed
        conversation.segments = changed
        persist()
    }

    /// Speichert und sagt es, wenn das nicht geht.
    @discardableResult
    private func persist() -> Bool {
        do { try context.save(); return true } catch { problem = T("save.failed"); return false }
    }

    private func reload() {
        segments = conversation.segments
        gaps = conversation.gaps
        versions = conversation.previousVersions
    }

    /// Setzt eine neue Fassung ein. Lässt sie sich nicht speichern, bleibt die bisherige.
    private func replace(with version: TranscriptVersion) {
        conversation.replaceTranscript(with: version)
        if (try? context.save()) == nil {
            context.rollback()
            problem = T("save.failed")
        }
        reload()
    }

    private func restoreAudio() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let done = await Rescue.retry(conversation, context: context)
            isRestoring = false
            audioWaits = !done
            if done { player.load(conversation.audioURL, fallbackDuration: conversation.duration) } else { problem = T("rescue.waiting.body") }
            reload()
        }
    }

    /// Nur für automatische Bildschirmfotos.
    private func prepareForScreenshots() {
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "shotTab") == "summary" { tab = .summary }
        switch defaults.string(forKey: "shotSheet") {
        case "redo": confirmRedo = true
        case "speaker": speakerFor = segments.first
        case "delete": confirmDelete = true
        case "summaryError": problem = OnDeviceSummary.message(for: OnDeviceSummary.Failure.failed)
        default: break
        }
    }

    private func share(_ format: ExportFormat) {
        // Text und Ton immer gratis; PDF und Untertitel gehören zum Abo.
        if (format == .pdf || format == .srt) && !core.purchases.hasAccess {
            openPlus()
            return
        }
        if let url = Exporter.file(format, conversation: conversation, options: .saved) {
            shareItem = ShareFile(url: url)
        } else {
            problem = T("export.failed")
        }
    }

    private func makeSummary() {
        guard core.purchases.hasAccess else { openPlus(); return }
        guard !summary.isRunning else { return }
        let source = segments.map(\.text)
        let paragraphs = segments.map { ($0.speaker.map { Speaker.display($0) + ": " } ?? "") + $0.text }
        let language = conversation.languageCode
        summary.share = 0
        summary.task = Task { @MainActor in
            do {
                let text = try await OnDeviceSummary.summarize(paragraphs, languageCode: language) { step, steps in
                    summary.share = Double(step - 1) / Double(max(steps, 1))
                }
                conversation.summary = text
                // Wurde der Text währenddessen geändert, stimmt sie schon jetzt nicht mehr ganz.
                conversation.isSummaryOutdated = conversation.segments.map(\.text) != source
                persist()
            } catch is CancellationError {
            } catch {
                problem = OnDeviceSummary.message(for: error)
            }
            summary.task = nil
        }
    }

    private var summaryProgress: String {
        summary.share > 0 ? T("summary.working.share", Int((summary.share * 100).rounded())) : T("summary.working")
    }

    private func transcribeAgain(_ language: String) {
        player.pause()
        guard work.job == nil else { problem = T("transcript.redo.other"); return }
        tab = .text
        work.rewrite(conversation, languageCode: language, context: context)
    }

    private func fill(_ gap: Gap) {
        player.pause()
        guard work.job == nil else { problem = T("transcript.redo.other"); return }
        work.fill(gap, in: conversation, context: context)
    }

    /// Ergebnis eines Auftrags, der hier oder inzwischen im Hintergrund zu Ende ging.
    private func showWorkMessage() {
        guard !work.isRecording, let message = work.takeMessage(for: conversation.id) else { return }
        reload()
        problem = message
    }

    /// Erst die Ansicht schließen, dann löschen: SwiftData stürzt ab, wenn eine sichtbare Ansicht ein gelöschtes Objekt liest.
    private func deleteConversation() {
        player.stop()
        let target = conversation
        let context = context
        dismiss()
        NotificationCenter.default.post(name: Removal.willDelete, object: nil)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            if !Removal.delete([target], context: context) { NotificationCenter.default.post(name: Removal.didFail, object: nil) }
        }
    }
}

struct ShareFile: Identifiable {
    let url: URL
    var id: String { url.path }
}

/// Teilen-Fenster des Systems.
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        let folder = url.deletingLastPathComponent()
        // Fertig geteilt oder geschlossen: Die Kopie wird nicht mehr gebraucht. Wer nur Mail oder AirDrop abbricht, steht
        // wieder im Teilen-Fenster und braucht sie noch.
        controller.completionWithItemsHandler = { activity, completed, _, _ in
            if completed || activity == nil { try? FileManager.default.removeItem(at: folder) }
        }
        return controller
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Auswahl des Sprechers: bekannte Namen, neuer Name und wen der Name noch betrifft
/// (alle Absätze dieses Sprechers oder alle folgenden ohne Namen).
struct SpeakerPicker: View {
    let segment: Segment
    let known: [String]
    let onPick: (String?, SpeakerScope) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var newName = ""
    /// Bei schon benannten Absätzen meist eine Umbenennung (an), bei unbenannten nur auf Wunsch (aus).
    @State private var everywhere: Bool?

    private var current: String? { segment.speaker }
    private var isNamed: Bool { !(current ?? "").isEmpty }
    private var isEverywhere: Bool { everywhere ?? isNamed }
    private var scope: SpeakerScope { !isEverywhere ? .one : isNamed ? .sameName : .unnamedAfter }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    // Damit klar ist, um welchen Satz es geht: Die App erkennt Stimmen nicht selbst.
                    Text(AppLanguageChoice.quoted(TranscriptSearch.opening(segment.text, limit: 110)))
                        .foregroundStyle(AppRecipe.Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } header: {
                    Text(TranscriptView.columnTime(segment.start)).monospacedDigit()
                } footer: {
                    Text(T("speaker.byHand"))
                }
                Section {
                    ForEach(known, id: \.self) { name in
                        Button {
                            onPick(name, scope)
                            dismiss()
                        } label: {
                            HStack {
                                Text(Speaker.display(name)).foregroundStyle(AppRecipe.Palette.ink)
                                Spacer()
                                if name == current { Image(systemName: "checkmark") }
                            }
                        }
                    }
                }
                Section {
                    HStack {
                        TextField(T("speaker.new"), text: $newName)
                            .textInputAutocapitalization(.words)
                        Button(T("common.add")) {
                            let name = newName.trimmingCharacters(in: .whitespaces)
                            guard !name.isEmpty else { return }
                            onPick(Speaker.normalized(name), scope)
                            dismiss()
                        }
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                Section {
                    Toggle(isNamed ? T("speaker.everywhere") : T("speaker.unnamedAfter"),
                           isOn: Binding(get: { isEverywhere }, set: { everywhere = $0 }))
                        .tint(AppRecipe.Palette.brick)
                    if isNamed {
                        Button(T("speaker.remove"), role: .destructive) { onPick(nil, .one); dismiss() }
                    }
                }
            }
            .navigationTitle(T("transcript.whoSpeaks"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// „Abschrift neu erstellen“: was dabei passiert und in welcher Sprache erkannt wird (falls sie bei der Aufnahme falsch war).
struct RedoSheet: View {
    let onStart: (String) -> Void
    @State private var language: String
    @Environment(\.dismiss) private var dismiss
    private typealias P = AppRecipe.Palette

    init(current: String, onStart: @escaping (String) -> Void) {
        self.onStart = onStart
        _language = State(initialValue: current)
    }

    private var languages: [String] {
        ProfileView.languages.contains(language) ? ProfileView.languages : [language] + ProfileView.languages
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("transcript.redo.body")).foregroundStyle(P.ink).fixedSize(horizontal: false, vertical: true)
                }
                Section(T("transcript.redo.language")) {
                    ForEach(languages, id: \.self) { code in
                        Button { language = code } label: {
                            HStack {
                                Text(ProfileView.languageName(code)).foregroundStyle(P.ink)
                                Spacer()
                                if code == language { Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(P.brick) }
                            }
                            .contentShape(Rectangle())
                        }
                        .accessibilityAddTraits(code == language ? AccessibilityTraits.isSelected : AccessibilityTraits())
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(T("transcript.redo.go")) { dismiss(); onStart(language) }
                    .buttonStyle(.primary)
                    .padding(.horizontal, AppRecipe.margin)
                    .padding(.vertical, 12)
                    .background(P.paper)
                    .accessibilityIdentifier("redo.go")
            }
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .navigationTitle(T("transcript.redo"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
    }
}

/// Eine Lücke in der Abschrift: Zeit, was fehlt und warum. Fehlt nur der Text, lässt er sich hier nachholen.
struct GapRow: View {
    let gap: Gap
    let isFilling: Bool
    let canFill: Bool
    let onFill: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private typealias P = AppRecipe.Palette

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .top, spacing: 0))
        layout {
            Text(TranscriptView.columnTime(gap.start))
                .font(.footnote).monospacedDigit()
                .foregroundStyle(P.muted)
                .lineLimit(1)
                .frame(width: typeSize.isAccessibilitySize ? nil : 52, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(GapText.title(gap)).font(.system(.subheadline, weight: .semibold)).foregroundStyle(P.ink)
                Text(GapText.reason(gap)).font(.subheadline).foregroundStyle(P.muted)
                if gap.kind == .text {
                    Button(action: onFill) {
                        HStack(spacing: 8) {
                            if isFilling { ProgressView() }
                            Text(isFilling ? T("gap.filling") : T("gap.fill")).fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .foregroundStyle(P.brick)
                        .frame(minHeight: 36)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!canFill)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 14)
            .overlay(alignment: .leading) {
                // Gestrichelt statt durchgezogen: Hier spricht niemand.
                Line().stroke(P.muted, style: StrokeStyle(lineWidth: 1.5, dash: [3, 4])).frame(width: 3)
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("transcript.gap")
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            return path
        }
    }
}

/// Text eines Absatzes korrigieren.
struct EditSegmentView: View {
    @State var text: String
    let onSave: (String) -> Void
    /// Alles gelöscht und gesichert: Der leere Absatz soll nicht stehen bleiben.
    let onDelete: () -> Void
    @State private var confirmDelete = false
    @Environment(\.dismiss) private var dismiss
    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .font(.body)
                .foregroundStyle(P.ink)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, AppRecipe.margin - 5)
                .padding(.vertical, 12)
                .background(P.paper.ignoresSafeArea())
                .alert(T("transcript.paragraph.title"), isPresented: $confirmDelete) {
                    Button(T("transcript.paragraph.delete"), role: .destructive) { onDelete(); dismiss() }
                    Button(T("common.cancel"), role: .cancel) {}
                } message: {
                    Text(T("transcript.paragraph.body"))
                }
                .navigationTitle(T("transcript.edit"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.save")) {
                            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                confirmDelete = true
                            } else {
                                onSave(text)
                                dismiss()
                            }
                        }
                    }
                }
        }
    }
}

/// Ein Absatz: links die Zeit (Tipp spielt ab), Linie in der Farbe der Stimme, rechts der Name über dem Text und das
/// Fähnchen neben dem Namen. Eigene Ansicht, damit beim Abspielen nur die sichtbaren Absätze neu gezeichnet werden.
struct ParagraphRow: View {
    let segment: Segment
    let voice: Band.Voice
    /// „Wer?“ zeigen, solange erst ein Teil benannt ist.
    var showsWho = true
    let player: Player
    let onSpeaker: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private typealias P = AppRecipe.Palette
    private var name: String { segment.speaker.map(Speaker.display) ?? "" }

    private var isCurrent: Bool {
        player.isPlaying && player.currentTime >= segment.start && player.currentTime < segment.end + 0.3
    }

    var body: some View {
        // Bei sehr großer Schrift steht die Zeit über dem Absatz, sonst bliebe für den Text zu wenig Breite.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .top, spacing: 0))
        layout {
            Button {
                player.seek(to: segment.start)
                if !player.isPlaying { player.toggle() }
            } label: {
                Text(TranscriptView.columnTime(segment.start))
                    .font(.footnote).monospacedDigit()
                    .foregroundStyle(P.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: typeSize.isAccessibilitySize ? nil : 52, alignment: .leading)
                    .frame(minHeight: 28, alignment: .top)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("transcript.playFrom", TimeText.clock(segment.start)))
            VStack(alignment: .leading, spacing: 3) {
                if showsWho || !name.isEmpty || segment.marked {
                    HStack(spacing: 8) {
                        if showsWho || !name.isEmpty {
                            Button(action: onSpeaker) {
                                Text(name.isEmpty ? T("transcript.who") : name)
                                    .font(.system(.footnote, weight: .semibold))
                                    .foregroundStyle(name.isEmpty ? P.muted : P.ink)
                                    .lineLimit(1)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(name.isEmpty ? T("speaker.choose") : T("transcript.speaker") + ": " + name)
                        }
                        if segment.marked {
                            Image(systemName: "flag.fill")
                                .font(.caption2)
                                .foregroundStyle(P.ink)
                                .accessibilityLabel(T("transcript.marked"))
                        }
                    }
                }
                Text(segment.text)
                    // Fließtext in der Systemschrift: Sie liest sich über viele Seiten ruhiger als die Schrift der Überschriften.
                    .font(.body).monospacedDigit()
                    .foregroundStyle(P.ink)
                    // Keine Silbentrennung: Sie macht manche Absätze eine Zeile länger als gemessen und schneidet sie ab.
                    // Kopieren steht im Menü beim langen Druck (Textauswahl würde dieses Menü verdecken).
                    .environment(\.locale, Locale(identifier: "en"))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 14)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5, style: .continuous).fill(ConversationBand.color(voice)).frame(width: 3)
            }
        }
        .padding(.vertical, 8)
        .background {
            if isCurrent {
                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(P.marker).padding(.horizontal, -8)
            }
        }
    }
}

/// Wo die sichtbaren Absätze gerade stehen (für den Zeiger im Band).
struct ParagraphFrames: PreferenceKey {
    struct Item: Equatable {
        var start: Double
        var end: Double
        var top: CGFloat
        var height: CGFloat
    }

    struct Value: Equatable {
        /// Lage des gesamten Textes; ändert sich nur beim Blättern.
        var offset: CGFloat
        var frames: [Item]
    }

    static let defaultValue = Value(offset: 0, frames: [])

    static func reduce(value: inout Value, nextValue: () -> Value) {
        let next = nextValue()
        value.offset += next.offset
        value.frames += next.frames
    }
}

/// Letzte Blätterstelle; ohne Neuzeichnen veränderbar.
final class ScrollMemory {
    var offset: CGFloat?
    /// Nach einem Sprung kurz nicht dem Blättern folgen.
    var pausedUntil = Date.distantPast
}

/// Das Gesprächsband als Abspielleiste: Tippen oder Ziehen springt an die Stelle. Darunter Abspielen,
/// 15 s zurück und vor, „07:36 / 18:42“ und das Tempo.
struct PlayerBand: View {
    let player: Player
    let band: Band
    let onJump: (Double) -> Void

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geo in
                ConversationBand(band: band, pointer: player.currentTime)
                    .frame(maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onEnded { value in
                        guard geo.size.width > 0 else { return }
                        onJump(Double(max(0, min(value.location.x / geo.size.width, 1))) * band.duration)
                    })
            }
            .frame(height: 34)
            .accessibilityElement()
            .accessibilityLabel(T("player.position"))
            .accessibilityValue(TimeText.clock(player.currentTime))
            .accessibilityAdjustableAction { direction in
                onJump(max(0, min(band.duration, player.currentTime + (direction == .increment ? 15 : -15))))
            }
            HStack(spacing: 4) {
                Button { player.toggle() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title3)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(player.isPlaying ? T("player.pause") : T("player.play"))
                Button { player.skip(-15) } label: {
                    Image(systemName: "gobackward.15").font(.title3).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(T("player.back"))
                Button { player.skip(15) } label: {
                    Image(systemName: "goforward.15").font(.title3).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(T("player.forward"))
                Spacer(minLength: 4)
                Text(TranscriptView.columnTime(player.currentTime) + " / " + TranscriptView.columnTime(band.duration))
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(P.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Button { player.cycleRate() } label: {
                    Text(Double(player.rate).formatted(.number.precision(.fractionLength(0...2)).locale(AppLanguageChoice.locale)) + "×")
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("player.rate"))
            }
            .buttonStyle(.plain)
            .foregroundStyle(P.ink)
            .disabled(!player.hasAudio)
        }
    }
}
