import SwiftUI
import PhotoCore

/// Einordnen: eine offene Fahrt pro Blatt. Oben die Fahrt groß als Bild zwischen zwei Ständen, darunter die Frage nach dem
/// Zweck und genau die Angaben, die dafür noch fehlen (gelb). Unten „Ins Buch übernehmen“; danach kommt die nächste offene
/// Fahrt, „Später“ lässt eine offen liegen. Wischen über der Fahrt ordnet sie auch ein.
struct ClassifyView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var currentID: UUID
    @State private var draft: Trip
    @State private var total: Int = 0
    @State private var done = 0
    @State private var showEditor = false
    @State private var drag: CGFloat = 0
    /// Vom Nutzer gewählter Zweck; nil = der Vorschlag gilt.
    @State private var chosen: Purpose?
    /// In diesem Durchgang übersprungene Fahrten: bleiben offen im Eingang.
    @State private var skipped: Set<UUID> = []
    @State private var saveFailed = false
    @FocusState private var focus: Field?

    private enum Field: Hashable { case from, to, reason, partner }

    /// `chosen`: auf der Startseite schon angetippter Zweck.
    init(first: Trip, chosen: Purpose? = nil) {
        _currentID = State(initialValue: first.id)
        _draft = State(initialValue: first)
        _chosen = State(initialValue: chosen)
    }

    var body: some View {
        let purpose: Purpose = chosen ?? store.suggestion(for: draft).purpose
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topRow
                    trip(purpose)
                        .offset(x: drag)
                        .simultaneousGesture(swipe)
                    question(purpose)
                    details(purpose)
                    WegTextButton(title: T("classify.allDetails")) { showEditor = true }
                        .padding(.top, 12)
                }
                .wegMargin()
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            actions(purpose)
        }
        .wegScreen()
        .onAppear(perform: start)
        .alert(T("error.save.title"), isPresented: $saveFailed) {
            Button(T("common.close"), role: .cancel) { store.clearError() }
        } message: {
            Text(store.lastError ?? T("error.save"))
        }
        .sheet(isPresented: $showEditor) {
            TripEditorView(mode: .classify(draft))
        }
        .onChange(of: store.openTrips.map(\.id)) { _, ids in
            // Woanders eingeordnet (z. B. im ganzen Formular): weiter mit der nächsten offenen Fahrt.
            if !ids.contains(currentID) { advance() }
        }
    }

    private var currentTrip: Trip? { store.openTrips.first { $0.id == currentID } }

    // MARK: Fahrt

    private var topRow: some View {
        HStack(alignment: .center, spacing: 8) {
            WegCloseButton { dismiss() }
            Spacer(minLength: 8)
            if total > 1 {
                Text(T("classify.count", min(done + 1, total), total))
                    .weg(.bodyStrong).monospacedDigit().foregroundStyle(W.mute)
            }
        }
    }

    private func trip(_ purpose: Purpose) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(TripText.route(draft)).weg(.screenTitle).foregroundStyle(W.fg)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(TripText.when(draft) + " · " + TripText.km(draft)).weg(.body).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            TripPicture(draft, as: chosen, big: true)
                .padding(.top, 18)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func question(_ purpose: Purpose) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("classify.ask")).weg(.section).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            PurposePicker(highlighted: purpose, filled: true) { choose($0) }
            if chosen == nil {
                Text(T("inbox.suggestion", BasisText.long(store.suggestionBasis(for: draft)))).weg(.note)
                    .foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 28)
    }

    // MARK: Was fürs Finanzamt fehlt

    @ViewBuilder
    private func details(_ purpose: Purpose) -> some View {
        let missing: [MissingField] = Rules.missing(draft, as: purpose)
        let odoMissing: Bool = missing.contains(.odoStart) || missing.contains(.odoEnd)
        // Reihenfolge und Zahl der Felder bleiben beim Tippen gleich, nur der Rand wechselt. So springt nichts.
        VStack(alignment: .leading, spacing: 16) {
            Text(missing.isEmpty ? T("classify.tax") : T("classify.needs")).weg(.section).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if purpose == .business {
                VStack(alignment: .leading, spacing: 6) {
                    field(.reason, T("field.reason"), text: $draft.reason, missing: missing.contains(.reason))
                    SuggestionChips(items: reasonChips) { draft.reason = $0; focus = nil }
                }
                VStack(alignment: .leading, spacing: 6) {
                    field(.partner, T("field.partner"), text: $draft.partner, missing: missing.contains(.partner))
                    SuggestionChips(items: partnerChips) { draft.partner = $0; focus = nil }
                }
            }
            field(.from, T("classify.field.from"), text: $draft.from, missing: missing.contains(.from))
            field(.to, T("classify.field.to"), text: $draft.to, missing: missing.contains(.to))
            if odoMissing || Rules.odometerProblem(draft) {
                Button { showEditor = true } label: {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("classify.field.odo")).weg(.bodyStrong).foregroundStyle(W.fg)
                            WegWarning(odoMissing ? T("classify.missing") : T("editor.odoProblem"))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        WegChevron()
                    }
                    .padding(14)
                    .overlay(RoundedRectangle(cornerRadius: W.radius, style: .continuous).strokeBorder(W.ac2, lineWidth: 2))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if let gps = odoProposal { gpsRow(gps) }
        }
        .padding(.top, 28)
    }

    private func field(_ id: Field, _ title: String, text: Binding<String>, missing: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: W.radius, style: .continuous)
        return VStack(alignment: .leading, spacing: 6) {
            Text(title).weg(.label).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            TextField("", text: text, prompt: Text(T("classify.field.empty")).foregroundColor(W.mute))
                .font(W.font(.bodyStrong))
                .foregroundStyle(W.fg)
                .focused($focus, equals: id)
                .submitLabel(.done)
                .padding(.horizontal, 14)
                .frame(minHeight: 50)
                .background(missing ? W.ac2Tint : W.card, in: shape)
                .overlay(shape.strokeBorder(missing ? W.ac2 : W.stroke, lineWidth: missing ? 2 : 1))
                .accessibilityLabel(title)
                .accessibilityHint(missing ? T("classify.missing") : "")
        }
    }

    /// Tacho-Abgleich aus GPS: „Laut Standort 12,4 km · Tacho Ende etwa 84.542“ mit „Übernehmen“ (nur Vorschlag).
    private var odoProposal: OdoProposal? {
        Rules.odoProposal(for: draft, trips: store.trips, readings: store.readings)
    }

    private func gpsRow(_ gps: OdoProposal) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("classify.gps.line", gps.km.kmShort, gps.end.odo)).weg(.note).monospacedDigit().foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            WegTextButton(title: T("classify.gps.take")) {
                if draft.odoStart == nil { draft.odoStart = gps.start }
                draft.odoEnd = gps.end
                Haptics.tick()
            }
        }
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

    // MARK: Unten

    /// Ein Hauptknopf. Fehlt noch etwas, springt er zur ersten Fehlstelle, statt stumm gesperrt zu sein.
    private func actions(_ purpose: Purpose) -> some View {
        let canSkip: Bool = store.openTrips.contains { $0.id != currentID && !skipped.contains($0.id) }
        return VStack(spacing: 2) {
            Button { confirm(purpose) } label: { Text(T("classify.take")) }
                .buttonStyle(WegButtonStyle())
            if canSkip && focus == nil {
                WegTextButton(title: T("classify.skip"), centered: true) { skip() }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .wegMargin()
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(W.bg)
        .wegTopFade()
    }

    private func choose(_ purpose: Purpose) {
        chosen = purpose
        Haptics.tick()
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
            let order: [(MissingField, Field)] = [(.reason, .reason), (.partner, .partner), (.from, .from), (.to, .to)]
            focus = order.first { missing.contains($0.0) }?.1
            // Nur die Tachostände fehlen: Die stehen im ganzen Formular.
            if focus == nil { showEditor = true }
            return
        }
        // Tacho läuft rückwärts oder die Strecke ist unglaubhaft lang: erst prüfen.
        guard !Rules.odometerProblem(draft) else {
            Haptics.warning()
            showEditor = true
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
        } else {
            saveFailed = true
        }
    }

    /// Diese Fahrt offen lassen und die nächste zeigen.
    private func skip() {
        skipped.insert(currentID)
        done += 1
        advance()
    }

    private func advance() {
        focus = nil
        guard let next = store.openTrips.first(where: { !skipped.contains($0.id) }) else {
            dismiss()
            return
        }
        currentID = next.id
        draft = next
        chosen = nil
        prefill()
    }
}
