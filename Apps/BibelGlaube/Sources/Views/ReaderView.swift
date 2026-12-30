import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Bibel lesen, gesetzt wie ein gutes Buch: große Stelle als Titel, eine ruhige Textspalte, die Versnummern außen am Rand.
/// Markierungen liegen als eine runde Fläche hinter den Zeilen, Lesezeichen hängen als Bändchen am Rand. Vers lange drücken → die
/// Werkzeuge öffnen sich direkt darunter und verdecken nichts. Unten die Kapitel des Plan-Tags als Blätter (golden = gelesen,
/// blau = hier), ohne Plan-Tag die Blätter dieses Buchs. Am Ende des Kapitels steht der nächste Schritt. Wer ein Kapitel bis zum Ende liest oder
/// hört, hat heute gelesen, auch ohne Leseplan.
struct ReaderView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(Prefs.fontSizeKey) private var fontSize = 19.0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    @ScaledMetric(relativeTo: .caption) private var captionSize: CGFloat = 12
    @Query private var marks: [VerseMark]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]

    @State private var selected: Set<Int> = []
    @State private var showPicker = false
    /// 0 = Anfang zu sehen, 1 = Text liegt unter dem Kopf (Haarlinie), 2 = der große Titel ist weg: Dann steht die Stelle im Kopf.
    @State private var scrollStage = 0
    @State private var noteTarget: VerseRef?
    @State private var finished: FinishedDay?
    @State private var copied = false
    @State private var showPlus = false
    @State private var compareTarget: VerseRef?
    @State private var audio = ReadAloud()
    /// Kapitel, dessen Ende zu sehen war, und Kapitel, das lange genug offen war. Beides zusammen heißt gelesen.
    @State private var endSeen: ChapterRef?
    @State private var stayedIn: ChapterRef?
    @AppStorage(Prefs.speechRateKey) private var speechRate = 1.0
    /// Wer einmal lange gedrückt hat, braucht den Hinweis dazu nicht mehr.
    @AppStorage("bibel.holdLearned") private var holdLearned = false

    struct FinishedDay: Identifiable {
        let planID: String
        let day: Int
        /// Kapitel, mit dem der Tag fertig wurde.
        var last: ChapterRef?
        var id: String { "\(planID)-\(day)" }
    }

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var ref: ChapterRef { nav.reader }
    private var verses: [(Int, String)] { Bible.text(translation)?.verses(ref.book, ref.chapter) ?? [] }
    private var chapterMarks: [Int: VerseMark] {
        Dictionary(marks.filter { $0.book == ref.book && $0.chapter == ref.chapter }.map { ($0.verse, $0) }, uniquingKeysWith: { a, _ in a })
    }

    var body: some View {
        column
            .animation(.easeOut(duration: 0.2), value: selected)
            .sheet(isPresented: $showPicker) { BookPickerView(current: ref) { nav.open($0, verse: $1) } }
            .sheet(item: $noteTarget) { target in NoteEditor(ref: target, translation: translation) }
            .plusPage($showPlus)
            .sheet(item: $compareTarget) { target in CompareView(ref: target) }
            .fullScreenCover(item: $finished) { done in
                DayDoneView(planID: done.planID, day: done.day, last: done.last) { finished = nil }.fullTypeSize()
            }
            .onAppear {
                audio.onChapterEnd = { heard($0) }
                openForScreenshots()
            }
            .onDisappear {
                audio.stop()
                UIApplication.shared.isIdleTimerDisabled = false
            }
    }

    private var column: some View {
        VStack(spacing: 0) {
            header.barSize()
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1).opacity(scrollStage > 0 ? 1 : 0) }
            textArea
                .onPreferenceChange(ReaderScrolledKey.self) { scrollStage = $0 }
                .task(id: ref) {
                    let opened = ref
                    stayedIn = nil
                    try? await Task.sleep(nanoseconds: 15_000_000_000)
                    guard !Task.isCancelled else { return }
                    stayedIn = opened
                    noteReadIfDone()
                }
            if audio.missingVoice {
                Text(T("audio.noVoice"))
                    .font(.footnote)
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.tint)
            }
            if audio.state != .idle { audioBar.barSize() }
            chapterBar.barSize()
        }
        // Der Leser steht nicht in einem Seitenstapel: Wischen vom linken Rand führt trotzdem zurück, wie auf jeder Unterseite.
        .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { drag in
            if ReaderView.isBackSwipe(from: drag.startLocation, by: drag.translation) { nav.leaveReader() }
        })
        // Ohne Hintergrund-Ton hält iOS die Stimme mitten im Wort an: lieber ehrlich auf Pause, weiter ab dem Versanfang.
        .onChange(of: scenePhase) { _, phase in if phase == .background { audio.interrupted() } }
        .onChange(of: audio.state) { _, state in UIApplication.shared.isIdleTimerDisabled = state == .playing }
        .onChange(of: translationRaw) { _, _ in audio.stop() }
        .onChange(of: speechRate) { _, rate in audio.setRate(rate) }
        .onChange(of: finished?.id) { _, id in nav.isCelebrating = id != nil }
    }

    /// Vom linken Rand deutlich nach rechts gewischt, nicht beim Rollen.
    static func isBackSwipe(from start: CGPoint, by move: CGSize) -> Bool {
        start.x < 24 && move.width > 80 && abs(move.height) < move.width * 0.6
    }

    private var textArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                chapterText.background {
                    GeometryReader { geo in
                        let top = geo.frame(in: .named("reader")).minY
                        Color.clear.preference(key: ReaderScrolledKey.self, value: top < -52 * min(scale, 1.5) ? 2 : (top < -4 ? 1 : 0))
                    }
                }
            }
                .coordinateSpace(.named("reader"))
                .id(ref)
                .onChange(of: nav.openCount, initial: true) { _, _ in
                    selected = []
                    Prefs.setLastChapter(ref)
                    RecentChapters.add(ref)
                    // Auch ohne laufenden Ton: Der Hinweis „keine Stimme“ gehört zum alten Kapitel.
                    if audio.chapter != ref { audio.stop() }
                    guard let verse = nav.focusVerse else {
                        proxy.scrollTo("top", anchor: .top)
                        return
                    }
                    // Erst zeichnen lassen, dann springen: weit unten liegende Verse gibt es vorher noch nicht.
                    Task {
                        try? await Task.sleep(nanoseconds: 60_000_000)
                        withAnimation(scrolling) { proxy.scrollTo("v\(verse)", anchor: .center) }
                    }
                }
                .onChange(of: selected) { old, now in
                    guard !now.isEmpty, now.max() != old.max() else { return }
                    // Erst zeichnen lassen; dann so weit rollen, dass Versende und Werkzeuge ganz zu sehen sind. Bei großer Schrift
                    // beginnt das Bild mit dem Kasten: Er nennt den ganzen Vers, darunter folgen die Werkzeuge.
                    Task {
                        try? await Task.sleep(nanoseconds: 260_000_000)
                        withAnimation(scrolling) { proxy.scrollTo("tools", anchor: stacksTools ? UnitPoint.top : nil) }
                    }
                }
                .onChange(of: audio.verse) { _, verse in
                    if let verse { withAnimation(scrolling) { proxy.scrollTo("v\(verse)", anchor: .center) } }
                }
        }
    }

    /// „Bewegung reduzieren“: springen statt rollen.
    private var scrolling: Animation? { reduceMotion ? nil : .default }

    private var chapterText: some View {
        LazyVStack(alignment: .leading, spacing: 6) {
            opening.id("top")
            if !holdLearned {
                Text(T("reader.holdHint"))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, textIndent)
                    .padding(.bottom, 6)
            }
            if let range = localRange {
                Text(T("reader.localRange", translation.title, range))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .padding(.leading, textIndent)
                    .padding(.bottom, 6)
            }
            if let title = Bible.text(translation)?.title(ref.book, ref.chapter) {
                Text(title)
                    .font(AppFont.scripture(CGFloat(max(15, fontSize - 3))))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, textIndent)
                    .padding(.bottom, 10)
            }
            let marksNow = chapterMarks
            let lines = verses
            let toolsAfter = selected.max()
            ForEach(lines.indices, id: \.self) { i in
                verseRow(lines[i].0, lines[i].1, mark: marksNow[lines[i].0]).id("v\(lines[i].0)")
                if lines[i].0 == toolsAfter {
                    inlineTools.id("tools").transition(.opacity)
                }
            }
            // Ende des Kapitels erreicht (zusammen mit etwas Lesezeit = gelesen).
            Color.clear.frame(height: 1)
                .onAppear { endSeen = ref; noteReadIfDone() }
                .accessibilityHidden(true)
            chapterEnd
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES` und `-showPicker`, `-showTools`, `-showCompare`, `-showAudio YES`).
    private func openForScreenshots() {
        if ShotArgs.once("showPicker") { showPicker = true }
        let tools = ShotArgs.once("showTools")
        let compare = ShotArgs.once("showCompare")
        let listen = ShotArgs.once("showAudio")
        let end = ShotArgs.once("showEnd")
        let place = UserDefaults.standard.string(forKey: "showPlace")
        guard tools || compare || listen || end || place != nil else { return }
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            // `-showPlace PSA:51`: ein bestimmtes Kapitel zeigen.
            if UserDefaults.standard.bool(forKey: "seedDemo"), let p = place?.split(separator: ":"), p.count == 2, let c = Int(p[1]) {
                nav.open(ChapterRef(book: String(p[0]), chapter: c))
            }
            if tools {
                nav.open(ref, verse: 4, plan: nav.planContext)
                try? await Task.sleep(nanoseconds: 700_000_000)
                selected = [4]
            }
            if compare { compareTarget = VerseRef(book: ref.book, chapter: ref.chapter, verse: 4) }
            if listen { startAudio() }
            // `-showEnd YES`: Ende des Kapitels mit dem Knopf zum Abschließen.
            if end {
                nav.open(ref, verse: verses.last?.0, plan: nav.planContext)
                try? await Task.sleep(nanoseconds: 700_000_000)
                nav.focusVerse = nil
            }
        }
    }

    // MARK: Kopf

    private var header: some View {
        ZStack {
            Button { showPicker = true } label: {
                VStack(spacing: 1) {
                    HStack(spacing: 5) {
                        Text(ref.label)
                        Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .minimumScaleFactor(0.65)
                    // Die Übersetzung steht hier statt über dem Text; gewechselt wird sie unter „Aa“.
                    Text(translation.title).font(.caption).foregroundStyle(Palette.muted)
                        .minimumScaleFactor(0.92)
                }
                .lineLimit(1)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("reader.choose", ref.label))
            .accessibilityValue(translation.title)
            .padding(.horizontal, 104)
            // Am Kapitelanfang steht dieselbe Angabe groß über dem Text.
            .opacity(scrollStage == 2 ? 1 : 0)
            .animation(.easeOut(duration: 0.15), value: scrollStage)
            .allowsHitTesting(scrollStage == 2)
            .accessibilityHidden(scrollStage != 2)
            HStack(spacing: 8) {
                RoundButton(symbol: "chevron.left", label: T("common.back")) { nav.leaveReader() }
                Spacer(minLength: 0)
                RoundButton(symbol: audio.state == .idle ? "speaker.wave.2" : "speaker.slash",
                            label: T(audio.state == .idle ? "audio.start" : "audio.stop")) {
                    if audio.state == .idle { startAudio() } else { audio.stop() }
                }
                textMenu
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
    }

    /// „Aa“: Schriftgröße und Übersetzung.
    private var textMenu: some View {
        Menu {
            Button { fontSize = min(28, fontSize + 2) } label: { Label(T("reader.font.bigger"), systemImage: "plus") }
            Button { fontSize = max(15, fontSize - 2) } label: { Label(T("reader.font.smaller"), systemImage: "minus") }
            Picker(T("settings.translation"), selection: $translationRaw) {
                ForEach(Translation.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .pickerStyle(.menu)
        } label: {
            RoundGlyph(text: "Aa")
        }
        .accessibilityLabel(T("settings.font"))
    }

    /// Kapitelanfang: die Stelle groß (Tipp öffnet die Stellenwahl), darunter die Übersetzung.
    private var opening: some View {
        Button { showPicker = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                (Text(ref.label) + Text("\u{00A0}") + Text(Image(systemName: "chevron.down")).font(.system(size: 20, weight: .semibold)))
                    .font(.system(size: 46 * min(scale, 1.3), weight: .bold))
                    .tracking(-1.4)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                Text(translation.title).font(.body).foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("reader.choose", ref.label))
        .accessibilityValue(translation.title)
        .accessibilityAddTraits(.isHeader)
        .padding(.leading, textIndent)
        .padding(.bottom, 14)
    }

    // MARK: Plan-Tag

    private struct PlanStep {
        let context: AppNav.PlanContext
        let chapters: [ChapterRef]
        let read: Set<ChapterRef>
        /// Nächstes offenes Kapitel des Tages; `nil` = dieses ist das letzte.
        let next: ChapterRef?
        let dayDone: Bool
    }

    private var planStep: PlanStep? {
        guard let ctx = nav.planContext, let plan = PlanCatalog.plan(ctx.planID), ctx.day < plan.length else { return nil }
        let chapters = plan.days[ctx.day].chapters
        guard let index = chapters.firstIndex(of: ref) else { return nil }
        // Weiter geht es mit dem nächsten offenen Kapitel des Tages, auch wenn ein früheres übersprungen wurde.
        guard let enrollment = enrollments.first(where: { $0.planID == ctx.planID && $0.finishedAt == nil }) else { return nil }
        let order = Array(chapters[(index + 1)...]) + Array(chapters[..<index])
        let next = order.first { !enrollment.isPartDone(day: ctx.day, $0) }
        let read = Set(chapters.filter { enrollment.isPartDone(day: ctx.day, $0) })
        return PlanStep(context: ctx, chapters: chapters, read: read, next: next, dayDone: enrollment.completedDays.contains(ctx.day))
    }

    // MARK: Ende des Kapitels

    /// Im Plan zählt, ob das Kapitel an diesem Tag abgehakt ist, sonst ob es je gelesen wurde.
    private var isRead: Bool {
        if let step = planStep { return step.dayDone || step.read.contains(ref) }
        return ReadingLog.allRead(chapters: readChapters, enrollments: enrollments).contains(ref)
    }

    /// Unter dem letzten Vers: Offenes schließt der Hauptknopf sichtbar ab und führt weiter. Schon Gelesenes sagt das ruhig.
    private var chapterEnd: some View {
        let isRead = self.isRead
        return VStack(alignment: .leading, spacing: 18) {
            if isRead {
                HStack(spacing: 12) {
                    LeafMark(done: true)
                    Text(T("done.isRead", ref.label.unbroken))
                        .font(.body)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .transition(.opacity)
                .accessibilityElement(children: .combine)
                .padding(.leading, textIndent)
            }
            // Der Knopf geht über die ganze Breite, wie auf jeder anderen Seite.
            nextButton(isRead: isRead).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .animation(.easeOut(duration: 0.4), value: isRead)
        .padding(.top, 40)
    }

    @ViewBuilder
    private func nextButton(isRead: Bool) -> some View {
        if let step = planStep, !step.dayDone {
            if isRead, let next = step.next {
                Button { nav.open(next, plan: step.context) } label: { endLabel(T("reader.next", next.label)) }
                    .buttonStyle(.ink)
            } else {
                Button {
                    guard markPart(step.context), let next = step.next else { return }
                    nav.open(next, plan: step.context)
                } label: {
                    endLabel(step.next.map { T("reader.finishNext", $0.label) } ?? T("reader.finishDay", step.context.day + 1))
                }
                .buttonStyle(.ink)
            }
        } else if isRead {
            if let next = neighbour(1) {
                Button { nav.open(next) } label: { endLabel(T("reader.next", next.label)) }
                    .buttonStyle(.outline)
            }
        } else {
            let next = neighbour(1)
            Button {
                guard markRead() else { return }
                Haptics.success()
                if let next { nav.open(next) }
            } label: {
                endLabel(next.map { T("reader.finishNext", $0.label) } ?? T("part.tick"))
            }
            .buttonStyle(.ink)
        }
    }

    private func endLabel(_ text: String) -> some View {
        Text(text)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 56)
    }

    private func activeEnrollment(_ ctx: AppNav.PlanContext) -> PlanEnrollment? {
        // Frisch aus dem Speicher: Das Vorlesen ruft hier an, lange nachdem die Ansicht gezeichnet wurde.
        ((try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? []).first { $0.planID == ctx.planID && $0.finishedAt == nil }
    }

    /// Hakt genau dieses Kapitel ab. Erst wenn alle Kapitel des Tages gelesen sind, ist der Tag geschafft.
    /// `false`: Es ließ sich nicht sichern, das Kapitel bleibt offen.
    @discardableResult
    private func markPart(_ ctx: AppNav.PlanContext) -> Bool {
        guard let enrollment = activeEnrollment(ctx) else { return true }
        let dayDone = enrollment.markPart(day: ctx.day, ref)
        guard ReadingLog.read([ref], ticked: true, in: context) else { return false }
        Achievements.evaluate(context: context, badges: badges)
        guard dayDone else { return true }
        Haptics.success()
        core.notePositiveMoment()
        nav.planContext = nil
        finished = FinishedDay(planID: ctx.planID, day: ctx.day, last: ref)
        return true
    }

    // MARK: Gelesen ohne Plan

    private func noteReadIfDone() {
        guard ReaderView.isRead(ref, endSeen: endSeen, stayedIn: stayedIn, audio: audio.state) else { return }
        markRead()
    }

    /// Ende gesehen und lange genug offen. Beim Vorlesen rollt der Text von selbst ans Ende: Dann zählt, was zu hören war (`heard`).
    /// Auf Pause liest man selbst.
    static func isRead(_ ref: ChapterRef, endSeen: ChapterRef?, stayedIn: ChapterRef?, audio: ReadAloud.State) -> Bool {
        audio != .playing && endSeen == ref && stayedIn == ref
    }

    @discardableResult
    private func markRead() -> Bool {
        guard ReadingLog.read([ref], in: context) else { return false }
        Achievements.evaluate(context: context, badges: badges)
        return true
    }

    // MARK: Vorlesen

    private func startAudio() {
        selected = []
        let lines = verses.map { ($0.0, Bible.quote($0.1)) }
        audio.start(ref, lines: lines, from: nav.focusVerse, language: translation.speechLanguage, rate: speechRate)
    }

    /// Kapitel zu Ende gehört: zählt als gelesen, wenn es ganz zu hören war; weiter mit dem nächsten Kapitel des Plan-Tags oder des Buchs.
    private func heard(_ chapter: ChapterRef) {
        let isWhole = audio.heardWhole
        if isWhole {
            ReadingLog.read([chapter], in: context)
            Achievements.evaluate(context: context, badges: badges)
        }
        if let ctx = nav.planContext {
            let next = PlanCatalog.plan(ctx.planID)?.days[safe: ctx.day]?.chapters.drop { $0 != chapter }.dropFirst().first
            if isWhole { markPart(ctx) }
            // Tag geschafft: Die Feier steht im Bild, nicht weiterlesen.
            guard let next, finished == nil else { return }
            nav.open(next, plan: ctx)
        } else {
            guard let next = neighbour(1), next.book == chapter.book else { return }
            nav.open(next)
        }
        startAudio()
    }

    private var audioBar: some View {
        HStack(spacing: 4) {
            Text(audio.verse.map { T("audio.verse", Numbering.shortLabel(VerseRef(book: ref.book, chapter: ref.chapter, verse: $0), in: translation)) } ?? "")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            audioButton("backward.fill", T("audio.back")) { audio.skip(-1) }
            audioButton(audio.state == .playing ? "pause.fill" : "play.fill", T(audio.state == .playing ? "audio.pause" : "audio.resume")) {
                audio.togglePause()
            }
            audioButton("forward.fill", T("audio.forward")) { audio.skip(1) }
            Menu {
                Picker(T("audio.rate"), selection: $speechRate) {
                    ForEach([0.8, 0.9, 1.0, 1.1, 1.2], id: \.self) { Text("\($0.oneDecimal)×").tag($0) }
                }
            } label: {
                Text("\(speechRate.oneDecimal)×")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.accent)
                    .frame(minWidth: 48, minHeight: 44)
            }
            .accessibilityLabel(T("audio.rate"))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 2)
        .background(Palette.card)
    }

    private func audioButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.accent)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    /// Angabe wie in der gedruckten Ausgabe, wenn sie dieses Kapitel anders zählt („Joel 4,1–21“).
    private var localRange: String? {
        let refs = verses.map { VerseRef(book: ref.book, chapter: ref.chapter, verse: $0.0) }
        guard refs.contains(where: { Numbering.local($0, in: translation).chapter != ref.chapter }) else { return nil }
        return Numbering.label(refs, in: translation)
    }

    // MARK: Verse

    /// Bei sehr großer Schrift steht die Versnummer über dem Vers statt daneben: Der Text behält die volle Breite.
    private var stacksNumbers: Bool { dynamicTypeSize.isAccessibilitySize }
    /// Breite der Randspalte. Zählt die Ausgabe anders, stehen dort längere Nummern wie „41,1“.
    private var marginWidth: CGFloat { (countsDifferently ? 34 : 14) * min(scale, 1.4) }
    /// Druckt die Ausgabe Verse dieses Kapitels unter einem anderen Kapitel?
    private var countsDifferently: Bool {
        guard let last = verses.last?.0 else { return false }
        return [1, last].contains { verse in
            Numbering.local(VerseRef(book: ref.book, chapter: ref.chapter, verse: verse), in: translation).chapter != ref.chapter
        }
    }
    /// Linke Kante des Textes.
    private var textIndent: CGFloat { stacksNumbers ? 0 : marginWidth + 10 }

    private func verseRow(_ number: Int, _ text: String, mark: VerseMark?) -> some View {
        let isSelected = selected.contains(number)
        let isActive = audio.verse == number || nav.focusVerse == number
        var ground: Color?
        if let mark, mark.isHighlighted { ground = MarkColor.all[min(mark.colorIndex, MarkColor.all.count - 1)] }
        if isSelected || (isActive && ground == nil) { ground = Palette.selection }
        let marker = ground
        let lines = Bible.lines(text, book: ref.book, in: translation)
        let place = VerseRef(book: ref.book, chapter: ref.chapter, verse: number)
        let shown = Numbering.continuesPrevious(place, in: translation) ? "" : Numbering.shortLabel(place, in: translation)
        let layout: AnyLayout = stacksNumbers
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        return layout {
            margin(shown, isSelected: isSelected || isActive, mark: mark)
            Text(lines)
                .font(AppFont.scripture(CGFloat(fontSize)))
                .lineSpacing(CGFloat(fontSize) * 0.13)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background { if let marker { MarkerGround(text: lines, fontSize: CGFloat(fontSize), color: marker) } }
        }
        .contentShape(Rectangle())
        // Kurzes Antippen löst erst etwas aus, wenn die Werkzeuge schon offen sind: Lesen und Rollen bleiben ungestört.
        .onTapGesture { touch(number, isHold: false) }
        .onLongPressGesture(minimumDuration: 0.35) { touch(number, isHold: true) }
        .accessibilityElement(children: .combine)
        // VoiceOver kennt kein kurzes Versehen: Doppeltippen wählt den Vers direkt.
        .accessibilityAction { touch(number, isHold: true) }
        .accessibilityAddTraits(.isButton)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(T("reader.verse.hint"))
    }

    private func touch(_ number: Int, isHold: Bool) {
        let next = ReaderView.selection(selected, touching: number, isHold: isHold)
        guard next != selected else { return }
        Haptics.tick()
        selected = next
        if isHold { holdLearned = true }
    }

    /// Gewählte Verse nach einer Berührung: Die Werkzeuge öffnet nur langes Drücken; sind sie offen, wählt auch kurzes Antippen
    /// weitere Verse dazu oder ab.
    nonisolated static func selection(_ selected: Set<Int>, touching number: Int, isHold: Bool) -> Set<Int> {
        guard isHold || !selected.isEmpty else { return selected }
        return selected.symmetricDifference([number])
    }

    /// Randspalte: Versnummer, darunter ein Zeichen für die Notiz und das Bändchen eines Lesezeichens.
    private func margin(_ number: String, isSelected: Bool, mark: VerseMark?) -> some View {
        let layout: AnyLayout = stacksNumbers
            ? AnyLayout(HStackLayout(spacing: 10))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 5))
        return layout {
            Text(number.isEmpty ? " " : number)
                .font(.system(size: 12 * scale, weight: isSelected ? .bold : .medium))
                .monospacedDigit()
                .foregroundStyle(isSelected ? Palette.ink : Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .fixedSize()
            if mark?.hasNote == true {
                Image(systemName: "pencil")
                    .font(.system(size: 13 * min(scale, 1.6), weight: .semibold))
                    .foregroundStyle(Palette.accent)
                    .accessibilityLabel(T("action.note"))
            }
            if mark?.bookmarked == true {
                Ribbon()
                    .fill(Palette.accent)
                    .frame(width: 9 * min(scale, 1.6), height: 20 * min(scale, 1.6))
                    .accessibilityElement()
                    .accessibilityLabel(T("action.bookmark"))
            }
        }
        .frame(width: stacksNumbers ? nil : marginWidth, alignment: .leading)
    }

    // MARK: Kapitel vor/zurück

    /// Im Plan-Tag dessen Kapitel als Blätter, sonst die Blätter des Buchs.
    @ViewBuilder
    private var chapterBar: some View {
        if let step = planStep, (2...BookLeaf.most).contains(step.chapters.count) { dayBar(step) } else { bookBar }
    }

    private func dayBar(_ step: PlanStep) -> some View {
        let leaves = BookLeaf.day(step.chapters, now: nil) { step.read.contains($0) }
        return HStack(spacing: 9) {
            ForEach(leaves, id: \.ref) { leaf in
                Button { nav.open(leaf.ref, plan: step.context) } label: {
                    LeafCell(text: leaf.label, isDone: leaf.state == .read, isCurrent: leaf.ref == ref, height: 46,
                             showsCheck: leaves.count <= 5)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(leaf.ref.label)
                .accessibilityValue(leaf.state == .read ? T("week.read") : "")
                .accessibilityAddTraits(leaf.ref == ref ? .isSelected : [])
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 9)
        .background(Palette.paper)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    /// Unten die Blätter dieses Buchs. Tipp darauf öffnet die Stellenwahl, außen geht es ein Kapitel weiter.
    private var bookBar: some View {
        HStack(spacing: 10) {
            chapterStep(-1)
            Button { showPicker = true } label: {
                VStack(spacing: 2) {
                    LeafStrip(count: Bible.book(ref.book)?.chapters ?? 1, filled: readHere, current: ref.chapter - 1, tabs: marksHere, height: 10)
                    Text(T("reader.chapterOf", ref.chapter, Bible.book(ref.book)?.chapters ?? ref.chapter))
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.muted)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("reader.choose", ref.label))
            .accessibilityValue(T("reader.chapterOf", ref.chapter, Bible.book(ref.book)?.chapters ?? ref.chapter))
            chapterStep(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 3)
        .background(Palette.paper)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    /// Gelesene Kapitel dieses Buchs (0-basiert).
    private var readHere: Set<Int> {
        let all = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        return Set(all.filter { $0.book == ref.book }.map { $0.chapter - 1 })
    }

    /// Kapitel dieses Buchs mit Markierung, Notiz oder Lesezeichen und ihre Farbe.
    private var marksHere: [Int: Int] {
        var result: [Int: Int] = [:]
        for mark in marks where mark.book == ref.book && !mark.isEmpty {
            result[mark.chapter - 1] = max(result[mark.chapter - 1] ?? -1, mark.isHighlighted ? mark.colorIndex : -1)
        }
        return result
    }

    /// „‹ 2“ und „4 ›“; ins nächste Buch nur der Pfeil. Der volle Name steht für VoiceOver da.
    @ViewBuilder
    private func chapterStep(_ step: Int) -> some View {
        if let other = neighbour(step) {
            let number = other.book == ref.book ? "\(other.chapter)" : ""
            Button { nav.open(other) } label: {
                HStack(spacing: 5) {
                    if step < 0 { Image(systemName: "chevron.left") }
                    if !number.isEmpty { Text(number).monospacedDigit().lineLimit(1).fixedSize() }
                    if step > 0 { Image(systemName: "chevron.right") }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.muted)
                .frame(minWidth: 48, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(other.label)
        } else {
            Color.clear.frame(width: 48, height: 44)
        }
    }

    private func neighbour(_ step: Int) -> ChapterRef? {
        let all = Bible.allChapters
        guard let i = all.firstIndex(of: ref) else { return nil }
        let j = i + step
        return all.indices.contains(j) ? all[j] : nil
    }

    // MARK: Werkzeuge unter dem Vers

    private var selectedRefs: [VerseRef] {
        selected.sorted().map { VerseRef(book: ref.book, chapter: ref.chapter, verse: $0) }
    }

    private var selectedText: String {
        let lines = selectedRefs.compactMap { r in
            Bible.text(translation)?.text(r).map { "\(Numbering.shortLabel(r, in: translation)) \($0)" }
        }
        return lines.joined(separator: " ") + "\n— \(Numbering.label(selectedRefs, in: translation)) (\(translation.title))"
    }

    private var selectedMarks: [VerseMark] {
        let now = chapterMarks
        return selected.compactMap { now[$0] }
    }
    /// Farbe, die alle gewählten Verse schon tragen.
    private var chosenColor: Int? {
        let colors = Set(selectedMarks.filter(\.isHighlighted).map { min($0.colorIndex, MarkColor.all.count - 1) })
        return colors.count == 1 && selectedMarks.count == selected.count ? colors.first : nil
    }

    /// Raster mit fünf Farben und fünf Befehlen, alle benannt; bei großer Schrift Farben zweispaltig, Befehle untereinander. Bei
    /// Bedienungshilfen-Schrift stehen die Befehle als Zeichenreihe direkt unter dem Vers, damit keiner aus dem Bild rutscht.
    private var inlineTools: some View {
        VStack(alignment: .leading, spacing: 0) {
            if stacksTools { toolsTitle }
            if compactActions {
                HStack(spacing: 0) { actions }
                    .padding(.bottom, 8)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: stacksTools ? 2 : 5), spacing: 0) {
                ForEach(MarkColor.all.indices, id: \.self) { i in colorTool(i) }
                if !stacksTools { actions }
            }
            if stacksTools && !compactActions { actions }
        }
        .padding(stacksTools ? 12 : 0)
        .padding(.vertical, stacksTools ? 0 : 6)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.top, 8)
        // Abstand zur Leiste darunter, wenn bis hierher gerollt wird.
        .padding(.bottom, 14)
    }

    /// Bei großer Schrift ist der Vers oben oft aus dem Bild: Hier steht er noch einmal ganz, darunter die Werkzeuge.
    private var toolsTitle: some View {
        let first = selectedRefs.first
        let label = selected.count == 1
            ? T("audio.verse", first.map { Numbering.shortLabel($0, in: translation) } ?? "")
            : T("reader.verses", selected.count)
        let start = first.flatMap { Bible.text(translation)?.text($0) } ?? ""
        return VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.headline).foregroundStyle(Palette.accent)
            Text(Bible.lines(start, book: ref.book, in: translation))
                .font(AppFont.scripture(17))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .titleSize()
        .padding(.bottom, 12)
        .accessibilityElement(children: .combine)
    }

    /// Farbkreis in der Farbe der Markierung. Die gewählte Farbe trägt einen Haken; nochmals antippen entfernt sie.
    private func colorTool(_ i: Int) -> some View {
        let isChosen = chosenColor == i
        return Button { setColor(isChosen ? -1 : i) } label: {
            toolCell(T(MarkColor.nameKeys[i])) {
                Circle().fill(MarkColor.all[i])
                    .overlay { Circle().strokeBorder(MarkColor.tab(i), lineWidth: 1.5) }
                    .overlay {
                        if isChosen { Image(systemName: "checkmark").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.ink) }
                    }
                    .frame(width: 30, height: 30)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isChosen ? T("color.none") : T(MarkColor.nameKeys[i]))
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    @ViewBuilder
    private var actions: some View {
        // Die Gratis-Grenze steht schon am Knopf, nicht erst nach dem Tippen.
        action("pencil", needsPlusForNote ? "\(T("action.note")) · Plus" : T("action.note")) { openNote() }
            // Eine Notiz gehört zu einem Vers, wie „Vergleichen“.
            .disabled(noteVerse == nil)
            .opacity(noteVerse == nil ? 0.4 : 1)
        action("bookmark", T("action.bookmark")) { toggleBookmark() }
        action(copied ? "checkmark" : "doc.on.doc", T("action.copy")) { copySelection() }
        // Pfeile hin und her: Bei sehr großer Schrift steht das Zeichen ohne Wort da.
        action("arrow.left.arrow.right", T("action.compare")) { compareTarget = selectedRefs.first }
            .disabled(selected.count != 1)
            .opacity(selected.count == 1 ? 1 : 0.4)
        VerseShare(text: selectedText, image: VerseImage.make(selectedRefs, in: translation)) {
            symbolCell("square.and.arrow.up", T("action.share"))
        }
    }

    private func action(_ symbol: String, _ title: String, run: @escaping () -> Void) -> some View {
        Button(action: run) { symbolCell(symbol, title) }.buttonStyle(.plain)
    }

    /// Ab hier passen die fünf Wörter nicht mehr nebeneinander.
    private var stacksTools: Bool { dynamicTypeSize >= .xxLarge }
    private var compactActions: Bool { dynamicTypeSize.isAccessibilitySize }

    @ViewBuilder
    private func symbolCell(_ symbol: String, _ title: String) -> some View {
        if compactActions {
            compactCell(symbol, title)
        } else {
            toolCell(title) {
                Image(systemName: symbol).font(.system(size: 21)).frame(width: 30, height: 30).accessibilityHidden(true)
            }
        }
    }

    /// Nur das Zeichen, der Name wird vorgelesen. Die Gratis-Grenze bleibt auch hier am Knopf sichtbar.
    private func compactCell(_ symbol: String, _ title: String) -> some View {
        VStack(spacing: 2) {
            Image(systemName: symbol).font(.system(size: 26)).frame(height: 34)
            if symbol == "pencil" && needsPlusForNote {
                Text(verbatim: "Plus").font(.system(size: 13, weight: .semibold))
            }
        }
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: .infinity, minHeight: 56)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        // Gedrückt halten zeigt Zeichen und Wort groß in der Mitte, wie in den Leisten von iOS.
        .accessibilityShowsLargeContentViewer { Label(title, systemImage: symbol) }
    }

    /// Zeichen über dem Wort (68 hoch); bei großer Schrift das Wort daneben (60 hoch), Farben und Befehle gleich groß.
    private func toolCell<Sign: View>(_ title: String, @ViewBuilder sign: () -> Sign) -> some View {
        let layout: AnyLayout = stacksTools ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 6))
        return layout {
            sign()
            Text(title)
                .font(stacksTools ? .body : .caption)
                // „Notiz · Plus“ darf umbrechen, ein einzelnes Wort nie; kleiner als 11 Punkt wird nichts.
                .lineLimit(!stacksTools && title.contains(" ") ? 2 : 1)
                .multilineTextAlignment(stacksTools ? .leading : .center)
                .minimumScaleFactor(stacksTools ? 0.65 : min(1, 11 / captionSize))
        }
        .foregroundStyle(Palette.ink)
        .titleSize()
        .frame(maxWidth: .infinity, minHeight: stacksTools ? 60 : 68, alignment: stacksTools ? .leading : .center)
        .contentShape(Rectangle())
    }

    private func copySelection() {
        UIPasteboard.general.string = selectedText
        copied = true
        Haptics.success()
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            copied = false
        }
    }

    private func mark(for ref: VerseRef) -> VerseMark {
        if let existing = marks.first(where: { $0.book == ref.book && $0.chapter == ref.chapter && $0.verse == ref.verse }) {
            return existing
        }
        let new = VerseMark(ref: ref)
        context.insert(new)
        return new
    }

    private func cleanUp(_ mark: VerseMark) {
        mark.changedAt = .now
        if mark.isEmpty { context.delete(mark) }
    }

    private func setColor(_ index: Int) {
        for r in selectedRefs {
            let m = mark(for: r)
            m.colorIndex = index
            cleanUp(m)
        }
        // Wer markiert, liest gerade: Der Tag zählt für die Serie.
        ReadingDay.markToday(in: context)
        // Ging es nicht, bleiben die Verse gewählt.
        guard context.keep() else { return }
        selected = []
    }

    private func toggleBookmark() {
        let all = selectedRefs.map { mark(for: $0) }
        let newValue = !all.allSatisfy(\.bookmarked)
        for m in all {
            m.bookmarked = newValue
            cleanUp(m)
        }
        // Ging es nicht, bleiben die Verse gewählt.
        guard context.keep() else { return }
        selected = []
    }

    /// Eine neue Notiz ginge über die Gratis-Grenze; vorhandene dürfen immer weiter bearbeitet werden.
    private var needsPlusForNote: Bool {
        guard let first = noteVerse, !(marks.first { $0.ref == first }?.hasNote ?? false) else { return false }
        return FreeLimits.isReached(marks.filter(\.hasNote).count, FreeLimits.notes, hasAccess: core.purchases.hasAccess)
    }

    /// Vers, an den die Notiz käme: nur bei genau einem gewählten, sonst hinge sie ungefragt am ersten.
    static func noteVerse(_ selected: Set<Int>, in chapter: ChapterRef) -> VerseRef? {
        guard selected.count == 1, let verse = selected.first else { return nil }
        return VerseRef(book: chapter.book, chapter: chapter.chapter, verse: verse)
    }
    private var noteVerse: VerseRef? { ReaderView.noteVerse(selected, in: ref) }

    private func openNote() {
        guard let first = noteVerse else { return }
        if needsPlusForNote {
            showPlus = true
            return
        }
        noteTarget = first
        selected = []
    }
}

/// Markierung hinter den Zeilen eines Verses: eine zusammenhängende Fläche mit runden Ecken statt eines Kastens je Zeile. Der Text wird
/// unsichtbar mit Farbgrund gezeichnet (so kennt das System die Zeilenbreiten), weichgezeichnet und an der Mitte der Kante abgeschnitten.
struct MarkerGround: View {
    let text: String
    let fontSize: CGFloat
    let color: Color
    /// So viele Zeilen zeigt der Text davor höchstens.
    var lines: Int?
    /// Rand der Zeichenfläche um den Text, damit die Fläche nicht abgeschnitten wird.
    private static let rim: CGFloat = 14

    var body: some View {
        GeometryReader { geo in
            Canvas { context, _ in
                guard let words = context.resolveSymbol(id: 0) else { return }
                context.addFilter(.alphaThreshold(min: 0.5, color: color))
                context.addFilter(.blur(radius: 4))
                context.drawLayer { layer in
                    for shift: CGFloat in [-4, 4] {
                        layer.draw(words, at: CGPoint(x: Self.rim + shift, y: Self.rim), anchor: .topLeading)
                    }
                }
            } symbols: {
                Text(filled)
                    .font(AppFont.scripture(fontSize))
                    .lineSpacing(fontSize * 0.13)
                    .lineLimit(lines)
                    .foregroundStyle(Color.clear)
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                    .tag(0)
            }
            .frame(width: geo.size.width + Self.rim * 2, height: geo.size.height + Self.rim * 2)
            .offset(x: -Self.rim, y: -Self.rim)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var filled: AttributedString {
        var line = AttributedString(text)
        line[AttributeScopes.SwiftUIAttributes.BackgroundColorAttribute.self] = Color.black
        return line
    }
}

/// Wie weit der Bibeltext unter den Kopf gerollt ist (0 bis 2).
private struct ReaderScrolledKey: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value = max(value, nextValue()) }
}

extension VerseRef: Identifiable {
    var id: String { "\(book).\(chapter).\(verse)" }
}

/// Zuletzt gelesene Kapitel (für die Stellenwahl).
enum RecentChapters {
    static let key = "bibel.recent"

    static func load() -> [ChapterRef] {
        (UserDefaults.standard.stringArray(forKey: key) ?? []).compactMap { s in
            let p = s.split(separator: ":")
            guard p.count == 2, let c = Int(p[1]), Bible.book(String(p[0])) != nil else { return nil }
            return ChapterRef(book: String(p[0]), chapter: c)
        }
    }

    static func add(_ ref: ChapterRef) {
        var list = load().filter { $0 != ref }
        list.insert(ref, at: 0)
        UserDefaults.standard.set(list.prefix(6).map { "\($0.book):\($0.chapter)" }, forKey: key)
    }
}

/// Angefangene Texte, bei jeder Änderung gemerkt: Beendet iOS die App, fragt sie beim nächsten Start nach der Notiz (`pending`), das
/// Gebet steht wieder im Feld.
enum NoteDraft {
    static let key = "bibel.noteDrafts"

    static func load(_ ref: VerseRef, defaults: UserDefaults = .standard) -> String? {
        (defaults.dictionary(forKey: key) as? [String: String])?[ref.id]
    }

    /// `nil` vergisst den Entwurf (gesichert oder verworfen).
    static func keep(_ text: String?, for ref: VerseRef, defaults: UserDefaults = .standard) {
        var all = (defaults.dictionary(forKey: key) as? [String: String]) ?? [:]
        all[ref.id] = text
        if all.isEmpty { defaults.removeObject(forKey: key) } else { defaults.set(all, forKey: key) }
    }

    /// Gedanke von „Tag geschafft“: kommt zur Notiz dieses Verses dazu, statt sie zu ersetzen.
    static func keepThought(_ text: String?, for ref: VerseRef, defaults: UserDefaults = .standard) {
        keep(text, slot: thoughtMark + ref.id, defaults: defaults)
    }

    /// Womit das Notizfeld beginnt: angefangener Text, sonst die gesicherte Notiz; ein angefangener Gedanke steht darunter.
    static func text(_ ref: VerseRef, note: String?, defaults: UserDefaults = .standard) -> String {
        let base = load(ref, defaults: defaults) ?? note ?? ""
        guard let thought = load(slot: thoughtMark + ref.id, defaults: defaults) else { return base }
        return isBlank(base) ? thought : base + "\n" + thought
    }

    /// Gesichert oder bewusst verworfen.
    static func forget(_ ref: VerseRef, defaults: UserDefaults = .standard) {
        keep(nil, for: ref, defaults: defaults)
        keepThought(nil, for: ref, defaults: defaults)
    }

    /// Vers mit einer angefangenen Notiz.
    static func pending(defaults: UserDefaults = .standard) -> VerseRef? {
        all(defaults).keys.compactMap { slot -> VerseRef? in
            let parts = slot.replacingOccurrences(of: thoughtMark, with: "").split(separator: ".")
            guard parts.count == 3, let chapter = Int(parts[1]), let verse = Int(parts[2]) else { return nil }
            return VerseRef(book: String(parts[0]), chapter: chapter, verse: verse)
        }.min()
    }

    /// Angefangenes Gebet.
    static func prayer(defaults: UserDefaults = .standard) -> String { load(slot: prayerSlot, defaults: defaults) ?? "" }
    static func keepPrayer(_ text: String, defaults: UserDefaults = .standard) { keep(text, slot: prayerSlot, defaults: defaults) }

    private static let prayerSlot = "prayer"
    private static let thoughtMark = "+"

    private static func all(_ defaults: UserDefaults) -> [String: String] { (defaults.dictionary(forKey: key) as? [String: String]) ?? [:] }
    private static func load(slot: String, defaults: UserDefaults) -> String? { all(defaults)[slot] }
    private static func isBlank(_ text: String) -> Bool { text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Gedanke und Gebet: ein leeres Feld ist kein Entwurf.
    private static func keep(_ text: String?, slot: String, defaults: UserDefaults) {
        var drafts = all(defaults)
        drafts[slot] = text.flatMap { isBlank($0) ? nil : $0 }
        if drafts.isEmpty { defaults.removeObject(forKey: key) } else { defaults.set(drafts, forKey: key) }
    }
}

/// Notiz zu einem Vers.
struct NoteEditor: View {
    let ref: VerseRef
    let translation: Translation
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query private var marks: [VerseMark]
    @State private var draft = ""
    @State private var askBeforeClosing = false
    @State private var notSaved = false
    @FocusState private var focused: Bool

    private var existing: VerseMark? { marks.first { $0.ref == ref } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(Bible.textOrNote(ref, in: translation))
                    .font(AppFont.scripture(17))
                    .foregroundStyle(Palette.muted)
                    .lineLimit(6)
                TextEditor(text: $draft)
                    .focused($focused)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(minHeight: 180)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .accessibilityLabel(T("note.field"))
                Text(T("note.private")).font(.footnote).foregroundStyle(Palette.muted)
            }
            .scrollEdges()
            .padding(24)
        }
        .sheetPage(ref.label) { if isChanged { askBeforeClosing = true } else { dismiss() } }
        .bottomAction {
            Button(action: save) { Text(T("common.save")).frame(maxWidth: .infinity, minHeight: 56) }
                .buttonStyle(.ink)
        }
        .tint(Palette.accent)
        .onAppear {
            draft = NoteDraft.text(ref, note: existing?.note)
            focused = true
        }
        .onChange(of: draft) { _, text in
            // Ein Gedanke von „Tag geschafft“ steckt jetzt mit in diesem Text.
            NoteDraft.forget(ref)
            if isChanged { NoteDraft.keep(text, for: ref) }
        }
        // Zu heißt hier immer: gesichert, bewusst verworfen oder unverändert.
        .onDisappear { NoteDraft.forget(ref) }
        // Geänderte Notiz: Herunterwischen verwirft nichts, das Kreuz fragt nach.
        .interactiveDismissDisabled(isChanged)
        .confirmationDialog(T("note.unsaved"), isPresented: $askBeforeClosing, titleVisibility: .visible) {
            Button(T("common.save"), action: save)
            Button(T("note.discard"), role: .destructive) { dismiss() }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .saveAlert($notSaved)
    }

    private var isChanged: Bool { NoteEditor.isChanged(draft, from: existing?.note) }

    static func isChanged(_ draft: String, from note: String?) -> Bool {
        draft.trimmingCharacters(in: .whitespacesAndNewlines) != (note ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func save() {
        let mark = existing ?? {
            let m = VerseMark(ref: ref)
            context.insert(m)
            return m
        }()
        mark.note = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        mark.changedAt = .now
        if mark.isEmpty { context.delete(mark) }
        // Lässt sich die Notiz nicht sichern, bleibt das Blatt mit dem Text offen; der Entwurf bleibt gemerkt.
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        NoteDraft.forget(ref)
        Achievements.evaluate(context: context, badges: badges)
        dismiss()
    }
}

/// Ein Vers in allen acht Übersetzungen untereinander, jede mit ihrer eigenen Stellenangabe.
struct CompareView: View {
    let ref: VerseRef
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [(Translation, String)] = []

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(rows, id: \.0) { translation, text in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(translation.title).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                        Text(Bible.lines(text, book: ref.book, in: translation))
                            .font(AppFont.scripture(18))
                            .lineSpacing(4)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                        Text(ref.label(in: translation)).font(.footnote).foregroundStyle(Palette.muted)
                    }
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .hairlineBelow()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .sheetPage(ref.label) { dismiss() }
        .tint(Palette.accent)
        .task {
            let target = ref
            rows = await Task.detached(priority: .userInitiated) { CompareView.load(target) }.value
        }
    }

    /// Die gewählte Übersetzung zuerst; Verse, die eine Ausgabe nicht enthält, fehlen einfach.
    nonisolated static func load(_ ref: VerseRef, first: Translation = Prefs.translation) -> [(Translation, String)] {
        ([first] + Translation.allCases.filter { $0 != first }).compactMap { t in
            BibleText.peek(ref, in: t).map { (t, $0) }
        }
    }
}
