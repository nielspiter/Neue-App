import PhotoCore
import SwiftUI

/// Neue Gestaltung der Abschrift (`LookVariant.bold`): ein Gespräch aus Sprechblasen. „Ich“ steht rechts, alle anderen links; die gehörte
/// Stelle ist die große Blase, ihre Spitze zeigt auf ihr Stück im Streifen darüber. Blättern, Folgen und Springen kommen unverändert aus
/// `TranscriptView`.

/// Die Farben einer Person. Farbe steht nie allein: Der Name steht über dem Streifen oder in der Blase (`TalkNames`).
struct TalkTone: Equatable {
    /// Stück im Streifen.
    let strip: Color
    /// Große Blase, immer mit weißer Schrift.
    let bubble: Color
    /// Kleine Blase, mit dunkler Schrift (im Dunkeln heller Schrift).
    let tint: Color

    static let me = TalkTone(strip: AppRecipe.Palette.voice2, bubble: AppRecipe.Palette.fir, tint: AppRecipe.dynamic(0xE3E6EC, 0x2A2D35))
    static let unnamed = TalkTone(strip: AppRecipe.Palette.voice3, bubble: AppRecipe.dynamic(0x6A7280, 0x4B515E), tint: AppRecipe.dynamic(0xECEEF2, 0x1D1F26))
    /// Alle anderen in der Reihenfolge ihres Auftretens: zuerst Kopiertinte. Ab sieben beginnt es von vorn, dann trennen nur die Namen.
    static let others: [TalkTone] = [
        TalkTone(strip: AppRecipe.Palette.brick, bubble: AppRecipe.dynamic(0x8C1C9A, 0x9A2BA8), tint: AppRecipe.Palette.marker),
        TalkTone(strip: AppRecipe.dynamic(0x1F6FB8, 0x6FB4F0), bubble: AppRecipe.dynamic(0x1B62A5, 0x1F5C96), tint: AppRecipe.dynamic(0xDFEDFA, 0x14304A)),
        TalkTone(strip: AppRecipe.dynamic(0x0E7C7B, 0x4CC4C0), bubble: AppRecipe.dynamic(0x0B6766, 0x0F5F5E), tint: AppRecipe.dynamic(0xDDF1F0, 0x0F3433)),
        TalkTone(strip: AppRecipe.dynamic(0xB25A00, 0xF0A050), bubble: AppRecipe.dynamic(0x934A00, 0x8A4A0A), tint: AppRecipe.dynamic(0xFBE9D6, 0x40290F)),
        TalkTone(strip: AppRecipe.dynamic(0x5A50D0, 0x9D97FF), bubble: AppRecipe.dynamic(0x4338B0, 0x4840A8), tint: AppRecipe.dynamic(0xE6E5FB, 0x25224F)),
        TalkTone(strip: AppRecipe.dynamic(0x5B6B7F, 0xA9B8CA), bubble: AppRecipe.dynamic(0x46566A, 0x46566A), tint: AppRecipe.dynamic(0xDDE4EC, 0x28323E))
    ]
}

/// Wer welche Farbe hat und ob der Name in jeder Blase stehen muss (reine Rechnung).
struct TalkNames: Equatable {
    /// Platz jeder anderen Person in `TalkTone.others`.
    private let places: [String: Int]
    let hasMe: Bool
    let hasUnnamed: Bool
    /// Anfang jedes Absatzes einer dritten oder weiteren Person: Im Streifen teilen sie sich eine Reihe, aber nicht die Farbe.
    private let further: [(start: Double, place: Int)]

    init(_ segments: [Segment]) {
        var places: [String: Int] = [:]
        var further: [(start: Double, place: Int)] = []
        var hasMe = false, hasUnnamed = false
        for segment in segments {
            guard let name = segment.speaker, !name.isEmpty else { hasUnnamed = true; continue }
            if Speaker.isMe(name) { hasMe = true; continue }
            let place: Int = places[name] ?? places.count
            places[name] = place
            if place > 0 { further.append((start: segment.start, place: place)) }
        }
        self.places = places
        self.further = further
        self.hasMe = hasMe
        self.hasUnnamed = hasUnnamed
    }

    static func == (a: TalkNames, b: TalkNames) -> Bool {
        a.places == b.places && a.hasMe == b.hasMe && a.hasUnnamed == b.hasUnnamed
            && a.further.elementsEqual(b.further) { $0.start == $1.start && $0.place == $1.place }
    }

    var hasNames: Bool { hasMe || !places.isEmpty }

    /// Zu zweit mit „Ich“ sagen Seite und Zeile über dem Streifen, wer spricht. Bei mehr Personen, zwei anderen oder solange Namen fehlen,
    /// steht der Name in jeder Blase.
    var showsInBubbles: Bool { places.count > 1 || (hasNames && hasUnnamed) }

    /// Platz in der Farbliste; `nil` = „Ich“ oder ohne Namen.
    func place(of speaker: String?) -> Int? { speaker.flatMap { places[$0] } }

    func tone(of speaker: String?) -> TalkTone {
        if Speaker.isMe(speaker) { return .me }
        guard let place = place(of: speaker) else { return .unnamed }
        return TalkTone.others[place % TalkTone.others.count]
    }

    /// Farbe eines Stücks der gemeinsamen Reihe; `nil` = die übliche.
    func stripColor(_ voice: Band.Voice, at time: Double) -> Color? {
        guard voice == .third, !further.isEmpty else { return nil }
        // Der letzte Anfang bis zu dieser Stelle; die Liste ist nach der Zeit geordnet.
        var low = 0, high = further.count
        while low < high {
            let middle = (low + high) / 2
            if further[middle].start <= time + 0.01 { low = middle + 1 } else { high = middle }
        }
        let place: Int = further[max(0, low - 1)].place
        return TalkTone.others[place % TalkTone.others.count].strip
    }
}

/// Die Spitze der großen Blase: Sie steht im festen Kopf und zeigt auf das Stück im Streifen; an der Unterkante des Kopfes beginnt die Blase.
struct TalkTail: Shape {
    /// Mitte des Stücks.
    let tip: CGPoint
    static let spread: CGFloat = 14
    /// Ecke der großen Blase.
    static let corner: CGFloat = 22

    /// Ansatz an der Blase. Dicht am Rand reicht er bis zur Kante.
    static func base(tip: CGFloat, width: CGFloat) -> ClosedRange<CGFloat> {
        let from: CGFloat = tip < spread + 6 ? 0 : tip - spread
        let to: CGFloat = tip > width - spread - 6 ? width : tip + spread
        return from...max(from, to)
    }

    func path(in rect: CGRect) -> Path {
        let base = Self.base(tip: tip.x, width: rect.width)
        let low: CGFloat = rect.maxY
        let high: CGFloat = low - tip.y
        let left: CGFloat = tip.x - base.lowerBound
        let right: CGFloat = base.upperBound - tip.x
        var path = Path()
        path.move(to: CGPoint(x: base.lowerBound, y: low + 3))
        path.addLine(to: CGPoint(x: base.lowerBound, y: low))
        path.addCurve(to: tip, control1: CGPoint(x: tip.x - left * 0.43, y: low - high * 0.1), control2: CGPoint(x: tip.x - left * 0.14, y: low - high * 0.45))
        path.addCurve(to: CGPoint(x: base.upperBound, y: low), control1: CGPoint(x: tip.x + right * 0.14, y: low - high * 0.45),
                      control2: CGPoint(x: tip.x + right * 0.43, y: low - high * 0.1))
        path.addLine(to: CGPoint(x: base.upperBound, y: low + 3))
        path.closeSubpath()
        // Steht der Ansatz in der runden Ecke, wird sie gefüllt; sonst bliebe dort ein Spalt.
        let round: CGFloat = Self.corner
        if base.lowerBound < round {
            path.move(to: CGPoint(x: 0, y: low))
            path.addLine(to: CGPoint(x: round, y: low))
            path.addQuadCurve(to: CGPoint(x: 0, y: low + round), control: CGPoint(x: round * 0.12, y: low + round * 0.12))
            path.closeSubpath()
        }
        if base.upperBound > rect.width - round {
            path.move(to: CGPoint(x: rect.width, y: low))
            path.addLine(to: CGPoint(x: rect.width - round, y: low))
            path.addQuadCurve(to: CGPoint(x: rect.width, y: low + round), control: CGPoint(x: rect.width - round * 0.12, y: low + round * 0.12))
            path.closeSubpath()
        }
        return path
    }
}

/// Der feste Kopf über den Blasen: wer spricht, darunter das ganze Gespräch als Streifen mit Fähnchen. Tippen oder Ziehen springt an die Stelle.
struct TalkHead: View {
    let player: Player
    let band: Band
    let people: [Band.Person]
    let names: TalkNames
    /// Der Absatz der großen Blase, solange sie direkt darunter steht; `nil` = keine Spitze.
    let focus: Segment?
    let cuts: [CutLabels.Label]
    var showsPeople = true
    let onJump: (Double) -> Void
    /// Beim Ziehen steht die Zeit über dem Streifen, gesprungen wird beim Loslassen.
    @GestureState private var sought: Double? = nil

    private typealias P = AppRecipe.Palette
    private static let lane: CGFloat = 10
    /// Platz der Spitze unter dem Streifen.
    private static let tailRoom: CGFloat = 10

    private var rows: BandRows { BandRows(band, lane: Self.lane) }
    private var bandHeight: CGFloat { ConversationBand.flagRoom + rows.height }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if showsPeople { peopleLine }
            strip
        }
        .overlay(alignment: .top) {
            if let sought {
                Text(TimeText.clock(sought))
                    .font(.subheadline.weight(.semibold)).monospacedDigit().foregroundStyle(P.paper)
                    .padding(.horizontal, 12).padding(.vertical, 3)
                    .background(P.ink, in: Capsule())
                    .quietText()
                    .allowsHitTesting(false)
            }
        }
    }

    // MARK: Namen

    @ViewBuilder private var peopleLine: some View {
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

    // MARK: Streifen

    private var strip: some View {
        // Nur beim Ziehen oder nach eigenem Blättern zeigt der Punkt eine Stelle; sonst sagt es die Spitze. So wird beim Hören nicht fünfmal
        // je Sekunde neu gezeichnet.
        let ring: Double? = sought ?? (focus == nil && !band.spans.isEmpty ? player.currentTime : nil)
        let middle: Double? = focus.map { ($0.start + $0.end) / 2 }
        let names = self.names
        return GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ConversationBand(band: band, ring: ring, focus: sought == nil ? middle : nil, lane: Self.lane, hidesRingAtStart: sought == nil,
                                 tones: { voice, time in names.stripColor(voice, at: time) })
                if !cuts.isEmpty { CutLabels(band: band, labels: cuts) }
                if let focus, let middle, let point = tip(at: middle, width: geo.size.width) {
                    TalkTail(tip: point).fill(names.tone(of: focus.speaker).bubble)
                        .allowsHitTesting(false)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .updating($sought) { value, state, _ in state = time(at: value.location.x, width: geo.size.width) }
                .onEnded { onJump(time(at: $0.location.x, width: geo.size.width)) })
        }
        .frame(height: bandHeight + Self.tailRoom)
        .accessibilityHidden(true)
        .background { TalkPosition(player: player, duration: band.duration, onJump: onJump) }
    }

    private func time(at x: CGFloat, width: CGFloat) -> Double {
        guard width > 0 else { return 0 }
        return BandLayout(band).time(at: Double(min(1, max(0, x / width))))
    }

    /// Unter dem Streifen; ohne Namen liegt das Stück auf der Mittellinie, dann reicht die Spitze bis dorthin.
    private func tip(at time: Double, width: CGFloat) -> CGPoint? {
        guard width > 0, let marker = ConversationBand.marker(at: time, in: band, lane: Self.lane, showsFlags: true, width: width) else { return nil }
        let y: CGFloat = marker.voice == .unknown ? marker.rect.midY + rows.lane / 2 + 2 : bandHeight
        return CGPoint(x: min(max(2, marker.dot.x), width - 2), y: y)
    }
}

/// Die Abspielposition für VoiceOver. Eigene Ansicht: Nur sie liest beim Hören laufend die Zeit.
private struct TalkPosition: View {
    let player: Player
    let duration: Double
    let onJump: (Double) -> Void

    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .accessibilityElement()
            .accessibilityLabel(T("player.position"))
            .accessibilityValue(TimeText.clock(player.currentTime))
            .accessibilityAdjustableAction { direction in
                onJump(max(0, min(duration, player.currentTime + (direction == .increment ? 15 : -15))))
            }
    }
}

/// Ein Absatz als Sprechblase. Tipp auf den Text korrigiert, Tipp auf die Uhrzeit spielt ab, Tipp auf den Namen ändert ihn.
struct TalkRow: View {
    let segment: Segment
    let tone: TalkTone
    /// Name in der Blase, bei Absätzen ohne Namen „Wer?“.
    let showsName: Bool
    /// Die gehörte Stelle: groß und in voller Farbe.
    let isFocus: Bool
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

    var body: some View {
        content
            .padding(.top, isFocus ? 0 : 4)
            .padding(.bottom, 4)
            .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var content: some View {
        if isFocus {
            large
        } else if typeSize.isAccessibilitySize {
            stacked
        } else {
            HStack(alignment: .bottom, spacing: 8) {
                if isMe { side }
                small
                if !isMe { side }
            }
            .frame(maxWidth: .infinity, alignment: isMe ? .trailing : .leading)
        }
    }

    // MARK: Große Blase

    /// Sehr lange Absätze füllten groß den ganzen Bildschirm; bei sehr großer Schrift sind ohnehin alle groß.
    static func largeSize(_ count: Int, isLargeType: Bool, isSmallPhone: Bool) -> CGFloat {
        if isLargeType { return 18 }
        return count > 240 ? 20 : isSmallPhone ? 23 : 25
    }

    private var large: some View {
        let isSmallPhone: Bool = UIScreen.main.bounds.height < 700
        let inset: CGFloat = isSmallPhone ? 18 : 20
        let size: CGFloat = Self.largeSize(segment.text.count, isLargeType: typeSize.isAccessibilitySize, isSmallPhone: isSmallPhone)
        return VStack(alignment: .leading, spacing: 3) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    if segment.marked { flag }
                    if !name.isEmpty { nameKey(name + ",") }
                    timeKey
                }
                VStack(alignment: .leading, spacing: 2) {
                    if segment.marked { flag }
                    if !name.isEmpty { nameKey(name) }
                    timeKey
                }
            }
            .font(.system(.footnote, weight: .medium))
            text(size: size, weight: .medium, inset: inset * 2)
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, inset)
        .padding(.top, isSmallPhone ? 11 : 14)
        .padding(.bottom, isSmallPhone ? 13 : 17)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tone.bubble, in: RoundedRectangle(cornerRadius: TalkTail.corner, style: .circular))
        .contentShape(Rectangle())
        .onTapGesture(perform: onEdit)
    }

    // MARK: Kleine Blase

    private var small: some View {
        VStack(alignment: .leading, spacing: 2) {
            if showsName {
                nameKey(name.isEmpty ? T("transcript.who") : name)
                    .font(.system(.footnote, weight: .semibold))
                    .foregroundStyle(name.isEmpty ? P.muted : P.ink)
            }
            text(size: 17, weight: .regular, inset: Self.pad * 2)
        }
        .padding(.top, 10).padding(.bottom, 11)
        .modifier(Tinted(tone: tone, isCurrent: isCurrent, onEdit: onEdit))
    }

    /// Neben der Blase: Uhrzeit, darüber das Fähnchen einer markierten Stelle.
    private var side: some View {
        VStack(alignment: isMe ? .trailing : .leading, spacing: 5) {
            if segment.marked { flag }
            timeKey.font(.footnote)
        }
        .foregroundStyle(isCurrent ? P.ink : P.muted)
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
        .modifier(Tinted(tone: tone, isCurrent: isCurrent, onEdit: onEdit))
        .padding(isMe ? .leading : .trailing, Self.step)
    }

    private struct Tinted: ViewModifier {
        let tone: TalkTone
        let isCurrent: Bool
        let onEdit: () -> Void
        private typealias P = AppRecipe.Palette

        func body(content: Content) -> some View {
            let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
            return content
                .padding(.horizontal, TalkRow.pad)
                .foregroundStyle(P.ink)
                .background(tone.tint, in: shape)
                // Nur wer beim Hören selbst weiterblättert, sieht hier, welche Blase läuft.
                .overlay { if isCurrent { shape.strokeBorder(tone.strip, lineWidth: 2) } }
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

/// Der Abspieler der neuen Gestaltung: 15 Sekunden zurück, Abspielen, Fähnchen. Sobald etwas läuft oder gesprungen wurde, steht darüber eine Zeile mit Tempo, Zeit
/// und 15 Sekunden vor; vorher (und immer) stehen Tempo und Vorspringen im Menü „…“.
struct TalkPlayer: View {
    let player: Player
    let duration: Double
    /// Warum es keinen Ton gibt.
    var note: String?
    let isMarked: (Double) -> Bool
    let canMark: Bool
    let onMark: () -> Void
    /// Nach Abspielen oder Springen folgt der Text wieder dem Ton.
    let onMove: () -> Void
    /// Bleibt nach dem Anhalten stehen: Wer mitschreibt, hält oft an.
    @Binding var hasPlayed: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 8) {
            if let note {
                Text(note).font(.footnote).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if player.hasAudio, hasPlayed || player.isPlaying { listening }
            HStack(spacing: 12) {
                Button { hasPlayed = true; player.skip(-15); onMove() } label: {
                    disc { Image(systemName: "gobackward.15").font(.system(size: 24)) }
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(T("player.back"))
                .disabled(!player.hasAudio)
                .opacity(player.hasAudio ? 1 : 0.4)
                playKey
                markKey
            }
        }
        .foregroundStyle(P.ink)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: hasPlayed)
        .onChange(of: player.isPlaying) { _, isPlaying in if isPlaying { hasPlayed = true } }
        // Feste Felder in einer Zeile: Größer lägen die Zeichen aufeinander.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var playKey: some View {
        Button { player.toggle(); if player.isPlaying { onMove() } } label: {
            HStack(spacing: 11) {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").accessibilityHidden(true)
                Text(player.isPlaying ? T("player.pause") : T("player.play")).lineLimit(1).minimumScaleFactor(0.6)
            }
        }
        .buttonStyle(PillButtonStyle())
        .disabled(!player.hasAudio)
    }

    private var markKey: some View {
        let marked: Bool = isMarked(player.currentTime)
        return Button { Haptics.tap(); onMark() } label: {
            disc { FlagKey(isFilled: marked).frame(width: 15, height: 24) }
        }
        .buttonStyle(PressStyle())
        .disabled(!canMark)
        .opacity(canMark ? 1 : 0.4)
        .accessibilityLabel(marked ? T("transcript.unmark") : T("transcript.mark"))
    }

    private func disc<Symbol: View>(@ViewBuilder _ symbol: () -> Symbol) -> some View {
        symbol()
            .frame(width: 56, height: 56)
            .background(P.card, in: Circle())
            .overlay { Circle().stroke(P.line, lineWidth: 1) }
            .contentShape(Circle())
    }

    private var listening: some View {
        HStack(spacing: 0) {
            Button { player.cycleRate() } label: {
                Text(Player.rateText(player.rate)).font(.body.weight(.semibold)).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .frame(width: 56, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("player.rate"))
            .accessibilityValue(Player.rateText(player.rate))
            Spacer(minLength: 8)
            HStack(spacing: 5) {
                Text(TimeText.clock(player.currentTime)).fontWeight(.semibold)
                Text(verbatim: "/").foregroundStyle(P.muted)
                Text(TimeText.clock(duration)).foregroundStyle(P.muted)
            }
            .font(.subheadline).monospacedDigit()
            .lineLimit(1)
            // VoiceOver liest die Stelle am Streifen.
            .accessibilityHidden(true)
            Spacer(minLength: 8)
            Button { player.skip(15); onMove() } label: {
                Image(systemName: "goforward.15").font(.system(size: 24)).frame(width: 56, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel(T("player.forward"))
        }
        .buttonStyle(.plain)
    }
}
