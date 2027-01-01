import SwiftUI
import PhotoCore

/// Fahrt von Hand, Lücke nachtragen, ganzes Formular beim Einordnen, fehlende Angaben ergänzen oder Ändern.
/// Ändern einer gespeicherten Fahrt verlangt einen Grund und wird eine sichtbare Korrekturzeile (A4).
struct TripEditorView: View {
    enum Mode {
        case new
        /// Fehlende Kilometer zwischen zwei Ständen als Fahrt nachtragen.
        case gap(Double, Double)
        case classify(Trip)
        case edit(Trip)
        /// Eingeordnet, aber Pflichtangaben fehlen: ergänzen ohne eigenen Grund.
        case complete(Trip)
    }

    @Environment(LogbookStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    let mode: Mode
    private let hasPresetOdo: Bool
    /// Fehlende Angaben beim Öffnen (nur `complete`); sie bleiben oben stehen, auch wenn sie ausgefüllt sind.
    private let needed: [MissingField]

    @State private var trip: Trip
    @State private var changeReason = ""
    @State private var start: Date
    @State private var end: Date
    /// Beim Nachtragen einer Lücke kennt die App die Uhrzeit nicht; sie bleibt leer, bis jemand sie einträgt.
    @State private var timeSet: Bool
    @State private var limits: ClosedRange<Date>
    /// Fahrten vor und nach der Lücke.
    @State private var gapDays: (Date, Date)?
    /// Nachbarn der Lücke, wie sie beim Öffnen waren (nach dem Sichern gibt es die Lücke nicht mehr).
    @State private var neighbours: RoadAround?
    @State private var gapFrom = ""
    @State private var gapTo = ""
    @State private var suggested: Purpose?
    /// Hier angetippte Fahrtart: färbt das Stück im Band sofort um.
    @State private var picked = false
    @State private var showAll: Bool
    @State private var showNotes = false
    /// „Fahrt von Hand“: Die vorausgefüllte Zeile ist aufgeklappt.
    @State private var showRest = false
    @State private var pickingTime = false
    @State private var confirmDelete = false
    @State private var saveFailed = false
    @State private var filled = false
    /// Stand beim Öffnen; weicht der Entwurf davon ab, geht er nicht still verloren.
    @State private var opened: TripEntry?
    @State private var asksDiscard = false
    /// Vorgeschlagener Tachostand zu Beginn; folgt Datum und Fahrzeug, solange nichts anderes eingetippt wurde.
    @State private var autoOdo: Double?
    @State private var returnDraft: Trip?
    @State private var splitting = false
    @State private var mergeTarget: Trip?
    @State private var newPlace: Place?
    @State private var routeOptions: [Double] = []
    @State private var routeState: RouteState = .idle
    @State private var wantsOdoStart = false
    @State private var wantsOdoEnd = false
    @FocusState private var focus: Field?

    private enum RouteState: Equatable { case idle, loading, failed(String) }
    private enum Field: Hashable { case from, to, reason, partner, detour, note, changeReason }

    /// Für „Fahrt von Hand“ mit vorgewähltem Ziel (`presetTo`).
    /// `presetTrip`: vorbereiteter Entwurf (z. B. Rückfahrt), wird als neue Fahrt gespeichert.
    init(mode: Mode, presetTo: String = "", presetTrip: Trip? = nil) {
        self.mode = mode
        let now = WegClock.now
        let initial: Trip
        var known = presetTrip?.odoStart != nil
        var needed: [MissingField] = []
        var isGap = false
        var isComplete = false
        switch mode {
        case .new:
            initial = presetTrip ?? Trip(vehicleID: "", startTime: now.addingTimeInterval(-1800).timeIntervalSince1970,
                                         endTime: now.timeIntervalSince1970, to: presetTo)
        case .gap(let a, let b):
            initial = Trip(vehicleID: "", startTime: now.addingTimeInterval(-1800).timeIntervalSince1970,
                           endTime: now.timeIntervalSince1970, odoStart: a, odoEnd: b)
            known = true
            isGap = true
        case .complete(let t):
            initial = t
            needed = Rules.missing(t)
            isComplete = true
        case .classify(let t), .edit(let t):
            initial = t
        }
        self.hasPresetOdo = known
        self.needed = needed
        _trip = State(initialValue: initial)
        // Gezeigt und gewählt wird die Ortszeit der Fahrt (`draft` rechnet zurück).
        _start = State(initialValue: initial.localStart)
        _end = State(initialValue: initial.localEnd)
        _timeSet = State(initialValue: !isGap)
        _showAll = State(initialValue: !isComplete)
        let first = Date(timeIntervalSince1970: 0)
        _limits = State(initialValue: first...max(now, initial.localEnd))
    }

    private var isNew: Bool {
        switch mode {
        case .new, .gap: return true
        default: return false
        }
    }
    private var isGap: Bool { if case .gap = mode { return true } else { return false } }
    private var isByHand: Bool { if case .new = mode { return true } else { return false } }
    private var isEdit: Bool { if case .edit = mode { return true } else { return false } }

    /// Fahrzeuge zur Auswahl; ein stillgelegtes nur, wenn die Fahrt schon dazu gehört.
    private var vehicleChoices: [Vehicle] {
        store.vehicles.filter { !$0.isRetired || $0.id == trip.vehicleID }
    }

    /// Der Entwurf mit den gewählten Zeiten.
    private var draft: Trip {
        var next = trip
        let from: Date = start
        let to: Date = max(end, start)
        // Unberührte Zeiten bleiben genau, wie sie sind; geänderte verschieben sich um den Abstand zur Ortszeit der Fahrt.
        if from != trip.localStart { next.startTime = from.addingTimeInterval(trip.start.timeIntervalSince(trip.localStart)).timeIntervalSince1970 }
        if to != trip.localEnd { next.endTime = to.addingTimeInterval(trip.end.timeIntervalSince(trip.localEnd)).timeIntervalSince1970 }
        return next
    }

    private var stored: Trip? { store.trips.first { $0.id == trip.id } }

    private var entry: TripEntry { TripEntry(trip: trip, start: start, end: end, timeSet: timeSet, reason: changeReason) }
    private var hasChanges: Bool { opened.map { $0 != entry } ?? false }

    /// Fehlt die Angabe noch? Beim Ändern und Ausfüllen gleich gezeigt.
    private func lacks(_ field: MissingField) -> Bool {
        if field == .purpose { return trip.purpose == nil }
        return Rules.missing(trip).contains(field)
    }

    var body: some View {
        page
            .sheet(item: $newPlace) { draft in
                PlaceForm(place: draft)
            }
            .sheet(item: $returnDraft) { draft in
                TripEditorView(mode: .new, presetTrip: draft)
            }
            .sheet(isPresented: $splitting) {
                if let stored { SplitTripView(trip: stored) { dismiss() } }
            }
            .sheet(isPresented: $pickingTime) {
                WhenSheet(start: start, end: end, limits: limits) { a, b in
                    start = a
                    end = b
                    timeSet = true
                    followOdo()
                }
            }
            .confirmationDialog(T("merge.title"),
                                isPresented: Binding(get: { mergeTarget != nil }, set: { if !$0 { mergeTarget = nil } }),
                                titleVisibility: .visible, presenting: mergeTarget) { next in
                Button(T("merge.confirm")) {
                    if let stored, store.merge(stored, with: next) { dismiss() } else { saveFailed = true }
                    mergeTarget = nil
                }
                Button(T("common.cancel"), role: .cancel) { mergeTarget = nil }
            } message: { next in
                Text(mergeText(next))
            }
            .alert(T("editor.delete.confirm"), isPresented: $confirmDelete) {
                Button(T("editor.delete"), role: .destructive) {
                    let reason = changeReason.trimmed.isEmpty ? T("reason.deleted") : changeReason.trimmed
                    if store.delete(trip, reason: reason) { dismiss() } else { saveFailed = true }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(TripText.route(trip) + ", " + trip.localStart.dayMid + ". " + T("editor.delete.message"))
            }
            .alert(T("error.save.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) { store.clearError() }
            } message: {
                Text(store.lastError ?? T("error.save"))
            }
            .onAppear {
                prefill()
                if lacksPrefilled { showRest = true }
                if opened == nil { opened = entry }
            }
            .keepsDraft(hasChanges, asking: $asksDiscard) { dismiss() }
            .onChange(of: trip.vehicleID) { old, _ in
                if isNew { followOdo() } else { trip = Rules.movedVehicle(draft, from: old, trips: store.trips, readings: store.readings) }
            }
            .onChange(of: trip.from + "|" + trip.to) { _, _ in
                routeOptions = []
                routeState = .idle
                // Nur beim Entwurf: Eine gespeicherte Fahrt behält ihre Kilometer, wenn nur die Schreibweise korrigiert wird.
                if isNew { trip.routeKm = nil }
            }
    }

    /// Was beim Zusammenführen herauskommt: Zeiten, Kilometer beider Fahrten und die Fahrtart für die ganze Strecke.
    private func mergeText(_ next: Trip) -> String {
        let text: String = T("merge.message", next.localStart.timeShort, next.localEnd.timeShort)
        guard let stored else { return text }
        let whole = Rules.merge(stored, with: next, limit: store.mergeLimit(stored, next))
        let kind: String = whole.purpose.map { T($0.titleKey) } ?? T("report.open")
        let skipped: String = whole.skippedKm.map { T("trip.skipped", $0.kmShort) + ". " } ?? ""
        return T("merge.total", whole.distance.kmShort, kind) + " " + skipped + text
    }

    // MARK: Seite

    private var page: some View {
        WegPage(title, note: subtitle, onLeave: { if hasChanges { asksDiscard = true } else { dismiss() } }) {
            // Von Hand enger: Die Zeile mit den vorausgefüllten Pflichtangaben steht ganz über dem Knopf.
            strip.padding(.top, isByHand ? 0 : 12)
            VStack(alignment: .leading, spacing: 0) {
                if !needed.isEmpty { neededBox.padding(.top, 18) }
                // Eingeklappt steht der Vorschlag gleich bei den fehlenden Ständen.
                if !showAll && needed.contains(.odoEnd) { odoHelp }
                if showAll {
                    allFields
                } else {
                    restOfBusiness
                    WegRow(T("editor.showAll")) { withAnimation { showAll = true } }
                }
                if timeSet { TripDoubts(trip: draft) }
                moreActions
                if firstMissing != nil && canSaveIncomplete {
                    WegTextButton(title: T("editor.saveIncomplete")) { save() }.padding(.top, 8)
                }
            }
            .wegMargin()
            .padding(.top, isByHand ? 2 : 10)
            .wegKeyboardDone()
        } foot: {
            foot
        }
    }

    private var title: String {
        switch mode {
        case .new: return T("plus.manual")
        case .gap(let a, let b): return T("gap.title", (b - a).kmShort)
        case .classify: return T("editor.title.classify")
        case .edit: return T("editor.title.edit")
        case .complete: return needed.count == 1 ? T("editor.needs.one") : T("editor.needs", needed.count)
        }
    }

    private var subtitle: String? {
        switch mode {
        case .new: return nil
        case .gap: return gapDays.map { T("gap.between", $0.0.dayMid, $0.1.dayMid) }
        case .classify, .edit, .complete: return TripText.route(trip) + ", " + TripText.when(start, end, inside: true)
        }
    }

    @ViewBuilder
    private var strip: some View {
        if case .gap(let a, let b) = mode {
            let around = neighbours ?? Rules.roadAround(gapFrom: a, to: b, in: store.roadTrips, readings: store.readings,
                                                           vehicleID: trip.vehicleID)
            RoadStrip(before: around.before, main: .hole, after: around.after, label: TripText.km(b - a), km: b - a,
                      start: a, end: b, target: trip.purpose, filled: filled || picked, beforeKm: around.beforeKm,
                      afterKm: around.afterKm)
        } else {
            RoadStrip(draft, in: store.roadTrips, readings: store.readings, target: trip.purpose, filled: picked, lacking: !Rules.missing(trip).isEmpty,
                      height: needed.isEmpty ? 60 : 104)
        }
    }

    // MARK: Felder

    /// Die fehlenden Angaben zuerst, gelb umrandet.
    private var neededBox: some View {
        let open: Bool = needed.contains { lacks($0) }
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(needed, id: \.self) { field in
                input(field, line: field != needed.last)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .overlay(shape.strokeBorder(open ? W.ac2 : W.line, lineWidth: open ? 2 : 1))
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var allFields: some View {
        if isByHand { byHandFields } else { formFields }
    }

    /// Fahrt von Hand: zuerst, was nur Sie wissen (Ziel, Tacho Ende, Anlass); was die App schon kennt, steht als eine Zeile
    /// darunter. Fehlt davon eine Pflichtangabe, stehen die Felder offen da.
    @ViewBuilder
    private var byHandFields: some View {
        WegPair { rest(.to) } second: { rest(.odoEnd) }
        odoHelp
        purposeField.padding(.top, 8)
        restOfBusiness
        if showRest {
            if vehicleChoices.count > 1 { vehicleField }
            WegPair { rest(.from) } second: { rest(.odoStart) }
            whenField
            helpersForRoute
            extras
        } else {
            WegTapField(title: T("editor.prefilled"), value: prefilledText) {
                withAnimation { showRest = true }
            }
            .onChange(of: lacksPrefilled) { _, lacks in
                if lacks { showRest = true }
            }
            helpersForRoute
        }
    }

    /// Von dem, was die App vorausfüllt, fehlt eine Pflichtangabe.
    private var lacksPrefilled: Bool { isByHand && (trip.from.trimmed.isEmpty || trip.odoStart == nil) }

    /// „Start Büro, heute, 9:05 bis 9:20, Tacho Beginn 84.333“, dazu das Fahrzeug bei mehreren und eine vorhandene Notiz.
    private var prefilledText: String {
        var parts: [String] = []
        if vehicleChoices.count > 1 { parts.append(TripText.vehicle(store.vehicle(trip.vehicleID))) }
        parts.append(T("field.from") + " " + trip.from.trimmed)
        parts.append(TripText.when(start, end, inside: true))
        if let stand = trip.odoStart { parts.append(T("field.odoStart") + "\u{00A0}" + stand.odo) }
        if trip.purpose == .business && !trip.detour.trimmed.isEmpty { parts.append(trip.detour.trimmed) }
        if !trip.note.trimmed.isEmpty { parts.append(trip.note.trimmed) }
        return parts.joined(separator: ", ")
    }

    private var whenField: some View {
        WegTapField(title: T("editor.when"), value: timeSet ? TripText.when(start, end) : T("classify.field.empty"),
                    missing: !timeSet) { pickingTime = true }
    }

    @ViewBuilder
    private var formFields: some View {
        if vehicleChoices.count > 1 { vehicleField }
        WegPair { rest(.from) } second: { rest(.to) }
        helpersForRoute
        whenField
        // Die Stände einer Lücke stehen fest, sie sind unter dem Bild zu lesen.
        if !isGap {
            WegPair { rest(.odoStart) } second: { rest(.odoEnd) }
            odoHelp
        }
        if !needed.contains(.purpose) { purposeField.padding(.top, 14) }
        restOfBusiness
        extras
    }

    @ViewBuilder
    private var restOfBusiness: some View {
        if trip.purpose == .business {
            rest(.reason)
            rest(.partner)
        }
    }

    @ViewBuilder
    private func rest(_ field: MissingField) -> some View {
        if !needed.contains(field) { input(field) }
    }

    @ViewBuilder
    private func input(_ field: MissingField, line: Bool = true) -> some View {
        let missing: Bool = lacks(field)
        switch field {
        case .from:
            WegField(placeTitle(.from), missing: missing, line: line) {
                WegTextInput(title: T("field.from"), text: $trip.from, missing: missing).focused($focus, equals: .from)
            }
        case .to:
            WegField(placeTitle(.to), missing: missing, line: line) {
                WegTextInput(title: T("field.to"), text: $trip.to, missing: missing).focused($focus, equals: .to)
            }
        case .odoStart:
            OdometerField(title: T("field.odoStart"), value: $trip.odoStart, missing: missing, scannable: true,
                          scanHint: Rules.odoBefore(draft, trips: store.trips, readings: store.readings), wantsFocus: $wantsOdoStart)
        case .odoEnd:
            OdometerField(title: T("field.odoEnd"), value: $trip.odoEnd, missing: missing, scannable: true,
                          scanHint: trip.odoStart ?? Rules.odoBefore(draft, trips: store.trips, readings: store.readings),
                          wantsFocus: $wantsOdoEnd)
        case .reason:
            VStack(alignment: .leading, spacing: 8) {
                WegField(T("field.reason"), missing: missing, line: line) {
                    WegTextInput(title: T("field.reason"), text: $trip.reason, prompt: T("field.reason.ask"), missing: missing)
                        .focused($focus, equals: .reason)
                }
                if missing || focus == .reason {
                    SuggestionChips(items: Rules.reasonChips(history: store.trips, current: trip.reason, localize: { T($0) })) {
                        trip.reason = $0
                        focus = nil
                    }
                    .padding(.bottom, 8)
                }
            }
        case .partner:
            VStack(alignment: .leading, spacing: 8) {
                WegField(T("field.partner"), missing: missing, line: line) {
                    WegTextInput(title: T("field.partner"), text: $trip.partner, missing: missing).focused($focus, equals: .partner)
                }
                if missing || focus == .partner {
                    SuggestionChips(items: Rules.partnerSuggestions(typed: trip.partner, history: store.trips, places: store.places)) {
                        trip.partner = $0
                        focus = nil
                    }
                    .padding(.bottom, 8)
                }
            }
        case .purpose:
            purposeField.padding(.vertical, 10)
        }
    }

    /// „Start (Vorschlag)“, solange der Ort aus den Nachbarfahrten stammt und niemand ihn geändert hat.
    private func placeTitle(_ field: MissingField) -> String {
        let guess: String = field == .from ? gapFrom : gapTo
        let value: String = field == .from ? trip.from : trip.to
        let name: String = T(field.titleKey)
        return isGap && !guess.isEmpty && guess == value ? T("field.suggested", name) : name
    }

    private var purposeField: some View {
        VStack(alignment: .leading, spacing: 8) {
            if trip.purpose == nil {
                HStack(spacing: 8) {
                    Text(T("field.purpose")).weg(.small).foregroundStyle(W.mute)
                    Spacer(minLength: 0)
                    MissTag()
                }
            }
            PurposePicker(selected: trip.purpose) { purpose in
                withAnimation(.easeInOut(duration: 0.3)) {
                    trip.purpose = purpose
                    picked = true
                }
                Haptics.tick()
            }
            if let suggested, suggested == trip.purpose {
                Text(T("inbox.suggestion", BasisText.short(store.suggestionBasis(for: trip)))).wegNote()
            }
        }
        .padding(.bottom, 6)
    }

    private var vehicleField: some View {
        Menu {
            Picker(T("trips.vehicle"), selection: $trip.vehicleID) {
                ForEach(vehicleChoices) { Text($0.name).tag($0.id) }
            }
        } label: {
            WegField(T("trips.vehicle")) {
                HStack {
                    Text(TripText.vehicle(store.vehicle(trip.vehicleID))).weg(.body).foregroundStyle(W.fg)
                    Spacer(minLength: 8)
                    WegChevron()
                }
            }
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("trips.vehicle"))
        .accessibilityValue(store.vehicle(trip.vehicleID)?.name ?? "")
    }

    /// Gespeicherte Orte und „Kilometer aus Route“, solange sie helfen: beim Ausfüllen der Orte oder ohne Endstand.
    @ViewBuilder
    private var helpersForRoute: some View {
        let typing: Bool = focus == .from || focus == .to
        let emptyPlace: Bool = trip.from.trimmed.isEmpty || trip.to.trimmed.isEmpty
        let names: [String] = store.places.map(\.name).filter { $0 != trip.from && $0 != trip.to && !$0.trimmed.isEmpty }
        if (typing || emptyPlace) && !names.isEmpty {
            FlowLayout(spacing: 8) {
                ForEach(store.places.filter { names.contains($0.name) }) { place in
                    WegChip(title: place.name) { pick(place) }
                }
            }
            .padding(.vertical, 10)
        }
        if !isGap && !emptyPlace && (typing || trip.odoEnd == nil || !routeOptions.isEmpty || routeState != .idle) {
            routeSection
        }
    }

    /// „Kilometer aus Route“: Start und Ziel gehen erst auf Knopfdruck an Apples Kartendienst; bis zu drei Routen zur Wahl.
    private var routeSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                WegTextButton(title: T("route.calculate")) { Task { await loadRoutes() } }
                    .disabled(routeState == .loading)
                if routeState == .loading { ProgressView() }
            }
            if case .failed(let message) = routeState { Text(message).wegNote(W.fg) }
            if !routeOptions.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(routeOptions, id: \.self) { km in
                        WegChip(title: T("report.km", km.km)) { trip = Rules.applyingRoute(km, to: trip) }
                    }
                }
            }
            if let km = trip.routeKm, trip.odoStart == nil {
                Text(T("route.used") + ": " + T("report.km", km.km)).wegNote(W.fg)
            }
            Text(T("route.footer")).wegNote()
        }
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var odoHelp: some View {
        if Rules.odometerProblem(trip) { WegWarning(T("editor.odoProblem")).padding(.top, 10) }
        if let gps = Rules.odoProposal(for: draft, trips: store.trips, readings: store.readings) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("classify.gps.line", gps.km.kmShort, gps.end.odo)).wegNote()
                WegTextButton(title: T("classify.gps.take")) {
                    trip = Rules.taking(gps, for: trip)
                    Haptics.tick()
                }
            }
            .padding(.top, 10)
        }
    }

    /// Umweg, Notiz und „Ziel als Ort merken“.
    @ViewBuilder
    private var extras: some View {
        let business: Bool = trip.purpose == .business
        let used: Bool = !trip.note.isEmpty || (business && !trip.detour.isEmpty)
        if showNotes || used {
            if business {
                WegField(T("field.detour")) {
                    WegTextInput(title: T("field.detour"), text: $trip.detour).focused($focus, equals: .detour)
                }
            }
            WegField(T("field.note")) {
                TextField("", text: $trip.note, prompt: Text(T("classify.field.empty")).foregroundColor(W.mute), axis: .vertical)
                    .font(W.font(.body))
                    .foregroundStyle(W.fg)
                    .focused($focus, equals: .note)
                    .accessibilityLabel(T("field.note"))
            }
        } else {
            WegRow(business ? T("editor.notes") : T("field.note"), value: T("common.empty")) {
                showNotes = true
                focus = business ? .detour : .note
            }
        }
        if let place = Rules.placeDraft(from: trip, places: store.places) {
            WegRow(T("editor.rememberPlace")) { newPlace = place }
        }
    }

    /// Unterer Teil: Rückfahrt, Aufteilen, Zusammenführen, Grund der Änderung und Löschen.
    @ViewBuilder
    private var moreActions: some View {
        if isEdit {
            WegField(T("editor.changeReason"), missing: changeReason.trimmed.isEmpty && stored != draft) {
                WegTextInput(title: T("editor.changeReason"), text: $changeReason).focused($focus, equals: .changeReason)
            }
            Text(T("editor.changeReason.footer")).wegNote().padding(.top, 8)
        }
        if !isNew, showAll, let stored {
            VStack(alignment: .leading, spacing: 0) {
                WegRow(T("editor.returnTrip")) { startReturn(of: stored) }
                if stored.distance > 1 {
                    WegRow(T("editor.split")) { splitting = true }
                }
                if let next = Rules.mergeCandidate(after: stored, in: store.trips, readings: store.readings) {
                    WegRow(T("editor.merge", next.to.trimmed.isEmpty ? next.end.timeShort : next.to)) { mergeTarget = next }
                }
                Text(T("editor.more.footer")).wegNote().padding(.top, 8)
                WegTextButton(title: T("editor.delete"), ink: W.danger) { confirmDelete = true }
                    .padding(.top, 8)
            }
            .padding(.top, 20)
        }
    }

    // MARK: Fuß

    /// Hinweis, was das Buch über ein spätes Nachtragen festhält (nur, was es wirklich tut).
    private var lateNote: String? {
        guard isNew else { return nil }
        let day: Date
        if timeSet { day = end } else if let next = gapDays?.1 { day = next } else { return nil }
        if WegClock.isToday(day) { return nil }
        var probe = trip
        probe.endTime = day.timeIntervalSince1970
        return WegClock.now > Rules.deadline(of: probe) ? T("editor.late.after") : T("editor.late.today")
    }

    /// Was als Erstes noch fehlt; danach heißt der Knopf so und führt dorthin.
    private var firstMissing: String? {
        if Rules.odometerBackwards(trip) { return T("wait.odo") }
        if isEdit {
            if stored == draft { return T("wait.unchanged") }
            return changeReason.trimmed.isEmpty ? T("wait.missing", T("editor.changeReason")) : nil
        }
        if !timeSet { return T("wait.missing", T("field.time")) }
        return Rules.missing(trip).first.map { T("wait.missing", T($0.titleKey)) }
    }

    private var foot: some View {
        let waiting: String? = firstMissing
        return VStack(spacing: 10) {
            if let lateNote {
                Text(lateNote).wegNote().frame(maxWidth: .infinity, alignment: .leading)
            }
            Button { waiting == nil ? save() : showMissing() } label: { Text(waiting ?? action) }
                .buttonStyle(WegButtonStyle(kind: waiting == nil ? .main : .waiting))
        }
    }

    private var action: String {
        switch mode {
        case .gap: return T("gap.close")
        case .edit: return T("editor.saveChange")
        case .complete: return T("classify.take")
        case .new, .classify: return trip.purpose.map { TripText.book($0) } ?? T("common.save")
        }
    }

    /// Unvollständig darf gespeichert werden, bleibt aber sichtbar gelb (lieber gelb als verloren).
    private var canSaveIncomplete: Bool {
        guard !isEdit, timeSet, !Rules.odometerBackwards(trip) else { return false }
        if isNew { return true }
        return trip.purpose != nil && stored != draft
    }

    private func showMissing() {
        Haptics.warning()
        if Rules.odometerBackwards(trip) {
            showAll = true
            wantsOdoEnd = true
            return
        }
        if isEdit {
            focus = .changeReason
            return
        }
        if !timeSet {
            pickingTime = true
            return
        }
        switch Rules.missing(trip).first {
        case .from:
            showRest = true
            focus = .from
        case .to: focus = .to
        case .odoStart:
            showRest = true
            wantsOdoStart = true
        case .odoEnd: wantsOdoEnd = true
        case .reason: focus = .reason
        case .partner: focus = .partner
        case .purpose, .none: focus = nil
        }
    }

    // MARK: Ablauf

    private func prefill() {
        if trip.vehicleID.isEmpty { trip.vehicleID = store.drivingVehicleID }
        if case .gap(let a, let b) = mode {
            prefillGap(a, b)
            return
        }
        if isNew, !hasPresetOdo, trip.odoStart == nil {
            // Beginn nicht vor dem Ende der letzten Fahrt, sonst überschneiden sich beide.
            let ends: [Double] = store.trips.filter { !$0.deleted && $0.vehicleID == trip.vehicleID }.map(\.endTime)
            if let last = ends.max(), last > start.timeIntervalSince1970, last < WegClock.now.timeIntervalSince1970 {
                start = Date(timeIntervalSince1970: last)
            }
            followOdo()
        }
        if case .classify = mode, trip.purpose == nil {
            let suggestion = store.suggestion(for: trip)
            trip.purpose = suggestion.purpose
            if trip.reason.isEmpty { trip.reason = suggestion.reason }
            if trip.partner.isEmpty { trip.partner = suggestion.partner }
        }
    }

    /// Start und Ziel aus den Nachbarfahrten als Vorschlag; die Zeit muss zwischen beiden liegen und bleibt leer.
    private func prefillGap(_ a: Double, _ b: Double) {
        guard gapDays == nil else { return }
        let hint = Rules.gapHint(from: a, to: b, trips: store.trips, readings: store.readings, vehicleID: store.drivingVehicleID,
                                 activeID: store.activeVehicleID)
        trip.vehicleID = hint.vehicleID
        neighbours = Rules.roadAround(gapFrom: a, to: b, in: store.roadTrips, readings: store.readings, vehicleID: hint.vehicleID)
        gapFrom = hint.start
        gapTo = hint.end
        if trip.from.isEmpty { trip.from = hint.start }
        if trip.to.isEmpty { trip.to = hint.end }
        let now = WegClock.now
        let lower: Date = hint.after ?? limits.lowerBound
        let upper: Date = max(min(hint.before ?? now, now), lower)
        limits = lower...upper
        end = upper
        start = max(upper.addingTimeInterval(-1800), lower)
        if let after = hint.after { gapDays = (after, upper) }
        // Nur ein Vorschlag mit echtem Grund (Ort, Arbeitsweg, frühere Fahrt) wird vorgewählt.
        switch store.suggestionBasis(for: draft) {
        case .homeWork, .place, .earlierTrip:
            let suggestion = store.suggestion(for: draft)
            trip.purpose = suggestion.purpose
            trip.reason = suggestion.reason
            trip.partner = suggestion.partner
            suggested = suggestion.purpose
        default: break
        }
    }

    /// Tacho Beginn aus dem Buch: letzter Stand vor dieser Fahrt. Selbst eingetippte Werte bleiben.
    private func followOdo() {
        guard isNew, !hasPresetOdo, trip.odoStart == autoOdo else { return }
        let known: KnownStand? = Rules.startStand(for: draft, trips: store.trips, readings: store.readings)
        var next: Double? = known?.value
        if next == nil, WegClock.isToday(start) {
            next = store.suggestedOdoStart(vehicleID: trip.vehicleID)
        }
        if let autoOdo { trip.clearEstimate(autoOdo) }
        if let known, known.isCalculated { trip.markEstimated(known.value) }
        autoOdo = next
        trip.odoStart = next
    }

    /// Rückfahrt ist eine neue Fahrt und zählt für die Gratis-Grenze.
    private func startReturn(of stored: Trip) {
        guard core.purchases.hasAccess || store.tripsThisMonth() < Rules.freeTripsPerMonth else {
            dismiss()
            let services = core
            Task { @MainActor in
                // Erst dieses Blatt schließen, dann die Bezahlseite zeigen.
                try? await Task.sleep(nanoseconds: 500_000_000)
                services.isPaywallPresented = true
            }
            return
        }
        returnDraft = Rules.returnTrip(of: stored, now: WegClock.now)
    }

    /// Adresse zum Text: gespeicherter Ort mit Adresse, sonst der Text selbst.
    private func address(for text: String) -> String {
        let key = text.trimmed.lowercased()
        if let place = store.places.first(where: { $0.name.trimmed.lowercased() == key }), !place.address.trimmed.isEmpty {
            return place.address
        }
        return text
    }

    @MainActor
    private func loadRoutes() async {
        routeState = .loading
        routeOptions = []
        let from: String = trip.from
        let to: String = trip.to
        do {
            let found: [Double] = try await RouteKm.options(from: address(for: from), to: address(for: to))
            guard RouteKm.stillAsked(from: from, to: to, for: trip) else { return }
            routeOptions = found
            routeState = .idle
        } catch RouteKm.Failure.address {
            guard RouteKm.stillAsked(from: from, to: to, for: trip) else { return }
            routeState = .failed(T("route.error.address"))
        } catch {
            guard RouteKm.stillAsked(from: from, to: to, for: trip) else { return }
            routeState = .failed(T("route.error.route"))
        }
    }

    private func pick(_ place: Place) {
        let toStart: Bool = focus == .from || (focus != .to && trip.from.trimmed.isEmpty)
        focus = nil
        if toStart {
            trip.from = place.name
            return
        }
        trip.to = place.name
        if let purpose = place.purpose {
            trip.purpose = purpose
            if trip.partner.isEmpty { trip.partner = place.partner }
        }
    }

    private func save() {
        // Während sich das Loch füllt, ist der Knopf noch zu sehen.
        guard !filled else { return }
        focus = nil
        trip = draft
        let ok: Bool
        switch mode {
        case .new: ok = store.add(trip)
        case .gap: ok = store.add(Rules.closingGap(trip, trips: store.trips, readings: store.readings))
        case .classify: ok = store.update(trip, reason: T("reason.classified"))
        case .edit: ok = store.update(trip, reason: changeReason.trimmed)
        case .complete: ok = store.update(trip, reason: T("reason.completed"))
        }
        guard ok else {
            saveFailed = true
            return
        }
        Haptics.success()
        guard isGap, trip.purpose != nil, Rules.missing(trip).isEmpty else {
            dismiss()
            return
        }
        // Das Loch füllt sich, dann schließt das Blatt.
        withAnimation(.easeInOut(duration: 0.45)) { filled = true }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            dismiss()
        }
    }
}
