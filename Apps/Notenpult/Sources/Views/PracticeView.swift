import SwiftUI
import UIKit
import PhotoCore

/// Üben. Beim Spielen steht nur das Nötige da: die Noten groß in Reihen von wenigen Takten, Tempo, Taktlinie und „Stopp“. Danach fragt
/// die Seite „War es sauber?“; jeder Knopf nennt das Tempo, das folgt, und die Note steigt auf der Treppe. Quer: `PracticeLandscape`.
/// Beide Lagen lesen denselben Stand; Metronom, Aufnahme und Uhr liegen außerhalb der Ansicht und laufen beim Drehen weiter.
/// Beim Schließen steht die Einheit im Tagebuch, eine laufende Aufnahme ist gesichert.
struct PracticeView: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(Metronome.self) private var metronome
    @Environment(TakeRecorder.self) private var recorder
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let target: PracticeTarget

    /// Blätter über der Übe-Seite. Die Zeit läuft dabei weiter.
    private enum Tool: String, Identifiable {
        case tips, takes, tune, note
        var id: String { rawValue }
    }

    /// Wozu das ganze Blatt aufgeht.
    private enum SheetAim: String, Identifiable {
        case look, mark
        var id: String { rawValue }
    }

    @State private var sectionID: UUID?
    /// Das ganze Stück durchspielen statt eines Abschnitts: ohne Urteil, ändert keinen Übe-Stand.
    @State private var isWhole = false
    @State private var wholeBpm = Meter.defaultTarget
    @State private var clock = PracticeClock(start: Date())
    @State private var passes: [PracticePass] = []
    @State private var feedback: String?
    @State private var feedbackNumber = 0
    /// Die Rückmeldung ist noch keine vier Sekunden alt.
    @State private var isFresh = false
    @State private var note = ""
    /// Der Ausschnitt des Abschnitts oder, beim Durchspielen, alle Seiten.
    @State private var pictures: [SheetPicture] = []
    /// Sind die Zeilen nicht sicher erkannt: die ganzen Blätter, wo im ersten der Abschnitt beginnt und wohin gerollt ist.
    @State private var sheets: [PlainSheet] = []
    @State private var sheetStart = 0.0
    @State private var rollPlace = RollPlace()
    /// Zählt jedes Laden mit: Was zu spät fertig wird, gilt nicht mehr.
    @State private var loads = 0
    /// Die Seiten fürs Durchspielen werden gerade gelesen.
    @State private var isReading = false
    /// Welche Reihen, welches Blatt oder, quer, welche Stelle zu sehen ist, wenn nichts mitläuft.
    @State private var shown = NotePlace()
    @State private var tool: Tool?
    @State private var sheetAim: SheetAim?
    @State private var hasStarted = false
    /// Erst nach „Start“, „Ohne Metronom“ oder einer Aufnahme gibt es etwas zu beurteilen.
    @State private var question = CleanQuestion()
    /// Der Spieler hat beim Mitlaufen selbst geblättert: Bis „Stopp“ blättert nur noch er.
    @State private var isByHand = false
    /// Der Schalter neben dem Tempo: „Start“ beginnt dann ohne Klick. Er bleibt, solange die Seite offen ist.
    @State private var isClickOff = false
    /// Es wird ohne Metronom gespielt, bis „Stopp“.
    @State private var isSilent = false
    /// Wie lange schon ohne Metronom gespielt wird; steht mit der App still.
    @State private var playClock: PracticeClock?
    /// Wann die App nach hinten ging, während etwas klickte oder aufnahm.
    @State private var leftAt: Date?
    @State private var isDone = false
    /// Der Eintrag dieser Einheit im Tagebuch.
    @State private var entryID = UUID()
    /// Bildschirmfotos: keine Übergänge.
    @State private var isStill = false

    private var isPlaying: Bool { metronome.isRunning || isSilent }
    private var hasPlayed: Bool { question.isOpen }
    /// Den Schalter gibt es bei einem Abschnitt in normaler Schrift; bei großer steht „Ohne Metronom“ als eigener Knopf unter „Start“.
    private var startsSilent: Bool { isClickOff && !isWhole && !large }
    private var large: Bool { typeSize >= .xxLarge }
    private var small: Bool { Stil.isSmall }
    private var piece: Piece? { store.piece(target.pieceID) }
    private var section: PieceSection? {
        guard let piece else { return nil }
        return piece.section(sectionID) ?? piece.nextSection ?? piece.sections.first
    }

    private func bpm(_ section: PieceSection) -> Int { isWhole ? wholeBpm : section.state.currentBpm }
    /// Die Durchgänge dieses Abschnitts in dieser Einheit.
    private var mine: [PracticePass] { passes.filter { $0.sectionID == section?.id } }

    var body: some View {
        GeometryReader { geo in
            let wide = geo.size.width > geo.size.height
            Group {
                if let piece, let section {
                    if wide, !pictures.isEmpty {
                        landscape(piece, section, geo)
                    } else if isPlaying {
                        playing(piece, section, geo.size).dynamicTypeSize(large ? min(typeSize, .accessibility2) : .large)
                    } else if large {
                        largePortrait(piece, section, geo.size)
                    } else if isWhole {
                        wholePortrait(piece, section, geo.size).dynamicTypeSize(.large)
                    } else {
                        portrait(piece, section, geo.size).dynamicTypeSize(.large)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 24) {
                        head(nil)
                        Text(T("practice.missing")).stil(.body, .regular, Stil.muted).pultMargins()
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            .persistentSystemOverlays(wide ? .hidden : .automatic)
            .onChange(of: wide) { _, _ in
                shown.turn()
                if let section { UIAccessibility.post(notification: .screenChanged, argument: T("a11y.bpm", bpm(section))) }
            }
        }
        .ignoresSafeArea(.keyboard)
        .pultBackground()
        .fullScreenCover(item: $sheetAim, onDismiss: { Drehung.open(turns) }) { aim in
            if let piece { SheetViewer(pieceID: piece.id, sectionID: isWhole ? nil : section?.id, marksAtOnce: aim == .mark) }
        }
        .sheet(item: $tool) { toolSheet($0) }
        .onAppear(perform: start)
        .onChange(of: turns) { _, now in Drehung.open(now) }
        // Lage im Foto geändert: Ausschnitt neu schneiden.
        .onChange(of: section?.area) { _, _ in if !isWhole { loadPictures() } }
        .onChange(of: piece?.photoFiles) { _, _ in loadPictures() }
        // Wer nur aufnimmt, hat auch gespielt.
        .onChange(of: recorder.status) { old, new in
            guard old == .recording, new != .recording, !isWhole else { return }
            question.open()
        }
        .onChange(of: phase) { _, new in
            if new == .background { goBack() }
            if new == .active { comeBack() }
        }
        .task(id: feedbackNumber) { await fade() }
    }

    /// Quer geht nur mit Noten und ohne Blatt darüber.
    private var turns: Bool { !pictures.isEmpty && tool == nil && !isDone }

    private func goBack() {
        let now = Date()
        if metronome.isRunning || recorder.status == .recording { leftAt = now } else {
            clock.pause(at: now)
            playClock?.pause(at: now)
        }
        // Beendet iOS die App im Hintergrund, stehen Zeit und Notiz schon im Tagebuch.
        if !isDone { writeDiary() }
    }

    /// Endete der Ton im Hintergrund durch einen Anruf, zählt die Zeit am Pult nur bis dahin.
    private func comeBack() {
        let silent = !metronome.isRunning && recorder.status != .recording
        let ends = [leftAt, metronome.stoppedAt, recorder.stoppedAt].compactMap { $0 }
        let now = Date(), end = silent && leftAt != nil ? ends.max() : nil
        clock.comeBack(at: now, silentSince: end)
        playClock?.comeBack(at: now, silentSince: end)
        leftAt = nil
    }

    // MARK: Noten

    /// Die Bilder in Reihen von wenigen Takten, auf Seiten verteilt.
    private func notePages(_ width: CGFloat, limit: CGFloat, resting: CGFloat? = nil, keepsBars: Bool = true) -> NotePages {
        NotePages(pictures.map { ($0.staves, $0.size) }, width: width, limit: limit, resting: resting, keepsBars: keepsBars)
    }

    /// Dieselben Reihen vor dem Start und beim Spielen: gleich groß und gleich weit auseinander. Beim Start kommen unten nur welche dazu.
    private func steadyRows(_ width: CGFloat, rest: CGFloat, play: CGFloat) -> (rest: NotePages, play: NotePages, gap: CGFloat) {
        let below: CGFloat = shownText.map { noteHeight(width, $0) } ?? 0
        let still = notePages(width, limit: rest - below), live = notePages(width, limit: play, resting: rest - below)
        return (still, live, min(still.gap(limit: rest - below), live.gap(limit: play)))
    }

    /// Alle Notenzeilen sicher erkannt. Sonst ist das ganze Foto zu sehen, und die Seite sagt es.
    private var isSure: Bool { !pictures.isEmpty && pictures.allSatisfy(\.staves.isSure) }

    /// So viele Takte laufen mit; `nil` = der Spieler blättert selbst (`SheetStaves.barsToFollow`).
    private func barsToFollow(_ piece: Piece, _ section: PieceSection) -> Int? {
        SheetStaves.barsToFollow(pictures.map(\.staves), expected: isWhole ? piece.totalBars : section.bars, isStraight: piece.isStraight(in: isWhole ? nil : section))
    }

    private func position(_ clicked: Int?, _ bars: Int?) -> PlayPosition? {
        PlayPosition.following(clicked, bars: bars, repeats: !isWhole, isByHand: isByHand)
    }

    /// Ungeteilt: das ganze Blatt oder der ganze Ausschnitt, höchstens so hoch wie `limit`.
    private func notes(_ picture: SheetPicture, _ width: CGFloat, limit: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) { SheetStrip(picture: picture, range: SheetPaging.whole(picture.staves), width: width, limit: limit) }
            .buttonStyle(.plain)
            .accessibilityLabel(T("a11y.sheet.large"))
            .accessibilityIdentifier("notes")
    }

    /// Im Stehen: ein Tipp zeigt die Noten quer, ein Wisch die nächsten Takte. `gap`: fester Abstand der Reihen.
    @ViewBuilder
    private func restingNotes(_ width: CGFloat, limit: CGFloat, gap: CGFloat? = nil) -> some View {
        if isSure {
            // Im Rollenden der größten Schrift ist wenig Platz; dort blättert man lieber, als dass die Noten winzig werden.
            let text = shownText, below: CGFloat = large ? 0 : text.map { noteHeight(width, $0) } ?? 0, room: CGFloat = limit - below
            VStack(spacing: 0) {
                NoteRowsView(pictures: pictures, pages: notePages(width, limit: room, keepsBars: !large), width: width, limit: room, position: nil, gap: gap, place: $shown,
                             onTap: { Drehung.turn(landscape: true) })
                if let text { sheetNote(width, text) }
            }
        } else if !sheets.isEmpty {
            VStack(spacing: 0) {
                roll(width, limit - linesHeight - markHeight)
                linesRow
                if !isWhole { markButton.frame(maxWidth: .infinity, alignment: .leading).pultMargins() }
            }
        } else if isReading {
            ProgressView().tint(Stil.accent).frame(maxWidth: .infinity).frame(height: max(80, limit))
        }
    }

    private func sheetRoll(resting: CGFloat? = nil) -> SheetRoll { SheetRoll(sheets: sheets, start: sheetStart, place: rollPlace, resting: resting) }

    /// Das ganze Blatt: in voller Breite, rollend, mit zwei Fingern zu vergrößern. Beim Start bleibt derselbe Ausschnitt stehen.
    private func roll(_ width: CGFloat, _ height: CGFloat, resting: CGFloat? = nil) -> some View {
        var roll = sheetRoll(resting: resting ?? height)
        // Nie höher als alle Blätter zusammen, und lieber etwas niedriger als mit einer halben Notenzeile: Dann steht der Satz gleich darunter.
        let room: CGFloat = max(80, min(height, roll.height(width))), end = roll.end(width, height: room)
        roll.endsInGap = end != nil
        return roll.frame(height: end ?? room)
    }

    /// Nicht erkannte Zeilen: Bis wohin gespielt wird. Das ganze Stück hat kein Ende zu nennen, dort steht, was los ist.
    private var untilText: String { isWhole ? T("sheet.unsure") : section.map { T("practice.until", $0.toBar) } ?? "" }

    private var linesHeight: CGFloat { large ? 88 : 36 }
    private var markHeight: CGFloat { isWhole ? 0 : large ? 60 : 44 }
    /// So hoch dürfen die ganzen Blätter bei größter Schrift werden, samt dem, was darunter steht.
    private static let largeSheet: CGFloat = 404

    /// Unter den ganzen Blättern, vor dem Spielen und dabei an derselben Stelle: bis wohin gespielt wird, und dass es weitergeht.
    private var linesRow: some View {
        let row = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return row {
            Text(untilText).stil(.subheadline, .medium).lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityLabel(isWhole ? untilText : T("sheet.unsure") + " " + untilText)
                .accessibilityIdentifier("unsure")
                .frame(height: large ? 44 : nil)
            if !large { Spacer(minLength: 0) }
            MoreLines(place: rollPlace)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: linesHeight)
        .pultMargins()
    }

    private var markButton: some View {
        Button(T("sheet.mark")) { sheetAim = .mark }.buttonStyle(PultPillStyle()).accessibilityIdentifier("markBars")
    }

    /// Stehen andere Takte da, als der Abschnitt hat, sagt es die Seite.
    private var shownText: String? { isWhole ? nil : section?.shownText }

    /// Passen Satz und „Takte markieren“ nebeneinander?
    private func noteFits(_ width: CGFloat, _ text: String) -> Bool {
        guard !large, !isWhole else { return false }
        return TextFit.width(text, 15, weight: .regular) + 12 + TextFit.width(T("sheet.mark"), 15) + 2 * PultPillStyle.inset <= width - 2 * Stil.margin
    }

    private func noteHeight(_ width: CGFloat, _ text: String) -> CGFloat { noteFits(width, text) ? 52 : 84 }

    /// Ehrlich sagen, dass andere Takte zu sehen sind, und rechts daneben den Ausweg zeigen.
    private func sheetNote(_ width: CGFloat, _ text: String) -> some View {
        let fits = noteFits(width, text)
        let row = fits ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
        return row {
            Text(text).stil(.subheadline, .regular, Stil.muted).multilineTextAlignment(.leading).accessibilityIdentifier("shows")
            if fits { Spacer(minLength: 0) }
            markButton
        }
        .padding(.top, fits ? 8 : 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pultMargins()
    }

    // MARK: Hochformat, beim Spielen

    /// Nur das Nötige: was gespielt wird, die Noten groß, Tempo mit Taktlinie und „Stopp“. Die Frage kommt erst danach. Titel und Noten
    /// bleiben beim Start, wo sie waren; was unten frei wird, bekommen weitere Reihen und die Taktlinie.
    private func playing(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        let m = PracticeMeasures(height: size.height, isSmall: small), isSteady = !large && !pictures.isEmpty
        let title = titleHeight(piece, section, size.width)
        let top: CGFloat = isSteady ? m.top(isWhole: isWhole) : 8, air: CGFloat = m.playAir, button: CGFloat = large ? 60 : Stil.buttonHeight + 4
        // Der Sprung der Note gehört zur Taktlinie: Ihr Rahmen reicht bis knapp unter die Noten, und darüber hinaus kommt sie nie.
        let over: CGFloat = m.over
        // Ohne Metronom steht dort die laufende Zeit, gleich hoch: So springen die Noten zwischen beidem nicht.
        let least: CGFloat = large ? air - over + 112 : m.beats
        let limit: CGFloat = isSteady ? m.playing(title: title, isWhole: isWhole) : size.height - 44 - top - over - least - air - button - 14
        let resting: CGFloat = (large ? Self.largeSheet : m.limit(title: title)) - linesHeight - markHeight
        let bars = barsToFollow(piece, section)
        // Ganz durchspielen, ohne dass die Noten mitlaufen: Dann bleibt das Blatt ganz, so muss niemand mitten im Stück tippen.
        let hasRows = isSure && (!isWhole || bars != nil)
        let steady = hasRows && isSteady && !isWhole ? steadyRows(size.width, rest: m.limit(title: title), play: limit) : nil
        let pages: NotePages? = hasRows ? steady?.play ?? notePages(size.width, limit: limit) : nil
        let beats: CGFloat = steady.map { m.beatsHeight(free: limit - $0.play.height(gap: $0.gap)) } ?? least
        return BarWatch { clicked in
            let place = position(clicked, bars)
            VStack(spacing: 0) {
                if isSteady { steadyHead(piece, section, size.width, isCountIn: place == .countIn) } else { playingHead(piece, section, isCountIn: place == .countIn) }
                if pictures.isEmpty {
                    playingWithoutNotes(piece, section, size).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    playingNotes(pages, size.width, limit: limit, resting: resting, gap: steady?.gap, place: place).padding(.top, top)
                    Spacer(minLength: 0)
                    playingBeats(steady == nil ? 0 : beats).frame(maxWidth: .infinity, minHeight: beats, maxHeight: large ? 158 : max(136, beats), alignment: .bottomLeading).pultMargins().padding(.top, over)
                }
                ButtonRow() {
                    if recorder.recordingStarted != nil { recordButton(piece, section) }
                    stopButton
                }
                .pultLargeLabel()
                .pultMargins()
                .padding(.top, air)
                .padding(.bottom, 14)
            }
        }
    }

    /// Kopf und Titel genau wie vor dem Start; nur Übezeit, „Fertig“, Pfeil und „Vergrößern“ sind weg.
    private func steadyHead(_ piece: Piece, _ section: PieceSection, _ width: CGFloat, isCountIn: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                if isCountIn { countInText }
            }
            .frame(height: 44)
            titleText(title(piece, section), twoLines: isTwoLines(piece, section, width), hasMenu: false)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, Stil.underHead)
        }
        .pultMargins()
    }

    private var countInText: some View {
        Text(T("practice.countIn")).font(Stil.text(.subheadline)).foregroundStyle(Stil.accent).lineLimit(1).fixedSize().accessibilityIdentifier("countIn")
    }

    private func playingHead(_ piece: Piece, _ section: PieceSection, isCountIn: Bool) -> some View {
        HStack(spacing: 12) {
            // Bei größter Schrift ist nur für eines Platz.
            if !large || !isCountIn {
                Text(large ? (isWhole ? piece.allBarsText : section.barsText) : title(piece, section)).font(Stil.text(.body, weight: .medium)).foregroundStyle(Stil.ink)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 0)
            if isCountIn {
                countInText
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(height: 44)
        .pultMargins()
    }

    @ViewBuilder
    private func playingNotes(_ pages: NotePages?, _ width: CGFloat, limit: CGFloat, resting: CGFloat, gap: CGFloat?, place: PlayPosition?) -> some View {
        if let pages {
            NoteRowsView(pictures: pictures, pages: pages, width: width, limit: limit, position: place, isByHand: place == nil, isPlaying: true, gap: gap, place: $shown, onTurn: { isByHand = true })
        } else if !isSure {
            VStack(spacing: 0) {
                roll(width, limit - linesHeight, resting: resting)
                linesRow
            }
        } else if !pictures.isEmpty {
            let count = pictures.count
            VStack(spacing: 0) {
                notes(pictures[sheetPage], width, limit: count > 1 ? limit - NotePages.footer : limit) { turnPage(1) }
                    .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { if let step = $0.turn { turnPage(step) } })
                if count > 1 { PageLine(index: sheetPage, count: count, isByHand: true) }
            }
        }
    }

    /// Ohne Noten: die Zahl groß an derselben Stelle wie vor dem Spielen, darunter die Taktlinie über die ganze Breite; ohne Metronom die
    /// laufende Zeit und die Treppe.
    private func playingWithoutNotes(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        let number: CGFloat = large ? 72 : 112
        // Kopf 44 wie vor dem Spielen; der Titel darunter fehlt hier.
        let above: CGFloat = large ? 16 : Stil.underHead + titleHeight(piece, section, size.width) + (small ? 14 : 31)
        return VStack(spacing: 0) {
            Group {
                if isSilent, let playClock { PlayTime(clock: playClock, size: number) } else { figure(metronome.bpm, number) }
            }
            .frame(height: number)
            .padding(.top, above)
            Text(T(isSilent ? "practice.noClick" : "metronome.unit")).stil(.subheadline, .regular, Stil.muted).frame(minHeight: 22, alignment: .bottom)
            if isSilent {
                LadderStaff(ladder: piece.ladder(for: section), state: section.state, noteHeight: small ? 46 : 52, showsLabels: !large)
                    .frame(maxHeight: .infinity)
                    .padding(.top, 12)
            } else {
                BeatLine(digits: large ? 24 : 20, tallest: 180).frame(maxHeight: .infinity).padding(.top, 12).padding(.bottom, small || large ? 16 : 44)
            }
        }
        .pultMargins()
    }

    /// Links das Tempo, daneben die Note, die mit dem Klick hüpft. Ohne Metronom an derselben Stelle die laufende Zeit.
    /// `height`: Platz dafür, wenn er feststeht; sonst 0.
    @ViewBuilder
    private func playingBeats(_ height: CGFloat) -> some View {
        let number: CGFloat = small ? 48 : 56
        if isSilent {
            VStack(alignment: .leading, spacing: 0) {
                let time: CGFloat = max(number, min(112, height - 30))
                if let playClock { PlayTime(clock: playClock, size: time).frame(height: time) }
                Text(T("practice.noClick")).stil(.subheadline, .regular, Stil.muted).lineLimit(1)
            }
        } else {
            HStack(alignment: .bottom, spacing: 24) {
                VStack(alignment: .leading, spacing: 0) {
                    figure(metronome.bpm, number).frame(height: number)
                    if !large { Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted).lineLimit(1) }
                }
                .fixedSize()
                BeatLine(thickness: 4, digits: large ? 24 : 15, tallest: height > 136 ? 150 : 96, air: large ? 40 : 28)
            }
        }
    }

    private var stopButton: some View {
        Button(action: play) { IconText(title: T("metronome.stop"), symbol: "stop.fill") }
            .buttonStyle(PultButtonStyle(isTall: !large))
            .accessibilityIdentifier("metronome")
    }

    // MARK: Hochformat, ein Abschnitt

    private func portrait(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        let hasNotes = !pictures.isEmpty
        let m = PracticeMeasures(height: size.height, isSmall: small)
        let limit: CGFloat = m.limit(title: titleHeight(piece, section, size.width))
        return VStack(spacing: 0) {
            head(hasPlayed ? lastTry(section) : feedback)
            titleRow(piece, section, size.width).padding(.top, Stil.underHead)
            if hasNotes {
                restingNotes(size.width, limit: limit, gap: isSure ? steadyRows(size.width, rest: limit, play: m.playing(title: titleHeight(piece, section, size.width), isWhole: false)).gap : nil)
                    .padding(.top, m.top)
                Spacer(minLength: 0)
                tempoRow(piece, section).pultMargins().padding(.top, m.air)
                if hasProblem, !hasPlayed {
                    // Ein Hinweis zu Ton oder Mikrofon steht kurz anstelle der Treppe: So springt nichts.
                    problem.frame(maxWidth: .infinity).frame(height: m.stairs).pultMargins()
                } else {
                    LadderStaff(ladder: piece.ladder(for: section), state: section.state, noteHeight: PracticeMeasures.note).frame(height: m.stairs).pultMargins()
                }
            } else {
                tempo(piece, section, number: 112).padding(.top, small ? 14 : 31)
                Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted).frame(height: 22, alignment: .bottom)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .bottomTrailing) { if !hasPlayed { clickSwitch } }
                    .pultMargins()
                LadderStaff(ladder: piece.ladder(for: section), state: section.state, noteHeight: small ? 46 : 52)
                    .frame(maxHeight: .infinity)
                    .padding(.top, 4)
                    .pultMargins()
                if hasProblem, !hasPlayed {
                    problem.pultMargins().padding(.top, 12)
                } else if !hasPlayed, mine.isEmpty {
                    intro.pultMargins().padding(.top, 12)
                }
            }
            Group {
                if hasPlayed { verdict(piece, section) } else { ready(piece, section) }
            }
            .frame(height: m.block, alignment: .bottom)
            .padding(.top, PracticeMeasures.gap)
        }
    }

    /// Tempo in einer Zeile: langsamer, Zahl, schneller und rechts der Schalter für das Metronom.
    private func tempoRow(_ piece: Piece, _ section: PieceSection) -> some View {
        HStack(spacing: 8) {
            // Solange die Frage offen ist, gilt sie dem gespielten Tempo.
            if !hasPlayed { stepper(-1, piece, section) }
            figure(bpm(section), PracticeMeasures.figure).frame(minWidth: hasPlayed ? nil : 78)
            if !hasPlayed { stepper(1, piece, section) }
            // Auf sehr schmalen iPhones ist dafür kein Platz; der Vorlesetext der Zahl nennt die Einheit immer.
            ViewThatFits(in: .horizontal) {
                Text(T("metronome.unit")).stil(.footnote, .regular, Stil.muted).lineLimit(1)
                Color.clear.frame(width: 0, height: 1)
            }
            .layoutPriority(1)
            Spacer(minLength: hasPlayed ? 0 : 44)
        }
        .overlay(alignment: .trailing) { if !hasPlayed { clickSwitch } }
        .frame(height: PracticeMeasures.row)
    }

    private var intro: some View {
        Text(T("practice.intro")).stil(.subheadline, .regular, Stil.muted)
            .multilineTextAlignment(.center)
            .accessibilityIdentifier("practiceLine")
    }

    /// Vor dem Spielen: aufnehmen oder starten; darunter die Werkzeuge.
    private func ready(_ piece: Piece, _ section: PieceSection) -> some View {
        VStack(spacing: 0) {
            playButtons(piece, section).pultMargins().padding(.bottom, 16)
            toolBar(piece, section)
        }
    }

    /// Nach dem Spielen: die Frage, genau zwei Antworten und ein stiller Ausweg. Läuft noch eine Aufnahme, steht dort, wie sie endet.
    private func verdict(_ piece: Piece, _ section: PieceSection) -> some View {
        VStack(spacing: 0) {
            if hasProblem { problem } else { QuestionLine() }
            ButtonRow() { verdictButtons(piece, section) }.padding(.top, small ? 8 : 12)
            if recorder.recordingStarted != nil { recordLink } else { skipLink }
        }
        .pultMargins()
    }

    /// Zurück, ohne zu urteilen: Der Übe-Stand bleibt, wie er war.
    private var skipLink: some View {
        Button(T("practice.skip"), action: skip).buttonStyle(PultLinkStyle(color: Stil.muted)).accessibilityIdentifier("skip")
    }

    private func skip() {
        question.close()
        recorder.clearProblem()
    }

    /// Beendet die laufende Aufnahme, als Textknopf.
    @ViewBuilder
    private var recordLink: some View {
        if let started = recorder.recordingStarted {
            Button { recorder.stopRecording() } label: { recordingLabel(started, room: .infinity) }
                .buttonStyle(.pultLink)
                .accessibilityIdentifier("record")
        }
    }

    // MARK: Hochformat, ganz durchspielen

    /// Vor dem Spielen das ganze Blatt auf einen Blick, ohne Rollen. Die fertige Treppe sagt hier nichts mehr; die Taktlinie steht
    /// klein neben dem Tempo. Mehrere Seiten: weiter mit einem Tipp oder einem Wisch.
    private func wholePortrait(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        let row: CGFloat = small ? 62 : 74
        let above: CGFloat = 44 + Stil.underHead + 34 + (small ? 8 : 12)
        let below: CGFloat = (small ? 8 : 12) + row + (small ? 8 : 14) + Stil.buttonHeight + (small ? 12 : 16) + (small ? 60 : 66)
        let dots: CGFloat = pictures.count > 1 ? 22 : 0
        return VStack(spacing: 0) {
            head(nil)
            titleRow(piece, section, size.width).padding(.top, Stil.underHead)
            if !isSure {
                restingNotes(size.width, limit: size.height - above - below).padding(.top, small ? 8 : 12)
            } else if !pictures.isEmpty {
                notes(pictures[sheetPage], size.width, limit: size.height - above - below - dots) {
                    if pictures.count > 1 { turnPage(1) } else { Drehung.turn(landscape: true) }
                }
                .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { if let step = $0.turn { turnPage(step) } })
                .padding(.top, small ? 8 : 12)
                if pictures.count > 1 {
                    Text(T("sheet.page.number", sheetPage + 1, pictures.count)).stil(.subheadline, .regular, Stil.muted).frame(height: 22, alignment: .bottom)
                }
            }
            Spacer(minLength: 0)
            HStack(alignment: .top, spacing: 24) {
                VStack(spacing: 0) {
                    HStack(spacing: 4) {
                        stepper(-1, piece, section)
                        figure(bpm(section), small ? 44 : 52).frame(width: 100, height: small ? 44 : 52)
                        stepper(1, piece, section)
                    }
                    Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted)
                }
                BeatLine(thickness: 4, digits: 15, tallest: 46, air: 28, hops: false)
            }
            .frame(height: row)
            .pultMargins()
            problem.pultMargins()
            playButtons(piece, section).pultMargins().padding(.top, small ? 8 : 14).padding(.bottom, small ? 12 : 16)
            toolBar(piece, section)
        }
    }

    /// Welches Blatt zu sehen ist, wenn sie ganz dastehen.
    private var sheetPage: Int { shown.index(count: pictures.count) { SheetStaves.place(ofBar: $0, in: pictures.map(\.staves))?.page } }

    private func turnPage(_ step: Int) {
        guard let next = PageLine.turned(sheetPage, by: step, count: pictures.count) else { return }
        let before = pictures.prefix(next).reduce(0) { $0 + $1.staves.lines.count }
        shown.show(next, bar: SheetStaves.firstBar(ofLine: before + 1, in: pictures.map(\.staves)))
    }

    // MARK: Querformat

    private func landscape(_ piece: Piece, _ section: PieceSection, _ geo: GeometryProxy) -> some View {
        let state = PracticeLandscape.Bar(
            bpm: bpm(section), isPlaying: isPlaying, isSilent: isSilent, asksVerdict: hasPlayed && !isPlaying,
            verdict: VerdictText(piece.ladder(for: section), section.state), message: landscapeMessage,
            until: isSure ? nil : untilText, playClock: playClock
        )
        let bars = barsToFollow(piece, section)
        let onMark: (() -> Void)? = isSure || isWhole ? nil : { sheetAim = .mark }
        return BarWatch { clicked in
            let now = position(clicked, bars)
            PracticeLandscape(pictures: pictures, roll: isSure ? nil : sheetRoll(), bar: state,
                              place: now.flatMap { SheetStaves.place(ofBar: $0.bar, in: pictures.map(\.staves)) }, isCountIn: now == .countIn,
                              shown: $shown, size: geo.size, insets: geo.safeAreaInsets,
                              onPlay: play, onVerdict: { mark(clean: $0) }, onSkip: skip, onTurn: { isByHand = true },
                              onMark: onMark, onClose: { Drehung.turn(landscape: false) })
        }
        .dynamicTypeSize(.large)
    }

    private var landscapeMessage: String? {
        if metronome.hasFailed { return T("metronome.failed") }
        if isPlaying || hasPlayed { return nil }
        if isFresh, let feedback { return TextFit.oneLine(feedback, 17, width: 300) }
        return PracticeLandscape.restingText(isSure ? shownText : untilText, isClickless: startsSilent)
    }

    // MARK: Größte Schrift

    /// Oben Rollendes, unten fest die Handlung: vor dem Spielen „Start“, danach die Frage mit ihren zwei Antworten und sonst nichts.
    private func largePortrait(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        VStack(spacing: 0) {
            head(nil)
            ScrollView {
                VStack(spacing: 0) {
                    titleRow(piece, section, size.width)
                    if isReading || (!pictures.isEmpty && !isSure) {
                        restingNotes(size.width, limit: Self.largeSheet).padding(.top, 12)
                    } else if isWhole, !pictures.isEmpty {
                        notes(pictures[sheetPage], size.width, limit: size.height * 0.6) { if pictures.count > 1 { turnPage(1) } else { Drehung.turn(landscape: true) } }
                            .padding(.top, 12)
                    } else if !isWhole, !pictures.isEmpty {
                        restingNotes(size.width, limit: 230).padding(.top, 12)
                    }
                    VStack(spacing: 0) {
                        tempo(piece, section, number: 72)
                        Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted)
                    }
                    .padding(.top, 24)
                    // Im Urteil nicht: Dort bliebe von ihr nur ein Rest über der Linie, und die Knöpfe nennen das nächste Tempo.
                    if !isWhole, !hasPlayed {
                        LadderStaff(ladder: piece.ladder(for: section), state: section.state, showsLabels: false).frame(height: 56).pultMargins().padding(.top, 12)
                    }
                    if hasProblem { problem.pultMargins().padding(.top, 12) }
                    if let news = hasPlayed ? lastTry(section) : feedback { Text(news).stil(.subheadline, .medium).multilineTextAlignment(.center).pultMargins().padding(.top, 12) }
                    // Solange die Frage offen ist, steht hier nichts, was von ihr ablenkt; nur eine laufende Aufnahme lässt sich beenden.
                    if !hasPlayed || recorder.recordingStarted != nil { recordButton(piece, section).pultLargeLabel().pultMargins().padding(.top, 24) }
                    if !hasPlayed { toolRows(piece, section).pultMargins().padding(.top, 24) }
                }
                .padding(.bottom, 16)
            }
            largeFooter(piece, section)
        }
    }

    private func largeFooter(_ piece: Piece, _ section: PieceSection) -> some View {
        VStack(spacing: 8) {
            if hasPlayed {
                Text(T("practice.question")).stil(.body, .medium).accessibilityIdentifier("practiceLine")
                verdictButtons(piece, section)
                skipLink
            } else {
                startButton
                if !isWhole { withoutClick }
            }
        }
        .pultLargeLabel()
        .pultMargins()
        .padding(.top, 8)
        .padding(.bottom, 4)
        .pultFooter()
    }

    private func toolRows(_ piece: Piece, _ section: PieceSection) -> some View {
        VStack(spacing: 0) {
            ForEach(tools(piece, section)) { entry in
                Button(action: entry.action) {
                    HStack {
                        Text(entry.label).stil().multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        Pfeil(art: .next)
                    }
                    .frame(minHeight: 64)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Kopf und Titel

    /// Links die Zeit am Pult; nach dem Urteil, wie es weitergeht.
    private func head(_ news: String?) -> some View {
        HStack(spacing: 12) {
            if let news {
                // Zwei Zeilen haben Platz; was länger ist, sagt sein erster Satz.
                Text(TextFit.oneLine(news, 15, width: 460)).font(Stil.text(.subheadline, weight: .medium)).foregroundStyle(Stil.ink).lineLimit(2).accessibilityIdentifier("practiceLine")
            } else {
                TimelineView(.periodic(from: .now, by: 20)) { context in
                    Text(T("practice.elapsed", clock.minutes(at: context.date))).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted).lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            Button {
                finish()
                dismiss()
            } label: {
                Text(T("practice.finish")).font(Stil.text(.body, weight: .medium)).foregroundStyle(Stil.accent)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("finish")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(height: 44)
        .pultMargins()
    }

    private func title(_ piece: Piece, _ section: PieceSection) -> String { isWhole ? piece.allBarsText : section.title }

    /// Passt der Titel neben „Vergrößern“ in eine Zeile? Sonst Name oben, Takte darunter, je 22.
    private func isTwoLines(_ piece: Piece, _ section: PieceSection, _ width: CGFloat) -> Bool {
        let text = title(piece, section)
        guard SectionName.parts(text) != nil else { return false }
        // Laufweite −0,28 je Zeichen, dazu 22 für den Pfeil und 2 Luft.
        let needed = TextFit.width(text, 28) - 0.28 * CGFloat(text.count) + 24
        return large || needed > width - 2 * Stil.margin - enlargeRoom
    }

    /// Platz für „Vergrößern“ rechts in der Zeile; die Tippfläche ist mit 44 größer.
    private var enlargeRoom: CGFloat { pictures.isEmpty ? 0 : large ? 34 : 26 }

    private func titleHeight(_ piece: Piece, _ section: PieceSection, _ width: CGFloat) -> CGFloat { isTwoLines(piece, section, width) ? 56 : 34 }

    private func titleRow(_ piece: Piece, _ section: PieceSection, _ width: CGFloat) -> some View {
        // Der Knopf liegt auf der Zeile mit den Takten: Ein langer Name darüber behält die volle Breite.
        sectionMenu(piece, section, twoLines: isTwoLines(piece, section, width))
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottomTrailing) {
            if !pictures.isEmpty {
                Button { Drehung.turn(landscape: true) } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size: large ? 22 : 16, weight: .medium)).foregroundStyle(Stil.accent)
                        .rotationEffect(.degrees(90))
                        .frame(width: 44, height: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.vertical, -6)
                .accessibilityLabel(T("a11y.sheet.large"))
                .accessibilityIdentifier("enlarge")
            }
        }
        .pultMargins()
    }

    /// Name und Takte; bei mehreren Abschnitten ein Menü zum Wechseln.
    @ViewBuilder
    private func sectionMenu(_ piece: Piece, _ section: PieceSection, twoLines: Bool) -> some View {
        // Wer das ganze Stück schon einmal aufgenommen hat, kommt auch von einem Abschnitt aus dorthin zurück.
        let offersWhole = target.isWhole || !store.wholeTakes(pieceID: piece.id).isEmpty
        if piece.sections.count > 1 || offersWhole {
            Menu {
                if offersWhole { choice(piece.allBarsText, isOn: isWhole) { show(nil) } }
                ForEach(piece.sections) { other in
                    choice(other.title, isOn: !isWhole && other.id == section.id) { show(other.id) }
                }
            } label: { titleText(title(piece, section), twoLines: twoLines, hasMenu: true) }
                .accessibilityIdentifier("sectionMenu")
        } else {
            titleText(title(piece, section), twoLines: twoLines, hasMenu: false)
        }
    }

    private func choice(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            if isOn { Label(title, systemImage: "checkmark") } else { Text(title) }
        }
    }

    @ViewBuilder
    private func titleText(_ text: String, twoLines: Bool, hasMenu: Bool) -> some View {
        if twoLines, let parts = SectionName.parts(text) {
            VStack(alignment: .leading, spacing: 0) {
                Text(parts.name).stil(.title2, .medium).lineLimit(1)
                HStack(spacing: 6) {
                    Text(parts.bars).stil(.title2, .medium).lineLimit(1)
                    if hasMenu { Pfeil(art: .menu) }
                }
                .padding(.trailing, enlargeRoom)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
            .accessibilityAddTraits(.isHeader)
        } else {
            HStack(spacing: 6) {
                PultTitle(text).lineLimit(1)
                if hasMenu { Pfeil(art: .menu) }
            }
            .padding(.trailing, enlargeRoom)
            .contentShape(Rectangle().inset(by: -5))
        }
    }

    // MARK: Tempo

    private func figure(_ value: Int, _ size: CGFloat) -> some View {
        Text(verbatim: "\(value)")
            .font(Stil.figure(size))
            .tracking(-0.02 * size)
            .foregroundStyle(Stil.ink)
            .lineLimit(1)
            .fixedSize()
            .contentTransition(reduceMotion ? .identity : .numericText())
            .accessibilityLabel(T("a11y.bpm", value))
    }

    private func stepper(_ step: Int, _ piece: Piece, _ section: PieceSection, size: CGFloat = 44) -> some View {
        RoundButton(symbol: step < 0 ? "minus" : "plus", label: T(step < 0 ? "a11y.slower" : "a11y.faster"), size: size) { change(step, piece, section) }
    }

    /// Die eine große Zahl zwischen langsamer und schneller.
    private func tempo(_ piece: Piece, _ section: PieceSection, number: CGFloat) -> some View {
        let round: CGFloat = large ? 52 : 44
        return HStack(spacing: 8) {
            // Solange die Frage offen ist, gilt sie dem gespielten Tempo.
            if !hasPlayed { stepper(-1, piece, section, size: round) }
            figure(bpm(section), number).frame(minWidth: number * 1.75)
            if !hasPlayed { stepper(1, piece, section, size: round) }
        }
        .frame(height: max(number, round))
    }

    // MARK: Knöpfe

    /// Nur ein breiter Knopf: „Start“. „Aufnehmen“ steht rund daneben; läuft eine Aufnahme, braucht ihre Zeit den halben Platz.
    @ViewBuilder
    private func playButtons(_ piece: Piece, _ section: PieceSection) -> some View {
        if recorder.recordingStarted != nil {
            ButtonRow() {
                recordButton(piece, section)
                startButton
            }
        } else {
            HStack(spacing: 12) {
                RoundButton(symbol: "mic", label: T("practice.record"), size: Stil.buttonHeight, symbolSize: 22) { record(piece, section) }.accessibilityIdentifier("record")
                startButton
            }
        }
    }

    /// Metronom an oder aus; es gilt ab dem nächsten „Start“.
    private var clickSwitch: some View {
        Button {
            isClickOff.toggle()
            Haptics.tick()
        } label: {
            // An und aus trennen Zeichen, Farbe und Fläche: auch in Graustufen zu unterscheiden.
            MetronomeIcon(isOff: isClickOff).foregroundStyle(isClickOff ? Stil.muted : Stil.accent)
                .frame(width: 44, height: 44)
                .background(isClickOff ? Stil.paperShade : Stil.tint, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("tool.metronome"))
        .accessibilityValue(T(isClickOff ? "click.off" : "click.on"))
        .accessibilityIdentifier("clickSwitch")
    }

    private var startButton: some View {
        Button(action: play) { IconText(title: T("metronome.start"), symbol: "play.fill") }
            .buttonStyle(.pult)
            .accessibilityIdentifier("metronome")
    }

    @ViewBuilder
    private func recordButton(_ piece: Piece, _ section: PieceSection) -> some View {
        if let started = recorder.recordingStarted {
            Button { recorder.stopRecording() } label: { recordingLabel(started, room: RecordLabel.half(UIScreen.main.bounds.width)) }
            .buttonStyle(PultButtonStyle(kind: .recording, isTall: isPlaying && !large))
            .accessibilityIdentifier("record")
        } else {
            Button { record(piece, section) } label: { IconText(title: T("practice.record"), symbol: "mic") }
                .buttonStyle(.pultSecondary)
                .accessibilityIdentifier("record")
        }
    }

    private func recordingLabel(_ started: Date, room: CGFloat) -> some View {
        TimelineView(.periodic(from: started, by: 1)) { context in
            let seconds = recorder.length(at: context.date)
            IconText(title: RecordLabel.text(TakeRow.clock(seconds), isLarge: large, room: room), symbol: "stop.fill")
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("takes.stop") + ", " + T("takes.running", Int(seconds)))
        }
    }

    private var withoutClick: some View {
        Button(T("practice.noClick"), action: playSilent).buttonStyle(.pultLink).accessibilityIdentifier("noClick")
    }

    private func playSilent() {
        recorder.clearProblem()
        feedback = nil
        shown = NotePlace()
        isByHand = false
        question.begin(asks: !isWhole)
        playClock = PracticeClock(start: Date())
        isSilent = true
    }

    // MARK: Hinweise und Urteil

    private var hasProblem: Bool { metronome.hasFailed || recorder.status == .denied || recorder.status == .failed }

    @ViewBuilder
    private var problem: some View {
        if metronome.hasFailed {
            Text(T("metronome.failed")).stil(.subheadline).multilineTextAlignment(.center)
        } else if recorder.status == .denied || recorder.status == .failed {
            MicrophoneHint(status: recorder.status)
        }
    }

    /// Zählt noch ein „Nochmal“, auch von einem früheren Tag, steht es bei der Frage in einem Satz da: So gibt es nie „zurück auf“ ohne
    /// sichtbaren Grund.
    private func lastTry(_ section: PieceSection) -> String? { Self.lastTry(section.state, passes: mine) }

    static func lastTry(_ state: SectionState, passes: [PracticePass]) -> String? {
        state.againInRow > 0 ? T("practice.last", passes.last?.bpm ?? state.currentBpm) : nil
    }

    @ViewBuilder
    private func verdictButtons(_ piece: Piece, _ section: PieceSection) -> some View {
        let text = VerdictText(piece.ladder(for: section), section.state)
        VerdictButton(clean: false, next: text.again) { mark(clean: false) }
        VerdictButton(clean: true, next: text.clean) { mark(clean: true) }
    }

    // MARK: Werkzeuge

    private struct Entry: Identifiable {
        let id: String
        let symbol: String
        let label: String
        var isBlue = false
        let action: () -> Void
    }

    private func tools(_ piece: Piece, _ section: PieceSection) -> [Entry] {
        var list: [Entry] = []
        if !isWhole, !section.tip.isEmpty || !piece.spots(in: section).isEmpty {
            list.append(Entry(id: "tips", symbol: "lightbulb", label: T("tool.tips")) { tool = .tips })
        }
        let count = takes(piece, section).count
        list.append(Entry(id: "takes", symbol: "waveform", label: count > 0 ? T("tool.takes") + " \(count)" : T("tool.takes")) { tool = .takes })
        list.append(Entry(id: "tune", symbol: "tuningfork", label: T("tool.tune")) {
            recorder.stopRecording()
            tool = .tune
        })
        list.append(Entry(id: "sheet", symbol: "doc.text", label: T("tool.sheet")) { sheetAim = .look })
        let hasNote = !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        list.append(Entry(id: "note", symbol: "pencil.line", label: T("tool.note"), isBlue: hasNote) { tool = .note })
        return list
    }

    private func toolBar(_ piece: Piece, _ section: PieceSection) -> some View {
        let list = tools(piece, section)
        let letters = list.reduce(0) { $0 + $1.label.count }
        return VStack(spacing: 0) {
            Hairline()
            SpreadRow() {
                ForEach(list) { entry in
                    Button(action: entry.action) {
                        VStack(spacing: 3) {
                            Image(systemName: entry.symbol).font(.system(size: 19, weight: .regular)).foregroundStyle(entry.isBlue ? Stil.accent : Stil.ink)
                                .frame(height: 24)
                            Text(entry.label).stil(.footnote).lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(entry.label)
                    .accessibilityAction { entry.action() }
                    .accessibilityIdentifier("tool-" + entry.id)
                }
            }
            .padding(.horizontal, letters > 34 ? 18 : Stil.margin)
            .padding(.top, small ? 6 : 8)
            Spacer(minLength: 0)
        }
        .frame(height: small ? 60 : 66)
    }

    private func takes(_ piece: Piece, _ section: PieceSection) -> [Take] {
        isWhole ? store.wholeTakes(pieceID: piece.id) : store.takeList(pieceID: piece.id, sectionID: section.id)
    }

    @ViewBuilder
    private func toolSheet(_ tool: Tool) -> some View {
        if let piece, let section {
            let name = isWhole ? piece.allBarsText : section.titleInText
            switch tool {
            case .tips: TipsSheet(section: section, spots: piece.spots(in: section))
            case .takes: TakesSheet(name: name, takes: takes(piece, section), bars: isWhole ? nil : [section.fromBar, section.toBar])
            case .tune: TunerSheet()
            case .note: NoteSheet(note: $note)
            }
        }
    }

    // MARK: Ablauf

    private func start() {
        guard !hasStarted, let piece else { return }
        sectionID = target.sectionID ?? piece.nextSection?.id ?? piece.sections.first?.id
        isWhole = target.isWhole
        wholeBpm = piece.targetBpm
        clock = PracticeClock(start: Date())
        KeepAwake.set(.practice, true)
        syncMetronome()
        loadPictures()
        hasStarted = true
        Drehung.open(turns)
        #if DEBUG
        // Ohne Übergang, sonst erwischt das Foto den Wechsel.
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) { stage() }
        #endif
    }

    /// Anderer Abschnitt oder (`nil`) das ganze Stück: Ohne laufenden Klick geht es wieder mit „Start“ los.
    private func show(_ id: UUID?) {
        isWhole = id == nil
        if let id { sectionID = id }
        syncMetronome()
        loadPictures()
        feedback = nil
        shown = NotePlace()
        question.close()
    }

    private func loadPictures() {
        guard let piece else { return }
        loads += 1
        sheets = []
        rollPlace = RollPlace()
        isReading = false
        guard isWhole else {
            pictures = section.flatMap { store.cropPicture(piece, $0) }.map { [$0] } ?? []
            if let area = section?.area {
                loadSheets(piece, pages: [area.pageIndex], top: area.top) { store.photo(of: piece, page: area.pageIndex).map { [PlainSheet(waiting: $0)] } ?? [] }
            }
            return
        }
        let stored = store.storedPages(of: piece), photos = stored.map(\.photo), numbers = stored.map(\.number)
        if isShot {
            pictures = photos.map { SheetPicture($0) }
            loadSheets(piece, pages: numbers, top: 0) { [] }
            return
        }
        pictures = []
        isReading = !photos.isEmpty
        let load = loads
        Task {
            let pages = await SheetPicture.all(photos)
            let waiting = pages.allSatisfy(\.staves.isSure) ? [] : await PlainSheet.waiting(photos)
            guard load == loads else { return }
            isReading = false
            pictures = pages
            loadSheets(piece, pages: numbers, top: 0) { waiting }
        }
    }

    /// Bildschirmfotos (Startargument der CI): gleich fertig, damit kein Foto dazwischenkommt.
    private var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    /// Die ganzen Blätter gibt es nur, wenn eine Zeile nicht sicher erkannt ist. `top`: obere Kante des Abschnitts auf dem ersten Foto.
    /// `waiting`: die Fotos selbst; sie stehen da, bis die Blätter gerechnet sind, samt Satz und „Takte markieren“.
    private func loadSheets(_ piece: Piece, pages: [Int], top: Double, waiting: () -> [PlainSheet]) {
        guard !pictures.isEmpty, !isSure else { return }
        let load = loads
        if isShot { store.preparePlainSheetsNow(of: piece, pages: pages) }
        let now = store.sheetsToShow(of: piece, pages: pages, waiting: waiting)
        sheets = now.sheets
        sheetStart = now.sheets.first?.start(top) ?? 0
        guard !now.isReady else { return }
        Task {
            await store.preparePlainSheets(of: piece, pages: pages)
            // Hat der Spieler schon gerollt oder vergrößert, bleibt das Foto stehen: Unter den Fingern springt nichts.
            guard load == loads, !rollPlace.isMoved, let ready = store.plainSheets(of: piece, pages: pages) else { return }
            rollPlace = RollPlace()
            sheets = ready
            sheetStart = ready.first?.start(top) ?? 0
        }
    }

    private func syncMetronome() {
        guard let piece, let section else { return }
        metronome.setBeats(piece.beatsPerBar)
        metronome.setBpm(bpm(section))
    }

    private func change(_ delta: Int, _ piece: Piece, _ section: PieceSection) {
        if isWhole {
            wholeBpm = TempoLadder.clamp(wholeBpm + delta)
        } else {
            store.setCurrent(section.state.currentBpm + delta, pieceID: piece.id, sectionID: section.id)
        }
        syncMetronome()
        Haptics.tick()
    }

    private func play() {
        if isPlaying {
            question.stop(inFirstBar: !isSilent && (metronome.moment?.bar ?? 0) == 0)
            metronome.stop()
            isSilent = false
            playClock = nil
            isByHand = false
            shown = NotePlace()
            return
        }
        if startsSilent { return playSilent() }
        recorder.clearProblem()
        feedback = nil
        metronome.start()
        guard metronome.isRunning else { return }
        question.begin(asks: !isWhole)
        isByHand = false
        // Der nächste Durchgang beginnt vorn.
        shown = NotePlace()
    }

    private func record(_ piece: Piece, _ section: PieceSection) {
        let context = TakeContext(pieceID: piece.id, sectionID: isWhole ? nil : section.id, bpm: bpm(section))
        Task { await recorder.startRecording(in: store.takesFolder, for: context) }
    }

    private func mark(clean: Bool) {
        guard let piece, let section else { return }
        let before = section.state
        guard let after = withAnimation(reduceMotion || isStill ? nil : .easeInOut(duration: LadderStaff.hop), {
            store.record(clean: clean, pieceID: piece.id, sectionID: section.id)
        }) else { return }
        recorder.clearProblem()
        passes.append(PracticePass(clean: clean, bpm: before.currentBpm, sectionID: section.id))
        metronome.setBpm(after.currentBpm)
        if clean, after.status == .clean {
            feedback = T("practice.fb.clean", after.currentBpm)
            core.notePositiveMoment()
            Haptics.success()
        } else if clean {
            feedback = T("practice.fb.up", after.currentBpm)
            Haptics.tap()
        } else {
            feedback = T(after.currentBpm < before.currentBpm ? "practice.fb.down" : "practice.fb.again", after.currentBpm)
            Haptics.tick()
        }
        isFresh = true
        feedbackNumber += 1
        // Eine Stufe höher klingt ein Ton höher; nicht in eine laufende Aufnahme hinein.
        if after.currentBpm > before.currentBpm, recorder.status != .recording, !isStill { AscentTone.play(step: piece.ladder(for: section).stepIndex(after.currentBpm)) }
        question.close()
        UIAccessibility.post(notification: .announcement, argument: feedback)
    }

    /// Im Querformat weicht die Rückmeldung nach vier Sekunden wieder der Taktlinie.
    private func fade() async {
        guard feedback != nil, UserDefaults.standard.object(forKey: "shotStage") == nil else { return }
        try? await Task.sleep(nanoseconds: 4_000_000_000)
        if !Task.isCancelled { isFresh = false }
    }

    /// Einziger Ausgang ist „Fertig“ (ein Vollbild lässt sich nicht wegwischen).
    private func finish() {
        guard !isDone else { return }
        isDone = true
        Drehung.open(false)
        metronome.stop()
        recorder.stopAll()
        KeepAwake.set(.practice, false)
        writeDiary()
    }

    private func writeDiary() {
        guard let piece else { return }
        let session = PracticeLog.session(piece: piece, passes: passes, lastSection: section?.id, minutes: clock.minutes(at: Date()), note: note,
                                          date: store.now(), wholeBpm: isWhole ? wholeBpm : nil)
        store.keepSession(session, id: entryID)
    }

    #if DEBUG
    /// Nur für Bildschirmfotos (`-shotPractice …`): die Seite in einem Zustand, den sonst erst Bedienung herstellt.
    private func stage() {
        let values = UserDefaults.standard
        guard values.object(forKey: "shotStage") != nil, let section, let piece else { return }
        clock = PracticeClock(start: Date().addingTimeInterval(-12 * 60))
        func done(_ clean: Bool) {
            question.open()
            mark(clean: clean)
        }
        /// `bar`: Takt der gezeigten Noten, 0 = der Takt vorweg.
        func click(_ beat: Int, bar: Int = 3) {
            metronome.freeze(onBeat: beat, bar: bar)
            question.begin(asks: !isWhole)
        }
        isStill = true
        switch values.string(forKey: "shotPractice") ?? "" {
        case "click1": click(1, bar: 0)
        case "click2": click(2)
        case "click3": click(3)
        case "clickLast": click(4, bar: 8)
        // Erst wenn die Seite steht: Auch dann muss die Note auf dem richtigen Schlag stehen.
        case "clickLater": DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { click(3) }
        case "silent":
            // Die Uhr steht, damit jedes Foto gleich ist.
            let now = Date()
            var stopped = PracticeClock(start: now.addingTimeInterval(-14))
            stopped.pause(at: now)
            playClock = stopped
            isSilent = true
            question.begin(asks: !isWhole)
        case "clickOff": isClickOff = true
        // Vier Takte kürzer als sein Ausschnitt.
        case "shows":
            var short = piece
            short.setEnd(section.id, bar: section.toBar - 4)
            store.update(short)
        case "stopped": question.open()
        case "again": done(false)
        case "againStopped":
            done(false)
            question.open()
        case "againClick":
            done(false)
            click(2, bar: 5)
        case "again2":
            done(false)
            done(false)
        case "clean": done(true)
        case "target":
            store.setCurrent(piece.targetBpm, pieceID: piece.id, sectionID: section.id)
            syncMetronome()
            question.open()
        case "record":
            click(4)
            recorder.pretend(seconds: 14)
        case "recordStopped":
            question.open()
            recorder.pretend(seconds: 14)
        case "wholeLater": click(3, bar: 19)
        // Mitten im Mitlaufen selbst weitergeblättert.
        case "byHand":
            click(3)
            isByHand = true
            shown.show(1, bar: 0)
        default: break
        }
        if values.bool(forKey: "shotNote") { note = T("demo.note1") }
        // Erst wenn die Seite steht: Ein Blatt mitten im Aufbau verwirft iOS.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            var still = Transaction()
            still.disablesAnimations = true
            withTransaction(still) { tool = Tool(rawValue: values.string(forKey: "shotTool") ?? "") }
            if values.bool(forKey: "shotLandscape") { Drehung.turn(landscape: true) }
        }
    }
    #endif
}

/// Maße der Übe-Seite hochkant vor und nach dem Spielen, von unten gemessen. Ohne Ansicht, damit sie prüfbar sind.
struct PracticeMeasures {
    /// Innerhalb des sicheren Bereichs.
    let height: CGFloat
    let isSmall: Bool

    /// Zeile mit dem Tempo, ihre Ziffern und die Note auf der Treppe darunter.
    static let row: CGFloat = 44
    static let figure: CGFloat = 44
    static let note: CGFloat = 40
    /// Unter der Treppe immer frei: „Start 64“ klebt nicht an den Knöpfen.
    static let gap: CGFloat = 16

    /// Luft über und unter den Noten.
    var top: CGFloat { isSmall ? 12 : 16 }
    var air: CGFloat { isSmall ? 20 : 24 }
    /// Frage oder Knöpfe samt Werkzeugen. Beides ist gleich hoch: Nach dem Urteil steht die Treppe noch da, wo die Note gerade hüpft.
    var block: CGFloat { isSmall ? 134 : 142 }
    /// Auf niedrigen iPhones flacher, sonst passte dort eine Notenreihe weniger.
    var stairs: CGFloat { height < 750 ? 74 : 86 }

    /// Kopfzeile, Titel und Luft: Darunter beginnen die Noten, vor dem Start und beim Spielen.
    private func head(_ title: CGFloat, isWhole: Bool = false) -> CGFloat { 44 + (isSmall ? 0 : 4) + title + top(isWhole: isWhole) }
    /// Beim ganzen Stück steht vor dem Start das ganze Blatt da, etwas dichter unter dem Titel.
    func top(isWhole: Bool) -> CGFloat { isWhole ? (isSmall ? 8 : 12) : top }

    // MARK: Beim Spielen

    /// Luft über und unter der Taktlinie, und wie hoch sie mindestens ist.
    var over: CGFloat { isSmall ? 4 : 6 }
    var playAir: CGFloat { isSmall ? 10 : 14 }
    var beats: CGFloat { isSmall ? 80 : 92 }

    func playing(title: CGFloat, isWhole: Bool) -> CGFloat {
        let button: CGFloat = (isSmall ? 52 : 56) + 4
        return height - head(title, isWhole: isWhole) - over - beats - playAir - button - 14
    }

    /// Brauchen die Noten nicht alles, wird die Taktlinie höher und die Note größer: So bleibt keine leere Fläche.
    func beatsHeight(free: CGFloat) -> CGFloat { min(220, beats + max(0, free)) }

    /// So hoch dürfen die Noten sein.
    func limit(title: CGFloat) -> CGFloat {
        return height - head(title) - air - Self.row - stairs - Self.gap - block
    }
}

/// Ob die Frage „War es sauber?“ offen ist.
struct CleanQuestion: Equatable {
    private(set) var isOpen = false
    private var wasOpen = false

    mutating func open() { isOpen = true }

    /// Beantwortet, übergangen oder ein anderer Abschnitt.
    mutating func close() {
        isOpen = false
        wasOpen = false
    }

    /// Es wird gespielt; `asks`: Danach gibt es etwas zu beurteilen.
    mutating func begin(asks: Bool) {
        wasOpen = isOpen
        isOpen = asks
    }

    /// Noch im ersten Takt gestoppt: Da gibt es nichts zu beurteilen. War vorher schon ein Durchgang offen, bleibt seine Frage stehen.
    mutating func stop(inFirstBar: Bool) {
        if inFirstBar { isOpen = wasOpen }
        wasOpen = false
    }
}

/// Was auf dem Knopf steht, solange aufgenommen wird: „Aufnahme 0:14“, und wenn das nicht passt, nur die Zeit. Dass aufgenommen wird, sagt
/// auch das blaue Quadrat davor.
enum RecordLabel {
    static func text(_ clock: String, isLarge: Bool, room: CGFloat) -> String {
        let whole = T("practice.recording", clock)
        // Quadrat 18, Abstand 10, Rand im Knopf 2 × 6 und 1 zum Runden.
        return !isLarge && TextFit.width(whole, 17) + 41 <= room ? whole : clock
    }

    /// Breite eines von zwei Knöpfen nebeneinander.
    static func half(_ width: CGFloat) -> CGFloat { (width - 2 * NotenpultStyle().margin - 12) / 2 }
}

/// Was nach „Sauber“ und „Nochmal“ kommt, aus derselben Leiter, die danach auch gilt.
struct VerdictText: Equatable {
    let clean: String
    let again: String

    init(_ ladder: TempoLadder, _ state: SectionState) {
        let up = ladder.clean(state), down = ladder.again(state)
        clean = up.status == .clean ? T("practice.next.done") : T("practice.next.up", up.currentBpm)
        again = down.currentBpm < state.currentBpm ? T("practice.next.down", down.currentBpm) : T("practice.next.same", down.currentBpm)
    }
}

/// Zweizeilig: das Urteil und das Tempo, mit dem es weitergeht.
struct VerdictButton: View {
    let clean: Bool
    let next: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                Text(T(clean ? "practice.clean" : "practice.again"))
                Text(next).font(Stil.text(.footnote))
            }
            .lineLimit(1)
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(PultButtonStyle(kind: clean ? .primary : .secondary, isTall: true))
        .accessibilityIdentifier(clean ? "clean" : "again")
    }
}

/// „War es sauber?“, mittig über den zwei Antworten.
struct QuestionLine: View {
    var body: some View {
        Text(T("practice.question")).stil(.title3, .medium).lineLimit(1).accessibilityIdentifier("practiceLine")
            .frame(maxWidth: .infinity)
            .frame(height: 26)
    }
}

/// Verteilt Knöpfe gleichmäßig über die Breite; jede Tippfläche reicht bis zur Mitte der Lücke.
struct SpreadRow: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 320, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let widths = subviews.map { max(44, $0.sizeThatFits(.unspecified).width) }
        let gap = subviews.count > 1 ? (bounds.width - widths.reduce(0, +)) / CGFloat(subviews.count - 1) : 0
        var x = bounds.minX
        for (index, view) in subviews.enumerated() {
            let whole = widths[index] + max(0, gap)
            view.place(at: CGPoint(x: x + widths[index] / 2, y: bounds.minY), anchor: .top, proposal: ProposedViewSize(width: whole, height: bounds.height))
            x += widths[index] + gap
        }
    }
}

extension DragGesture.Value {
    /// Wisch nach links = weiter (1), nach rechts = zurück (−1); senkrechte Wische zählen nicht.
    var turn: Int? { abs(translation.width) > abs(translation.height) ? (translation.width < 0 ? 1 : -1) : nil }
}

/// Schwierige Stelle: „Takt 11 · Schneller Lauf“, was schwer ist und wie man es übt.
struct HardSpotRow: View {
    let spot: HardSpot

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("spot.title", spot.bar, HardSpotKind.title(spot.kind))).stil(.body, .medium)
            if !spot.what.isEmpty { Text(spot.what).stil().padding(.top, 2) }
            if !spot.howToPractice.isEmpty { Text(spot.howToPractice).stil(.subheadline, .regular, Stil.muted).padding(.top, 4) }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Art der schwierigen Stelle (Liste wie im Rezept `DIFFICULTY_KINDS`).
enum HardSpotKind {
    static func title(_ kind: String) -> String {
        switch kind {
        case "fast_run": return T("kind.fast_run")
        case "leap": return T("kind.leap")
        case "accidentals": return T("kind.accidentals")
        case "rhythm": return T("kind.rhythm")
        case "position_shift": return T("kind.position_shift")
        case "chords": return T("kind.chords")
        case "breath": return T("kind.breath")
        case "dynamics": return T("kind.dynamics")
        case "key_change": return T("kind.key_change")
        default: return T("kind.other")
        }
    }
}

/// Mikrofon verweigert oder belegt: sagen, was zu tun ist. Der ganze Satz führt in die Einstellungen.
struct MicrophoneHint: View {
    let status: TakeRecorder.Status
    @Environment(\.openURL) private var openURL

    var body: some View {
        if status == .denied {
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: {
                VStack(spacing: 0) {
                    Text(T("takes.denied")).stil(.subheadline)
                    Text(T("common.settings")).stil(.subheadline, .medium, Stil.accent)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .multilineTextAlignment(.center)
        } else {
            Text(T("takes.failed")).stil(.subheadline).multilineTextAlignment(.center)
        }
    }
}

/// Tipps zu den Takten, die gerade dran sind.
struct TipsSheet: View {
    @Environment(\.dismiss) private var dismiss
    let section: PieceSection
    let spots: [HardSpot]

    var body: some View {
        PultSheet(onClose: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                TitleBlock(title: T("practice.tips"), sub: T("practice.tips.sub", section.titleInText))
                if !section.tip.isEmpty { Text(section.tip).stil().padding(.top, 16) }
                ForEach(spots) { HardSpotRow(spot: $0).padding(.top, 24) }
            }
        }
    }
}

/// Notiz zu dieser Einheit; „Fertig“ und Schließen behalten beide, was dasteht.
struct NoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var note: String

    var body: some View {
        PultSheet(action: T("common.done"), onClose: { dismiss() }, onAction: { dismiss() }) {
            VStack(alignment: .leading, spacing: 16) {
                TitleBlock(title: T("practice.note"), sub: T("practice.note.sub"))
                PultField(title: T("practice.note"), text: $note, lines: 1...6, height: 120, isBare: true)
            }
        }
    }
}

/// Stimmgerät während des Übens, ohne die Einheit zu verlassen. Das Metronom schweigt so lange.
struct TunerSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(onClose: { dismiss() }).padding(.top, 8)
            TunerPanel()
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .background(Stil.sheet.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(Stil.sheet)
    }
}
