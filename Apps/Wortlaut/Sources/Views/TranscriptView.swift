import SwiftUI
import SwiftData
import PhotoCore

/// Abschrift: Titel, Angaben und Reiter, unten fest der Abspieler mit dem Gesprächsstreifen. Beim Blättern rückt der Titel in
/// die Navigationszeile und der Zeiger wandert mit; ein Tipp in den Streifen springt an die Stelle. Über jedem Absatz stehen Name und Zeit;
/// die senkrechte Linie trägt die Farbe der Stimme wie im Streifen.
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
    @State private var now = AppClock.now
    /// Abschreiben läuft weiter, wenn man diese Seite verlässt.
    private let work = TranscriptWork.shared
    @State private var scroll = ScrollMemory()
    /// Sprungziel aus der Zusammenfassung.
    @State private var summaryJump: Double?
    /// Der große Titel ist weggeblättert.
    @State private var isTitleAway = false
    @Environment(\.dynamicTypeSize) private var typeSize

    enum Tab: Hashable { case text, summary, marked }
    private typealias P = AppRecipe.Palette
    private static let space = "transcript"
    private static let titleID = "transcript.title"
    /// Unterhalb dieser Höhe beginnt der gelesene Text (die Reiter stehen darüber fest).
    private static let readingLine: CGFloat = 100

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
                        .padding(.bottom, 6)
                        .id(Self.titleID)
                    Section {
                        VStack(alignment: .leading, spacing: 0) {
                            if isRewriting { redoProgress.pageText() }
                            if audioWaits { waitingNote.pageText() }
                            switch tab {
                            case .text: textList
                            case .marked: markedList
                            case .summary: summaryBlock.pageText()
                            }
                        }
                        .padding(.horizontal, AppRecipe.margin)
                        .padding(.top, 6)
                        .padding(.bottom, 24)
                    } header: {
                        tabBar
                    }
                }
                .background(GeometryReader { geo in
                    Color.clear.preference(key: ParagraphFrames.self,
                                           value: ParagraphFrames.Value(offset: geo.frame(in: .named(Self.space)).minY, frames: []))
                })
                .onPreferenceChange(ParagraphFrames.self) { value in follow(value) }
            }
            .coordinateSpace(name: Self.space)
            .background(HeightReader { scroll.viewHeight = $0 })
            .safeAreaInset(edge: .bottom, spacing: 0) { playerCard(proxy) }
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
            .onChange(of: summaryJump) { _, target in
                guard let target else { return }
                summaryJump = nil
                jump(to: target, proxy)
            }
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
            SpeakerPicker(segments: segments, start: segment, band: BandCache.band(for: conversation), player: player) { save($0) }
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

    /// Großer Titel (Tipp benennt um) und „Heute · 08:10 · 19 Min. · Gesundheit“.
    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(conversation.title)
                .font(AppRecipe.Typo.gantari(28, .semibold, relativeTo: .title))
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                // Eine Stufe weiter als andere Titel: Der Text darunter wächst hier bis 40.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .onTapGesture { newTitle = conversation.title; renaming = true }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(T("transcript.rename"))
            Text(metaLine)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .quietText()
                .accessibilityLabel(metaParts.joined(separator: ", "))
            // Sagt, welche Farbe im Streifen und an den Absätzen zu wem gehört.
            if hasNames, !typeSize.isAccessibilitySize { BandLegend(people: Band.people(in: segments)).padding(.top, 4) }
        }
        .padding(.top, 4)
    }

    /// Bei sehr großer Schrift nur Tag und Dauer, sonst füllten die Angaben den halben Bildschirm.
    private var metaLine: String {
        let parts = metaParts
        return MetaText.joined(typeSize.isAccessibilitySize ? [parts[0], parts[2]] : parts, typeSize: typeSize)
    }

    /// Tag, Uhrzeit, Dauer und Ordner.
    private var metaParts: [String] {
        let date = conversation.createdAt
        var parts = [DayText.near(date, now: now) ?? DayText.compact(date, now: now), DayText.time(date), DurationText.full(conversation.duration)]
        if let folder = conversation.folder { parts.append(folder.name) }
        return parts
    }

    /// Steht unten fest auf deckendem Grund mit klarer Oberkante. Der Streifen ist so breit wie auf der Startseite.
    private func playerCard(_ proxy: ScrollViewProxy) -> some View {
        PlayerBand(player: player, band: BandCache.band(for: conversation), spots: summaryTimes, note: playerNote) { jump(to: $0, proxy) }
            .padding(.horizontal, AppRecipe.margin)
            .padding(.top, 12)
            .padding(.bottom, ScreenEdge.gap(30))
            .background {
                VStack(spacing: 0) {
                    Rectangle().fill(P.line).frame(height: 1)
                    P.card
                }
                .ignoresSafeArea(edges: .bottom)
            }
    }

    /// In der Zusammenfassung zeigt der Streifen, wo ihre Punkte besprochen wurden.
    private var summaryTimes: [Double] {
        guard tab == .summary, let text = conversation.summary else { return [] }
        return SummaryLine.times(of: text, in: segments)
    }

    private var playerNote: String? {
        guard !player.hasAudio else { return nil }
        return conversation.audioFile.isEmpty ? T("player.noAudio") : audioWaits ? T("player.waiting") : T("player.missing")
    }

    // MARK: Zeiger und Blättern

    /// Springt im Ton und im Text an eine Stelle.
    private func jump(to seconds: Double, _ proxy: ScrollViewProxy) {
        scroll.pausedUntil = .now.addingTimeInterval(0.8)
        player.seek(to: seconds)
        tab = .text
        guard !segments.isEmpty else { return }
        let index = segments.lastIndex { $0.start <= seconds + 0.01 } ?? 0
        // Darüber steht zum Einlesen der Absatz davor, aber nur ganz: Er beginnt genau unter den Reitern.
        let showsPrevious = index > 0 && !typeSize.isAccessibilitySize && segments[index - 1].text.count < 160
        let topIndex = showsPrevious ? index - 1 : index
        let top = segments[topIndex]
        scroll.jumps += 1
        let number = scroll.jumps
        // Anteil der freien Höhe; die Höhe des Absatzes ist noch geschätzt und wird danach berichtigt.
        let share = scroll.tabHeight / max(200, scroll.viewHeight - 90)
        // Erst nach dem Neuzeichnen: Beim Wechsel aus „Markiert“ gibt es den Absatz sonst noch nicht.
        DispatchQueue.main.async {
            withAnimation(.easeInOut(duration: 0.25)) {
                if topIndex == 0 {
                    proxy.scrollTo(Self.titleID, anchor: .top)
                } else {
                    proxy.scrollTo(top.id, anchor: UnitPoint(x: 0.5, y: share))
                }
            }
        }
        guard topIndex > 0 else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            guard number == scroll.jumps, tab == .text,
                  let place = scroll.frames.first(where: { $0.start == top.start })?.top,
                  abs(place) > 1, abs(place - scroll.tabHeight) > 3 else { return }
            // Die Lage wächst gleichmäßig mit dem Anteil, also genügt ein Dreisatz.
            let exact = min(1, max(-3, share * scroll.tabHeight / place))
            proxy.scrollTo(top.id, anchor: UnitPoint(x: 0.5, y: exact))
        }
    }

    /// Der Zeiger folgt dem Blättern, solange nicht abgespielt wird.
    private func follow(_ value: ParagraphFrames.Value) {
        defer { scroll.offset = value.offset }
        scroll.frames = value.frames
        let isAway = value.offset < -40
        if isAway != isTitleAway { withAnimation(.easeOut(duration: 0.15)) { isTitleAway = isAway } }
        guard tab == .text, !player.isPlaying, Date.now > scroll.pausedUntil,
              let last = scroll.offset, abs(value.offset - last) > 0.5 else { return }
        let reached = value.frames.filter { $0.top <= Self.readingLine }.max { $0.top < $1.top }
        guard let reached else { player.cue(to: 0); return }
        let share = min(1, max(0, (Self.readingLine - reached.top) / max(1, reached.height)))
        player.cue(to: reached.start + (reached.end - reached.start) * Double(share))
    }

    /// Reiter als Wörter, der gewählte fast schwarz und unterstrichen; darunter eine Haarlinie. Passen bei großer Schrift nicht
    /// alle drei ganz nebeneinander, steht der gewählte allein da und öffnet die Auswahl.
    private var tabBar: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 22) { tabButtons }
            HStack(spacing: 14) { tabButtons }
            tabMenu
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .background(alignment: .bottom) { Rectangle().fill(P.line).frame(height: 1).padding(.horizontal, AppRecipe.margin) }
        .background(P.paper)
        .background(HeightReader { scroll.tabHeight = $0 })
        // Die Leiste steht fest über dem Text und darf ihn nicht verdrängen.
        .quietText()
    }

    @ViewBuilder private var tabButtons: some View {
        tabButton(tabTitle(.text), .text)
        tabButton(tabTitle(.marked), .marked)
        tabButton(tabTitle(.summary), .summary)
    }

    private var tabMenu: some View {
        Menu {
            Picker(tabTitle(tab), selection: $tab) {
                ForEach([Tab.text, .marked, .summary], id: \.self) { Text(tabTitle($0)).tag($0) }
            }
        } label: {
            HStack(spacing: 8) {
                Text(tabTitle(tab))
                    .font(AppRecipe.Typo.gantari(16, .semibold, relativeTo: .subheadline))
                    .lineLimit(1)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).iconSize()
            }
            .foregroundStyle(P.ink)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier("transcript.tabs")
    }

    private func tabTitle(_ value: Tab) -> String {
        switch value {
        case .text: return T("transcript.tab.text")
        case .marked: return markedTitle
        case .summary: return T("transcript.tab.summary")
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
                .padding(.vertical, 12)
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
                    Button(T("transcript.redo")) { confirmRedo = true }.buttonStyle(PillButtonStyle())
                }
            }
            .padding(.top, 12)
            .pageText()
        }
        if !segments.isEmpty, !hasNames { whoSpeaks.pageText() }
        paragraphs(TranscriptEntry.list(segments, gaps: gaps))
    }

    /// Der erste Absatz ohne Namen, sonst der erste überhaupt.
    private var firstUnnamed: Segment? { segments.first { ($0.speaker ?? "").isEmpty } ?? segments.first }

    private var hasNames: Bool { segments.contains { !($0.speaker ?? "").isEmpty } }

    /// Frisch aufgenommen: Eine Zeile statt „Wer?“ an jedem Absatz. Sobald ein Name vergeben ist, teilt sich der Streifen in zwei Spuren.
    private var whoSpeaks: some View {
        Button { speakerFor = firstUnnamed } label: {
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
        // Der Satz zu den Zeiten steht nur einmal.
        let firstWithoutAudio = gaps.filter(GapText.hasNoAudio).min { $0.start < $1.start }?.id
        // Eigener LazyVStack: Bei stundenlangen Gesprächen wird nur gezeichnet, was zu sehen ist.
        return LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(shown) { entry in
                switch entry {
                case .paragraph(let segment): paragraph(segment, voice: Band.voice(of: segment, in: voices), named: named)
                case .gap(let gap):
                    GapRow(gap: gap, clock: GapText.clock(gap, among: gaps, startedAt: conversation.createdAt),
                           explainsTimes: gap.id == firstWithoutAudio, isFilling: work.isFilling(gap.id), canFill: player.hasAudio && !isBusy) { fill(gap) }
                        .pageText()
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

    @ViewBuilder
    private var markedList: some View {
        let marked = segments.filter(\.marked)
        if marked.isEmpty {
            Text(T("transcript.marked.empty")).foregroundStyle(P.muted).padding(.top, 12).pageText()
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
            summaryText(SummaryLine.parse(text))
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
                }
                .buttonStyle(PillButtonStyle())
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
                    .buttonStyle(.plain)
                    .frame(minHeight: 44)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(P.brick)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
            .padding(.top, 8)
        }
    }

    /// Erst, was zu tun ist (zum Abhaken), dann, worüber gesprochen wurde. Rechts die Stelle im Gespräch, wenn sie eindeutig ist.
    private func summaryText(_ lines: [SummaryLine]) -> some View {
        // Zwischenüberschriften des Modells („Aufgaben:“) sind keine Aufgabe.
        let tasks = lines.filter { !$0.isBullet && !$0.text.hasSuffix(":") }
        let points = lines.filter(\.isBullet)
        let done = conversation.doneTasks
        return VStack(alignment: .leading, spacing: 0) {
            if conversation.isSummaryOutdated == true {
                Text(T("summary.outdated")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                if OnDeviceSummary.isAvailable, !summary.isRunning {
                    Button(T("summary.again")) { makeSummary() }
                        .buttonStyle(.plain)
                        .font(.subheadline.weight(.semibold)).foregroundStyle(P.brick)
                        .frame(minHeight: 44)
                }
            }
            if summary.isRunning {
                HStack(spacing: 8) {
                    ProgressView()
                    Text(summaryProgress).font(.subheadline).foregroundStyle(P.muted)
                }
                .padding(.top, 12)
            }
            if !tasks.isEmpty {
                Text(T("summary.todo")).paperHeading().accessibilityAddTraits(.isHeader).padding(.top, 18).padding(.bottom, 4)
                ForEach(Array(tasks.enumerated()), id: \.offset) { _, line in taskRow(line.text, isDone: done.contains(line.text)) }
            }
            if !points.isEmpty {
                Text(T("summary.talked")).paperHeading().accessibilityAddTraits(.isHeader).padding(.top, 18).padding(.bottom, 4)
                ForEach(Array(points.enumerated()), id: \.offset) { _, line in
                    summaryRow(line.text) {
                        Text(line.text).font(.body).foregroundStyle(P.ink)
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            Label(T("summary.onDevice"), systemImage: "lock").font(.footnote).foregroundStyle(P.muted)
                .labelStyle(TintedIconLabel())
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func taskRow(_ text: String, isDone: Bool) -> some View {
        summaryRow(text) {
            Button {
                Haptics.tick()
                conversation.doneTasks = isDone ? conversation.doneTasks.filter { $0 != text } : conversation.doneTasks + [text]
                persist()
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 23)).foregroundStyle(isDone ? P.brick : P.muted)
                    Text(text).font(.body)
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? P.muted : P.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isDone ? .isSelected : [])
        }
    }

    private func summaryRow<Content: View>(_ text: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            content()
            if let time = SummaryLine.time(of: text, in: segments) {
                Button { summaryJump = time } label: {
                    Text(TimeText.clock(time)).font(.subheadline.weight(.semibold)).monospacedDigit().foregroundStyle(P.brick)
                        .largerTapArea()
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("summary.jump", TimeText.clock(time)))
            }
        }
        .padding(.vertical, 10)
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            // Der Titel erscheint hier, sobald der große weggeblättert ist.
            Text(conversation.title)
                .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                .lineLimit(1)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .opacity(isTitleAway ? 1 : 0)
                .accessibilityHidden(true)
        }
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
                // Auf der Seite steht der Knopf nur, wenn die Zusammenfassung veraltet ist.
                if conversation.summary?.isEmpty == false, OnDeviceSummary.isAvailable, !summary.isRunning {
                    Button(T("summary.again"), systemImage: "list.bullet") { tab = .summary; makeSummary() }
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
        let when = DayText.short(saved, now: now) + ", " + DayText.time(saved)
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
        switch defaults.string(forKey: "shotTab") {
        case "summary": tab = .summary
        case "marked": tab = .marked
        default: break
        }
        switch defaults.string(forKey: "shotSheet") {
        case "redo": confirmRedo = true
        case "speaker": speakerFor = firstUnnamed
        case "delete": confirmDelete = true
        case "summaryError": problem = OnDeviceSummary.message(for: OnDeviceSummary.Failure.failed)
        default: break
        }
    }

    private func share(_ format: ExportFormat) {
        // Text und Ton immer gratis; PDF und Untertitel gehören zum Abo.
        if format == .pdf || format == .srt, !core.purchases.hasAccess {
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
                conversation.doneTasks = []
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
                    .buttonStyle(PillButtonStyle())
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

/// Eine Lücke in der Abschrift: wie viel fehlt, wann und warum. Fehlt nur der Text, lässt er sich hier nachholen.
struct GapRow: View {
    let gap: Gap
    /// Echte Uhrzeiten, wenn der Ton fehlt.
    var clock: String?
    /// Bei der ersten Lücke steht dabei, wie die Zeiten zählen.
    var explainsTimes = false
    let isFilling: Bool
    let canFill: Bool
    let onFill: () -> Void

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            if clock == nil { VoiceLine(name: "", time: gap.start) }
            Text(GapText.title(gap)).paperHeading()
            Text([clock, GapText.reason(gap)].compactMap { $0 }.joined(separator: " ")).font(.subheadline).foregroundStyle(P.muted)
            if explainsTimes {
                Text(T("gap.times", TimeText.clock(gap.start))).font(.subheadline).foregroundStyle(P.muted).padding(.top, 5)
            }
            if gap.kind == .text {
                Button(action: onFill) {
                    HStack(spacing: 8) {
                        if isFilling { ProgressView() }
                        Text(isFilling ? T("gap.filling") : T("gap.fill")).fontWeight(.semibold)
                    }
                    .font(.subheadline)
                    .foregroundStyle(P.brick)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!canFill)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .padding(.leading, 15)
        .overlay(alignment: .leading) {
            // Gestrichelt wie im Streifen: Hier wurde nichts aufgenommen. Fehlt nur der Text, ist die Linie leer umrandet.
            if gap.kind == .text {
                RoundedRectangle(cornerRadius: 1.5).stroke(P.muted, lineWidth: 1).frame(width: 3)
            } else {
                Line().stroke(P.muted, style: StrokeStyle(lineWidth: 2, dash: [3, 5])).frame(width: 3)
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

/// Kopfzeile eines Absatzes: Name, Zeit und Fähnchen. Reicht die Breite bei großer Schrift nicht, stehen sie untereinander.
struct VoiceLine: View {
    let name: String
    let time: Double
    /// Niemand benannt, aber andere Absätze schon: „Wer?“ statt des Namens.
    var asksWho = false
    var isMarked = false
    /// Auf der Tönung des laufenden Absatzes steht die Zeit in Schriftfarbe.
    var isActive = false
    var onName: (() -> Void)?
    var onTime: (() -> Void)?

    @ScaledMetric(relativeTo: .footnote) private var flagWidth: CGFloat = 9
    private typealias P = AppRecipe.Palette

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) { parts }
            VStack(alignment: .leading, spacing: 2) { parts }
        }
    }

    @ViewBuilder
    private var parts: some View {
        if !name.isEmpty || asksWho { nameText }
        timeText
        if isMarked {
            FlagMark().fill(P.ink).frame(width: min(flagWidth, 20), height: min(flagWidth, 20) * 4 / 3)
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
                .accessibilityElement()
                .accessibilityLabel(T("transcript.marked"))
        }
    }

    @ViewBuilder
    private var nameText: some View {
        let text = Text(name.isEmpty ? T("transcript.who") : name)
            .font(.system(.footnote, weight: .semibold))
            .foregroundStyle(name.isEmpty ? P.muted : P.ink)
        if let onName {
            Button(action: onName) { text.largerTapArea() }
                .buttonStyle(.plain)
                .accessibilityLabel(name.isEmpty ? T("speaker.choose") : T("transcript.speaker") + ": " + name)
        } else {
            text
        }
    }

    private var timeColor: Color { isActive ? P.ink : P.muted }

    @ViewBuilder
    private var timeText: some View {
        let text = Text(TimeText.clock(time))
            .font(.footnote).monospacedDigit()
            .foregroundStyle(timeColor)
            .lineLimit(1)
        if let onTime {
            Button(action: onTime) { text.largerTapArea() }
                .buttonStyle(.plain)
                .accessibilityLabel(T("transcript.playFrom", TimeText.clock(time)))
        } else {
            text
        }
    }
}

extension View {
    /// Mehr Fläche für den Finger, ohne dass die Zeile höher wird.
    func largerTapArea() -> some View {
        padding(.vertical, 12).padding(.horizontal, 4).contentShape(Rectangle()).padding(.horizontal, -4).padding(.vertical, -12)
    }
}

/// Ein Absatz: Linie in der Farbe der Stimme, darüber Name (Tipp ändert ihn), Zeit (Tipp spielt ab) und Fähnchen, dann der
/// Text. Eigene Ansicht, damit beim Abspielen nur die sichtbaren Absätze neu gezeichnet werden.
struct ParagraphRow: View {
    let segment: Segment
    let voice: Band.Voice
    /// „Wer?“ zeigen, solange erst ein Teil benannt ist.
    var showsWho = true
    let player: Player
    let onSpeaker: () -> Void

    private typealias P = AppRecipe.Palette
    private var name: String { segment.speaker.map(Speaker.display) ?? "" }

    private var isCurrent: Bool {
        player.isPlaying && player.currentTime >= segment.start && player.currentTime < segment.end + 0.3
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            VoiceLine(name: name, time: segment.start, asksWho: showsWho, isMarked: segment.marked, isActive: isCurrent, onName: onSpeaker) {
                player.seek(to: segment.start)
                if !player.isPlaying { player.toggle() }
            }
            Text(segment.text)
                // Fließtext in der Systemschrift: Sie liest sich über viele Seiten ruhiger als die Schrift der Überschriften.
                .font(.body)
                .foregroundStyle(P.ink)
                // Keine Silbentrennung: Sie macht manche Absätze eine Zeile länger als gemessen und schneidet sie ab. Mit „en“
                // trennte iOS nach englischen Regeln („spä-ter“); für Indonesisch hat es kein Trennwörterbuch.
                // Kopieren steht im Menü beim langen Druck (Textauswahl würde dieses Menü verdecken).
                .environment(\.locale, Locale(identifier: "en"))
                .typesettingLanguage(Locale.Language(identifier: "id"))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Noch größer stünden nur zwei, drei Wörter in einer Zeile.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .padding(.leading, 15)
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous).fill(ConversationBand.color(voice)).frame(width: 3).padding(.vertical, 2)
        }
        // Kurze Einwürfe („Genau.“) rücken enger zusammen.
        .padding(.vertical, segment.text.count < 40 ? 6 : 10)
        .background {
            if isCurrent {
                RoundedRectangle(cornerRadius: 16, style: .continuous).fill(P.marker).padding(.horizontal, -12)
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
    /// Lage der sichtbaren Absätze und die Maße, aus denen ein Sprung sein Ziel berechnet.
    var frames: [ParagraphFrames.Item] = []
    var viewHeight: CGFloat = 560
    var tabHeight: CGFloat = 45
    /// Zählt Sprünge, damit nur der letzte berichtigt wird.
    var jumps = 0
}

/// Meldet die Höhe der Ansicht, hinter der sie liegt.
private struct HeightReader: View {
    let onChange: (CGFloat) -> Void

    init(_ onChange: @escaping (CGFloat) -> Void) { self.onChange = onChange }

    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { onChange(geo.size.height) }
                .onChange(of: geo.size.height) { _, height in onChange(height) }
        }
    }
}

/// Der Abspieler: der Gesprächsstreifen als Abspielleiste (Tippen oder Ziehen springt an die Stelle), beide Zeiten, 15 s zurück,
/// Abspielen, 15 s vor und das Tempo. Bei sehr großer Schrift Streifen und eine einzige Zeile.
struct PlayerBand: View {
    let player: Player
    let band: Band
    /// Stellen der Zusammenfassung, im Streifen hervorgehoben wie Fundstellen.
    var spots: [Double] = []
    /// Warum es keinen Ton gibt.
    var note: String?
    let onJump: (Double) -> Void
    /// Beim Ziehen wandert der Zeiger mit, gesprungen wird beim Loslassen.
    @State private var dragged: Double?
    @Environment(\.dynamicTypeSize) private var typeSize

    private typealias P = AppRecipe.Palette
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Ganz am Anfang drängte sich der Zeiger mit dem ersten Stück und seinem Fähnchen; „00:00“ sagt dort schon alles.
    private var isResting: Bool { dragged == nil && !player.isPlaying && player.currentTime < 0.5 }

    var body: some View {
        let time = dragged ?? player.currentTime
        VStack(spacing: 0) {
            GeometryReader { geo in
                ConversationBand(band: band, pointer: isResting ? nil : time, hits: spots, separatesOthers: true, ground: P.card)
                    .contentShape(Rectangle().inset(by: -8))
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { dragged = target($0, width: geo.size.width) }
                        .onEnded { value in
                            dragged = nil
                            onJump(target(value, width: geo.size.width))
                        })
            }
            .frame(height: 35)
            .accessibilityElement()
            .accessibilityLabel(T("player.position"))
            .accessibilityValue(TimeText.clock(player.currentTime))
            .accessibilityAdjustableAction { direction in
                onJump(max(0, min(band.duration, player.currentTime + (direction == .increment ? 15 : -15))))
            }
            if !isLarge {
                HStack {
                    Text(TimeText.clock(time)).fontWeight(.medium).foregroundStyle(P.ink)
                    Spacer(minLength: 8)
                    Text(TimeText.clock(band.duration)).foregroundStyle(P.muted)
                }
                .font(.footnote).monospacedDigit()
                .padding(.top, 3)
                .accessibilityHidden(true)
            }
            if let note {
                Text(note).font(.footnote).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)
            }
            if isLarge { largeKeys(time).padding(.top, 8) } else { keys }
        }
        // Feste Felder in einer Zeile: Größer lägen die Zeichen aufeinander.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Zieh-Ort und Zeichnung benutzen dieselbe Umrechnung, auch über einen Schnitt hinweg.
    private func target(_ value: DragGesture.Value, width: CGFloat) -> Double {
        width > 0 ? BandLayout(band).time(at: Double(value.location.x / width)) : 0
    }

    private var keys: some View {
        ZStack {
            HStack(spacing: 24) {
                backKey
                playKey
                forwardKey
            }
            HStack {
                Spacer()
                rateKey
            }
        }
        .modifier(KeyLook(isOn: player.hasAudio))
    }

    /// Alles in einer Zeile, die Zeit am Zeiger links. Die Gesamtdauer steht unter dem Titel.
    private func largeKeys(_ time: Double) -> some View {
        HStack(spacing: 8) {
            Text(TimeText.clock(time)).font(.footnote.weight(.medium)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityHidden(true)
            backKey
            playKey
            forwardKey
            rateKey.frame(maxWidth: .infinity, alignment: .trailing)
        }
        .modifier(KeyLook(isOn: player.hasAudio))
    }

    private struct KeyLook: ViewModifier {
        let isOn: Bool
        func body(content: Content) -> some View {
            content.buttonStyle(.plain).foregroundStyle(AppRecipe.Palette.ink).disabled(!isOn).opacity(isOn ? 1 : 0.4)
        }
    }

    private var backKey: some View {
        Button { player.skip(-15) } label: { skipSign("gobackward.15") }
            .accessibilityLabel(T("player.back"))
    }

    private var forwardKey: some View {
        Button { player.skip(15) } label: { skipSign("goforward.15") }
            .accessibilityLabel(T("player.forward"))
    }

    private var playKey: some View {
        Button { player.toggle() } label: {
            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 22, weight: .medium)).foregroundStyle(P.onBrick)
                .frame(width: isLarge ? 60 : 52, height: isLarge ? 60 : 52)
                .background(P.brick, in: Circle())
                .contentShape(Circle())
        }
        .accessibilityLabel(player.isPlaying ? T("player.pause") : T("player.play"))
    }

    private var rateKey: some View {
        Button { player.cycleRate() } label: {
            Text(Double(player.rate).formatted(.number.precision(.fractionLength(0...2)).locale(AppLanguageChoice.locale)) + "×")
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("player.rate"))
    }

    private func skipSign(_ name: String) -> some View {
        Image(systemName: name).font(.system(size: isLarge ? 26 : 23)).frame(width: 44, height: 44).contentShape(Rectangle())
    }
}
