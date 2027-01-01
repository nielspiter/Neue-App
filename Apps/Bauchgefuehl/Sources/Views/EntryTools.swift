import SwiftUI
import SwiftData
import Charts
import PhotosUI
import PhotoCore

// MARK: - Messwerte (Gewicht, Blutdruck, Blutzucker) – ohne Bewertung, ohne Zielwerte

struct MeasureView: View {
    @Environment(\.modelContext) private var context
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @Query(sort: \HealthValue.date, order: .reverse) private var values: [HealthValue]
    @State var kind: MeasureKind
    @State private var showAdd = false

    private var shown: [HealthValue] { values.filter { $0.kind == kind } }

    var body: some View {
        List {
            Picker(T("measure.kind"), selection: $kind) {
                ForEach(MeasureKind.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .listRowBackground(Color.clear)
            if shown.count >= 2 {
                Section {
                    Chart(shown.reversed()) { value in
                        LineMark(x: .value(T("measure.date"), value.date), y: .value(kind.title, plotted(value)), series: .value("s", "upper"))
                            .foregroundStyle(Pass.ink)
                        PointMark(x: .value(T("measure.date"), value.date), y: .value(kind.title, plotted(value)))
                            .foregroundStyle(Pass.ink)
                        if kind == .bloodPressure {
                            LineMark(x: .value(T("measure.date"), value.date), y: .value(T("measure.lower"), value.value2), series: .value("s", "lower"))
                                .foregroundStyle(Pass.mute)
                        }
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 180)
                    .accessibilityLabel(T("measure.chart.a11y", kind.title))
                }
            }
            Section {
                if shown.isEmpty { Text(T("measure.empty")).foregroundStyle(Pass.mute) }
                ForEach(shown) { value in
                    HStack {
                        Text(value.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian))
                        Spacer()
                        Text(Self.text(value)).monospacedDigit().font(Pass.body(17, bold: true))
                    }
                }
                .onDelete { offsets in
                    context.remove(offsets.map { shown[$0] }, undo: undo)
                }
            } footer: {
                Text(T("measure.footer"))
            }
            // Allgemeiner Hinweis, immer gleich: Die App beurteilt den eingetragenen Wert nicht.
            if kind == .bloodPressure {
                Section {
                    Text(T("measure.bp.hint")).font(Pass.body(16)).foregroundStyle(Pass.ink)
                    UrgentLink()
                }
            }
        }
        .passBackground()
        .navigationTitle(T("tool.measure"))
        .toolbar { Button { showAdd = true } label: { Label(T("common.add"), systemImage: "plus") } }
        .sheet(isPresented: $showAdd) { AddMeasureSheet(kind: kind, last: shown.first) }
    }

    /// Alle Punkte in der Einheit des neuesten Werts.
    private func plotted(_ value: HealthValue) -> Double {
        MeasureRules.plotted(value.value, unit: value.unit, as: shown.first?.unit ?? value.unit)
    }

    /// `nonisolated`: wird auch vom Bericht (`ReportBuilder`, außerhalb der Hauptwarteschlange) aufgerufen.
    nonisolated static func text(_ v: HealthValue) -> String {
        switch v.kind {
        case .weight: return T("measure.kg", v.value.oneDecimal)
        case .bloodPressure: return "\(Int(v.value))/\(Int(v.value2))"
        case .glucose: return "\(v.value.oneDecimal) \(v.unit)"
        }
    }
}

private struct AddMeasureSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let kind: MeasureKind
    let last: HealthValue?
    @State private var date = Date.now
    @State private var value = ""
    @State private var value2 = ""
    @State private var unit = "mg/dl"
    @State private var saveFailed = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                DatePicker(T("measure.date"), selection: $date, in: ...Date.now).environment(\.calendar, CalendarDay.calendar)
                switch kind {
                case .weight:
                    TextField(T("measure.kg.field"), text: $value).keyboardType(.decimalPad).focused($focused)
                case .bloodPressure:
                    TextField(T("measure.upper"), text: $value).keyboardType(.numberPad).focused($focused)
                    TextField(T("measure.lower"), text: $value2).keyboardType(.numberPad)
                case .glucose:
                    TextField(T("measure.glucose.field"), text: $value).keyboardType(.decimalPad).focused($focused)
                    Picker(T("measure.unit"), selection: $unit) {
                        Text("mg/dl").tag("mg/dl")
                        Text("mmol/l").tag("mmol/l")
                    }
                }
                if first != nil, !isPlausible { Text(T("measure.implausible")).font(Pass.body(15)).foregroundStyle(Pass.ink) }
            }
            .passBackground()
            .saveAlert($saveFailed)
            // Getippte Werte gehen nicht durch Wegwischen verloren; „Abbrechen“ schließt.
            .interactiveDismissDisabled(!value.isEmpty || !value2.isEmpty)
            .navigationTitle(kind.title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(!isPlausible)
                }
            }
            .onAppear {
                focused = true
                if let last, kind == .glucose, !last.unit.isEmpty { unit = last.unit }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var first: Double? { MeasureRules.number(value) }
    private var second: Double? { MeasureRules.number(value2) }

    private var isPlausible: Bool {
        guard let first, kind != .bloodPressure || second != nil else { return false }
        return MeasureRules.isPlausible(kind, value: first, value2: second ?? 0, unit: unit)
    }

    private func save() {
        guard let first, isPlausible else { return }
        context.insert(HealthValue(date: date, kind: kind, value: first, value2: second ?? 0, unit: kind == .glucose ? unit : ""))
        guard context.keep(tells: false) else { saveFailed = true; return }
        dismiss()
    }
}

// MARK: - Beschwerden und Stimmung (Chips antippen, Speichern)

struct SymptomsView: View {
    @Environment(\.modelContext) private var context
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @Query(sort: \SymptomLog.date, order: .reverse) private var logs: [SymptomLog]
    @State private var picked: Set<String> = []
    @State private var mood = 0
    @State private var note = ""
    @State private var saved = false

    var body: some View {
        List {
            Section {
                FlowChips(items: Symptoms.all, title: { T("sym.\($0)") }, picked: $picked)
                Picker(T("sym.mood"), selection: $mood) {
                    Text("–").tag(0)
                    ForEach(1...5, id: \.self) { Text(T("mood.\($0)")).tag($0) }
                }
                TextField(T("sym.note"), text: $note, axis: .vertical)
                Button(saved && isEmpty ? T("common.saved") : T("common.save"), action: save)
                    .buttonStyle(PassButtonStyle(height: 50))
                    .disabled(isEmpty)
            } footer: {
                Text(T("sym.footer"))
            }
            Section { UrgentLink() }
            Section(T("sym.history")) {
                if logs.isEmpty { Text(T("sym.empty")).foregroundStyle(Pass.mute) }
                ForEach(logs) { log in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(log.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian))
                            .font(Pass.caption).foregroundStyle(Pass.mute)
                        if !log.symptoms.isEmpty { Text(Symptoms.text(log)).font(Pass.body(17)).foregroundStyle(Pass.ink) }
                        if log.mood > 0 {
                            Text(T("sym.mood") + ": " + T("mood.\(log.mood)")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.ink)
                        }
                        if !log.note.isEmpty { Text(log.note).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute) }
                    }
                }
                .onDelete { offsets in
                    context.remove(offsets.map { logs[$0] }, undo: undo)
                }
            }
        }
        .passBackground()
        .navigationTitle(T("tool.symptoms"))
    }

    private var isEmpty: Bool { picked.isEmpty && mood == 0 && note.isEmpty }

    private func save() {
        context.insert(SymptomLog(symptoms: Symptoms.all.filter(picked.contains), mood: mood, note: note))
        // Geht es nicht, bleibt die Auswahl stehen.
        guard context.keep() else { return }
        picked = []; mood = 0; note = ""; saved = true
    }
}

/// Antippbare Chips in mehreren Zeilen.
struct FlowChips: View {
    let items: [String]
    let title: (String) -> String
    @Binding var picked: Set<String>
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Große Schrift: eine Spalte, damit „Schlecht geschlafen“ nicht mitten im Wort umbricht.
        LazyVGrid(columns: [GridItem(.adaptive(minimum: typeSize.isAccessibilitySize ? 260 : 130), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                let on = picked.contains(item)
                Button {
                    if on { picked.remove(item) } else { picked.insert(item) }
                } label: {
                    Text(title(item))
                        .font(Pass.body(15, bold: true, relativeTo: .subheadline))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(on ? Pass.onButton : Pass.ink)
                        .background(on ? Pass.button : Pass.field, in: PassPill())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Termine mit Erinnerung (Mitteilung auf dem iPhone)

struct AppointmentsView: View {
    @Environment(\.modelContext) private var context
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @Query(sort: \Appointment.date) private var items: [Appointment]
    @State private var showAdd = false
    @State private var edited: Appointment?
    @State private var notice: AppointmentReminder.Outcome?
    /// Was iOS wirklich geplant hat; der gespeicherte Wunsch allein bringt keine Mitteilung.
    @State private var scheduled: Set<String> = []
    @State private var allowed = true
    @Environment(DayClock.self) private var day

    private var now: Date { max(day.now, .now) }
    private var upcoming: [Appointment] { items.filter { $0.date >= now } }
    private var past: [Appointment] { items.filter { $0.date < now }.reversed() }
    private var remindersOff: Bool { notice == .denied || (!allowed && upcoming.contains(where: \.remind)) }

    var body: some View {
        List {
            if remindersOff { Section { NotificationsOffHint() } }
            if notice == .tooLate { Section { Text(T("appt.toolate")).font(Pass.body(15)).foregroundStyle(Pass.ink) } }
            Section(T("appt.upcoming")) {
                if upcoming.isEmpty { Text(T("appt.empty")).foregroundStyle(Pass.mute) }
                rows(upcoming)
            }
            if !past.isEmpty {
                Section(T("appt.past")) { rows(past) }
            }
        }
        .passBackground()
        .navigationTitle(T("tool.appointments"))
        .toolbar { Button { showAdd = true } label: { Label(T("common.add"), systemImage: "plus") } }
        .sheet(isPresented: $showAdd) { AppointmentSheet(item: nil, onSaved: saved) }
        .sheet(item: $edited) { AppointmentSheet(item: $0, onSaved: saved) }
        // Beim Öffnen und bei jeder Rückkehr aus den iPhone-Einstellungen.
        .task(id: day.now) { await check() }
    }

    private func saved(_ outcome: AppointmentReminder.Outcome?) {
        notice = outcome == .scheduled ? nil : outcome
        Task { await check() }
    }

    private func check() async {
        await AppointmentReminder.refresh(items)
        allowed = await Reminders.isAuthorized()
        if allowed, notice == .denied { notice = nil }
        scheduled = await OwnReminders.scheduledIDs()
    }

    private func rows(_ list: [Appointment]) -> some View {
        ForEach(list) { item in
            Button { edited = item } label: { row(item) }
                .buttonStyle(.plain)
                .accessibilityHint(T("appt.edit"))
        }
        .onDelete { offsets in offsets.map { list[$0] }.forEach(remove) }
    }

    private func row(_ item: Appointment) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                Text(item.date.formatted(Date.FormatStyle(date: .complete, time: .shortened, locale: AppLanguage.locale).gregorian))
                    .font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                if !item.note.isEmpty { Text(item.note).font(Pass.caption).foregroundStyle(Pass.mute) }
            }
            Spacer(minLength: 8)
            if AppointmentReminder.showsBell(id: AppointmentReminder.id(item), remind: item.remind, date: item.date, scheduled: scheduled, now: now) {
                Image(systemName: "bell").foregroundStyle(Pass.mute).accessibilityLabel(T("appt.remind"))
            }
        }
        .contentShape(Rectangle())
    }

    private func remove(_ item: Appointment) {
        AppointmentReminder.cancel(item)
        context.remove([item], undo: undo) { back in
            Task {
                await AppointmentReminder.refresh(back)
                await check()
            }
        }
    }
}

/// Termin anlegen oder ändern.
private struct AppointmentSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let item: Appointment?
    let onSaved: (AppointmentReminder.Outcome?) -> Void
    @State private var kind: String
    @State private var date: Date
    @State private var note: String
    @State private var remind: Bool
    @State private var saveFailed = false
    private let initial: [String]

    init(item: Appointment?, onSaved: @escaping (AppointmentReminder.Outcome?) -> Void) {
        self.item = item
        self.onSaved = onSaved
        let calendar = CalendarDay.calendar
        let nextWeek = calendar.date(byAdding: .day, value: 7, to: .now) ?? .now
        let startKind = item?.kindRaw ?? (PregnancyPhase.current().isClosed ? "other" : "checkup")
        let startDate = item?.date ?? calendar.date(bySettingHour: 9, minute: 0, second: 0, of: nextWeek) ?? nextWeek
        let startNote = item?.note ?? ""
        let startRemind = item?.remind ?? true
        initial = Self.fields(startKind, startDate, startNote, startRemind)
        _kind = State(initialValue: startKind)
        _date = State(initialValue: startDate)
        _note = State(initialValue: startNote)
        _remind = State(initialValue: startRemind)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker(T("appt.kind"), selection: $kind) {
                    ForEach(Appointment.kinds(closed: PregnancyPhase.current().isClosed, current: item?.kindRaw), id: \.self) { Text(T("appt.\($0)")).tag($0) }
                }
                DatePicker(T("appt.date"), selection: $date).environment(\.calendar, CalendarDay.calendar)
                TextField(T("appt.note"), text: $note, axis: .vertical)
                Toggle(T("appt.remind"), isOn: $remind).tint(Pass.toggle)
            }
            .passBackground()
            .saveAlert($saveFailed)
            .interactiveDismissDisabled(Self.fields(kind, date, note, remind) != initial)
            .navigationTitle(item == nil ? T("appt.new") : T("appt.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save) }
            }
        }
    }

    /// Zum Vergleich, ob etwas geändert wurde.
    private static func fields(_ kind: String, _ date: Date, _ note: String, _ remind: Bool) -> [String] {
        [kind, String(Int(date.timeIntervalSince1970 / 60)), note, remind ? "1" : "0"]
    }

    private func save() {
        let saved = item ?? Appointment(date: date, kind: kind, note: note, remind: remind)
        if item == nil { context.insert(saved) }
        saved.date = date
        saved.kindRaw = kind
        saved.note = note
        saved.remind = remind
        guard context.keep(tells: false) else { saveFailed = true; return }
        AppointmentReminder.cancel(saved)
        onSaved(nil)
        if remind, date > .now {
            Task {
                let outcome = await AppointmentReminder.schedule(saved)
                // Kommt keine Mitteilung, bleibt der Schalter nicht an.
                if outcome != .scheduled {
                    saved.remind = false
                    context.keep()
                }
                onSaved(outcome)
            }
        }
        dismiss()
    }
}

// MARK: - Listen: Kliniktasche, Geburtsplan, Namen

struct ChecklistView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \ListItem.order) private var all: [ListItem]
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    let list: String
    @State private var newText = ""

    private let closed = PregnancyPhase.current().isClosed
    private var items: [ListItem] { Checklists.shown(all, list: list, closed: closed) }
    /// Ohne Abo bleiben eigene Einträge lesbar, abhakbar und löschbar; Neues gehört bei Plus-Listen zum Abo.
    private var canAdd: Bool { !closed && (list == "bag" || core.purchases.hasAccess) }

    var body: some View {
        List {
            Section {
                ForEach(items) { item in
                    if Checklists.isQuestion(item) {
                        PlanQuestionRow(item: item, editable: canAdd)
                    } else {
                        checkRow(item)
                    }
                }
                .onDelete { offsets in
                    guard keepTyped() else { return }
                    context.remove(offsets.map { items[$0] }, undo: undo)
                }
                if canAdd { HStack {
                    TextField(T("list.add.\(list)"), text: $newText).onSubmit(add)
                    Button(action: add) { Image(systemName: "plus.circle.fill") }
                        .disabled(newText.trimmingCharacters(in: .whitespaces).isEmpty)
                        .accessibilityLabel(T("common.add"))
                } }
            } header: {
                Text(T("list.progress", items.filter(\.done).count, items.count))
            } footer: {
                if !closed { Text(T("list.footer.\(list)")) }
            }
        }
        .passBackground()
        .navigationTitle(T("tool.\(list)"))
        .onAppear { if !closed { Checklists.seedIfNeeded(context: context) } }
        .onDisappear { keepTyped() }
        .toolbar {
            if list != "names" {
                ShareLink(item: shareText) { Label(T("common.share"), systemImage: "square.and.arrow.up") }
            }
        }
    }

    /// Getippte Antworten zuerst sichern. Geht es nicht, bleiben sie stehen, statt mit der nächsten Änderung zurückgenommen zu werden.
    @discardableResult
    private func keepTyped() -> Bool { context.keep(reverts: false) }

    private func checkRow(_ item: ListItem) -> some View {
        Button {
            guard keepTyped() else { return }
            item.done.toggle()
            context.keep()
        } label: {
            HStack {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(Pass.ink)
                    .font(.title3)
                Text(item.title).foregroundStyle(Pass.ink).strikethrough(item.done && list == "bag")
            }
            .frame(minHeight: 44)
        }
        .accessibilityAddTraits(item.done ? .isSelected : [])
    }

    private var shareText: String {
        ([T("tool.\(list)")] + items.map(Checklists.shareLine)).joined(separator: list == "plan" ? "\n\n" : "\n")
    }

    private func add() {
        let text = newText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, keepTyped() else { return }
        context.insert(ListItem(list: list, custom: text, order: (items.map(\.order).max() ?? 0) + 1))
        guard context.keep() else { return }
        newText = ""
    }
}

/// Frage aus dem Geburtsplan mit eigener Antwort. Beantwortet zählt als erledigt.
private struct PlanQuestionRow: View {
    @Bindable var item: ListItem
    let editable: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.title).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
            if editable {
                TextField(T("plan.answer"), text: $item.custom, axis: .vertical).font(Pass.body(17)).accessibilityLabel(item.title)
                    .onChange(of: item.custom) { _, text in item.done = Checklists.isAnswered(text) }
            } else if !item.custom.isEmpty {
                Text(item.custom).font(Pass.body(17)).foregroundStyle(Pass.ink)
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Bauchfotos je Woche (bleiben auf dem iPhone)

struct BumpPhotosView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \BumpPhoto.date, order: .reverse) private var photos: [BumpPhoto]
    @State private var pick: PhotosPickerItem?
    @State private var failed = false
    @Environment(UndoCenter.self) private var undo: UndoCenter?

    var body: some View {
        ScrollView {
            if core.purchases.hasAccess, !PregnancyPhase.current().isClosed {
                PhotosPicker(selection: $pick, matching: .images) { Label(T("bump.add"), systemImage: "photo") }
                    .buttonStyle(PassButtonStyle())
                    .padding()
            }
            if photos.isEmpty {
                Text(T("bump.empty")).font(Pass.body(16)).foregroundStyle(Pass.mute).padding()
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ForEach(photos) { item in
                    VStack(spacing: 6) {
                        if let data = item.photo, let image = UIImage(data: data) {
                            // Als Überlagerung: So bestimmt ein breites Foto nie die Breite der Spalte.
                            Color.clear.frame(height: 200)
                                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .accessibilityLabel(T("bump.a11y", item.week))
                        }
                        HStack {
                            Text(item.week > 0 ? T("bump.week", item.week)
                                 : item.date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: AppLanguage.locale).gregorian))
                                .font(Pass.body(15, bold: true, relativeTo: .subheadline)).foregroundStyle(Pass.ink)
                            Spacer()
                            Button { context.remove([item], undo: undo) } label: { Image(systemName: "trash").foregroundStyle(Pass.mute).frame(width: 44, height: 44) }
                                .accessibilityLabel(T("common.delete"))
                        }
                    }
                }
            }
            .padding(.horizontal)
            Text(T("bump.footer")).font(Pass.caption).foregroundStyle(Pass.mute).padding()
        }
        .passBackground()
        .navigationTitle(T("tool.bump"))
        .alert(T("bump.failed"), isPresented: $failed) { Button(CoreText.current("common.ok"), role: .cancel) {} }
        .onChange(of: pick) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data, maxSide: 1600),
                   let small = image.jpegData(compressionQuality: 0.8) {
                    // Ein älteres Foto gehört zur Woche, in der es entstand. Ohne Angabe im Foto gilt heute.
                    let taken = ImagePrep.captureDate(data: data) ?? .now
                    let week = BumpPhoto.week(on: taken, due: Pregnancy.storedDue)
                    // Neu gezeichnet: Ort und Kameradaten des Fotos werden nicht mit gespeichert, nur der Aufnahmetag.
                    context.insert(BumpPhoto(date: taken, week: week, photo: small))
                    context.keep()
                } else {
                    failed = true
                }
                pick = nil
            }
        }
    }
}
