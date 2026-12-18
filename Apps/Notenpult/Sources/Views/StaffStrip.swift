import SwiftUI

/// Takt-Streifen: das Stück als fünf Notenlinien, jeder Abschnitt ein Kästchen zwischen zwei Taktstrichen
/// (Breite nach Taktzahl). Gefüllt = sauber, schraffiert = wackelig, leer = offen. Markenzeichen 1 (SOLL.md Abschnitt 6).
/// Im Grundstil Kammerton (`Stil.stripPills`) werden die Abschnitte als runde Balken gezeichnet (Dunkelgrau = sauber,
/// Bernstein = wackelig, hell = offen) mit Legende darunter; der gewählte Abschnitt bekommt einen blauen Ring.
struct StaffStrip: View {
    let sections: [PieceSection]
    var selected: UUID?
    var height: CGFloat = 56
    var showsBarNumbers = true
    var showsLegend = true
    var onSelect: ((PieceSection) -> Void)?

    var body: some View {
        if Stil.stripPills { pills } else { staff }
    }

    /// Kammerton: runde Balken mit kleiner Lücke, Taktzahlen „von–bis“ darunter, Legende.
    private var pills: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geometry in
                let total = max(1, sections.reduce(0) { $0 + $1.bars })
                let gaps = CGFloat(max(sections.count - 1, 0)) * 4
                let usable = max(0, geometry.size.width - gaps)
                HStack(spacing: 4) {
                    ForEach(sections) { section in
                        cell(section)
                            .frame(width: max(14, usable * CGFloat(section.bars) / CGFloat(total)))
                    }
                }
            }
            .frame(height: 24)
            if showsBarNumbers {
                GeometryReader { geometry in
                    let total = max(1, sections.reduce(0) { $0 + $1.bars })
                    let gaps = CGFloat(max(sections.count - 1, 0)) * 4
                    let usable = max(0, geometry.size.width - gaps)
                    HStack(spacing: 4) {
                        ForEach(sections) { section in
                            let width = max(14, usable * CGFloat(section.bars) / CGFloat(total))
                            Text(width > 44 && section.toBar != section.fromBar ? "\(section.fromBar)–\(section.toBar)" : "\(section.fromBar)")
                                .font(Stil.text(.caption, weight: section.id == selected ? .semibold : .regular))
                                .monospacedDigit()
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundStyle(section.id == selected ? Stil.accent : Stil.muted)
                                .frame(width: width, alignment: .leading)
                        }
                    }
                }
                .frame(height: 16)
                .accessibilityHidden(true)
            }
            if showsLegend {
                HStack(spacing: 16) {
                    ForEach([SectionStatus.clean, .shaky, .open], id: \.self) { status in
                        HStack(spacing: 6) {
                            Circle().fill(status == .open ? Stil.hairline : Stil.color(status)).frame(width: 9, height: 9)
                            Text(Self.statusText(status))
                        }
                    }
                }
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)
                .accessibilityHidden(true)
            }
        }
    }

    private var staff: some View {
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geometry in
                let total = max(1, sections.reduce(0) { $0 + $1.bars })
                let usable = geometry.size.width - Stil.barLineWidth * 4
                HStack(spacing: 0) {
                    StaffEnd(isFinal: false).frame(width: Stil.barLineWidth * 2)
                    ForEach(sections) { section in
                        cell(section)
                            .frame(width: max(14, usable * CGFloat(section.bars) / CGFloat(total)))
                    }
                    StaffEnd(isFinal: true).frame(width: Stil.barLineWidth * 2)
                }
            }
            .frame(height: height)
            if showsBarNumbers {
                GeometryReader { geometry in
                    let total = max(1, sections.reduce(0) { $0 + $1.bars })
                    let usable = geometry.size.width - Stil.barLineWidth * 4
                    HStack(spacing: 0) {
                        Color.clear.frame(width: Stil.barLineWidth * 2)
                        ForEach(sections) { section in
                            Text("\(section.fromBar)")
                                .font(Stil.text(.caption2))
                                .monospacedDigit()
                                .foregroundStyle(section.id == selected ? Stil.accent : Stil.muted)
                                .frame(width: max(14, usable * CGFloat(section.bars) / CGFloat(total)), alignment: .leading)
                        }
                    }
                }
                .frame(height: 14)
                .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private func cell(_ section: PieceSection) -> some View {
        let content = StaffCell(status: section.state.status, isSelected: section.id == selected)
        if let onSelect {
            Button { onSelect(section) } label: { content }
                .buttonStyle(.plain)
                .accessibilityLabel(Self.accessibility(section))
                .accessibilityAddTraits(section.id == selected ? .isSelected : [])
        } else {
            content
                .accessibilityElement()
                .accessibilityLabel(Self.accessibility(section))
        }
    }

    static func accessibility(_ section: PieceSection) -> String {
        "\(section.title), \(statusText(section.state.status))"
    }

    /// Zeichen zum Zustand: Haken = sauber, Welle = wackelig, leerer Kreis = offen.
    static func statusSymbol(_ status: SectionStatus) -> String {
        switch status {
        case .open: return "circle"
        case .shaky: return "water.waves"
        case .clean: return "checkmark"
        }
    }

    static func statusText(_ status: SectionStatus) -> String {
        switch status {
        case .open: return T("status.open")
        case .shaky: return T("status.shaky")
        case .clean: return T("status.clean")
        }
    }
}

/// Ein Abschnitt auf den fünf Linien mit Taktstrich rechts.
private struct StaffCell: View {
    let status: SectionStatus
    let isSelected: Bool

    var body: some View {
        if Stil.stripPills { pill } else { staffCell }
    }

    /// Kammerton: runder Balken, gewählter Abschnitt mit blauem Ring.
    private var pill: some View {
        ZStack {
            Capsule().fill(status == .open ? Stil.hairline.opacity(0.7) : Stil.color(status))
                .padding(isSelected ? 4 : 2)
            if isSelected {
                Capsule().stroke(Stil.accent, lineWidth: 2)
            }
        }
        .contentShape(Rectangle())
    }

    private var staffCell: some View {
        Canvas { context, size in
            let top = size.height * 0.1
            let bottom = size.height * 0.9
            let spacing = (bottom - top) / 4
            // Kästchen zwischen zweiter und vierter Linie mit etwas Luft zu den Taktstrichen.
            let box = CGRect(x: 4, y: top + spacing * 0.5, width: max(2, size.width - 8 - Stil.barLineWidth), height: spacing * 3)
            switch status {
            case .clean:
                context.fill(Path(box), with: .color(Stil.ink))
            case .shaky:
                var hatch = Path()
                var x = box.minX - box.height
                while x < box.maxX {
                    hatch.move(to: CGPoint(x: x, y: box.maxY))
                    hatch.addLine(to: CGPoint(x: x + box.height, y: box.minY))
                    x += 5
                }
                context.drawLayer { layer in
                    layer.clip(to: Path(box))
                    layer.stroke(hatch, with: .color(Stil.ink), lineWidth: 1)
                }
                context.stroke(Path(box), with: .color(Stil.ink), lineWidth: 1)
            case .open:
                context.stroke(Path(box), with: .color(Stil.ink.opacity(0.55)), lineWidth: 1)
            }
            // Notenlinien
            for line in 0..<5 {
                let y = top + spacing * CGFloat(line)
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(path, with: .color(Stil.staff), lineWidth: Stil.staffLineWidth)
            }
            // Taktstrich am Ende des Abschnitts
            var bar = Path()
            bar.move(to: CGPoint(x: size.width - Stil.barLineWidth / 2, y: top))
            bar.addLine(to: CGPoint(x: size.width - Stil.barLineWidth / 2, y: bottom))
            context.stroke(bar, with: .color(Stil.staff), lineWidth: Stil.barLineWidth)
            // Gewählter Abschnitt: Akzentlinie unter dem System
            if isSelected {
                let mark = CGRect(x: 2, y: size.height - 2.5, width: size.width - 4, height: 2.5)
                context.fill(Path(mark), with: .color(Stil.accent))
            }
        }
        .contentShape(Rectangle())
    }
}

/// Anfang (dünner Strich) und Schluss (Schlussstrich: dünn und dick) des Systems.
private struct StaffEnd: View {
    let isFinal: Bool

    var body: some View {
        Canvas { context, size in
            let top = size.height * 0.1
            let bottom = size.height * 0.9
            let spacing = (bottom - top) / 4
            for line in 0..<5 {
                let y = top + spacing * CGFloat(line)
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(path, with: .color(Stil.staff), lineWidth: Stil.staffLineWidth)
            }
            if isFinal {
                context.fill(Path(CGRect(x: size.width - Stil.barLineWidth * 1.5, y: top, width: Stil.barLineWidth * 1.5, height: bottom - top)),
                             with: .color(Stil.staff))
            } else {
                context.fill(Path(CGRect(x: 0, y: top, width: Stil.barLineWidth, height: bottom - top)), with: .color(Stil.staff))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Tempo-Leiter als Treppe vom Start- zum Zieltempo; erreichte Stufen in Tinte, die aktuelle in Akzentfarbe.
/// Markenzeichen 2 (SOLL.md Abschnitt 6).
struct LadderView: View {
    let ladder: TempoLadder
    let state: SectionState
    var height: CGFloat = 92

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Canvas { context, size in
                let steps = ladder.steps
                let count = max(steps.count, 1)
                let current = ladder.stepIndex(state.currentBpm)
                let width = size.width / CGFloat(count)
                for (index, _) in steps.enumerated() {
                    let rise = count == 1 ? 1 : CGFloat(index) / CGFloat(count - 1)
                    let y = size.height - 6 - rise * (size.height - 14)
                    let x = CGFloat(index) * width
                    let reached = index < current || state.status == .clean
                    let isCurrent = index == current && state.status != .clean
                    // Trittfläche
                    let tread = CGRect(x: x, y: y, width: width, height: isCurrent ? 4 : 2)
                    context.fill(Path(tread), with: .color(isCurrent ? Stil.accent : (reached ? (Stil.stripPills ? Stil.accent : Stil.ink) : Stil.hairline)))
                    // Setzstufe (senkrecht) zur nächsten Stufe
                    if index + 1 < count {
                        let nextRise = CGFloat(index + 1) / CGFloat(count - 1)
                        let nextY = size.height - 6 - nextRise * (size.height - 14)
                        var riser = Path()
                        riser.move(to: CGPoint(x: x + width, y: y + 1))
                        riser.addLine(to: CGPoint(x: x + width, y: nextY))
                        context.stroke(riser, with: .color(reached ? (Stil.stripPills ? Stil.accent : Stil.ink) : Stil.hairline), lineWidth: 1)
                    }
                }
                // Grundlinie
                var base = Path()
                base.move(to: CGPoint(x: 0, y: size.height - 0.5))
                base.addLine(to: CGPoint(x: size.width, y: size.height - 0.5))
                context.stroke(base, with: .color(Stil.hairline), lineWidth: Stil.hairlineWidth)
            }
            .frame(height: height)
            HStack {
                Text(T("ladder.start", ladder.startBpm))
                Spacer()
                Text(state.status == .clean ? T("ladder.done") : T("ladder.now", state.currentBpm))
                    .foregroundStyle(state.status == .clean ? Stil.ink : Stil.accent)
                    .fontWeight(.semibold)
                Spacer()
                Text(T("ladder.target", ladder.targetBpm))
            }
            .font(Stil.text(.caption))
            .monospacedDigit()
            .foregroundStyle(Stil.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.ladder", state.currentBpm, ladder.startBpm, ladder.targetBpm))
    }
}

/// Dünner Fortschrittsbalken (Linie, kein Ring).
struct ThinBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle().fill(Stil.hairline).frame(height: 2)
                Rectangle().fill(Stil.ink).frame(width: geometry.size.width * min(max(value, 0), 1), height: 2)
            }
            .frame(maxHeight: .infinity, alignment: .center)
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}
