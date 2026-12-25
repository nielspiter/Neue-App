import SwiftUI
import PhotoCore

/// „Wer spricht?“: ein Absatz nach dem anderen. Oben der Streifen mit der Stelle und der Satz zum Anhören, unten in Daumennähe die
/// Namen. Ein Tipp auf einen Namen vergibt ihn und springt weiter. Drei Abkürzungen stehen immer an derselben Stelle unter den
/// Namen: nach dem ersten Namen einmal derselbe für alle übrigen Absätze, bei zwei Personen ab hier abwechselnd; wer über den
/// Streifen wischt, benennt mehrere auf einmal. Danach steht dort „Rückgängig“.
/// Was offen bleibt, ist kein Fehler: „Weiß ich nicht“ lässt den Absatz ohne Namen und kommt am Ende noch einmal darauf zurück,
/// „Später weiter“ schließt das Blatt; vergebene Namen sind schon gesichert, der Rest bleibt grau.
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
    /// So viele Absätze wurden gerade auf einmal benannt.
    @State private var bulk: Int?
    /// Der Nutzer geht mit den Pfeilen durch die Absätze: Nach einem Namen geht es weiter, statt das Blatt zu schließen.
    @State private var isBrowsing = false
    @State private var asksName = false
    @State private var newName = ""
    /// Wer einmal über den Streifen gewischt hat, braucht den Hinweis nicht mehr.
    @AppStorage("wortlaut.speaker.swiped") private var hasSwiped = false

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
                Text(T("speaker.progress", segments.count - openCount, segments.count))
                    .font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .quietText()
                threaded(current).padding(.top, 34)
                listenKey(current).padding(.leading, ThreadPath.indent).padding(.top, 20)
                if segments.count > 1 { stripNote.padding(.top, 14) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppRecipe.margin)
        }
    }

    /// Absätze ohne Namen.
    private var openCount: Int { segments.filter { ($0.speaker ?? "").isEmpty }.count }

    /// Der Faden führt vom Ring zu dem Satz, um den es geht.
    private func threaded(_ segment: Segment) -> some View {
        let middle = (segment.start + segment.end) / 2
        return VStack(alignment: .leading, spacing: 0) {
            strip(ring: middle)
            // Ein Satz ohne Anführungszeichen: Der Faden sagt schon, dass er dort gesprochen wurde.
            Text(TranscriptSearch.opening(segment.text, limit: 84))
                .font(AppRecipe.Typo.gantari(segment.text.count > 60 ? 24 : 32, .regular, relativeTo: .title)).foregroundStyle(P.ink)
                .lineSpacing(1)
                .quietText()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, ThreadPath.indent)
                .padding(.top, 34)
        }
        .overlay { ThreadCanvas(band: liveBand, ring: middle, lane: Self.lane, showsFlags: false, depth: 20) }
    }

    /// Niedrig genug, dass Titel und Reiter des Gesprächs dahinter zu sehen bleiben. (Der sichere Bereich unten kommt dazu.)
    private static let height: CGFloat = 620
    private static let lane: CGFloat = 14

    /// Unten in Daumennähe: die Namen, darunter die Abkürzung, darunter die leisen Knöpfe.
    private var choices: some View {
        VStack(alignment: .leading, spacing: 12) {
            names
            shortcut
            quietKeys
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
    }

    /// Gibt es gerade keine Abkürzung, bleibt ihr Platz frei: Die Namen rücken nie unter dem Daumen weg.
    @ViewBuilder
    private var shortcut: some View {
        if let bulk {
            wideKey(T("speaker.undo"), T("speaker.done", bulk), id: "speaker.undo", action: undo)
        } else if selection.isEmpty || isSelecting, let offer {
            wideKey(offer.text, Speaker.display(offer.name), id: "speaker.offer") { accept(offer) }
        } else if selection.isEmpty || isSelecting, let alternation {
            wideKey(T("speaker.alternate"), order(alternation), id: "speaker.alternate") { nameMany(alternation.segments) }
        } else if !typeSize.isAccessibilitySize {
            Color.clear.frame(height: 60)
        }
    }

    /// „Ich, Dr. Brandt, Ich …“
    private func order(_ alternation: Alternation) -> String {
        [alternation.first, alternation.second, alternation.first].map(Speaker.display).joined(separator: ", ") + " …"
    }

    private func wideKey(_ title: String, _ detail: String, id: String, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        return Button(action: action) {
            VStack(spacing: 0) {
                Text(title).font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                Text(detail).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14).padding(.vertical, 9)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(P.card, in: shape)
            .overlay { shape.strokeBorder(P.voice3, lineWidth: 1) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(id)
    }

    /// Zurück, neuer Name, weiß ich nicht. Passen sie nicht in eine Zeile, rückt der neue Name darüber.
    private var quietKeys: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                backKey
                Spacer(minLength: 0)
                if !asksFirstName {
                    newKey
                    Spacer(minLength: 0)
                }
                skipKey
            }
            VStack(alignment: .leading, spacing: 0) {
                if !asksFirstName { newKey }
                HStack(spacing: 12) { backKey; Spacer(minLength: 0); skipKey }
            }
            VStack(alignment: .leading, spacing: 0) {
                if !asksFirstName { newKey }
                skipKey
                backKey
            }
        }
        .quietText()
    }

    private var backKey: some View {
        quietKey(T("q.back"), isOn: !selection.isEmpty || !history.isEmpty || index > 0, action: back)
    }

    private var newKey: some View { quietKey(T("speaker.new"), isOn: true) { newName = ""; asksName = true } }

    private var skipKey: some View {
        quietKey(T("speaker.skip"), isOn: !isNamed || nextUnnamed(after: index, in: segments) != nil, action: skip)
            .accessibilityIdentifier("speaker.skip")
    }

    private func quietKey(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                .lineLimit(1).fixedSize()
                .frame(minWidth: 44, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isOn || chosen != nil)
        .opacity(isOn ? 1 : 0.25)
    }

    /// Der Streifen färbt sich schon beim Vergeben.
    private var liveBand: Band {
        var result = band
        result.spans = Band.spans(of: segments)
        return result
    }

    /// Der Streifen zum Wischen: Gewählte Stücke behalten ihre volle Farbe, die übrigen treten zurück.
    private func strip(ring: Double) -> some View {
        let band = liveBand
        let hits = segments.filter { selection.contains($0.id) }.map(\.start)
        return GeometryReader { geo in
            ConversationBand(band: band, ring: ring, hits: hits, lane: Self.lane, showsFlags: false)
                .contentShape(Rectangle().inset(by: -8))
                .gesture(DragGesture(minimumDistance: 12)
                    .updating($isSelecting) { _, isOn, _ in isOn = true }
                    .onChanged { select($0, width: geo.size.width) }
                    .onEnded { _ in
                        guard let first = selection.first else { return }
                        hasSwiped = true
                        bulk = nil
                        show(first)
                    })
        }
        .frame(height: ConversationBand.height(of: band, lane: Self.lane, showsFlags: false, hasRing: true))
        .disabled(chosen != nil)
    }

    /// Eine Zeile unter dem Streifen: was man hier tun kann oder wie viele Absätze gewählt sind. Immer gleich hoch.
    private var stripNote: some View {
        Text(T("speaker.swipe")).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(selection.isEmpty && !hasSwiped ? 1 : 0)
            // Wischen geht mit VoiceOver nicht; dort bleiben die Knöpfe.
            .accessibilityHidden(true)
            .overlay(alignment: .topLeading) {
                if !selection.isEmpty {
                    Text(T("speaker.selected", selection.count)).fontWeight(.semibold).monospacedDigit().foregroundStyle(P.ink)
                }
            }
            .font(.footnote)
            .quietText()
    }

    private func select(_ value: DragGesture.Value, width: CGFloat) {
        guard width > 0, chosen == nil else { return }
        let layout = BandLayout(liveBand)
        let touched = SpeakerScope.touched(from: layout.time(at: Double(value.startLocation.x / width)),
                                           to: layout.time(at: Double(value.location.x / width)), in: segments)
        if touched != selection { selection = touched }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(T("transcript.whoSpeaks"))
                .font(AppRecipe.Typo.gantari(28, .semibold, relativeTo: .title)).foregroundStyle(P.ink)
                .bigTitle()
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { dismiss() } label: {
                // Solange Absätze offen sind, sagt der Knopf, dass man wiederkommen kann.
                Text(openCount == 0 ? T("folders.done") : T("speaker.later"))
                    .font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                    .multilineTextAlignment(.trailing)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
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
                    .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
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

    private var names: some View {
        Group {
            if known.count <= 2, !typeSize.isAccessibilitySize {
                // Der häufigste Fall, zwei Personen: zwei große Tasten nebeneinander. Ist noch niemand benannt, fragt die eine nach
                // dem ersten Namen.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        if asksFirstName { firstNameChip(isWide: true) }
                        ForEach(known, id: \.self) { nameChip($0, isWide: true) }
                    }
                    chips
                }
            } else {
                chips
            }
        }
        .disabled(chosen != nil)
    }

    private var chips: some View {
        ChipLayout(spacing: 10) {
            if asksFirstName { firstNameChip(isWide: false) }
            ForEach(known, id: \.self) { nameChip($0, isWide: false) }
        }
    }

    /// Außer „Ich“ ist noch niemand bekannt.
    private var asksFirstName: Bool { known.count == 1 }

    private func firstNameChip(isWide: Bool) -> some View {
        chip(T("speaker.new"), voice: .first, isSelected: false, isWide: isWide) { newName = ""; asksName = true }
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

    private func chip(_ title: String, voice: Band.Voice, isSelected: Bool, isWide: Bool, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: isWide ? 22 : 26, style: .continuous)
        return Button(action: action) {
            HStack(spacing: 11) {
                RoundedRectangle(cornerRadius: 3).fill(isSelected ? P.paper : ConversationBand.color(voice)).frame(width: 16, height: 11)
                Text(title).font(AppRecipe.Typo.gantari(isWide ? 21 : 18, .semibold, relativeTo: .headline))
                    .multilineTextAlignment(.leading)
                    .lineLimit(isWide ? 1 : nil)
            }
            .foregroundStyle(isSelected ? P.paper : P.ink)
            .padding(.horizontal, isWide ? 12 : 20).padding(.vertical, 8)
            .frame(maxWidth: isWide ? .infinity : nil, minHeight: isWide ? 76 : 52)
            .background(isSelected ? P.ink : P.card, in: shape)
            .overlay { if !isSelected { shape.strokeBorder(P.voice3, lineWidth: 1) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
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
        let count = changedCount(changed)
        offer = nil
        apply(changed)
        bulk = count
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
        bulk = nil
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
        bulk = nil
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
        bulk = nil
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
