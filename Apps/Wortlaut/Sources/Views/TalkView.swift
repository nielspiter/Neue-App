import PhotoCore
import SwiftUI

/// Neue Gestaltung der Abschrift (`LookVariant.bold`): ein Gespräch aus ruhigen Sprechblasen. „Ich“ steht rechts, alle anderen links; die gehörte
/// Stelle ist etwas größer und trägt eine farbige Kante. Unten eine Leiste durch das ganze Gespräch mit Zeit und Dauer (`TalkTrack`).
/// Blättern, Folgen und Springen kommen unverändert aus `TranscriptView`.

/// Die Farben einer Person. Farbe steht nie allein: Der Name steht über den Blasen oder in der Blase (`TalkNames`).
struct TalkTone: Equatable {
    /// Stück in der Leiste und Kante der gehörten Blase.
    let strip: Color
    /// Blase, mit dunkler Schrift (im Dunkeln heller Schrift).
    let tint: Color

    static let me = TalkTone(strip: AppRecipe.Palette.voice2, tint: AppRecipe.dynamic(0xE3E6EC, 0x2A2D35))
    static let unnamed = TalkTone(strip: AppRecipe.Palette.voice3, tint: AppRecipe.dynamic(0xECEEF2, 0x1D1F26))
    /// Alle anderen in der Reihenfolge ihres Auftretens: zuerst Kopiertinte. Ab sieben beginnt es von vorn, dann trennen nur die Namen.
    static let others: [TalkTone] = [
        TalkTone(strip: AppRecipe.Palette.brick, tint: AppRecipe.Palette.marker),
        TalkTone(strip: AppRecipe.dynamic(0x1F6FB8, 0x6FB4F0), tint: AppRecipe.dynamic(0xDFEDFA, 0x14304A)),
        TalkTone(strip: AppRecipe.dynamic(0x0E7C7B, 0x4CC4C0), tint: AppRecipe.dynamic(0xDDF1F0, 0x0F3433)),
        TalkTone(strip: AppRecipe.dynamic(0xB25A00, 0xF0A050), tint: AppRecipe.dynamic(0xFBE9D6, 0x40290F)),
        TalkTone(strip: AppRecipe.dynamic(0x5A50D0, 0x9D97FF), tint: AppRecipe.dynamic(0xE6E5FB, 0x25224F)),
        TalkTone(strip: AppRecipe.dynamic(0x5B6B7F, 0xA9B8CA), tint: AppRecipe.dynamic(0xDDE4EC, 0x28323E))
    ]
}

/// Wer welche Farbe hat und ob der Name in jeder Blase stehen muss (reine Rechnung).
struct TalkNames: Equatable {
    /// Platz jeder anderen Person in `TalkTone.others`.
    private let places: [String: Int]
    let hasMe: Bool
    let hasUnnamed: Bool

    init(_ segments: [Segment]) {
        var places: [String: Int] = [:]
        var hasMe = false, hasUnnamed = false
        for segment in segments {
            guard let name = segment.speaker, !name.isEmpty else { hasUnnamed = true; continue }
            if Speaker.isMe(name) { hasMe = true; continue }
            if places[name] == nil { places[name] = places.count }
        }
        self.places = places
        self.hasMe = hasMe
        self.hasUnnamed = hasUnnamed
    }

    var hasNames: Bool { hasMe || !places.isEmpty }

    /// Zu zweit mit „Ich“ sagen Seite und Zeile über den Blasen, wer spricht. Bei mehr Personen, zwei anderen oder solange Namen fehlen,
    /// steht der Name in jeder Blase.
    var showsInBubbles: Bool { places.count > 1 || (hasNames && hasUnnamed) }

    /// Platz in der Farbliste; `nil` = „Ich“ oder ohne Namen.
    func place(of speaker: String?) -> Int? { speaker.flatMap { places[$0] } }

    func tone(of speaker: String?) -> TalkTone {
        if Speaker.isMe(speaker) { return .me }
        guard let place = place(of: speaker) else { return .unnamed }
        return TalkTone.others[place % TalkTone.others.count]
    }
}

/// Ein Stück der Leiste, als Anteil der Breite. `speaker`: leer = noch ohne Namen, `nil` = hier spricht überwiegend niemand.
struct TalkPiece: Equatable {
    var from: Double
    var to: Double
    var speaker: String?

    /// So viele Felder hat die Leiste: Jedes Stück ist mindestens ein Feld lang (rund 17 bis 20 Punkt), Splitter gibt es nicht.
    static let fields = 20

    /// Jedes Feld gehört der Person, die bisher am meisten zu kurz kam; so stimmen die Redeanteile, auch wenn jemand immer nur kurz
    /// antwortet. Wer spricht, bekommt mindestens ein Feld, solange der Platz reicht.
    static func list(_ segments: [Segment], duration: Double, fields: Int = TalkPiece.fields) -> [TalkPiece] {
        guard duration > 0, fields > 0 else { return [] }
        let length: Double = duration / Double(fields)
        var times: [[String: Double]] = Array(repeating: [:], count: fields)
        for segment in segments where segment.end > segment.start && segment.start < duration {
            let name: String = segment.speaker ?? ""
            let key: String = Speaker.isMe(name) ? Speaker.me : name
            let first: Int = min(fields - 1, max(0, Int(segment.start / length)))
            let last: Int = min(fields - 1, max(first, Int(segment.end / length)))
            for field in first...last {
                let start: Double = max(segment.start, Double(field) * length)
                let end: Double = min(segment.end, Double(field + 1) * length)
                if end > start { times[field][key, default: 0] += end - start }
            }
        }
        var owners: [String?] = shareOut(times, length: length)
        let everyone: [String] = Set(times.flatMap { $0.keys }).sorted()
        for name in everyone where !owners.contains(name) {
            // Dort, wo sie am längsten spricht, ohne jemand anderem das einzige Feld zu nehmen.
            let free: [Int] = owners.indices.filter { field in
                guard times[field][name] != nil else { return false }
                guard let owner = owners[field] else { return true }
                return owners.filter { $0 == owner }.count > 1
            }
            if let best = free.max(by: { times[$0][name, default: 0] < times[$1][name, default: 0] }) { owners[best] = name }
        }
        var result: [TalkPiece] = []
        for (field, owner) in owners.enumerated() {
            let to: Double = Double(field + 1) / Double(fields)
            if let last = result.last, last.speaker == owner {
                result[result.count - 1].to = to
            } else {
                result.append(TalkPiece(from: Double(field) / Double(fields), to: to, speaker: owner))
            }
        }
        return result
    }

    private static func shareOut(_ times: [[String: Double]], length: Double) -> [String?] {
        // Redezeit, für die eine Person noch kein Feld bekommen hat.
        var credit: [String: Double] = [:]
        return times.map { field -> String? in
            let spoken: Double = field.values.reduce(0, +)
            for (name, time) in field { credit[name, default: 0] += time }
            guard spoken >= length * 0.3 else { return nil }
            var best: String?
            for name in field.keys.sorted() {
                if let current = best, credit[name, default: 0] <= credit[current, default: 0] + 0.000_001 { continue }
                best = name
            }
            if let best { credit[best, default: 0] -= spoken }
            return best
        }
    }
}

/// Eine Blase, die unten hinter den Abspieler ragt, blendet ganz aus, statt mitten in der Zeile abgeschnitten zu sein. Sehr hohe Blasen bleiben
/// stehen, sonst fehlte zu viel Text.
enum TalkEdge {
    static func opacity(bottom: CGFloat, height: CGFloat, limit: CGFloat) -> Double {
        guard height <= 200 else { return 1 }
        // Die untersten Punkte sind der Abstand unter der Blase. Nie ganz null: VoiceOver soll sie weiter finden.
        let hidden: CGFloat = bottom - 4 - limit
        return Double(min(1, max(0.02, 1 - hidden / 20)))
    }
}

/// Wer in welcher Farbe spricht, fest über den Blasen: die andere Person links, „Ich“ rechts, wie die Blasen darunter.
struct TalkLegend: View {
    let people: [Band.Person]
    let names: TalkNames
    private typealias P = AppRecipe.Palette

    var body: some View {
        Group {
            if people.count == 2, let me = people.first(where: { $0.voice == .me }), let other = people.first(where: { $0.voice != .me }) {
                HStack(spacing: 16) {
                    HStack(spacing: 7) { swatch(other); label(other) }
                    Spacer(minLength: 0)
                    HStack(spacing: 7) { label(me); swatch(me) }.layoutPriority(1)
                }
            } else {
                // Passen nicht alle in die Zeile, stehen die Namen nur in den Blasen.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) {
                        ForEach(people, id: \.name) { person in
                            HStack(spacing: 7) { swatch(person); label(person) }
                        }
                    }
                    Color.clear.frame(width: 1, height: 1)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 20, alignment: .leading)
        .quietText()
        // Der Name wird an jeder Blase vorgelesen.
        .accessibilityHidden(true)
    }

    private func swatch(_ person: Band.Person) -> some View {
        RoundedRectangle(cornerRadius: 4).fill(names.tone(of: person.name).strip).frame(width: 14, height: 9)
    }

    private func label(_ person: Band.Person) -> some View {
        Text(Speaker.display(person.name)).font(.subheadline.weight(.semibold)).foregroundStyle(P.ink).lineLimit(1)
    }
}

/// Die Leiste durch das ganze Gespräch: Gehörtes in voller Farbe, der Rest blass; darunter Zeit und Dauer. Tippen oder Ziehen springt an die
/// Stelle. Wo der Ton unterbrochen war, ist eine kleine Lücke.
struct TalkTrack: View {
    let player: Player
    let duration: Double
    let pieces: [TalkPiece]
    let names: TalkNames
    /// Stellen, an denen Ton fehlt, in Sekunden.
    let cuts: [Double]
    /// Auf den anderen Reitern liest VoiceOver die Stelle schon am Streifen vor.
    let isSpoken: Bool
    let onSeek: (Double) -> Void
    /// Solange gezogen wird, wandern Knopf und Zeit mit; gesprungen wird beim Loslassen.
    @GestureState private var sought: Double? = nil

    private typealias P = AppRecipe.Palette
    private static let knob: CGFloat = 16
    private static let bar: CGFloat = 8

    var body: some View {
        let time: Double = sought ?? player.currentTime
        VStack(spacing: 2) {
            line(time)
            HStack(spacing: 12) {
                Text(TimeText.clock(time)).fontWeight(.semibold).foregroundStyle(P.ink)
                Spacer(minLength: 0)
                Text(TimeText.clock(duration)).foregroundStyle(P.muted)
            }
            .font(.footnote).monospacedDigit().lineLimit(1)
        }
        .accessibilityElement()
        .accessibilityLabel(T("player.position"))
        .accessibilityValue(TimeText.clock(player.currentTime))
        .accessibilityAdjustableAction { direction in
            onSeek(max(0, min(duration, player.currentTime + (direction == .increment ? 15 : -15))))
        }
        .accessibilityHidden(!isSpoken)
    }

    private func line(_ time: Double) -> some View {
        GeometryReader { geo in
            let width: CGFloat = geo.size.width
            let place: CGFloat = SeekPlace.x(of: time, duration: duration, width: width, knob: Self.knob)
            ZStack(alignment: .leading) {
                colors.opacity(0.3)
                colors.mask(alignment: .leading) { Rectangle().frame(width: place + Self.knob / 2) }
                Circle().fill(P.ink)
                    .overlay { Circle().stroke(P.paper, lineWidth: 2) }
                    .frame(width: Self.knob, height: Self.knob)
                    .offset(x: place)
            }
            .frame(width: width, height: Self.knob, alignment: .leading)
            .contentShape(Rectangle().inset(by: -14))
            .gesture(DragGesture(minimumDistance: 0)
                .updating($sought) { value, state, _ in
                    state = SeekPlace.time(at: value.location.x, duration: duration, width: width, knob: Self.knob)
                }
                .onEnded { onSeek(SeekPlace.time(at: $0.location.x, duration: duration, width: width, knob: Self.knob)) })
        }
        .frame(height: Self.knob)
    }

    private var colors: some View {
        Canvas { context, size in
            for piece in pieces {
                let from: CGFloat = size.width * CGFloat(piece.from)
                let rect = CGRect(x: from, y: 0, width: size.width * CGFloat(piece.to) - from, height: size.height)
                context.fill(Path(rect), with: .color(color(of: piece)))
            }
            guard duration > 0 else { return }
            for cut in cuts {
                let x: CGFloat = size.width * CGFloat(min(1, cut / duration))
                context.blendMode = .clear
                context.fill(Path(CGRect(x: x - 1.5, y: 0, width: 3, height: size.height)), with: .color(.black))
            }
        }
        .frame(height: Self.bar)
        .clipShape(Capsule())
    }

    private func color(of piece: TalkPiece) -> Color {
        guard let speaker = piece.speaker else { return P.voice3.opacity(0.5) }
        return names.tone(of: speaker).strip
    }
}

/// Ein Absatz als Sprechblase. Tipp auf den Text korrigiert, Tipp auf die Uhrzeit spielt ab, Tipp auf den Namen ändert ihn.
struct TalkRow: View {
    let segment: Segment
    let tone: TalkTone
    /// Name in der Blase, bei Absätzen ohne Namen „Wer?“.
    let showsName: Bool
    /// Die gehörte Stelle: etwas größer gesetzt.
    let isFocus: Bool
    /// Der Text folgt dem Ton. Wer selbst blättert, sieht die Kante nur noch an der Blase, die gerade läuft.
    let isFollowing: Bool
    /// Oberkante des Abspielers auf dem Bildschirm (`TalkEdge`).
    let limit: CGFloat
    let player: Player
    let onSpeaker: () -> Void
    let onPlay: () -> Void
    let onEdit: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette
    private static let pad: CGFloat = 14
    /// Einrückung bei sehr großer Schrift, wo die Uhrzeit in der Blase steht.
    private static let step: CGFloat = 20

    private var isMe: Bool { Speaker.isMe(segment.speaker) }
    private var name: String { segment.speaker.map(Speaker.display) ?? "" }
    private var isCurrent: Bool {
        player.isPlaying && player.currentTime >= segment.start && player.currentTime < segment.end + 0.3
    }

    private var hasEdge: Bool { isCurrent || (isFocus && isFollowing) }

    var body: some View {
        let limit: CGFloat = self.limit
        content
            .padding(.vertical, 4)
            .accessibilityElement(children: .contain)
            .visualEffect { effect, geo in
                effect.opacity(TalkEdge.opacity(bottom: geo.frame(in: .global).maxY, height: geo.size.height, limit: limit))
            }
    }

    @ViewBuilder private var content: some View {
        if typeSize.isAccessibilitySize {
            stacked
        } else {
            HStack(alignment: .bottom, spacing: 8) {
                if isMe { side }
                bubble
                if !isMe { side }
            }
            .frame(maxWidth: .infinity, alignment: isMe ? .trailing : .leading)
        }
    }

    /// Sehr lange Absätze wachsen nicht, sonst füllten sie den ganzen Bildschirm.
    static func textSize(_ count: Int, isFocus: Bool) -> CGFloat { isFocus && count <= 240 ? 20 : 17 }

    private var bubble: some View {
        let size: CGFloat = Self.textSize(segment.text.count, isFocus: isFocus)
        return VStack(alignment: .leading, spacing: 2) {
            if showsName {
                nameKey(name.isEmpty ? T("transcript.who") : name)
                    .font(.system(.footnote, weight: .semibold))
                    .foregroundStyle(name.isEmpty ? P.muted : P.ink)
            }
            text(size: size, weight: isFocus ? .medium : .regular, inset: Self.pad * 2)
        }
        .padding(.top, 10).padding(.bottom, 11)
        .modifier(Tinted(tone: tone, isMe: isMe, hasEdge: hasEdge, onEdit: onEdit))
    }

    /// Neben der Blase: Uhrzeit, darüber das Fähnchen einer markierten Stelle.
    private var side: some View {
        VStack(alignment: isMe ? .trailing : .leading, spacing: 5) {
            if segment.marked { flag }
            timeKey.font(.footnote)
        }
        .foregroundStyle(hasEdge ? P.ink : P.muted)
        .fixedSize()
        .padding(.bottom, 12)
    }

    /// Bei sehr großer Schrift steht alles in der Blase, sonst bliebe neben der Uhrzeit kein Platz.
    private var stacked: some View {
        VStack(alignment: .leading, spacing: 4) {
            VoiceLine(name: name, time: segment.start, asksWho: showsName, isMarked: segment.marked, isActive: true, onName: onSpeaker, onTime: onPlay)
            text(size: 18, weight: .regular, inset: Self.pad * 2 + Self.step)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(Tinted(tone: tone, isMe: isMe, hasEdge: hasEdge, onEdit: onEdit))
        .padding(isMe ? .leading : .trailing, Self.step)
    }

    private struct Tinted: ViewModifier {
        let tone: TalkTone
        let isMe: Bool
        let hasEdge: Bool
        let onEdit: () -> Void
        private typealias P = AppRecipe.Palette

        func body(content: Content) -> some View {
            let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
            return content
                .padding(.horizontal, TalkRow.pad)
                .foregroundStyle(P.ink)
                // Die Kante liegt außen: links bei anderen, rechts bei „Ich“.
                .background {
                    ZStack(alignment: isMe ? .trailing : .leading) {
                        Rectangle().fill(tone.tint)
                        if hasEdge { Rectangle().fill(tone.strip).frame(width: 5) }
                    }
                    .clipShape(shape)
                }
                .contentShape(shape)
                .onTapGesture(perform: onEdit)
        }
    }

    // MARK: Teile

    private func text(size: CGFloat, weight: Font.Weight, inset: CGFloat) -> some View {
        FitText(text: segment.text, size: size, weight: weight, style: .body, inset: inset)
            .lineSpacing(isFocus ? 2 : 1)
            .multilineTextAlignment(.leading)
            .modifier(ParagraphRow.WholeWords())
            .accessibilityLabel(name.isEmpty ? segment.text : name + ": " + segment.text)
            .accessibilityAction(named: Text(T("transcript.edit")), onEdit)
            .accessibilityAction(named: Text(T("transcript.speaker")), onSpeaker)
            .accessibilitySortPriority(1)
    }

    private var flag: some View {
        FlagMark().frame(width: 10, height: 13)
            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
            .accessibilityElement()
            .accessibilityLabel(T("transcript.marked"))
    }

    private func nameKey(_ shown: String) -> some View {
        Button(action: onSpeaker) { Text(shown).multilineTextAlignment(.leading).talkTapArea() }
            .buttonStyle(.plain)
            .accessibilityLabel(name.isEmpty ? T("speaker.choose") : T("transcript.speaker") + ": " + name)
    }

    private var timeKey: some View {
        Button(action: onPlay) { Text(TimeText.clock(segment.start)).monospacedDigit().lineLimit(1).talkTapArea() }
            .buttonStyle(.plain)
            .accessibilityLabel(T("transcript.playFrom", TimeText.clock(segment.start)))
    }
}

private extension View {
    /// Mindestens 44 Punkt für den Finger, ohne dass die Zeile höher wird.
    func talkTapArea() -> some View {
        padding(.vertical, 14).padding(.horizontal, 5).contentShape(Rectangle()).padding(.horizontal, -5).padding(.vertical, -14)
    }
}

/// Der Abspieler der neuen Gestaltung: die Leiste mit Zeit und Dauer, darunter Tempo, 15 Sekunden zurück, Abspielen, 15 Sekunden vor und Fähnchen.
struct TalkPlayer: View {
    let player: Player
    /// Warum es keinen Ton gibt.
    var note: String?
    let track: TalkTrack
    let isMarked: (Double) -> Bool
    let canMark: Bool
    let onMark: () -> Void
    /// Nach Abspielen oder Springen folgt der Text wieder dem Ton.
    let onMove: () -> Void

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 4) {
            if let note {
                Text(note).font(.footnote).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 4)
            }
            track
            HStack(spacing: 8) {
                Group {
                    rateKey
                    skipKey("gobackward.15", T("player.back"), by: -15)
                    playKey
                    skipKey("goforward.15", T("player.forward"), by: 15)
                }
                .disabled(!player.hasAudio)
                .opacity(player.hasAudio ? 1 : 0.4)
                markKey
            }
            .buttonStyle(PressStyle())
        }
        .foregroundStyle(P.ink)
        // Feste Felder in einer Zeile: Größer lägen die Zeichen aufeinander.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Zeichen und Wort; auf schmalen iPhones und bei großer Schrift nur das Zeichen. Beide Wörter bestimmen die Breite, damit das Wort beim
    /// Drücken nicht kommt und geht.
    private var playKey: some View {
        let isPlaying: Bool = player.isPlaying
        return Button { player.toggle(); if player.isPlaying { onMove() } } label: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 9) {
                    playSymbol
                    ZStack(alignment: .leading) {
                        Text(T("player.play")).opacity(isPlaying ? 0 : 1)
                        Text(T("player.pause")).opacity(isPlaying ? 1 : 0)
                    }
                    .lineLimit(1)
                    .fixedSize()
                }
                .padding(.horizontal, 10)
                playSymbol
            }
            .typo(17, .semibold, relativeTo: .headline)
            .foregroundStyle(P.paper)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(P.ink, in: Capsule())
            .contentShape(Capsule())
        }
        .accessibilityLabel(isPlaying ? T("player.pause") : T("player.play"))
    }

    private var playSymbol: some View {
        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 20, weight: .medium))
    }

    private func skipKey(_ symbol: String, _ label: String, by seconds: Double) -> some View {
        Button { player.skip(seconds); onMove() } label: {
            Image(systemName: symbol).font(.system(size: 24)).frame(width: 48, height: 56).contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }

    private var rateKey: some View {
        Button { player.cycleRate() } label: {
            Text(Player.rateText(player.rate)).font(.body.weight(.semibold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: 48, height: 56, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("player.rate"))
        .accessibilityValue(Player.rateText(player.rate))
    }

    private var markKey: some View {
        let marked: Bool = isMarked(player.currentTime)
        return Button { Haptics.tap(); onMark() } label: {
            FlagKey(isFilled: marked).frame(width: 15, height: 24)
                .frame(width: 48, height: 56, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .disabled(!canMark)
        .opacity(canMark ? 1 : 0.4)
        .accessibilityLabel(marked ? T("transcript.unmark") : T("transcript.mark"))
    }
}
