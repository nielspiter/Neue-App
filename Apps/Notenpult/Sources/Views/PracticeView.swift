import SwiftUI
import UIKit
import PhotoCore

/// Üben: ein Abschnitt, Metronom im Tempo der Leiter, Knöpfe „sauber“ und „nochmal“, Aufnahme zum Vergleich.
/// „Fertig“ trägt die Einheit ins Tagebuch ein.
struct PracticeView: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(Metronome.self) private var metronome
    @Environment(TakeRecorder.self) private var recorder
    @Environment(TunerEngine.self) private var tuner
    @Environment(\.dismiss) private var dismiss

    let target: PracticeTarget

    @State private var sectionID: UUID?
    @State private var startedAt = Date()
    @State private var passes = 0
    @State private var feedback: String?
    @State private var note = ""
    @State private var showTuner = false

    private var piece: Piece? { store.piece(target.pieceID) }
    private var section: PieceSection? {
        guard let piece else { return nil }
        return piece.section(sectionID) ?? piece.nextSection ?? piece.sections.first
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let piece, let section {
                    content(piece, section)
                } else {
                    Text(T("practice.missing"))
                        .font(Stil.text(.body))
                        .foregroundStyle(Stil.muted)
                        .pultMargins()
                        .padding(.top, 24)
                }
            }
            .pultBackground()
            .navigationTitle(T("practice.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { close(save: false) }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("practice.finish")) { close(save: true) }
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showTuner) { ToolSheet(tool: .tuner) }
        }
        .onAppear {
            sectionID = target.sectionID ?? piece?.nextSection?.id
            startedAt = Date()
            syncMetronome()
        }
        .onChange(of: sectionID) { _, _ in syncMetronome() }
        .onDisappear {
            metronome.stop()
            recorder.stopAll()
        }
    }

    @ViewBuilder
    private func content(_ piece: Piece, _ section: PieceSection) -> some View {
        let ladder = piece.ladder(for: section)
        VStack(alignment: .leading, spacing: 0) {
            PultLabel(piece.displayTitle)
            PultTitle(section.title, style: .title2)
                .padding(.top, 4)
            TimelineView(.periodic(from: startedAt, by: 30)) { context in
                Text(T("practice.elapsed", Self.minutes(from: startedAt, to: context.date)))
                    .font(Stil.text(.footnote))
                    .monospacedDigit()
                    .foregroundStyle(Stil.muted)
            }
            .padding(.top, 2)
            DeskEdge().padding(.top, 12)

            StaffStrip(sections: piece.sections, selected: section.id, height: 44) { sectionID = $0.id }
                .padding(.top, 16)

            MetronomePanel(compact: true)
                .padding(.top, 20)

            LadderView(ladder: ladder, state: section.state, height: 72)
                .padding(.top, 20)

            if let feedback {
                Text(feedback)
                    .font(Stil.title(.title3))
                    .foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .accessibilityAddTraits(.updatesFrequently)
            }

            HStack(spacing: 10) {
                Button { mark(clean: false) } label: { Text(T("practice.again")) }
                    .buttonStyle(.pultSecondary)
                Button { mark(clean: true) } label: { Text(T("practice.clean")) }
                    .buttonStyle(.pult)
            }
            .padding(.top, 16)
            Text(T("practice.rule"))
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)
                .padding(.top, 6)

            if !section.tip.isEmpty || !piece.hardSpots(in: section).isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    PultLabel(T("practice.tips"))
                    if !section.tip.isEmpty {
                        Text(section.tip)
                            .font(Stil.text(.body))
                            .foregroundStyle(Stil.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(piece.hardSpots(in: section)) { spot in
                        HardSpotRow(spot: spot)
                    }
                }
                .padding(.top, Stil.gap)
            }

            TakesBlock(piece: piece, section: section)
                .padding(.top, Stil.gap)

            VStack(alignment: .leading, spacing: 6) {
                PultLabel(T("practice.note"))
                TextField(T("practice.note.placeholder"), text: $note, axis: .vertical)
                    .lineLimit(2...4)
                    .font(Stil.text(.body))
                    .padding(10)
                    .background(Stil.paperShade, in: RoundedRectangle(cornerRadius: Stil.corner))
            }
            .padding(.top, Stil.gap)

            Button {
                showTuner = true
            } label: {
                Label(T("tool.tuner"), systemImage: "tuningfork")
            }
            .buttonStyle(.pultLink)
            .padding(.top, 12)
        }
        .pultMargins()
        .padding(.top, 8)
        .padding(.bottom, 32)
    }

    private func syncMetronome() {
        guard let piece, let section else { return }
        metronome.setBeats(piece.beatsPerBar)
        metronome.setBpm(section.state.currentBpm)
    }

    private func mark(clean: Bool) {
        guard let piece, let section else { return }
        let before = section.state
        guard let after = store.record(clean: clean, pieceID: piece.id, sectionID: section.id) else { return }
        passes += 1
        metronome.setBpm(after.currentBpm)
        if clean {
            if after.status == .clean {
                feedback = T("practice.fb.clean", after.currentBpm)
                core.notePositiveMoment()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                feedback = T("practice.fb.up", after.currentBpm)
                UISelectionFeedbackGenerator().selectionChanged()
            }
        } else {
            feedback = after.currentBpm < before.currentBpm ? T("practice.fb.down", after.currentBpm) : T("practice.fb.again")
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }

    private func close(save: Bool) {
        metronome.stop()
        recorder.stopAll()
        if save, let piece {
            let minutes = Self.minutes(from: startedAt, to: Date())
            let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
            if passes > 0 || minutes >= 1 || !trimmed.isEmpty {
                let current = section
                store.addSession(PracticeSession(
                    date: CoreClock.now, minutes: max(minutes, 1), pieceID: piece.id, pieceTitle: piece.displayTitle,
                    sectionID: current?.id, sectionLabel: current?.title ?? "", bpm: current?.state.currentBpm ?? 0,
                    note: trimmed
                ))
            }
        }
        dismiss()
    }

    static func minutes(from start: Date, to end: Date) -> Int {
        max(0, Int((end.timeIntervalSince(start) / 60).rounded()))
    }
}

/// Schwierige Stelle: „Takt 11 · Schneller Lauf“, was schwer ist und wie man es übt.
struct HardSpotRow: View {
    let spot: HardSpot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("spot.title", spot.bar, HardSpotKind.title(spot.kind)))
                .font(Stil.text(.subheadline, weight: .semibold))
                .foregroundStyle(Stil.accent)
            if !spot.what.isEmpty {
                Text(spot.what)
                    .font(Stil.text(.body))
                    .foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !spot.howToPractice.isEmpty {
                Text(spot.howToPractice)
                    .font(Stil.text(.subheadline))
                    .italic()
                    .foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.leading, 10)
        .overlay(alignment: .leading) {
            Rectangle().fill(Stil.accent).frame(width: 2)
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

/// Aufnahme eines Durchgangs und Vergleich mit früheren Aufnahmen (Vergleich mit Plus).
struct TakesBlock: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(TakeRecorder.self) private var recorder
    @Environment(Metronome.self) private var metronome
    @Environment(\.openURL) private var openURL
    let piece: Piece
    let section: PieceSection
    @State private var showPaywall = false

    var body: some View {
        let takes = store.takes(pieceID: piece.id, sectionID: section.id)
        let visible = core.purchases.hasAccess ? takes : Array(takes.prefix(1))
        VStack(alignment: .leading, spacing: 10) {
            PultLabel(T("takes.title"))
            switch recorder.status {
            case .recording:
                Button {
                    if let result = recorder.stopRecording() {
                        store.addTake(Take(date: CoreClock.now, pieceID: piece.id, sectionID: section.id,
                                           bpm: section.state.currentBpm, fileName: result.fileName, seconds: result.seconds))
                    }
                } label: {
                    Label(T("takes.stop"), systemImage: "stop.fill")
                }
                .buttonStyle(.pult)
                if let started = recorder.recordingStarted {
                    TimelineView(.periodic(from: started, by: 1)) { context in
                        Text(Self.clock(context.date.timeIntervalSince(started)))
                            .font(Stil.text(.footnote))
                            .monospacedDigit()
                            .foregroundStyle(Stil.accent)
                    }
                }
            case .denied:
                Text(T("takes.denied"))
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.muted)
                Button(T("common.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.pultLink)
            default:
                Button {
                    recorder.startRecording(in: store.takesFolder)
                } label: {
                    Label(T("takes.record"), systemImage: "record.circle")
                }
                .buttonStyle(.pultSecondary)
                if recorder.status == .failed {
                    Text(T("takes.failed")).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
                }
            }

            ForEach(visible) { take in
                HStack {
                    Button {
                        metronome.stop()
                        recorder.play(take, in: store.takesFolder)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: recorder.playingID == take.id ? "stop.fill" : "play.fill")
                                .frame(width: 20)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(take.date.local(date: .abbreviated, time: .shortened))
                                    .font(Stil.text(.subheadline))
                                Text(T("takes.meta", take.bpm, Self.clock(take.seconds)))
                                    .font(Stil.text(.footnote))
                                    .monospacedDigit()
                                    .foregroundStyle(Stil.muted)
                            }
                        }
                        .foregroundStyle(Stil.ink)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Button(role: .destructive) {
                        if recorder.playingID == take.id { recorder.stopPlayback() }
                        store.deleteTake(take.id)
                    } label: {
                        Image(systemName: "trash").foregroundStyle(Stil.muted)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("takes.delete"))
                }
                Hairline()
            }

            if !core.purchases.hasAccess && takes.count > 1 {
                Button(T("takes.compare.locked", takes.count - 1)) { showPaywall = true }
                    .buttonStyle(.pultLink)
            }
            Text(T("takes.private"))
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)
        }
        // Eigene Bezahlseite, weil dieser Block in einem Vollbild-Blatt liegt (die des Kerns ginge dahinter auf).
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
        }
    }

    static func clock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
