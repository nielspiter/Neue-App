import SwiftUI
import SwiftData
import Charts
import PhotosUI
import UserNotifications
import PhotoCore

// MARK: - Messwerte (Gewicht, Blutdruck, Blutzucker) – ohne Bewertung, ohne Zielwerte

struct MeasureView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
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
                        LineMark(x: .value(T("measure.date"), value.date), y: .value(kind.title, value.value), series: .value("s", "upper"))
                            .foregroundStyle(theme.accent)
                        PointMark(x: .value(T("measure.date"), value.date), y: .value(kind.title, value.value))
                            .foregroundStyle(theme.accent)
                        if kind == .bloodPressure {
                            LineMark(x: .value(T("measure.date"), value.date), y: .value(T("measure.lower"), value.value2), series: .value("s", "lower"))
                                .foregroundStyle(theme.accentSecondary)
                        }
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 180)
                    .accessibilityLabel(T("measure.chart.a11y", kind.title))
                }
            }
            Section {
                if shown.isEmpty { Text(T("measure.empty")).foregroundStyle(.secondary) }
                ForEach(shown) { value in
                    HStack {
                        Text(value.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale)))
                        Spacer()
                        Text(Self.text(value)).monospacedDigit().font(theme.font(.body, weight: .semibold))
                    }
                }
                .onDelete { offsets in
                    offsets.map { shown[$0] }.forEach { context.delete($0) }
                    try? context.save()
                }
            } footer: {
                Text(T("measure.footer"))
            }
        }
        .navigationTitle(T("tool.measure"))
        .toolbar { Button { showAdd = true } label: { Label(T("common.add"), systemImage: "plus") } }
        .sheet(isPresented: $showAdd) { AddMeasureSheet(kind: kind, last: shown.first) }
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
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                DatePicker(T("measure.date"), selection: $date, in: ...Date.now)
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
            }
            .navigationTitle(kind.title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(number(value) == nil || (kind == .bloodPressure && number(value2) == nil))
                }
            }
            .onAppear {
                focused = true
                if let last, kind == .glucose, !last.unit.isEmpty { unit = last.unit }
            }
        }
        .presentationDetents([.medium])
    }

    private func number(_ text: String) -> Double? {
        Double(text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces))
    }

    private func save() {
        guard let first = number(value) else { return }
        context.insert(HealthValue(date: date, kind: kind, value: first, value2: number(value2) ?? 0, unit: kind == .glucose ? unit : ""))
        try? context.save()
        dismiss()
    }
}

// MARK: - Beschwerden und Stimmung (Chips antippen, Speichern)

struct SymptomsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \SymptomLog.date, order: .reverse) private var logs: [SymptomLog]
    @State private var picked: Set<String> = []
    @State private var mood = 0
    @State private var note = ""
    @State private var saved = false

    var body: some View {
        List {
            Section(T("sym.today")) {
                FlowChips(items: Symptoms.all, title: { T("sym.\($0)") }, picked: $picked)
                Picker(T("sym.mood"), selection: $mood) {
                    Text("–").tag(0)
                    ForEach(1...5, id: \.self) { Text(T("mood.\($0)")).tag($0) }
                }
                TextField(T("sym.note"), text: $note, axis: .vertical)
                Button(saved ? T("common.saved") : T("common.save"), action: save)
                    .font(theme.font(.headline))
                    .disabled(picked.isEmpty && mood == 0 && note.isEmpty)
            }
            Section(T("sym.history")) {
                if logs.isEmpty { Text(T("sym.empty")).foregroundStyle(.secondary) }
                ForEach(logs) { log in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(log.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale))).font(.caption).foregroundStyle(.secondary)
                        Text(log.symptoms.map { T("sym.\($0)") }.joined(separator: " · "))
                        if log.mood > 0 { Text(T("mood.\(log.mood)")).font(.caption) }
                        if !log.note.isEmpty { Text(log.note).font(.caption).foregroundStyle(.secondary) }
                    }
                }
                .onDelete { offsets in
                    offsets.map { logs[$0] }.forEach { context.delete($0) }
                    try? context.save()
                }
            }
        }
        .navigationTitle(T("tool.symptoms"))
    }

    private func save() {
        context.insert(SymptomLog(symptoms: Symptoms.all.filter(picked.contains), mood: mood, note: note))
        try? context.save()
        picked = []; mood = 0; note = ""; saved = true
    }
}

/// Antippbare Chips in mehreren Zeilen.
struct FlowChips: View {
    @Environment(\.theme) private var theme
    let items: [String]
    let title: (String) -> String
    @Binding var picked: Set<String>

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                let on = picked.contains(item)
                Button {
                    if on { picked.remove(item) } else { picked.insert(item) }
                } label: {
                    Text(title(item))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(on ? theme.onAccent : Color.primary)
                        .background(on ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.12)), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Termine mit Erinnerung am Vortag (Mitteilung auf dem iPhone)

struct AppointmentsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Appointment.date) private var items: [Appointment]
    @State private var showAdd = false

    var body: some View {
        List {
            let upcoming = items.filter { $0.date >= Calendar.current.startOfDay(for: .now) }
            let past = items.filter { $0.date < Calendar.current.startOfDay(for: .now) }.reversed()
            Section(T("appt.upcoming")) {
                if upcoming.isEmpty { Text(T("appt.empty")).foregroundStyle(.secondary) }
                ForEach(upcoming) { row($0) }
                    .onDelete { offsets in offsets.map { upcoming[$0] }.forEach(remove) }
            }
            if !past.isEmpty {
                Section(T("appt.past")) {
                    ForEach(Array(past)) { row($0) }
                }
            }
        }
        .navigationTitle(T("tool.appointments"))
        .toolbar { Button { showAdd = true } label: { Label(T("common.add"), systemImage: "plus") } }
        .sheet(isPresented: $showAdd) { AddAppointmentSheet() }
    }

    private func row(_ item: Appointment) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title).font(.headline)
            Text(item.date.formatted(Date.FormatStyle(date: .complete, time: .shortened, locale: AppLanguage.locale))).font(.subheadline).foregroundStyle(.secondary)
            if !item.note.isEmpty { Text(item.note).font(.caption) }
        }
    }

    private func remove(_ item: Appointment) {
        AppointmentReminder.cancel(item)
        context.delete(item)
        try? context.save()
    }
}

private struct AddAppointmentSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var kind = "checkup"
    @State private var date = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
    @State private var note = ""
    @State private var remind = true

    var body: some View {
        NavigationStack {
            Form {
                Picker(T("appt.kind"), selection: $kind) {
                    ForEach(Appointment.kinds, id: \.self) { Text(T("appt.\($0)")).tag($0) }
                }
                DatePicker(T("appt.date"), selection: $date)
                TextField(T("appt.note"), text: $note)
                Toggle(T("appt.remind"), isOn: $remind)
            }
            .navigationTitle(T("appt.new"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        let item = Appointment(date: date, kind: kind, note: note, remind: remind)
                        context.insert(item)
                        try? context.save()
                        if remind { Task { await AppointmentReminder.schedule(item) } }
                        dismiss()
                    }
                }
            }
        }
    }
}

enum AppointmentReminder {
    static func id(_ item: Appointment) -> String { "appt.\(item.id.uuidString)" }

    /// Erinnerung am Vortag um 18 Uhr (liegt der Vortag in der Vergangenheit, zwei Stunden vorher).
    static func schedule(_ item: Appointment) async {
        guard await Reminders.requestPermission() else { return }
        let calendar = Calendar.current
        var fire = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: calendar.date(byAdding: .day, value: -1, to: item.date) ?? item.date) ?? item.date
        if fire <= .now { fire = item.date.addingTimeInterval(-2 * 3600) }
        guard fire > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = item.title
        content.body = T("appt.reminder.body", item.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale)))
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire), repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id(item), content: content, trigger: trigger))
    }

    static func cancel(_ item: Appointment) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id(item)])
    }
}

// MARK: - Listen: Kliniktasche, Geburtsplan, Namen

struct ChecklistView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ListItem.order) private var all: [ListItem]
    let list: String
    @State private var newText = ""

    private var items: [ListItem] { all.filter { $0.list == list } }

    var body: some View {
        List {
            Section {
                ForEach(items) { item in
                    Button {
                        item.done.toggle()
                        try? context.save()
                    } label: {
                        HStack {
                            Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(item.done ? Color.accentColor : Color.secondary)
                                .font(.title3)
                            Text(item.title).foregroundStyle(.primary).strikethrough(item.done && list == "bag")
                        }
                        .frame(minHeight: 36)
                    }
                    .accessibilityAddTraits(item.done ? .isSelected : [])
                }
                .onDelete { offsets in
                    offsets.map { items[$0] }.forEach { context.delete($0) }
                    try? context.save()
                }
                HStack {
                    TextField(T("list.add.\(list)"), text: $newText).onSubmit(add)
                    Button(action: add) { Image(systemName: "plus.circle.fill") }
                        .disabled(newText.trimmingCharacters(in: .whitespaces).isEmpty)
                        .accessibilityLabel(T("common.add"))
                }
            } header: {
                Text(T("list.progress", items.filter(\.done).count, items.count))
            } footer: {
                Text(T("list.footer.\(list)"))
            }
        }
        .navigationTitle(T("tool.\(list)"))
        .onAppear { Checklists.seedIfNeeded(context: context) }
        .toolbar {
            if list != "names" {
                ShareLink(item: shareText) { Label(T("common.share"), systemImage: "square.and.arrow.up") }
            }
        }
    }

    private var shareText: String {
        ([T("tool.\(list)")] + items.map { ($0.done ? "✓ " : "○ ") + $0.title }).joined(separator: "\n")
    }

    private func add() {
        let text = newText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        context.insert(ListItem(list: list, custom: text, order: (items.map(\.order).max() ?? 0) + 1))
        try? context.save()
        newText = ""
    }
}

// MARK: - Bauchfotos je Woche (bleiben auf dem iPhone)

struct BumpPhotosView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \BumpPhoto.date, order: .reverse) private var photos: [BumpPhoto]
    @State private var pick: PhotosPickerItem?

    var body: some View {
        ScrollView {
            PhotosPicker(selection: $pick, matching: .images) {
                Label(T("bump.add"), systemImage: "camera.fill").frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .padding()
            if photos.isEmpty {
                Text(T("bump.empty")).foregroundStyle(.secondary).padding()
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ForEach(photos) { item in
                    VStack(spacing: 6) {
                        if let data = item.photo, let image = UIImage(data: data) {
                            Image(uiImage: image).resizable().scaledToFill()
                                .frame(height: 200).clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .accessibilityLabel(T("bump.a11y", item.week))
                        }
                        Text(T("bump.week", item.week)).font(.subheadline.weight(.semibold))
                    }
                    .contextMenu {
                        Button(T("common.delete"), role: .destructive) {
                            context.delete(item)
                            try? context.save()
                        }
                    }
                }
            }
            .padding(.horizontal)
            Text(T("bump.footer")).font(.footnote).foregroundStyle(.secondary).padding()
        }
        .navigationTitle(T("tool.bump"))
        .onChange(of: pick) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    let week = Pregnancy.currentWeek ?? 0
                    context.insert(BumpPhoto(week: week, photo: image.jpegData(compressionQuality: 0.8)))
                    try? context.save()
                }
                pick = nil
            }
        }
    }
}
