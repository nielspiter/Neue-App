import SwiftUI
import UIKit
import PhotoCore

/// Üben. Ein Bildplatz, eine Regel: Klickt es, steht dort die Taktlinie, sonst die Tempotreppe. Nach dem Spielen fragt die Seite
/// „War es sauber?“; jeder Knopf nennt das Tempo, das folgt. Quer (`PracticeLandscape`) sind die Noten doppelt so groß.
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
    /// Durchspielen: Seite im Hochformat und Stelle im Querformat.
    @State private var page = 0
    @State private var stretch = 0
    @State private var tool: Tool?
    @State private var showSheet = false
    @State private var hasStarted = false
    /// Erst nach „Start“, „Ohne Metronom“ oder einer Aufnahme gibt es etwas zu beurteilen.
    @State private var hasPlayed = false
    /// Der letzte Durchgang lief mit Metronom: Nach dem Urteil im Stehen geht es dann wieder mit „Start“ los.
    @State private var hadClick = false
    /// Wann die App nach hinten ging, während etwas klickte oder aufnahm.
    @State private var leftAt: Date?
    @State private var isDone = false
    /// Bildschirmfotos: keine Übergänge.
    @State private var isStill = false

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
                    } else if large {
                        largePortrait(piece, section, geo.size)
                    } else if isWhole {
                        wholePortrait(piece, section, geo.size).dynamicTypeSize(.large)
                    } else {
                        portrait(piece, section, geo.size).dynamicTypeSize(.large)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 24) {
                        head
                        Text(T("practice.missing")).stil(.body, .regular, Stil.muted).pultMargins()
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            .persistentSystemOverlays(wide ? .hidden : .automatic)
            .onChange(of: wide) { _, _ in
                if let section { UIAccessibility.post(notification: .screenChanged, argument: T("a11y.bpm", bpm(section))) }
            }
        }
        .ignoresSafeArea(.keyboard)
        .pultBackground()
        .fullScreenCover(isPresented: $showSheet, onDismiss: { Drehung.open(turns) }) {
            if let piece { SheetViewer(pieceID: piece.id, sectionID: isWhole ? nil : section?.id) }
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
            if !hasPlayed { hadClick = metronome.isRunning }
            hasPlayed = true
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
        if metronome.isRunning || recorder.status == .recording { leftAt = now } else { clock.pause(at: now) }
    }

    /// Endete der Ton im Hintergrund durch einen Anruf, zählt die Zeit am Pult nur bis dahin.
    private func comeBack() {
        let silent = !metronome.isRunning && recorder.status != .recording
        let ends = [leftAt, metronome.stoppedAt, recorder.stoppedAt].compactMap { $0 }
        clock.comeBack(at: Date(), silentSince: silent && leftAt != nil ? ends.max() : nil)
        leftAt = nil
    }

    // MARK: Hochformat, ein Abschnitt

    private func portrait(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        let hasNotes = !pictures.isEmpty
        let block: CGFloat = small ? 212 : 251, number: CGFloat = hasNotes ? (small ? 52 : 64) : 112
        let above: CGFloat = 44 + Stil.underHead + titleHeight(piece, section, size.width) + (small ? 8 : 12)
        // Das Bild bekommt den Rest, mindestens 100; reicht er nicht, werden die Noten kleiner, nie abgeschnitten.
        let rest: CGFloat = above + (small ? 9 : 19) + number + 22 + (small ? 8 : 12) + block + 100
        return VStack(spacing: 0) {
            head
            titleRow(piece, section, size.width).padding(.top, Stil.underHead)
            if let picture = pictures.first {
                notes(picture, SheetPaging.whole(picture.staves), size.width, limit: max(60, size.height - rest)) { Drehung.turn(landscape: true) }
                    .padding(.top, small ? 8 : 12)
            }
            tempo(piece, section, number: number).padding(.top, hasNotes ? (small ? 9 : 19) : (small ? 14 : 31))
            Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted).frame(height: 22, alignment: .bottom)
            PracticeFigure(ladder: piece.ladder(for: section), state: section.state)
                .frame(maxHeight: .infinity)
                .pultMargins()
                .padding(.bottom, small ? 8 : 12)
            VStack(spacing: 0) {
                playButtons(piece, section).pultMargins()
                stateArea(piece, section).frame(height: small ? 100 : 129)
                toolBar(piece, section)
            }
            .frame(height: block)
        }
    }

    private func notes(_ picture: SheetPicture, _ range: ClosedRange<Double>, _ width: CGFloat, limit: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) { SheetStrip(picture: picture, range: range, width: width, limit: limit) }
            .buttonStyle(.plain)
            .accessibilityLabel(T("a11y.sheet.large"))
            .accessibilityIdentifier("notes")
    }

    // MARK: Hochformat, ganz durchspielen

    /// Das ganze Blatt auf einen Blick, ohne Rollen: Wer spielt, hat keine Hand frei. Die fertige Treppe sagt hier nichts mehr; die
    /// Taktlinie steht klein neben dem Tempo. Mehrere Seiten: weiter mit einem Tipp oder einem Wisch.
    private func wholePortrait(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        let row: CGFloat = small ? 62 : 74
        let above: CGFloat = 44 + Stil.underHead + 34 + (small ? 8 : 12)
        let below: CGFloat = (small ? 8 : 12) + row + (small ? 8 : 14) + Stil.buttonHeight + (small ? 12 : 16) + (small ? 60 : 66)
        let dots: CGFloat = pictures.count > 1 ? 22 : 0
        return VStack(spacing: 0) {
            head
            titleRow(piece, section, size.width).padding(.top, Stil.underHead)
            if pictures.indices.contains(page) {
                let picture = pictures[page]
                notes(picture, SheetPaging.whole(picture.staves), size.width, limit: size.height - above - below - dots) {
                    if pictures.count > 1 { turnPage(1) } else { Drehung.turn(landscape: true) }
                }
                .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { if let step = $0.turn { turnPage(step) } })
                .padding(.top, small ? 8 : 12)
                if pictures.count > 1 {
                    Text(T("sheet.page.number", page + 1, pictures.count)).stil(.subheadline, .regular, Stil.muted).frame(height: 22, alignment: .bottom)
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
                BeatLine(thickness: 4, digits: 15, tallest: 46, air: 28)
            }
            .frame(height: row)
            .pultMargins()
            problem.pultMargins()
            playButtons(piece, section).pultMargins().padding(.top, small ? 8 : 14).padding(.bottom, small ? 12 : 16)
            toolBar(piece, section)
        }
    }

    private func turnPage(_ step: Int) {
        guard pictures.count > 1 else { return }
        let next = min(max(page + step, 0), pictures.count - 1)
        // Nach der letzten Seite beginnt ein weiterer Tipp wieder vorn.
        page = next == page && step > 0 ? 0 : next
    }

    // MARK: Querformat

    private func landscape(_ piece: Piece, _ section: PieceSection, _ geo: GeometryProxy) -> some View {
        let state = PracticeLandscape.Bar(
            bpm: bpm(section), asksVerdict: hasPlayed && !metronome.isRunning && !isWhole,
            verdict: VerdictText(piece.ladder(for: section), section.state), history: history(section), message: landscapeMessage
        )
        return PracticeLandscape(pictures: pictures, bar: state, stretch: $stretch, size: geo.size, insets: geo.safeAreaInsets,
                                 onPlay: play, onMark: { mark(clean: $0) }, onClose: { Drehung.turn(landscape: false) })
            .dynamicTypeSize(.large)
    }

    private var landscapeMessage: String? {
        if metronome.hasFailed { return T("metronome.failed") }
        return isFresh && !metronome.isRunning && !hasPlayed ? feedback : nil
    }

    // MARK: Größte Schrift

    /// Oben Rollendes, unten fest die Handlung. Klickt es, weichen die Werkzeuge der Taktlinie.
    private func largePortrait(_ piece: Piece, _ section: PieceSection, _ size: CGSize) -> some View {
        let runs = metronome.isRunning
        return VStack(spacing: 0) {
            head
            if runs {
                VStack(spacing: 0) {
                    largeTop(piece, section, size, limit: max(60, size.height * 0.16))
                    BeatLine(digits: 24, tallest: 96).frame(maxHeight: 148).pultMargins().padding(.vertical, 8)
                }
                .frame(maxHeight: .infinity, alignment: .top)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        largeTop(piece, section, size, limit: isWhole ? size.height * 0.6 : 180)
                        Group {
                            if let line = message(section) { Text(line).stil(.subheadline).padding(.top, 8) }
                            recordButton(piece, section).pultLargeLabel().padding(.top, 12)
                            toolRows(piece, section).padding(.top, 8)
                        }
                        .pultMargins()
                    }
                    .padding(.bottom, 16)
                }
            }
            largeFooter(piece, section)
        }
    }

    private func largeTop(_ piece: Piece, _ section: PieceSection, _ size: CGSize, limit: CGFloat) -> some View {
        VStack(spacing: 0) {
            titleRow(piece, section, size.width)
            if pictures.indices.contains(isWhole ? page : 0) {
                let picture = pictures[isWhole ? page : 0]
                notes(picture, SheetPaging.whole(picture.staves), size.width, limit: limit) {
                    if isWhole, pictures.count > 1 { turnPage(1) } else { Drehung.turn(landscape: true) }
                }
                .padding(.top, 6)
            }
            tempo(piece, section, number: 72).padding(.top, 12)
            Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted)
        }
    }

    private func largeFooter(_ piece: Piece, _ section: PieceSection) -> some View {
        VStack(spacing: 8) {
            startButton
            if !isWhole {
                if hasPlayed || metronome.isRunning {
                    verdictButtons(piece, section)
                } else {
                    withoutClick
                }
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

    private var head: some View {
        HStack(spacing: 8) {
            TimelineView(.periodic(from: .now, by: 20)) { context in
                Text(T("practice.elapsed", clock.minutes(at: context.date))).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted).lineLimit(1)
            }
            Spacer(minLength: 8)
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
            stepper(-1, piece, section, size: round)
            figure(bpm(section), number).frame(minWidth: number * 1.75)
            stepper(1, piece, section, size: round)
        }
        .frame(height: max(number, round))
    }

    // MARK: Knöpfe

    private func playButtons(_ piece: Piece, _ section: PieceSection) -> some View {
        ButtonRow() {
            recordButton(piece, section)
            startButton
        }
    }

    /// „Start“ ist blau, solange kein Urteil ansteht; dann ist „Sauber“ die Haupthandlung.
    private var startButton: some View {
        let runs = metronome.isRunning
        return Button(action: play) { IconText(title: T(runs ? "metronome.stop" : "metronome.start"), symbol: runs ? "stop.fill" : "play.fill") }
            .buttonStyle(PultButtonStyle(kind: runs || hasPlayed ? .secondary : .primary))
            .accessibilityIdentifier("metronome")
    }

    @ViewBuilder
    private func recordButton(_ piece: Piece, _ section: PieceSection) -> some View {
        if let started = recorder.recordingStarted {
            Button { recorder.stopRecording() } label: {
                TimelineView(.periodic(from: started, by: 1)) { context in
                    let seconds = recorder.length(at: context.date)
                    IconText(title: T("practice.recording", TakeRow.clock(seconds)), symbol: "stop.fill")
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(T("takes.stop") + ", " + T("takes.running", Int(seconds)))
                }
            }
            .buttonStyle(PultButtonStyle(kind: .recording))
            .accessibilityIdentifier("record")
        } else {
            Button { record(piece, section) } label: { IconText(title: T("practice.record"), symbol: "mic") }
                .buttonStyle(.pultSecondary)
                .accessibilityIdentifier("record")
        }
    }

    private var withoutClick: some View {
        Button(T("practice.noClick")) {
            feedback = nil
            hadClick = false
            hasPlayed = true
        }
        .buttonStyle(.pultLink)
        .accessibilityIdentifier("noClick")
    }

    // MARK: Zustände unter den Knöpfen

    /// Immer gleich hoch: Nichts darunter verschiebt sich.
    private func stateArea(_ piece: Piece, _ section: PieceSection) -> some View {
        ZStack(alignment: .top) {
            if hasPlayed || metronome.isRunning {
                VStack(spacing: 8) {
                    Spacer(minLength: 0)
                    question(section)
                    ButtonRow() { verdictButtons(piece, section) }
                }
                .padding(.bottom, small ? 8 : 12)
                .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    withoutClick.padding(.top, small ? 2 : 4)
                    resting(section)
                    Spacer(minLength: 0)
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .pultMargins()
        .animation(.easeInOut(duration: reduceMotion ? 0.15 : 0.2), value: hasPlayed || metronome.isRunning)
    }

    /// Vor dem ersten Durchgang, was zu tun ist; danach, wie es weitergeht, und die Durchgänge dieser Einheit.
    @ViewBuilder
    private func resting(_ section: PieceSection) -> some View {
        if hasProblem {
            problem.padding(.top, small ? 0 : 12)
        } else if mine.isEmpty {
            Text(T("practice.intro")).stil(.subheadline, .regular, Stil.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, small ? 12 : 20)
                .padding(.top, small ? 0 : 12)
                .accessibilityIdentifier("practiceLine")
        } else {
            VStack(spacing: small ? 4 : 6) {
                Text(shortFeedback ?? " ").stil(.body, .medium).lineLimit(1).accessibilityIdentifier("practiceLine")
                PassLine(passes: mine.suffix(6).map { ($0.clean, $0.bpm) }, spacing: 16)
            }
            .padding(.top, small ? 2 : 18)
        }
    }

    /// „War es sauber?“, vier Sekunden lang die Rückmeldung; links das Gezählte.
    @ViewBuilder
    private func question(_ section: PieceSection) -> some View {
        if hasProblem {
            problem
        } else {
            QuestionLine(text: shortFeedback ?? T("practice.question"), history: history(section))
        }
    }

    /// Hier ist nur eine Zeile Platz; VoiceOver sagt immer den ganzen Text.
    private var shortFeedback: String? {
        let bounds = UIScreen.main.bounds
        return feedback.map { TextFit.oneLine($0, 17, width: min(bounds.width, bounds.height) - 2 * Stil.margin) }
    }

    private var hasProblem: Bool { metronome.hasFailed || recorder.status == .denied || recorder.status == .failed }

    @ViewBuilder
    private var problem: some View {
        if metronome.hasFailed {
            Text(T("metronome.failed")).stil(.subheadline).multilineTextAlignment(.center)
        } else if recorder.status == .denied || recorder.status == .failed {
            MicrophoneHint(status: recorder.status)
        }
    }

    private func message(_ section: PieceSection) -> String? {
        if metronome.hasFailed { return T("metronome.failed") }
        if recorder.status == .denied || recorder.status == .failed { return T(recorder.status == .denied ? "takes.denied" : "takes.failed") }
        return feedback ?? (hasPlayed ? T("practice.question") : nil)
    }

    /// Die letzten zwei Durchgänge. Zählt noch ein „Nochmal“ von einem früheren Tag, steht es von Anfang an da: So gibt es nie
    /// „zurück auf“ ohne sichtbaren Grund.
    private func history(_ section: PieceSection) -> [(clean: Bool, bpm: Int)] {
        if !mine.isEmpty { return mine.suffix(2).map { ($0.clean, $0.bpm) } }
        return section.state.againInRow > 0 ? [(false, section.state.currentBpm)] : []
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
        list.append(Entry(id: "sheet", symbol: "doc.text", label: T("tool.sheet")) { showSheet = true })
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
            case .takes: TakesSheet(name: name, takes: takes(piece, section))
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
        page = 0
        stretch = 0
        hasPlayed = metronome.isRunning && !isWhole
    }

    private func loadPictures() {
        guard let piece else { return }
        guard isWhole else {
            pictures = section.flatMap { store.cropPicture(piece, $0) }.map { [$0] } ?? []
            return
        }
        // Bildschirmfotos (Startargument der CI): gleich fertig, damit kein Foto dazwischenkommt.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            pictures = store.pagePhotos(of: piece).map { SheetPicture($0) }
            return
        }
        pictures = []
        Task {
            let pages = await SheetPicture.all(store.pagePhotos(of: piece))
            if isWhole { pictures = pages }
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
        if metronome.isRunning {
            metronome.stop()
            return
        }
        recorder.clearProblem()
        feedback = nil
        metronome.start()
        guard metronome.isRunning else { return }
        hadClick = true
        hasPlayed = !isWhole
        // Am Ende des Stücks angekommen: Der nächste Durchgang beginnt vorn.
        if isWhole, stretch > 0 || page > 0 {
            stretch = 0
            page = 0
        }
    }

    private func record(_ piece: Piece, _ section: PieceSection) {
        let context = TakeContext(pieceID: piece.id, sectionID: isWhole ? nil : section.id, bpm: bpm(section))
        Task { await recorder.startRecording(in: store.takesFolder, for: context) }
    }

    private func mark(clean: Bool) {
        guard let piece, let section else { return }
        let before = section.state
        guard let after = withAnimation(reduceMotion || isStill ? nil : .easeInOut(duration: 0.35), {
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
        // Im Stehen und mit Klick gespielt: Der nächste Durchgang beginnt mit „Start“. Ohne Metronom bleibt das Urteil stehen.
        if !metronome.isRunning, hadClick { hasPlayed = false }
        UIAccessibility.post(notification: .announcement, argument: feedback)
    }

    /// Steht das Urteil weiter da, weicht die Rückmeldung nach vier Sekunden wieder der Frage.
    private func fade() async {
        guard feedback != nil, UserDefaults.standard.object(forKey: "shotStage") == nil else { return }
        try? await Task.sleep(nanoseconds: 4_000_000_000)
        guard !Task.isCancelled else { return }
        isFresh = false
        if hasPlayed || metronome.isRunning { feedback = nil }
    }

    /// Einziger Ausgang ist „Fertig“ (ein Vollbild lässt sich nicht wegwischen).
    private func finish() {
        guard !isDone else { return }
        isDone = true
        Drehung.open(false)
        metronome.stop()
        recorder.stopAll()
        KeepAwake.set(.practice, false)
        guard let piece else { return }
        let session = PracticeLog.session(piece: piece, passes: passes, lastSection: section?.id, minutes: clock.minutes(at: Date()), note: note,
                                          date: store.now(), wholeBpm: isWhole ? wholeBpm : nil)
        if let session { store.addSession(session) }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos (`-shotPractice …`): die Seite in einem Zustand, den sonst erst Bedienung herstellt.
    private func stage() {
        let values = UserDefaults.standard
        guard values.object(forKey: "shotStage") != nil, let section, let piece else { return }
        clock = PracticeClock(start: Date().addingTimeInterval(-12 * 60))
        func done(_ clean: Bool) {
            hasPlayed = true
            hadClick = true
            mark(clean: clean)
        }
        func click(_ beat: Int) {
            metronome.freeze(onBeat: beat)
            hasPlayed = !isWhole
        }
        isStill = true
        switch values.string(forKey: "shotPractice") ?? "" {
        case "click1": click(1)
        case "click2": click(2)
        case "click3": click(3)
        case "stopped": hasPlayed = true
        case "again": done(false)
        case "againStopped":
            done(false)
            feedback = nil
            hasPlayed = true
        case "againClick":
            done(false)
            feedback = nil
            click(2)
        case "again2":
            done(false)
            done(false)
        case "clean": done(true)
        case "cleanClick":
            click(2)
            mark(clean: true)
        case "target":
            store.setCurrent(piece.targetBpm, pieceID: piece.id, sectionID: section.id)
            syncMetronome()
            hasPlayed = true
        case "record":
            click(4)
            recorder.pretend(seconds: 14)
        case "wholeLater":
            click(3)
            stretch = 2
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

/// Frage in der Mitte, links die letzten Durchgänge; wird es eng, nur der letzte oder keiner.
struct QuestionLine: View {
    let text: String
    let history: [(clean: Bool, bpm: Int)]

    var body: some View {
        HStack(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                PassLine(passes: history, spacing: 10)
                PassLine(passes: Array(history.suffix(1)), spacing: 10)
                Color.clear.frame(width: 0, height: 1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(text).stil(.body, .medium).lineLimit(1).layoutPriority(1).accessibilityIdentifier("practiceLine")
            Color.clear.frame(maxWidth: .infinity).frame(height: 1)
        }
        .frame(height: 22)
    }
}

/// Durchgänge als kurze Reihe: „76 ✓  80 ✓  84 ↺“.
struct PassLine: View {
    let passes: [(clean: Bool, bpm: Int)]
    let spacing: CGFloat

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(Array(passes.enumerated()), id: \.offset) { _, pass in
                HStack(spacing: 4) {
                    Text(verbatim: "\(pass.bpm)").font(Stil.text(.subheadline)).lineLimit(1)
                    Image(systemName: pass.clean ? "checkmark" : "arrow.counterclockwise").font(.system(size: 11, weight: .medium))
                }
                .foregroundStyle(Stil.muted)
                .fixedSize()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T(pass.clean ? "practice.log.clean" : "practice.log.again", pass.bpm))
            }
        }
        .frame(height: 20)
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
