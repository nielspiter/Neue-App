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
    /// „Nacht eintragen“ war vergessen: Vor dem Eintrag fragt die App nach der Bettzeit.
    var asksBedtime = false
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
        asksBedtime = night.bedtimeIsOpen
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
        target.bedtimeIsOpen = false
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

/// Morgen-Eintrag: Fünf Wörter in einer Leiste, ein Tipp genügt; die Sonne darüber zeigt die Wahl und ist selbst kein Knopf. Alles
/// Weitere freiwillig. Nichts ist vorausgewählt. Dient auch zum Ändern und Nachtragen.
struct MorningEntryView: View {
    @State var draft: MorningDraft
    /// Nach dem Speichern: die Nacht und ob sie im Tagebuch neu ist.
    var onSaved: (Night, Bool) -> Void = { _, _ in }
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var editTimes = false
    @State private var confirmDelete = false
    @State private var extra: Extra?
    @State private var original: MorningDraft?

    enum Extra: String, Identifiable {
        case latency, wakeups, evening, memo
        var id: String { rawValue }
    }

    private var isNew: Bool { draft.night == nil }
    /// „Später“ nur, solange das Gefühl noch fehlt; beim Ändern alter Nächte heißt es „Abbrechen“.
    private var isOpen: Bool { draft.night?.feeling == 0 }
    private var isChanged: Bool { original.map { $0 != draft } ?? false }
    /// Fünf Wörter nebeneinander passen nur bis zu einer mittleren Schrift.
    private var usesList: Bool { typeSize >= .xxLarge }

    private func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }

    var body: some View {
        if draft.asksBedtime {
            BedtimeQuestion(bed: draft.bed, wake: draft.wake, onLater: { dismiss() }) { bed in
                draft.bed = bed
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { draft.asksBedtime = false }
            }
        } else {
            entry
        }
    }

    private var isBig: Bool { typeSize.isAccessibilitySize }

    private var entry: some View {
        GeometryReader { proxy in
            ScrollView {
                if isBig { page(height: proxy.size.height).steadyIndicator(height: proxy.size.height) } else { page(height: 0) }
            }
            .shotScroll()
            // Sehr große Schrift: Der eigene Rollbalken bleibt stehen und zeigt, dass es weitergeht.
            .scrollIndicators(isBig ? .hidden : .automatic)
            .coordinateSpace(name: SteadyIndicator.space)
        }
        .bottomAction(staysFixed: true) { saveButton }
        .nachtBackground()
        .nachtSheet()
        .confirmationDialog(T("morning.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("morning.delete"), role: .destructive) {
                if let night = draft.night { context.delete(night) }
                try? context.save()
                dismiss()
            }
        }
        .sheet(item: $extra) { item in
            switch item {
            case .latency: LatencySheet(latency: $draft.latency)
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

    /// `height` = sichtbare Höhe bei sehr großer Schrift: Die Frage mit ihren fünf Wörtern füllt dann das erste Bild, damit der Knopf unten
    /// keine Zeile durchschneidet.
    private func page(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                header
                question.padding(.top, 14)
                if usesList {
                    feelingList.padding(.top, 12)
                } else {
                    sun.padding(.top, 12)
                    feelingBar.padding(.top, 20)
                }
            }
            .frame(minHeight: max(0, height - 12), alignment: .top)
            rows.padding(.top, usesList ? 24 : 14)
            if !isNew, !draft.isFresh { deleteButton.padding(.top, 20) }
        }
        .padding(.horizontal, Metrics.side)
        .padding(.top, 12)
        .padding(.bottom, isBig ? Metrics.softEdge(isBig: true) : 20)
    }

    private var deleteButton: some View {
        Button { confirmDelete = true } label: {
            Text(T("morning.delete")).font(Typo.text(16)).foregroundStyle(Palette.danger)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var header: some View {
        HStack(spacing: 12) {
            RoundHeadButton(label: isOpen ? T("morning.later") : T("common.cancel")) { dismiss() }
            Spacer(minLength: 0)
            Text(draft.wake.local(.dateTime.weekday(.wide).day().month(.wide))).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Eine Zeile, solange die Schrift dafür nur wenig kleiner werden muss; sonst umbrochen in voller Größe.
    private var question: some View {
        let text = T("morning.feeling")
        return ViewThatFits(in: .horizontal) {
            PageTitle(text, size: 28).lineLimit(1).fixedSize()
            PageTitle(text, size: 26).lineLimit(1).fixedSize()
            PageTitle(text, size: 24).lineLimit(1).fixedSize()
            PageTitle(text, size: 28)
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
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.35)) { draft.feeling = value }
    }

    /// In den flachen Sonnen ist weniger Platz.
    static func wordSize(_ feeling: Int) -> CGFloat {
        switch feeling {
        case 1: return 26
        case 2: return 28
        default: return 44
        }
    }

    /// Zeigt die Wahl: je besser, desto höher. Vor der Wahl nur der Horizont und was zu tun ist.
    private var sun: some View {
        let radius: CGFloat = UIScreen.main.bounds.height < 700 ? 84 : 126
        let isChosen = Feeling.range.contains(draft.feeling)
        let visible = SunShape.visible(Double(draft.feeling))
        // Oben Platz für die ganz aufgegangene Sonne, die leicht über dem Horizont schwebt.
        return SunScene(visible: visible, radius: radius, height: radius * 2.18)
            .overlay(alignment: .bottom) {
                Group {
                    if isChosen {
                        SunWord(text: Feeling.title(draft.feeling), visible: visible, radius: radius, size: Self.wordSize(draft.feeling))
                            .offset(y: draft.feeling == 5 ? -radius * 0.16 : 0)
                            .id(draft.feeling)
                            .transition(.opacity)
                    } else {
                        Text(T("morning.choose")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Metrics.side)
                            .padding(.bottom, 20)
                    }
                }
            }
            .padding(.horizontal, -Metrics.side)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Die eine Bedienung: fünf Wörter, so breit wie ihr Text. Passen sie nicht in eine Reihe, brechen sie als Pillen um.
    private var feelingBar: some View {
        ViewThatFits(in: .horizontal) {
            bar(size: 15, inset: 10)
            bar(size: 14.5, inset: 10)
            bar(size: 13.5, inset: 9)
            FlowLayout(spacing: 8) {
                ForEach(Array(Feeling.range), id: \.self) { value in
                    word(value) { ChipLabel(text: Feeling.title(value), on: draft.feeling == value) }
                }
            }
        }
    }

    private func bar(size: CGFloat, inset: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(Feeling.range), id: \.self) { value in
                let on = draft.feeling == value
                if value > 1 { Spacer(minLength: 0) }
                word(value) {
                    Text(Feeling.title(value))
                        .font(Typo.scaled(size, weight: on ? .semibold : .regular))
                        .foregroundStyle(on ? Palette.onPick : Palette.ink)
                        .fixedSize()
                        .padding(.horizontal, inset)
                        // „Gut“ soll keine Kugel werden.
                        .frame(minWidth: 62, minHeight: 48)
                        .background(on ? Palette.pick : .clear, in: Capsule())
                        .contentShape(Rectangle())
                }
            }
        }
        .background(Palette.card, in: Capsule())
    }

    private func word<Label: View>(_ value: Int, @ViewBuilder label: () -> Label) -> some View {
        let content = label()
        return Button { choose(value) } label: { content }
            .buttonStyle(.plain)
            .accessibilityLabel(Feeling.title(value))
            .accessibilityAddTraits(draft.feeling == value ? .isSelected : [])
    }

    /// Große Schrift: untereinander, dieselbe Reihenfolge wie in der Leiste.
    private var feelingList: some View {
        VStack(spacing: 6) {
            ForEach(Array(Feeling.range), id: \.self) { value in
                let on = draft.feeling == value
                Button { choose(value) } label: {
                    HStack(spacing: 20) {
                        SunMark(value, radius: 23, tint: on ? nil : Palette.quiet)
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

    // MARK: Zeiten und Freiwilliges

    private var rows: some View {
        VStack(spacing: 0) {
            // Zeit im Bett, nicht Schlaf.
            Button { withAnimation(.easeInOut(duration: 0.2)) { editTimes.toggle() } } label: {
                ListRow(title: T("morning.inbed", SleepMath.durationText(max(0, draft.wake.timeIntervalSince(draft.bed)))), line: false) {
                    RowText(text: clock(draft.bed) + "–" + clock(draft.wake))
                }
            }
            .accessibilityHint(T("morning.times.hint"))
            if editTimes { timePickers.padding(.bottom, 12) }
            Button { extra = .latency } label: {
                ListRow(T("morning.asleep"), draft.latency == .unknown ? T("morning.add") : T("latency.value", draft.latency.title))
            }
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

    private var timePickers: some View {
        VStack(spacing: 4) {
            DatePicker(T("morning.times.bed"), selection: $draft.bed, in: ...draft.wake, displayedComponents: [.date, .hourAndMinute])
            DatePicker(T("morning.times.wake"), selection: $draft.wake, in: draft.bed...max(draft.bed, ShotClock.now()), displayedComponents: [.date, .hourAndMinute])
        }
        .font(Typo.text(16))
        .tint(Palette.ink)
        .nachtCard(padding: 12)
    }

    private var noteText: String {
        EveningNote.allCases.filter { draft.notes.contains($0) }.map(\.title).joined(separator: ", ")
    }
}

/// „Wann waren Sie im Bett?“: Die App rät keine Bettzeit, sie fragt. Der Vorschlag steht schon da; erst „Eintrag speichern“ auf der nächsten
/// Seite macht ihn gültig.
struct BedtimeQuestion: View {
    let wake: Date
    let onLater: () -> Void
    let onNext: (Date) -> Void
    @State private var hour: Int
    @State private var minute: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    init(bed: Date, wake: Date, onLater: @escaping () -> Void, onNext: @escaping (Date) -> Void) {
        self.wake = wake
        self.onLater = onLater
        self.onNext = onNext
        let parts = Calendar.current.dateComponents([.hour, .minute], from: bed)
        _hour = State(initialValue: parts.hour ?? 23)
        _minute = State(initialValue: parts.minute ?? 0)
    }

    /// Eine Uhrzeit nach der Aufstehzeit meint den Vortag.
    private var bed: Date { AlarmPlan.lastTime(hour: hour, minute: minute, before: wake) }

    private func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }

    var body: some View {
        GeometryReader { page in
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    RoundHeadButton(label: T("morning.later"), action: onLater)
                    Spacer(minLength: 0)
                    Text(wake.local(.dateTime.weekday(.wide).day().month(.wide))).font(Typo.text(17)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
                PageTitle(T("bed.ask.title"), size: 28).padding(.top, 14)
                Text(T("bed.ask.sub")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                Spacer(minLength: 24)
                TimeWheel(hour: $hour, minute: $minute)
                Spacer(minLength: 20)
                PlanLine { EmptyView() }
                times.padding(.top, 10)
                Spacer(minLength: 0)
                InlineAction { next.padding(.top, 24) }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 12)
            .padding(.bottom, 20)
            .frame(minHeight: typeSize.isAccessibilitySize ? nil : page.size.height, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
        }
        .bottomAction { next }
        .nachtBackground()
        .nachtSheet()
        // Am Rad gezogen wird senkrecht: Das Blatt darf dabei nicht zugehen.
        .interactiveDismissDisabled()
    }

    private var times: some View {
        let length = Text(T("morning.inbed", SleepMath.durationText(wake.timeIntervalSince(bed)))).font(Typo.text(17, bold: true))
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                Text(clock(bed)).fixedSize()
                Spacer(minLength: 0)
                length.fixedSize()
                Spacer(minLength: 0)
                Text(clock(wake)).fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(clock(bed) + "–" + clock(wake))
                length
            }
        }
        .font(Typo.text(17)).monospacedDigit().foregroundStyle(Palette.ink)
        .accessibilityElement(children: .combine)
    }

    private var next: some View { Button(T("intro.next")) { onNext(bed) }.buttonStyle(MainButtonStyle()) }
}

/// Wie lange das Einschlafen gedauert hat, geschätzt und freiwillig. Noch einmal tippen nimmt die Angabe zurück.
struct LatencySheet: View {
    @Binding var latency: Latency
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        FittedSheet {
            VStack(alignment: .leading, spacing: 12) {
                SheetHeader(title: T("morning.asleep")) { dismiss() }
                Text(T("morning.optional")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                VStack(spacing: 0) {
                    ForEach(Latency.allCases.filter { $0 != .unknown }) { value in
                        Button { latency = latency == value ? .unknown : value } label: {
                            OptionRow(title: T("latency.value", value.title), on: latency == value)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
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
        .nachtSheet()
        .onAppear { isFocused = true }
    }
}
