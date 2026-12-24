import SwiftUI
import UIKit
import PhotoCore

/// Üben in zwei Zuständen. Vor dem Spielen: Noten, Tempo und ein Knopf „Start“, leise darunter „Ohne Metronom“. Danach: „Nochmal“ und
/// „Sauber“, jeder mit dem Tempo, das folgt; das Metronom steuert die Zeile unter der Zahl. Auch eine Aufnahme führt zum Urteil.
/// Aufnahme, Stimmgerät und ganzes Blatt sind Symbole oben.
/// Beim Schließen steht die Einheit im Tagebuch, eine laufende Aufnahme ist gesichert.
struct PracticeView: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(Metronome.self) private var metronome
    @Environment(TakeRecorder.self) private var recorder
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize

    let target: PracticeTarget

    @State private var sectionID: UUID?
    @State private var clock = PracticeClock(start: Date())
    @State private var passes: [PracticePass] = []
    @State private var feedback: String?
    @State private var note = ""
    @State private var crop: SheetPicture?
    @State private var showSheet = false
    @State private var showTuner = false
    @State private var hasStarted = false
    /// Erst nach „Start“, „Ohne Metronom“ oder einer Aufnahme gibt es etwas zu beurteilen.
    @State private var hasPlayed = ["takes", "practicing"].contains(UserDefaults.standard.string(forKey: "shotOpen"))
    /// In dieser Einheit lief das Metronom schon einmal.
    @State private var hasClicked = UserDefaults.standard.string(forKey: "shotOpen") == "practicing"
    /// Wann die App nach hinten ging, während etwas klickte oder aufnahm.
    @State private var leftAt: Date?
    @State private var isDone = false

    private var large: Bool { typeSize.isAccessibilitySize }
    private var piece: Piece? { store.piece(target.pieceID) }
    private var section: PieceSection? {
        guard let piece else { return nil }
        return piece.section(sectionID) ?? piece.nextSection ?? piece.sections.first
    }

    var body: some View {
        VStack(spacing: 0) {
            head
            GeometryReader { geo in
                ScrollView {
                    if let piece, let section {
                        content(piece, section, height: geo.size.height)
                    } else {
                        Text(T("practice.missing")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                            .pultMargins().padding(.top, 24)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotOpen") == "takes" ? .bottom : nil)
            }
            if let piece, let section { bottom(piece, section) }
        }
        .pultBackground()
        .fullScreenCover(isPresented: $showSheet) {
            if let piece { SheetViewer(pieceID: piece.id, sectionID: section?.id) }
        }
        .sheet(isPresented: $showTuner) { TunerSheet() }
        .onAppear(perform: start)
        .onChange(of: sectionID) { old, _ in
            syncMetronome()
            loadCrop()
            feedback = nil
            // Anderer Abschnitt: wieder von vorn mit „Start“ (nicht beim Öffnen der Seite).
            if old != nil, !metronome.isRunning { hasPlayed = false }
        }
        // Lage im Foto geändert: Ausschnitt neu schneiden.
        .onChange(of: section?.area) { _, _ in loadCrop() }
        // Wer nur aufnimmt, hat auch gespielt.
        .onChange(of: recorder.status) { old, new in if old == .recording, new != .recording { hasPlayed = true } }
        .onChange(of: metronome.isRunning) { _, runs in if runs { hasClicked = true } }
        .onChange(of: phase) { _, new in
            if new == .background { goBack() }
            if new == .active { comeBack() }
        }
    }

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

    // MARK: Kopf

    private var head: some View {
        HStack(spacing: 0) {
            timer
            Spacer(minLength: 8)
            headIcon("tuningfork", T("tool.tuner")) {
                recorder.stopRecording()
                showTuner = true
            }
            .accessibilityIdentifier("tuner")
            headIcon(recorder.status == .recording ? "stop.circle.fill" : "mic", T(recorder.status == .recording ? "takes.stop" : "takes.record"),
                     isOn: recorder.status == .recording) {
                if let piece, let section { toggleRecording(piece, section) }
            }
            .accessibilityIdentifier("record")
            headIcon("doc.text.image", T("sheet.open")) { showSheet = true }
            Button {
                finish()
                dismiss()
            } label: {
                Text(T("practice.finish")).font(Stil.text(.body, weight: .medium)).foregroundStyle(Stil.accent)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.leading, 8)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("finish")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .pultMargins()
        .padding(.top, 8)
    }

    /// Zeit am Pult; während einer Aufnahme deren Länge.
    @ViewBuilder
    private var timer: some View {
        if let started = recorder.recordingStarted {
            TimelineView(.periodic(from: started, by: 1)) { context in
                HStack(spacing: 6) {
                    Circle().fill(Stil.accent).frame(width: 9, height: 9)
                    Text(verbatim: TakeRow.clock(context.date.timeIntervalSince(started)))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("takes.running", Int(context.date.timeIntervalSince(started))))
            }
            .font(Stil.text(.subheadline, weight: .medium)).monospacedDigit().foregroundStyle(Stil.ink)
            .fixedSize()
        } else {
            TimelineView(.periodic(from: .now, by: 20)) { context in
                Text(T("diary.minutes", clock.minutes(at: context.date))).accessibilityLabel(T("practice.elapsed", clock.minutes(at: context.date)))
            }
            .font(Stil.text(.subheadline)).monospacedDigit().foregroundStyle(Stil.muted)
            .fixedSize()
        }
    }

    private func headIcon(_ symbol: String, _ label: String, isOn: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 20, weight: .regular)).foregroundStyle(isOn ? Stil.accent : Stil.ink)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: Inhalt

    @ViewBuilder
    private func content(_ piece: Piece, _ section: PieceSection, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionMenu(piece, section).pultMargins()
            if let crop {
                Button { showSheet = true } label: { SectionCrop(picture: crop, label: T("sheet.open"), limit: height < 600 ? 180 : 220) }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
            }
            VStack(alignment: .leading, spacing: 0) {
                tempo(piece, section).padding(.top, 14)
                if !large {
                    LadderStaff(ladder: piece.ladder(for: section), state: section.state, height: 72).padding(.top, 8)
                }
                if hasPlayed || metronome.hasFailed { hint }
                extras(piece, section).padding(.top, hasPlayed ? 8 : 20)
            }
            .pultMargins()
        }
        .padding(.top, 2)
        .padding(.bottom, 28)
    }

    /// Name und Takte; bei mehreren Abschnitten ein Menü zum Wechseln.
    @ViewBuilder
    private func sectionMenu(_ piece: Piece, _ section: PieceSection) -> some View {
        if piece.sections.count > 1 {
            Menu {
                ForEach(piece.sections) { other in
                    Button { sectionID = other.id } label: {
                        if other.id == section.id { Label(other.title, systemImage: "checkmark") } else { Text(other.title) }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    sectionTitle(section)
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Stil.muted)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityIdentifier("sectionMenu")
        } else {
            sectionTitle(section).frame(minHeight: 44)
        }
    }

    private func sectionTitle(_ section: PieceSection) -> some View {
        PultTitle(section.title, style: .title2)
            .multilineTextAlignment(.leading)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private var hint: some View {
        Text(line)
            .font(Stil.text(.subheadline))
            .foregroundStyle(feedback == nil ? Stil.muted : Stil.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 32)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 4)
            .accessibilityIdentifier("practiceLine")
    }

    /// Rückmeldung nach einem Durchgang; davor, wer hier entscheidet: Die App hört nicht mit.
    private var line: String {
        if metronome.hasFailed { return T("metronome.failed") }
        return feedback ?? T("practice.honest")
    }

    /// Die eine große Zahl zwischen langsamer und schneller, darunter die Stufen des Takts; nach dem Spielen eine Zeile für das Metronom.
    private func tempo(_ piece: Piece, _ section: PieceSection) -> some View {
        VStack(spacing: 6) {
            HStack(alignment: .center, spacing: 8) {
                RoundButton(symbol: "minus", label: T("a11y.slower")) { change(-1, piece, section) }
                Text(verbatim: "\(section.state.currentBpm)")
                    .font(large ? Stil.figure(fixed: 72) : Stil.figure(size: 56))
                    .foregroundStyle(Stil.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: 104)
                    .padding(.vertical, -8)
                    .accessibilityLabel(T("a11y.bpm", section.state.currentBpm))
                RoundButton(symbol: "plus", label: T("a11y.faster")) { change(1, piece, section) }
            }
            .frame(maxWidth: .infinity)
            BeatStairs(isSmall: true)
            if hasPlayed { click }
        }
    }

    /// „▶ Noch einmal spielen“, während es klickt „■ Stopp“.
    private var click: some View {
        Button { metronome.toggle() } label: {
            HStack(spacing: 7) {
                Image(systemName: metronome.isRunning ? "stop.fill" : "play.fill").font(.system(size: 12))
                Text(T(metronome.isRunning ? "metronome.stop" : hasClicked ? "practice.replay" : "practice.withClick"))
            }
            .font(Stil.text(.subheadline))
            .foregroundStyle(Stil.accent)
            .frame(minWidth: 120, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityIdentifier("metronome")
    }

    // MARK: Unten: Start, danach das Urteil

    private func bottom(_ piece: Piece, _ section: PieceSection) -> some View {
        VStack(spacing: 2) {
            if recorder.status == .denied || recorder.status == .failed { MicrophoneHint(status: recorder.status) }
            if hasPlayed {
                verdict(VerdictText(piece.ladder(for: section), section.state))
            } else {
                Button {
                    if !metronome.isRunning { metronome.start() }
                    hasPlayed = true
                } label: { Label(T("metronome.start"), systemImage: "play.fill") }
                    .buttonStyle(.pult)
                    .pultLargeLabel()
                    .accessibilityIdentifier("start")
                Button(T("practice.noClick")) { hasPlayed = true }
                    .buttonStyle(QuietLinkStyle())
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityIdentifier("noClick")
            }
        }
        .pultMargins()
        .padding(.top, 10)
        .padding(.bottom, hasPlayed ? 10 : 0)
        .pultFooter()
    }

    @ViewBuilder
    private func verdict(_ text: VerdictText) -> some View {
        let layout = large ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Button { mark(clean: false) } label: { answer(T("practice.again"), text.again) }
                .buttonStyle(.pultSecondary)
                .accessibilityIdentifier("again")
            Button { mark(clean: true) } label: { answer(T("practice.clean"), text.clean) }
                .buttonStyle(.pult)
                .accessibilityIdentifier("clean")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Zweizeilig: das Urteil und das Tempo, mit dem es weitergeht.
    private func answer(_ title: String, _ next: String) -> some View {
        VStack(spacing: 1) {
            Text(title)
            Text(next).font(Stil.text(.footnote))
        }
        .lineLimit(1)
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }

    // MARK: Darunter: aufklappbar

    @ViewBuilder
    private func extras(_ piece: Piece, _ section: PieceSection) -> some View {
        let spots = piece.spots(in: section)
        VStack(alignment: .leading, spacing: 0) {
            let mine = passes.filter { $0.sectionID == section.id }
            if !mine.isEmpty {
                PassLine(passes: mine).padding(.bottom, 14)
            }
            Hairline()
            if !section.tip.isEmpty || !spots.isEmpty {
                Expandable(title: T("practice.tips")) {
                    VStack(alignment: .leading, spacing: 14) {
                        if !section.tip.isEmpty {
                            Text(section.tip).font(Stil.text(.body)).foregroundStyle(Stil.ink).fixedSize(horizontal: false, vertical: true)
                        }
                        ForEach(spots) { HardSpotRow(spot: $0) }
                    }
                }
                Hairline()
            }
            Expandable(title: T("takes.title"), count: store.takeList(pieceID: piece.id, sectionID: section.id).count,
                       isOpen: UserDefaults.standard.string(forKey: "shotOpen") == "takes") {
                TakesBlock(piece: piece, section: section)
            }
            Hairline()
            Expandable(title: T("practice.note")) {
                PultField(title: T("practice.note.placeholder"), text: $note, lines: 2...5)
            }
            // Vor dem Spielen die Regel; danach steht die Folge auf den Knöpfen selbst.
            if !hasPlayed {
                Hairline()
                Text(T("practice.rule")).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
            }
        }
    }

    // MARK: Ablauf

    private func start() {
        guard !hasStarted else { return }
        hasStarted = true
        sectionID = target.sectionID ?? piece?.nextSection?.id ?? piece?.sections.first?.id
        clock = PracticeClock(start: Date())
        KeepAwake.set(.practice, true)
        syncMetronome()
        loadCrop()
    }

    private func loadCrop() {
        guard let piece, let section, let area = section.area, let image = store.photo(of: piece, page: area.pageIndex) else {
            crop = nil
            return
        }
        crop = SectionCrop.crop(image, area).map { SheetPicture($0) }
    }

    private func syncMetronome() {
        guard let piece, let section else { return }
        metronome.setBeats(piece.beatsPerBar)
        metronome.setBpm(section.state.currentBpm)
    }

    private func change(_ delta: Int, _ piece: Piece, _ section: PieceSection) {
        store.setCurrent(section.state.currentBpm + delta, pieceID: piece.id, sectionID: section.id)
        syncMetronome()
        Haptics.tick()
    }

    private func toggleRecording(_ piece: Piece, _ section: PieceSection) {
        if recorder.status == .recording {
            recorder.stopRecording()
            return
        }
        let context = TakeContext(pieceID: piece.id, sectionID: section.id, bpm: section.state.currentBpm)
        Task { await recorder.startRecording(in: store.takesFolder, for: context) }
    }

    private func mark(clean: Bool) {
        guard let piece, let section else { return }
        let before = section.state
        guard let after = store.record(clean: clean, pieceID: piece.id, sectionID: section.id) else { return }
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
            feedback = after.currentBpm < before.currentBpm ? T("practice.fb.down", after.currentBpm) : T("practice.fb.again")
            Haptics.tick()
        }
        UIAccessibility.post(notification: .announcement, argument: feedback)
    }

    /// Einziger Ausgang ist „Fertig“ (ein Vollbild lässt sich nicht wegwischen).
    private func finish() {
        guard !isDone else { return }
        isDone = true
        metronome.stop()
        recorder.stopAll()
        KeepAwake.set(.practice, false)
        guard let piece else { return }
        let session = PracticeLog.session(piece: piece, passes: passes, lastSection: section?.id, minutes: clock.minutes(at: Date()), note: note,
                                          date: store.now())
        if let session { store.addSession(session) }
    }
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

/// Leiser zweiter Weg unter einem großen Knopf.
struct QuietLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.subheadline))
            .foregroundStyle(Stil.muted)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Die Durchgänge dieser Einheit als kurze Reihe: „76 ✓  80 ✓  84 ↺“.
struct PassLine: View {
    let passes: [PracticePass]

    var body: some View {
        ChipFlow(spacing: 14) {
            ForEach(passes.suffix(12)) { pass in
                HStack(spacing: 4) {
                    Text(verbatim: "\(pass.bpm)").monospacedDigit()
                    Image(systemName: pass.clean ? "checkmark" : "arrow.counterclockwise").font(.system(size: 11, weight: .semibold))
                }
                .font(Stil.text(.subheadline))
                .foregroundStyle(pass.clean ? Stil.ink : Stil.muted)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T(pass.clean ? "practice.log.clean" : "practice.log.again", pass.bpm))
            }
        }
    }
}

/// Zeile, die ihren Inhalt aufklappt.
struct Expandable<Content: View>: View {
    let title: String
    var count = 0
    @State var isOpen = false
    @ViewBuilder let content: () -> Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(title: String, count: Int = 0, isOpen: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.count = count
        _isOpen = State(initialValue: isOpen)
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                if reduceMotion { isOpen.toggle() } else { withAnimation(.easeInOut(duration: 0.2)) { isOpen.toggle() } }
            } label: {
                HStack(spacing: 8) {
                    Text(title).font(Stil.text(.body)).foregroundStyle(Stil.ink).multilineTextAlignment(.leading)
                    if count > 0 { Text(verbatim: "\(count)").font(Stil.text(.body)).foregroundStyle(Stil.muted) }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .medium)).foregroundStyle(Stil.muted)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(T(isOpen ? "a11y.open" : "a11y.closed"))
            if isOpen { content().padding(.bottom, 18) }
        }
    }
}

/// Schwierige Stelle: „Takt 11, schneller Lauf“, was schwer ist und wie man es übt.
struct HardSpotRow: View {
    let spot: HardSpot

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(T("spot.title", spot.bar, HardSpotKind.title(spot.kind))).font(Stil.text(.subheadline)).foregroundStyle(Stil.accent)
            if !spot.what.isEmpty { Text(spot.what).font(Stil.text(.body)).foregroundStyle(Stil.ink) }
            if !spot.howToPractice.isEmpty { Text(spot.howToPractice).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted) }
        }
        .fixedSize(horizontal: false, vertical: true)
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

/// Mikrofon verweigert oder belegt: sagen, was zu tun ist.
struct MicrophoneHint: View {
    let status: TakeRecorder.Status
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T(status == .denied ? "takes.denied" : "takes.failed")).font(Stil.text(.subheadline)).foregroundStyle(Stil.ink)
                .fixedSize(horizontal: false, vertical: true)
            if status == .denied {
                Button(T("common.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.pultLink)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Stimmgerät während des Übens, ohne die Einheit zu verlassen. Das Metronom schweigt so lange.
struct TunerSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: nil, onClose: { dismiss() })
            ScrollView { TunerPanel(height: 480).pultMargins().padding(.bottom, 24) }
        }
        .pultBackground()
        .presentationDetents([.large])
    }
}
