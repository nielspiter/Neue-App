import SwiftUI
import PhotoCore

/// Fahrt von Hand, Einordnen einer offenen Fahrt, fehlende Angaben ergänzen oder Ändern (Fehlendes gelb).
/// Ändern einer gespeicherten Fahrt verlangt einen Grund und wird eine sichtbare Korrekturzeile (A4).
struct TripEditorView: View {
    enum Mode {
        case new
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

    @State private var trip: Trip
    @State private var changeReason = ""
    @State private var start: Date
    @State private var end: Date
    @State private var confirmDelete = false
    @State private var showMissing: Bool
    @State private var saveFailed = false
    /// Vorgeschlagener Tachostand zu Beginn; folgt Datum und Fahrzeug, solange nichts anderes eingetippt wurde.
    @State private var autoOdo: Double?
    @State private var returnDraft: Trip?
    @State private var splitting = false
    @State private var mergeTarget: Trip?
    @State private var newPlace: Place?
    @State private var routeOptions: [Double] = []
    @State private var routeState: RouteState = .idle

    private enum RouteState: Equatable { case idle, loading, failed(String) }

    /// Für „Fahrt von Hand“ mit vorgewähltem Ziel (`presetTo`) oder zum Nachtragen einer Lücke (`presetOdo`).
    /// `presetTrip`: vorbereiteter Entwurf (z. B. Rückfahrt), wird als neue Fahrt gespeichert.
    init(mode: Mode, presetTo: String = "", presetOdo: (Double, Double)? = nil, presetTrip: Trip? = nil) {
        self.mode = mode
        self.hasPresetOdo = presetOdo != nil || presetTrip?.odoStart != nil
        let initial: Trip
        switch mode {
        case .new where presetTrip != nil:
            initial = presetTrip!
        case .new:
            let now = Date()
            initial = Trip(vehicleID: "", startTime: now.addingTimeInterval(-1800).timeIntervalSince1970, endTime: now.timeIntervalSince1970,
                           to: presetTo, odoStart: presetOdo?.0, odoEnd: presetOdo?.1)
        case .classify(let t), .edit(let t), .complete(let t):
            initial = t
        }
        var highlights = false
        if case .complete = mode { highlights = true }
        _showMissing = State(initialValue: highlights)
        _trip = State(initialValue: initial)
        _start = State(initialValue: initial.start)
        _end = State(initialValue: initial.end)
    }

    private var isNew: Bool { if case .new = mode { return true } else { return false } }
    private var isEdit: Bool { if case .edit = mode { return true } else { return false } }

    /// Fahrzeuge zur Auswahl; ein stillgelegtes nur, wenn die Fahrt schon dazu gehört.
    private var vehicleChoices: [Vehicle] {
        store.vehicles.filter { !$0.isRetired || $0.id == trip.vehicleID }
    }

    /// Der Entwurf mit den gewählten Zeiten.
    private var draft: Trip {
        var next = trip
        next.startTime = start.timeIntervalSince1970
        next.endTime = max(end, start).timeIntervalSince1970
        return next
    }

    private var cannotSave: Bool {
        if Rules.odometerBackwards(trip) { return true }
        guard isEdit else { return false }
        return changeReason.trimmed.isEmpty || store.trips.first { $0.id == trip.id } == draft
    }

    var body: some View {
        NavigationStack {
            styledForm
            .sheet(item: $newPlace) { draft in
                PlaceForm(place: draft)
            }
            .sheet(item: $returnDraft) { draft in
                TripEditorView(mode: .new, presetTrip: draft)
            }
            .sheet(isPresented: $splitting) {
                if let stored = store.trips.first(where: { $0.id == trip.id }) {
                    SplitTripView(trip: stored) { dismiss() }
                }
            }
            .confirmationDialog(T("merge.title"),
                                isPresented: Binding(get: { mergeTarget != nil }, set: { if !$0 { mergeTarget = nil } }),
                                titleVisibility: .visible, presenting: mergeTarget) { next in
                Button(T("merge.confirm")) {
                    if let stored = store.trips.first(where: { $0.id == trip.id }), store.merge(stored, with: next) {
                        dismiss()
                    } else {
                        saveFailed = true
                    }
                    mergeTarget = nil
                }
                Button(T("common.cancel"), role: .cancel) { mergeTarget = nil }
            } message: { next in
                Text(T("merge.message", next.start.timeShort, next.end.timeShort))
            }
            .alert(T("editor.delete.confirm"), isPresented: $confirmDelete) {
                Button(T("editor.delete"), role: .destructive) {
                    let reason = changeReason.trimmed.isEmpty ? T("reason.deleted") : changeReason.trimmed
                    if store.delete(trip, reason: reason) { dismiss() } else { saveFailed = true }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("editor.delete.message"))
            }
            .alert(T("error.save.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) { store.clearError() }
            } message: {
                Text(store.lastError ?? T("error.save"))
            }
            .onAppear(perform: prefill)
            .onChange(of: start) { old, new in
                // Ende wandert mit, bleibt aber nie vor dem Beginn und nie in der Zukunft.
                let moved = end.addingTimeInterval(new.timeIntervalSince(old))
                end = min(max(new, moved), max(new, Date()))
                followOdo()
            }
            .onChange(of: trip.vehicleID) { _, _ in followOdo() }
            .onChange(of: trip.from + "|" + trip.to) { _, _ in
                routeOptions = []
                routeState = .idle
                // Nur beim Entwurf: Eine gespeicherte Fahrt behält ihre Kilometer, wenn nur die Schreibweise korrigiert wird.
                if isNew { trip.routeKm = nil }
            }
        }
    }

    private var styledForm: some View {
        form
            .font(W.font(.body))
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
            .wegKeyboardDone()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(cannotSave)
                }
            }
    }

    private var form: some View {
        Form {
            // Fahrzeug auch nachträglich wechseln (Fahrt beim falschen Auto erfasst); beim Ändern mit Grund protokolliert.
            if vehicleChoices.count > 1 {
                Picker(T("trips.vehicle"), selection: $trip.vehicleID) {
                    ForEach(vehicleChoices) { Text($0.name).tag($0.id) }
                }
            }
            Section(T("editor.purpose")) {
                Picker(T("field.purpose"), selection: $trip.purpose) {
                    ForEach(Purpose.allCases) { Text(T($0.titleKey)).tag(Purpose?.some($0)) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(highlight(.purpose))
            }
            Section(T("editor.when")) {
                DatePicker(T("field.start"), selection: $start, in: ...Date())
                DatePicker(T("field.end"), selection: $end, in: start...max(start, Date()))
            }
            Section(T("editor.route")) {
                TextField(T("field.from"), text: $trip.from).listRowBackground(highlight(.from))
                TextField(T("field.to"), text: $trip.to).listRowBackground(highlight(.to))
                if !store.places.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(store.places) { place in
                                Button { pick(place) } label: {
                                    Text(place.name)
                                        .weg(.note)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .foregroundStyle(W.fg)
                                        .overlay(Capsule(style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
                                        .frame(minHeight: 44)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            if let draft = Rules.placeDraft(from: trip, places: store.places) {
                Section {
                    Button(T("editor.rememberPlace")) { newPlace = draft }
                }
            }
            if !trip.from.trimmed.isEmpty && !trip.to.trimmed.isEmpty {
                routeSection
            }
            Section(T("editor.odometer")) {
                OdometerField(title: T("field.odoStart"), value: $trip.odoStart, scannable: true,
                              scanHint: Rules.odoBefore(draft, trips: store.trips, readings: store.readings))
                    .listRowBackground(highlight(.odoStart))
                OdometerField(title: T("field.odoEnd"), value: $trip.odoEnd, scannable: true,
                              scanHint: trip.odoStart ?? Rules.odoBefore(draft, trips: store.trips, readings: store.readings))
                    .listRowBackground(highlight(.odoEnd))
                if Rules.odometerProblem(trip) {
                    Text(T("editor.odoProblem"))
                        .weg(.noteStrong)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .foregroundStyle(W.onAc2)
                        .background(W.ac2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                } else if trip.distance > 0 {
                    KeyValueRow(T("field.km"), value: trip.distance.km)
                }
                if let gps = Rules.odoProposal(for: draft, trips: store.trips, readings: store.readings) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("classify.gps.line", gps.km.kmShort, gps.end.odo)).weg(.note).foregroundStyle(W.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("classify.gps.take")) {
                            if trip.odoStart == nil { trip.odoStart = gps.start }
                            trip.odoEnd = gps.end
                        }
                        .buttonStyle(.borderless)
                        .frame(minHeight: 44)
                    }
                }
            }
            if trip.purpose == .business {
                Section(T("editor.business")) {
                    VStack(alignment: .leading, spacing: 8) {
                        TextField(T("field.reason"), text: $trip.reason)
                        SuggestionChips(items: Rules.reasonChips(history: store.trips, current: trip.reason,
                                                                 localize: { T($0) })) { trip.reason = $0 }
                    }
                    .listRowBackground(highlight(.reason))
                    VStack(alignment: .leading, spacing: 8) {
                        TextField(T("field.partner"), text: $trip.partner)
                        SuggestionChips(items: Rules.partnerSuggestions(typed: trip.partner, history: store.trips,
                                                                        places: store.places)) { trip.partner = $0 }
                    }
                    .listRowBackground(highlight(.partner))
                    TextField(T("field.detour"), text: $trip.detour)
                }
            }
            Section(T("field.note")) {
                TextField(T("field.note"), text: $trip.note, axis: .vertical)
            }
            moreActions
        }
    }

    /// Unterer Teil des Formulars: Rückfahrt, Aufteilen, Zusammenführen, Grund der Änderung und Löschen.
    @ViewBuilder
    private var moreActions: some View {
        if !isNew, let stored = store.trips.first(where: { $0.id == trip.id }) {
            Section {
                Button(T("editor.returnTrip")) { startReturn(of: stored) }
                if stored.distance > 1 {
                    Button(T("editor.split")) { splitting = true }
                }
                if let next = Rules.mergeCandidate(after: stored, in: store.trips) {
                    Button(T("editor.merge", next.to.trimmed.isEmpty ? next.end.timeShort : next.to)) {
                        mergeTarget = next
                    }
                }
            } footer: {
                Text(T("editor.more.footer"))
            }
        }
        if isEdit {
            Section {
                TextField(T("editor.changeReason"), text: $changeReason)
            } header: {
                Text(T("editor.changeReason.header"))
            } footer: {
                Text(T("editor.changeReason.footer"))
            }
        }
        if !isNew {
            Section {
                Button(T("editor.delete"), role: .destructive) { confirmDelete = true }
            }
        }
    }

    private var title: String {
        switch mode {
        case .new: return T("editor.title.new")
        case .classify: return T("editor.title.classify")
        case .edit: return T("editor.title.edit")
        case .complete: return T("editor.title.complete")
        }
    }

    private func highlight(_ field: MissingField) -> Color? {
        showMissing && Rules.missing(trip).contains(field) ? W.ac2.opacity(0.35) : nil
    }

    private func prefill() {
        if trip.vehicleID.isEmpty { trip.vehicleID = store.drivingVehicleID }
        if isNew, !hasPresetOdo, trip.odoStart == nil {
            // Beginn nicht vor dem Ende der letzten Fahrt, sonst überschneiden sich beide.
            let ends: [Double] = store.trips.filter { !$0.deleted && $0.vehicleID == trip.vehicleID }.map(\.endTime)
            if let last = ends.max(), last > start.timeIntervalSince1970, last < Date().timeIntervalSince1970 {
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

    /// Tacho Beginn aus dem Buch: letzter Stand vor dieser Fahrt. Selbst eingetippte Werte bleiben.
    private func followOdo() {
        guard isNew, !hasPresetOdo, trip.odoStart == autoOdo else { return }
        var next = Rules.odoBefore(draft, trips: store.trips, readings: store.readings)
        if next == nil, Calendar.current.isDateInToday(start) {
            next = store.suggestedOdoStart(vehicleID: trip.vehicleID)
        }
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
        returnDraft = Rules.returnTrip(of: stored, now: Date())
    }

    /// „Kilometer aus Route“: Start und Ziel gehen erst auf Knopfdruck an Apples Kartendienst; bis zu drei Routen zur Wahl.
    private var routeSection: some View {
        Section {
            Button {
                Task { await loadRoutes() }
            } label: {
                HStack {
                    Text(T("route.calculate"))
                    Spacer()
                    if routeState == .loading { ProgressView() }
                }
            }
            .disabled(routeState == .loading)
            if case .failed(let message) = routeState {
                Text(message).weg(.note).foregroundStyle(W.mute)
            }
            if !routeOptions.isEmpty {
                SuggestionChips(items: routeOptions.map { "\($0.km) km" }) { picked in
                    if let km = routeOptions.first(where: { "\($0.km) km" == picked }) {
                        trip = Rules.applyingRoute(km, to: trip)
                    }
                }
            }
            if let km = trip.routeKm, trip.odoStart == nil {
                KeyValueRow(T("route.used"), value: km.km)
            }
        } footer: {
            Text(T("route.footer"))
        }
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
        do {
            routeOptions = try await RouteKm.options(from: address(for: trip.from), to: address(for: trip.to))
            routeState = .idle
        } catch RouteKm.Failure.address {
            routeState = .failed(T("route.error.address"))
        } catch {
            routeState = .failed(T("route.error.route"))
        }
    }

    private func pick(_ place: Place) {
        if trip.from.trimmed.isEmpty { trip.from = place.name } else { trip.to = place.name }
        if trip.to == place.name, let purpose = place.purpose {
            trip.purpose = purpose
            if trip.partner.isEmpty { trip.partner = place.partner }
        }
    }

    private func save() {
        trip = draft
        // Unvollständig darf gespeichert werden, bleibt aber sichtbar „unvollständig“ (lieber gelb als verloren).
        showMissing = true
        let ok: Bool
        switch mode {
        case .new: ok = store.add(trip)
        case .classify: ok = store.update(trip, reason: T("reason.classified"))
        case .edit: ok = store.update(trip, reason: changeReason.trimmed)
        case .complete: ok = store.update(trip, reason: T("reason.completed"))
        }
        if ok {
            Haptics.success()
            dismiss()
        } else {
            saveFailed = true
        }
    }
}

/// Abgelesenen Kilometerstand eintragen; passt er nicht zu den Ständen davor oder danach, kommt ein gelber Hinweis.
struct OdometerSheet: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var value: Double?
    @State private var date = Date()
    @State private var failed = false

    var body: some View {
        let id = store.drivingVehicleID
        let known = store.suggestedOdoStart(vehicleID: id)
        NavigationStack {
            Form {
                Section {
                    KmField(input: $value, caption: store.drivingVehicle.map { T("odo.value") + " · " + $0.name } ?? T("odo.value"))
                        .padding(.vertical, 6)
                    OdoScanRow(value: $value, hint: known)
                    DatePicker(T("setup.readAt"), selection: $date, in: ...max(Date(), date))
                } footer: {
                    if let known { Text(T("odo.known", known.odo)) }
                }
                if let value, Rules.readingProblem(value, at: date.timeIntervalSince1970, trips: store.trips,
                                                   readings: store.readings, vehicleID: id) {
                    Text(T("odo.mismatch"))
                        .weg(.noteStrong)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .foregroundStyle(W.onAc2)
                        .background(W.ac2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                if failed {
                    Text(store.lastError ?? T("error.save")).weg(.note).foregroundStyle(W.danger)
                }
                Section {
                    Text(T("odo.scan.privacy")).weg(.note).foregroundStyle(W.mute)
                }
            }
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
            .wegKeyboardDone()
            .navigationTitle(T("plus.odometer"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(value == nil)
                }
            }
        }
    }

    private func save() {
        guard let value else { return }
        let reading = OdometerReading(vehicleID: store.drivingVehicleID, time: date.timeIntervalSince1970, value: value)
        if store.addReading(reading) {
            Haptics.success()
            dismiss()
        } else {
            failed = true
        }
    }
}

/// Fahrt starten und beenden (ohne Standort; die Fahrt landet offen im Eingang).
struct RecordSheet: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var odo: Double?
    @State private var destination = ""
    @State private var failed = false

    /// Tacho Ende unter dem Beginn: so nicht speichern.
    private var backwards: Bool {
        guard let start = store.running?.odoStart, let odo else { return false }
        return odo < start
    }

    var body: some View {
        NavigationStack {
            Form {
                if let running = store.running {
                    Section {
                        KeyValueRow(T("record.since"), value: "\(running.start.dayShort) · \(running.start.timeShort)")
                        if let a = running.odoStart { KeyValueRow(T("field.odoStart"), value: a.odo) }
                    }
                    Section {
                        KmField(input: $odo, caption: T("field.odoEnd"))
                            .padding(.vertical, 6)
                        OdoScanRow(value: $odo, hint: running.odoStart ?? store.suggestedOdoStart(vehicleID: running.vehicleID))
                        if backwards {
                            Text(T("odo.inconsistent")).weg(.noteStrong).foregroundStyle(W.fg)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            TextField(T("field.to"), text: $destination)
                            SuggestionChips(items: store.places.map(\.name).filter { $0 != destination }) { destination = $0 }
                        }
                    }
                    Section {
                        BlockButton(title: T("record.stop"), glyph: .stop, action: stop)
                            .disabled(backwards)
                        if failed {
                            Text(store.lastError ?? T("error.save")).weg(.note).foregroundStyle(W.danger)
                        }
                        Button(T("record.cancel"), role: .destructive) {
                            store.cancelRecording()
                            dismiss()
                        }
                    }
                } else {
                    Section {
                        KmField(input: $odo, caption: T("field.odoStart"))
                            .padding(.vertical, 6)
                        OdoScanRow(value: $odo, hint: store.suggestedOdoStart(vehicleID: store.drivingVehicleID))
                    } footer: {
                        Text(T("record.hint"))
                    }
                    Section {
                        BlockButton(title: T("record.start"), glyph: .play) {
                            store.startRecording(odoStart: odo)
                            Haptics.success()
                            dismiss()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
            .wegKeyboardDone()
            .navigationTitle(store.running == nil ? T("plus.record") : T("plus.record.stop"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .onAppear {
                if store.running == nil { odo = store.suggestedOdoStart(vehicleID: store.drivingVehicleID) }
            }
        }
    }

    private func stop() {
        if store.stopRecording(odoEnd: odo, to: destination.trimmed) {
            Haptics.success()
            dismiss()
        } else {
            failed = true
        }
    }
}

/// Fahrt aufteilen (z. B. privater Halt auf einer Dienstfahrt): Kilometer bis zum Halt, Uhrzeit und Name des Halts.
/// Der erste Teil wird als Korrekturzeile „Aufgeteilt“ gespeichert, der zweite landet offen im Eingang.
struct SplitTripView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let trip: Trip
    let onDone: () -> Void

    @State private var km: Double?
    @State private var time: Date
    @State private var stop = ""
    @State private var failed = false

    init(trip: Trip, onDone: @escaping () -> Void) {
        self.trip = trip
        self.onDone = onDone
        _km = State(initialValue: (trip.distance / 2).rounded())
        _time = State(initialValue: Date(timeIntervalSince1970: (trip.startTime + trip.endTime) / 2))
    }

    private var valid: Bool {
        Rules.split(trip, afterKm: km ?? 0, at: time, stop: stop) != nil && !stop.trimmed.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    KeyValueRow(T("field.km"), value: trip.distance.km)
                    OdometerField(title: T("split.km"), value: $km)
                    DatePicker(T("split.time"), selection: $time, in: trip.start...max(trip.start, trip.end))
                    TextField(T("split.stop"), text: $stop)
                } footer: {
                    Text(T("split.footer"))
                }
                if failed {
                    Text(store.lastError ?? T("error.save")).weg(.note).foregroundStyle(W.danger)
                }
            }
            .font(W.font(.body))
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
            .wegKeyboardDone()
            .navigationTitle(T("editor.split"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        if store.split(trip, afterKm: km ?? 0, at: time, stop: stop) {
                            Haptics.success()
                            dismiss()
                            onDone()
                        } else {
                            failed = true
                        }
                    }.disabled(!valid)
                }
            }
        }
    }
}
