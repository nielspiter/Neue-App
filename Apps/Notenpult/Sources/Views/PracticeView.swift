import SwiftUI
import UIKit
import PhotoCore

/// Üben: ein Abschnitt, seine Noten, das Tempo groß, die Leiter mit dem Notenkopf im Takt. Unten „Nochmal“ und „Sauber“.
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
    @State private var crop: UIImage?
    @State private var showSheet = false
    @State private var hasStarted = false
    @State private var isDone = false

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
            if piece != nil, section != nil { verdict }
        }
        .pultBackground()
        .fullScreenCover(isPresented: $showSheet) {
            if let piece { SheetViewer(pieceID: piece.id, sectionID: section?.id) }
        }
        .onAppear(perform: start)
        .onChange(of: sectionID) { _, _ in
            syncMetronome()
            loadCrop()
            feedback = nil
        }
        // Lage im Foto geändert: Ausschnitt neu schneiden.
        .onChange(of: section?.area) { _, _ in loadCrop() }
        .onChange(of: phase) { _, new in
            if new == .background, !metronome.isRunning, recorder.status != .recording { clock.pause(at: Date()) }
            if new == .active { clock.resume(at: Date()) }
        }
    }

    // MARK: Kopf

    private var head: some View {
        HStack {
            TimelineView(.periodic(from: .now, by: 20)) { context in
                Text(T("practice.elapsed", clock.minutes(at: context.date)))
                    .font(Stil.text(.subheadline)).monospacedDigit().foregroundStyle(Stil.muted)
            }
            Spacer(minLength: 8)
            Button {
                finish()
                dismiss()
            } label: {
                Text(T("practice.finish")).font(Stil.text(.body, weight: .medium)).foregroundStyle(Stil.accent)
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

    // MARK: Inhalt

    @ViewBuilder
    private func content(_ piece: Piece, _ section: PieceSection, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                PultTitle(section.title, style: .title2)
                SectionBand(piece: piece, selected: section.id, showsBars: false) { sectionID = $0.id }
                    .padding(.top, 10)
            }
            if let crop {
                Button { showSheet = true } label: { SectionCrop(image: crop, label: T("sheet.open"), height: cropHeight(height)) }
                    .buttonStyle(.plain)
                    .padding(.top, 14)
            }
            tempo(piece, section).padding(.top, 8)
            LadderStaff(ladder: piece.ladder(for: section), state: section.state,
                        height: min(180, max(112, height - (crop == nil ? 300 : cropHeight(height) + 314))), pulse: metronome.pulse)
            controls(piece, section).padding(.top, 10)
            Text(line)
                .font(Stil.text(.subheadline))
                .foregroundStyle(feedback == nil ? Stil.muted : Stil.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 40)
                .padding(.top, 10)
                .accessibilityIdentifier("practiceLine")
            extras(piece, section).padding(.top, 18)
        }
        .pultMargins()
        .padding(.top, 4)
        .padding(.bottom, 28)
    }

    /// So viel vom Blatt, dass darunter Tempo, Leiter und Knöpfe ohne Rollen passen.
    private func cropHeight(_ height: CGFloat) -> CGFloat { min(156, max(100, height - 426)) }

    /// Rückmeldung nach einem Durchgang; davor, wer hier entscheidet: Die App hört nicht mit.
    private var line: String {
        if metronome.hasFailed { return T("metronome.failed") }
        return feedback ?? T("practice.honest")
    }

    /// Die eine große Zahl, links und rechts langsamer und schneller.
    private func tempo(_ piece: Piece, _ section: PieceSection) -> some View {
        HStack(alignment: .center) {
            RoundButton(symbol: "minus", label: T("a11y.slower"), size: 48) { change(-1, piece, section) }
            Spacer(minLength: 4)
            VStack(spacing: 0) {
                Text(verbatim: "\(section.state.currentBpm)")
                    .font(Stil.figure(size: 92))
                    .foregroundStyle(Stil.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.vertical, -12)
                BeatDots(count: metronome.beatsPerBar, current: metronome.isRunning ? metronome.beat : nil)
                    .padding(.top, 4)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("a11y.bpm", section.state.currentBpm))
            Spacer(minLength: 4)
            RoundButton(symbol: "plus", label: T("a11y.faster"), size: 48) { change(1, piece, section) }
        }
    }

    /// Aufnehmen · Start · ganzes Blatt.
    private func controls(_ piece: Piece, _ section: PieceSection) -> some View {
        let recording = recorder.status == .recording
        return HStack(spacing: 12) {
            RoundButton(symbol: recording ? "stop.fill" : "mic", label: T(recording ? "takes.stop" : "takes.record"), size: 56, isOn: recording) {
                toggleRecording(piece, section)
            }
            .accessibilityIdentifier("record")
            Button { metronome.toggle() } label: {
                Label(T(metronome.isRunning ? "metronome.stop" : "metronome.start"), systemImage: metronome.isRunning ? "stop.fill" : "play.fill")
            }
            .buttonStyle(.pultSecondary)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityIdentifier("metronome")
            RoundButton(symbol: "doc.text.image", label: T("sheet.open"), size: 56) { showSheet = true }
        }
    }

    private var verdict: some View {
        HStack(spacing: 12) {
            Button { mark(clean: false) } label: { verdictLabel("practice.again", "arrow.counterclockwise") }
                .buttonStyle(.pultSecondary)
                .accessibilityIdentifier("again")
            Button { mark(clean: true) } label: { verdictLabel("practice.clean", "checkmark") }
                .buttonStyle(.pult)
                .accessibilityIdentifier("clean")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .pultMargins()
        .padding(.vertical, 10)
        .background(Stil.paper.ignoresSafeArea(edges: .bottom))
    }

    /// Bei sehr großer Schrift nur das Wort, sonst bräche es mitten durch.
    @ViewBuilder
    private func verdictLabel(_ key: String, _ symbol: String) -> some View {
        if typeSize.isAccessibilitySize { Text(T(key)) } else { Label(T(key), systemImage: symbol) }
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
            if recorder.status == .denied || recorder.status == .failed { MicrophoneHint(status: recorder.status) }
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
            Hairline()
            Text(T("practice.rule")).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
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
        if UserDefaults.standard.string(forKey: "shotOpen") == "sheet" { showSheet = true }
    }

    private func loadCrop() {
        guard let piece, let section, let area = section.area, let image = store.photo(of: piece, page: area.pageIndex) else {
            crop = nil
            return
        }
        crop = SectionCrop.crop(image, area)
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
        .padding(.bottom, 14)
    }
}
