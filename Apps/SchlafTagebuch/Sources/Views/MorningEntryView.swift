import SwiftUI
import SwiftData
import PhotoCore

/// Ein Morgen-Eintrag in Arbeit. Erst „Speichern“ ändert das Tagebuch; „Später“ lässt es, wie es war.
struct MorningDraft: Identifiable, Equatable {
    let id = UUID()
    /// `nil` = Nacht nachtragen, sie entsteht erst beim Speichern.
    var night: Night?
    var bed: Date
    var wake: Date
    var feeling = 0
    var latency = Latency.unknown
    /// `nil` = keine Angabe.
    var wakeups: Int?
    var memo = ""
    var notes: Set<EveningNote> = []
    /// Gerade aufgestanden: Hier wird nicht gelöscht, nur eingetragen.
    var isFresh = false

    init(night: Night, isFresh: Bool = false) {
        self.night = night
        self.isFresh = isFresh
        bed = night.bedtime
        wake = night.wakeTime ?? .now
        feeling = night.feeling
        latency = night.latency
        wakeups = night.wakeupCount
        memo = night.memo
        notes = Set(night.notes)
    }

    init(bed: Date, wake: Date) {
        self.bed = bed
        self.wake = wake
    }

    /// Vergessene Nacht: der jüngste Morgen ohne Eintrag, 23:00 bis 7:00 als Vorschlag.
    static func missed(existing wakeDates: [Date], now: Date = .now, calendar: Calendar = .current) -> MorningDraft {
        let taken = Set(wakeDates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: now)
        while taken.contains(day), let before = calendar.date(byAdding: .day, value: -1, to: day) { day = before }
        return missed(on: day, now: now, calendar: calendar)
    }

    /// Vergessene Nacht, die am Morgen von `date` endete.
    static func missed(on date: Date, now: Date = .now, calendar: Calendar = .current) -> MorningDraft {
        let day = calendar.startOfDay(for: date)
        let bed = calendar.date(byAdding: .hour, value: -1, to: day) ?? day
        let wake = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day) ?? day
        return MorningDraft(bed: bed, wake: min(wake, max(now, bed)))
    }

    @MainActor
    @discardableResult
    func save(in context: ModelContext) -> Night {
        let target: Night
        if let night { target = night } else {
            target = Night(bedtime: bed)
            context.insert(target)
        }
        target.bedtime = bed
        target.wakeTime = max(wake, bed)
        target.feeling = feeling
        target.latency = latency
        target.wakeupCount = wakeups
        target.memo = memo
        target.notes = EveningNote.allCases.filter { notes.contains($0) }
        try? context.save()
        return target
    }
}

/// Morgen-Eintrag: Gefühl als fünf Sonnen auf einem Horizont, ein Tipp genügt, alles Weitere freiwillig. Nichts ist
/// vorausgewählt. Dient auch zum Ändern und Nachtragen.
struct MorningEntryView: View {
    @State var draft: MorningDraft
    /// Nach dem Speichern: die Nacht und ob sie im Tagebuch neu ist.
    var onSaved: (Night, Bool) -> Void = { _, _ in }
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editTimes = false
    @State private var confirmDelete = false
    @State private var extra: Extra?
    @State private var original: MorningDraft?

    enum Extra: String, Identifiable {
        case wakeups, evening, memo
        var id: String { rawValue }
    }

    private var isNew: Bool { draft.night == nil }
    /// „Später“ nur, solange das Gefühl noch fehlt; beim Ändern alter Nächte heißt es „Abbrechen“.
    private var isOpen: Bool { draft.night?.feeling == 0 }
    private var isChanged: Bool { original.map { $0 != draft } ?? false }
    private var isBig: Bool { typeSize.isAccessibilitySize }
    /// Fünf Spalten mit Wörtern passen nur bis zu einer mittleren Schrift.
    private var usesList: Bool { typeSize >= .xxLarge }

    private func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                question.padding(.top, 2)
                if usesList { feelingList.padding(.top, 12) } else { feelingSuns.padding(.top, 24) }
                times.padding(.top, usesList ? 24 : 34)
                latency.padding(.top, 30)
                extras.padding(.top, 24)
                InlineAction { saveButton.padding(.top, 20) }
                if !isNew, !draft.isFresh {
                    Button { confirmDelete = true } label: {
                        Text(T("morning.delete")).font(Typo.text(16)).foregroundStyle(Palette.danger)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 20)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 14)
            .padding(.bottom, 20)
        }
        .shotScroll()
        .bottomAction { saveButton }
        .nachtBackground()
        .presentationBackground(Palette.ground)
        .confirmationDialog(T("morning.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("morning.delete"), role: .destructive) {
                if let night = draft.night { context.delete(night) }
                try? context.save()
                dismiss()
            }
        }
        .sheet(item: $extra) { item in
            switch item {
            case .wakeups: WakeupsSheet(count: $draft.wakeups)
            case .evening: EveningSheet(title: T("morning.evening"), selection: $draft.notes)
            case .memo: MemoSheet(text: $draft.memo)
            }
        }
        .onAppear {
            guard original == nil else { return }
            original = draft
            if isNew { editTimes = true }
        }
        // Mit begonnenem Eintrag schließt ein Wischen nicht versehentlich.
        .interactiveDismissDisabled(isChanged)
    }

    private var header: some View {
        let date = Text(draft.wake.local(.dateTime.weekday(.wide).day().month(.wide))).font(Typo.text(17)).foregroundStyle(Palette.muted)
        let close = WordButton(text: isOpen ? T("morning.later") : T("common.cancel")) { dismiss() }
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                date.fixedSize()
                Spacer(minLength: 12)
                close
            }
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Spacer(minLength: 0)
                    close
                }
                date.fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Eine Zeile, solange die Schrift dafür nur wenig kleiner werden muss; sonst umbrochen in voller Größe.
    private var question: some View {
        let text = T("morning.feeling")
        return ViewThatFits(in: .horizontal) {
            PageTitle(text, size: 29).lineLimit(1).fixedSize()
            PageTitle(text, size: 26).lineLimit(1).fixedSize()
            PageTitle(text, size: 24).lineLimit(1).fixedSize()
            PageTitle(text, size: 29)
        }
    }

    private var saveButton: some View {
        Button(T("morning.save"), action: save)
            .buttonStyle(MainButtonStyle())
            .disabled(!Feeling.range.contains(draft.feeling))
    }

    private func save() {
        let isFirst = isNew || isOpen
        let night = draft.save(in: context)
        core.notePositiveMoment()
        dismiss()
        onSaved(night, isFirst)
    }

    // MARK: Gefühl

    private func choose(_ value: Int) {
        Haptics.tick()
        withAnimation(.easeOut(duration: 0.15)) { draft.feeling = value }
    }

    /// Fünf Sonnen auf einem durchgehenden Horizont; die ganze Spalte ist antippbar.
    private var feelingSuns: some View {
        // Alle fünf Wörter gleich groß, auch in Sprachen mit langen Wörtern.
        let column = (UIScreen.main.bounds.width - 2 * Metrics.side) / 5
        let size = Typo.uniformLine(Feeling.range.map { Feeling.title($0) }, width: column - 8, size: 15, minimum: 12.5)
        return HStack(alignment: .top, spacing: 0) {
            ForEach(Array(Feeling.range), id: \.self) { value in
                let on = draft.feeling == value
                Button { choose(value) } label: {
                    VStack(spacing: 14) {
                        SunMark(value, radius: 28, color: on ? Palette.accent : Palette.quiet, horizon: nil, width: 56)
                        Text(Feeling.title(value))
                            .font(Typo.scaled(size, weight: on ? .semibold : .regular))
                            .foregroundStyle(on ? Palette.onPick : Palette.muted)
                            .lineLimit(2).multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 2).padding(.vertical, 5)
                            .frame(maxWidth: .infinity, minHeight: 30)
                            .background(on ? Palette.pick : .clear, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .padding(.horizontal, 1)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Feeling.title(value))
                .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
                .accessibilityAction { choose(value) }
            }
        }
        // Sonne 56 hoch, Lücke 3,4; darunter liegt der gemeinsame Horizont.
        .overlay(alignment: .top) {
            Capsule().fill(Palette.horizon).frame(height: 1.5).offset(y: 59.4).allowsHitTesting(false).accessibilityHidden(true)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// Dieselbe Reihenfolge wie bei den Sonnen nebeneinander: von „Schlecht“ bis „Sehr gut“.
    private var feelingList: some View {
        VStack(spacing: 6) {
            ForEach(Array(Feeling.range), id: \.self) { value in
                let on = draft.feeling == value
                Button { choose(value) } label: {
                    HStack(spacing: 20) {
                        SunMark(value, radius: 23, color: on ? Palette.accent : Palette.quiet)
                        Text(Feeling.title(value)).font(Typo.text(18, bold: on)).foregroundStyle(Palette.ink)
                            .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14)
                    .frame(maxWidth: .infinity, minHeight: 78)
                    .overlay {
                        if on { RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Palette.ink, lineWidth: 2) }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Feeling.title(value))
                .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
                .accessibilityAction { choose(value) }
            }
        }
    }

    // MARK: Zeiten

    /// Bettzeit von–bis. Dauer = Zeit im Bett, nicht Schlaf.
    private var times: some View {
        let inBed = T("morning.inbed", SleepMath.durationText(max(0, draft.wake.timeIntervalSince(draft.bed))))
        return VStack(alignment: .leading, spacing: 12) {
            Button { withAnimation(.easeInOut(duration: 0.2)) { editTimes.toggle() } } label: {
                if isBig {
                    ListRow(title: inBed, bold: true) { RowText(text: clock(draft.bed) + "–" + clock(draft.wake)) }
                } else {
                    VStack(spacing: 12) {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(inBed).font(Typo.title(21)).multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            Text(T("morning.times.hint")).font(Typo.text(16, bold: true)).fixedSize()
                        }
                        HStack(spacing: 14) {
                            Text(clock(draft.bed)).fixedSize()
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.ink).frame(height: 2.5)
                                Circle().fill(Palette.ink).frame(width: 10, height: 10)
                            }
                            Text(clock(draft.wake)).fixedSize()
                        }
                        .monospacedDigit()
                    }
                    .foregroundStyle(Palette.ink)
                    .contentShape(Rectangle())
                }
            }
            .buttonStyle(.plain)
            if editTimes {
                VStack(spacing: 4) {
                    DatePicker(T("morning.times.bed"), selection: $draft.bed, in: ...draft.wake, displayedComponents: [.date, .hourAndMinute])
                    DatePicker(T("morning.times.wake"), selection: $draft.wake, in: draft.bed...max(draft.bed, ShotClock.now()), displayedComponents: [.date, .hourAndMinute])
                }
                .font(Typo.text(16))
                .tint(Palette.ink)
                .nachtCard(padding: 12)
            }
        }
    }

    // MARK: Freiwilliges

    private var latency: some View {
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    PageTitle(T("morning.asleep"), size: 21).fixedSize()
                    Spacer(minLength: 0)
                    optional.fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    PageTitle(T("morning.asleep"), size: 21)
                    optional
                }
            }
            if usesList {
                VStack(spacing: 0) {
                    ForEach(latencies) { value in
                        Button { toggle(value) } label: { OptionRow(title: value.title, on: draft.latency == value) }.buttonStyle(.plain)
                    }
                }
            } else {
                EvenRow(spacing: 6) {
                    ForEach(latencies) { value in
                        let on = draft.latency == value
                        Button { toggle(value) } label: { ChipLabel(text: value.title, on: on, wide: true, size: 15) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
            }
        }
    }

    private var optional: some View {
        Text(T("morning.optional")).font(Typo.text(15)).foregroundStyle(Palette.muted)
    }

    private var latencies: [Latency] { Latency.allCases.filter { $0 != .unknown } }

    /// Noch einmal tippen nimmt die Angabe zurück.
    private func toggle(_ value: Latency) { draft.latency = draft.latency == value ? .unknown : value }

    private var extras: some View {
        VStack(spacing: 0) {
            Button { extra = .wakeups } label: {
                ListRow(T("morning.wakeups"), draft.wakeups.map { WakeupsSheet.text($0) } ?? T("morning.add"))
            }
            Button { extra = .evening } label: {
                ListRow(T("morning.evening"), noteText.isEmpty ? T("morning.add") : noteText)
            }
            Button { extra = .memo } label: {
                ListRow(title: T("morning.memo")) {
                    Text(draft.memo.isEmpty ? T("morning.add") : draft.memo).font(Typo.text(16)).lineLimit(2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var noteText: String {
        EveningNote.allCases.filter { draft.notes.contains($0) }.map(\.title).joined(separator: ", ")
    }
}

/// Wie oft nachts wach. „Keine Angabe“ bleibt möglich und ist nicht dasselbe wie „gar nicht“.
struct WakeupsSheet: View {
    @Binding var count: Int?
    @Environment(\.dismiss) private var dismiss

    static func text(_ count: Int) -> String {
        switch count {
        case 0: return T("wakeups.0")
        case 1: return T("wakeups.1")
        default: return T("wakeups.n", count)
        }
    }

    private var step: Binding<Int> { Binding(get: { count ?? -1 }, set: { count = $0 < 0 ? nil : $0 }) }

    var body: some View {
        FittedSheet {
            VStack(alignment: .leading, spacing: 24) {
                SheetHeader(title: T("morning.wakeups")) { dismiss() }
                Stepper(value: step, in: -1...20) {
                    Text(count.map { Self.text($0) } ?? T("morning.wakeups.open")).font(Typo.title(21))
                        .foregroundStyle(count == nil ? Palette.muted : Palette.ink)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
        }
    }
}

/// Freie Notiz zur Nacht.
struct MemoSheet: View {
    @Binding var text: String
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SheetHeader(title: T("morning.memo")) { dismiss() }
                TextField(T("morning.memo.placeholder"), text: $text, axis: .vertical)
                    .lineLimit(3...8)
                    .focused($isFocused)
                    .nachtCard()
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .nachtBackground()
        .presentationDetents([.medium, .large])
        .presentationBackground(Palette.ground)
        .onAppear { isFocused = true }
    }
}
