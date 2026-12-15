import SwiftUI
import PhotoCore

/// Einordnen – Platz 1 „Vorschlag mit Begründung“ (`entwuerfe/bilder/einordnen-5.jpg`).
/// Eine offene Fahrt pro Blatt: Fahrtzeile mit Tachoständen darunter, Zweck groß mit Grund („weil: …“),
/// Pflichtangaben fürs Finanzamt mit Häkchen und gelb markierter Fehlstelle (Abstimmung Runde 1b, Bildschirm 2),
/// unten in Daumenhöhe „Als dienstlich übernehmen“ und die beiden anderen Zwecke; Wischen geht auch.
/// Danach öffnet die nächste offene Fahrt.
struct ClassifyView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var currentID: UUID
    @State private var draft: Trip
    @State private var total: Int = 0
    @State private var done = 0
    @State private var showEditor = false
    @State private var drag: CGFloat = 0
    /// Vom Nutzer gewählter Zweck, solange Pflichtangaben dafür fehlen (Karte zeigt dann diesen Zweck statt des Vorschlags).
    @State private var chosen: Purpose?
    @FocusState private var focus: Field?

    private enum Field: Hashable { case from, to, reason, partner }

    init(first: Trip) {
        _currentID = State(initialValue: first.id)
        _draft = State(initialValue: first)
    }

    var body: some View {
        let suggested = chosen ?? store.suggestion(for: draft).purpose
        let basis: SuggestionBasis? = chosen == nil ? store.suggestionBasis(for: draft) : nil
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    WegHeader(title: T("classify.title")) {
                        HStack(spacing: 6) {
                            Text(T("classify.count", min(done + 1, max(total, 1)), max(total, 1)))
                                .weg(.note).monospacedDigit().foregroundStyle(W.mute)
                            Button { dismiss() } label: { WegIcon(kind: .close, size: 20).foregroundStyle(W.fg) }
                                .buttonStyle(.plain)
                                .frame(minWidth: 44, minHeight: 44)
                                .accessibilityLabel(T("common.close"))
                        }
                    }
                    proposal(suggested: suggested, basis: basis)
                        .offset(x: drag)
                        .simultaneousGesture(swipe)
                    Button { showEditor = true } label: {
                        Text(T("classify.allDetails")).weg(.bodyStrong).foregroundStyle(W.ac)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            actions(suggested: suggested)
        }
        .wegScreen()
        .onAppear(perform: start)
        .sheet(isPresented: $showEditor) {
            TripEditorView(mode: .classify(currentTrip ?? draft))
        }
        .onChange(of: store.openTrips.map(\.id)) { _, ids in
            // Woanders eingeordnet (z. B. im ganzen Formular): weiter mit der nächsten offenen Fahrt.
            if !ids.contains(currentID) { advance() }
        }
    }

    private var currentTrip: Trip? { store.openTrips.first { $0.id == currentID } }

    // MARK: Vorschlag

    /// Zustand einer Pflichtangaben-Zeile: erfüllt (Häkchen), fehlt (gelb markiert) oder hier nicht nötig.
    private enum RowState { case done, missing, optional }

    private func proposal(suggested: Purpose, basis: SuggestionBasis?) -> some View {
        let missing: [MissingField] = Rules.missing(draft, as: suggested)
        let business: Bool = suggested == .business
        let odoState: RowState = state([.odoStart, .odoEnd], in: missing, filled: true)
        let fromState: RowState = state([.from], in: missing, filled: !draft.from.trimmed.isEmpty)
        let toState: RowState = state([.to], in: missing, filled: !draft.to.trimmed.isEmpty)
        let reasonState: RowState = state([.reason], in: missing, filled: !draft.reason.trimmed.isEmpty)
        let partnerState: RowState = state([.partner], in: missing, filled: !draft.partner.trimmed.isEmpty)
        var states: [RowState] = [.done, fromState, toState, odoState]
        if business { states += [reasonState, partnerState] }
        let required: Int = states.filter { $0 != .optional }.count
        let open: Int = states.filter { $0 == .missing }.count
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(TripText.when(draft)).weg(.note).foregroundStyle(W.mute)
                Spacer(minLength: 8)
                DueBadge(trip: draft)
            }
            Text(routeLine).weg(.rowTitle).monospacedDigit().foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Text(odoLine).weg(.note).monospacedDigit().foregroundStyle(W.mute)
            // Zweck in Kobalt, die Begründung („weil …“) darunter in Nebentextgrau (A1 Buchfalz, `a1-2-einordnen`).
            Text(T(suggested.titleKey)).weg(.hero).foregroundStyle(W.ac)
                .accessibilityLabel(T("classify.purpose.a11y", T(suggested.titleKey)))
                .padding(.top, 4)
            if let basis {
                Text(T("classify.because", BasisText.long(basis))).weg(.body).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("classify.tax")).weg(.label).foregroundStyle(W.mute)
                Spacer(minLength: 8)
                Text(T("classify.required.count", required - open, required))
                    .weg(.noteStrong).monospacedDigit().foregroundStyle(open > 0 ? W.fg : W.mute)
            }
            .padding(.top, 4)
            VStack(spacing: 0) {
                staticRow(.done, title: T("field.date"), value: draft.start.dayShort, action: nil)
                WegRule()
                field(.from, T("classify.field.from"), text: $draft.from, state: fromState)
                WegRule()
                field(.to, T("classify.field.to"), text: $draft.to, state: toState)
                WegRule()
                staticRow(odoState, title: T("classify.field.odo"), value: odoValue, action: { showEditor = true })
                if let gps = odoProposal { gpsRow(gps) }
                if business {
                    WegRule()
                    field(.reason, T("classify.field.reason"), text: $draft.reason, state: reasonState)
                    SuggestionChips(items: reasonChips) { draft.reason = $0; focus = nil }
                        .padding(.leading, 6).padding(.bottom, 6)
                    WegRule()
                    field(.partner, T("classify.field.partner"), text: $draft.partner, state: partnerState)
                    SuggestionChips(items: partnerChips) { draft.partner = $0; focus = nil }
                        .padding(.leading, 6).padding(.bottom, 6)
                }
            }
            .overlay(alignment: .top) { WegRule() }
        }
        .padding(16)
        .background(W.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(W.line, lineWidth: W.hairline)
        }
    }

    /// Tacho-Abgleich aus GPS: „Laut Standort 12,4 km · Tacho Ende etwa 84.542“ mit „Übernehmen“ (nur Vorschlag).
    private var odoProposal: OdoProposal? {
        Rules.odoProposal(for: draft, trips: store.trips, readings: store.readings)
    }

    private func gpsRow(_ gps: OdoProposal) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Text(T("classify.gps.line", gps.km.kmShort, gps.end.odo))
                .weg(.note).monospacedDigit().foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                if draft.odoStart == nil { draft.odoStart = gps.start }
                draft.odoEnd = gps.end
                Haptics.tick()
            } label: {
                Text(T("classify.gps.take")).weg(.noteStrong).foregroundStyle(W.ac)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .overlay(Capsule(style: .continuous).strokeBorder(W.ac, lineWidth: W.hairline))
            }
            .buttonStyle(.plain)
            .frame(minHeight: 44)
        }
        .padding(.leading, 36)
        .padding(.trailing, 6)
        .padding(.bottom, 4)
    }

    /// Anlässe zum Antippen (zuletzt benutzte + feste Liste).
    private var reasonChips: [String] {
        Rules.reasonChips(history: store.trips, current: draft.reason, localize: { T($0) })
    }

    /// Geschäftspartner beim Tippen; ohne Eingabe nur, wenn das Feld gerade bearbeitet wird oder leer ist.
    private var partnerChips: [String] {
        guard focus == .partner || draft.partner.trimmed.isEmpty else { return [] }
        return Rules.partnerSuggestions(typed: draft.partner, history: store.trips, places: store.places)
    }

    private func state(_ fields: [MissingField], in missing: [MissingField], filled: Bool) -> RowState {
        if fields.contains(where: { missing.contains($0) }) { return .missing }
        return filled ? .done : .optional
    }

    private var routeLine: String {
        let route = TripText.route(draft)
        return draft.distance > 0 ? T("classify.route", route, draft.distance.kmShort) : route
    }

    /// Tachostände unter der Fahrtzeile („Tacho 48.134 → 48.215“); fehlende Stände als Strich.
    private var odoLine: String {
        T("classify.odo", odoValue)
    }

    private var odoValue: String {
        let a: String = draft.odoStart?.odo ?? "–"
        let b: String = draft.odoEnd?.odo ?? "–"
        return a + " → " + b
    }

    /// Kästchen links: Häkchen (erfüllt), gelbes Feld (fehlt) oder leer (hier nicht nötig).
    @ViewBuilder
    private func marker(_ state: RowState) -> some View {
        switch state {
        case .done:
            WegIcon(kind: .check, size: 16)
                .foregroundStyle(W.ac)
                .frame(width: 20, height: 20)
        case .missing:
            Circle().fill(W.ac2)
                .frame(width: 10, height: 10)
                .frame(width: 20, height: 20)
        case .optional:
            Circle().strokeBorder(W.line, lineWidth: 1.5)
                .frame(width: 12, height: 12)
                .frame(width: 20, height: 20)
        }
    }

    private var missingTag: some View {
        Text(T("classify.missing")).weg(.noteStrong)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .foregroundStyle(W.onAc2)
            .background(W.ac2, in: Capsule(style: .continuous))
    }

    /// Zeile ohne Eingabefeld (Datum, Tachostände); Tippen öffnet bei Bedarf das ganze Formular.
    private func staticRow(_ state: RowState, title: String, value: String, action: (() -> Void)?) -> some View {
        HStack(alignment: .center, spacing: 10) {
            marker(state)
            Text(title).weg(.note).foregroundStyle(W.mute)
                .frame(minWidth: 64, alignment: .leading)
            Text(value).weg(.bodyStrong).monospacedDigit().foregroundStyle(W.fg)
                .frame(maxWidth: .infinity, alignment: .leading)
            if state == .missing { missingTag }
            if let action {
                Button { action() } label: { WegIcon(kind: .pencil, size: 16).foregroundStyle(W.mute) }
                    .buttonStyle(.plain)
                    .frame(minWidth: 32, minHeight: 32)
                    .accessibilityLabel(T("classify.edit.a11y", title))
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 6)
        .overlay { missingFrame(state) }
    }

    private func field(_ id: Field, _ title: String, text: Binding<String>, state: RowState) -> some View {
        HStack(alignment: .center, spacing: 10) {
            marker(state)
            Text(title).weg(.note).foregroundStyle(W.mute)
                .frame(minWidth: 64, alignment: .leading)
            TextField(T("classify.field.empty"), text: text)
                .font(W.font(.bodyStrong))
                .foregroundStyle(W.fg)
                .focused($focus, equals: id)
                .submitLabel(.done)
            if state == .missing { missingTag }
            Button { focus = id } label: { WegIcon(kind: .pencil, size: 16).foregroundStyle(W.mute) }
                .buttonStyle(.plain)
                .frame(minWidth: 32, minHeight: 32)
                .accessibilityLabel(T("classify.edit.a11y", title))
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 6)
        .overlay { missingFrame(state) }
    }

    /// Feiner gelber Rand um die Fehlstelle (Astra „Buchungsprobe“).
    @ViewBuilder
    private func missingFrame(_ state: RowState) -> some View {
        if state == .missing {
            RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(W.ac2, lineWidth: 1.5)
                .allowsHitTesting(false)
        }
    }

    // MARK: Knöpfe unten

    /// Hauptknopf „Als dienstlich übernehmen“ (Astra), darunter die beiden anderen Zwecke. Der Hauptknopf bleibt
    /// deaktiviert, bis die Pflichtangaben für diesen Zweck vollständig sind (Abstimmung v2 Nr. 3); der Hinweis
    /// „Noch offen: …“ nennt, was fehlt.
    private func actions(suggested: Purpose) -> some View {
        let others = Purpose.allCases.filter { $0 != suggested }
        let missing: [MissingField] = Rules.missing(draft, as: suggested)
        let missingNames: String = missing.map { T($0.titleKey) }.joined(separator: ", ")
        return VStack(spacing: 8) {
            if !missing.isEmpty {
                Text(T("classify.stillMissing", missingNames))
                    .weg(.note)
                    .foregroundStyle(W.fg)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button { confirm(suggested) } label: {
                Text(takeTitle(suggested))
                    .weg(.button)
                    .multilineTextAlignment(.center)
            }
            .buttonStyle(WegButtonStyle(kind: .sign))
            .disabled(!missing.isEmpty)
            HStack(spacing: 8) {
                ForEach(others) { purpose in
                    Button { confirm(purpose) } label: {
                        Text(T(purpose.titleKey)).weg(.bodyStrong).multilineTextAlignment(.center)
                    }
                    .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
                }
            }
            Text(T("classify.swipeHint")).weg(.note).foregroundStyle(W.mute).multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(W.bg)
    }

    private func takeTitle(_ purpose: Purpose) -> String {
        switch purpose {
        case .business: return T("classify.take.business")
        case .commute: return T("classify.take.commute")
        case .privat: return T("classify.take.privat")
        }
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onChanged { value in
                if abs(value.translation.width) > abs(value.translation.height) { drag = value.translation.width }
            }
            .onEnded { value in
                let width = value.translation.width
                withAnimation(.easeOut(duration: 0.2)) { drag = 0 }
                if width > 110 { confirm(.business) } else if width < -110 { confirm(.privat) }
            }
    }

    // MARK: Ablauf

    private func start() {
        total = store.openTrips.count
        done = 0
        prefill()
    }

    /// Vorschlag übernehmen, solange die Fahrt noch keinen Zweck hat (wie im ganzen Formular).
    private func prefill() {
        guard draft.purpose == nil else { return }
        let suggestion = store.suggestion(for: draft)
        if draft.reason.isEmpty { draft.reason = suggestion.reason }
        if draft.partner.isEmpty { draft.partner = suggestion.partner }
    }

    private func confirm(_ purpose: Purpose) {
        guard let original = currentTrip else { advance(); return }
        // Fehlen Pflichtangaben für diesen Zweck: nicht übernehmen, sondern den Zweck zeigen und zur Fehlstelle springen.
        let missing: [MissingField] = Rules.missing(draft, as: purpose)
        if !missing.isEmpty {
            chosen = purpose
            Haptics.warning()
            let order: [(MissingField, Field)] = [(.from, .from), (.to, .to), (.reason, .reason), (.partner, .partner)]
            focus = order.first { missing.contains($0.0) }?.1
            return
        }
        focus = nil
        var next = draft
        next.purpose = purpose
        if purpose != .business {
            // Reisezweck und Partner gehören nur zu geschäftlichen Fahrten; Vorschlagswerte nicht mitnehmen.
            next.reason = original.reason
            next.partner = original.partner
        }
        next.classifiedTime = Date().timeIntervalSince1970
        if store.update(next, reason: T("reason.classified")) {
            Haptics.success()
            done += 1
            advance()
        }
    }

    private func advance() {
        guard let next = store.openTrips.first else {
            dismiss()
            return
        }
        currentID = next.id
        draft = next
        chosen = nil
        prefill()
    }
}
