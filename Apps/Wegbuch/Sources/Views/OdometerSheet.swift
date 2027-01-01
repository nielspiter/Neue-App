import SwiftUI
import PhotoCore

/// Abgelesenen Kilometerstand eintragen. Zeigt sofort, ob er zum Buch passt; steht mehr auf dem Tacho, lassen sich die
/// Kilometer gleich einer Fahrt zuordnen (`onAssign`: bekannter Stand, neuer Stand).
struct OdometerSheet: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    var onAssign: (Double, Double) -> Void = { _, _ in }
    @State private var value: Double? = WegShot.number("shotOdo")
    @State private var date = WegClock.now
    @State private var pickingDay = false
    @State private var failed = false
    /// Ein zweiter Tipp beim Schließen trägt den Stand nicht noch einmal ein.
    @State private var saved = false

    var body: some View {
        let id = store.drivingVehicleID
        let known = store.suggestedOdoStart(vehicleID: id)
        let problem: Bool = value.map {
            Rules.readingProblem($0, at: date.timeIntervalSince1970, trips: store.trips, readings: store.readings, vehicleID: id)
        } ?? false
        // Dieselbe Rechnung wie im Bericht: Was schon in Fahrten ohne Tachostand steht, fehlt nicht.
        let gap: OdometerGap? = problem ? nil : value.flatMap {
            Rules.gap(before: OdometerReading(vehicleID: id, time: date.timeIntervalSince1970, value: $0), trips: store.trips,
                      readings: store.readings)
        }
        WegPage(T("odo.ask"), note: known.map { T("odo.known", $0.odo) }, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                DigitCells(value: $value, caption: T("odo.value"), height: 84)
                    .padding(.top, 22)
                if problem { WegWarning(T("odo.mismatch")).padding(.top, 14) }
                if let gap, let value {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        RoadMark(kind: .hole).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("odo.more", gap.km.kmShort)).weg(.bodyStrong).foregroundStyle(W.fg)
                            Text(T("odo.more.text", value.odo)).wegNote()
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 16)
                }
                OdoScanRow(value: $value, hint: known).padding(.top, 20)
                WegTapField(title: T("setup.readAt"), value: date.dayAndTime) { pickingDay = true }
                    .padding(.top, 6)
                vehicleField
                Text(T("odo.scan.privacy")).wegNote().padding(.top, 14)
                if failed { Text(store.lastError ?? T("error.save")).wegNote(W.danger).padding(.top, 10) }
            }
            .wegMargin()
            .wegKeyboardDone()
        } foot: {
            VStack(spacing: 6) {
                Button(value == nil ? T("setup.odo.prompt") : T("odo.save")) { save() }
                    .buttonStyle(WegButtonStyle(kind: value == nil ? .waiting : .main))
                    .disabled(value == nil)
                if let gap, gap.tripIDs.isEmpty, let value {
                    WegTextButton(title: T("odo.save.assign", gap.km.kmShort), centered: true) {
                        guard save() else { return }
                        onAssign(gap.fromKm, value)
                    }
                }
            }
        }
        .onDisappear { if failed { store.clearError() } }
        .sheet(isPresented: $pickingDay) {
            DaySheet(title: T("setup.readAt"), date: date, limits: Date(timeIntervalSince1970: 0)...WegClock.now) { date = $0 }
        }
    }

    @ViewBuilder
    private var vehicleField: some View {
        let shown = Text(TripText.vehicle(store.drivingVehicle)).weg(.body).foregroundStyle(W.fg)
        if store.usableVehicles.count > 1 {
            Menu {
                Picker(T("trips.vehicle"), selection: Binding(get: { store.drivingVehicleID }, set: { store.selectVehicle($0) })) {
                    ForEach(store.usableVehicles) { Text($0.name).tag($0.id) }
                }
            } label: {
                WegField(T("trips.vehicle")) {
                    HStack {
                        shown
                        Spacer(minLength: 8)
                        WegChevron()
                    }
                }
                .contentShape(Rectangle())
            }
            .accessibilityLabel(T("trips.vehicle"))
        } else {
            WegField(T("trips.vehicle")) { shown }
        }
    }

    @discardableResult
    private func save() -> Bool {
        guard let value, !saved else { return false }
        let reading = OdometerReading(vehicleID: store.drivingVehicleID, time: date.timeIntervalSince1970, value: value)
        guard store.addReading(reading) else {
            failed = true
            return false
        }
        saved = true
        Haptics.success()
        dismiss()
        return true
    }
}

/// Fahrt starten (nur ohne bekannten Tachostand) und beenden, ohne Standort; die Fahrt landet offen im Eingang.
struct RecordSheet: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var odo: Double?
    /// Stand beim Losfahren; übernommen vom letzten bekannten Stand und hier zu berichtigen.
    @State private var odoStart: Double?
    @State private var confirmCancel = false
    @State private var destination = ""
    @State private var failed = false
    /// Laufende Fahrt beim Öffnen; hält die Seite ruhig, während sie sich nach dem Beenden schließt.
    @State private var shown: Trip?

    /// Tacho Ende unter dem Beginn: so nicht speichern.
    private var backwards: Bool {
        guard let odoStart, let odo else { return false }
        return odo < odoStart
    }

    var body: some View {
        Group {
            if let running = shown ?? store.running { stopPage(running) } else { startPage }
        }
        .onAppear {
            shown = store.running
            odoStart = store.running?.odoStart
        }
        .onDisappear { if failed { store.clearError() } }
        .alert(T("record.cancel.title"), isPresented: $confirmCancel) {
            Button(T("record.cancel"), role: .destructive) {
                store.cancelRecording()
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("record.cancel.message"))
        }
    }

    private func stopPage(_ running: Trip) -> some View {
        var sofar = running
        sofar.odoStart = odoStart
        sofar.odoEnd = backwards ? nil : odo
        sofar.endTime = WegClock.now.timeIntervalSince1970
        return WegPage(T("plus.record.stop"), note: T("inbox.head.running", running.start.timeShort), onLeave: { dismiss() }) {
            RoadStrip(sofar, in: store.roadTrips, readings: store.readings, kind: .running).padding(.top, 16)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("odo.ask")).wegSection().padding(.top, 18)
                DigitCells(value: $odo, caption: T("field.odoEnd")).padding(.top, 10)
                if backwards { WegWarning(T("odo.inconsistent")).padding(.top, 12) }
                OdoScanRow(value: $odo, hint: odoStart ?? store.suggestedOdoStart(vehicleID: running.vehicleID))
                    .padding(.top, 12)
                OdometerField(title: T("field.odoStart"), value: $odoStart, missing: odoStart == nil)
                    .padding(.top, 6)
                Text(T("record.start.check")).wegNote()
                TripDoubts(trip: sofar)
                WegField(T("field.to")) { WegTextInput(title: T("field.to"), text: $destination) }
                    .padding(.top, 6)
                SuggestionChips(items: store.places.map(\.name).filter { $0 != destination }) { destination = $0 }
                    .padding(.top, 12)
                if failed { Text(store.lastError ?? T("error.save")).wegNote(W.danger).padding(.top, 10) }
                WegTextButton(title: T("record.cancel"), ink: W.danger) {
                    confirmCancel = true
                }
                .padding(.top, 14)
            }
            .wegMargin()
            .wegKeyboardDone()
        } foot: {
            Button(backwards ? T("wait.odo") : T("record.stop")) { stop() }
                .buttonStyle(WegButtonStyle(kind: backwards ? .waiting : .main))
                .disabled(backwards)
        }
    }

    private var startPage: some View {
        WegPage(T("odo.ask"), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 14) {
                DigitCells(value: $odo, caption: T("field.odoStart"))
                OdoScanRow(value: $odo, hint: store.suggestedOdoStart(vehicleID: store.drivingVehicleID))
                Text(T("record.hint")).wegNote()
            }
            .wegMargin()
            .padding(.top, 20)
            .wegKeyboardDone()
        } foot: {
            Button(T("record.start")) {
                store.startRecording(odoStart: odo)
                Haptics.success()
                dismiss()
            }
            .buttonStyle(WegButtonStyle())
        }
        .onAppear { odo = store.startStand(vehicleID: store.drivingVehicleID) }
    }

    private func stop() {
        if store.stopRecording(odoStart: odoStart, odoEnd: odo, to: destination.trimmed) {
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
    /// Ein zweiter Tipp beim Schließen teilt nicht noch einmal.
    @State private var saved = false

    init(trip: Trip, onDone: @escaping () -> Void) {
        self.trip = trip
        self.onDone = onDone
        _km = State(initialValue: (trip.distance / 2).rounded())
        _time = State(initialValue: trip.localStart.addingTimeInterval((trip.endTime - trip.startTime) / 2))
    }

    /// Der gewählte Zeitpunkt; ausgewählt wird in der Ortszeit der Fahrt.
    private var moment: Date { time.addingTimeInterval(trip.start.timeIntervalSince(trip.localStart)) }

    private var valid: Bool {
        Rules.split(trip, afterKm: km ?? 0, at: moment, stop: stop) != nil && !stop.trimmed.isEmpty
    }

    var body: some View {
        WegPage(T("editor.split"), note: TripText.route(trip) + ", " + TripText.when(trip.localStart, trip.localEnd, inside: true), onLeave: { dismiss() }) {
            RoadStrip(trip, in: store.roadTrips, readings: store.readings).padding(.top, 16)
            VStack(alignment: .leading, spacing: 0) {
                OdometerField(title: T("split.km"), value: $km, missing: km == nil)
                WegField(T("split.time")) {
                    DatePicker("", selection: $time, in: trip.localStart...max(trip.localStart, trip.localEnd))
                        .labelsHidden()
                        .tint(W.ac)
                        .environment(\.locale, WegLanguage.locale)
                        .accessibilityLabel(T("split.time"))
                }
                WegField(T("split.stop"), missing: stop.trimmed.isEmpty) {
                    WegTextInput(title: T("split.stop"), text: $stop, missing: stop.trimmed.isEmpty)
                }
                Text(T("split.footer")).wegNote().padding(.top, 12)
                if failed { Text(store.lastError ?? T("error.save")).wegNote(W.danger).padding(.top, 10) }
            }
            .wegMargin()
            .padding(.top, 10)
            .wegKeyboardDone()
        } foot: {
            Button(stop.trimmed.isEmpty ? T("wait.missing", T("split.stop")) : (valid ? T("editor.split") : T("split.check"))) { save() }
                .buttonStyle(WegButtonStyle(kind: valid ? .main : .waiting))
                .disabled(!valid)
        }
        .onDisappear { if failed { store.clearError() } }
    }

    private func save() {
        guard !saved else { return }
        guard store.split(trip, afterKm: km ?? 0, at: moment, stop: stop) else {
            failed = true
            return
        }
        saved = true
        Haptics.success()
        dismiss()
        onDone()
    }
}
