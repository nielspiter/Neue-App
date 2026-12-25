import SwiftUI
import PhotoCore

/// „Wer spricht?“: ein Absatz nach dem anderen. Oben der Streifen, darunter der Satz zum Anhören, unten in Daumennähe die Namen als
/// große Tasten; „Neuer Name“ ist eine davon. Ein Tipp vergibt den Namen und springt weiter. Im Streifen sitzt der Absatz zwischen
/// zwei Griffen: Wer sie zieht, benennt mehrere auf einmal. Leise darunter stehen nur noch die Abkürzung (derselbe Name für die
/// übrigen Absätze oder ab hier abwechselnd, danach „Rückgängig“) und „Weiß ich nicht“. Der Pfeil oben geht einen Schritt zurück.
/// Was offen bleibt, ist kein Fehler: „Weiß ich nicht“ lässt den Absatz ohne Namen und kommt am Ende noch einmal darauf zurück.
/// Das Kreuz schließt jederzeit; vergebene Namen sind schon gesichert, der Rest bleibt grau.
/// (Die App erkennt Stimmen nicht selbst; das sagt der Einstieg.)
struct SpeakerPicker: View {
    let band: Band
    let player: Player
    let onSave: ([Segment]) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var segments: [Segment]
    @State private var currentID: UUID
    /// Frühere Schritte für „Zurück“.
    @State private var history: [Step] = []
    /// Gerade angetippt: Die Kapsel bleibt kurz gefüllt, bevor es weitergeht.
    @State private var chosen: String?
    /// Nach dem ersten Namen: derselbe auch für die übrigen Absätze. Kommt nur einmal.
    @State private var offer: Offer?
    @State private var hadOffer = false
    /// Mit dem Finger über den Streifen gewählte Absätze; der nächste Name gilt für alle.
    @State private var selection: [UUID] = []
    /// Solange der Finger wischt, ändert sich die Höhe der Seite nicht, sonst bräche die Geste ab.
    @GestureState private var isSelecting = false
    /// Gerade wurden mehrere Absätze auf einmal benannt: Dann steht „Rückgängig“ an der Stelle der Abkürzung.
    @State private var bulk = false
    /// Der Nutzer geht mit den Pfeilen durch die Absätze: Nach einem Namen geht es weiter, statt das Blatt zu schließen.
    @State private var isBrowsing = false
    @State private var asksName = false
    @State private var newName = ""

    private struct Step {
        let segments: [Segment]
        let id: UUID
    }

    private struct Offer {
        let name: String
        let text: String
        /// Alle Absätze, wenn man es annimmt.
        let segments: [Segment]
        /// Alle Absätze eines schon benannten Sprechers bekommen den neuen Namen.
        let isRenaming: Bool
    }

    private struct Alternation {
        /// Wer beginnt.
        let first: String
        let second: String
        /// Alle Absätze, wenn man es annimmt.
        let segments: [Segment]
    }

    private typealias P = AppRecipe.Palette

    init(segments: [Segment], start: Segment, band: Band, player: Player, onSave: @escaping ([Segment]) -> Void) {
        self.band = band
        self.player = player
        self.onSave = onSave
        _segments = State(initialValue: segments)
        _currentID = State(initialValue: start.id)
    }

    private var index: Int { segments.firstIndex { $0.id == currentID } ?? 0 }
    private var current: Segment? { segments.indices.contains(index) ? segments[index] : nil }
    private var isNamed: Bool { !(current?.speaker ?? "").isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            header.padding(.horizontal, AppRecipe.margin)
            if typeSize.isAccessibilitySize {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        page
                        choices.padding(.top, 24)
                    }
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
            } else {
                ViewThatFits(in: .vertical) {
                    page
                    ScrollView { page.padding(.bottom, 16) }
                }
                .frame(maxHeight: .infinity, alignment: .top)
                choices
                    .padding(.top, 12)
                    .padding(.bottom, ScreenEdge.gap(40))
                    .background(P.paper)
            }
        }
        .padding(.top, 22)
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(Self.height), .large])
        .presentationCornerRadius(36)
        .presentationDragIndicator(.visible)
        .presentationBackground(P.paper)
        .onDisappear { player.pause() }
        .alert(T("speaker.new"), isPresented: $asksName) {
            TextField(T("speaker.new"), text: $newName).textInputAutocapitalization(.words)
            Button(T("common.add")) {
                let name = newName.trimmingCharacters(in: .whitespaces)
                if !name.isEmpty { pick(Speaker.normalized(name) ?? name) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    /// Die Stelle im Gespräch und der Satz.
    @ViewBuilder
    private var page: some View {
        if let current {
            VStack(alignment: .leading, spacing: 0) {
                threaded(current).padding(.top, 26)
                listenKey(current).padding(.leading, ThreadPath.indent).padding(.top, 20)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppRecipe.margin)
        }
    }

    /// Absätze ohne Namen.
    private var openCount: Int { segments.filter { ($0.speaker ?? "").isEmpty }.count }

    /// Der Faden führt von den Griffen zu dem Satz, um den es geht.
    private func threaded(_ segment: Segment) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            strip
            // Ein Satz ohne Anführungszeichen: Der Faden sagt schon, dass er dort gesprochen wurde.
            Text(TranscriptSearch.opening(segment.text, limit: 84))
                .typo(segment.text.count > 60 ? 24 : 30, .regular, relativeTo: .title).foregroundStyle(P.ink)
                .lineSpacing(1)
                .quietText()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, ThreadPath.indent)
                .padding(.top, 34)
        }
        .overlay { BandGrips(band: liveBand, range: grips(segment), lane: Self.lane, room: Self.gripRoom) }
    }

    /// Was gerade benannt wird: der Absatz oder alle zwischen den gezogenen Griffen.
    private func grips(_ segment: Segment) -> ClosedRange<Double> {
        let chosen = segments.filter { selection.contains($0.id) }
        let from = chosen.map(\.start).min() ?? segment.start, to = chosen.map(\.end).max() ?? segment.end
        return from...max(from, to)
    }

    /// Niedrig genug, dass Titel und Reiter des Gesprächs dahinter zu sehen bleiben. (Der sichere Bereich unten kommt dazu.)
    private static let height: CGFloat = 590
    private static let lane: CGFloat = 14
    /// So weit ragen die Griffe über den Streifen hinaus.
    private static let gripRoom: CGFloat = 8

    /// Unten in Daumennähe: die Namen, darunter leise die Abkürzung und „Weiß ich nicht“.
    private var choices: some View {
        VStack(alignment: .leading, spacing: 12) {
            names
            quietKeys
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
    }

    /// Eine Zeile, immer gleich hoch: Die Namen rücken nie unter dem Daumen weg.
    private var quietKeys: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            shortcut.frame(maxWidth: .infinity, alignment: .leading)
            quietKey(T("speaker.skip"), id: "speaker.skip", action: skip)
                .disabled(isNamed && nextUnnamed(after: index, in: segments) == nil)
                .opacity(isNamed && nextUnnamed(after: index, in: segments) == nil ? 0.25 : 1)
                .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: false)
        }
        .quietText()
    }

    @ViewBuilder
    private var shortcut: some View {
        if bulk {
            quietKey(T("speaker.undo"), id: "speaker.undo", action: undo)
        } else if selection.isEmpty || isSelecting, let offer {
            quietKey(offer.text, id: "speaker.offer") { accept(offer) }
                .accessibilityHint(Speaker.display(offer.name))
        } else if selection.isEmpty || isSelecting, let alternation {
            quietKey(T("speaker.alternate"), id: "speaker.alternate") { nameMany(alternation.segments) }
                .accessibilityHint(order(alternation))
        } else {
            Color.clear.frame(height: typeSize.isAccessibilitySize ? 0 : 48)
        }
    }

    /// „Ich, Dr. Brandt, Ich …“
    private func order(_ alternation: Alternation) -> String {
        [alternation.first, alternation.second, alternation.first].map(Speaker.display).joined(separator: ", ") + " …"
    }

    private func quietKey(_ title: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            // Zwei Zeilen passen in die feste Höhe.
            Text(title).typo(16, .medium, relativeTo: .callout).foregroundStyle(P.ink)
                .multilineTextAlignment(.leading)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                .minimumScaleFactor(0.85)
                .frame(minWidth: 44, minHeight: 48)
                .frame(height: typeSize.isAccessibilitySize ? nil : 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityIdentifier(id)
    }

    /// Der Streifen färbt sich schon beim Vergeben.
    private var liveBand: Band {
        var result = band
        result.spans = Band.spans(of: segments)
        return result
    }

    /// Der Streifen zum Ziehen: Gewählte Stücke behalten ihre volle Farbe, die übrigen treten zurück.
    private var strip: some View {
        let band = liveBand
        let hits = segments.filter { selection.contains($0.id) }.map(\.start)
        return GeometryReader { geo in
            ConversationBand(band: band, hits: hits, lane: Self.lane, showsFlags: false)
                .padding(.vertical, Self.gripRoom)
                .contentShape(Rectangle().inset(by: -8))
                .gesture(DragGesture(minimumDistance: 8)
                    .updating($isSelecting) { _, isOn, _ in isOn = true }
                    .onChanged { select($0, width: geo.size.width) }
                    .onEnded { _ in
                        guard let first = selection.first else { return }
                        bulk = false
                        show(first)
                    })
        }
        .frame(height: ConversationBand.height(of: band, lane: Self.lane, showsFlags: false, hasRing: false) + 2 * Self.gripRoom)
        .disabled(chosen != nil)
    }

    private func select(_ value: DragGesture.Value, width: CGFloat) {
        guard width > 0, chosen == nil else { return }
        let layout = BandLayout(liveBand)
        var from = layout.time(at: Double(value.startLocation.x / width))
        // An den Griffen angefasst: Der Absatz selbst gehört immer dazu.
        if let current, isAtGrips(value.startLocation.x, of: current, in: layout, width: width) {
            from = (current.start + current.end) / 2
        }
        let touched = SpeakerScope.touched(from: from,
                                           to: layout.time(at: Double(value.location.x / width)), in: segments)
        if touched != selection { selection = touched }
    }

    private func isAtGrips(_ x: CGFloat, of segment: Segment, in layout: BandLayout, width: CGFloat) -> Bool {
        let frame = BandGrips.frame(of: segment.start...max(segment.start, segment.end), in: layout, width: width)
        return x > frame.lowerBound - 18 && x < frame.upperBound + 18
    }

    private var header: some View {
        let canGoBack = !selection.isEmpty || !history.isEmpty || index > 0
        return HStack(spacing: 14) {
            Button(action: back) { HeadIcon(symbol: "chevron.left") }
                .buttonStyle(.plain)
                .disabled(!canGoBack || chosen != nil)
                .opacity(canGoBack ? 1 : 0.25)
                .accessibilityLabel(T("q.back"))
                .accessibilityIdentifier("speaker.back")
            VStack(alignment: .leading, spacing: 0) {
                Text(T("transcript.whoSpeaks"))
                    .typo(24, .semibold, relativeTo: .title2).foregroundStyle(P.ink)
                    .bigTitle()
                // Beim Ziehen zählt dieselbe Zeile die gewählten Absätze.
                Text(selection.isEmpty ? T("speaker.progress", segments.count - openCount, segments.count) : T("speaker.selected", selection.count))
                    .font(.subheadline).monospacedDigit().foregroundStyle(selection.isEmpty ? P.muted : P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .quietText()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { dismiss() } label: {
                if openCount == 0 {
                    Text(T("folders.done")).typo(18, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                } else {
                    HeadIcon(symbol: "xmark")
                }
            }
            .buttonStyle(.plain)
            // Solange Absätze offen sind, sagt der Knopf, dass man wiederkommen kann.
            .accessibilityLabel(openCount == 0 ? T("folders.done") : T("speaker.later"))
            .accessibilityIdentifier("speaker.close")
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func listenKey(_ segment: Segment) -> some View {
        Button {
            if player.isPlaying { player.pause() } else { player.play(from: segment.start, until: segment.end) }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 16)).accessibilityHidden(true)
                Text(player.isPlaying ? T("player.pause") : T("speaker.listen"))
                    .typo(17, .semibold, relativeTo: .headline)
            }
            .foregroundStyle(P.ink)
            .padding(.leading, 16).padding(.trailing, 20)
            .frame(minHeight: 48)
            .background(P.card, in: Capsule())
            .overlay(Capsule().stroke(P.line, lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .quietText()
        .disabled(!player.hasAudio)
        .opacity(player.hasAudio ? 1 : 0.4)
        .accessibilityLabel(player.isPlaying ? T("player.pause") : T("transcript.playFrom", TimeText.clock(segment.start)))
    }

    // MARK: Namen

    /// Erst die anderen in der Reihenfolge ihres Auftretens, dann „Ich“.
    private var known: [String] {
        var names: [String] = []
        for segment in segments {
            if let name = segment.speaker, !name.isEmpty, !Speaker.isMe(name), !names.contains(name) { names.append(name) }
        }
        return names + [Speaker.me]
    }

    @ViewBuilder
    private var names: some View {
        if known.count <= 2, !typeSize.isAccessibilitySize {
            // Der häufigste Fall, zwei Personen: zwei große Tasten nebeneinander, darunter der neue Name.
            ViewThatFits(in: .horizontal) {
                VStack(spacing: 12) {
                    HStack(spacing: 12) { ForEach(known, id: \.self) { nameChip($0, isWide: true) } }
                    newNameChip(isWide: true)
                }
                chips
            }
        } else {
            chips
        }
    }

    private var chips: some View {
        ChipLayout(spacing: 10) {
            ForEach(known, id: \.self) { nameChip($0, isWide: false) }
            newNameChip(isWide: false)
        }
    }

    /// Ein neuer Name ist eine Antwort wie die anderen, nur ohne Farbe.
    private func newNameChip(isWide: Bool) -> some View {
        chip(T("speaker.new"), voice: nil, isSelected: false, isWide: isWide) { newName = ""; asksName = true }
            .accessibilityIdentifier("speaker.new")
    }

    /// Eine Taste je Person. Steht der Name schon an diesem Absatz, lässt er sich mit langem Druck wieder entfernen.
    @ViewBuilder
    private func nameChip(_ name: String, isWide: Bool) -> some View {
        let isSelected = (chosen ?? (selection.isEmpty ? current?.speaker : nil)) == name
        let key = chip(Speaker.display(name), voice: Speaker.isMe(name) ? .me : Band.voices(in: segments)[name] ?? .first,
                       isSelected: isSelected, isWide: isWide) { pick(name) }
        if isSelected, chosen == nil {
            key.contextMenu { Button(T("speaker.remove"), systemImage: "person.crop.circle.badge.xmark", role: .destructive, action: removeName) }
                .accessibilityAction(named: T("speaker.remove"), removeName)
        } else {
            key
        }
    }

    private func chip(_ title: String, voice: Band.Voice?, isSelected: Bool, isWide: Bool, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: isWide ? 22 : 26, style: .continuous)
        return Button(action: action) {
            HStack(spacing: 11) {
                if let voice {
                    RoundedRectangle(cornerRadius: 3).fill(isSelected ? P.paper : ConversationBand.color(voice)).frame(width: 16, height: 11)
                } else {
                    Image(systemName: "plus").font(.system(size: 17, weight: .semibold)).accessibilityHidden(true)
                }
                Text(title).typo(isWide && voice != nil ? 21 : 18, .semibold, relativeTo: .headline)
                    .multilineTextAlignment(.leading)
                    .lineLimit(isWide ? 1 : nil)
            }
            .foregroundStyle(isSelected ? P.paper : P.ink)
            .padding(.horizontal, isWide ? 12 : 20).padding(.vertical, 8)
            .frame(maxWidth: isWide ? .infinity : nil, minHeight: !isWide ? 52 : voice == nil ? 60 : 76)
            .background(isSelected ? P.ink : P.card, in: shape)
            .overlay { if !isSelected { shape.strokeBorder(P.voice3, lineWidth: 1) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: Angebot

    /// Bei genau zwei Personen: die übrigen Absätze im Wechsel, beginnend mit dem, der eben nicht sprach.
    private var alternation: Alternation? {
        // Während ein Name kurz gefüllt steht, gilt schon der nächste Absatz; so bleibt die Zeile ruhig stehen.
        guard let start = isNamed ? nextUnnamed(after: index, in: segments) : current?.id,
              let changed = SpeakerScope.alternating(from: start, in: segments), changedCount(changed) > 1,
              let first = changed.first(where: { $0.id == start })?.speaker,
              let second = SpeakerScope.names(in: changed).first(where: { $0 != first }) else { return nil }
        return Alternation(first: first, second: second, segments: changed)
    }

    // MARK: Weiter und zurück

    /// Vergibt den Namen für diesen Absatz, zeigt ihn kurz gefüllt und geht weiter.
    private func pick(_ name: String) {
        guard selection.isEmpty else { nameSelection(name); return }
        guard let current, chosen == nil else { return }
        let wasNamed = isNamed
        guard current.speaker != name else { return }
        let changed = SpeakerScope.assign(name, to: current.id, scope: .one, in: segments)
        let next = makeOffer(name, for: current, wasNamed: wasNamed)
        hadOffer = hadOffer || next != nil
        chosen = name
        apply(changed)
        // Aus einem benannten Absatz heraus war es eine einzelne Korrektur; gibt es nichts weiter zu tun, schließt das Blatt.
        let following = wasNamed && !isBrowsing ? nil : nextUnnamed(after: index, in: changed)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.35))
            chosen = nil
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { offer = next }
            if let following { show(following) } else if next == nil { dismiss() }
        }
    }

    /// Vergibt den Namen für alle Absätze, über die gewischt wurde.
    private func nameSelection(_ name: String) {
        guard chosen == nil else { return }
        let changed = SpeakerScope.assign(name, to: selection, in: segments)
        selection = []
        guard changedCount(changed) > 0 else { return }
        chosen = name
        nameMany(changed)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.35))
            chosen = nil
        }
    }

    /// Ein Schritt für viele Absätze. Das Blatt bleibt offen, damit „Rückgängig“ zu sehen ist, auch wenn alles benannt ist.
    private func nameMany(_ changed: [Segment]) {
        offer = nil
        apply(changed)
        bulk = true
        if let next = nextUnnamed(after: index, in: changed) { show(next) }
    }

    private func changedCount(_ changed: [Segment]) -> Int {
        zip(segments, changed).filter { $0.speaker != $1.speaker }.count
    }

    /// Das Angebot nach dem ersten Namen: alle Absätze dieses Sprechers (Umbenennung) oder alle danach ohne Namen.
    private func makeOffer(_ name: String, for segment: Segment, wasNamed: Bool) -> Offer? {
        guard !hadOffer else { return nil }
        // Sind es zwei Personen, hilft der Wechsel mehr als ein Name für alle (`alternation`).
        let known = Set(SpeakerScope.names(in: segments) + [name])
        if !wasNamed, known.count == 2 { return nil }
        let count = SpeakerScope.others(of: segment.id, scope: wasNamed ? .sameName : .unnamedAfter, in: segments)
        guard count > 0 else { return nil }
        let text = wasNamed ? T("speaker.everywhere") : count == 1 ? T("speaker.rest.one") : T("speaker.rest", count)
        return Offer(name: name, text: text,
                     segments: SpeakerScope.assign(name, to: segment.id, scope: wasNamed ? .sameName : .unnamedAfter, in: segments),
                     isRenaming: wasNamed)
    }

    private func accept(_ accepted: Offer) {
        offer = nil
        // Eine Umbenennung für alle Absätze des Sprechers ist fertig; sonst geht es mit „Rückgängig“ weiter.
        if accepted.isRenaming, !isBrowsing {
            apply(accepted.segments)
            dismiss()
        } else {
            nameMany(accepted.segments)
        }
    }

    private func removeName() {
        guard let current else { return }
        apply(SpeakerScope.assign(nil, to: current.id, scope: .one, in: segments))
    }

    private func apply(_ changed: [Segment]) {
        history.append(Step(segments: segments, id: currentID))
        bulk = false
        Haptics.tick()
        player.pause()
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { segments = changed }
        onSave(changed)
    }

    /// „Weiß ich nicht“: Der Absatz bleibt ohne Namen. War es der letzte offene, ist nichts mehr zu fragen.
    private func skip() {
        guard let next = nextUnnamed(after: index, in: segments) else { dismiss(); return }
        history.append(Step(segments: segments, id: currentID))
        isBrowsing = true
        offer = nil
        bulk = false
        selection = []
        show(next)
    }

    /// Nimmt den letzten Schritt zurück; gibt es keinen, geht es einen Absatz zurück.
    private func back() {
        guard selection.isEmpty else { selection = []; return }
        guard history.isEmpty else { undo(); return }
        guard index > 0 else { return }
        isBrowsing = true
        offer = nil
        show(segments[index - 1].id)
    }

    private func show(_ id: UUID) {
        player.pause()
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { currentID = id }
    }

    private func undo() {
        guard let step = history.popLast() else { return }
        // Ein zurückgenommener Name darf noch einmal angeboten werden.
        offer = nil
        bulk = false
        selection = []
        hadOffer = false
        let hasChanged = step.segments != segments
        player.pause()
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
            segments = step.segments
            currentID = step.id
        }
        if hasChanged { onSave(step.segments) }
    }

    /// Der nächste Absatz ohne Namen; hinter dem letzten geht es vorn weiter.
    private func nextUnnamed(after index: Int, in list: [Segment]) -> UUID? {
        unnamed(after: index, in: list).first?.id
    }

    private func unnamed(after index: Int, in list: [Segment]) -> [Segment] {
        let order = Array(list.dropFirst(index + 1)) + Array(list.prefix(index))
        return order.filter { ($0.speaker ?? "").isEmpty }
    }
}

/// Zwei Griffe um ein Stück des Streifens und der Faden von dort zum Satz. Dunkel wie alles, was sich anfassen lässt.
struct BandGrips: View {
    let band: Band
    /// Von wo bis wo im Gespräch.
    let range: ClosedRange<Double>
    let lane: CGFloat
    /// Platz über und unter dem Streifen.
    let room: CGFloat
    private typealias P = AppRecipe.Palette

    var body: some View {
        Canvas { context, size in
            let height = BandRows(band, lane: lane).height + 2 * room
            let span = Self.frame(of: range, in: BandLayout(band), width: size.width)
            let frame = CGRect(x: span.lowerBound, y: 1, width: span.upperBound - span.lowerBound, height: height - 2)
            let path = ThreadPath.path(from: CGPoint(x: frame.midX, y: frame.maxY), turn: frame.maxY + 14, to: size.height - 4)
            context.stroke(path, with: .color(P.muted), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            context.stroke(Path(roundedRect: frame, cornerRadius: 6), with: .color(P.ink), lineWidth: 2)
            for x in [frame.minX, frame.maxX] {
                let grip = Path(roundedRect: CGRect(x: x - 4, y: frame.midY - 13, width: 8, height: 26), cornerRadius: 4)
                context.fill(grip, with: .color(P.ink))
                context.stroke(grip, with: .color(P.paper), lineWidth: 1.5)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Linke und rechte Kante: nie so eng, dass die Griffe das Stück verdecken, und nie am Rand abgeschnitten.
    nonisolated static func frame(of range: ClosedRange<Double>, in layout: BandLayout, width: CGFloat) -> ClosedRange<CGFloat> {
        let edge: CGFloat = 4, least: CGFloat = 24
        guard width > least + 2 * edge else { return 0...max(0, width) }
        let from = width * CGFloat(layout.position(of: range.lowerBound)) - 3, to = width * CGFloat(layout.position(of: range.upperBound)) + 2
        let half = max(least, to - from) / 2
        let left = min(max(edge, (from + to) / 2 - half), width - edge - least)
        return left...max(left + least, min(width - edge, left + 2 * half))
    }
}

/// Kapseln nebeneinander, was nicht passt, rutscht in die nächste Zeile.
struct ChipLayout: Layout {
    var spacing: CGFloat = 10
    /// Abstand der Zeilen; `nil` = wie zwischen den Kapseln.
    var rowSpacing: CGFloat?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320
        let places = arrange(subviews, width: width)
        return CGSize(width: width, height: places.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, place) in zip(subviews, arrange(subviews, width: bounds.width)) {
            subview.place(at: CGPoint(x: bounds.minX + place.minX, y: bounds.minY + place.minY), proposal: ProposedViewSize(place.size))
        }
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> [CGRect] {
        var result: [CGRect] = []
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0
        for subview in subviews {
            var size = subview.sizeThatFits(.unspecified)
            if size.width > width { size = subview.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
            if x > 0, x + size.width > width { x = 0; y += row + (rowSpacing ?? spacing); row = 0 }
            result.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            row = max(row, size.height)
        }
        return result
    }
}
