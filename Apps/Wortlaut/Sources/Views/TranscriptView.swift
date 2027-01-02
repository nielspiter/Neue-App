import SwiftUI
import SwiftData
import PhotoCore

/// Abschrift: Der Titel steht zwischen den oberen Knöpfen, darunter fest Reiter und Streifen; Kopf und Abspieler sind auf allen drei
/// Reitern dieselben. Über der Abschrift zeigt der Streifen immer groß die gehörte Stelle (`HeadStrip`), über „Markiert“ und der Zusammenfassung das ganze Gespräch. Weit springt man mit dem Schieber am Abspieler. Wer welche Farbe hat, sagt der Name an jedem Absatz. Der Punkt steht an der gehörten Stelle, der Faden führt zu ihrem Absatz, der größer gesetzt ist; der Rest bleibt gut lesbar.
/// Beim Abspielen rückt der nächste Absatz an seinen Platz; wer selbst blättert,
/// wird nicht zurückgeholt. Ein Tipp in den Streifen springt an die Stelle.
struct TranscriptView: View {
    @Bindable var conversation: Conversation
    var startAt: Double?
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openPlus) private var openPlus
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.openURL) private var openURL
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
    /// Was erst zu lesen ist, wenn das offene Blatt zu ist (zwei Fenster gleichzeitig zeigt iOS nicht).
    @State private var problemAfterSheet: String?
    @State private var confirmRedo = false
    /// Der gerade gelöschte Absatz, solange er sich zurückholen lässt.
    @State private var removed: Segment?
    @State private var now = AppClock.now
    /// Abschreiben und Zusammenfassen laufen weiter, wenn man diese Seite verlässt.
    private let work = TranscriptWork.shared
    private let summary = SummaryWork.shared
    @State private var scroll = ScrollMemory()
    /// Sprungziel aus der Zusammenfassung oder aus „Markiert“.
    @State private var summaryJump: Double?
    /// Der Absatz am Faden.
    @State private var focusID: UUID?
    /// Der Text folgt dem Ton, bis jemand selbst blättert.
    @State private var isFollowing = true
    /// Der Absatz steht wirklich direkt unter dem Streifen, also darf der Faden zu ihm laufen.
    @State private var isAttached = false
    /// Es ist Text unter den festen Kopf gewandert.
    @State private var isScrolled = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Sprechblasen (`TalkView.swift`).
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Oberkante des Abspielers auf dem Bildschirm; darunter blenden die Sprechblasen aus.
    @State private var playerTop: CGFloat = .infinity
    /// Neue Gestaltung: In der Zusammenfassung steht der Abspieler nur, wenn beim Öffnen schon etwas lief.
    @State private var keepsPlayer = false
    /// Neue Gestaltung: warum die Zusammenfassung nicht gelang; steht auf der Seite statt in einem Fenster.
    @State private var summaryProblem: String?

    enum Tab: Hashable { case text, summary, marked }
    private typealias P = AppRecipe.Palette
    private static let space = "transcript"
    private static let titleID = "transcript.title"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    Color.clear.frame(height: 0).id(Self.titleID)
                    // Bei sehr großer Schrift ist der feste Kopf knapp: Dann steht die Zeile darüber und blättert mit weg.
                    if typeSize.isAccessibilitySize { whoLine.padding(.horizontal, AppRecipe.margin) }
                    Section {
                        VStack(alignment: .leading, spacing: 0) {
                            if isRewriting { redoProgress.pageText() }
                            if audioWaits { waitingNote.pageText() }
                            switch tab {
                            case .text: textList
                            case .marked: markedList
                            case .summary: summaryBlock
                            }
                        }
                        .padding(.horizontal, AppRecipe.margin)
                        // Auch der letzte Absatz soll bis unter den Streifen rücken können.
                        .padding(.bottom, tab == .text && !segments.isEmpty ? 380 : 24)
                    } header: {
                        head(proxy)
                    }
                }
                .background(GeometryReader { geo in
                    Color.clear.preference(key: ParagraphFrames.self,
                                           value: ParagraphFrames.Value(offset: geo.frame(in: .named(Self.space)).minY, head: 0, frames: []))
                })
                .onPreferenceChange(ParagraphFrames.self) { value in follow(value) }
            }
            .coordinateSpace(name: Self.space)
            // Auf kleinen iPhones liegt „Besprochen“ unter dem Rand: Der Rollbalken zeigt kurz, dass es weitergeht.
            .scrollIndicatorsFlash(trigger: showsBoldSummary)
            .background(HeightReader { scroll.viewHeight = $0 })
            .background(FocusWatcher(player: player, segments: segments) { _ in
                if isFollowing { show(player.currentTime, proxy) }
            })
            .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar(proxy) }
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
                    // Sofort der richtige Absatz groß: Bis der Text hingerollt ist, stünde sonst der erste Satz neben einer ganz
                    // anderen Zeit. Gerollt wird gleich und, wenn die Maße feststehen, noch einmal genau.
                    focusID = Self.paragraph(at: target, in: segments)?.id
                    DispatchQueue.main.async { jump(to: target, proxy) }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { jump(to: target, proxy) }
                }
            }
            .task(id: work.isRecording ? nil : work.messages[conversation.id]) { showWorkMessage() }
            .task(id: work.isRecording ? nil : summary.messages[conversation.id]) { showSummaryMessage() }
            .onChange(of: summaryJump) { _, target in
                guard let target else { return }
                summaryJump = nil
                jump(to: target, proxy)
            }
            .onChange(of: tab) { _, tab in
                if tab == .text { followAgain(proxy) } else if tab == .summary { cueToTask(proxy) }
                if showsBoldSummary {
                    keepsPlayer = player.isPlaying
                    // Die Aufgabe steht oben, auch wenn die Abschrift weit geblättert war.
                    DispatchQueue.main.async { proxy.scrollTo(Self.titleID, anchor: .top) }
                }
            }
            .onChange(of: conversation.segmentsData) { _, _ in reload() }
            .onChange(of: conversation.gapsData) { _, _ in reload() }
        }
        .background(P.paper.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarItems }
        .toolbarRole(.editor)
        .keepsToday($now)
        .onDisappear { player.stop() }
        .onReceive(NotificationCenter.default.publisher(for: Player.stopAll)) { _ in player.pause() }
        .modifier(PlayFailureAlert(player: player, isCovered: speakerFor != nil))
        .alert(problem ?? "", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button(T("common.ok")) {}
        }
        .sheet(isPresented: $confirmRedo) {
            RedoSheet(current: conversation.languageCode) { language in transcribeAgain(language) }
                .presentationDetents([.large])
        }
        .sheet(item: $speakerFor, onDismiss: showWaitingProblem) { segment in
            SpeakerPicker(segments: segments, start: segment, band: BandCache.band(for: conversation), player: player) { names in
                change { $0.rename(names) }
            } onOutdated: {
                tell(T("speaker.outdated"))
            }
        }
        .sheet(item: $editing, onDismiss: showWaitingProblem) { segment in
            EditSegmentView(text: segment.text) { text in correct(segment, text: text) } onDelete: { remove(segment) }
        }
        .sheet(item: $shareItem) { item in ShareSheet(url: item.url) }
        .alert(T("transcript.rename"), isPresented: $renaming) {
            TextField(T("transcript.rename.placeholder"), text: $newTitle)
            Button(T("common.save")) {
                let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { conversation.title = trimmed; persist() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("transcript.delete.title"), isPresented: $confirmDelete) {
            Button(T("transcript.delete.confirm"), role: .destructive) { deleteConversation() }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: Teile

    /// Sind noch Absätze ohne Namen, geht es hier zum Benennen; sonst steht nichts da.
    @ViewBuilder private var whoLine: some View {
        if segments.contains(where: { ($0.speaker ?? "").isEmpty }) { whoSpeaks.quietText() }
    }

    /// Neue Gestaltung: Titel und darunter Tag, Uhrzeit und Dauer. Passt der Titel nicht in eine Zeile, bekommt er beide; die Angaben stehen
    /// dann nur im Menü.
    private var boldBarTitle: some View {
        let date = conversation.createdAt
        let details: String = [DayText.row(date, now: now), DayText.time(date), DurationText.full(conversation.duration)].joined(separator: ", ")
        return ViewThatFits(in: .horizontal) {
            titleOverDetails(details, size: 17, small: 14)
            titleOverDetails(details, size: 15, small: 12.5)
            Text(conversation.title)
                .typo(17, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
        .frame(width: max(120, UIScreen.main.bounds.width - 200), height: 44, alignment: .leading)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .onTapGesture { newTitle = conversation.title; renaming = true }
        .accessibilityElement(children: .combine)
        .accessibilityShowsLargeContentViewer { Text(conversation.title) }
        .accessibilityAddTraits([.isButton, .isHeader])
        .accessibilityHint(T("transcript.rename"))
    }

    private func titleOverDetails(_ details: String, size: CGFloat, small: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(conversation.title).typo(size, .semibold, relativeTo: .headline).foregroundStyle(P.ink).lineLimit(1)
            Text(details).typo(small, relativeTo: .subheadline).foregroundStyle(P.small).lineLimit(1)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// Zwischen den oberen Knöpfen, bis zu zwei Zeilen. Ein Tipp benennt um; Tag, Dauer und Ordner stehen im Menü.
    private var barTitle: some View {
        Text(conversation.title)
            .typo(17, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            // Feste Breite, damit lange Titel umbrechen statt abzureißen: links ein Knopf, rechts zwei.
            .frame(width: max(120, UIScreen.main.bounds.width - 200), height: 44)
            .contentShape(Rectangle())
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .onTapGesture { newTitle = conversation.title; renaming = true }
            .accessibilityShowsLargeContentViewer { Text(conversation.title) }
            .accessibilityAddTraits([.isButton, .isHeader])
            .accessibilityHint(T("transcript.rename"))
    }

    /// Tag, Uhrzeit, Dauer und Ordner, als Kopf des Menüs.
    private var metaLine: String {
        let date = conversation.createdAt
        var parts = [DayText.row(date, now: now), DayText.time(date), DurationText.full(conversation.duration)]
        if let folder = conversation.folder { parts.append(folder.name) }
        return parts.joined(separator: ", ")
    }

    /// Der Abspieler; nach dem Löschen eines Absatzes darüber einige Sekunden der Weg zurück.
    private func bottomBar(_ proxy: ScrollViewProxy) -> some View {
        VStack(spacing: 0) {
            if let removed {
                UndoBar(text: T("transcript.paragraph.deleted"), id: "transcript.undo") { restore(removed) } onExpire: {
                    withAnimation(motion) { self.removed = nil }
                }
                .id(removed.id)
                .padding(.bottom, 18)
            }
            // Ohne Abspieler läuft die Seite bis zum Rand, statt an einer leeren Fläche abzureißen.
            if showsPlayer { playerCard(proxy) }
        }
    }

    /// Steht unten fest auf deckendem Grund: beide Zeiten und die Tasten.
    private func playerCard(_ proxy: ScrollViewProxy) -> some View {
        VStack(spacing: 0) {
            // Mit dem Rand des Abspielers darunter 16 Punkte Abstand zur Leiste.
            if pinsOnDeviceNote {
                onDeviceNote.frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppRecipe.margin)
                    .padding(.top, 4).padding(.bottom, 6)
            }
            playerKeys(proxy)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 10)
                .padding(.bottom, ScreenEdge.gap(38))
        }
        .background {
            P.paper.ignoresSafeArea(edges: .bottom)
        }
        .background(GeometryReader { geo in
            let top: CGFloat = geo.frame(in: .global).minY
            Color.clear
                .onAppear { playerTop = top }
                .onChange(of: top) { _, top in playerTop = top }
        })
        // Der Text läuft weich aus, statt mitten in der Zeile abgeschnitten zu sein. Niedriger als eine Zeile, damit kein Knopf im Text
        // halb ausgeblendet aussieht.
        .overlay(alignment: .top) {
            LinearGradient(colors: [P.paper.opacity(0), P.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: 16)
                .offset(y: -16)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder private func playerKeys(_ proxy: ScrollViewProxy) -> some View {
        let duration: Double = BandCache.band(for: conversation).duration
        if isBold {
            let cuts: [Double] = gaps.filter { $0.kind == .crash || $0.end - $0.start < 0.01 }.map(\.start)
            TalkPlayer(player: player, note: playerNote,
                       track: TalkTrack(player: player, duration: duration, pieces: TalkPiece.list(segments, duration: duration),
                                        names: TalkNames(segments), cuts: cuts, isSpoken: showsTalk || showsBoldSummary || segments.isEmpty) { jump(to: $0, proxy) },
                       isMarked: { isMarked($0) }, canMark: !segments.isEmpty, onMark: { markCurrent() }, onMove: { followAgain(proxy) })
        } else {
            PlayerBand(player: player, duration: duration, note: playerNote, isMarked: { isMarked($0) }, canMark: !segments.isEmpty,
                       onMark: { markCurrent() }, onMove: { followAgain(proxy) }, onSeek: { jump(to: $0, proxy) })
        }
    }

    private func isMarked(_ time: Double) -> Bool { Self.paragraph(at: time, in: segments)?.marked == true }

    private func markCurrent() {
        if let segment = Self.paragraph(at: player.currentTime, in: segments) { toggleMark(segment) }
    }

    private var playerNote: String? {
        guard !player.hasAudio else { return nil }
        return conversation.audioFile.isEmpty ? T("player.noAudio") : audioWaits ? T("player.waiting") : T("player.missing")
    }

    // MARK: Zeiger und Blättern

    /// Der Absatz, in dem eine Stelle liegt; in einer Pause der davor.
    static func paragraph(at seconds: Double, in segments: [Segment]) -> Segment? {
        segments.last { $0.start <= seconds + 0.01 } ?? segments.first
    }

    /// Springt im Ton und im Text an eine Stelle.
    private func jump(to seconds: Double, _ proxy: ScrollViewProxy) {
        player.seek(to: seconds)
        tab = .text
        isFollowing = true
        show(seconds, proxy)
    }

    /// Nach eigenem Blättern wieder dem Ton folgen.
    private func followAgain(_ proxy: ScrollViewProxy) {
        isFollowing = true
        show(player.currentTime, proxy)
    }

    /// Hängt den Absatz dieser Stelle an den Faden und rückt ihn direkt unter den Streifen.
    private func show(_ seconds: Double, _ proxy: ScrollViewProxy) {
        guard let target = Self.paragraph(at: seconds, in: segments) else { return }
        let changed = focusID != target.id
        guard tab == .text else {
            focusID = target.id
            // Erst wenn die Zusammenfassung gezeichnet ist, hat ihre Aufgabe eine Lage.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { checkThread(mayDetach: true) }
            return
        }
        if !changed, isAttached { return }
        let isFirst = target.id == segments.first?.id
        scroll.pausedUntil = .now.addingTimeInterval(0.8)
        scroll.moved = 0
        scroll.jumps += 1
        scroll.isJumping = true
        let number = scroll.jumps
        // Erst nach dem Neuzeichnen: Beim Wechsel aus „Zusammenfassung“ gibt es den Absatz sonst noch nicht, und der Kopf hat seine
        // volle Höhe erst, wenn der Streifen wieder darin steht.
        DispatchQueue.main.async {
            withAnimation(motion) { focusID = target.id }
            DispatchQueue.main.async {
                guard number == scroll.jumps, tab == .text else { return stopJump(number) }
                // Anteil der freien Höhe; die Höhe des Absatzes ist noch geschätzt und wird danach berichtigt.
                let aim = JumpAim(goal: scroll.tabHeight, view: scroll.viewHeight, guess: guess(target),
                                  now: look(at: target))
                withAnimation(motion) {
                    if isFirst { proxy.scrollTo(Self.titleID, anchor: .top) } else { proxy.scrollTo(target.id, anchor: UnitPoint(x: 0.5, y: aim.share)) }
                }
                if isFirst { finish(number, after: 0.5) } else { settle(target, number: number, aim: aim, after: 0.3, proxy) }
            }
        }
    }

    /// Geschätzte Höhe eines Absatzes, solange er nicht gezeichnet ist.
    private func guess(_ target: Segment) -> CGFloat {
        let count: Int = target.text.count
        return isBold ? 29 + CGFloat(count / 28 + 1) * 26 : 40 + CGFloat(count / 27 + 1) * 32
    }

    private var motion: Animation? { reduceMotion ? nil : .easeInOut(duration: 0.25) }

    /// Misst nach, bis der Absatz wirklich direkt unter dem Kopf steht und dort bleibt; was zu tun ist, entscheidet `JumpAim`. Gezählt
    /// werden Blicke statt Sekunden: Ist das iPhone beschäftigt, wartet auch das Nachmessen.
    private func settle(_ target: Segment, number: Int, aim: JumpAim, after delay: Double = 0.1, _ proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard number == scroll.jumps, tab == .text else { return stopJump(number) }
            scroll.pausedUntil = .now.addingTimeInterval(0.5)
            var aim = aim
            switch aim.next(look(at: target), goal: scroll.tabHeight, view: scroll.viewHeight) {
            case .done:
                return finish(number, after: 0.05)
            case .wait:
                break
            case .scroll(let share, let toTop):
                let anchor = UnitPoint(x: 0.5, y: share)
                if toTop { proxy.scrollTo(Self.topID(target), anchor: anchor) } else { proxy.scrollTo(target.id, anchor: anchor) }
            }
            settle(target, number: number, aim: aim, proxy)
        }
    }

    /// Wo der Absatz gerade gezeichnet ist; `nil` = noch gar nicht.
    private func look(at segment: Segment) -> JumpAim.Look? {
        scroll.frames.first { $0.start == segment.start && $0.top.isFinite }.map { JumpAim.Look(top: $0.top, height: $0.height) }
    }

    private static func topID(_ segment: Segment) -> String { "top-\(segment.id)" }

    private func stopJump(_ number: Int) {
        if number == scroll.jumps { scroll.isJumping = false }
    }

    private func finish(_ number: Int, after delay: Double) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard number == scroll.jumps else { return }
            scroll.pausedUntil = .now.addingTimeInterval(0.3)
            scroll.isJumping = false
            checkThread(mayDetach: true)
        }
    }

    /// In der Zusammenfassung zeigt der Punkt auf die nächste Aufgabe: Dort beginnt auch das Abspielen, solange nichts gehört wurde.
    private func cueToTask(_ proxy: ScrollViewProxy) {
        if !player.isPlaying, player.currentTime < 1, let text = conversation.summary {
            let open = SummaryLine.parse(text).first { $0.isTask && !conversation.doneTasks.contains($0.text) }
            if let time = open.flatMap({ SummaryLine.time(of: $0.text, in: segments) }) { player.cue(to: time) }
        }
        isFollowing = true
        show(player.currentTime, proxy)
    }

    /// Läuft der Faden zum richtigen Absatz? Während einer Bewegung bleibt er stehen, damit er nicht flackert.
    private func checkThread(mayDetach: Bool) {
        let start = segments.first { $0.id == focusID }?.start
        let place = scroll.frames.first { $0.start == start }?.top
        let head = max(scroll.tabHeight, scroll.head)
        // In der Zusammenfassung wandert die Linie der Aufgabe unter den Kopf und bleibt dabei am Faden.
        let touches = place.map { $0 - head < 8 && $0 - head > (tab == .summary ? -40 : -8) } ?? false
        let attached = isFollowing && tab != .marked && touches
        guard attached != isAttached, attached || mayDetach || !isFollowing else { return }
        isAttached = attached
    }

    /// Wer selbst blättert, wird nicht mehr mitgenommen. Solange nichts läuft, wandert die Stelle zum Abspielen mit.
    private func follow(_ value: ParagraphFrames.Value) {
        defer { scroll.offset = value.offset }
        scroll.frames = value.frames
        scroll.head = value.head
        let isUnder = value.offset < -8
        if isUnder != isScrolled { isScrolled = isUnder }
        // Ist das iPhone beschäftigt, dauert ein Sprung länger als gedacht; er zählt trotzdem nicht als eigenes Blättern.
        let isSettled = !scroll.isJumping && Date.now > scroll.pausedUntil
        defer { checkThread(mayDetach: isSettled) }
        guard tab == .text, isSettled, let last = scroll.offset, abs(value.offset - last) > 0.5 else { return }
        scroll.moved += abs(value.offset - last)
        guard scroll.moved > 12 else { return }
        if isFollowing { isFollowing = false }
        guard !player.isPlaying else { return }
        // Gelesen wird knapp unter dem festen Streifen.
        let line = scroll.tabHeight + 30
        guard let reached = value.frames.filter({ $0.top <= line }).max(by: { $0.top < $1.top }) else { player.cue(to: 0); return }
        let share = min(1, max(0, (line - reached.top) / max(1, reached.height)))
        player.cue(to: reached.start + (reached.end - reached.start) * Double(share))
    }

    /// Der Absatz, zu dem der Faden gerade läuft. „Markiert“ ist eine Auswahl, dort läuft keiner.
    private var threaded: Segment? { isAttached && tab != .marked ? segments.first { $0.id == focusID } : nil }

    /// Fester Kopf, auf allen drei Reitern derselbe: Reiter und der Streifen mit dem Punkt an der gehörten Stelle. Bei „Markiert“
    /// bleiben im Streifen nur die markierten Stücke voll gefärbt.
    private func head(_ proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            tabBar
            if !typeSize.isAccessibilitySize { whoLine.padding(.horizontal, AppRecipe.margin).padding(.top, showsTalk ? 0 : 4) }
            if showsLegend {
                BandLegend(people: BandCache.people(for: conversation), isOneLine: true)
                    .padding(.horizontal, AppRecipe.margin)
                    .padding(.top, 10)
            }
            if showsTalk {
                talkLegend
            } else if !segments.isEmpty, !showsBoldSummary {
                HeadStrip(player: player, band: BandCache.band(for: conversation), focus: threaded,
                          hits: tab == .marked ? segments.filter(\.marked).map(\.start) : [], cuts: cutLabels,
                          names: BandLegend.groups(BandCache.people(for: conversation)),
                          hasThread: tab != .marked, hasLens: tab == .text) { jump(to: $0, proxy) }
                    .padding(.top, 6)
                    .padding(.horizontal, AppRecipe.margin)
            }
        }
        .background(alignment: .bottom) {
            Rectangle().fill(P.line).frame(height: 1).opacity(isScrolled && (showsTalk || showsBoldSummary || threaded == nil) ? 1 : 0)
        }
        .background(P.paper)
        .background(HeightReader { scroll.tabHeight = $0 })
        .background(GeometryReader { geo in
            Color.clear.preference(key: ParagraphFrames.self,
                                   value: ParagraphFrames.Value(offset: 0, head: geo.frame(in: .named(Self.space)).maxY, frames: []))
        })
    }

    /// Neue Gestaltung der Zusammenfassung (`SummaryPage`): Das Abspielen steht dort bei seinem Satz, einen Streifen gibt es nicht.
    private var showsBoldSummary: Bool { isBold && tab == .summary }
    private var showsPlayer: Bool { !showsBoldSummary || keepsPlayer }

    /// Die Abschrift als Sprechblasen; „Markiert“ behält seinen Kopf.
    private var showsTalk: Bool { isBold && tab == .text && !segments.isEmpty }

    /// Fehlen Namen, steht an dieser Stelle „Wer spricht?“; bei sehr großer Schrift stehen die Namen nur in den Blasen.
    @ViewBuilder private var talkLegend: some View {
        let names = TalkNames(segments)
        if !names.hasUnnamed, !typeSize.isAccessibilitySize {
            TalkLegend(people: BandCache.people(for: conversation), names: names)
                .padding(.top, 10).padding(.bottom, 6)
                .padding(.horizontal, AppRecipe.margin)
        }
    }

    /// Farben und Namen nur in der Zusammenfassung (in der Abschrift steht der Name an jedem Absatz) und nur, wo Platz ist.
    private var showsLegend: Bool {
        guard !isBold, tab == .summary, conversation.summary?.isEmpty == false else { return false }
        guard typeSize <= .xLarge, UIScreen.main.bounds.height >= 800 else { return false }
        return !segments.isEmpty && segments.allSatisfy { !($0.speaker ?? "").isEmpty }
    }

    /// Was an den Lücken im Ton war, mit echter Uhrzeit.
    private var cutLabels: [CutLabels.Label] {
        gaps.compactMap { gap in
            GapText.label(gap, among: gaps, startedAt: conversation.createdAt).map { CutLabels.Label(time: gap.start, text: $0) }
        }
    }

    /// Reiter als Wörter, der gewählte fast schwarz und unterstrichen; darunter eine Haarlinie. Passen bei großer Schrift nicht
    /// alle drei ganz nebeneinander, steht der gewählte allein da und öffnet die Auswahl.
    private var tabBar: some View {
        ViewThatFits(in: .horizontal) {
            tabRow(22)
            tabRow(14)
            tabMenu
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        // Die Leiste steht fest über dem Text und darf ihn nicht verdrängen.
        .quietText()
    }

    /// Der Strich gehört zur Reihe: Über der Auswahl (`tabMenu`) stünde er sonst verloren unter keinem Wort.
    private func tabRow(_ spacing: CGFloat) -> some View {
        HStack(spacing: spacing) { tabButtons }
        // Ein Strich für alle: Er gleitet zum gewählten Wort, statt zu springen.
        .overlayPreferenceValue(TabMark.self) { place in
            GeometryReader { geo in
                if let place {
                    let rect: CGRect = geo[place]
                    Rectangle().fill(P.ink)
                        .frame(width: rect.width, height: 2)
                        .offset(x: rect.minX, y: rect.maxY - 2)
                        .animation(motion, value: tab)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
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
                    .typo(16, .semibold, relativeTo: .subheadline)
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
                .typo(16, .semibold, relativeTo: .subheadline)
                .foregroundStyle(selected ? P.ink : isBold ? P.small : P.muted)
                .lineLimit(1)
                .fixedSize()
                .padding(.vertical, 12)
                .anchorPreference(key: TabMark.self, value: .bounds) { selected ? $0 : nil }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? AccessibilityTraits.isSelected : AccessibilityTraits())
    }

    private var markedTitle: String {
        let count = segments.filter(\.marked).count
        guard count > 0 else { return T("transcript.tab.marked") }
        // „Markiert 2“ las sich wie ein zweiter Reiter desselben Namens.
        return isBold ? T("transcript.tab.marked") + " (\(count))" : T("transcript.tab.marked.n", count)
    }

    @ViewBuilder
    private var textList: some View {
        if segments.isEmpty, !isRewriting {
            VStack(alignment: .leading, spacing: 12) {
                let needsPermission = player.hasAudio && SystemSpeech.isDenied
                Text(needsPermission ? T("transcript.empty.notAllowed") : T("transcript.empty")).foregroundStyle(P.muted)
                if needsPermission {
                    Button(T("rec.openSettings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(PillButtonStyle())
                    .accessibilityIdentifier("transcript.openSettings")
                } else if player.hasAudio {
                    Button(T("transcript.redo")) { confirmRedo = true }.buttonStyle(PillButtonStyle())
                }
            }
            .padding(.top, 12)
            .pageText()
        }
        paragraphs(TranscriptEntry.list(segments, gaps: gaps))
    }

    /// Der erste Absatz ohne Namen, sonst der erste überhaupt.
    private var firstUnnamed: Segment? { segments.first { ($0.speaker ?? "").isEmpty } ?? segments.first }

    private var hasNames: Bool { segments.contains { !($0.speaker ?? "").isEmpty } }

    /// Eine Zeile unter den Reitern, solange Namen fehlen. Sobald ein Name vergeben ist, teilt sich der Streifen in zwei Spuren.
    private var whoSpeaks: some View {
        Button { speakerFor = firstUnnamed } label: {
            ViewThatFits(in: .horizontal) {
                if showsTalk { whoSpeaksWide }
                HStack(spacing: 8) { whoSpeaksTexts }
                VStack(alignment: .leading, spacing: 2) { whoSpeaksTexts }
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("transcript.whoSpeaks")
    }

    /// Neue Gestaltung: die Frage links, die Antwort rechts.
    private var whoSpeaksWide: some View {
        HStack(spacing: 6) {
            Text(T("transcript.whoSpeaks")).foregroundStyle(P.ink)
            Spacer(minLength: 12)
            Text(T("transcript.giveNames")).fontWeight(.semibold).foregroundStyle(P.ink)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(P.ink).iconSize().accessibilityHidden(true)
        }
        .lineLimit(1)
    }

    @ViewBuilder
    private var whoSpeaksTexts: some View {
        Text(T("transcript.whoSpeaks")).foregroundStyle(P.muted)
        Text(T("transcript.giveNames")).fontWeight(.semibold).foregroundStyle(P.ink).underline()
    }

    private func paragraphs(_ shown: [TranscriptEntry]) -> some View {
        let named = hasNames
        let voices = Band.voices(in: segments)
        let names: TalkNames? = showsTalk ? TalkNames(segments) : nil
        // Der Satz zu den Zeiten steht nur einmal.
        let firstWithoutAudio = gaps.filter(GapText.hasNoAudio).min { $0.start < $1.start }?.id
        // Eigener LazyVStack: Bei stundenlangen Gesprächen wird nur gezeichnet, was zu sehen ist.
        return LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(shown) { entry in
                switch entry {
                case .paragraph(let segment): paragraph(segment, voice: Band.voice(of: segment, in: voices), named: named, talk: names)
                case .gap(let gap):
                    GapRow(gap: gap, clock: GapText.clock(gap, among: gaps, startedAt: conversation.createdAt),
                           explainsTimes: gap.id == firstWithoutAudio, isFilling: work.isFilling(gap.id), canFill: player.hasAudio && !isBusy) { fill(gap) }
                        .pageText()
                }
            }
        }
    }

    private func paragraph(_ segment: Segment, voice: Band.Voice, named: Bool, isLarge: Bool = false, talk: TalkNames? = nil) -> some View {
        row(segment, voice: voice, named: named, isLarge: isLarge, talk: talk)
            .background(GeometryReader { geo in
                let frame = geo.frame(in: .named(Self.space))
                Color.clear.preference(key: ParagraphFrames.self, value: ParagraphFrames.Value(offset: 0, head: 0, frames: [
                    ParagraphFrames.Item(start: segment.start, end: segment.end, top: frame.minY, height: frame.height)
                ]))
            })
            .overlay(alignment: .top) { Color.clear.frame(height: 1).id(Self.topID(segment)).accessibilityHidden(true) }
            .id(segment.id)
            .contextMenu {
                Button { toggleMark(segment) } label: {
                    Label { Text(segment.marked ? T("transcript.unmark") : T("transcript.mark")) } icon: { Image(uiImage: FlagKey.menuIcon) }
                }
                Button(T("transcript.speaker"), systemImage: "person.crop.circle") { speakerFor = segment }
                Button(T("transcript.edit"), systemImage: "pencil") { editing = segment }
                Button(T("transcript.copy"), systemImage: "doc.on.doc") { UIPasteboard.general.string = segment.text }
                Button(T("transcript.paragraph.delete"), systemImage: "trash", role: .destructive) { remove(segment) }
            }
    }

    @ViewBuilder
    private func row(_ segment: Segment, voice: Band.Voice, named: Bool, isLarge: Bool, talk: TalkNames?) -> some View {
        let isFocus: Bool = tab == .text && segment.id == focusID
        if let talk {
            TalkRow(segment: segment, tone: talk.tone(of: segment.speaker),
                    showsName: talk.showsInBubbles || (named && typeSize.isAccessibilitySize), isFocus: isFocus,
                    isFollowing: isFollowing, limit: playerTop, player: player,
                    onSpeaker: { speakerFor = segment }, onPlay: { play(segment) }, onEdit: { edit(segment) })
        } else {
            ParagraphRow(segment: segment, voice: voice, showsWho: named, isAtThread: isFocus, isLarge: isLarge, player: player,
                         onSpeaker: { speakerFor = segment }, onPlay: { play(segment) }, onEdit: { edit(segment) })
        }
    }

    /// Tipp in den Text: Er lässt sich sofort ändern, dabei läuft kein Ton.
    private func edit(_ segment: Segment) {
        player.pause()
        editing = segment
    }

    /// Tipp auf die Zeit: Ab hier wird abgespielt, und der Text folgt wieder.
    private func play(_ segment: Segment) {
        isFollowing = true
        player.seek(to: segment.start)
        if !player.isPlaying { player.toggle() }
    }

    @ViewBuilder
    private var markedList: some View {
        let passages = MarkedPassage.list(segments)
        if passages.isEmpty {
            Text(T("transcript.marked.empty")).foregroundStyle(P.muted).padding(.top, 12).pageText()
        } else {
            let named = hasNames
            let voices = Band.voices(in: segments)
            LazyVStack(alignment: .leading, spacing: 18) {
                ForEach(passages) { passage in
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(passage.segments) { segment in
                            if segment.marked {
                                paragraph(segment, voice: Band.voice(of: segment, in: voices), named: named, isLarge: true)
                            } else {
                                ContextRow(segment: segment, voice: Band.voice(of: segment, in: voices)) { summaryJump = segment.start }
                            }
                        }
                    }
                }
            }
        }
    }

    /// Nach einem Absturz bei vollem Speicher: Der Ton ist sicher, aber noch nicht abspielbar.
    private var waitingNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("rescue.waiting.title")).font(.headline).foregroundStyle(P.ink)
            Text(T("rescue.waiting.body")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(isRestoring ? T("rec.state.finishing") : T("common.retry")) { restoreAudio() }
                .font(.subheadline.weight(.semibold)).foregroundStyle(P.ink)
                .frame(minHeight: 44)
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
            ProgressView(value: share).tint(P.ink)
            Button(T("common.cancel")) { work.cancel() }
                .font(.subheadline.weight(.semibold)).foregroundStyle(P.ink)
                .frame(minHeight: 44)
        }
        .paperCard()
        .padding(.vertical, 10)
    }

    @ViewBuilder
    private var summaryBlock: some View {
        if isBold {
            boldSummary
        } else if let text = conversation.summary, !text.isEmpty {
            summaryText(SummaryLine.parse(text))
        } else {
            summaryOffer.pageText()
        }
    }

    @ViewBuilder
    private var boldSummary: some View {
        let lines: [SummaryLine] = SummaryLine.parse(conversation.summary ?? "")
        if lines.isEmpty {
            SummaryOffer(canSummarize: canSummarize, problem: summaryProblem, progress: isSummarizing ? summaryProgress : nil, hasText: !segments.isEmpty,
                         onMake: { makeSummary() }, onShowMarked: { tab = .marked })
                .padding(.top, 16)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                summaryState.pageText()
                SummaryPage(plan: SummaryPlan(lines, done: conversation.doneTasks), segments: segments,
                            people: BandCache.people(for: conversation), player: player, onToggle: { toggleTask($0) }, onJump: { summaryJump = $0 })
                    .padding(.top, 16)
                gapsNote
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// `-shotAI YES` und `-shotAI NO` nur für Bildschirmfotos: Ein Simulator hat kein Sprachmodell.
    private var canSummarize: Bool {
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotAI") != nil { return UserDefaults.standard.bool(forKey: "shotAI") }
        #endif
        return OnDeviceSummary.isAvailable
    }

    @ViewBuilder
    private var summaryOffer: some View {
        if OnDeviceSummary.isAvailable {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("summary.available")).foregroundStyle(P.muted)
                Button {
                    makeSummary()
                } label: {
                    HStack {
                        if isSummarizing { ProgressView().tint(P.paper) }
                        Text(isSummarizing ? summaryProgress : T("summary.make"))
                    }
                }
                .buttonStyle(PillButtonStyle())
                .disabled(isSummarizing || segments.isEmpty)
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
                    .foregroundStyle(P.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
            .padding(.top, 8)
        }
    }

    /// Oben derselbe Kopf wie in der Abschrift; sein Faden endet im Kästchen der nächsten offenen Aufgabe. Dann die übrigen
    /// Aufgaben und worüber gesprochen wurde, jeweils mit der Stelle im Gespräch, wenn sie eindeutig ist.
    private func summaryText(_ lines: [SummaryLine]) -> some View {
        let tasks = lines.filter(\.isTask).map(\.text)
        let points = lines.filter { !$0.isTask }.map(\.text)
        let done = conversation.doneTasks
        let open = tasks.filter { !done.contains($0) }
        // Ohne Aufgaben steht der erste Punkt am Faden.
        let lead = open.first ?? (tasks.isEmpty ? points.first : nil)
        let others = Array(open.dropFirst()) + tasks.filter { done.contains($0) }
        let rest = tasks.isEmpty ? Array(points.dropFirst()) : points
        let leadHasPlace = lead.flatMap { SummaryLine.time(of: $0, in: segments) } != nil
        return VStack(alignment: .leading, spacing: 0) {
            summaryState.pageText()
            summaryLead(lead, isTask: !open.isEmpty)
            if open.isEmpty, !tasks.isEmpty { summaryHeading(T("summary.todo")).padding(.top, 22) }
            ForEach(Array(others.enumerated()), id: \.offset) { _, text in
                taskRow(text, isDone: done.contains(text)).padding(.leading, open.isEmpty || !leadHasPlace ? 0 : ThreadPath.indent)
            }
            if !rest.isEmpty {
                // Steht schon der erste Punkt am Faden, trägt er die Überschrift.
                if !tasks.isEmpty { summaryHeading(T("summary.talked")).padding(.top, 30).padding(.bottom, 4) }
                ForEach(Array(rest.enumerated()), id: \.offset) { index, text in
                    if index > 0 || tasks.isEmpty { Rectangle().fill(P.line).frame(height: 1) }
                    pointRow(text)
                }
            }
            gapsNote
            // Bei sehr großer Schrift am Ende des Texts, sonst fest über dem Abspieler (`playerCard`).
            if typeSize.isAccessibilitySize { onDeviceNote.padding(.top, 14) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein Teil des Gesprächs fehlt, also auch in der Zusammenfassung.
    @ViewBuilder private var gapsNote: some View {
        if gaps.contains(where: \.isLoss) {
            Text(T("summary.gaps")).font(.subheadline).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .pageText()
                .padding(.top, 14)
        }
    }

    private var onDeviceNote: some View {
        Label(T("summary.onDevice"), systemImage: "lock").font(.footnote).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .pageText()
    }

    /// Der Hinweis steht am Ende der Zusammenfassung und ist immer ganz zu lesen, nie halb hinter dem Abspieler.
    private var pinsOnDeviceNote: Bool {
        // In der neuen Gestaltung steht er auf der Seite selbst (`CheckNote`).
        !isBold && tab == .summary && conversation.summary?.isEmpty == false && !typeSize.isAccessibilitySize
    }

    /// Veraltet oder gerade in Arbeit.
    @ViewBuilder
    private var summaryState: some View {
        if conversation.isSummaryOutdated == true {
            Text(T("summary.outdated")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            if OnDeviceSummary.isAvailable, !isSummarizing {
                Button(T("summary.again")) { makeSummary() }
                    .buttonStyle(.plain)
                    .font(.subheadline.weight(.semibold)).foregroundStyle(P.ink).underline()
                    .frame(minHeight: 44)
            }
        }
        if isSummarizing {
            HStack(spacing: 8) {
                ProgressView()
                Text(summaryProgress).font(.subheadline).foregroundStyle(P.muted)
            }
            .padding(.top, 12)
        }
    }

    private func summaryHeading(_ text: String, inset: CGFloat = 0) -> some View {
        FitText(text: text, size: 20, weight: .semibold, style: .title3, inset: inset).foregroundStyle(P.ink)
            .accessibilityAddTraits(.isHeader)
    }

    /// Die wichtigste Zeile mit der Linie der Stimme, die sie gesagt hat. Steht der Punkt im Kopf an ihrer Stelle, schließt der Faden
    /// oben an. Ohne eindeutige Stelle gibt es keine Linie.
    @ViewBuilder
    private func summaryLead(_ text: String?, isTask: Bool) -> some View {
        if let text {
            let place = SummaryLine.time(of: text, in: segments).flatMap { Self.paragraph(at: $0, in: segments) }
            VStack(alignment: .leading, spacing: 12) {
                summaryHeading(isTask ? T("summary.todo") : T("summary.talked"), inset: ThreadPath.indent)
                if isTask {
                    TaskAtThread(text: text, size: 24) { checkbox(text, isDone: false) } detail: {
                        placeButton(text)
                        listenButton(text)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 3) {
                        ThreadSentence(text: text, size: 24)
                        placeButton(text)
                        listenButton(text)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, place == nil ? 0 : ThreadPath.indent)
            .padding(.top, 14)
            .overlayPreferenceValue(ThreadEnd.self) { box in
                if let place {
                    GeometryReader { geo in
                        ThreadTail(color: ConversationBand.ringColor(Band.voice(of: place, in: Band.voices(in: segments))),
                                   isAttached: threaded?.id == place.id, box: box.map { geo[$0] })
                    }
                    .allowsHitTesting(false)
                }
            }
            .background { if let place { leadFrame(place) } }
        }
    }

    /// Meldet die Lage der Aufgabe wie die eines Absatzes, damit der Faden weiß, ob er sie erreicht.
    private func leadFrame(_ place: Segment) -> some View {
        GeometryReader { geo in
            let frame = geo.frame(in: .named(Self.space))
            Color.clear.preference(key: ParagraphFrames.self, value: ParagraphFrames.Value(offset: 0, head: 0, frames: [
                ParagraphFrames.Item(start: place.start, end: place.end, top: frame.minY, height: frame.height)
            ]))
        }
    }

    private func checkbox(_ text: String, isDone: Bool) -> some View {
        Button {
            toggleTask(text)
        } label: {
            TaskBox(isDone: isDone).largerTapArea()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityAddTraits(isDone ? .isSelected : [])
    }

    private func toggleTask(_ text: String) {
        Haptics.tick()
        let done: [String] = conversation.doneTasks
        // Erledigtes rückt sichtbar zu den übrigen Aufgaben.
        withAnimation(motion) {
            conversation.doneTasks = done.contains(text) ? done.filter { $0 != text } : done + [text]
            persist()
        }
    }

    private func taskRow(_ text: String, isDone: Bool) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let side: CGFloat = TaskBox.side(typeSize)
        let inset: CGFloat = ThreadPath.indent + side + TaskBox.gap
        // Drei Punkt höher als der Text: Die Mitte des Kästchens liegt auf der ersten Zeile.
        let lift: CGFloat = isLarge
            ? max(0, (TaskBox.lineHeight(of: text, style: .body, isStyleSize: true, typeSize: typeSize, inset: inset) - side) / 2) : -3
        return HStack(alignment: .top, spacing: TaskBox.gap) {
            checkbox(text, isDone: isDone).padding(.top, lift)
            VStack(alignment: .leading, spacing: 0) {
                FitText(text: text, isStyleSize: true, inset: inset)
                    .strikethrough(isDone)
                    .foregroundStyle(isDone ? P.muted : P.ink)
                    // Das Kästchen sagt denselben Satz.
                    .accessibilityHidden(true)
                if isDone { doneNote.padding(.top, 2) }
                placeButton(text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 20)
    }

    /// Der Stand steht als Wort da, nicht nur als Kästchen: „Erledigt“. Was offen ist, sagt schon die Überschrift „Zu erledigen“.
    private var doneNote: some View {
        Text(T("summary.done"))
            .font(.subheadline)
            .foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Spielt den Absatz zur obersten Zeile ab, ohne die Zusammenfassung zu verlassen. Er steht an der Textkante seiner Aufgabe und nicht über
    /// die ganze Breite: Sonst trennte er die offene von den erledigten. Ohne eindeutige Stelle oder ohne Ton gibt es ihn nicht.
    @ViewBuilder
    private func listenButton(_ text: String) -> some View {
        if player.hasAudio, let time = SummaryLine.time(of: text, in: segments) {
            let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
            Button {
                Haptics.tap()
                if player.isPlaying { player.pause() } else { player.play(from: time, until: Self.paragraph(at: time, in: segments)?.end ?? time) }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").accessibilityHidden(true)
                    Text(player.isPlaying ? T("player.pause") : T("summary.listen"))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(P.ink)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .frame(minHeight: 44)
                .background(P.card, in: shape)
                .overlay { shape.stroke(P.line, lineWidth: 1.5) }
                .contentShape(shape)
            }
            .buttonStyle(PressStyle())
            // Die Zeit steht schon in der Zeile darüber („Dr. Brandt, 06:06“); vorgelesen gehört sie dazu.
            .accessibilityLabel(player.isPlaying ? T("player.pause") : T("summary.listen") + ", " + TimeText.clock(time))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 12)
        }
    }

    private func pointRow(_ text: String) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 14))
        return layout {
            FitText(text: text, isStyleSize: true).foregroundStyle(P.ink)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
            placeButton(text, showsSpeaker: false)
        }
        .padding(.vertical, 10)
    }

    /// „Dr. Brandt, 06:06“: springt dorthin, wo es besprochen wurde.
    @ViewBuilder
    private func placeButton(_ text: String, showsSpeaker: Bool = true) -> some View {
        if let time = SummaryLine.time(of: text, in: segments) {
            let speaker = showsSpeaker ? Self.paragraph(at: time, in: segments)?.speaker.map(Speaker.display) : nil
            Button { summaryJump = time } label: {
                Text([speaker, TimeText.clock(time)].compactMap { $0 }.joined(separator: ", "))
                    .font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: !showsSpeaker, vertical: true)
                    .largerTapArea()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("summary.jump", TimeText.clock(time)))
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            if isBold { boldBarTitle } else { barTitle }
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
        // Zwei einzelne runde Knöpfe statt einer gemeinsamen Kapsel.
        if #available(iOS 26.0, *) { ToolbarSpacer(.fixed, placement: .topBarTrailing) }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Section(metaLine) {
                    Button(T("transcript.rename"), systemImage: "pencil") { newTitle = conversation.title; renaming = true }
                }
                if player.hasAudio, !isBusy {
                    Button(T("transcript.redo"), systemImage: "arrow.clockwise") { confirmRedo = true }
                }
                // Auf der Seite steht der Knopf nur, wenn die Zusammenfassung veraltet ist.
                if conversation.summary?.isEmpty == false, OnDeviceSummary.isAvailable, !isSummarizing {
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

    /// Ändert den jetzigen Stand, nicht die Kopie dieser Seite (`Edits`). `false`: Den Absatz gibt es nicht mehr.
    @discardableResult
    private func change(_ edit: (Conversation) -> Bool) -> Bool {
        let found = edit(conversation)
        segments = conversation.segments
        persist()
        return found
    }

    /// An diesem Gespräch wird gerade geschrieben. (Läuft ein anderes, sagt das erst der Tipp.)
    private var isBusy: Bool { work.job.map { $0.id == conversation.id } ?? false }
    private var isRewriting: Bool { work.isRewriting(conversation.id) }

    /// Lässt sich die Korrektur nicht sichern, bleibt der bisherige Text stehen und das Blatt mit dem Getippten offen.
    private func correct(_ segment: Segment, text: String) -> EditSegmentView.Outcome {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean != segment.text else { return .saved }
        let outcome = conversation.change(save: context.save) { $0.correct(segment.id, text: clean) }
        if outcome == .saved { segments = conversation.segments }
        return outcome
    }

    /// Löscht sofort und bietet einige Sekunden „Rückgängig“ an, statt vorher zu fragen: Der Ton bleibt ohnehin.
    private func remove(_ segment: Segment) {
        let copy = conversation.segments.first { $0.id == segment.id } ?? segment
        let outcome = conversation.change(save: context.save) { $0.removeParagraph(segment.id) }
        withAnimation(motion) {
            segments = conversation.segments
            if outcome == .saved { removed = copy }
        }
        // „Absatz gelöscht“ mit „Rückgängig“ gibt es nur, wenn er wirklich weg ist.
        guard outcome == .saved else { tell(outcome == .outdated ? T("transcript.outdated") : T("save.failed")); return }
        AccessibilityNotification.Announcement(T("transcript.paragraph.deleted")).post()
    }

    private func restore(_ segment: Segment) {
        withAnimation(motion) {
            change { $0.restoreParagraph(segment) }
            removed = nil
        }
    }

    private func toggleMark(_ segment: Segment) {
        if !change({ $0.toggleMark(segment.id) }) { tell(T("transcript.outdated")) }
    }

    /// Ist ein Blatt offen, wartet die Meldung, bis es zu ist.
    private func tell(_ message: String) {
        if speakerFor != nil || editing != nil {
            problemAfterSheet = [problemAfterSheet, message].compactMap { $0 }.joined(separator: "\n\n")
        } else {
            problem = message
        }
    }

    private func showWaitingProblem() {
        guard let message = problemAfterSheet else { return }
        problemAfterSheet = nil
        problem = message
    }

    /// „Heute, 14:05“ oder „22. Dez., 14:05, von Hand korrigiert“.
    static func versionTitle(_ version: TranscriptVersion, now: Date) -> String {
        guard let saved = version.savedAt else { return T("transcript.version.older") }
        let when = DayText.short(saved, now: now) + ", " + DayText.time(saved)
        return version.isHandEdited == true ? T("transcript.version.byHand", when) : when
    }

    /// Speichert und sagt es, wenn das nicht geht.
    @discardableResult
    private func persist() -> Bool {
        do { try context.save(); return true } catch { tell(T("save.failed")); return false }
    }

    private func reload() {
        segments = conversation.segments
        gaps = conversation.gaps
        versions = conversation.previousVersions
        if !segments.contains(where: { $0.id == focusID }) { focusID = Self.paragraph(at: player.currentTime, in: segments)?.id }
    }

    /// Setzt eine neue Fassung ein. Lässt sie sich nicht speichern, bleibt die bisherige.
    private func replace(with version: TranscriptVersion) {
        removed = nil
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
            let result = await Rescue.retry(conversation, context: context)
            isRestoring = false
            guard let done = result, !conversation.isDeleted, conversation.modelContext != nil else { return }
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
        case "edit": editing = segments.first
        case "undo": if segments.count > 1 { remove(segments[1]) }
        case "summaryError" where isBold: summaryProblem = OnDeviceSummary.message(for: OnDeviceSummary.Failure.failed)
        case "summaryError": problem = OnDeviceSummary.message(for: OnDeviceSummary.Failure.failed)
        default: break
        }
    }

    private func share(_ format: ExportFormat) {
        // Text und Ton immer gratis; PDF und Untertitel gehören zum Abo.
        guard FreePlan.allows(format, hasAccess: core.purchases.hasPlus) else { openPlus(); return }
        if let url = Exporter.file(format, conversation: conversation, options: .saved) {
            shareItem = ShareFile(url: url)
        } else {
            problem = T("export.failed")
        }
    }

    private func makeSummary() {
        guard FreePlan.allowsSummary(hasAccess: core.purchases.hasPlus) else { openPlus(); return }
        guard summary.job == nil else { problem = T("summary.other"); return }
        summaryProblem = nil
        summary.start(conversation, context: context)
    }

    private var isSummarizing: Bool { summary.job?.id == conversation.id }

    private var summaryProgress: String {
        let share = isSummarizing ? summary.job?.share ?? 0 : 0
        return share > 0 ? T("summary.working.share", Int((share * 100).rounded())) : T("summary.working")
    }

    private func transcribeAgain(_ language: String) {
        player.pause()
        guard work.job == nil else { problem = T("transcript.redo.other"); return }
        tab = .text
        // Der gelöschte Absatz gehört zur bisherigen Fassung.
        removed = nil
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
        tell(message)
    }

    private func showSummaryMessage() {
        guard !work.isRecording, let message = summary.takeMessage(for: conversation.id) else { return }
        if showsBoldSummary, conversation.summary?.isEmpty != false {
            summaryProblem = message
            AccessibilityNotification.Announcement(message).post()
        } else {
            tell(message)
        }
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

/// Der gewählte Reiter meldet hier seine Lage: Dort steht der Strich.
private struct TabMark: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) { value = value ?? nextValue() }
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

/// „Abschrift neu erstellen“: was neu wird und was bleibt, und
/// die Sprache, in der gesprochen wurde (falls sie bei der Aufnahme falsch war). Alle Sprachen stehen auf einen Blick da, die Länder erst
/// unter der gewählten.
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

    /// Je Sprache die erste Fassung.
    private var firsts: [String] {
        var seen: Set<String> = []
        return languages.filter { seen.insert(Self.base($0)).inserted }
    }

    /// Die Länder der gewählten Sprache, wenn es mehrere gibt.
    private var countries: [String] {
        let same = languages.filter { Self.base($0) == Self.base(language) }
        return same.count > 1 ? same : []
    }

    private static func base(_ code: String) -> String { String(code.prefix(2)) }

    private static func country(_ code: String) -> String {
        AppLanguageChoice.locale.localizedString(forRegionCode: String(code.suffix(2))) ?? code
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Text(T("transcript.redo")).typo(28, .semibold, relativeTo: .title).foregroundStyle(P.ink)
                    .bigTitle()
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { dismiss() } label: { HeadIcon(symbol: "xmark") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.cancel"))
            }
            .padding(.horizontal, AppRecipe.margin)
            .padding(.top, 24).padding(.bottom, 8)
            ScrollView { page }.scrollBounceBehavior(.basedOnSize)
            Button(T("transcript.redo.go")) { dismiss(); onStart(language) }
                .buttonStyle(PillButtonStyle())
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 12)
                .padding(.bottom, ScreenEdge.gap(40))
                .accessibilityIdentifier("redo.go")
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .presentationCornerRadius(36)
        .presentationDragIndicator(.visible)
        .presentationBackground(P.paper)
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("transcript.redo.body")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
            Text(T("transcript.redo.language")).paperHeading()
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 28).padding(.bottom, 14)
            ChipLayout(spacing: 8) {
                ForEach(firsts, id: \.self) { code in
                    let isSelected = Self.base(code) == Self.base(language)
                    chip(ProfileView.shortLanguageName(code), isSelected: isSelected) { if !isSelected { language = code } }
                }
            }
            if !countries.isEmpty {
                ChipLayout(spacing: 8) {
                    ForEach(countries, id: \.self) { code in
                        chip(Self.country(code), isSelected: code == language) { language = code }
                            .accessibilityLabel(ProfileView.languageName(code))
                    }
                }
                .padding(.top, 20)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.bottom, 16)
    }

    private func chip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        return Button { Haptics.tick(); action() } label: {
            Text(title).font(.callout.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? P.paper : P.ink)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .frame(minHeight: 44)
                .background(isSelected ? P.ink : P.card, in: shape)
                .overlay { if !isSelected { shape.strokeBorder(P.voice3, lineWidth: 1) } }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
                    .foregroundStyle(P.ink)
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
        .padding(.leading, ThreadPath.indent)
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
    enum Outcome {
        case saved
        /// Den Absatz gibt es nicht mehr (die Abschrift wurde inzwischen neu erstellt). Das Blatt bleibt mit dem Text offen.
        case outdated
        /// Der Speicher ist voll. Auch dann bleibt das Blatt offen.
        case notSaved
    }

    let original: String
    let onSave: (String) -> Outcome
    /// Alles gelöscht und gesichert: Der leere Absatz soll nicht stehen bleiben.
    let onDelete: () -> Void
    @State private var text: String
    @State private var confirmDelete = false
    @State private var confirmDiscard = false
    @State private var isOutdated = false
    @State private var isNotSaved = false
    @Environment(\.dismiss) private var dismiss
    private typealias P = AppRecipe.Palette

    init(text: String, onSave: @escaping (String) -> Outcome, onDelete: @escaping () -> Void) {
        original = text
        self.onSave = onSave
        self.onDelete = onDelete
        _text = State(initialValue: text)
    }

    /// Dann schließt das Blatt nicht durch Wischen, und „Abbrechen“ fragt erst: Das Getippte wäre sonst weg.
    private var hasChanges: Bool { Edits.hasUnsaved(text, original: original) }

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
                .alert(T("transcript.edit.outdated.title"), isPresented: $isOutdated) {
                    Button(T("transcript.edit.outdated.copy")) { UIPasteboard.general.string = text; dismiss() }
                    Button(T("transcript.edit.outdated.back"), role: .cancel) {}
                } message: {
                    Text(T("transcript.edit.outdated.body"))
                }
                .alert(T("save.failed"), isPresented: $isNotSaved) { Button(T("common.ok")) {} }
                .confirmationDialog(T("transcript.edit.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                    Button(T("transcript.edit.discard"), role: .destructive) { dismiss() }
                    Button(T("transcript.edit.outdated.back"), role: .cancel) {}
                }
                .navigationTitle(T("export.txt"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel"), action: cancel).accessibilityIdentifier("edit.cancel") }
                    ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save).accessibilityIdentifier("edit.save") }
                }
        }
        .interactiveDismissDisabled(hasChanges)
    }

    private func cancel() {
        if hasChanges { confirmDiscard = true } else { dismiss() }
    }

    private func save() {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { confirmDelete = true; return }
        switch onSave(text) {
        case .saved: dismiss()
        case .outdated: isOutdated = true
        case .notSaved: isNotSaved = true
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

/// Ein Absatz: links die Linie in der Farbe der Stimme, darüber Name (Tipp ändert ihn), Zeit (Tipp spielt ab) und Fähnchen, dann der
/// Text. Eigene Ansicht, damit beim Abspielen nur die sichtbaren Absätze neu gezeichnet werden.
struct ParagraphRow: View {
    let segment: Segment
    let voice: Band.Voice
    /// „Wer?“ zeigen, solange erst ein Teil benannt ist.
    var showsWho = true
    /// Der Absatz am Faden: größer gesetzt, seine Linie schließt oben an den Faden an.
    var isAtThread = false
    /// Eine markierte Stelle unter „Markiert“: größer als das, was davor und danach gesagt wurde.
    var isLarge = false
    let player: Player
    let onSpeaker: () -> Void
    let onPlay: () -> Void
    let onEdit: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette
    private var name: String { segment.speaker.map(Speaker.display) ?? "" }

    /// Die laufende Stelle hebt die Größe ab, nicht ein Verblassen der anderen: Alles bleibt dunkel und lesbar. Sehr lange Absätze
    /// füllten groß den ganzen Bildschirm; bei sehr großer Schrift sind ohnehin alle groß.
    private var size: CGFloat {
        guard isAtThread || isLarge, !typeSize.isAccessibilitySize else { return typeSize.isAccessibilitySize ? 18 : 17 }
        return segment.text.count > 240 ? 20 : isAtThread ? 24 : 22
    }

    private var isCurrent: Bool {
        player.isPlaying && player.currentTime >= segment.start && player.currentTime < segment.end + 0.3
    }

    var body: some View {
        VStack(alignment: .leading, spacing: isAtThread ? 4 : 2) {
            VoiceLine(name: name, time: segment.start, asksWho: showsWho, isMarked: segment.marked && !isLarge, isActive: isCurrent && !isAtThread,
                      onName: onSpeaker, onTime: onPlay)
            FitText(text: segment.text, size: size, style: .body, inset: ThreadPath.indent)
                .lineSpacing(isAtThread ? 2 : 1)
                .foregroundStyle(P.ink)
                .modifier(WholeWords())
                .accessibilityAction(named: Text(T("transcript.edit")), onEdit)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, ThreadPath.indent)
        // Innen oder außen: Der Text steht in beiden Fällen gleich hoch, nur die Linie reicht am Faden bis an die Oberkante.
        .padding(.top, isAtThread ? Self.space : 0)
        .overlay(alignment: .leading) {
            Rectangle().fill(isAtThread ? ConversationBand.ringColor(voice) : ConversationBand.color(voice))
                .frame(width: 3)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: isAtThread ? 0 : 1.5, bottomLeadingRadius: 1.5,
                                                  bottomTrailingRadius: 1.5, topTrailingRadius: isAtThread ? 0 : 1.5))
                // Reicht unter den Faden im Kopf, damit an der Naht kein Spalt bleibt.
                .padding(.top, isAtThread ? -3 : 0)
        }
        .padding(.top, isAtThread ? 0 : Self.space)
        .padding(.bottom, Self.space)
        .background {
            // Nur wer beim Hören selbst weiterblättert, sieht hier, welcher Absatz läuft.
            if isCurrent, !isAtThread {
                RoundedRectangle(cornerRadius: 16, style: .continuous).fill(P.marker).padding(.horizontal, -12)
            }
        }
        // Name und Zeit sind eigene Knöpfe und behalten ihren Tipp.
        .contentShape(Rectangle())
        .onTapGesture(perform: onEdit)
    }

    private static let space: CGFloat = 9

    /// Keine Silbentrennung: Sie macht manche Absätze eine Zeile länger als gemessen und schneidet sie ab. Mit „en“ trennte iOS
    /// nach englischen Regeln („spä-ter“); für Indonesisch hat es kein Trennwörterbuch.
    /// Kopieren steht im Menü beim langen Druck (Textauswahl würde dieses Menü verdecken).
    struct WholeWords: ViewModifier {
        func body(content: Content) -> some View {
            content
                .environment(\.locale, Locale(identifier: "en"))
                .typesettingLanguage(Locale.Language(identifier: "id"))
        }
    }
}

/// Eine Stelle unter „Markiert“: der markierte Absatz und, was unmittelbar davor und danach gesagt wurde. Liegen Markierungen
/// nebeneinander, bilden sie eine Stelle (reine Rechnung).
struct MarkedPassage: Identifiable, Equatable {
    var segments: [Segment]
    var id: UUID { segments[0].id }

    static func list(_ segments: [Segment]) -> [MarkedPassage] {
        var result: [MarkedPassage] = []
        var last = -2
        for index in segments.indices {
            guard segments[max(0, index - 1)...min(segments.count - 1, index + 1)].contains(where: \.marked) else { continue }
            if index == last + 1 { result[result.count - 1].segments.append(segments[index]) } else { result.append(MarkedPassage(segments: [segments[index]])) }
            last = index
        }
        return result
    }
}

/// Was vor oder nach einer markierten Stelle gesagt wurde: leise, höchstens drei Zeilen. Ein Tipp zeigt es in der Abschrift.
private struct ContextRow: View {
    let segment: Segment
    let voice: Band.Voice
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: onOpen) {
            FitText(text: segment.text, style: .subheadline, isStyleSize: true, inset: ThreadPath.indent)
                .foregroundStyle(AppRecipe.Palette.muted)
                .multilineTextAlignment(.leading)
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, ThreadPath.indent)
                .overlay(alignment: .leading) { Capsule().fill(ConversationBand.color(voice)).frame(width: 3) }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel([segment.speaker.map { Speaker.display($0) }, segment.text].compactMap { $0 }.joined(separator: ": "))
    }
}

/// Meldet, wenn der Ton in einen anderen Absatz läuft. Eigene Ansicht: Nur sie liest fünfmal je Sekunde die Zeit.
private struct FocusWatcher: View {
    let player: Player
    let segments: [Segment]
    let onChange: (UUID) -> Void

    var body: some View {
        let id = TranscriptView.paragraph(at: player.currentTime, in: segments)?.id
        Color.clear.onChange(of: id) { _, id in if let id { onChange(id) } }
    }
}

/// Der feste Streifen über der Abschrift. Tippen oder Ziehen springt an die Stelle; vom gehörten Stück läuft der Faden bis zur Unterkante,
/// dort übernimmt ihn die Linie des Absatzes.
/// Mit `hasLens` ist er groß und zeigt nur die Umgebung der gehörten Stelle, mit Fähnchen und der Zeit jedes Absatzes; sonst und bei kurzen
/// Gesprächen das ganze Gespräch. Weit springt man mit dem Schieber am Abspieler (`PlayerBand`). Die Höhe bleibt beim Abspielen und Ziehen
/// gleich, der Text darunter bewegt sich nicht.
private struct HeadStrip: View {
    let player: Player
    let band: Band
    /// Der Absatz am Faden; `nil` = kein Faden.
    let focus: Segment?
    /// Stücke, die voll gefärbt bleiben; leer = alle.
    var hits: [Double] = []
    var cuts: [CutLabels.Label] = []
    /// Wer in welcher Reihe spricht; ab drei Personen stehen die Namen links an ihren Reihen.
    var names: [BandLegend.Group] = []
    /// Unter „Markiert“ läuft kein Faden; dann beginnt der Text höher.
    var hasThread = true
    var hasLens = false
    let onJump: (Double) -> Void
    /// Beim Ziehen wandert der Punkt mit, gesprungen wird beim Loslassen. Bricht das System die Geste ab, ist er von selbst zurück.
    @GestureState private var drag: Drag? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    private struct Drag: Equatable {
        var time: Double
        /// Der Ausschnitt beim Aufsetzen: Er steht still, solange gezogen wird. `nil` = der ganze Streifen.
        var lens: ClosedRange<Double>?
    }

    /// Reihe des großen Streifens über der Abschrift und des ganzen über den anderen Reitern.
    private static let largeLane: CGFloat = 20
    private static let plainLane: CGFloat = 8
    private static let depth: CGFloat = 12
    private var lane: CGFloat { hasLens ? Self.largeLane : Self.plainLane }
    /// Platz der Namen links vom Streifen. Bei sehr großer Schrift stehen sie nur an den Absätzen.
    private var room: CGFloat { hasLens && names.count > 2 && !typeSize.isAccessibilitySize ? 84 : 0 }
    /// Streifen, Bogen und ein kurzes gerades Stück.
    private var height: CGFloat { hasLens ? 92 : hasThread ? 68 : 50 }

    var body: some View {
        let drag = drag
        // In einer Sprechpause bleibt der Punkt am Ende seines Absatzes.
        let time = drag?.time ?? focus.map { min(max(player.currentTime, $0.start), max($0.start, $0.end - 0.01)) } ?? player.currentTime
        let range = drag != nil ? drag?.lens : hasLens ? band.lens(at: time) : nil
        return GeometryReader { geo in
            ZStack(alignment: .top) {
                if let range {
                    // Der nächste Absatz blendet über.
                    ZStack(alignment: .top) { excerpt(time, in: range).id(shownParagraph(time)).transition(.opacity) }
                        .animation(reduceMotion || drag != nil ? nil : .easeInOut(duration: 0.25), value: shownParagraph(time))
                } else {
                    strip(band, at: time, cuts: cuts)
                }
                if room > 0 { rowNames }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .updating($drag) { value, state, _ in
                    let lens = state == nil ? range : state?.lens
                    state = Drag(time: target(value, width: geo.size.width, in: lens), lens: lens)
                }
                .onEnded { value in
                    let lens = drag == nil ? range : drag?.lens
                    onJump(target(value, width: geo.size.width, in: lens))
                })
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel(T("player.position"))
        .accessibilityValue(TimeText.clock(player.currentTime))
        .accessibilityAdjustableAction { direction in
            onJump(max(0, min(band.duration, player.currentTime + (direction == .increment ? 15 : -15))))
        }
    }

    /// Je Reihe ihr Name, auf derselben Höhe.
    private var rowNames: some View {
        let rows = BandRows(band, lane: lane)
        let top = ConversationBand.top(rows, showsFlags: true, hasRing: true)
        return ZStack(alignment: .topLeading) {
            ForEach(names, id: \.voice) { group in
                Text(group.names).font(.system(size: 12, weight: .semibold)).foregroundStyle(AppRecipe.Palette.ink)
                    // Nie verkleinert: Alle Namen stehen in einer Größe auf der Linie ihrer Spur.
                    .lineLimit(1)
                    .frame(width: room - 8, height: rows.lane, alignment: .leading)
                    .offset(y: top + rows.top(of: group.voice))
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Der Streifen mit Punkt und Faden. `timesFrom`: Anfang des Ausschnitts, dann stehen die Zeiten in den Stücken.
    private func strip(_ shown: Band, at place: Double, cuts: [CutLabels.Label], timesFrom: Double? = nil) -> some View {
        ZStack(alignment: .top) {
            ConversationBand(band: shown, ring: place, hits: hits, lane: lane, hidesRingAtStart: focus == nil, timesFrom: timesFrom)
                .padding(.leading, room)
            if !cuts.isEmpty { CutLabels(band: shown, labels: cuts).padding(.leading, room) }
            if focus != nil, drag == nil {
                ThreadCanvas(band: shown, ring: place, lane: lane, depth: Self.depth, runsOut: true, inset: room)
            }
        }
    }

    private func excerpt(_ time: Double, in range: ClosedRange<Double>) -> some View {
        let labels = cuts.filter { range.contains($0.time) }.map { CutLabels.Label(time: $0.time - range.lowerBound, text: $0.text) }
        return strip(band.excerpt(range), at: time - range.lowerBound, cuts: labels, timesFrom: range.lowerBound)
    }

    /// Beim Ziehen gilt der Ausschnitt durchgehend als derselbe.
    private func shownParagraph(_ time: Double) -> Double {
        guard drag == nil else { return -1 }
        return band.spans.last { $0.start <= time + 0.01 }?.start ?? 0
    }

    /// Zieh-Ort und Zeichnung benutzen dieselbe Umrechnung, auch über einen Schnitt hinweg.
    private func target(_ value: DragGesture.Value, width: CGFloat, in lens: ClosedRange<Double>?) -> Double {
        let share = width > room ? min(1, max(0, Double((value.location.x - room) / (width - room)))) : 0
        if let lens { return lens.lowerBound + BandLayout(band.excerpt(lens)).time(at: share) }
        return BandLayout(band).time(at: share)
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
        /// Unterkante des festen Kopfes.
        var head: CGFloat
        var frames: [Item]
    }

    static let defaultValue = Value(offset: 0, head: 0, frames: [])

    static func reduce(value: inout Value, nextValue: () -> Value) {
        let next = nextValue()
        value.offset += next.offset
        value.head += next.head
        value.frames += next.frames
    }
}

/// Letzte Blätterstelle; ohne Neuzeichnen veränderbar.
final class ScrollMemory {
    var offset: CGFloat?
    /// Nach einem Sprung kurz nicht dem Blättern folgen.
    var pausedUntil = Date.distantPast
    /// Zwischen Anfahren und letztem Nachmessen.
    var isJumping = false
    /// Lage der sichtbaren Absätze und die Maße, aus denen ein Sprung sein Ziel berechnet.
    var frames: [ParagraphFrames.Item] = []
    var viewHeight: CGFloat = 560
    var tabHeight: CGFloat = 140
    var head: CGFloat = 0
    /// So weit wurde seit dem letzten Sprung von Hand geblättert.
    var moved: CGFloat = 0
    /// Zählt Sprünge, damit nur der letzte berichtigt wird.
    var jumps = 0
}

/// Zeit und Ort auf dem Schieber; der Knopf bleibt an beiden Enden ganz im Bild.
enum SeekPlace {
    static let knob: CGFloat = 12

    /// Linke Kante des Knopfs.
    static func x(of time: Double, duration: Double, width: CGFloat, knob: CGFloat = SeekPlace.knob) -> CGFloat {
        guard duration > 0, width > knob else { return 0 }
        return CGFloat(min(1, max(0, time / duration))) * (width - knob)
    }

    /// Die Zeit unter dem Finger.
    static func time(at x: CGFloat, duration: Double, width: CGFloat, knob: CGFloat = SeekPlace.knob) -> Double {
        guard width > knob else { return 0 }
        return Double(min(1, max(0, (x - knob / 2) / (width - knob)))) * duration
    }
}

/// Der Abspieler: zwischen beiden Zeiten der Schieber durch das ganze Gespräch, darunter Tempo, 15 s zurück, Abspielen, 15 s vor und das Fähnchen für den Absatz, der gerade läuft.
struct PlayerBand: View {
    let player: Player
    let duration: Double
    /// Warum es keinen Ton gibt.
    var note: String?
    let isMarked: (Double) -> Bool
    let canMark: Bool
    let onMark: () -> Void
    /// Nach Abspielen oder Springen folgt der Text wieder dem Ton.
    let onMove: () -> Void
    /// Der Schieber wurde losgelassen.
    let onSeek: (Double) -> Void
    /// Solange gezogen wird, wandern Knopf und Zeit mit; gesprungen wird beim Loslassen.
    @GestureState private var sought: Double? = nil

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 12) {
                Text(TimeText.clock(sought ?? player.currentTime)).fontWeight(.semibold).foregroundStyle(P.ink)
                seekLine
                Text(TimeText.clock(duration)).foregroundStyle(P.muted)
            }
            .font(.footnote).monospacedDigit()
            .accessibilityHidden(true)
            if let note {
                Text(note).font(.footnote).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 0) {
                Group {
                    rateKey
                    Spacer(minLength: 0)
                    skipKey("gobackward.15", T("player.back"), by: -15)
                    Spacer(minLength: 0)
                    playKey
                    Spacer(minLength: 0)
                    skipKey("goforward.15", T("player.forward"), by: 15)
                    Spacer(minLength: 0)
                }
                .disabled(!player.hasAudio)
                .opacity(player.hasAudio ? 1 : 0.4)
                markKey
            }
            .buttonStyle(.plain)
            .foregroundStyle(P.ink)
        }
        // Feste Felder in einer Zeile: Größer lägen die Zeichen aufeinander.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// VoiceOver verstellt die Stelle am Streifen (`HeadStrip`), deshalb bleibt der Schieber stumm.
    private var seekLine: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let place = SeekPlace.x(of: sought ?? player.currentTime, duration: duration, width: width)
            ZStack(alignment: .leading) {
                Capsule().fill(P.voice3).frame(height: 3)
                Capsule().fill(P.ink).frame(width: place + SeekPlace.knob / 2, height: 3)
                Circle().fill(P.ink).frame(width: SeekPlace.knob, height: SeekPlace.knob).offset(x: place)
            }
            .frame(width: width, height: SeekPlace.knob, alignment: .leading)
            .contentShape(Rectangle().inset(by: -14))
            .gesture(DragGesture(minimumDistance: 0)
                .updating($sought) { value, state, _ in state = SeekPlace.time(at: value.location.x, duration: duration, width: width) }
                .onEnded { onSeek(SeekPlace.time(at: $0.location.x, duration: duration, width: width)) })
        }
        .frame(height: SeekPlace.knob)
    }

    private func skipKey(_ symbol: String, _ label: String, by seconds: Double) -> some View {
        Button { player.skip(seconds); onMove() } label: {
            Image(systemName: symbol).font(.system(size: 24)).frame(width: 48, height: 48).contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }

    private var playKey: some View {
        Button { player.toggle(); if player.isPlaying { onMove() } } label: {
            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 26, weight: .medium)).foregroundStyle(P.paper)
                .frame(width: 68, height: 68)
                .background(P.ink, in: Circle())
                .contentShape(Circle())
        }
        .accessibilityLabel(player.isPlaying ? T("player.pause") : T("player.play"))
    }

    private var rateKey: some View {
        Button { player.cycleRate() } label: {
            Text(Double(player.rate).formatted(.number.precision(.fractionLength(0...2)).locale(AppLanguageChoice.locale)) + "×")
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: 54, height: 48, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("player.rate"))
    }

    private var markKey: some View {
        let marked = isMarked(player.currentTime)
        return Button { Haptics.tap(); onMark() } label: {
            FlagKey(isFilled: marked).frame(width: 15, height: 24)
                .frame(width: 54, height: 48, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .disabled(!canMark)
        .opacity(canMark ? 1 : 0.4)
        .accessibilityLabel(marked ? T("transcript.unmark") : T("transcript.mark"))
    }
}
