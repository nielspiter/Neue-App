import SwiftUI
import PhotoCore

/// Stück anlegen oder ändern, ganz ohne Foto und ohne Netz: Titel, Takte, Tempo und die Einteilung in Abschnitte.
struct PieceEditor: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Instrument.key) private var instrument = ""
    @State private var piece: Piece
    @State private var bars: String
    @State private var splitting: PieceSection?
    @State private var units = UnitSwitch()
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var isAsking = false
    /// So stand das Stück beim Öffnen.
    @State private var original: Piece
    let isNew: Bool
    let onSave: (Piece) -> Void

    init(piece: Piece, isNew: Bool, onSave: @escaping (Piece) -> Void) {
        _piece = State(initialValue: piece)
        _original = State(initialValue: piece)
        _bars = State(initialValue: "\(piece.totalBars)")
        self.isNew = isNew
        self.onSave = onSave
    }

    /// Startwerte für ein Stück ohne Foto.
    static func blank() -> Piece { Piece.manual(title: "", bars: 32, timeSignature: "4/4", target: Meter.defaultTarget, now: CoreClock.now) }

    static let meters = ["2/4", "3/4", "4/4", "5/4", "3/8", "6/8", "9/8", "12/8", "2/2"]

    var body: some View {
        PultPage {
            SheetHead(action: T("common.save"), enabled: !piece.sections.isEmpty, onClose: close, onAction: save)
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                PultTitle(T(isNew ? "add.manual.title" : "piece.edit.title"))
                facts.padding(.top, 16)
                sections.padding(.top, 24)
            }
            .pultMargins()
            .padding(.top, Stil.underHead)
            .padding(.bottom, 32)
        }
        .pultBackground()
        .asksToDiscard($isAsking, title: T("draft.title")) { dismiss() }
        .task {
            // Nur für Bildschirmfotos: das Blatt eines Abschnitts.
            guard UserDefaults.standard.bool(forKey: "shotSection") else { return }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            splitting = piece.nextSection
        }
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

    private func close() {
        if piece != original || bars != "\(original.totalBars)" { isAsking = true } else { dismiss() }
    }

    private func save() {
        Keyboard.dismiss()
        applyBars()
        var result = piece
        result.title = piece.title.trimmingCharacters(in: .whitespacesAndNewlines)
        result.composer = piece.composer.trimmingCharacters(in: .whitespacesAndNewlines)
        if result.instrument.isEmpty { result.instrument = Instrument(rawValue: instrument)?.title ?? "" }
        dismiss()
        onSave(result)
    }

    private func next(after section: PieceSection) -> PieceSection? {
        guard let index = piece.sections.firstIndex(where: { $0.id == section.id }), index + 1 < piece.sections.count else { return nil }
        return piece.sections[index + 1]
    }

    // MARK: Angaben

    private var facts: some View {
        VStack(alignment: .leading, spacing: 16) {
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
                        ForEach(unitChoices, id: \.self) { unitChoice($0) }
                    } label: { ChoiceRow(title: T("piece.unit"), value: piece.clickUnit?.title ?? "–") }
                    Hairline()
                }
                StepRow(title: T("piece.target"), value: "\(piece.targetBpm)") { step in
                    let bpm = piece.targetBpm + step * TempoLadder.step
                    if isNew { piece.setTargetOfNew(bpm) } else { piece.setTarget(bpm) }
                }
            }
            .padding(.top, -8)
        }
    }

    /// Notenwerte, die glatt in den Takt passen: In 6/8 kann das Metronom Achtel oder punktierte Viertel klicken.
    private var unitChoices: [TempoUnit] {
        TempoUnit.allCases.filter { Meter.clicks(piece.timeSignature, unit: $0) != nil }
    }

    /// Läge ein Tempo mit dieser Note außerhalb des Metronoms, ist sie gesperrt, und darunter steht, warum.
    @ViewBuilder
    private func unitChoice(_ unit: TempoUnit) -> some View {
        if let bpm = units.conflict(with: unit, in: piece) {
            Button {} label: {
                Text(unit.title)
                Text(Self.reason(bpm))
            }
            .disabled(true)
        } else {
            Button { units.set(unit, on: &piece) } label: {
                if unit == piece.clickUnit { Label(unit.title, systemImage: "checkmark") } else { Text(unit.title) }
            }
        }
    }

    /// „Tempo wäre 300, höchstens 240 geht“.
    static func reason(_ bpm: Int) -> String {
        let range = TempoLadder.bpmRange
        return bpm > range.upperBound ? T("unit.tooFast", bpm, range.upperBound) : T("unit.tooSlow", bpm, range.lowerBound)
    }

    /// Die gelesene Taktart bleibt wählbar, auch wenn sie selten ist.
    private var meterChoices: [String] {
        piece.timeSignature.isEmpty || Self.meters.contains(piece.timeSignature) ? Self.meters : [piece.timeSignature] + Self.meters
    }

    private var barsRow: some View {
        PultRow(padding: 4) {
            Text(T("result.bars")).stil()
        } value: {
            TextField("0", text: $bars)
                .keyboardType(.numberPad)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .font(Stil.text(.body))
                .foregroundStyle(Stil.accent)
                .frame(minWidth: 70, maxWidth: 120, minHeight: 44)
                .accessibilityLabel(T("result.bars"))
                .accessibilityIdentifier("bars")
                .onChange(of: bars) { _, _ in if isNew { applyBars() } }
        }
    }

    /// Neues Stück: neu einteilen. Vorhandenes: nur das Ende anpassen, damit kein Übe-Stand verloren geht.
    private func applyBars() {
        guard let changed = Self.typed(bars, in: piece, isNew: isNew) else { return }
        piece = changed
        bars = "\(piece.totalBars)"
    }

    /// Das Stück mit der getippten Taktzahl; `nil` = keine Zahl oder dieselbe.
    static func typed(_ bars: String, in piece: Piece, isNew: Bool) -> Piece? {
        guard let count = Int(bars), count > 0, count != piece.totalBars else { return nil }
        var out = piece
        if isNew {
            let fresh = Piece.manual(title: piece.title, bars: count, timeSignature: piece.timeSignature, target: piece.targetBpm)
            out.sections = fresh.sections
            out.totalBars = fresh.totalBars
        } else {
            out.setTotalBars(count)
        }
        return out
    }

    /// Eine eben getippte Taktzahl gilt schon: Sonst wäre sie nach „Sichern“ im Blatt des Abschnitts wieder die alte.
    private func open(_ section: PieceSection) {
        Keyboard.dismiss()
        applyBars()
        splitting = piece.section(section.id)
    }

    private func apply(_ edited: PieceSection) {
        piece.apply(edited)
        bars = "\(piece.totalBars)"
    }

    // MARK: Abschnitte

    private var sections: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: T("piece.sections"), sub: T("piece.sections.hint"), style: .title2)
            ForEach(piece.sections) { section in
                Button { open(section) } label: {
                    PultRow {
                        SectionName(section.title)
                    } value: {
                        HStack(spacing: 8) {
                            Text(T("tempo.value", section.state.currentBpm)).stil().lineLimit(1)
                            Pfeil(art: .next)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("section")
                if section.id != piece.sections.last?.id { Hairline() }
            }
        }
    }
}

/// Ein Abschnitt: Name, letzter Takt, Tempo; teilen oder mit dem nächsten verbinden.
struct SectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var section: PieceSection
    @State private var original: PieceSection
    /// Letzter Takt des folgenden Abschnitts; `nil` = dies ist der letzte.
    let lastBar: Int?
    let target: Int
    let onSave: (PieceSection) -> Void
    let onSplit: (Int) -> Void
    let onMerge: () -> Void

    init(section: PieceSection, lastBar: Int?, target: Int, onSave: @escaping (PieceSection) -> Void, onSplit: @escaping (Int) -> Void, onMerge: @escaping () -> Void) {
        _section = State(initialValue: section)
        _original = State(initialValue: section)
        self.lastBar = lastBar
        self.target = target
        self.onSave = onSave
        self.onSplit = onSplit
        self.onMerge = onMerge
    }

    private var middle: Int { section.fromBar + (section.toBar - section.fromBar) / 2 }

    var body: some View {
        PultSheet(action: T("common.save"), hasChanges: section != original, onClose: { dismiss() }, onAction: {
            onSave(section)
            dismiss()
        }) {
            VStack(alignment: .leading, spacing: 0) {
                PultTitle(section.barsText).padding(.bottom, 16)
                PultField(title: T("section.name"), text: $section.label).padding(.bottom, 8)
                StepRow(title: T("section.end"), value: "\(section.toBar)") { delta in
                    let highest = max(section.fromBar, lastBar.map { $0 - 1 } ?? 2000)
                    // Umschließt er den nächsten Abschnitt, macht „+“ ihn nicht kürzer.
                    if delta > 0, section.toBar >= highest { return }
                    section.toBar = min(max(section.toBar + delta, section.fromBar), highest)
                }
                Hairline()
                StepRow(title: T("section.tempo"), value: "\(section.state.currentBpm)") {
                    section.state.currentBpm = min(TempoLadder.clamp(section.state.currentBpm + $0 * TempoLadder.step), target)
                }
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
        }
    }
}
