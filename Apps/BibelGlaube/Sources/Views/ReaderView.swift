import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Bibel lesen (Entwurf „Leiste im Text“, Empfehlung): Die Menüleiste blendet sich aus; oben Zurück, Stelle und
/// Werkzeuge, unten nur Kapitel vor/zurück. Vers antippen → die Werkzeuge (fünf Farben, Notiz · Lesezeichen ·
/// Kopieren · Vergleichen · Teilen) öffnen sich direkt unter dem Vers im Text und verdecken nichts. Der Lautsprecher oben
/// liest das Kapitel vor. Wer ein Kapitel bis zum Ende liest oder hört, hat heute gelesen, auch ohne Leseplan.
struct ReaderView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(Prefs.fontSizeKey) private var fontSize = 18.0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    @Query private var marks: [VerseMark]
    @Query private var enrollments: [PlanEnrollment]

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
            if let plan = planBanner { plan.dynamicTypeSize(...DynamicTypeSize.xxLarge) }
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
                .onChange(of: audio.verse) { _, verse in
                    if let verse { withAnimation { proxy.scrollTo("v\(verse)", anchor: .center) } }
                }
        }
    }

    private var chapterText: some View {
        LazyVStack(alignment: .leading, spacing: 4) {
            translationMenu.id("top")
            if let range = localRange {
                Text(T("reader.localRange", translation.title, range))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .padding(.leading, 4)
                    .padding(.bottom, 6)
            }
            if let title = Bible.text(translation)?.title(ref.book, ref.chapter) {
                Text(title)
                    .font(AppFont.scripture(CGFloat(max(15, fontSize - 3))))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 4)
                    .padding(.bottom, 8)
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
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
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
        .padding(.bottom, 4)
        .hairlineBelow()
    }

    /// Übersetzung als leise Zeile über dem Text (antippen zum Wechseln).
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
            .frame(maxWidth: .infinity, minHeight: 36)
        }
        .accessibilityLabel(T("settings.translation"))
        .accessibilityValue(translation.title)
    }

    // MARK: Plan-Tag

    private var planBanner: AnyView? {
        guard let ctx = nav.planContext, let plan = PlanCatalog.plan(ctx.planID), ctx.day < plan.length else { return nil }
        let chapters = plan.days[ctx.day].chapters
        guard let index = chapters.firstIndex(of: ref) else { return nil }
        // Weiter geht es mit dem nächsten offenen Kapitel des Tages, auch wenn ein früheres übersprungen wurde.
        guard let enrollment = enrollments.first(where: { $0.planID == ctx.planID && $0.finishedAt == nil }) else { return nil }
        let order = Array(chapters[(index + 1)...]) + Array(chapters[..<index])
        let nextOpen = order.first { !enrollment.isPartDone(day: ctx.day, $0) }
        let dayDone = enrollment.completedDays.contains(ctx.day)
        return AnyView(
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                    Text(T("reader.planStep", ctx.day + 1, index + 1, chapters.count)).font(.footnote).foregroundStyle(Palette.muted)
                }
                Spacer()
                if dayDone {
                    Label(T("week.read"), systemImage: "checkmark")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.accent)
                } else if let nextOpen {
                    Button(T("reader.next", nextOpen.label)) {
                        markPart(ctx)
                        nav.open(nextOpen, plan: ctx)
                    }
                    .buttonStyle(.ink)
                    .lineLimit(1)
                } else {
                    Button(T("reader.done")) { markPart(ctx) }.buttonStyle(.ink)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Palette.tint)
            .hairlineBelow()
        )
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
        .background(Palette.tint)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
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

    private func verseRow(_ number: Int, _ text: String, mark: VerseMark?) -> some View {
        let isSelected = selected.contains(number)
        let color = mark.flatMap { $0.isHighlighted ? MarkColor.all[min($0.colorIndex, MarkColor.all.count - 1)] : nil }
        let place = VerseRef(book: ref.book, chapter: ref.chapter, verse: number)
        let shown = Numbering.continuesPrevious(place, in: translation) ? "" : Numbering.shortLabel(place, in: translation) + " "
        let isSpoken = audio.verse == number
        let numberText = Text(shown).font(.system(size: 12 * scale, weight: .bold)).baselineOffset(6 * scale).foregroundColor(Palette.accent)
        var line = numberText + Text(text).font(AppFont.scripture(CGFloat(fontSize))).foregroundColor(Palette.ink)
        if mark?.hasNote == true {
            line = line + Text("  ") + Text(Image(systemName: "note.text")).foregroundColor(Palette.accent)
        }
        if mark?.bookmarked == true {
            line = line + Text("  ") + Text(Image(systemName: "bookmark.fill")).foregroundColor(Palette.accent)
        }
        return line
            .lineSpacing(fontSize * 0.4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 3)
            .padding(.leading, isSelected ? 12 : 4)
            .padding(.trailing, 4)
            .background(isSelected ? Palette.selection : (color ?? Color.clear))
            .overlay(alignment: .leading) {
                if isSelected { Rectangle().fill(Palette.accent).frame(width: 4) }
            }
            .background(isSpoken || nav.focusVerse == number ? Palette.selection.opacity(0.6) : Color.clear)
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

    // MARK: Kapitel vor/zurück

    private var chapterBar: some View {
        HStack {
            if let prev = neighbour(-1) {
                Button { nav.open(prev) } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text(shortLabel(prev)).lineLimit(1)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(prev.label)
            }
            Spacer(minLength: 8)
            Text("\(ref.chapter) / \(Bible.book(ref.book)?.chapters ?? ref.chapter)")
                .monospacedDigit()
            Spacer(minLength: 8)
            if let next = neighbour(1) {
                Button { nav.open(next) } label: {
                    HStack(spacing: 4) {
                        Text(shortLabel(next)).lineLimit(1)
                        Image(systemName: "chevron.right")
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(next.label)
            }
        }
        .font(.subheadline.weight(.bold))
        .foregroundStyle(Palette.muted)
        .padding(.horizontal, 18)
        .padding(.vertical, 4)
        .background(Palette.paper)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    /// „Kapitel 4“ im selben Buch, sonst „Markus 1“.
    private func shortLabel(_ other: ChapterRef) -> String {
        other.book == ref.book ? T("reader.chapter", other.chapter) : other.label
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

    private var inlineTools: some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(MarkColor.all.indices, id: \.self) { i in
                    Button { setColor(i) } label: {
                        Circle().fill(MarkColor.all[i]).frame(width: 30, height: 30)
                            .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T(MarkColor.nameKeys[i]))
                }
                Button { setColor(-1) } label: {
                    Image(systemName: "xmark").font(.footnote.weight(.bold)).foregroundStyle(Palette.muted)
                        .frame(width: 30, height: 30)
                        .overlay(Circle().stroke(Palette.muted, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("color.none"))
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
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .padding(.top, 6)
        .padding(.bottom, 10)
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
