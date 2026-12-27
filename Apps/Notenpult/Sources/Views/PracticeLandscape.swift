import SwiftUI

/// Üben im Querformat: die Noten über die ganze Breite, darunter eine Leiste mit Tempo, Taktlinie und einem Knopf. Eine Treppe gibt es
/// hier nie. Passen nicht alle Zeilen, geht es mit einem Tipp irgendwo auf die Noten oder einem Wisch nach links weiter; von selbst
/// blättert die App nur, wenn feststeht, welcher Takt gerade gespielt wird. Dann liegt auch hier der Strich darunter.
struct PracticeLandscape: View {
    /// Was die Leiste zeigt.
    struct Bar {
        let bpm: Int
        let isPlaying: Bool
        /// Ohne Metronom: keine Taktlinie.
        let isSilent: Bool
        /// Nach „Stopp“: das Urteil statt der Taktlinie.
        let asksVerdict: Bool
        let verdict: VerdictText
        /// Rückmeldung, Fehler oder „nicht sicher erkannt“ anstelle der Taktlinie.
        let message: String?
        /// Zeilen nicht erkannt: Das steht auch beim Spielen da; sonst `nil`.
        let until: String?
        /// Läuft, solange ohne Metronom gespielt wird.
        let playClock: PracticeClock?
    }

    @Environment(TakeRecorder.self) private var recorder
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let pictures: [SheetPicture]
    /// Nicht `nil` = die Zeilen sind nicht sicher erkannt: Dann ist das ganze Blatt zu sehen.
    let roll: SheetRoll?
    let bar: Bar
    /// Der laufende Takt; `nil` = nichts läuft, oder der Spieler blättert selbst.
    let place: BarPlace?
    let isCountIn: Bool
    /// Welche Stelle zu sehen ist, wenn der Spieler selbst blättert.
    @Binding var shown: NotePlace
    let size: CGSize
    let insets: EdgeInsets
    let onPlay: () -> Void
    let onVerdict: (Bool) -> Void
    /// Ohne Urteil weiter.
    let onSkip: () -> Void
    /// Beim Mitlaufen hat der Spieler selbst geblättert.
    let onTurn: () -> Void
    /// „Takte markieren“; `nil` = hier nicht möglich.
    let onMark: (() -> Void)?
    let onClose: () -> Void

    private var small: Bool { Stil.isSmall }
    private var measures: LandscapeMeasures { LandscapeMeasures(size: size, insets: insets, isSmall: small, overhang: roll == nil ? LandscapeMeasures.overhang(pictures.map(\.staves)) : 0) }

    var body: some View {
        let m = measures
        let stretches = roll == nil ? m.stretches(pictures) : []
        let index = place.flatMap { now in stretches.firstIndex { $0.lines.contains(now.line) } } ?? shown.index(count: stretches.count) { Self.stretch(ofBar: $0, stretches, pictures.map(\.staves)) }
        let bottom = roll == nil ? m.barHeight(stretches, pictures) : LandscapeMeasures.leastBar
        VStack(spacing: 0) {
            if let roll {
                roll.padding(.top, m.top).padding(.bottom, m.top)
            } else {
                notes(stretches, index, m)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: stretches.count == 1 && stretches[0].lines.count == 1 ? .center : .top)
                    .padding(.top, m.top)
            }
            HStack(spacing: 0) {
                shrink
                tempo
                if bar.asksVerdict { verdict } else { play(stretches, index) }
            }
            .frame(height: bottom)
            .padding(.leading, m.lead)
            .padding(.trailing, m.margin)
            .padding(.bottom, m.bottom)
        }
    }

    // MARK: Noten

    @ViewBuilder
    private func notes(_ stretches: [SheetStretch], _ index: Int, _ m: LandscapeMeasures) -> some View {
        if stretches.indices.contains(index), pictures.indices.contains(stretches[index].page) {
            let item = stretches[index]
            sheet(item, m)
                .id(index)
                .transition(.opacity)
                .contentShape(Rectangle())
                .onTapGesture { go(1, index, stretches) }
                .gesture(DragGesture(minimumDistance: 24).onEnded { if let step = $0.turn { go(step, index, stretches) } })
                .accessibilityElement()
                .accessibilityLabel(T("a11y.photo") + (stretches.count > 1 ? ", " + lines(item, stretches) : ""))
                .accessibilityHint(stretches.count > 1 ? T("a11y.nextLines") : "")
                .accessibilityAdjustableAction { direction in go(direction == .increment ? 1 : -1, index, stretches) }
                .accessibilityIdentifier("notes")
        }
    }

    /// Etwas zu hoch: etwas kleiner. Viel zu hoch: in voller Breite, und es rollt; nur beim Mitlaufen nicht, denn da muss der laufende Takt
    /// ganz zu sehen sein.
    @ViewBuilder
    private func sheet(_ item: SheetStretch, _ m: LandscapeMeasures) -> some View {
        if place == nil, m.rolls(item, pictures[item.page]) {
            ScrollView(showsIndicators: false) { SheetStrip(picture: pictures[item.page], range: item.range, width: size.width, margin: m.margin, lead: m.lead) }
        } else {
            SheetStrip(picture: pictures[item.page], range: item.range, width: size.width, margin: m.margin, lead: m.lead, limit: m.limit)
                .overlay(alignment: .topLeading) { mark(item, m) }
        }
    }

    /// Der Strich unter dem laufenden Takt, wie im Hochformat; beim Takt vorweg grau unter dem ersten.
    @ViewBuilder
    private func mark(_ item: SheetStretch, _ m: LandscapeMeasures) -> some View {
        if let place, item.lines.contains(place.line) {
            let line = m.mark(place, item, pictures[item.page])
            Capsule().fill(isCountIn ? Stil.staff : Stil.accent).frame(width: line.width, height: line.height).offset(x: line.minX, y: line.minY)
        }
    }

    /// Auf welcher Stelle ein Takt steht.
    static func stretch(ofBar bar: Int, _ stretches: [SheetStretch], _ staves: [SheetStaves]) -> Int? {
        SheetStaves.place(ofBar: bar, in: staves).flatMap { now in stretches.firstIndex { $0.lines.contains(now.line) } }
    }

    /// Blättern geht immer, auch beim Mitlaufen; danach blättert nur noch der Spieler. Wie hochkant geht es nach der letzten Stelle wieder
    /// vorn weiter: So lässt sich ein Abschnitt wiederholen.
    private func go(_ step: Int, _ index: Int, _ stretches: [SheetStretch]) {
        guard let next = PageLine.turned(index, by: step, count: stretches.count), next != index else { return }
        withAnimation(.easeInOut(duration: reduceMotion ? 0.15 : 0.25)) {
            shown.show(next, bar: SheetStaves.firstBar(ofLine: stretches[next].lines.lowerBound, in: pictures.map(\.staves)))
            if place != nil { onTurn() }
        }
    }

    private func lines(_ item: SheetStretch, _ all: [SheetStretch]) -> String {
        let total = all.last?.lines.upperBound ?? 1
        return item.lines.count == 1 ? T("quer.line", item.lines.lowerBound, total) : T("quer.lines", item.lines.lowerBound, item.lines.upperBound, total)
    }

    // MARK: Leiste

    /// Vor dem Spielen anstelle der Taktlinie: was zu den Noten zu sagen ist, und dass „Start“ ohne Klick beginnt; der Schalter dafür steht
    /// nur hochkant. Eines verdrängt nie das andere.
    static func restingText(_ sheet: String?, isClickless: Bool) -> String? {
        let lines = [sheet, isClickless ? T("practice.noClick") : nil].compactMap { $0 }
        return lines.isEmpty ? nil : lines.joined(separator: "\n")
    }

    private var shrink: some View {
        Button(action: onClose) {
            Image(systemName: "arrow.down.right.and.arrow.up.left").font(.system(size: 17, weight: .medium)).foregroundStyle(Stil.accent)
                .rotationEffect(.degrees(90))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.leading, -12)
        .padding(.trailing, 4)
        .accessibilityLabel(T("a11y.sheet.small"))
        .accessibilityIdentifier("shrink")
        .accessibilitySortPriority(-1)
    }

    private var tempo: some View {
        VStack(spacing: 0) {
            if bar.isSilent, let clock = bar.playClock {
                // Schmaler als das Tempo, damit auch „12:34“ in die Leiste passt.
                PlayTime(clock: clock, size: small ? 38 : 46).frame(height: small ? 60 : 68)
            } else {
                Text(verbatim: "\(bar.bpm)").font(Stil.figure(small ? 60 : 72)).tracking(-1.4).foregroundStyle(Stil.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(height: small ? 60 : 68)
                    .contentTransition(reduceMotion ? .identity : .numericText())
                    .accessibilityLabel(T("a11y.bpm", bar.bpm))
            }
            if let started = recorder.recordingStarted {
                TimelineView(.periodic(from: started, by: 1)) { context in
                    let seconds = recorder.length(at: context.date)
                    HStack(spacing: 5) {
                        Circle().fill(Stil.accent).frame(width: 9, height: 9)
                        Text(verbatim: TakeRow.clock(seconds)).stil(.subheadline, .medium, Stil.accent)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("takes.running", Int(seconds)))
                }
            } else {
                Text(T(bar.isSilent ? "practice.noClick" : "metronome.unit")).stil(.subheadline, .regular, Stil.muted).lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .frame(width: small ? 104 : 128)
    }

    @ViewBuilder
    private func play(_ stretches: [SheetStretch], _ index: Int) -> some View {
        let runs = bar.isPlaying
        VStack(spacing: 0) {
            Group {
                if let message = bar.message {
                    VStack(spacing: 8) {
                        Text(message).stil(.subheadline, .medium).multilineTextAlignment(.center)
                        if roll != nil, !runs, let onMark {
                            Button(T("sheet.mark"), action: onMark).buttonStyle(PultPillStyle()).accessibilityIdentifier("markBars")
                        }
                    }
                } else if bar.isSilent {
                    Color.clear
                } else {
                    BeatLine(tallest: small ? 104 : 95)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if runs, let until = bar.until {
                Text(until).stil(.subheadline, .medium).lineLimit(1).minimumScaleFactor(0.8).accessibilityIdentifier("unsure")
            }
            if runs, place == nil, stretches.count > 1 {
                Text(T("practice.byHand")).stil(.subheadline, .regular, Stil.muted).lineLimit(1).accessibilityIdentifier("byHand")
            }
        }
        .padding(.horizontal, 24)
        VStack(spacing: 0) {
            Button(action: onPlay) { IconText(title: T(runs ? "metronome.stop" : "metronome.start"), symbol: runs ? "stop.fill" : "play.fill") }
                .buttonStyle(PultButtonStyle(isTall: !small))
                .accessibilityIdentifier("metronome")
            if let roll { MoreLines(place: roll.place).padding(.bottom, -8) }
            if stretches.count > 1 {
                Button { go(1, index, stretches) } label: {
                    HStack(spacing: 2) {
                        Text(lines(stretches[index], stretches)).font(Stil.text(.subheadline)).foregroundStyle(Stil.accent).lineLimit(1).fixedSize()
                        if index + 1 < stretches.count { Pfeil(art: .next, color: Stil.accent) }
                    }
                    .frame(height: 20)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
                .padding(.bottom, -8)
            }
        }
        .frame(width: small ? 118 : 148)
    }

    /// Rechtsbündig „Nochmal“ und „Sauber“, darüber mittig die Frage; links davon leise der Weg ohne Urteil. Sonst nichts.
    @ViewBuilder
    private var verdict: some View {
        let widths: [CGFloat] = small ? [150, 150] : [164, 164]
        Spacer(minLength: 0)
        HStack(alignment: .bottom, spacing: 16) {
            Button(action: onSkip) { Text(T("practice.skip")).lineLimit(1).fixedSize().frame(height: Stil.buttonHeight + 4) }
                .buttonStyle(PultLinkStyle(color: Stil.muted, style: small ? .subheadline : .body))
                .accessibilityIdentifier("skip")
            VStack(spacing: 12) {
                QuestionLine()
                ButtonRow(widths: widths) {
                    VerdictButton(clean: false, next: bar.verdict.again) { onVerdict(false) }
                    VerdictButton(clean: true, next: bar.verdict.clean) { onVerdict(true) }
                }
            }
            .frame(width: widths.reduce(12, +))
        }
        .padding(.bottom, 14)
    }
}

/// Maße des Querformats. Ohne Ansicht, damit sie prüfbar sind.
struct LandscapeMeasures {
    /// Innerhalb des sicheren Bereichs.
    let size: CGSize
    let insets: EdgeInsets
    let isSmall: Bool
    /// Wie weit Taktzahlen und Klammern links vor die Notenlinien ragen, als Anteil der Länge der Linien.
    var overhang: Double = 0

    /// Die Notenlinien füllen die sichere Breite; ohne Aussparung bleiben 16 Rand.
    var margin: CGFloat { max(0, 16 - min(insets.leading, insets.trailing)) }
    /// Die sichere Fläche beginnt rund 11 hinter der Kamera-Insel. Mit diesen 5 steht jedes Zeichen mindestens 16 daneben.
    static let clear: CGFloat = 5
    /// iPhones mit Insel haben links und rechts mindestens 59, die mit Aussparung höchstens 50.
    private var hasIsland: Bool { insets.leading > 54 }
    /// Linker Rand der Notenlinien. Er rückt neben der Insel ein, gleich in beiden Drehrichtungen; die rechte Kante bleibt.
    var lead: CGFloat { hasIsland ? max(16, margin, Self.clear + CGFloat(overhang) * size.width) : margin }

    static func overhang(_ pages: [SheetStaves]) -> Double {
        pages.flatMap { page -> [Double] in
            let span = max(0.1, page.right - page.left)
            return page.lines.map { (page.left - min($0.left - $0.overhang, $0.number?.left ?? 1)) / span }
        }.reduce(0, max)
    }
    var top: CGFloat { isSmall ? 8 : 12 }
    /// 24 über der unteren Bildkante, auf dem kleinen iPhone 8.
    var bottom: CGFloat { max(0, (isSmall ? 8 : 24) - insets.bottom) }
    private var gap: CGFloat { isSmall ? 8 : 12 }
    /// So flach darf die Leiste höchstens werden: Note, Strich und Zahl brauchen den Platz.
    static let leastBar: CGFloat = 132
    static let mostBar: CGFloat = 176

    /// Der Strich unter dem laufenden Takt, gemessen in der gezeigten Stelle.
    func mark(_ place: BarPlace, _ item: SheetStretch, _ picture: SheetPicture) -> CGRect {
        let layout = StripLayout(image: picture.size, staves: picture.staves, range: item.range, width: size.width, margin: margin, lead: lead, limit: limit)
        return place.mark(image: layout.image, origin: layout.origin)
    }

    /// So hoch dürfen die Noten sein.
    var limit: CGFloat { max(80, size.height - top - gap - Self.leastBar - bottom) }

    func height(_ picture: SheetPicture) -> CGFloat {
        StripLayout(image: picture.size, staves: picture.staves, range: 0...1, width: size.width, margin: margin, lead: lead).height
    }

    /// Müsste es unter vier Fünftel der Breite schrumpfen, rollt es lieber.
    func rolls(_ item: SheetStretch, _ picture: SheetPicture) -> Bool {
        CGFloat(item.range.upperBound - item.range.lowerBound) * height(picture) * 0.8 > limit
    }

    func stretches(_ pictures: [SheetPicture]) -> [SheetStretch] {
        // Fehlen zwei Zeilen zusammen nur wenige Punkte, werden sie lieber eine Spur kleiner als einzeln gezeigt.
        SheetPaging.stretches(pictures.map { SheetPaging.Page(staves: $0.staves, height: height($0)) }, limit: limit * 1.06)
    }

    /// Für alle Stellen des Stücks gleich, damit beim Blättern nichts wandert.
    func barHeight(_ stretches: [SheetStretch], _ pictures: [SheetPicture]) -> CGFloat {
        let tallest = stretches.map { CGFloat($0.range.upperBound - $0.range.lowerBound) * height(pictures[$0.page]) }.max() ?? 0
        return min(Self.mostBar, max(Self.leastBar, size.height - top - min(tallest, limit) - gap - bottom))
    }
}
