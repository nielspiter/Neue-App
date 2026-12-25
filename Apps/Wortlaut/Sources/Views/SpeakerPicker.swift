import SwiftUI
import PhotoCore

/// „Wer spricht?“: ein Absatz nach dem anderen. Oben der Streifen mit der Stelle, der Satz zum Anhören und die nächsten Absätze,
/// unten die Namen.
/// Ein Tipp auf einen Namen vergibt ihn und springt weiter. Drei Abkürzungen: nach dem ersten Namen einmal derselbe für alle
/// übrigen Absätze, bei zwei Personen ab hier abwechselnd, und wer über den Streifen wischt, benennt mehrere auf einmal. Danach
/// steht „Rückgängig“ da. (Die App erkennt Stimmen nicht selbst; das sagt der Einstieg.)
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
                        page(upcoming: 0)
                        choices.padding(.top, 24)
                    }
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
            } else {
                // So viele der nächsten Absätze, wie ganz hineinpassen; nie eine angeschnittene Zeile.
                ViewThatFits(in: .vertical) {
                    page(upcoming: 3)
                    page(upcoming: 2)
                    page(upcoming: 1)
                    page(upcoming: 0)
                    ScrollView { page(upcoming: 0).padding(.bottom, 16) }
                }
                .frame(maxHeight: .infinity, alignment: .top)
                choices
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    .background(P.paper)
                    .overlay(alignment: .top) { Rectangle().fill(P.line).frame(height: 1) }
            }
        }
        .padding(.top, 18)
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(640), .large])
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

    /// Die Stelle im Gespräch, der Satz und was danach kommt.
    @ViewBuilder
    private func page(upcoming: Int) -> some View {
        if let current {
            VStack(alignment: .leading, spacing: 0) {
                steps
                threaded(current).padding(.top, 10)
                if segments.count > 1 { stripNote.padding(.top, 14) }
                if isNamed, offer == nil, bulk == nil, selection.isEmpty || isSelecting { removeButton.padding(.top, 14) }
                let next = Array(unnamed(after: index, in: segments).prefix(upcoming))
                if !next.isEmpty { preview(next).padding(.top, 26) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppRecipe.margin)
        }
    }

    /// Der Faden führt vom Ring zu dem Satz, um den es geht.
    private func threaded(_ segment: Segment) -> some View {
        let middle = (segment.start + segment.end) / 2
        return VStack(alignment: .leading, spacing: 0) {
            strip(ring: middle)
            quote(segment)
                .padding(.leading, ThreadPath.indent)
                .padding(.top, 26)
        }
        .overlay { ThreadCanvas(band: liveBand, ring: middle, lane: Self.lane, showsFlags: false, separatesOthers: true) }
    }

    private static let lane: CGFloat = 12

    /// Unten in Daumennähe: das Angebot und die Namen.
    private var choices: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let bulk {
                undoRow(bulk)
            } else if selection.isEmpty || isSelecting {
                if let offer { offerButton(offer) } else if let alternation { alternateButton(alternation) }
            }
            names
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
    }

    /// Die nächsten Absätze ohne Namen, je eine ruhige Zeile.
    private func preview(_ next: [Segment]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("speaker.next")).font(.subheadline.weight(.semibold)).foregroundStyle(P.muted)
            ForEach(next) { segment in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(TimeText.clock(segment.start)).font(.subheadline).monospacedDigit()
                    // Ganze Wörter: Der Platz reicht für zwei Zeilen, `ViewThatFits` zeigt sonst einen Absatz weniger.
                    Text(TranscriptSearch.opening(segment.text, limit: 64)).font(.body)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(P.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, ThreadPath.indent)
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 1.5).fill(ConversationBand.color(.unknown)).frame(width: 3)
                }
            }
        }
        .accessibilityElement(children: .combine)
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
            ConversationBand(band: band, ring: ring, hits: hits, lane: Self.lane, showsFlags: false, separatesOthers: true)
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
        .frame(height: ConversationBand.height(lane: Self.lane, showsFlags: false, hasRing: true))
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
                Text(T("folders.done"))
                    .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func quote(_ segment: Segment) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        return layout {
            Button {
                if player.isPlaying { player.pause() } else { player.play(from: segment.start, until: segment.end) }
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 18)).foregroundStyle(P.ink)
                    .frame(width: 44, height: 44)
                    .background(P.card, in: Circle())
                    .overlay(Circle().stroke(P.line, lineWidth: 1))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(!player.hasAudio)
            .opacity(player.hasAudio ? 1 : 0.4)
            .accessibilityLabel(player.isPlaying ? T("player.pause") : T("transcript.playFrom", TimeText.clock(segment.start)))
            VStack(alignment: .leading, spacing: 2) {
                Text(TimeText.clock(segment.start)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                Text(AppLanguageChoice.quoted(TranscriptSearch.opening(segment.text, limit: 110)))
                    .font(AppRecipe.Typo.gantari(24, .regular, relativeTo: .title2)).foregroundStyle(P.ink)
                    .lineSpacing(2)
                    // Der Satz bleibt kleiner als die Überschrift.
                    .quietText()
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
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
            if known.count == 2, !typeSize.isAccessibilitySize {
                // Der häufigste Fall, zwei Personen: zwei große Tasten nebeneinander, der neue Name leise darunter.
                ViewThatFits(in: .horizontal) {
                    VStack(spacing: 4) {
                        HStack(spacing: 10) { ForEach(known, id: \.self) { nameChip($0, isWide: true) } }
                        Button { newName = ""; asksName = true } label: {
                            Label(T("speaker.new"), systemImage: "plus").font(.body.weight(.semibold)).foregroundStyle(P.ink)
                                .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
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
            ForEach(known, id: \.self) { nameChip($0, isWide: false) }
            chip(T("speaker.new"), voice: nil, isSelected: false) { newName = ""; asksName = true }
        }
    }

    private func nameChip(_ name: String, isWide: Bool) -> some View {
        chip(Speaker.display(name), voice: Speaker.isMe(name) ? .me : Band.voices(in: segments)[name] ?? .first,
             isSelected: (chosen ?? (selection.isEmpty ? current?.speaker : nil)) == name, isWide: isWide) { pick(name) }
    }

    private func chip(_ title: String, voice: Band.Voice?, isSelected: Bool, isWide: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let voice {
                    RoundedRectangle(cornerRadius: 3).fill(isSelected ? P.paper : ConversationBand.color(voice)).frame(width: 16, height: 8)
                } else {
                    Image(systemName: "plus").font(.system(size: 16, weight: .semibold))
                }
                Text(title).font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline))
                    .multilineTextAlignment(.leading)
                    .lineLimit(isWide ? 1 : nil)
            }
            .foregroundStyle(isSelected ? P.paper : P.ink)
            .padding(.horizontal, isWide ? 12 : 20).padding(.vertical, 8)
            .frame(maxWidth: isWide ? .infinity : nil, minHeight: isWide ? 60 : 52)
            .background(isSelected ? P.ink : P.card, in: Capsule())
            .overlay { if !isSelected { Capsule().stroke(P.line, lineWidth: 1) } }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: Angebot

    /// „Dr. Brandt: Auch für die 29 Absätze danach“.
    private func offerButton(_ offer: Offer) -> some View {
        let voice = Band.voices(in: offer.segments)[offer.name] ?? .first
        return Button { accept(offer) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(Speaker.display(offer.name)).font(.subheadline.weight(.semibold)).foregroundStyle(P.ink)
                Text(offer.text).font(.body).underline().foregroundStyle(P.ink)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 6)
            .padding(.leading, ThreadPath.indent)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5).fill(ConversationBand.color(voice)).frame(width: 3).padding(.vertical, 6)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("speaker.offer")
    }

    /// Bei genau zwei Personen: die übrigen Absätze im Wechsel, beginnend mit dem, der eben nicht sprach.
    private var alternation: Alternation? {
        // Während ein Name kurz gefüllt steht, gilt schon der nächste Absatz; so bleibt die Zeile ruhig stehen.
        guard let start = isNamed ? nextUnnamed(after: index, in: segments) : current?.id,
              let changed = SpeakerScope.alternating(from: start, in: segments), changedCount(changed) > 1,
              let first = changed.first(where: { $0.id == start })?.speaker,
              let second = SpeakerScope.names(in: changed).first(where: { $0 != first }) else { return nil }
        return Alternation(first: first, second: second, segments: changed)
    }

    /// „Ich, Dr. Brandt, Ich …“ und darunter „Ab hier abwechselnd“.
    private func alternateButton(_ alternation: Alternation) -> some View {
        let first = alternation.first, second = alternation.second
        let voices = Band.voices(in: alternation.segments)
        let order = [first, second, first].map(Speaker.display).joined(separator: ", ") + " …"
        return Button { nameMany(alternation.segments) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(order).font(.subheadline.weight(.semibold)).foregroundStyle(P.ink)
                Text(T("speaker.alternate")).font(.body).underline().foregroundStyle(P.ink)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 6)
            .padding(.leading, ThreadPath.indent)
            .overlay(alignment: .leading) {
                VStack(spacing: 2) {
                    ForEach(0..<4, id: \.self) { piece in
                        RoundedRectangle(cornerRadius: 1.5).fill(ConversationBand.color(voices[piece % 2 == 0 ? first : second] ?? .first))
                    }
                }
                .frame(width: 3).padding(.vertical, 6)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("speaker.alternate")
    }

    /// Nach einem Schritt für viele Absätze: wie viele es waren, und zurück mit einem Tipp.
    private func undoRow(_ count: Int) -> some View {
        Button(action: undo) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("speaker.done", count)).font(.subheadline.weight(.semibold)).monospacedDigit().foregroundStyle(P.ink)
                Text(T("speaker.undo")).font(.body).underline().foregroundStyle(P.ink)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("speaker.undo")
    }

    private var removeButton: some View {
        Button(action: removeName) {
            Text(T("speaker.remove")).font(.body).foregroundStyle(P.danger)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
    }

    // MARK: Weiter und zurück

    /// Eine Zeile: „18 von 48 Absätzen benannt“, zurück, weiter.
    private var steps: some View {
        HStack(spacing: 4) {
            Text(T("speaker.progress", segments.filter { !($0.speaker ?? "").isEmpty }.count, segments.count))
                .font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            arrow("chevron.left", T("q.back"), isOn: !selection.isEmpty || !history.isEmpty || index > 0, action: back)
            arrow("chevron.right", T("speaker.skip"), isOn: nextUnnamed(after: index, in: segments) != nil, action: skip)
        }
        .quietText()
    }

    private func arrow(_ symbol: String, _ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.body.weight(.semibold)).foregroundStyle(P.ink)
                .iconSize()
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isOn || chosen != nil)
        .opacity(isOn ? 1 : 0.25)
        .accessibilityLabel(title)
    }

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

    private func skip() {
        guard let next = nextUnnamed(after: index, in: segments) else { return }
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
