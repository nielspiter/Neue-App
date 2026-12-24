import SwiftUI
import PhotoCore

/// Stück anlegen oder ändern, ganz ohne Foto und ohne Netz: Titel, Takte, Tempo und die Einteilung in Abschnitte.
struct PieceEditor: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Instrument.key) private var instrument = ""
    @State private var piece: Piece
    @State private var bars: String
    @State private var splitting: PieceSection?
    @Environment(\.dynamicTypeSize) private var typeSize
    let isNew: Bool
    let onSave: (Piece) -> Void

    init(piece: Piece, isNew: Bool, onSave: @escaping (Piece) -> Void) {
        _piece = State(initialValue: piece)
        _bars = State(initialValue: "\(piece.totalBars)")
        self.isNew = isNew
        self.onSave = onSave
    }

    /// Startwerte für ein Stück ohne Foto.
    static func blank() -> Piece { Piece.manual(title: "", bars: 32, timeSignature: "4/4", target: Meter.defaultTarget, now: CoreClock.now) }

    static let meters = ["2/4", "3/4", "4/4", "5/4", "3/8", "6/8", "9/8", "12/8", "2/2"]

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: T("common.save"), enabled: !piece.sections.isEmpty, onClose: { dismiss() }) {
                Keyboard.dismiss()
                applyBars()
                var result = piece
                result.title = piece.title.trimmingCharacters(in: .whitespacesAndNewlines)
                result.composer = piece.composer.trimmingCharacters(in: .whitespacesAndNewlines)
                if result.instrument.isEmpty { result.instrument = Instrument(rawValue: instrument)?.title ?? "" }
                dismiss()
                onSave(result)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PultTitle(T(isNew ? "add.manual.title" : "piece.edit.title"))
                    facts.padding(.top, 18)
                    sections.padding(.top, 30)
                }
                .pultMargins()
                .padding(.top, 6)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .pultBackground()
        .sheet(item: $splitting) { section in
            SectionSheet(section: section, lastBar: next(after: section)?.toBar, target: piece.targetBpm) { edited in
                apply(edited)
            } onSplit: { bar in
                piece.split(section.id, after: bar)
            } onMerge: {
                piece.mergeWithNext(section.id)
            }
        }
    }

    private func next(after section: PieceSection) -> PieceSection? {
        guard let index = piece.sections.firstIndex(where: { $0.id == section.id }), index + 1 < piece.sections.count else { return nil }
        return piece.sections[index + 1]
    }

    // MARK: Angaben

    private var facts: some View {
        VStack(alignment: .leading, spacing: 14) {
            PultField(title: T("result.title.field"), text: $piece.title).accessibilityIdentifier("pieceTitle")
            PultField(title: T("result.composer"), text: $piece.composer)
            VStack(spacing: 0) {
                barsRow
                Hairline()
                Menu {
                    ForEach(meterChoices, id: \.self) { meter in Button(meter) { piece.setMeter(meter) } }
                } label: { ChoiceRow(title: T("result.time"), value: piece.timeSignature.isEmpty ? "4/4" : piece.timeSignature) }
                Hairline()
                if unitChoices.count > 1 {
                    Menu {
                        ForEach(unitChoices, id: \.self) { unit in Button(unit.title) { piece.tempoUnit = unit } }
                    } label: { ChoiceRow(title: T("piece.unit"), value: piece.clickUnit?.title ?? "–") }
                    Hairline()
                }
                StepRow(title: T("piece.target"), value: "\(piece.targetBpm)") { step in
                    let bpm = piece.targetBpm + step * TempoLadder.step
                    if isNew { piece.setTargetOfNew(bpm) } else { piece.setTarget(bpm) }
                }
            }
        }
    }

    /// Notenwerte, die glatt in den Takt passen: In 6/8 kann das Metronom Achtel oder punktierte Viertel klicken.
    private var unitChoices: [TempoUnit] {
        TempoUnit.allCases.filter { Meter.clicks(piece.timeSignature, unit: $0) != nil }
    }

    /// Die gelesene Taktart bleibt wählbar, auch wenn sie selten ist.
    private var meterChoices: [String] {
        piece.timeSignature.isEmpty || Self.meters.contains(piece.timeSignature) ? Self.meters : [piece.timeSignature] + Self.meters
    }

    private var barsRow: some View {
        PultRow {
            Text(T("result.bars")).font(Stil.text(.body)).foregroundStyle(Stil.ink)
        } value: {
            TextField("0", text: $bars)
                .keyboardType(.numberPad)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .font(Stil.figure(.title3, weight: .regular))
                .foregroundStyle(Stil.ink)
                .frame(minWidth: 70, maxWidth: 120)
                .accessibilityLabel(T("result.bars"))
                .accessibilityIdentifier("bars")
                .onChange(of: bars) { _, _ in if isNew { applyBars() } }
        }
    }

    /// Neues Stück: neu einteilen. Vorhandenes: nur das Ende anpassen, damit kein Übe-Stand verloren geht.
    private func applyBars() {
        guard let count = Int(bars), count > 0, count != piece.totalBars else { return }
        if isNew {
            let fresh = Piece.manual(title: piece.title, bars: count, timeSignature: piece.timeSignature, target: piece.targetBpm)
            piece.sections = fresh.sections
            piece.totalBars = fresh.totalBars
        } else {
            piece.setTotalBars(count)
        }
        bars = "\(piece.totalBars)"
    }

    private func apply(_ edited: PieceSection) {
        guard let index = piece.sections.firstIndex(where: { $0.id == edited.id }) else { return }
        piece.sections[index].label = edited.label
        piece.setCurrent(edited.state.currentBpm, sectionID: edited.id)
        piece.setEnd(edited.id, bar: edited.toBar)
        bars = "\(piece.totalBars)"
    }

    // MARK: Abschnitte

    private var sections: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("piece.sections"), style: .title2)
            Text(T("piece.sections.hint")).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
                .padding(.bottom, 10)
            SectionBand(piece: piece)
            ForEach(piece.sections) { section in
                Button { splitting = section } label: {
                    ChoiceRow(title: section.title, value: "\(section.state.currentBpm)")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("section")
                Hairline()
            }
        }
    }
}

/// Ein Abschnitt: Name, letzter Takt, Tempo; teilen oder mit dem nächsten verbinden.
struct SectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var section: PieceSection
    /// Letzter Takt des folgenden Abschnitts; `nil` = dies ist der letzte.
    let lastBar: Int?
    let target: Int
    let onSave: (PieceSection) -> Void
    let onSplit: (Int) -> Void
    let onMerge: () -> Void

    init(section: PieceSection, lastBar: Int?, target: Int, onSave: @escaping (PieceSection) -> Void, onSplit: @escaping (Int) -> Void, onMerge: @escaping () -> Void) {
        _section = State(initialValue: section)
        self.lastBar = lastBar
        self.target = target
        self.onSave = onSave
        self.onSplit = onSplit
        self.onMerge = onMerge
    }

    private var middle: Int { section.fromBar + (section.toBar - section.fromBar) / 2 }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: T("common.save"), onClose: { dismiss() }) {
                onSave(section)
                dismiss()
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PultTitle(section.barsText, style: .title2).padding(.bottom, 14)
                    PultField(title: T("section.name"), text: $section.label)
                    StepRow(title: T("section.end"), value: "\(section.toBar)") { delta in
                        let highest = lastBar.map { $0 - 1 } ?? 2000
                        section.toBar = min(max(section.toBar + delta, section.fromBar), highest)
                    }
                    Hairline()
                    StepRow(title: T("section.tempo"), value: "\(section.state.currentBpm)") {
                        section.state.currentBpm = min(TempoLadder.clamp(section.state.currentBpm + $0 * TempoLadder.step), target)
                    }
                    Hairline()
                    if section.bars > 1 {
                        Button(T("section.split", middle)) {
                            onSave(section)
                            onSplit(middle)
                            dismiss()
                        }
                        .buttonStyle(.pultLink)
                        .padding(.top, 8)
                        .accessibilityIdentifier("split")
                    }
                    if lastBar != nil {
                        Button(T("section.merge")) {
                            // Wie beim Teilen: Name und Tempo aus diesem Blatt gelten.
                            onSave(section)
                            onMerge()
                            dismiss()
                        }
                        .buttonStyle(.pultLink)
                        .accessibilityIdentifier("merge")
                    }
                }
                .pultMargins()
                .padding(.bottom, 24)
            }
        }
        .pultBackground()
        .presentationDetents([.medium, .large])
    }
}
