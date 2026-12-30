import SwiftUI
import SwiftData
import PhotoCore

// Tagebuch, Welle 3: Auswahl, Kopieren und Einfügen, Vorplanen, Tagesnotiz, „Heute wieder“, Darstellung.
// Regeln in `DiaryPlanning.swift`. Ruhig gestaltet: Farbe nur für die eine Handlung, die gerade dran ist.

/// Kreis zum Abhaken im Auswahl-Modus.
struct SelectionMark: View {
    @Environment(\.theme) private var theme
    let isOn: Bool

    var body: some View {
        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .foregroundStyle(isOn ? AnyShapeStyle(Color.primary) : AnyShapeStyle(Color.secondary.opacity(0.6)))
            .frame(width: 28, height: 36)
            .accessibilityHidden(true)
    }
}

/// Block „Geplant“ in der Zeitleiste: eigene Karte, klar getrennt von dem, was zählt.
struct PlannedBlock: View {
    let items: [PlannedMeal]
    let onConfirm: (PlannedMeal) -> Void
    let onDelete: (PlannedMeal) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(T("plan3.block.title"), systemImage: "calendar.badge.clock")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.surfaceSecondary)
            ForEach(items) { item in
                PlannedEntryRow(item: item, onConfirm: onConfirm, onDelete: onDelete)
                if item.id != items.last?.id { Divider() }
            }
            Text(T("plan3.block.hint"))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.secondary.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
        )
    }
}

/// Eine geplante Zeile: Name, Uhrzeit, Stand („geplant“, „heute dran“, „nicht bestätigt“) und „Gegessen“, sobald der Tag da ist.
struct PlannedEntryRow: View {
    @Environment(\.theme) private var theme
    @AppStorage(DiaryPrefs.showThumbsKey) private var showThumbs = true
    let item: PlannedMeal
    let onConfirm: (PlannedMeal) -> Void
    let onDelete: (PlannedMeal) -> Void

    var body: some View {
        let preview = item.preview()
        let state = DiaryPlanning.state(of: item.date)
        HStack(alignment: .center, spacing: 12) {
            if showThumbs { MealThumb(data: item.photo, size: 36).opacity(0.7) }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(GPText.body.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    Text(item.date.shown(date: .omitted, time: .shortened))
                        .monospacedDigit()
                    Text(stateText(state))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .overlay(Capsule().strokeBorder(Color.secondary.opacity(0.4), lineWidth: 0.5))
                }
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                Text(preview.kcalText)
                    .font(GPText.caption.font.monospacedDigit())
                    .foregroundStyle(Color.surfaceSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if state != .upcoming {
                Button {
                    onConfirm(item)
                } label: {
                    Label(T("plan3.confirm"), systemImage: "checkmark")
                        .font(GPText.caption.font)
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
                .controlSize(.small)
                .accessibilityLabel(T("plan3.confirm.a11y", item.name))
            }
            Menu {
                if state != .upcoming {
                    Button { onConfirm(item) } label: { Label(T("plan3.confirm"), systemImage: "checkmark") }
                }
                Button(role: .destructive) { onDelete(item) } label: { Label(T("plan3.remove"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.caption.weight(.bold))
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.secondary.opacity(0.12)))
            }
            .accessibilityLabel(T("plan3.more", item.name))
        }
        .accessibilityElement(children: .contain)
    }

    private func stateText(_ state: DiaryPlanning.State) -> String {
        switch state {
        case .upcoming: return T("plan3.state.upcoming")
        case .due: return T("plan3.state.due")
        case .overdue: return T("plan3.state.overdue")
        }
    }
}

/// Unten im Tagebuch während der Auswahl: wie viele, Kopieren, Löschen, Fertig.
struct DiarySelectionBar: View {
    @Environment(\.theme) private var theme
    let count: Int
    let onCopy: () -> Void
    /// Verschieben auf einen anderen Tag oder eine andere Uhrzeit (G-27).
    var onMove: (() -> Void)? = nil
    let onDelete: () -> Void
    let onDone: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(T("plan3.selected", count))
                .font(GPText.section.font)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 4)
            Button(action: onDelete) {
                Image(systemName: "trash").frame(width: 44, height: 44)
            }
            .disabled(count == 0)
            .accessibilityLabel(T("common.delete"))
            if let onMove {
                Button(action: onMove) {
                    Label(T("g27.move.short"), systemImage: "calendar.badge.clock")
                        .font(GPText.section.font)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .buttonStyle(.bordered).tint(Color.primary)
                .disabled(count == 0)
                .accessibilityLabel(T("g27.move.many"))
            }
            Button(action: onCopy) {
                Label(T("plan3.copy"), systemImage: "doc.on.doc")
                    .font(GPText.section.font)
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accent)
            .disabled(count == 0)
            Button(T("plan3.done"), action: onDone)
                .font(GPText.body.font)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

/// Unten im Tagebuch, solange etwas kopiert ist: was, „Einfügen …“ und Leeren.
struct DiaryClipboardBar: View {
    let label: String
    let onPaste: () -> Void
    let onClear: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "doc.on.clipboard")
                .foregroundStyle(Color.surfaceSecondary)
            VStack(alignment: .leading, spacing: 1) {
                Text(T("plan3.clip.title"))
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                Text(label)
                    .font(GPText.section.font)
                    .lineLimit(1)
            }
            Spacer()
            Button(T("plan3.paste"), action: onPaste)
                .buttonStyle(.bordered).tint(Color.primary)
                .font(GPText.section.font)
            Button(action: onClear) {
                Image(systemName: "xmark").frame(width: 36, height: 36)
            }
            .accessibilityLabel(T("plan3.clip.clear"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

/// Einfügen: auf einen oder mehrere Tage, Uhrzeiten wie im Original oder ab einer Uhrzeit.
/// Tage nach heute werden vorgeplant und zählen erst nach „Gegessen“.
struct DiaryPasteSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let initialDay: Date
    @State private var days: Set<DateComponents>
    @State private var mode: DiaryCopy.TimeMode = .keep
    @State private var start: Date
    @State private var dayAsk = DayAsk()
    @State private var saveFailed = false

    init(initialDay: Date) {
        self.initialDay = initialDay
        let comps = Calendar.app.dateComponents([.calendar, .era, .year, .month, .day], from: initialDay)
        _days = State(initialValue: [comps])
        let first = DiaryClipboard.shared.items.map(\.date).min() ?? .now
        _start = State(initialValue: first)
    }

    private var chosenDays: [Date] {
        days.compactMap { Calendar.app.date(from: $0) }
            .map { Calendar.app.startOfDay(for: $0) }
            .sorted()
    }

    private var futureCount: Int { chosenDays.filter { DiaryPlanning.isFutureDay($0) }.count }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label(DiaryClipboard.shared.label, systemImage: "doc.on.clipboard")
                } footer: {
                    Text(T("plan3.paste.purpose"))
                }
                Section {
                    MultiDatePicker(T("plan3.paste.days"), selection: $days, in: Date.distantPast..<DiaryPlanning.lastMoment())
                } header: {
                    Text(T("plan3.paste.days"))
                } footer: {
                    if futureCount > 0 {
                        Text(T("plan3.paste.futureHint"))
                    }
                }
                Section {
                    Picker(T("plan3.paste.time"), selection: $mode) {
                        Text(T("plan3.paste.keep")).tag(DiaryCopy.TimeMode.keep)
                        Text(T("plan3.paste.start")).tag(DiaryCopy.TimeMode.start)
                    }
                    .pickerStyle(.segmented)
                    if mode == .start {
                        DatePicker(T("plan3.paste.startAt"), selection: $start, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text(T("plan3.paste.time"))
                } footer: {
                    Text(mode == .keep ? T("plan3.paste.keep.hint") : T("plan3.paste.start.hint"))
                }
            }
            .navigationTitle(T("plan3.paste.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("plan3.paste")) { paste() }
                        .disabled(chosenDays.isEmpty || DiaryClipboard.shared.isEmpty)
                }
            }
            .dayAsk(dayAsk)
            .alert(T("z2.save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("z2.save.failed.body"))
            }
        }
    }

    private func paste() {
        let days: [Date] = chosenDays
        dayAsk.ask(days: days, in: context) { resolution in
            let result: DiaryCopy.Inserted = DiaryCopy.insert(DiaryClipboard.shared.items, onto: days, mode: mode, start: start,
                                                              resolution: resolution, in: context)
            guard result.isSaved else {
                saveFailed = true
                return
            }
            let many: String? = result.meals.count > 1 ? T("z2.copy.done.many", result.meals.count) : nil
            MealUndo.shared.registerBooking(result.meals, slotName: "", removed: result.change.removed,
                                            marks: result.change.marks, text: many)
            if !UndoBar.isActive() || result.meals.isEmpty { Haptics.success() }
            dismiss()
        }
    }
}

/// „Heute wieder“: Kopie für heute, Menge und Uhrzeit vor dem Speichern wählbar. Das Original bleibt.
struct RepeatTodaySheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let meal: Meal
    @State private var factor: Double = 1
    @State private var time = Date.now
    @State private var dayAsk = DayAsk()

    var body: some View {
        let preview = RepeatToday.make(from: meal, factor: factor, at: time)
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        MealThumb(data: meal.photo, size: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(meal.name).font(GPText.section.font)
                            Text(T("plan3.repeat.last", meal.date.shown(.dateTime.weekday(.abbreviated).day().month().hour().minute())))
                                .font(GPText.caption.font)
                                .foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                } footer: {
                    Text(T("plan3.repeat.purpose"))
                }
                Section {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(RepeatToday.factors, id: \.self) { value in
                            Button {
                                Haptics.tick()
                                withAnimation(.snappy) { factor = value }
                            } label: {
                                Text(PortionScale.label(value))
                                    .font(GPText.section.font.monospacedDigit())
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .gpChoice(factor == value)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(factor == value ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                    LabeledContent(T("macro.kcal"), value: preview.kcalText)
                        .monospacedDigit()
                    LabeledContent(T("macro.protein"), value: preview.proteinText)
                        .monospacedDigit()
                } header: {
                    Text(T("plan3.repeat.amount"))
                } footer: {
                    if preview.isEstimate { Text(T("plan3.repeat.estimate")) }
                }
                Section {
                    DatePicker(T("log.time"), selection: $time, in: Calendar.app.startOfDay(for: .now)...Date.now,
                               displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle(T("plan3.repeat"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("plan3.repeat.save")) { save() }
                }
            }
            .dayAsk(dayAsk)
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        let copy = RepeatToday.make(from: meal, factor: factor, at: time)
        dayAsk.log(copy, in: context) { _ in dismiss() }
    }
}

/// Tagesnotiz bearbeiten: ein kurzer Text, nur auf diesem iPhone.
struct DayNoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(DayNotes.storageKey) private var notesRaw = ""
    let day: Date
    @State private var text = ""
    @State private var isLoaded = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("plan3.note.placeholder"), text: $text, axis: .vertical)
                        .lineLimit(3...8)
                } header: {
                    Text(day.shown(.dateTime.weekday(.wide).day().month(.wide)))
                } footer: {
                    Text(T("plan3.note.purpose"))
                }
                if DayNotes.note(for: day, in: notesRaw) != nil {
                    Section {
                        Button(T("plan3.note.delete"), role: .destructive) {
                            notesRaw = DayNotes.setting("", for: day, in: notesRaw)
                            dismiss()
                        }
                    }
                }
            }
            .keepsDraft(text != (DayNotes.note(for: day, in: notesRaw) ?? "") && isLoaded)
            .navigationTitle(T("plan3.note.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        notesRaw = DayNotes.setting(text, for: day, in: notesRaw)
                        Haptics.tick()
                        dismiss()
                    }
                }
            }
            .onAppear {
                guard !isLoaded else { return }
                text = DayNotes.note(for: day, in: notesRaw) ?? ""
                isLoaded = true
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Notiz eines Tags in einer Zeile, zum Antippen und Bearbeiten.
struct DayNoteLine: View {
    let text: String
    let onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "note.text")
                    .foregroundStyle(Color.surfaceSecondary)
                Text(text)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .font(GPText.caption.font)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan3.note.a11y", text))
    }
}

/// Später Tag gewählt: kurz sagen, was hier gilt, und der eine Weg zum Vorplanen.
struct FutureDayBar: View {
    @Environment(\.theme) private var theme
    @AppStorage(HelpTips.planTipKey) private var tipSeen = false
    let onPlan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "calendar.badge.clock")
                    .foregroundStyle(Color.surfaceSecondary)
                Text(T("plan3.future.title"))
                    .font(GPText.section.font)
                Spacer()
                Button(action: onPlan) {
                    Label(T("plan3.future.add"), systemImage: "plus")
                        .font(GPText.section.font)
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
            }
            if !tipSeen {
                HStack(alignment: .top, spacing: 8) {
                    Text(T("plan3.future.tip"))
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button { tipSeen = true } label: {
                        Image(systemName: "xmark").font(.caption.weight(.semibold)).frame(width: 28, height: 28)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityLabel(T("plan3.tip.dismiss"))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

/// Einmaliger Hinweis im Tagebuch: was man mit Einträgen alles tun kann. „Einführung erneut zeigen“ holt ihn zurück.
struct DiaryTipCard: View {
    @AppStorage(HelpTips.diaryTipKey) private var seen = false

    var body: some View {
        if !seen {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "lightbulb")
                    .foregroundStyle(Color.surfaceSecondary)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("plan3.tip.title"))
                        .font(.footnote.weight(.semibold))
                    Text(T("plan3.tip.body"))
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Button { withAnimation { seen = true } } label: {
                    Image(systemName: "xmark").font(.caption.weight(.semibold)).frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.surfaceSecondary)
                .accessibilityLabel(T("plan3.tip.dismiss"))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }
}

/// Darstellung des Tagebuchs mit Vorschau (Abgleich Nr. 101, 104, 106, 107): eine Beispielzeile ändert sich sofort mit.
struct DiaryLayoutSettings: View {
    @AppStorage(DiaryPrefs.stripKey) private var stripMode = DiaryPrefs.stripWeek
    @AppStorage(DiaryPrefs.handKey) private var hand = DiaryPrefs.handRight
    @AppStorage(DiaryPrefs.showThumbsKey) private var showThumbs = true
    @AppStorage(DiaryPrefs.showOriginKey) private var showOrigin = true
    @AppStorage(DiaryPrefs.showProteinKey) private var showProtein = true

    var body: some View {
        Section {
            preview
                .listRowBackground(Color(uiColor: .systemGroupedBackground))
            Picker(T("plan3.layout.strip"), selection: $stripMode) {
                Text(T("plan3.layout.strip.week")).tag(DiaryPrefs.stripWeek)
                Text(T("plan3.layout.strip.day")).tag(DiaryPrefs.stripDay)
            }
            Picker(T("plan3.layout.hand"), selection: $hand) {
                Text(T("plan3.layout.hand.right")).tag(DiaryPrefs.handRight)
                Text(T("plan3.layout.hand.left")).tag(DiaryPrefs.handLeft)
            }
            Toggle(T("plan3.layout.thumbs"), isOn: $showThumbs)
            Toggle(T("plan3.layout.origin"), isOn: $showOrigin)
            Toggle(T("plan3.layout.protein"), isOn: $showProtein)
        } header: {
            Text(T("plan3.layout.title"))
        } footer: {
            Text(T("plan3.layout.purpose"))
        }
    }

    /// Beispielzeile mit festen Werten (keine echten Daten), so wie sie im Tagebuch erscheint.
    private var preview: some View {
        let left = hand == DiaryPrefs.handLeft
        return HStack(alignment: .top, spacing: 12) {
            if left { editDot }
            if showThumbs {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.secondary.opacity(0.18))
                    .frame(width: 36, height: 36)
                    .overlay(Image(systemName: "fork.knife").font(.caption).foregroundStyle(Color.surfaceSecondary))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(T("plan3.layout.sample")).font(GPText.section.font)
                Text(T("plan3.layout.sampleTime")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                if showOrigin {
                    Label(T("origin.short.package"), systemImage: "barcode")
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Units.energyText(260)).font(GPText.body.font).foregroundStyle(Color.surfaceSecondary).monospacedDigit()
                if showProtein {
                    Text("24 g \(T("macro.proteinShort"))")
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                        .monospacedDigit()
                }
            }
            if !left { editDot }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
        .animation(.snappy, value: left)
        .animation(.snappy, value: showThumbs)
        .animation(.snappy, value: showOrigin)
        .animation(.snappy, value: showProtein)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan3.layout.previewA11y"))
    }

    private var editDot: some View {
        Image(systemName: "pencil")
            .font(.caption.weight(.bold))
            .frame(width: 32, height: 32)
            .background(Circle().fill(Color.secondary.opacity(0.15)))
    }
}
