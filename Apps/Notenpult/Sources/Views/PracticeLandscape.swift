import SwiftUI

/// Üben im Querformat: die Noten über die ganze Breite, darunter eine Leiste mit Tempo, Taktlinie und einem Knopf. Eine Treppe gibt es
/// hier nie. Passen nicht alle Zeilen, geht es mit einem Tipp irgendwo auf die Noten oder einem Wisch nach links weiter; von selbst
/// blättert die App nicht, denn sie kennt die Stelle im Stück nicht sicher.
struct PracticeLandscape: View {
    /// Was die Leiste zeigt.
    struct Bar {
        let bpm: Int
        /// Nach „Stopp“ oder ohne Metronom gespielt: das Urteil statt der Taktlinie.
        let asksVerdict: Bool
        let verdict: VerdictText
        let history: [(clean: Bool, bpm: Int)]
        /// Rückmeldung oder Fehler, kurz anstelle der Taktlinie.
        let message: String?
    }

    @Environment(Metronome.self) private var metronome
    @Environment(TakeRecorder.self) private var recorder
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let pictures: [SheetPicture]
    let bar: Bar
    @Binding var stretch: Int
    let size: CGSize
    let insets: EdgeInsets
    let onPlay: () -> Void
    let onMark: (Bool) -> Void
    let onClose: () -> Void

    private var small: Bool { Stil.isSmall }
    private var measures: LandscapeMeasures { LandscapeMeasures(size: size, insets: insets, isSmall: small) }

    var body: some View {
        let m = measures
        let stretches = m.stretches(pictures)
        let index = min(max(stretch, 0), max(0, stretches.count - 1))
        let bottom = m.barHeight(stretches, pictures)
        VStack(spacing: 0) {
            notes(stretches, index, m)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: stretches.count == 1 && stretches[0].lines.count == 1 ? .center : .top)
                .padding(.top, m.top)
            HStack(spacing: 0) {
                shrink
                tempo
                if bar.asksVerdict { verdict } else { play(stretches, index) }
            }
            .frame(height: bottom)
            .padding(.horizontal, m.margin)
            .padding(.bottom, m.bottom)
        }
    }

    // MARK: Noten

    @ViewBuilder
    private func notes(_ stretches: [SheetStretch], _ index: Int, _ m: LandscapeMeasures) -> some View {
        if stretches.indices.contains(index), pictures.indices.contains(stretches[index].page) {
            let item = stretches[index]
            SheetStrip(picture: pictures[item.page], range: item.range, width: size.width, margin: m.margin, limit: m.limit)
                .id(index)
                .transition(.opacity)
                .contentShape(Rectangle())
                .onTapGesture { go(1, stretches.count) }
                .gesture(DragGesture(minimumDistance: 24).onEnded { if let step = $0.turn { go(step, stretches.count) } })
                .accessibilityElement()
                .accessibilityLabel(T("a11y.photo") + (stretches.count > 1 ? ", " + lines(item, stretches) : ""))
                .accessibilityHint(stretches.count > 1 ? T("a11y.nextLines") : "")
                .accessibilityAdjustableAction { direction in go(direction == .increment ? 1 : -1, stretches.count) }
                .accessibilityIdentifier("notes")
        }
    }

    /// Am Ende bleibt es stehen; zurück geht es mit einem Wisch nach rechts oder dem nächsten „Start“.
    private func go(_ step: Int, _ count: Int) {
        let next = min(max(stretch + step, 0), count - 1)
        guard next != stretch else { return }
        withAnimation(.easeInOut(duration: reduceMotion ? 0.15 : 0.25)) { stretch = next }
    }

    private func lines(_ item: SheetStretch, _ all: [SheetStretch]) -> String {
        let total = all.last?.lines.upperBound ?? 1
        return item.lines.count == 1 ? T("quer.line", item.lines.lowerBound, total) : T("quer.lines", item.lines.lowerBound, item.lines.upperBound, total)
    }

    // MARK: Leiste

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
            Text(verbatim: "\(bar.bpm)").font(Stil.figure(small ? 60 : 72)).tracking(-1.4).foregroundStyle(Stil.ink)
                .lineLimit(1)
                .fixedSize()
                .frame(height: small ? 60 : 68)
                .contentTransition(reduceMotion ? .identity : .numericText())
                .accessibilityLabel(T("a11y.bpm", bar.bpm))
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
                Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted).lineLimit(1)
            }
        }
        .frame(width: small ? 104 : 128)
    }

    @ViewBuilder
    private func play(_ stretches: [SheetStretch], _ index: Int) -> some View {
        let runs = metronome.isRunning
        Group {
            if let message = bar.message {
                Text(message).stil(.body, .medium).multilineTextAlignment(.center)
            } else {
                BeatLine(tallest: small ? 104 : 95)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 24)
        VStack(spacing: 0) {
            Button(action: onPlay) { IconText(title: T(runs ? "metronome.stop" : "metronome.start"), symbol: runs ? "stop.fill" : "play.fill") }
                .buttonStyle(PultButtonStyle(isTall: !small))
                .accessibilityIdentifier("metronome")
            if stretches.count > 1 {
                Button { go(1, stretches.count) } label: {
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

    /// Rechtsbündig „Start“, „Nochmal“, „Sauber“; darüber die Frage und links das Gezählte.
    @ViewBuilder
    private var verdict: some View {
        let widths: [CGFloat] = small ? [112, 150, 150] : [132, 164, 164]
        Spacer(minLength: 0)
        VStack(spacing: 12) {
            QuestionLine(text: T("practice.question"), history: bar.history)
            ButtonRow(widths: widths) {
                Button(action: onPlay) { IconText(title: T("metronome.start"), symbol: "play.fill") }
                    .buttonStyle(PultButtonStyle(kind: .secondary, isTall: true))
                    .accessibilityIdentifier("metronome")
                VerdictButton(clean: false, next: bar.verdict.again) { onMark(false) }
                VerdictButton(clean: true, next: bar.verdict.clean) { onMark(true) }
            }
        }
        .frame(width: widths.reduce(24, +))
        .padding(.bottom, 14)
    }
}

/// Maße des Querformats. Ohne Ansicht, damit sie prüfbar sind.
struct LandscapeMeasures {
    /// Innerhalb des sicheren Bereichs.
    let size: CGSize
    let insets: EdgeInsets
    let isSmall: Bool

    /// Die Notenlinien füllen die sichere Breite; ohne Aussparung bleiben 16 Rand.
    var margin: CGFloat { max(0, 16 - min(insets.leading, insets.trailing)) }
    var top: CGFloat { isSmall ? 8 : 12 }
    /// 24 über der unteren Bildkante, auf dem kleinen iPhone 8.
    var bottom: CGFloat { max(0, (isSmall ? 8 : 24) - insets.bottom) }
    private var gap: CGFloat { isSmall ? 8 : 12 }
    /// So flach darf die Leiste höchstens werden: Note, Strich und Zahl brauchen den Platz.
    static let leastBar: CGFloat = 132
    static let mostBar: CGFloat = 176

    /// So hoch dürfen die Noten sein.
    var limit: CGFloat { max(80, size.height - top - gap - Self.leastBar - bottom) }

    func height(_ picture: SheetPicture) -> CGFloat {
        StripLayout(image: picture.size, staves: picture.staves, range: 0...1, width: size.width, margin: margin).height
    }

    func stretches(_ pictures: [SheetPicture]) -> [SheetStretch] {
        SheetPaging.stretches(pictures.map { SheetPaging.Page(staves: $0.staves, height: height($0)) }, limit: limit)
    }

    /// Für alle Stellen des Stücks gleich, damit beim Blättern nichts wandert.
    func barHeight(_ stretches: [SheetStretch], _ pictures: [SheetPicture]) -> CGFloat {
        let tallest = stretches.map { CGFloat($0.range.upperBound - $0.range.lowerBound) * height(pictures[$0.page]) }.max() ?? 0
        return min(Self.mostBar, max(Self.leastBar, size.height - top - min(tallest, limit) - gap - bottom))
    }
}
