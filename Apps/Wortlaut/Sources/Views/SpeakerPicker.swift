import SwiftUI
import PhotoCore

/// „Wer spricht?“: ein Absatz nach dem anderen. Zu sehen sind der Satz, „Anhören“ und die Namen als große Tasten in Daumennähe.
/// Ein Tipp vergibt den Namen und springt weiter. Im Streifen ist der Absatz kräftiger, von ihm läuft der Faden zum Satz; ein Tipp in
/// den Streifen geht zu einem anderen Absatz.
/// Eine Seite, eine Frage: „Ab hier abwechselnd“ (benennt bei zwei Personen den ganzen Rest) erscheint erst, wenn hier schon zwei Absätze
/// einen Namen bekommen haben. Vorher steht es wie „Mehrere Absätze zuordnen“ im Menü oben. Letzteres ist ein eigener Schritt: zwei Griffe
/// im Streifen, der nächste Name gilt für alles dazwischen; der Pfeil führt zurück zum einzelnen Absatz.
/// „Weiß ich nicht“ lässt den Absatz ohne Namen und kommt am Ende noch einmal darauf zurück. Der Pfeil oben geht einen Schritt zurück.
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
    /// Der Schritt „Mehrere Absätze zuordnen“ mit den Griffen im Streifen.
    @State private var isMany = false
    /// Dort zwischen den Griffen: Der nächste Name gilt für alle. Sonst leer.
    @State private var selection: [UUID] = []
    /// Solange der Finger wischt, ändert sich die Höhe der Seite nicht, sonst bräche die Geste ab.
    @GestureState private var isSelecting = false
    /// Das feste Ende beim Ziehen: der Absatz am anderen Griff.
    @State private var anchor: Double?
    /// Gerade wurden mehrere Absätze auf einmal benannt: Dann steht „Rückgängig“ an der Stelle der Abkürzung.
    @State private var bulk = false
    /// Der Nutzer geht mit den Pfeilen durch die Absätze: Nach einem Namen geht es weiter, statt das Blatt zu schließen.
    @State private var isBrowsing = false
    @State private var asksName = false
    @State private var newName = ""
    /// So viele Absätze waren beim Öffnen ohne Namen.
    @State private var openAtStart: Int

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
        let open = segments.filter { ($0.speaker ?? "").isEmpty }.count
        #if DEBUG
        // Nur für Bildschirmfotos: `-shotTurns YES` zeigt die Seite nach den ersten zwei Namen, `-shotGrips YES` vier gewählte Absätze.
        let defaults = UserDefaults.standard
        _openAtStart = State(initialValue: open + (defaults.bool(forKey: "shotTurns") ? Self.namesBeforeTurns : 0))
        if defaults.bool(forKey: "shotGrips"), let first = segments.firstIndex(where: { $0.id == start.id }) {
            _isMany = State(initialValue: true)
            _selection = State(initialValue: segments[first...].prefix(4).map(\.id))
        }
        #else
        _openAtStart = State(initialValue: open)
        #endif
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
                threaded(current).padding(.top, 14)
                listenKey(current).padding(.leading, ThreadPath.indent).padding(.top, 20)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppRecipe.margin)
        }
    }

    /// Absätze ohne Namen.
    private var openCount: Int { segments.filter { ($0.speaker ?? "").isEmpty }.count }

    /// Der Faden führt vom Absatz im Streifen zu seinem Satz, auch wenn mehrere gewählt sind.
    private func threaded(_ segment: Segment) -> some View {
        let band = liveBand
        return VStack(alignment: .leading, spacing: 0) {
            strip
            // Ein Satz ohne Anführungszeichen: Der Faden sagt schon, dass er dort gesprochen wurde.
            Text(TranscriptSearch.opening(segment.text, limit: 84))
                .typo(segment.text.count > 60 ? 24 : 30, .regular, relativeTo: .title).foregroundStyle(P.ink)
                .lineSpacing(1)
                .quietText()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, ThreadPath.indent)
                .padding(.top, 36)
        }
        .overlay {
            BandGrips(band: band, sentence: segment.start...max(segment.start, segment.end), grips: isMany ? grips(segment) : nil,
                      lane: Self.lane, room: Self.gripRoom)
        }
    }

    /// Was gerade benannt wird: der Absatz oder alle zwischen den gezogenen Griffen.
    private func grips(_ segment: Segment) -> ClosedRange<Double> {
        let chosen = segments.filter { selection.contains($0.id) }
        let from = chosen.map(\.start).min() ?? segment.start, to = chosen.map(\.end).max() ?? segment.end
        return from...max(from, to)
    }

    /// Nach so vielen Namen wird „Ab hier abwechselnd“ angeboten.
    private static let namesBeforeTurns = 2
    /// Niedrig genug, dass Titel und Reiter des Gesprächs dahinter zu sehen bleiben. (Der sichere Bereich unten kommt dazu.)
    private static let height: CGFloat = 604
    private static let lane: CGFloat = 14
    /// Platz für die Griffe: Sie stehen über dem Streifen und verdecken keinen Absatz.
    private static let gripRoom: CGFloat = 20
    private static let gripFoot: CGFloat = 4

    /// Unten in Daumennähe: die Namen, darunter „Neuer Name“ und „Weiß ich nicht“. Alles, was wechselt, steht über den Namen: So rücken
    /// sie nie unter dem Daumen weg.
    private var choices: some View {
        VStack(alignment: .leading, spacing: 8) {
            if isMany {
                Text(T("speaker.grips")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .quietText()
                    .padding(.bottom, 4)
            } else {
                more
            }
            names
            quietKeys
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
    }

    private var stacked: AnyLayout {
        typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 16))
    }

    private var quietKeys: some View {
        let isLast = isNamed && nextUnnamed(after: index, in: segments) == nil
        return stacked {
            if hasTwoKeys, known.count == 2 {
                quietKey(T("speaker.new"), symbol: "plus", id: "speaker.new") { newName = ""; asksName = true }
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            if isMany {
                if bulk { undoKey }
            } else {
                quietKey(T("speaker.skip"), id: "speaker.skip", action: skip)
                    .disabled(isLast)
                    .opacity(isLast ? 0.25 : 1)
                // Neben Titel und Kreuz ist bei sehr großer Schrift kein Platz für das Menü; dann steht hier, was darin stünde.
                if typeSize.isAccessibilitySize, !showsTurns, let alternation {
                    quietKey(T("speaker.alternate"), symbol: "arrow.left.arrow.right", id: "speaker.alternate") { nameMany(alternation.segments) }
                }
                if typeSize.isAccessibilitySize, segments.count > 1 {
                    quietKey(T("speaker.many"), symbol: "arrow.left.and.right", id: "speaker.many", action: startMany)
                }
            }
        }
        .frame(minHeight: typeSize.isAccessibilitySize ? 0 : 48)
        .quietText()
    }

    private var undoKey: some View { quietKey(T("speaker.undo"), id: "speaker.undo", action: undo) }

    /// Über den Namen: „Rückgängig“ nach vielen Namen auf einmal oder ein Vorschlag für viele Absätze, sonst nichts.
    @ViewBuilder
    private var more: some View {
        if bulk {
            undoKey
        } else if let offer {
            suggestion(offer.text, detail: Speaker.display(offer.name), id: "speaker.offer") { accept(offer) }.padding(.bottom, 4)
        } else if showsTurns, let alternation {
            let detail = T("speaker.alternate.how", order(alternation))
            suggestion(T("speaker.alternate"), detail: detail, id: "speaker.alternate") { nameMany(alternation.segments) }.padding(.bottom, 4)
        }
    }

    private var showsTurns: Bool { openAtStart - openCount >= Self.namesBeforeTurns }

    /// Was über den einen Satz hinausgeht. Der Kopf sagt, wie weit man ist.
    private var menu: some View {
        Menu {
            Section(T("speaker.progress", segments.count - openCount, segments.count)) {
                if let alternation {
                    Button(T("speaker.alternate"), systemImage: "arrow.left.arrow.right") { nameMany(alternation.segments) }
                }
                Button(T("speaker.many"), systemImage: "arrow.left.and.right", action: startMany)
            }
        } label: {
            HeadIcon(symbol: "ellipsis")
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityLabel(T("common.more"))
        .accessibilityIdentifier("speaker.more")
    }

    /// Die Griffe stehen zuerst um den Absatz, der gerade gefragt ist.
    private func startMany() {
        guard let current, chosen == nil else { return }
        Haptics.tick()
        offer = nil
        bulk = false
        withAnimation(quick) {
            isMany = true
            selection = [current.id]
        }
    }

    private var quick: Animation? { reduceMotion ? nil : .easeOut(duration: 0.18) }

    /// Ein Vorschlag für viele Absätze auf einmal; die zweite Zeile sagt, was dann passiert.
    private func suggestion(_ title: String, detail: String, id: String, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).typo(17, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                Text(detail).font(.subheadline).foregroundStyle(P.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(P.card, in: shape)
            .overlay(shape.strokeBorder(P.voice3, lineWidth: 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .quietText()
        .disabled(chosen != nil)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(id)
    }

    /// „Ich, Dr. Brandt, Ich …“
    private func order(_ alternation: Alternation) -> String {
        [alternation.first, alternation.second, alternation.first].map(Speaker.display).joined(separator: ", ") + " …"
    }

    private func quietKey(_ title: String, symbol: String? = nil, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let symbol { Image(systemName: symbol).font(.system(size: 14, weight: .semibold)).accessibilityHidden(true) }
                // Zwei Zeilen passen in die feste Höhe.
                Text(title).typo(16, .medium, relativeTo: .callout)
                    .multilineTextAlignment(.leading)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(P.ink)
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

    /// Der Streifen: Das Stück des Absatzes ist kräftiger, ein Tipp geht zu einem anderen. Bei mehreren Absätzen lassen sich die Griffe
    /// ziehen, und alles außerhalb tritt zurück.
    private var strip: some View {
        let band = liveBand
        let hits = segments.filter { selection.contains($0.id) }.map(\.start)
        return GeometryReader { geo in
            ConversationBand(band: band, hits: hits, focus: current?.start, lane: Self.lane, showsFlags: false)
                .padding(.top, Self.gripRoom)
                .padding(.bottom, Self.gripFoot)
                .contentShape(Rectangle().inset(by: -8))
                .gesture(gripDrag(width: geo.size.width), including: isMany ? .all : .subviews)
                .onChange(of: isSelecting) { _, isOn in if !isOn { anchor = nil } }
                .onTapGesture { place in touch(place.x, width: geo.size.width) }
        }
        .frame(height: ConversationBand.height(of: band, lane: Self.lane, showsFlags: false, hasRing: false) + Self.gripRoom + Self.gripFoot)
        .disabled(chosen != nil)
    }

    private func gripDrag(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .updating($isSelecting) { _, isOn, _ in isOn = true }
            .onChanged { select($0, width: width) }
            .onEnded { _ in
                anchor = nil
                guard let first = selection.first else { return }
                bulk = false
                show(first)
            }
    }

    /// Ein Tipp geht zu diesem Absatz (bei mehreren mit den Griffen darum); dicht daneben oder in einer Pause bleibt es der jetzige.
    private func touch(_ x: CGFloat, width: CGFloat) {
        guard width > 0, chosen == nil, let current else { return }
        let layout = BandLayout(liveBand)
        let time = layout.time(at: Double(x / width))
        let isHere = selection.count < 2 && isAtGrips(x, of: current, in: layout, width: width)
        let id = isHere ? current.id : segments.first { $0.start <= time && time < $0.end }?.id ?? current.id
        guard isMany || id != current.id else { return }
        Haptics.tick()
        bulk = false
        offer = nil
        if isMany { withAnimation(quick) { selection = [id] } }
        guard id != current.id else { return }
        isBrowsing = true
        show(id)
    }

    private func select(_ value: DragGesture.Value, width: CGFloat) {
        guard width > 0, chosen == nil else { return }
        let layout = BandLayout(liveBand)
        let from = anchor ?? fixedEnd(value.startLocation.x, in: layout, width: width)
        anchor = from
        let touched = SpeakerScope.touched(from: from, to: layout.time(at: Double(value.location.x / width)), in: segments)
        if touched != selection { selection = touched }
    }

    /// Wer einen Griff anfasst, bewegt ihn; der Absatz am anderen Griff bleibt dabei.
    private func fixedEnd(_ x: CGFloat, in layout: BandLayout, width: CGFloat) -> Double {
        guard let current else { return 0 }
        let chosen = segments.filter { selection.contains($0.id) }
        if let first = chosen.first, let last = chosen.last {
            let edges = BandGrips.edges(of: first.start...max(first.start, last.end), in: layout, width: width)
            let left = abs(x - edges.lowerBound), right = abs(x - edges.upperBound)
            if min(left, right) < 24 {
                let kept = left < right ? last : first
                return (kept.start + kept.end) / 2
            }
        }
        // Dicht am jetzigen Absatz angefasst: Er gehört immer dazu.
        return isAtGrips(x, of: current, in: layout, width: width) ? (current.start + current.end) / 2 : layout.time(at: Double(x / width))
    }

    private func isAtGrips(_ x: CGFloat, of segment: Segment, in layout: BandLayout, width: CGFloat) -> Bool {
        let frame = BandGrips.frame(of: segment.start...max(segment.start, segment.end), in: layout, width: width)
        return x > frame.lowerBound - 18 && x < frame.upperBound + 18
    }

    private var header: some View {
        let canGoBack = isMany || !selection.isEmpty || !history.isEmpty || index > 0
        return HStack(spacing: 14) {
            Button(action: back) { HeadIcon(symbol: "chevron.left") }
                .buttonStyle(.plain)
                .disabled(!canGoBack || chosen != nil)
                .opacity(canGoBack ? 1 : 0.25)
                .accessibilityLabel(T("q.back"))
                .accessibilityIdentifier("speaker.back")
            VStack(alignment: .leading, spacing: 0) {
                Text(isMany ? T("speaker.many") : T("transcript.whoSpeaks"))
                    .typo(isMany ? 18 : 24, .semibold, relativeTo: .title2).foregroundStyle(P.ink)
                    .bigTitle()
                    .frame(minHeight: 29, alignment: .leading)
                    .accessibilityValue(isMany ? "" : T("speaker.progress", segments.count - openCount, segments.count))
                // Wie weit man ist, zeigt der Streifen; mit den Griffen zählt hier eine Zeile die gewählten Absätze.
                if isMany {
                    Text(T("speaker.selected", selection.count))
                        .font(.subheadline).monospacedDigit().foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .quietText()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            if !isMany, !typeSize.isAccessibilitySize, segments.count > 1 { menu.padding(.trailing, -4) }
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
        if hasTwoKeys {
            // Der häufigste Fall, zwei Personen: zwei große Tasten nebeneinander. Fehlt der andere Name noch, ist er die erste Taste.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    if known.count == 1 { newNameChip(isWide: true) }
                    ForEach(known, id: \.self) { nameChip($0, isWide: true) }
                }
                chips(withNew: known.count == 1)
            }
        } else {
            chips(withNew: true)
        }
    }

    private var hasTwoKeys: Bool { known.count <= 2 && !typeSize.isAccessibilitySize }

    private func chips(withNew: Bool) -> some View {
        ChipLayout(spacing: 10) {
            ForEach(known, id: \.self) { nameChip($0, isWide: false) }
            if withNew { newNameChip(isWide: false) }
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
            .frame(maxWidth: isWide ? .infinity : nil, minHeight: isWide ? 76 : 52)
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
        // Während ein Name kurz gefüllt steht, gilt schon der nächste Absatz; so bleibt die Zeile ruhig stehen. „Ab hier“ gibt es sonst nur
        // an einem Absatz ohne Namen.
        guard !isNamed || chosen != nil, let start = isNamed ? nextUnnamed(after: index, in: segments) : current?.id,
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

    /// Vergibt den Namen für alle Absätze zwischen den Griffen.
    private func nameSelection(_ name: String) {
        guard chosen == nil else { return }
        let changed = SpeakerScope.assign(name, to: selection, in: segments)
        guard changedCount(changed) > 0 else { return }
        chosen = name
        nameMany(changed)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.35))
            chosen = nil
        }
    }

    /// Ein Schritt für viele Absätze. Das Blatt bleibt offen, damit „Rückgängig“ zu sehen ist, auch wenn alles benannt ist. Sind noch
    /// Absätze offen, stehen die Griffe schon am nächsten.
    private func nameMany(_ changed: [Segment]) {
        offer = nil
        apply(changed)
        bulk = true
        let next = nextUnnamed(after: index, in: changed)
        if let next { show(next) }
        if let next, isMany { selection = [next] } else { isMany = false; selection = [] }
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

    /// Aus „Mehrere Absätze zuordnen“ zurück zum einzelnen Absatz. Sonst nimmt der Pfeil den letzten Schritt zurück; gibt es keinen,
    /// geht es einen Absatz zurück.
    private func back() {
        guard !isMany else { withAnimation(quick) { isMany = false; selection = [] }; return }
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
        selection = isMany ? [step.id] : []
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

/// Der Faden von einem Absatz im Streifen zu seinem Satz. Sind mehrere Absätze dran, stehen links und rechts davon zwei Griffe,
/// dunkel wie alles, was sich anfassen lässt: ihre Linien genau in den Lücken, die Fähnchen über dem Streifen nach außen.
/// So ist kein Nachbar angeschnitten. Der Faden bleibt bei dem einen Absatz, dessen Satz darunter steht.
struct BandGrips: View {
    let band: Band
    /// Der Absatz, dessen Satz zu lesen ist.
    let sentence: ClosedRange<Double>
    /// Von wo bis wo die Griffe stehen; `nil` = keine.
    let grips: ClosedRange<Double>?
    let lane: CGFloat
    /// Platz über dem Streifen.
    let room: CGFloat
    private typealias P = AppRecipe.Palette
    /// So weit darf ein Griff am Rand über den Streifen hinausstehen.
    private static let overhang: CGFloat = 14

    var body: some View {
        Canvas { context, size in
            context.translateBy(x: Self.overhang, y: 0)
            let layout = BandLayout(band), width = size.width - 2 * Self.overhang
            drawThread(layout, width: width, height: size.height, in: context)
            if let grips { drawGrips(Self.edges(of: grips, in: layout, width: width), in: context) }
        }
        .padding(.horizontal, -Self.overhang)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func drawThread(_ layout: BandLayout, width: CGFloat, height: CGFloat, in context: GraphicsContext) {
        let rows = BandRows(band, lane: lane)
        let voice = band.voice(at: (sentence.lowerBound + sentence.upperBound) / 2) ?? .unknown
        let edges = Self.edges(of: sentence, in: layout, width: width)
        let start = CGPoint(x: (edges.lowerBound + edges.upperBound) / 2, y: room + rows.top(of: voice) + rows.lane - 1)
        let path = ThreadPath.path(from: start, turn: room + rows.height + 16, to: height - 4)
        let style = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
        context.stroke(path, with: .color(ConversationBand.ringColor(voice)), style: style)
    }

    private func drawGrips(_ edges: ClosedRange<CGFloat>, in context: GraphicsContext) {
        let foot = room + BandRows(band, lane: lane).height
        for (x, isLeft) in [(edges.lowerBound, true), (edges.upperBound, false)] {
            context.fill(Path(CGRect(x: x - 1, y: 2, width: 2, height: foot + 2)), with: .color(P.ink))
            let grip = CGRect(x: isLeft ? x - 11 : x - 1, y: 0, width: 12, height: 16)
            context.fill(Path(roundedRect: grip, cornerRadius: 4), with: .color(P.ink))
        }
    }

    /// Wo die Linien stehen: in den Lücken links und rechts der gewählten Stücke.
    nonisolated static func edges(of range: ClosedRange<Double>, in layout: BandLayout, width: CGFloat) -> ClosedRange<CGFloat> {
        let from = width * CGFloat(layout.position(of: range.lowerBound)) - 1, to = width * CGFloat(layout.position(of: range.upperBound)) - 0.9
        return from...max(from + 2, to)
    }

    /// Wo ein Finger die Griffe trifft: nie enger als 24 Punkt und nie außerhalb des Streifens.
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
