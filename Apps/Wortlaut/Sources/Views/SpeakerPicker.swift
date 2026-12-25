import SwiftUI
import PhotoCore

/// „Wer spricht?“: ein Absatz nach dem anderen. Oben der Streifen mit der Stelle, der Satz zum Anhören und die nächsten Absätze,
/// unten die Namen.
/// Ein Tipp auf einen Namen vergibt ihn und springt weiter. Danach steht einmal das Angebot da, denselben Namen auch für die
/// übrigen Absätze zu nehmen. (Die App erkennt Stimmen nicht selbst; das sagt der Einstieg.)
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
                ConversationBand(band: liveBand, pointer: current.start, lane: 12, showsFlags: false, separatesOthers: true)
                    .padding(.top, 10)
                quote(current).padding(.top, 24)
                if isNamed, offer == nil { removeButton.padding(.top, 14) }
                let next = Array(unnamed(after: index, in: segments).prefix(upcoming))
                if !next.isEmpty { preview(next).padding(.top, 26) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppRecipe.margin)
        }
    }

    /// Unten in Daumennähe: das Angebot und die Namen.
    private var choices: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let offer { offerButton(offer) }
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
                    Text(segment.text).font(.body).lineLimit(1)
                }
                .foregroundStyle(P.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 15)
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

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(T("transcript.whoSpeaks"))
                .font(AppRecipe.Typo.gantari(28, .semibold, relativeTo: .title)).foregroundStyle(P.ink)
                .bigTitle()
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { dismiss() } label: {
                Text(T("folders.done"))
                    .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.brick)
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
        let voices = Band.voices(in: segments)
        return ChipLayout(spacing: 10) {
            ForEach(known, id: \.self) { name in
                chip(Speaker.display(name), voice: Speaker.isMe(name) ? .me : voices[name] ?? .first,
                     isSelected: (chosen ?? current?.speaker) == name) { pick(name) }
            }
            chip(T("speaker.new"), voice: nil, isSelected: false) { newName = ""; asksName = true }
        }
        .disabled(chosen != nil)
    }

    private func chip(_ title: String, voice: Band.Voice?, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let voice {
                    RoundedRectangle(cornerRadius: 3).fill(isSelected ? P.onBrick : ConversationBand.color(voice)).frame(width: 16, height: 8)
                } else {
                    Image(systemName: "plus").font(.system(size: 16, weight: .semibold))
                }
                Text(title).font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline))
                    .multilineTextAlignment(.leading)
            }
            .foregroundStyle(isSelected ? P.onBrick : P.ink)
            .padding(.horizontal, 20).padding(.vertical, 8)
            .frame(minHeight: 52)
            .background(isSelected ? P.brick : P.card, in: Capsule())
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
                Text(offer.text).font(.body).foregroundStyle(P.brick)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 6)
            .padding(.leading, 15)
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

    /// Eine Zeile: „Noch 30 Absätze offen“, zurück, weiter.
    private var steps: some View {
        HStack(spacing: 4) {
            let open = segments.filter { ($0.speaker ?? "").isEmpty }.count
            if open > 0 {
                Text(open == 1 ? T("speaker.open.one") : T("speaker.open", open))
                    .font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            arrow("chevron.left", T("q.back"), isOn: !history.isEmpty || index > 0, action: back)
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

    /// Das Angebot nach dem ersten Namen: alle Absätze dieses Sprechers (Umbenennung) oder alle danach ohne Namen.
    private func makeOffer(_ name: String, for segment: Segment, wasNamed: Bool) -> Offer? {
        guard !hadOffer else { return nil }
        let count = SpeakerScope.others(of: segment.id, scope: wasNamed ? .sameName : .unnamedAfter, in: segments)
        guard count > 0 else { return nil }
        let text = wasNamed ? T("speaker.everywhere") : count == 1 ? T("speaker.rest.one") : T("speaker.rest", count)
        return Offer(name: name, text: text,
                     segments: SpeakerScope.assign(name, to: segment.id, scope: wasNamed ? .sameName : .unnamedAfter, in: segments))
    }

    private func accept(_ accepted: Offer) {
        let wasCorrection = isNamed
        offer = nil
        apply(accepted.segments)
        if !wasCorrection || isBrowsing, let next = nextUnnamed(after: index, in: accepted.segments) { show(next) } else { dismiss() }
    }

    private func removeName() {
        guard let current else { return }
        apply(SpeakerScope.assign(nil, to: current.id, scope: .one, in: segments))
    }

    private func apply(_ changed: [Segment]) {
        history.append(Step(segments: segments, id: currentID))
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
        show(next)
    }

    /// Nimmt den letzten Schritt zurück; gibt es keinen, geht es einen Absatz zurück.
    private func back() {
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
