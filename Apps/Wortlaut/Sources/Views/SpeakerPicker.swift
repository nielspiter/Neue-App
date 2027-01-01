import SwiftUI
import PhotoCore

/// „Wer spricht?“: das Gespräch als Liste, je Absatz Uhrzeit und Satz. Einer ist gewählt und lässt sich anhören; ein Tipp auf einen Namen
/// unten vergibt ihn, und die Liste rückt zum nächsten Absatz ohne Namen. Ein Tipp auf einen anderen Satz wählt ihn.
/// Mit „Mehrere wählen“ bekommt jede Zeile einen Haken; „Alle dazwischen wählen“ füllt auf. Sind zwei Personen
/// benannt, fragt das Blatt nach der ersten Zuordnung einmal „Ab hier abwechselnd“: Streifen und Liste zeigen vorher blass und mit Fragezeichen,
/// was er tut. Unten steht immer nur eine Frage: der Vorschlag oder die Namen. Später steht er unter „Mehrere wählen“. Danach bleiben
/// diese Namen als ungeprüft gekennzeichnet; stimmt einer nicht, tauscht nach der Korrektur ein Tipp alle folgenden. Nichts muss gezogen werden; der Streifen oben zeigt, wie weit man ist, und ein Tipp geht dorthin.
/// „Überspringen“ lässt den Absatz ohne Namen und kommt am Ende noch einmal darauf zurück. Der Pfeil oben geht einen Schritt zurück.
/// Das Kreuz schließt jederzeit; vergebene Namen sind schon gesichert, der Rest bleibt grau.
/// Bei größter Schrift steht statt der Liste ein Satz nach dem anderen da, die Namen darunter.
/// Der gefragte Satz steht groß und dunkel wie der laufende in der Abschrift, was davor und danach gesagt wurde blass. Eine Tönung gibt es
/// nicht: Farbe gehört den Stimmen. Der Streifen steht hier groß, weil man mit ihm arbeitet: Er färbt sich beim Vergeben, ein Tipp geht zu einem Absatz.
/// (Die App erkennt Stimmen nicht selbst; das sagt der Einstieg. Ein Vorschlag aus dem Klang wurde geprüft und verworfen: Absätze enden erst nach
/// 1,6 s Pause, in lebhaften Gesprächen stecken darin oft mehrere Stimmen.)
struct SpeakerPicker: View {
    let band: Band
    let player: Player
    /// Die Abschrift, wie sie jetzt ist. Während das Blatt offen ist, kann im Hintergrund eine Lücke nachgeholt werden.
    let latest: [Segment]
    /// Gibt nur die geänderten Namen weiter, nie den Text. `false`: Diese Absätze gibt es nicht mehr.
    let onSave: (Edits.Names) -> Bool
    /// Die Abschrift wurde neu erstellt; das Blatt schließt, und die Seite dahinter sagt es.
    let onOutdated: () -> Void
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
    /// „Mehrere wählen“: Ein Tipp setzt oder löst den Haken.
    @State private var isMany = false
    /// Dort die Absätze mit Haken: Der nächste Name gilt für alle. Sonst leer.
    @State private var selection: [UUID] = []
    /// Dorthin rückt die Liste als Nächstes; angetippte Zeilen bleiben, wo sie sind.
    @State private var scrollTarget: UUID?
    /// Gerade wurden mehrere Absätze auf einmal benannt: Dann steht „Rückgängig“ an der Stelle der Abkürzung.
    @State private var bulk = false
    /// Im Wechsel vorgeschlagen und noch von niemandem bestätigt.
    @State private var suggested: Set<UUID> = []
    /// Der Nutzer geht mit den Pfeilen durch die Absätze: Nach einem Namen geht es weiter, statt das Blatt zu schließen.
    @State private var isBrowsing = false
    /// „Einzeln weiter“: Der Wechsel wird nicht noch einmal von selbst angeboten.
    @State private var asksEach = false
    @State private var asksName = false
    @State private var newName = ""
    /// Die Stücke des Streifens vor dem letzten Namen und wie weit die neuen schon in ihre Reihe geglitten sind (`InkFlow`).
    @State private var inkBefore: [Band.Span] = []
    @State private var settle: Double = 1
    @State private var fillsInPlace = false

    private struct Step {
        /// Alle Namen vor diesem Schritt. Der Text gehört nicht dazu: „Rückgängig“ nimmt nur Namen zurück.
        let names: Edits.Names
        let id: UUID
        let suggested: Set<UUID>
    }

    private struct Offer {
        let name: String
        let text: String
        /// Die Namen, die dazukämen, wenn man es annimmt.
        let names: Edits.Names
        /// Alle Absätze eines schon benannten Sprechers bekommen den neuen Namen.
        var isRenaming = false
        /// Ein Vorschlag im Wechsel lag daneben: alle folgenden vertauschen.
        var isSwap = false
    }

    private struct Alternation {
        /// Wer beginnt.
        let first: String
        let second: String
        /// Die Namen, die dazukämen, wenn man es annimmt.
        let names: Edits.Names
    }

    private typealias P = AppRecipe.Palette

    init(segments: [Segment], start: Segment, band: Band, player: Player, onSave: @escaping (Edits.Names) -> Bool, onOutdated: @escaping () -> Void) {
        self.band = band
        self.player = player
        self.latest = segments
        self.onSave = onSave
        self.onOutdated = onOutdated
        _segments = State(initialValue: segments)
        _currentID = State(initialValue: start.id)
        #if DEBUG
        // Nur für Bildschirmfotos: `-shotGrips YES` zeigt vier gewählte Absätze, `-shotTurns YES` zwei mit einer Lücke dazwischen.
        let defaults = UserDefaults.standard
        let shown = defaults.bool(forKey: "shotGrips") ? [0, 1, 2, 3] : defaults.bool(forKey: "shotTurns") ? [0, 3] : []
        if !shown.isEmpty, let first = segments.firstIndex(where: { $0.id == start.id }) {
            _isMany = State(initialValue: true)
            _selection = State(initialValue: shown.map { first + $0 }.filter { $0 < segments.count }.map { segments[$0].id })
        }
        // `-shotOffer YES`: Eben wurde ein Name vergeben, der Wechsel wird angeboten.
        if defaults.bool(forKey: "shotOffer") { _history = State(initialValue: [Step(names: [start.id: "…"], id: start.id, suggested: [])]) }
        // `-shotCheck YES`: Der Wechsel ist übernommen und noch ungeprüft.
        if defaults.bool(forKey: "shotCheck"), let changed = SpeakerScope.alternating(from: start.id, in: segments) {
            _segments = State(initialValue: changed)
            _suggested = State(initialValue: Set(Edits.names(from: segments, to: changed).keys))
            _bulk = State(initialValue: true)
        }
        #endif
    }

    private var index: Int { segments.firstIndex { $0.id == currentID } ?? 0 }
    private var current: Segment? { segments.indices.contains(index) ? segments[index] : nil }
    private var isNamed: Bool { !(current?.speaker ?? "").isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            header.padding(.horizontal, AppRecipe.margin)
            if typeSize.isAccessibilitySize, !isMany {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        page
                        choices.padding(.top, 24)
                        countRow.padding(.horizontal, AppRecipe.margin).padding(.top, 12)
                    }
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
            } else {
                strip(lane: Self.lane).padding(.horizontal, AppRecipe.margin).padding(.top, 18)
                countRow.padding(.horizontal, AppRecipe.margin).padding(.top, 4)
                line
                list
                choices
                    .padding(.top, 12)
                    .padding(.bottom, ScreenEdge.gap(36))
                    .background(P.sheet)
                    .overlay(alignment: .top) { line }
                    .quietText()
            }
        }
        .padding(.top, 22)
        .pageText()
        .background(P.sheet.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationCornerRadius(36)
        .presentationDragIndicator(.visible)
        .presentationBackground(P.sheet)
        .onDisappear { player.pause() }
        .modifier(PlayFailureAlert(player: player))
        .onChange(of: latest) { _, latest in refresh(latest) }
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

    private var line: some View { Rectangle().fill(P.line).frame(height: 1) }

    // MARK: Liste

    private var list: some View {
        let voices = Band.voices(in: segments)
        let proposed = proposedNames
        return ScrollViewReader { proxy in
            ScrollView {
                // Eigener LazyVStack: Bei stundenlangen Gesprächen wird nur gezeichnet, was zu sehen ist.
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(segments) { segment in
                        let name = proposed[segment.id] ?? segment.speaker ?? ""
                        row(segment, name: name, voice: voices[name] ?? .unknown, isProposed: proposed[segment.id] != nil)
                    }
                }
                .padding(.horizontal, AppRecipe.margin - Self.rowInset)
                .padding(.vertical, 6)
            }
            .onAppear {
                scrollTarget = nil
                // Weit entfernte Zeilen haben beim ersten Mal nur eine geschätzte Lage.
                for delay in [0.05, 0.35] {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) { if scrollTarget == nil { proxy.scrollTo(currentID, anchor: Self.reading) } }
                }
            }
            .onChange(of: scrollTarget) { _, target in
                guard let target else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { proxy.scrollTo(target, anchor: Self.reading) }
                scrollTarget = nil
            }
        }
    }

    /// Der gefragte Satz steht im oberen Drittel: Darüber ist zu lesen, was davor gesagt wurde.
    private static let reading = UnitPoint(x: 0.5, y: 0.3)
    /// So weit reicht die Tippfläche einer Zeile über den Text hinaus.
    private static let rowInset: CGFloat = 12

    /// Links die Linie in der Farbe der Stimme wie in der Abschrift, grau ohne Namen. Rechts „Anhören“ oder der Haken.
    /// Ein Vorschlag ist blass, bis er übernommen ist.
    private func row(_ segment: Segment, name: String, voice: Band.Voice, isProposed: Bool) -> some View {
        let isOn = isMany ? selection.contains(segment.id) : segment.id == currentID
        let showsKey = isOn && !isMany
        return Button { tap(segment) } label: {
            HStack(alignment: .top, spacing: 12) {
                rowText(segment, name: name, isGuess: isProposed || suggested.contains(segment.id), isOn: isOn)
                if isMany { checkCircle(isOn).padding(.top, 8) } else if showsKey { Color.clear.frame(width: 44, height: 44) }
            }
            .padding(.leading, Self.rowInset + ThreadPath.indent).padding(.trailing, Self.rowInset)
            .padding(.vertical, 11)
            .overlay(alignment: .leading) {
                Capsule().fill(isOn ? ConversationBand.ringColor(voice) : ConversationBand.color(voice)).frame(width: 3)
                    .opacity(isProposed && !isOn ? 0.3 : 1).padding(.vertical, 12).padding(.leading, Self.rowInset)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .overlay(alignment: .topTrailing) {
            if showsKey { playKey(segment).padding(.trailing, Self.rowInset).padding(.top, 11) }
        }
        .id(segment.id)
    }

    /// Hinter einem ungeprüften Namen steht ein Fragezeichen.
    private func rowText(_ segment: Segment, name: String, isGuess: Bool, isOn: Bool) -> some View {
        let shown = Speaker.display(name)
        return VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(name.isEmpty ? T("transcript.who") : isGuess ? T("speaker.maybe", shown) : shown).fontWeight(name.isEmpty ? .regular : .semibold)
                Text(TimeText.clock(segment.start)).monospacedDigit()
            }
            .font(.footnote)
            // Der gefragte Satz steht groß und ganz da.
            Group {
                if isOn, !isMany {
                    Text(segment.text).typo(24, .regular, relativeTo: .title2).lineSpacing(2).lineLimit(12)
                } else {
                    Text(segment.text).font(.body).lineLimit(3)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(isOn ? P.ink : P.muted)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func checkCircle(_ isOn: Bool) -> some View {
        ZStack {
            if isOn {
                Circle().fill(P.ink)
                Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(P.paper)
            } else {
                Circle().strokeBorder(P.voice3, lineWidth: 1.8)
            }
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }

    private func playKey(_ segment: Segment) -> some View {
        Button { listen(to: segment) } label: { HeadIcon(symbol: player.isPlaying ? "pause.fill" : "play.fill") }
            .buttonStyle(.plain)
            .disabled(!player.hasAudio)
            .opacity(player.hasAudio ? 1 : 0.4)
            .accessibilityLabel(player.isPlaying ? T("player.pause") : T("transcript.playFrom", TimeText.clock(segment.start)))
    }

    private func listen(to segment: Segment) {
        if player.isPlaying { player.pause() } else { player.play(from: segment.start, until: segment.end) }
    }

    /// Wählt diesen Satz, bei „Mehrere wählen“ setzt oder löst es seinen Haken.
    private func tap(_ segment: Segment) {
        guard chosen == nil else { return }
        Haptics.tick()
        player.pause()
        bulk = false
        offer = nil
        withAnimation(quick) {
            if isMany {
                if let place = selection.firstIndex(of: segment.id) { selection.remove(at: place) } else { selection.append(segment.id) }
            } else {
                isBrowsing = true
            }
            currentID = segment.id
        }
    }

    /// Links, wie weit man ist oder wie viele gewählt sind; rechts die Mehrfachauswahl und, nach vielen Namen auf einmal, „Rückgängig“.
    private var countRow: some View {
        stacked {
            Text(countText)
                .font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if bulk {
                countKey(T("speaker.undo"), id: "speaker.undo", isQuiet: false, action: undo)
            } else if isMany {
                countKey(T("common.cancel"), id: "speaker.single", action: back)
            } else if segments.count > 1 {
                countKey(T("speaker.many"), id: "speaker.many", action: startMany)
            }
        }
        .frame(minHeight: 44)
        .quietText()
    }

    private var countText: String {
        if isMany { return T("speaker.selected", selection.count) }
        return suggested.isEmpty ? T("speaker.progress", segments.count - openCount, segments.count) : T("speaker.toCheck", suggested.count)
    }

    private func countKey(_ title: String, id: String, isQuiet: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline.weight(isQuiet ? .medium : .semibold)).foregroundStyle(isQuiet ? P.muted : P.ink).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityIdentifier(id)
    }

    // MARK: Größte Schrift

    /// Der Faden führt vom Absatz im Streifen zu seinem Satz.
    private func threaded(_ segment: Segment) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            strip(lane: Self.lane)
            // Ein Satz ohne Anführungszeichen: Der Faden sagt schon, dass er dort gesprochen wurde.
            Text(TranscriptSearch.opening(segment.text, limit: 84))
                .typo(segment.text.count > 60 ? 24 : 30, .regular, relativeTo: .title).foregroundStyle(P.ink)
                .lineSpacing(1)
                .quietText()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, ThreadPath.indent)
                .padding(.top, 36)
        }
        .overlay { BandGrips(band: liveBand, sentence: segment.start...max(segment.start, segment.end), lane: Self.lane) }
    }

    private static let lane: CGFloat = 14

    // MARK: Namen vergeben

    /// Unten in Daumennähe immer nur eine Frage: ein Vorschlag für viele Absätze oder die Namen, darunter leise „Neuer Name“ und
    /// „Überspringen“.
    private var choices: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !isMany, !bulk, let offer {
                question(offer.text, detail: offer.isSwap ? guessText : Speaker.display(offer.name),
                         id: offer.isSwap ? "speaker.swap" : "speaker.offer", decline: { self.offer = nil }) { accept(offer) }
            } else if let alternation = offeredAlternation {
                question(T("speaker.alternate"), detail: guessText, hint: T("speaker.alternate.how", order(alternation)), id: "speaker.alternate",
                         decline: { asksEach = true }) { nameMany(alternation.names, isGuess: true) }
            } else {
                if isMany { more }
                names
                    .disabled(isMany && selection.isEmpty)
                    .opacity(isMany && selection.isEmpty ? 0.35 : 1)
                quietKeys
            }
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
                    .disabled(isMany && selection.isEmpty)
                    .opacity(isMany && selection.isEmpty ? 0.35 : 1)
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            if !isMany {
                quietKey(T("speaker.skip"), id: "speaker.skip", action: skip)
                    .disabled(isLast)
                    // Ganz weg statt blass: Ein kaum lesbarer Rest sieht aus wie ein Fehler.
                    .opacity(isLast ? 0 : 1)
                    .accessibilityHidden(isLast)
            }
        }
        .frame(minHeight: typeSize.isAccessibilitySize ? 0 : 48)
        .quietText()
    }

    /// Bei „Mehrere wählen“: dazwischen auffüllen oder, solange nur ein Absatz gewählt ist, ab dort abwechselnd.
    @ViewBuilder
    private var more: some View {
        if let between {
            suggestion(T("speaker.between"), id: "speaker.between") { Haptics.tick(); withAnimation(quick) { selection = between } }
        } else if selection == [currentID], let alternation {
            suggestion(T("speaker.alternate"), detail: T("speaker.alternate.how", order(alternation)), id: "speaker.alternate.many") {
                nameMany(alternation.names, isGuess: true)
                isMany = false
            }
        }
    }

    /// Der Wechsel wird erst angeboten, wenn hier schon ein Name vergeben wurde, und nur, bis man „Einzeln weiter“ wählt.
    private var offeredAlternation: Alternation? {
        guard !isMany, !bulk, !asksEach, chosen == nil, offer == nil, hasAssigned else { return nil }
        return alternation
    }

    /// In diesem Blatt wurde schon etwas zugeordnet (und nicht zurückgenommen).
    private var hasAssigned: Bool { history.contains { Edits.apply($0.names, to: segments) != segments } }

    /// Bei großer Schrift zwei ganze Zeilen, sonst stünde „prüfen“ allein.
    private var guessText: String {
        let text = T("speaker.guess")
        return typeSize.isAccessibilitySize ? text.replacingOccurrences(of: ", ", with: ",\n") : text
    }

    /// Ein Vorschlag als eigene Frage: ein Tipp für viele Absätze, darunter „Einzeln weiter“ zurück zu den Namen. Streifen und Liste zeigen
    /// einen Wechsel schon vorher.
    private func question(_ title: String, detail: String, hint: String? = nil, id: String, decline: @escaping () -> Void,
                          action: @escaping () -> Void) -> some View {
        VStack(spacing: 10) {
            Button { if chosen == nil { action() } } label: {
                VStack(spacing: 1) {
                    Text(title)
                    Text(detail).font(.footnote).opacity(0.8)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .buttonStyle(PillButtonStyle())
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(hint ?? "")
            .accessibilityIdentifier(id)
            quietKey(T("speaker.oneByOne"), id: "speaker.oneByOne") { Haptics.tick(); withAnimation(quick) { decline() } }
        }
        .frame(maxWidth: .infinity)
        .quietText()
    }

    /// So sähe es aus, wenn man den Vorschlag des Hauptknopfs annimmt; `nil` = es gibt keinen.
    private var preview: [Segment]? {
        guard !isMany, !bulk else { return nil }
        if let offer { return offer.isSwap && chosen == nil ? Edits.apply(offer.names, to: segments) : nil }
        return offeredAlternation.map { Edits.apply($0.names, to: segments) }
    }

    /// Die Namen, die der Vorschlag vergäbe.
    private var proposedNames: [UUID: String] {
        guard let preview else { return [:] }
        var result: [UUID: String] = [:]
        for (old, new) in zip(segments, preview) where old.speaker != new.speaker { result[old.id] = new.speaker }
        return result
    }

    /// Vom ersten bis zum letzten Haken alles, was dazwischen noch keinen Namen hat; `nil`, wenn dort nichts fehlt.
    private var between: [UUID]? {
        let places = segments.indices.filter { selection.contains(segments[$0].id) }
        guard let first = places.first, let last = places.last, last - first + 1 > places.count else { return nil }
        let inside = SpeakerScope.touched(from: segments[first].start, to: segments[last].end, in: segments).filter { !selection.contains($0) }
        return inside.isEmpty ? nil : selection + inside
    }

    /// Der Absatz, der gerade gefragt ist, hat schon einen Haken.
    private func startMany() {
        guard let current, chosen == nil else { return }
        Haptics.tick()
        player.pause()
        offer = nil
        bulk = false
        withAnimation(quick) {
            isMany = true
            selection = [current.id]
        }
    }

    private var quick: Animation? { reduceMotion ? nil : .easeOut(duration: 0.18) }

    /// Ein Vorschlag für viele Absätze auf einmal, leiser als die Namen: nur Text, kein Feld. Die zweite Zeile sagt, was dann passiert.
    private func suggestion(_ title: String, detail: String? = nil, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(P.ink)
                if let detail { Text(detail).font(.footnote).foregroundStyle(P.muted) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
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
                if let symbol { Image(systemName: symbol).font(.system(size: 13, weight: .semibold)).accessibilityHidden(true) }
                // Zwei Zeilen passen in die feste Höhe.
                Text(title).typo(15, .medium, relativeTo: .subheadline)
                    .multilineTextAlignment(.leading)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(P.muted)
            .frame(minWidth: 44, minHeight: 48)
            .frame(height: typeSize.isAccessibilitySize ? nil : 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
        .accessibilityIdentifier(id)
    }

    /// Der Streifen färbt sich schon beim Vergeben und zeigt den Vorschlag vorab.
    private var liveBand: Band {
        var result = band
        result.spans = Band.spans(of: preview ?? segments)
        return result
    }

    /// Der Streifen: Das Stück des Absatzes ist kräftiger, ein Tipp geht zu einem anderen. Sind mehrere gewählt, treten die übrigen zurück;
    /// bei einem Vorschlag die Stücke, deren Name erst vorgeschlagen ist.
    private func strip(lane: CGFloat) -> some View {
        let band = liveBand
        let proposed = proposedNames
        let hits = isMany ? segments.filter { selection.contains($0.id) }.map(\.start)
            : proposed.isEmpty ? [] : segments.filter { proposed[$0.id] == nil }.map(\.start)
        return GeometryReader { geo in
            ConversationBand(band: band, hits: hits, focus: isMany ? nil : current?.start, lane: lane, showsFlags: false,
                             before: inkBefore, settle: settle, fillsInPlace: fillsInPlace)
                .contentShape(Rectangle().inset(by: -14))
                .onTapGesture { place in touch(place.x, width: geo.size.width) }
        }
        .frame(height: ConversationBand.height(of: band, lane: lane, showsFlags: false, hasRing: false))
        .disabled(chosen != nil)
    }

    /// Ein Tipp geht zu diesem Absatz; dicht daneben oder in einer Pause bleibt es der jetzige.
    private func touch(_ x: CGFloat, width: CGFloat) {
        guard width > 0, chosen == nil, let current else { return }
        let layout = BandLayout(liveBand)
        let frame = BandGrips.frame(of: current.start...max(current.start, current.end), in: layout, width: width)
        let time = layout.time(at: Double(x / width))
        let id = frame.contains(x) ? current.id : segments.first { $0.start <= time && time < $0.end }?.id ?? current.id
        guard id != current.id else { scrollTarget = id; return }
        Haptics.tick()
        bulk = false
        offer = nil
        if !isMany { isBrowsing = true }
        show(id)
    }

    private var header: some View {
        let canGoBack = isMany || !history.isEmpty || index > 0
        return HStack(spacing: 14) {
            Button(action: back) { HeadIcon(symbol: "chevron.left") }
                .buttonStyle(.plain)
                .disabled(!canGoBack || chosen != nil)
                .opacity(canGoBack ? 1 : 0.25)
                .accessibilityLabel(T("q.back"))
                .accessibilityIdentifier("speaker.back")
            Text(T("transcript.whoSpeaks"))
                .typo(24, .semibold, relativeTo: .title2).foregroundStyle(P.ink)
                .bigTitle()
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
        Button { listen(to: segment) } label: {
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
        } else if typeSize.isAccessibilitySize {
            chips(withNew: true)
        } else if known.count > 5 {
            // Vier Reihen, die letzte angeschnitten: Man sieht, dass es weitergeht.
            ScrollView { nameGrid }.frame(height: 238)
        } else {
            nameGrid
        }
    }

    /// Ab drei Personen: alle gleich groß, je zwei nebeneinander, zuletzt „Neuer Name“.
    private var nameGrid: some View {
        let column = GridItem(.flexible(), spacing: 12)
        return LazyVGrid(columns: [column, column], spacing: 10) {
            ForEach(known, id: \.self) { nameChip($0, isWide: true) }
            newNameChip(isWide: true)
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
        let isSelected = (chosen ?? (isMany ? nil : current?.speaker)) == name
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
        let shape = RoundedRectangle(cornerRadius: isWide ? 20 : 26, style: .continuous)
        return Button(action: action) {
            HStack(spacing: 11) {
                if let voice {
                    RoundedRectangle(cornerRadius: 3).fill(isSelected ? P.paper : ConversationBand.color(voice)).frame(width: 16, height: 11)
                } else {
                    Image(systemName: "plus").font(.system(size: 17, weight: .semibold)).accessibilityHidden(true)
                }
                Text(title).typo(isWide && voice != nil ? 19 : 18, .semibold, relativeTo: .headline)
                    .multilineTextAlignment(.leading)
                    .lineLimit(isWide ? 1 : nil)
                    .minimumScaleFactor(isWide ? 0.7 : 1)
            }
            .foregroundStyle(isSelected ? P.paper : P.ink)
            .padding(.horizontal, isWide ? 12 : 20).padding(.vertical, 8)
            .frame(maxWidth: isWide ? .infinity : nil, minHeight: isWide ? 56 : 52)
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
        // „Ab hier“ gibt es nur an einem Absatz ohne Namen.
        guard !isNamed, let start = current?.id,
              let changed = SpeakerScope.alternating(from: start, in: segments), Edits.names(from: segments, to: changed).count > 1,
              let first = changed.first(where: { $0.id == start })?.speaker,
              let second = SpeakerScope.names(in: changed).first(where: { $0 != first }) else { return nil }
        return Alternation(first: first, second: second, names: Edits.names(from: segments, to: changed))
    }

    // MARK: Weiter und zurück

    /// Vergibt den Namen für diesen Absatz, zeigt ihn kurz gefüllt und geht weiter.
    private func pick(_ name: String) {
        guard !isMany else { nameSelection(name); return }
        guard let current, chosen == nil else { return }
        let wasNamed = isNamed
        guard current.speaker != name else { confirm(current); return }
        let changed = SpeakerScope.assign(name, to: current.id, scope: .one, in: segments)
        let wasGuess = suggested.contains(current.id)
        let swap = wasGuess ? makeSwap(name, after: current, in: changed) : nil
        let next = swap ?? makeOffer(name, for: current, wasNamed: wasNamed)
        hadOffer = hadOffer || (next != nil && swap == nil)
        chosen = name
        guard apply(Edits.names(from: segments, to: changed)) else { chosen = nil; return }
        suggested.remove(current.id)
        // Beim Prüfen bleibt man am korrigierten Absatz.
        let isChecking = wasGuess || !suggested.isEmpty
        // Aus einem benannten Absatz heraus war es eine einzelne Korrektur; gibt es nichts weiter zu tun, schließt das Blatt.
        let following = wasNamed && (!isBrowsing || isChecking) ? nil : nextUnnamed(after: index, in: changed)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.35))
            chosen = nil
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { offer = next }
            if let following { show(following) } else if next == nil, !isChecking { dismiss() }
        }
    }

    /// Derselbe Name noch einmal: Der Vorschlag stimmt, weiter zum nächsten ungeprüften.
    private func confirm(_ segment: Segment) {
        guard suggested.contains(segment.id) else { return }
        history.append(Step(names: Edits.names(of: segments), id: currentID, suggested: suggested))
        Haptics.tick()
        suggested.remove(segment.id)
        offer = nil
        bulk = false
        let order = segments.dropFirst(index + 1) + segments.prefix(index)
        if let next = order.first(where: { suggested.contains($0.id) }) { show(next.id) }
    }

    /// Nach der Korrektur eines Vorschlags: alle folgenden, noch ungeprüften Namen vertauschen.
    private func makeSwap(_ name: String, after segment: Segment, in changed: [Segment]) -> Offer? {
        guard let swapped = SpeakerScope.swapped(after: segment.id, among: suggested, in: changed) else { return nil }
        return Offer(name: name, text: T("speaker.swap"), names: Edits.names(from: changed, to: swapped), isSwap: true)
    }

    /// Vergibt den Namen für alle Absätze mit Haken.
    private func nameSelection(_ name: String) {
        guard chosen == nil else { return }
        let changed = SpeakerScope.assign(name, to: selection, in: segments)
        let new = Edits.names(from: segments, to: changed)
        guard !new.isEmpty else { return }
        let named = Set(selection)
        chosen = name
        nameMany(new)
        suggested.subtract(named)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.35))
            chosen = nil
        }
    }

    /// Ein Schritt für viele Absätze. Das Blatt bleibt offen, damit „Rückgängig“ zu sehen ist, auch wenn alles benannt ist. Sind noch
    /// Absätze offen, geht die Mehrfachauswahl weiter, ohne Haken.
    /// `isGuess`: Die Namen sind nur vorgeschlagen.
    private func nameMany(_ new: Edits.Names, isGuess: Bool = false) {
        offer = nil
        let changed = Edits.apply(new, to: segments)
        // Einen Vorschlag zeigt der Streifen schon vorher blass, bei „Mehrere wählen“ nicht.
        guard apply(new, wasShown: isGuess && !isMany) else { return }
        if isGuess { suggested.formUnion(new.keys) }
        bulk = true
        let next = nextUnnamed(after: index, in: changed)
        if let next { show(next) }
        selection = []
        if next == nil { isMany = false }
    }

    /// Das Angebot nach dem ersten Namen: alle Absätze dieses Sprechers (Umbenennung) oder alle danach ohne Namen.
    private func makeOffer(_ name: String, for segment: Segment, wasNamed: Bool) -> Offer? {
        guard !hadOffer else { return nil }
        // Sind es zwei Personen, hilft der Wechsel mehr als ein Name für alle (`alternation`).
        let known = Set(SpeakerScope.names(in: segments) + [name])
        if !wasNamed, known.count == 2 { return nil }
        // Derselbe Name für den Rest ist erst wahrscheinlich, wenn jemand zweimal nacheinander spricht. Vorher wäre die Frage nur im Weg.
        if !wasNamed, let place = segments.firstIndex(where: { $0.id == segment.id }), place == 0 || segments[place - 1].speaker != name { return nil }
        // Solange ein Wechsel geprüft wird, ist ein anderer bekannter Name eine einzelne Korrektur.
        if wasNamed, !suggested.isEmpty, known.count == 2 { return nil }
        let count = SpeakerScope.others(of: segment.id, scope: wasNamed ? .sameName : .unnamedAfter, in: segments)
        guard count > 0 else { return nil }
        let text = wasNamed ? T("speaker.everywhere") : count == 1 ? T("speaker.rest.one") : T("speaker.rest", count)
        let named = SpeakerScope.assign(name, to: segment.id, scope: wasNamed ? .sameName : .unnamedAfter, in: segments)
        return Offer(name: name, text: text, names: Edits.names(from: segments, to: named), isRenaming: wasNamed)
    }

    private func accept(_ accepted: Offer) {
        offer = nil
        // Eine Umbenennung für alle Absätze des Sprechers ist fertig; sonst geht es mit „Rückgängig“ weiter.
        if accepted.isRenaming, !isBrowsing {
            if apply(accepted.names) { dismiss() }
        } else {
            nameMany(accepted.names, isGuess: accepted.isSwap)
        }
    }

    private func removeName() {
        guard let current else { return }
        if apply([current.id: nil]) { suggested.remove(current.id) }
    }

    /// Erst sichern, dann zeigen. `false`: Die Absätze gibt es nicht mehr, das Blatt schließt.
    private func apply(_ names: Edits.Names, wasShown: Bool = false) -> Bool {
        guard onSave(names) else { close(); return false }
        history.append(Step(names: Edits.names(of: segments), id: currentID, suggested: suggested))
        bulk = false
        player.pause()
        let old = segments
        let new = Edits.apply(names, to: old)
        // Der letzte Name ist vergeben: Das ist spürbar mehr als ein einzelner Schritt.
        let isDone = old.contains { ($0.speaker ?? "").isEmpty } && !new.contains { ($0.speaker ?? "").isEmpty }
        if isDone { Haptics.success() } else { Haptics.tick() }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { segments = new }
        flow(from: old, count: names.count, inPlace: wasShown)
        return true
    }

    /// Die neu benannten Stücke gleiten aus der grauen Mitte in ihre Reihe. Der nächste Name unterbricht das jederzeit.
    private func flow(from old: [Segment], count: Int, inPlace: Bool) {
        guard !reduceMotion else { return }
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            inkBefore = Band.spans(of: old)
            fillsInPlace = inPlace
            settle = 0
        }
        DispatchQueue.main.async {
            withAnimation(.easeOut(duration: count > 1 ? InkFlow.many : InkFlow.one)) { settle = 1 }
        }
    }

    /// Hinter dem Blatt hat sich die Abschrift geändert: Nachgeholte Absätze kommen dazu. Wurde sie neu erstellt, passt das Blatt nicht mehr.
    private func refresh(_ latest: [Segment]) {
        guard latest != segments else { return }
        guard let current = Edits.refreshed(segments, with: latest) else { close(); return }
        segments = current
    }

    private func close() {
        onOutdated()
        dismiss()
    }

    /// „Überspringen“: Der Absatz bleibt ohne Namen. War es der letzte offene, ist nichts mehr zu fragen.
    private func skip() {
        guard let next = nextUnnamed(after: index, in: segments) else { dismiss(); return }
        history.append(Step(names: Edits.names(of: segments), id: currentID, suggested: suggested))
        isBrowsing = true
        offer = nil
        bulk = false
        selection = []
        show(next)
    }

    /// Aus „Mehrere wählen“ zurück zum einzelnen Absatz. Sonst nimmt der Pfeil den letzten Schritt zurück; gibt es keinen,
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
        scrollTarget = id
    }

    private func undo() {
        guard let step = history.popLast() else { return }
        let before = Edits.apply(step.names, to: segments)
        guard before == segments || onSave(Edits.names(from: segments, to: before)) else { close(); return }
        // Ein zurückgenommener Name darf noch einmal angeboten werden.
        offer = nil
        bulk = false
        selection = []
        hadOffer = false
        player.pause()
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
            segments = before
            suggested = step.suggested
            currentID = step.id
        }
        scrollTarget = step.id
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

/// Der Faden von einem Absatz im Streifen zu seinem Satz, und wo ein Finger diesen Absatz trifft. (Früher standen hier auch zwei Griffe
/// zum Ziehen; für mehrere Absätze gibt es jetzt die Liste.)
struct BandGrips: View {
    let band: Band
    /// Der Absatz, dessen Satz zu lesen ist.
    let sentence: ClosedRange<Double>
    let lane: CGFloat

    var body: some View {
        Canvas { context, size in
            let rows = BandRows(band, lane: lane)
            let voice = band.voice(at: (sentence.lowerBound + sentence.upperBound) / 2) ?? .unknown
            let edges = Self.edges(of: sentence, in: BandLayout(band), width: size.width)
            let middle = (edges.lowerBound + edges.upperBound) / 2
            let start = CGPoint(x: ThreadPath.start(middle), y: rows.top(of: voice) + rows.lane - 1)
            let path = ThreadPath.path(from: start, turn: rows.height + 16, to: size.height - 4)
            context.stroke(path, with: .color(ConversationBand.ringColor(voice)), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Die Lücken links und rechts dieses Absatzes.
    nonisolated static func edges(of range: ClosedRange<Double>, in layout: BandLayout, width: CGFloat) -> ClosedRange<CGFloat> {
        let from = width * CGFloat(layout.position(of: range.lowerBound)) - 1, to = width * CGFloat(layout.position(of: range.upperBound)) - 0.9
        return from...max(from + 2, to)
    }

    /// Wo ein Finger ihn trifft: nie enger als 24 Punkt und nie außerhalb des Streifens.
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
