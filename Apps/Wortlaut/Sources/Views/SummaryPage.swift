import PhotoCore
import SwiftUI

// Neue Gestaltung der Zusammenfassung (`LookVariant.bold`): oben die nächste offene Aufgabe, darunter der Satz aus dem Gespräch, aus dem sie
// kommt, dann ein Knopf und der Rat zum Vergleichen. Den festen Kopf setzt `TranscriptView`.

/// Was auf der Seite in welcher Reihenfolge steht (reine Rechnung).
struct SummaryPlan: Equatable {
    /// Die nächste offene Aufgabe; ohne Aufgaben der erste Punkt. `nil` = alles ist erledigt.
    let lead: String?
    let leadIsTask: Bool
    let moreOpen: [String]
    let done: [String]
    /// Worüber gesprochen wurde, ohne den Punkt, der schon oben steht.
    let points: [String]

    init(_ lines: [SummaryLine], done doneTasks: [String]) {
        let tasks: [String] = lines.filter(\.isTask).map(\.text)
        let points: [String] = lines.filter { !$0.isTask }.map(\.text)
        let open: [String] = tasks.filter { !doneTasks.contains($0) }
        leadIsTask = !open.isEmpty
        lead = open.first ?? (tasks.isEmpty ? points.first : nil)
        moreOpen = Array(open.dropFirst())
        done = tasks.filter { doneTasks.contains($0) }
        self.points = tasks.isEmpty ? Array(points.dropFirst()) : points
    }

    var isAllDone: Bool { !done.isEmpty && !leadIsTask }
}

/// Der Wortlaut der Abschrift zu einer Zeile der Zusammenfassung. Ohne eindeutige Stelle gibt es kein Zitat (`SummaryLine.source`).
struct SummaryQuote: Equatable {
    let segment: Segment
    /// Der ganze Absatz; aus einem langen der passende Satz und was danach noch in etwa vier Zeilen passt. Er beginnt an einem Satzanfang,
    /// fehlt dahinter etwas, steht „…“ da. Nie umformuliert.
    let text: String
    /// Auf großen iPhones etwa vier Zeilen.
    static let limit = 130
    /// Auf schmalen: Darunter müssen „Besprochen“ und seine erste Zeile noch ins Bild.
    static let narrowLimit = 80
    /// Bis hierhin steht der Absatz ganz da.
    static let wholeLimit = 120

    /// Alles, was die Person an dieser Stelle gesagt hat.
    var whole: String { segment.text.trimmingCharacters(in: .whitespacesAndNewlines) }
    /// Es fehlt etwas: davor, dahinter oder beides.
    var isExcerpt: Bool { text != whole }

    static func find(_ line: String, in segments: [Segment], limit: Int = SummaryQuote.limit) -> SummaryQuote? {
        guard let segment = SummaryLine.source(of: line, in: segments) else { return nil }
        let whole: String = segment.text.trimmingCharacters(in: .whitespacesAndNewlines)
        return SummaryQuote(segment: segment, text: whole.count <= max(limit, wholeLimit) ? whole : excerpt(whole, about: line, limit: limit))
    }

    static func excerpt(_ whole: String, about line: String, limit: Int) -> String {
        let text: String = whole.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count > limit else { return text }
        let wanted: Set<String> = SummaryLine.words(line)
        let parts: [Range<String.Index>] = sentences(text)
        var best = 0, most = -1
        for (index, part) in parts.enumerated() {
            let count: Int = wanted.intersection(SummaryLine.words(String(text[part]))).count
            if count > most { best = index; most = count }
        }
        guard parts.indices.contains(best) else { return text }
        var from: String.Index = parts[best].lowerBound
        var to: String.Index = parts[best].upperBound
        let isEndless: Bool = text.distance(from: from, to: to) > limit * 5 / 4
        if isEndless {
            // Die Erkennung hat kein Satzende gesetzt: ein Stück um das erste passende Wort, an Wortgrenzen.
            (from, to) = piece(of: text, in: parts[best], around: wanted, limit: limit)
        } else {
            for part in parts.dropFirst(best + 1) {
                guard text.distance(from: from, to: part.upperBound) <= limit else { break }
                to = part.upperBound
            }
        }
        // Nur wer mitten im Satz beginnt, zeigt das mit „…“.
        let before: String = from > parts[best].lowerBound ? "… " : ""
        let after: String = to < text.endIndex ? " …" : ""
        return before + String(text[from..<to]) + after
    }

    /// Ganze Sätze ohne die Leerzeichen dazwischen. Ein Punkt kurz nach dem Anfang („Dr. …“) beendet keinen.
    private static func sentences(_ text: String) -> [Range<String.Index>] {
        var result: [Range<String.Index>] = []
        var start: String.Index = text.startIndex
        var index: String.Index = start
        var count = 0
        while index < text.endIndex {
            let next: String.Index = text.index(after: index)
            if count > 14, ".!?".contains(text[index]), next < text.endIndex, text[next].isWhitespace {
                result.append(start..<next)
                start = text[next...].firstIndex { !$0.isWhitespace } ?? text.endIndex
                index = start
                count = 0
            } else {
                index = next
                count += 1
            }
        }
        if start < text.endIndex { result.append(start..<text.endIndex) }
        return result
    }

    private static func piece(of text: String, in part: Range<String.Index>, around wanted: Set<String>, limit: Int) -> (String.Index, String.Index) {
        let hits: [String.Index] = wanted.compactMap { text.range(of: $0, options: .caseInsensitive, range: part)?.lowerBound }
        let hit: String.Index = hits.min() ?? part.lowerBound
        // Passt der Anfang des Satzes mit hinein, beginnt das Stück dort.
        var from: String.Index = text.index(hit, offsetBy: -(limit / 2), limitedBy: part.lowerBound) ?? part.lowerBound
        if from > part.lowerBound, let space = text[from..<hit].firstIndex(where: \.isWhitespace) { from = text.index(after: space) }
        var to: String.Index = text.index(from, offsetBy: limit, limitedBy: part.upperBound) ?? part.upperBound
        if to < part.upperBound, let space = text[from..<to].lastIndex(where: \.isWhitespace), space > from { to = space }
        return (from, to)
    }
}

/// Der Inhalt der Seite: eine Aufgabe groß, ihr Satz, ein Knopf; alles Weitere tritt als ruhige Liste zurück.
struct SummaryPage: View {
    let plan: SummaryPlan
    let segments: [Segment]
    /// Länge des ganzen Gesprächs.
    let duration: Double
    let people: [Band.Person]
    let player: Player
    /// Abhaken oder wieder öffnen.
    let onToggle: (String) -> Void
    /// Zur Stelle in der Abschrift.
    let onJump: (Double) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            lead
            if showsNote && !noteFollowsTasks { CheckNote().padding(.top, 14) }
            if !plan.moreOpen.isEmpty {
                heading(T("summary.alsoOpen")).padding(.top, 30)
                ForEach(Array(plan.moreOpen.enumerated()), id: \.offset) { _, task in openRow(task) }
            }
            if !plan.done.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    // „Alles erledigt“ steht schon groß oben.
                    if plan.lead != nil { kicker(T("summary.done")).accessibilityAddTraits(.isHeader) }
                    ForEach(Array(plan.done.enumerated()), id: \.offset) { _, task in
                        doneRow(task)
                        if plan.lead == nil, let quote = SummaryQuote.find(task, in: segments, limit: SummaryQuote.narrowLimit) {
                            DoneQuote(quote: quote, player: player) { onJump(quote.segment.start) }
                                .padding(.leading, typeSize.isAccessibilitySize ? 0 : rowInset)
                                .padding(.top, 2)
                                .padding(.bottom, 10)
                        }
                    }
                }
                .padding(.top, plan.lead == nil ? 10 : isNarrow ? 14 : 22)
            }
            if showsNote && noteFollowsTasks { CheckNote().padding(.top, isNarrow ? 6 : 12) }
            if !plan.points.isEmpty { points.padding(.top, isNarrow ? 20 : 30) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var showsNote: Bool { !typeSize.isAccessibilitySize || plan.lead == nil }

    /// Der Rat trennt keine Aufgabenliste; er folgt auf sie, solange er sicher im ersten Bild bleibt.
    private var noteFollowsTasks: Bool {
        guard !typeSize.isAccessibilitySize, plan.moreOpen.isEmpty else { return false }
        // Sind alle erledigt, steht unter jeder Aufgabe ihr Satz: Dann passen weniger darüber.
        return plan.done.count <= (plan.lead != nil && isNarrow ? 1 : 2)
    }

    /// Kleine Zeile über dem, was sie benennt: „Noch zu erledigen“, „Erledigt“.
    private func kicker(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold)).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .quietText()
    }

    // MARK: Oben

    @ViewBuilder private var lead: some View {
        if let text = plan.lead {
            VStack(alignment: .leading, spacing: 0) {
                kicker(plan.leadIsTask ? T("summary.open") : T("summary.talked"))
                    .padding(.bottom, 4)
                SummaryTitle(text: text, size: SummaryTitle.size(text.count, isNarrow: isNarrow))
                // Bei sehr großer Schrift füllt der Satz den Bildschirm: Dann steht der Rat davor, sonst unter dem Knopf.
                if typeSize.isAccessibilitySize { CheckNote().padding(.top, 12) }
                if let quote = SummaryQuote.find(text, in: segments, limit: isNarrow ? SummaryQuote.narrowLimit : SummaryQuote.limit) {
                    SpokenQuote(quote: quote, duration: duration, people: people, player: player, isNarrow: isNarrow) { onJump(quote.segment.start) }
                        .padding(.top, isNarrow ? 12 : 16)
                }
                if plan.leadIsTask { checkKey(text).padding(.top, isNarrow ? 12 : 18) }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        } else {
            SummaryTitle(text: T("summary.allDone"), size: SummaryTitle.size(0, isNarrow: isNarrow))
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
    }

    private var isNarrow: Bool { UIScreen.main.bounds.width < 390 }

    /// Der eine Hauptknopf der Seite.
    private func checkKey(_ task: String) -> some View {
        Button { onToggle(task) } label: {
            HStack(spacing: 10) {
                Image(systemName: "checkmark").iconSize().accessibilityHidden(true)
                Text(T("summary.check")).fixedSize(horizontal: false, vertical: true)
            }
        }
        .buttonStyle(PillButtonStyle())
        .quietText()
        .accessibilityLabel(T("summary.check") + ": " + task)
        .accessibilityIdentifier("summary.check")
    }

    // MARK: Listen

    private func heading(_ text: String) -> some View {
        FitText(text: text, size: 20, weight: .semibold, style: .title3).foregroundStyle(P.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private var rowInset: CGFloat { TaskBox.side(typeSize) + TaskBox.gap }

    /// Kästchen und Satz sind zusammen ein Knopf.
    private func box(isDone: Bool) -> some View {
        let lift: CGFloat = bodySize * 0.36
        return TaskBox(isDone: isDone)
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + lift }
            .accessibilityHidden(true)
    }

    private func openRow(_ task: String) -> some View {
        line {
            Button { onToggle(task) } label: {
                HStack(alignment: .firstTextBaseline, spacing: TaskBox.gap) {
                    box(isDone: false)
                    FitText(text: task, isStyleSize: true, inset: rowInset).foregroundStyle(P.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("summary.check"))
            placeKey(task).padding(.leading, typeSize.isAccessibilitySize ? rowInset : 0)
        }
        .padding(.top, 8)
    }

    private func doneRow(_ task: String) -> some View {
        Button { onToggle(task) } label: {
            HStack(alignment: .firstTextBaseline, spacing: TaskBox.gap) {
                box(isDone: true)
                FitText(text: task, isStyleSize: true, inset: rowInset)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(P.muted)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(T("summary.done"))
        .accessibilityAddTraits(.isSelected)
        .padding(.top, plan.lead == nil ? 8 : 2)
    }

    private var points: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Steht der erste Punkt schon oben, trägt er die Überschrift.
            if plan.lead == nil || plan.leadIsTask { heading(T("summary.talked")).padding(.bottom, 4) }
            ForEach(Array(plan.points.enumerated()), id: \.offset) { index, text in
                if index > 0 { Rectangle().fill(P.line).frame(height: 1).accessibilityHidden(true) }
                line {
                    FitText(text: text, isStyleSize: true).foregroundStyle(P.ink)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    placeKey(text)
                }
                .padding(.vertical, 14)
            }
        }
    }

    /// Nebeneinander; bei sehr großer Schrift untereinander.
    private func line<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let layout: AnyLayout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 16))
        return layout { content() }
    }

    /// Spielt die Stelle ab; ohne eindeutige Stelle steht kein Knopf da.
    @ViewBuilder private func placeKey(_ text: String) -> some View {
        if let segment = SummaryLine.source(of: text, in: segments) {
            PassageKey(segment: segment, player: player) { onJump(segment.start) }
        }
    }
}

/// Zeit als Abspielknopf in der Akzentfarbe: spielt nur diese Stelle. Langer Druck führt zu ihr in die Abschrift. Ohne Ton führt schon der
/// Tipp dorthin; dann steht ein Pfeil statt des Abspielzeichens. Eigene Ansicht, damit beim Abspielen nur sie neu gezeichnet wird.
struct PassageKey: View {
    let segment: Segment
    let player: Player
    let onJump: () -> Void
    private typealias P = AppRecipe.Palette

    private var clock: String { TimeText.clock(segment.start) }

    /// Läuft gerade genau diese Stelle?
    nonisolated static func isOn(playsPassage: Bool, at time: Double, start: Double, end: Double) -> Bool {
        playsPassage && time >= start - 0.05 && time < max(start + 1, end)
    }

    @MainActor static func isOn(_ player: Player, _ segment: Segment) -> Bool {
        player.playsPassage && isOn(playsPassage: true, at: player.currentTime, start: segment.start, end: segment.end)
    }

    var body: some View {
        let isOn: Bool = Self.isOn(player, segment)
        let hasAudio: Bool = player.hasAudio
        Button {
            guard hasAudio else { return onJump() }
            Haptics.tap()
            if isOn { player.pause() } else { player.play(from: segment.start, until: segment.end) }
        } label: {
            HStack(spacing: 6) {
                if hasAudio {
                    Image(systemName: isOn ? "pause.fill" : "play.fill").font(.system(size: 11, weight: .semibold)).frame(width: 12)
                }
                Text(clock).font(.subheadline.weight(.semibold)).monospacedDigit().fixedSize()
                if !hasAudio {
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
            }
            .foregroundStyle(P.brick)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(P.marker, in: Capsule())
            // Die Kapsel macht die Zeile nicht höher.
            .padding(.vertical, -6)
            .quietText()
            .largerTapArea()
        }
        .buttonStyle(.plain)
        .contextMenu { Button(T("summary.jump", clock), action: onJump) }
        .accessibilityLabel(hasAudio ? (isOn ? T("player.pause") : T("summary.listen") + ", " + clock) : T("summary.jump", clock))
        .accessibilityAction(named: Text(T("summary.jump", clock))) { onJump() }
    }
}

/// Der Satz zu einer erledigten Aufgabe, leiser als die Blase: Linie in der Akzentfarbe, Wortlaut, darunter Abspielen und Name. Antippen des
/// Satzes führt zur Stelle in der Abschrift.
struct DoneQuote: View {
    let quote: SummaryQuote
    let player: Player
    let onJump: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    private var name: String? {
        guard let speaker = quote.segment.speaker, !speaker.isEmpty else { return nil }
        return Speaker.display(speaker)
    }

    private var inset: CGFloat { (typeSize.isAccessibilitySize ? 0 : TaskBox.side(typeSize) + TaskBox.gap) + 15 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onJump) {
                FitText(text: quote.text, isStyleSize: true, inset: inset)
                    .foregroundStyle(P.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(name.map { $0 + ": " + quote.text } ?? quote.text)
            .accessibilityHint(T("summary.jump", TimeText.clock(quote.segment.start)))
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                PassageKey(segment: quote.segment, player: player, onJump: onJump)
                if let name {
                    Text(name).font(.subheadline).foregroundStyle(P.muted).lineLimit(1).minimumScaleFactor(0.8)
                        .quietText()
                        .accessibilityHidden(true)
                }
            }
            .padding(.bottom, 6)
        }
        .padding(.leading, 15)
        .overlay(alignment: .leading) {
            Capsule().fill(P.brick).frame(width: 3).accessibilityHidden(true)
        }
    }
}

/// Die große Zeile oben. Sie wird in jeder Schriftgröße so viel kleiner, dass kein Wort zerbricht.
struct SummaryTitle: View {
    let text: String
    @ScaledMetric private var wanted: CGFloat

    init(text: String, size: CGFloat) {
        self.text = text
        _wanted = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    /// Lange Aufgaben stehen kleiner da, damit ihr Satz noch zu sehen ist.
    nonisolated static func size(_ count: Int, isNarrow: Bool) -> CGFloat {
        let size: CGFloat = count <= 60 ? 31 : count <= 110 ? 26 : 22
        return isNarrow ? size - 3 : size
    }

    private var fitted: CGFloat {
        // Zusammen mit `WordFit` rund sechs Prozent Luft.
        let width: CGFloat = (UIScreen.main.bounds.width - AppRecipe.margin * 2) * 0.98
        return WordFit.size(wanted: wanted, measured: WordFit.widest(text, weight: .semibold), width: width)
    }

    var body: some View {
        Text(text)
            .font(.system(size: fitted, weight: .semibold))
            .foregroundStyle(AppRecipe.Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// „Auf diesem iPhone zusammengefasst. Bitte mit der Abschrift vergleichen.“ Steht dort, wo man entscheidet, in voller Tinte.
struct CheckNote: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "lock").iconSize().accessibilityHidden(true)
            Text(T("summary.onDevice")).fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline)
        .foregroundStyle(AppRecipe.Palette.ink)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pageText()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("summary.note")
    }
}

/// Der gesprochene Satz in seiner Blase, mit Abspielen, Name und Zeit: das einzige Bild der Seite. Die Spitze steht wie in der Abschrift
/// auf der Seite der Person: „Ich“ rechts, alle anderen links.
struct SpokenQuote: View {
    let quote: SummaryQuote
    let duration: Double
    let people: [Band.Person]
    let player: Player
    let isNarrow: Bool
    let onJump: () -> Void

    /// Ein Auszug ist auf Tipp ganz zu lesen.
    @State private var showsWhole = false
    private typealias P = AppRecipe.Palette
    /// Wie weit die Spitze unter die Blase reicht.
    nonisolated static let tail: CGFloat = 12

    private var clock: String { TimeText.clock(quote.segment.start) }
    private var voice: Band.Voice { people.first { $0.name == quote.segment.speaker }?.voice ?? .unknown }
    private var name: String? {
        guard let speaker = quote.segment.speaker, !speaker.isEmpty else { return nil }
        return Speaker.display(speaker)
    }

    var body: some View { bubble.padding(.bottom, Self.tail) }

    private var size: CGFloat {
        if isNarrow { return 17.5 }
        return quote.text.count <= 90 && !showsWhole ? 22 : 19
    }

    private var shown: String { showsWhole ? quote.whole : quote.text }
    private var tail: String? {
        guard quote.isExcerpt else { return nil }
        return showsWhole ? T("summary.less") : T("summary.more")
    }

    private var bubble: some View {
        VStack(alignment: .leading, spacing: isNarrow ? 4 : 12) {
            Button {
                if quote.isExcerpt { showsWhole.toggle() } else { onJump() }
            } label: {
                FitText(text: shown, size: size, weight: .medium, style: .title3, inset: SpeechBubble.inset * 2, tail: tail)
                    .lineSpacing(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(name.map { $0 + ": " + shown } ?? shown)
            .accessibilityHint(tail ?? T("summary.jump", clock))
            HStack(spacing: 12) {
                if player.hasAudio { playKey }
                placeKey
            }
            .quietText()
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, SpeechBubble.inset)
        .padding(.top, isNarrow ? 10 : 15).padding(.bottom, isNarrow ? 7 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { geo in
                BubbleShape(tip: tip(in: geo.size), corner: 22).fill(SpeechBubble.fill(voice))
            }
            .accessibilityHidden(true)
        }
    }

    private func tip(in size: CGSize) -> CGPoint {
        Self.tip(isMe: quote.segment.speaker == Speaker.me, size: size)
    }

    nonisolated static func tip(isMe: Bool, size: CGSize) -> CGPoint {
        let side: CGFloat = 24
        return CGPoint(x: isMe ? size.width - side : side, y: size.height + tail)
    }

    /// Spielt nur diese Stelle. Läuft gerade das ganze Gespräch, springt es hierher und endet mit der Stelle.
    private var playKey: some View {
        let isOn: Bool = PassageKey.isOn(player, quote.segment)
        return Button {
            Haptics.tap()
            if isOn { player.pause() } else { player.play(from: quote.segment.start, until: quote.segment.end) }
        } label: {
            Image(systemName: isOn ? "pause.fill" : "play.fill")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(voice == .me ? P.fir : SpeechBubble.deep)
                .offset(x: isOn ? 0 : 1.5)
                .frame(width: 44, height: 44)
                .background(Color.white, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(isOn ? T("player.pause") : T("summary.listen") + ", " + clock)
        .accessibilityIdentifier("summary.listen")
    }

    /// „Dr. Brandt“, darunter „06:06 von 08:24“; führt zur Stelle in der Abschrift.
    private var placeKey: some View {
        Button(action: onJump) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    if let name { Text(name).font(.subheadline.weight(.semibold)).fixedSize(horizontal: false, vertical: true) }
                    Text(T("summary.place", clock, TimeText.clock(duration))).font(.subheadline).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).iconSize()
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement()
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(T("summary.jump", clock))
        .accessibilityAction { onJump() }
    }
}

/// Noch keine Zusammenfassung, misslungen oder auf diesem iPhone nicht möglich.
struct SummaryOffer: View {
    let canSummarize: Bool
    /// Warum der letzte Versuch nicht gelang.
    let problem: String?
    /// „Wird zusammengefasst: 40 %“; `nil` = es läuft nichts.
    let progress: String?
    let hasText: Bool
    let onMake: () -> Void
    let onShowMarked: () -> Void
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SummaryTitle(text: canSummarize ? T("summary.none") : T("summary.unavailable.title"), size: 27)
            if canSummarize, let problem, progress == nil {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "exclamationmark.circle").iconSize().accessibilityHidden(true)
                    Text(problem).fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(P.ink)
                .padding(.top, 14)
            }
            Text(canSummarize ? T("summary.available") : T("summary.unavailable.body"))
                .foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            Group {
                if let progress {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(progress).monospacedDigit().foregroundStyle(P.ink)
                    }
                    .frame(minHeight: 56)
                } else if canSummarize {
                    Button(T("summary.make"), action: onMake).buttonStyle(PillButtonStyle()).disabled(!hasText)
                } else {
                    Button(T("summary.showMarked"), action: onShowMarked).buttonStyle(PillButtonStyle())
                }
            }
            .padding(.top, 22)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pageText()
    }
}
