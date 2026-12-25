import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Bibel lesen, gesetzt wie ein gutes Buch: große Kapitelzahl, eine ruhige Textspalte, die Versnummern außen am Rand.
/// Markierungen liegen wie mit dem Stift hinter den Zeilen, Lesezeichen hängen als Bändchen am Rand. Vers antippen → die
/// Werkzeuge öffnen sich direkt darunter und verdecken nichts. Unten die Blätter dieses Buchs: golden = gelesen, Bändchen
/// = hier, Reiter = Markierung. Am Ende des Kapitels steht der nächste Schritt. Wer ein Kapitel bis zum Ende liest oder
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
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    @Query private var marks: [VerseMark]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]

    @State private var selected: Set<Int> = []
    @State private var showPicker = false
    @State private var showSearch = false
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

    struct FinishedDay: Identifiable {
        let planID: String
        let day: Int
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
            .sheet(isPresented: $showSearch) { SearchSheet() }
            .sheet(item: $noteTarget) { target in NoteEditor(ref: target, translation: translation) }
            .plusPage($showPlus)
            .sheet(item: $compareTarget) { target in CompareView(ref: target) }
            .fullScreenCover(item: $finished) { done in
                DayDoneView(planID: done.planID, day: done.day) { finished = nil }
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
            if let step = planStep { planLine(step).barSize() }
            textArea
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
        // Ohne Hintergrund-Ton hält iOS die Stimme mitten im Wort an: lieber ehrlich auf Pause, weiter ab dem Versanfang.
        .onChange(of: scenePhase) { _, phase in if phase == .background { audio.interrupted() } }
        .onChange(of: audio.state) { _, state in UIApplication.shared.isIdleTimerDisabled = state == .playing }
        .onChange(of: translationRaw) { _, _ in audio.stop() }
        .onChange(of: speechRate) { _, rate in audio.setRate(rate) }
        .onChange(of: finished?.id) { _, id in nav.isCelebrating = id != nil }
    }

    private var textArea: some View {
        ScrollViewReader { proxy in
            ScrollView { chapterText }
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
                        withAnimation { proxy.scrollTo("v\(verse)", anchor: .center) }
                    }
                }
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                        .frame(height: 28)
                        .allowsHitTesting(false)
                }
                .onChange(of: audio.verse) { _, verse in
                    if let verse { withAnimation { proxy.scrollTo("v\(verse)", anchor: .center) } }
                }
        }
    }

    private var chapterText: some View {
        LazyVStack(alignment: .leading, spacing: 6) {
            opening.id("top")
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
                    inlineTools.transition(.opacity)
                }
            }
            // Ende des Kapitels erreicht (zusammen mit etwas Lesezeit = gelesen).
            Color.clear.frame(height: 1)
                .onAppear { endSeen = ref; noteReadIfDone() }
                .accessibilityHidden(true)
            chapterEnd
        }
        .padding(.leading, stacksNumbers ? 24 : 14)
        .padding(.trailing, 24)
        .padding(.bottom, 32)
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES` und `-showPicker`, `-showTools`, `-showCompare`, `-showAudio YES`).
    private func openForScreenshots() {
        if ShotArgs.once("showPicker") { showPicker = true }
        let tools = ShotArgs.once("showTools")
        let compare = ShotArgs.once("showCompare")
        let listen = ShotArgs.once("showAudio")
        let place = UserDefaults.standard.string(forKey: "showPlace")
        guard tools || compare || listen || place != nil else { return }
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            // `-showPlace PSA:51`: ein bestimmtes Kapitel zeigen.
            if UserDefaults.standard.bool(forKey: "seedDemo"), let p = place?.split(separator: ":"), p.count == 2, let c = Int(p[1]) {
                nav.open(ChapterRef(book: String(p[0]), chapter: c))
            }
            if tools {
                nav.open(ref, verse: 16)
                try? await Task.sleep(nanoseconds: 700_000_000)
                selected = [16]
            }
            if compare { compareTarget = VerseRef(book: ref.book, chapter: ref.chapter, verse: 16) }
            if listen { startAudio() }
        }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(spacing: 4) {
            Button { nav.leaveReader() } label: {
                HStack(spacing: 2) {
                    Image(systemName: "chevron.left").font(.subheadline.weight(.semibold))
                    Text(T("tab.\(nav.returnTab)")).lineLimit(1)
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer(minLength: 4)
            Button { showPicker = true } label: {
                HStack(spacing: 4) {
                    Text(ref.label)
                        .font(AppFont.head(18, relativeTo: .headline).weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("reader.choose", ref.label))
            Spacer(minLength: 4)
            Menu {
                Button { fontSize = min(28, fontSize + 2) } label: { Label(T("reader.font.bigger"), systemImage: "plus") }
                Button { fontSize = max(15, fontSize - 2) } label: { Label(T("reader.font.smaller"), systemImage: "minus") }
            } label: {
                Text("Aa").font(.body.weight(.bold)).frame(width: 38, height: 44)
            }
            .accessibilityLabel(T("settings.font"))
            Button { if audio.state == .idle { startAudio() } else { audio.stop() } } label: {
                Image(systemName: audio.state == .idle ? "speaker.wave.2" : "speaker.slash")
                    .font(.body.weight(.semibold)).frame(width: 38, height: 44)
            }
            .accessibilityLabel(T(audio.state == .idle ? "audio.start" : "audio.stop"))
            Button { showSearch = true } label: {
                Image(systemName: "magnifyingglass").font(.body.weight(.semibold)).frame(width: 38, height: 44)
            }
            .accessibilityLabel(T("search.title"))
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 14)
    }

    /// Kapitelanfang: die Zahl groß in der Leseschrift, an derselben Kante wie der Text; rechts leise die Übersetzung.
    private var opening: some View {
        AdaptiveStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(ref.chapter)")
                .font(AppFont.scripture(64, relativeTo: .largeTitle))
                .foregroundStyle(Palette.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .fixedSize()
                .accessibilityLabel(ref.label)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            translationMenu
        }
        .padding(.leading, textIndent)
        .padding(.top, 4)
        .padding(.bottom, 6)
    }

    /// Übersetzung, antippen zum Wechseln.
    private var translationMenu: some View {
        Menu {
            Picker(T("settings.translation"), selection: $translationRaw) {
                ForEach(Translation.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(translation.title)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
            }
            .font(.footnote)
            .foregroundStyle(Palette.muted)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("settings.translation"))
        .accessibilityValue(translation.title)
    }

    // MARK: Plan-Tag

    private struct PlanStep {
        let context: AppNav.PlanContext
        let title: String
        let text: String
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
        return PlanStep(context: ctx, title: plan.title, text: T("reader.planStep", ctx.day + 1, index + 1, chapters.count),
                        next: next, dayDone: enrollment.completedDays.contains(ctx.day))
    }

    /// Nur eine leise Zeile über dem Text; der Knopf dazu steht am Ende des Kapitels.
    private func planLine(_ step: PlanStep) -> some View {
        HStack(spacing: 8) {
            Text(step.title).fontWeight(.semibold).foregroundStyle(Palette.ink).lineLimit(1)
            Spacer(minLength: 8)
            Text(step.dayDone ? T("week.read") : step.text).foregroundStyle(Palette.muted).lineLimit(1).layoutPriority(1)
        }
        .font(.footnote)
        .minimumScaleFactor(0.8)
        .padding(.horizontal, 24)
        .frame(minHeight: 28)
        .accessibilityElement(children: .combine)
    }

    // MARK: Ende des Kapitels

    private var isRead: Bool {
        ReadingLog.allRead(chapters: readChapters, enrollments: enrollments).contains(ref)
    }

    /// Unter dem letzten Vers: sagt ruhig, dass das Blatt jetzt golden ist, und führt weiter.
    private var chapterEnd: some View {
        VStack(alignment: .leading, spacing: 18) {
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
            }
            nextButton
        }
        .animation(.easeOut(duration: 0.6), value: isRead)
        .padding(.leading, textIndent)
        .padding(.top, 28)
    }

    @ViewBuilder
    private var nextButton: some View {
        if let step = planStep, !step.dayDone {
            Button {
                markPart(step.context)
                if let next = step.next { nav.open(next, plan: step.context) }
            } label: {
                Text(step.next.map { T("reader.next", $0.label) } ?? T("reader.done"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .buttonStyle(.ink)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        } else if let next = neighbour(1) {
            Button { nav.open(next) } label: {
                Text(T("reader.next", next.label))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(.outline)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }

    private func activeEnrollment(_ ctx: AppNav.PlanContext) -> PlanEnrollment? {
        // Frisch aus dem Speicher: Das Vorlesen ruft hier an, lange nachdem die Ansicht gezeichnet wurde.
        ((try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? []).first { $0.planID == ctx.planID && $0.finishedAt == nil }
    }

    /// Hakt genau dieses Kapitel ab. Erst wenn alle Kapitel des Tages gelesen sind, ist der Tag geschafft.
    private func markPart(_ ctx: AppNav.PlanContext) {
        guard let enrollment = activeEnrollment(ctx) else { return }
        let dayDone = enrollment.markPart(day: ctx.day, ref)
        ReadingLog.read([ref], in: context)
        Achievements.evaluate(context: context, badges: badges)
        guard dayDone else { return }
        Haptics.success()
        core.notePositiveMoment()
        nav.planContext = nil
        finished = FinishedDay(planID: ctx.planID, day: ctx.day)
    }

    // MARK: Gelesen ohne Plan

    private func noteReadIfDone() {
        guard endSeen == ref, stayedIn == ref else { return }
        ReadingLog.read([ref], in: context)
        Achievements.evaluate(context: context, badges: badges)
    }

    // MARK: Vorlesen

    private func startAudio() {
        selected = []
        let lines = verses.map { ($0.0, Bible.quote($0.1)) }
        audio.start(ref, lines: lines, from: nav.focusVerse, language: translation.speechLanguage, rate: speechRate)
    }

    /// Kapitel zu Ende gehört: zählt als gelesen; weiter mit dem nächsten Kapitel des Plan-Tags oder des Buchs.
    private func heard(_ chapter: ChapterRef) {
        ReadingLog.read([chapter], in: context)
        Achievements.evaluate(context: context, badges: badges)
        if let ctx = nav.planContext {
            let next = PlanCatalog.plan(ctx.planID)?.days[safe: ctx.day]?.chapters.drop { $0 != chapter }.dropFirst().first
            markPart(ctx)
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
    private var marginWidth: CGFloat { (countsDifferently ? 34 : 22) * min(scale, 1.4) }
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
        let place = VerseRef(book: ref.book, chapter: ref.chapter, verse: number)
        let shown = Numbering.continuesPrevious(place, in: translation) ? "" : Numbering.shortLabel(place, in: translation)
        let marked = ReaderView.marked(text, ground: ground)
        let layout: AnyLayout = stacksNumbers
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        return layout {
            margin(shown, isSelected: isSelected || isActive, mark: mark)
            Text(marked)
                .font(AppFont.scripture(CGFloat(fontSize)))
                .lineSpacing(CGFloat(fontSize) * 0.13)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.tick()
            if isSelected { selected.remove(number) } else { selected.insert(number) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(T("reader.verse.hint"))
    }

    /// Die Farbe liegt nur hinter den Zeilen selbst, wie mit einem Stift gezogen.
    private static func marked(_ text: String, ground: Color?) -> AttributedString {
        var line = AttributedString(text)
        if let ground { line[AttributeScopes.SwiftUIAttributes.BackgroundColorAttribute.self] = ground }
        return line
    }

    /// Randspalte: Versnummer, darunter ein Zeichen für die Notiz und das Bändchen eines Lesezeichens.
    private func margin(_ number: String, isSelected: Bool, mark: VerseMark?) -> some View {
        let layout: AnyLayout = stacksNumbers
            ? AnyLayout(HStackLayout(spacing: 10))
            : AnyLayout(VStackLayout(alignment: .trailing, spacing: 5))
        return layout {
            Text(number.isEmpty ? " " : number)
                .font(.system(size: 12 * scale, weight: isSelected ? .bold : .medium))
                .monospacedDigit()
                .foregroundStyle(isSelected ? Palette.accent : Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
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
        .frame(width: stacksNumbers ? nil : marginWidth, alignment: .trailing)
    }

    // MARK: Kapitel vor/zurück

    /// Unten die Blätter dieses Buchs. Tipp darauf öffnet die Stellenwahl, außen geht es ein Kapitel weiter.
    private var chapterBar: some View {
        HStack(spacing: 10) {
            chapterStep(-1)
            Button { showPicker = true } label: {
                LeafStrip(count: Bible.book(ref.book)?.chapters ?? 1, filled: readHere, current: ref.chapter - 1, tabs: marksHere)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("reader.choose", ref.label))
            .accessibilityValue("\(ref.chapter) / \(Bible.book(ref.book)?.chapters ?? ref.chapter)")
            chapterStep(1)
        }
        .padding(.horizontal, 14)
        .padding(.top, 2)
        .background(Palette.paper)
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
    private var hasHighlight: Bool { selectedMarks.contains(where: \.isHighlighted) }
    /// Farbe, die alle gewählten Verse schon tragen.
    private var chosenColor: Int? {
        let colors = Set(selectedMarks.filter(\.isHighlighted).map { min($0.colorIndex, MarkColor.all.count - 1) })
        return colors.count == 1 && selectedMarks.count == selected.count ? colors.first : nil
    }

    private var inlineTools: some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(MarkColor.all.indices, id: \.self) { i in
                    Button { setColor(i) } label: {
                        // Farbfeld wie der Strich im Text; die schon gewählte Farbe trägt einen Haken.
                        RoundedRectangle(cornerRadius: 5, style: .continuous).fill(MarkColor.all[i])
                            .overlay(alignment: .bottom) { Rectangle().fill(MarkColor.tab(i)).frame(height: 4) }
                            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                            .overlay {
                                if chosenColor == i {
                                    Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(Palette.ink)
                                }
                            }
                            .frame(width: 32, height: 28)
                            .frame(width: 42, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T(MarkColor.nameKeys[i]))
                    .accessibilityAddTraits(chosenColor == i ? .isSelected : [])
                }
                // Entfernen nur, wo es etwas zu entfernen gibt.
                if hasHighlight {
                    Button { setColor(-1) } label: {
                        Image(systemName: "eraser").font(.body).foregroundStyle(Palette.ink)
                            .frame(width: 42, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("color.none"))
                }
                Spacer(minLength: 4)
                Text(selected.count == 1
                     ? T("audio.verse", selectedRefs.first.map { Numbering.shortLabel($0, in: translation) } ?? "")
                     : T("reader.verses", selected.count))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .barSize()
            }
            // Bei sehr großer Schrift untereinander statt nebeneinander (Bedingung der Design-Abstimmung).
            let actions: AnyLayout = stacksTools
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                : AnyLayout(HStackLayout(spacing: 0))
            actions {
                barAction("note.text", T("action.note")) { openNote() }
                barAction("bookmark", T("action.bookmark")) { toggleBookmark() }
                barAction(copied ? "checkmark" : "doc.on.doc", T("action.copy")) {
                    UIPasteboard.general.string = selectedText
                    copied = true
                    Haptics.success()
                    Task { try? await Task.sleep(nanoseconds: 1_200_000_000); copied = false }
                }
                if selected.count == 1 {
                    barAction("rectangle.split.1x2", T("action.compare")) { compareTarget = selectedRefs.first }
                }
                ShareLink(item: selectedText) {
                    actionLabel("square.and.arrow.up", T("action.share"))
                }
                .frame(maxWidth: .infinity, alignment: stacksTools ? .leading : .center)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.leading, stacksNumbers ? 0 : 6)
        .padding(.vertical, 8)
    }

    private func barAction(_ symbol: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { actionLabel(symbol, title) }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity, alignment: stacksTools ? .leading : .center)
    }

    /// Ab hier passen die fünf Wörter nicht mehr nebeneinander.
    private var stacksTools: Bool { dynamicTypeSize >= .xxLarge }

    /// Symbol über dem Wort; untereinander gestellt steht das Wort neben dem Symbol.
    private func actionLabel(_ symbol: String, _ title: String) -> some View {
        let layout: AnyLayout = stacksTools ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 3))
        return layout {
            Image(systemName: symbol).font(.system(size: 20)).frame(width: 28).accessibilityHidden(true)
            Text(title).font(stacksTools ? .body : .footnote).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundStyle(Palette.ink)
        .padding(.leading, stacksTools ? 8 : 0)
        .frame(minWidth: 52, minHeight: 48)
        .contentShape(Rectangle())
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
        mark.updated = .now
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
        try? context.save()
        selected = []
    }

    private func toggleBookmark() {
        let all = selectedRefs.map { mark(for: $0) }
        let newValue = !all.allSatisfy(\.bookmarked)
        for m in all {
            m.bookmarked = newValue
            cleanUp(m)
        }
        try? context.save()
        selected = []
    }

    private func openNote() {
        guard let first = selectedRefs.first else { return }
        let noteCount = marks.filter(\.hasNote).count
        let hasNote = marks.first { $0.ref == first }?.hasNote ?? false
        if !core.purchases.hasAccess && !hasNote && noteCount >= FreeLimits.notes {
            showPlus = true
            return
        }
        noteTarget = first
        selected = []
    }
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

/// Notiz zu einem Vers.
struct NoteEditor: View {
    let ref: VerseRef
    let translation: Translation
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query private var marks: [VerseMark]
    @State private var draft = ""
    @FocusState private var focused: Bool

    private var existing: VerseMark? { marks.first { $0.ref == ref } }

    var body: some View {
        NavigationStack {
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
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.line))
                    .accessibilityLabel(T("note.field"))
                Text(T("note.private")).font(.footnote).foregroundStyle(Palette.muted)
                Spacer()
            }
            .padding(20)
            .paperBackground()
            .navigationTitle(ref.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() }.fontWeight(.semibold) }
            }
            .onAppear {
                draft = existing?.note ?? ""
                focused = true
            }
        }
        .tint(Palette.accent)
        // Geänderte Notiz: Herunterwischen verwirft nichts, dafür gibt es „Abbrechen“ und „Sichern“.
        .interactiveDismissDisabled(isChanged)
    }

    private var isChanged: Bool {
        draft.trimmingCharacters(in: .whitespacesAndNewlines) != (existing?.note ?? "")
    }

    private func save() {
        let mark = existing ?? {
            let m = VerseMark(ref: ref)
            context.insert(m)
            return m
        }()
        mark.note = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        mark.updated = .now
        if mark.isEmpty { context.delete(mark) }
        try? context.save()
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
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(rows, id: \.0) { translation, text in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(translation.title).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                            Text(text)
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
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .paperBackground()
            .navigationTitle(ref.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        }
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
