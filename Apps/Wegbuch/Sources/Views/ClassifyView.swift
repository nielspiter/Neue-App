import SwiftUI
import PhotoCore

/// Einordnen: eine offene Fahrt pro Blatt. Oben ihr Stück im Band, darunter die Fahrtart und genau die Angaben, die dafür
/// gebraucht werden. Nach dem Eintragen kommt die nächste offene Fahrt, „Später“ lässt eine offen liegen.
/// Wischen über der Fahrt ordnet sie auch ein.
struct ClassifyView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var currentID: UUID
    @State private var draft: Trip
    @State private var total: Int = 0
    @State private var done = 0
    @State private var showEditor = false
    @State private var drag: CGFloat = 0
    /// Vom Nutzer gewählte Fahrtart; nil = der Vorschlag gilt.
    @State private var chosen: Purpose?
    /// Auf der Startseite fehlte etwas: gleich zur Fehlstelle.
    private let jumps: Bool
    /// Start und Ziel fehlten beim Öffnen; die Felder bleiben dann stehen, auch wenn sie ausgefüllt sind.
    @State private var asksFrom = false
    @State private var asksTo = false
    /// Der Reisezweck fehlte beim Öffnen: Auswahl zum Antippen zeigen (sie bleibt stehen, damit nichts springt).
    @State private var asksReason = false
    /// In diesem Durchgang übersprungene Fahrten: bleiben offen im Eingang.
    @State private var skipped: Set<UUID> = []
    @State private var saveFailed = false
    /// Die gezeigte Fahrt samt Vorschlag; weicht die Eingabe davon ab, geht sie nicht still verloren.
    @State private var opened: Trip?
    @State private var asksDiscard = false
    @FocusState private var focus: Field?

    private enum Field: Hashable { case from, to, reason, partner }

    /// `chosen`: auf der Startseite schon angetippte Fahrtart.
    init(first: Trip, chosen: Purpose? = nil) {
        jumps = chosen != nil
        _currentID = State(initialValue: first.id)
        _draft = State(initialValue: first)
        _chosen = State(initialValue: chosen)
    }

    var body: some View {
        let purpose: Purpose = chosen ?? store.suggestion(for: draft).purpose
        WegPage("", count: total > 1 ? T("classify.count", min(done + 1, total), total) : nil, onLeave: { if hasChanges { asksDiscard = true } else { dismiss() } }) {
            tripPart
                .offset(x: drag)
                .simultaneousGesture(swipe)
            VStack(alignment: .leading, spacing: 0) {
                question(purpose)
                details(purpose)
            }
            .wegMargin()
            .wegKeyboardDone()
        } foot: {
            actions(purpose)
        }
        .onAppear(perform: start)
        .keepsDraft(hasChanges, asking: $asksDiscard) { dismiss() }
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

    private var hasChanges: Bool { opened.map { $0 != draft } ?? false }

    // MARK: Fahrt

    private var tripPart: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(TripText.route(draft)).weg(.tripName).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(TripText.when(draft)).wegNote()
            }
            .wegMargin()
            RoadStrip(draft, in: store.roadTrips, readings: store.readings, target: chosen, filled: chosen != nil,
                      lacking: chosen.map { !Rules.missing(draft, as: $0).isEmpty } ?? false)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
        .contentShape(Rectangle())
    }

    private func question(_ purpose: Purpose) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("classify.ask")).wegSection()
            PurposePicker(selected: purpose) { choose($0) }
            if chosen == nil {
                Text(T("inbox.suggestion", BasisText.long(store.suggestionBasis(for: draft))) + ".").wegNote()
            }
        }
        .padding(.top, 18)
    }

    // MARK: Angaben

    @ViewBuilder
    private func details(_ purpose: Purpose) -> some View {
        let missing: [MissingField] = Rules.missing(draft, as: purpose)
        let odoMissing: Bool = missing.contains(.odoStart) || missing.contains(.odoEnd)
        // Reihenfolge und Zahl der Felder bleiben beim Tippen gleich. So springt nichts.
        VStack(alignment: .leading, spacing: 0) {
            if purpose == .business {
                Text(missing.isEmpty ? T("classify.tax") : T("classify.needs")).wegSection().padding(.bottom, 2)
                field(.reason, T("field.reason"), text: $draft.reason, prompt: T("field.reason.ask"), missing: missing.contains(.reason))
                if asksReason || focus == .reason {
                    SuggestionChips(items: reasonChips) { draft.reason = $0; focus = nil }
                        .padding(.vertical, 10)
                }
                field(.partner, T("field.partner"), text: $draft.partner, prompt: T("classify.field.empty"), missing: missing.contains(.partner))
                let partners: [String] = partnerChips
                if !partners.isEmpty {
                    SuggestionChips(items: partners) { draft.partner = $0; focus = nil }
                        .padding(.vertical, 10)
                }
            }
            if asksFrom {
                field(.from, T("field.from"), text: $draft.from, prompt: T("classify.field.empty"), missing: missing.contains(.from))
            }
            if asksTo {
                field(.to, T("field.to"), text: $draft.to, prompt: T("classify.field.empty"), missing: missing.contains(.to))
            }
            if odoMissing {
                WegTapField(title: T("classify.field.odo"), value: T("classify.field.empty"), missing: true) { showEditor = true }
            } else if Rules.odometerProblem(draft) {
                WegWarning(T("editor.odoProblem")).padding(.top, 12)
            }
            if let gps = odoProposal { gpsRow(gps) }
            TripDoubts(trip: draft)
            WegRow(T("classify.allDetails"), line: false) { showEditor = true }
        }
        .padding(.top, purpose == .business ? 18 : 8)
    }

    private func field(_ id: Field, _ title: String, text: Binding<String>, prompt: String, missing: Bool) -> some View {
        WegField(title, missing: missing) {
            WegTextInput(title: title, text: text, prompt: prompt, missing: missing).focused($focus, equals: id)
        }
    }

    /// Tacho-Abgleich aus GPS: „Laut Standort 12,4 km, Tacho Ende etwa 84.542“ mit „Übernehmen“ (nur Vorschlag).
    private var odoProposal: OdoProposal? {
        Rules.odoProposal(for: draft, trips: store.trips, readings: store.readings)
    }

    private func gpsRow(_ gps: OdoProposal) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("classify.gps.line", gps.km.kmShort, gps.end.odo)).wegNote()
            WegTextButton(title: T("classify.gps.take")) {
                draft = Rules.taking(gps, for: draft)
                Haptics.tick()
            }
        }
        .padding(.top, 12)
    }

    /// Reisezwecke zum Antippen (zuletzt benutzte und feste Liste).
    private var reasonChips: [String] {
        Rules.reasonChips(history: store.trips, current: draft.reason, localize: { T($0) })
    }

    /// Geschäftspartner beim Tippen; ohne Eingabe nur, wenn das Feld gerade bearbeitet wird oder leer ist.
    private var partnerChips: [String] {
        guard focus == .partner || draft.partner.trimmed.isEmpty else { return [] }
        return Rules.partnerSuggestions(typed: draft.partner, history: store.trips, places: store.places)
    }

    // MARK: Unten

    /// Ein Hauptknopf. Fehlt noch etwas, sagt er was und führt dorthin.
    private func actions(_ purpose: Purpose) -> some View {
        let canSkip: Bool = store.openTrips.contains { $0.id != currentID && !skipped.contains($0.id) }
        let missing: MissingField? = Rules.missing(draft, as: purpose).first
        return VStack(spacing: 2) {
            Button(missing.map { T("wait.missing", T($0.titleKey)) } ?? TripText.book(purpose)) { confirm(purpose) }
                .buttonStyle(WegButtonStyle(kind: missing == nil ? .main : .waiting))
            if canSkip && focus == nil {
                WegTextButton(title: T("classify.skip"), ink: W.fg, centered: true) { skip() }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
    }

    private func choose(_ purpose: Purpose) {
        withAnimation(.easeInOut(duration: 0.3)) { chosen = purpose }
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
        guard total == 0 else { return }
        total = store.openTrips.count
        done = 0
        prefill()
        if jumps, let chosen {
            let missing: [MissingField] = Rules.missing(draft, as: chosen)
            Task { @MainActor in
                // Erst wenn das Blatt steht, nimmt das Feld die Tastatur an.
                try? await Task.sleep(nanoseconds: 500_000_000)
                focus = target(missing)
            }
        }
    }

    private func target(_ missing: [MissingField]) -> Field? {
        let order: [(MissingField, Field)] = [(.reason, .reason), (.partner, .partner), (.from, .from), (.to, .to)]
        return order.first { missing.contains($0.0) }?.1
    }

    /// Vorschlag übernehmen, solange die Fahrt noch keine Fahrtart hat (wie im ganzen Formular).
    private func prefill() {
        asksFrom = draft.from.trimmed.isEmpty || Rules.isCoordinates(draft.from)
        asksTo = draft.to.trimmed.isEmpty || Rules.isCoordinates(draft.to)
        defer {
            asksReason = draft.reason.trimmed.isEmpty
            opened = draft
        }
        guard draft.purpose == nil else { return }
        let suggestion = store.suggestion(for: draft)
        if draft.reason.isEmpty { draft.reason = suggestion.reason }
        if draft.partner.isEmpty { draft.partner = suggestion.partner }
    }

    private func confirm(_ purpose: Purpose) {
        guard let original = currentTrip else { advance(); return }
        // Fehlen Pflichtangaben für diese Fahrtart: nicht übernehmen, sondern sie zeigen und zur Fehlstelle springen.
        let missing: [MissingField] = Rules.missing(draft, as: purpose)
        if !missing.isEmpty {
            chosen = purpose
            Haptics.warning()
            focus = target(missing)
            // Nur die Tachostände fehlen: Die stehen im ganzen Formular.
            if focus == nil && target(missing) == nil { showEditor = true }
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
        next.classifiedTime = WegClock.now.timeIntervalSince1970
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
        guard next.id != currentID else { return }
        currentID = next.id
        draft = next
        chosen = nil
        prefill()
    }
}
