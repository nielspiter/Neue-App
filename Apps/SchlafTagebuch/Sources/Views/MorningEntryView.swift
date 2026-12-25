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

    init(night: Night) {
        self.night = night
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

    /// Wert des Zählers: -1 = keine Angabe, danach 0, 1, 2 …
    var wakeupsStep: Int {
        get { wakeups ?? -1 }
        set { wakeups = newValue < 0 ? nil : newValue }
    }

    /// Vergessene Nacht: der jüngste Morgen ohne Eintrag, 23:00 bis 7:00 als Vorschlag.
    static func missed(existing wakeDates: [Date], now: Date = .now, calendar: Calendar = .current) -> MorningDraft {
        let taken = Set(wakeDates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: now)
        while taken.contains(day), let before = calendar.date(byAdding: .day, value: -1, to: day) { day = before }
        let bed = calendar.date(byAdding: .hour, value: -1, to: day) ?? day
        let wake = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day) ?? day
        return MorningDraft(bed: bed, wake: min(wake, max(now, bed)))
    }

    @MainActor
    func save(in context: ModelContext) {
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
    }
}

/// Morgen-Eintrag: Gefühl als fünf Wortzeilen, ein Tipp genügt, alles Weitere freiwillig. Dient auch zum Ändern und Nachtragen.
struct MorningEntryView: View {
    @State var draft: MorningDraft
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editTimes = false
    @State private var confirmDelete = false

    @State private var original: MorningDraft?

    private var isNew: Bool { draft.night == nil }
    /// „Später“ nur, solange das Gefühl noch fehlt; beim Ändern alter Nächte heißt es „Abbrechen“.
    private var isOpen: Bool { draft.night?.feeling == 0 }
    private var isChanged: Bool { original.map { $0 != draft } ?? false }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(draft.wake.local(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                    PageTitle(T("morning.feeling")).padding(.top, 2)
                    timesBar.padding(.top, 10)
                    feelingRows.padding(.top, 10)
                    PageTitle(T("morning.more"), size: 21).padding(.top, 28)
                    Text(T("morning.more.sub")).font(Typo.text(15)).foregroundStyle(Palette.muted).padding(.top, 2)
                    latencyRow.padding(.top, 20)
                    wakeupsRow.padding(.top, 20)
                    SectionLabel(T("morning.evening")).padding(.top, 20)
                    NoteChips(selection: $draft.notes).padding(.top, 10)
                    SectionLabel(T("morning.memo")).padding(.top, 24)
                    TextField(T("morning.memo.placeholder"), text: $draft.memo, axis: .vertical)
                        .lineLimit(2...5)
                        .nachtCard(padding: 14)
                        .padding(.top, 10)
                    if !isNew {
                        Button(role: .destructive) { confirmDelete = true } label: {
                            Text(T("morning.delete")).font(Typo.text(16)).foregroundStyle(Palette.link).frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 16)
                    }
                }
                .padding(.horizontal, Metrics.side)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .bottomAction {
                Button(T("morning.save")) {
                    draft.save(in: context)
                    core.notePositiveMoment()
                    dismiss()
                }
                .buttonStyle(MainButtonStyle())
                .disabled(!Feeling.range.contains(draft.feeling))
            }
            .nachtBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(isOpen ? T("morning.later") : T("common.cancel")) { dismiss() }.tint(Palette.link)
                }
            }
            .confirmationDialog(T("morning.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("morning.delete"), role: .destructive) {
                    if let night = draft.night { context.delete(night) }
                    try? context.save()
                    dismiss()
                }
            }
            .onAppear {
                if original == nil { original = draft }
                if isNew { editTimes = true }
            }
            // Mit begonnenem Eintrag schließt ein Wischen nicht versehentlich.
            .interactiveDismissDisabled(isChanged)
        }
    }

    private var feelingRows: some View {
        VStack(spacing: 0) {
            ForEach(Array(Feeling.range).reversed(), id: \.self) { value in
                let on = draft.feeling == value
                Button { draft.feeling = value } label: {
                    HStack(spacing: 18) {
                        FeelingMark(value: value, height: 24, color: on ? Palette.onAccent : Palette.ink,
                                    idle: on ? Palette.onAccent.opacity(0.35) : Palette.quiet)
                        Text(Feeling.title(value)).font(Typo.text(18, bold: on))
                        Spacer()
                        if on { Image(systemName: "checkmark").font(.body.weight(.semibold)) }
                    }
                    .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 54)
                    .background(on ? Palette.accent : .clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Feeling.title(value))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        // Rampen bündig mit dem Text darüber, die Auswahl ragt in den Rand.
        .padding(.horizontal, -14)
    }

    private var timesLayout: AnyLayout {
        typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
    }

    /// Bettzeit von–bis, ganze Zeile antippbar. Dauer = Zeit im Bett, nicht Schlaf.
    private var timesBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { withAnimation(.easeInOut(duration: 0.2)) { editTimes.toggle() } } label: {
                timesLayout {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 10) {
                            Text(draft.bed.local(date: .omitted, time: .shortened)).fixedSize()
                            // Die Nacht als Strich zwischen Hinlegen und Aufstehen, wie im Verlauf.
                            NightStroke(color: Palette.quiet)
                                .frame(minWidth: 16, maxWidth: typeSize.isAccessibilitySize ? 16 : 110)
                                .frame(height: 10)
                            Text(draft.wake.local(date: .omitted, time: .shortened)).fixedSize()
                        }
                        .font(Typo.text(17, bold: true)).monospacedDigit()
                        Text(T("morning.inbed", SleepMath.durationText(max(0, draft.wake.timeIntervalSince(draft.bed)))))
                            .font(Typo.text(15)).foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    Text(T("morning.times.hint")).font(Typo.text(15, bold: true)).foregroundStyle(Palette.link)
                        .fixedSize()
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if editTimes {
                VStack(spacing: 4) {
                    DatePicker(T("morning.times.bed"), selection: $draft.bed, in: ...draft.wake, displayedComponents: [.date, .hourAndMinute])
                    DatePicker(T("morning.times.wake"), selection: $draft.wake, in: draft.bed...max(draft.bed, .now), displayedComponents: [.date, .hourAndMinute])
                }
                .font(Typo.text(16))
                .tint(Palette.link)
                .nachtCard(padding: 12)
            }
        }
    }

    private var latencyRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("morning.latency"))
            // Große Schrift: zwei Spalten, damit kein Wort abgeschnitten wird.
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: typeSize.isAccessibilitySize ? 2 : 4), spacing: 6) {
                ForEach(Latency.allCases.filter { $0 != .unknown }) { value in
                    let on = draft.latency == value
                    Button { draft.latency = on ? .unknown : value } label: { ChipLabel(text: value.title, on: on, wide: true) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    private var wakeupsRow: some View {
        Stepper(value: $draft.wakeupsStep, in: -1...20) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("morning.wakeups")).font(Typo.text(16))
                if let count = draft.wakeups {
                    Text("\(count)").font(Typo.book(22)).monospacedDigit()
                } else {
                    Text(T("morning.wakeups.open")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(minHeight: 48)
    }
}
