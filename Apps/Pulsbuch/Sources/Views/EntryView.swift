import SwiftUI
import SwiftData
import PhotoCore

/// Kernablauf „Wert eintragen“ auf einer ruhigen Seite: drei Zahlen untereinander, rechts die Skala mit den eigenen Zielen, auf der
/// ein Strich wächst, sobald oberer und unterer Wert stehen. Erst dann wird eine Zahl, die nicht im Ziel ist, Himbeere, wie überall.
/// Nach jeder Zahl geht es von selbst weiter.
/// Zeit, Arm und Haltung stehen als eine Zeile da; alles Weitere hinter „Ändern“.
/// Ziel: 3 Zahlen + 1 Tipp bis gespeichert.
struct EntryView: View {
    let existing: Reading?
    var onSaved: () -> Void = {}

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(People.self) private var people
    @Environment(VeryHighNotes.self) private var notes

    enum Field: Hashable { case systolic, diastolic, pulse, weight, note }
    /// Welche der drei Zahlen die Tasten gerade füllen.
    @State private var active: Field = .systolic
    /// Eine schon ausgefüllte Zahl angetippt: Die nächste Ziffer beginnt sie neu.
    @State private var replaces = false
    /// Bei einem sehr hohen Wert machen die Tasten dem Hinweis Platz. Ein Tipp auf eine Zahl holt sie zurück.
    @State private var wantsKeys = false
    @State private var systolic = ""
    @State private var diastolic = ""
    @State private var pulse = ""
    @State private var weight = ""
    @State private var note = ""
    @State private var tags: Set<ReadingTag> = []
    @State private var date = AppClock.now
    /// Hat der Nutzer die Zeit selbst gestellt? Sonst zählt der Augenblick des Speicherns.
    @State private var dateChosen = false
    @State private var showDetails = false
    @State private var isFirstEver = false
    @State private var confirmDelete = false
    @State private var confirmDiscard = false
    @State private var saveFailed = false
    @State private var isDone = false
    /// Schon eingetragene Messungen dieser Tageszeit.
    @State private var earlier = 0

    private var numbersCheck: EntryCheck {
        if startsWithZero { return .implausible }
        return Insights.check(systolic: Int(systolic), diastolic: Int(diastolic), pulse: Int(pulse))
    }
    private var startsWithZero: Bool { Self.startsWithZero([systolic, diastolic, pulse]) }
    private var weightIsFine: Bool {
        if case .failure = Insights.weight(weight) { return false }
        return true
    }
    private var canSave: Bool { numbersCheck == .ok && weightIsFine && !isDone }
    /// Es ginge etwas verloren, wenn die Seite jetzt zuginge.
    private var hasInput: Bool {
        if let existing {
            if systolic != String(existing.systolic) || diastolic != String(existing.diastolic) { return true }
            if pulse != Self.pulseText(existing.pulse) || weight != Self.weightText(existing.weightKg) { return true }
            return note != existing.note || tags != existing.tags || dateChosen
        }
        return ![systolic, diastolic, pulse, weight, note].allSatisfy(\.isEmpty)
    }

    /// Maße der Seite: Auf kleinen iPhones etwas flacher, damit alles ohne Rollen passt.
    private struct Sizes {
        let digits: CGFloat
        let pulse: CGFloat
        let key: CGFloat
        let keyText: CGFloat
        /// Abstand zwischen den Zahlen.
        let gap: CGFloat
        /// Größte Schrift: mehr Luft zwischen „mmHg“ und „Puls“. Auf kleinen iPhones rücken dafür die zwei oberen Zahlen etwas zusammen.
        let beforePulse: CGFloat

        init(height: CGFloat, isLarge: Bool) {
            let isRoomy = height > 700
            digits = isLarge ? (isRoomy ? 92 : 76) : (isRoomy ? 104 : 84)
            pulse = isRoomy ? 60 : 50
            key = isLarge ? (isRoomy ? 59 : 46) : (isRoomy ? 56 : 48)
            keyText = isLarge ? 38 : 28
            gap = isRoomy ? 28 : (isLarge ? 18 : 20)
            beforePulse = isLarge ? gap + (isRoomy ? 18 : 15) : gap
        }

        var digit: CGFloat { InkMetrics("0", size: digits).height }
        /// Oberer und unterer Wert zusammen, zugleich das Feld des Strichs.
        var field: CGFloat { 2 * digit + gap }
        var full: CGFloat { field + beforePulse + InkMetrics("0", size: pulse).height + 12 }
    }

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(title: title, subtitle: sittingTitle) {
                CloseButton { if hasInput { confirmDiscard = true } else { dismiss() } }
                    .accessibilityLabel(T("common.cancel"))
                    .accessibilityIdentifier("entry.close")
            } trailing: {
                if existing != nil {
                    Button { confirmDelete = true } label: { PillLabel(text: T("entry.delete.short"), color: Praxis.delete) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("entry.delete")
                }
            }
            GeometryReader { geo in
                page(Sizes(height: geo.size.height + 56, isLarge: isLarge))
            }
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .tint(Praxis.ink)
        .confirmationDialog(T("entry.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("entry.discard"), role: .destructive) { dismiss() }
            Button(T("entry.discard.keep"), role: .cancel) {}
        }
        .confirmationDialog(deleteQuestion, isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("entry.delete"), role: .destructive) { remove() }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("entry.failed"), isPresented: $saveFailed) {
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text(T("entry.failed.message")) }
        .sheet(isPresented: $showDetails) {
            EntryDetails(date: chosenDate, tags: $tags, weight: $weight, note: $note)
        }
        .onAppear(perform: load)
    }

    private func page(_ sizes: Sizes) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: isVeryHigh ? 12 : 16) {
                    if noticeLeads {
                        VeryHighNotice()
                        numbers(sizes).padding(.top, ScaleStroke.headroom)
                        message
                    } else {
                        if isVeryHigh, !isLarge { numberRow } else { numbers(sizes) }
                        message
                        if isVeryHigh { VeryHighNotice() }
                    }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, noticeLeads ? 4 : isLarge ? 22 : isVeryHigh ? 4 : 20)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            // Wechselt, was oben steht, beginnt die Seite wieder ganz oben.
            .id(noticeLeads)
            .onChange(of: isVeryHigh) { _, high in
                guard high else { return }
                wantsKeys = false
                AccessibilityNotification.Announcement(T("veryhigh.title") + ". " + EmergencyCall.text()).post()
            }
            VStack(spacing: 0) {
                detailsRow
                if !hidesKeys {
                    Keypad(height: sizes.key, textSize: sizes.keyText, onDigit: enter, onDelete: deleteDigit)
                        .padding(.top, 4)
                        .transition(.opacity)
                }
                Button { save() } label: { Text(isFirstOfTwo ? T("entry.save.next") : T("entry.save")) }
                    .buttonStyle(ActionButtonStyle())
                    .disabled(!canSave)
                    .accessibilityIdentifier("entry.save")
                    .padding(.vertical, 12)
            }
            .padding(.horizontal, Praxis.gutter)
            .modifier(FootEdge(showsLine: isVeryHigh))
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: hidesKeys)
    }

    private var title: String {
        if people.hasSeveral { return T("entry.for", people.active.title) }
        return existing == nil ? T("entry.add") : T("entry.title.edit")
    }

    /// Die wievielte Messung dieser Tageszeit es wird. `nil` bei einer älteren Messung und außerhalb von morgens und abends.
    private var place: Int? {
        let part = Daypart(date: date)
        guard existing == nil, !dateChosen, part == .morning || part == .evening else { return nil }
        return earlier + 1
    }

    /// „Abends, 1. von 2“
    private var sittingTitle: String? {
        guard existing == nil else { return nil }
        let part = Daypart(date: date).title
        guard let place, place <= Insights.readingsPerSitting else { return part }
        return T("entry.sitting", part, place, Insights.readingsPerSitting)
    }

    /// Nach dieser folgt noch eine: Der Knopf sagt es, und „Heute“ zählt danach die Pause herunter. Nicht nach einem sehr hohen Wert,
    /// dann gelten die 30 Minuten Ruhe aus dem Hinweis.
    private var isFirstOfTwo: Bool {
        guard let s = Int(systolic), let d = Int(diastolic) else { return place == 1 }
        return place == 1 && !Insights.isVeryHigh(systolic: s, diastolic: d)
    }

    /// „Messung 132/84 von Mi. 24. Dez., 7:42 löschen?“
    private var deleteQuestion: String { Self.deleteQuestion(existing) }

    /// Beim Schließen wird die Seite noch einmal gezeichnet. Ist die Messung dann schon gelöscht, dürfen ihre Werte nicht mehr gelesen werden.
    static func deleteQuestion(_ reading: Reading?) -> String {
        guard let reading, ![reading].alive.isEmpty else { return T("entry.delete") }
        let when = reading.wallDate
        return T("entry.delete.confirm", reading.value.pressure, "\(when.weekdayDay), \(when.shown(date: .omitted, time: .shortened))")
    }

    private var isVeryHigh: Bool { Self.showsVeryHigh(systolic: systolic, diastolic: diastolic) }

    private var hidesKeys: Bool { isVeryHigh && !wantsKeys }
    /// Größte Schrift: Zahlen und Hinweis passen nicht zusammen auf die Seite. Dann steht der Hinweis zuerst, auch wenn die Seite gleich mit
    /// einem sehr hohen Wert aufgeht; die Zahlen folgen darunter. Ein Tipp auf eine Zahl holt sie mit den Tasten wieder nach oben.
    private var noticeLeads: Bool { isLarge && hidesKeys }
    /// Welche Zahl als aktiv gezeichnet wird. Ohne Tasten keine.
    private func isMarked(_ field: Field) -> Bool { active == field && !hidesKeys }

    /// Der Hinweis hängt nur am oberen und unteren Wert. Ein halb getippter Puls nimmt ihn nicht weg.
    static func showsVeryHigh(systolic: String, diastolic: String) -> Bool {
        guard let value = entered(systolic: systolic, diastolic: diastolic) else { return false }
        return Insights.isVeryHigh(systolic: value.systolic, diastolic: value.diastolic)
    }

    // MARK: Zahlen

    /// Mitten in einer Zahl: noch nicht meckern.
    private var isTyping: Bool {
        switch active {
        case .systolic: return !Self.isComplete(systolic, field: .systolic)
        case .diastolic: return !Self.isComplete(diastolic, field: .diastolic)
        case .pulse: return !pulse.isEmpty && pulse.count < 3 && (Int(pulse) ?? 0) < Insights.pulseRange.lowerBound
        default: return false
        }
    }

    /// Zahlen an denselben Plätzen wie auf Heute, darunter der freiwillige Puls, rechts der Strich auf seiner Skala.
    private func numbers(_ sizes: Sizes) -> some View {
        GeometryReader { geo in
            let room = geo.size.width - ScaleStroke.width - 8
            let column = nameColumn(sizes.digits, width: room)
            ZStack(alignment: .topLeading) {
                ScaleStroke(mean: entered, part: Daypart(date: date), target: people.active.homeTarget, height: sizes.field,
                            progress: entered == nil ? 0 : 1)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.3), value: entered)
                    .offset(x: geo.size.width - ScaleStroke.width, y: -ScaleStroke.headroom)
                numberField(.systolic, sample: "000", size: sizes.digits, width: room, column: column)
                numberField(.diastolic, sample: "00", size: sizes.digits, width: room, column: column)
                    .offset(y: sizes.digit + sizes.gap)
                numberField(.pulse, sample: "00", size: sizes.pulse, width: geo.size.width, column: column)
                    .offset(y: sizes.field + sizes.beforePulse)
            }
        }
        .frame(height: sizes.full)
    }

    /// Sehr hoher Wert: Die drei Zahlen rücken in eine Zeile, damit sie über dem Hinweis ganz zu sehen bleiben.
    private var numberRow: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach([Field.systolic, .diastolic, .pulse], id: \.self) { field in
                let value = text(of: field)
                let isActive = isMarked(field)
                Button { tap(field) } label: {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(name(field)).font(Praxis.text(15, isActive ? .semibold : .regular, relativeTo: .footnote, max: 18))
                            .foregroundStyle(isActive ? Praxis.accent : Praxis.mute)
                        InkNumber(value.isEmpty ? "–" : value, size: 52, color: value.isEmpty ? Praxis.mute : color(field))
                            .frame(height: InkMetrics("0", size: 52).height, alignment: .bottom)
                        Capsule().fill(isActive ? Praxis.accent : (value.isEmpty ? Praxis.dusk : .clear)).frame(width: InkMetrics("000", size: 52).width, height: 2.5)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .modifier(FieldButton(name: "\(name(field)), \(unit(field))", value: value, isActive: isActive, id: "entry.\(field)") { tap(field) })
            }
        }
    }

    /// Zahl und Name passen immer nebeneinander. Oberer und unterer Wert sind gleich groß und ändern ihre Größe beim Tippen nicht.
    private func fittedSize(_ field: Field, sample: String, size: CGFloat, width: CGFloat) -> CGFloat {
        let value = text(of: field)
        let isPulse = field == .pulse
        let names = (isPulse ? [Field.pulse] : [.systolic, .diastolic]).map { item -> CGFloat in
            max(Praxis.width(name(item), Praxis.size(17, max: 26)) * 1.06, Praxis.width(unit(item), Praxis.size(15, relativeTo: .footnote, max: 22)))
        }
        let digits = isPulse ? [value.isEmpty ? sample : value] : ["000"]
        return InkMetrics.fitting(digits, size: size, width: width - (names.max() ?? 0) - 24)
    }

    /// Diese eine Messung, sobald oberer und unterer Wert stehen und möglich sind.
    private var entered: Average? { Self.entered(systolic: systolic, diastolic: diastolic) }

    static func entered(systolic: String, diastolic: String) -> Average? {
        guard isComplete(systolic, field: .systolic), isComplete(diastolic, field: .diastolic),
              let s = Int(systolic), let d = Int(diastolic), Insights.check(systolic: s, diastolic: d, pulse: nil) == .ok else { return nil }
        return Average(systolic: s, diastolic: d)
    }

    private func name(_ field: Field) -> String {
        switch field {
        case .systolic: return T("value.top")
        case .diastolic: return T("value.bottom")
        default: return T("value.pulse")
        }
    }

    private func unit(_ field: Field) -> String {
        guard field == .pulse else { return "mmHg" }
        return pulse.isEmpty ? T("entry.optional") : T("value.pulse.unit")
    }

    /// Himbeere heißt überall dasselbe: Diese Zahl ist nicht im Ziel. Solange noch getippt wird oder ohne Ziel bleibt sie dunkel.
    private func color(_ field: Field) -> Color {
        if isMarked(field) && replaces { return Praxis.mute }
        guard let target = people.active.homeTarget, let entered else { return Praxis.ink }
        let check = target.check(entered)
        let isOver = field == .systolic ? check.isUpperOver : (field == .diastolic && check.isLowerOver)
        return isOver ? Praxis.over : Praxis.ink
    }

    /// „Oben“, „Unten“ und „Puls“ beginnen auf derselben Höhe, hinter der breiteren der beiden oberen Zahlen.
    private func nameColumn(_ size: CGFloat, width: CGFloat) -> CGFloat {
        let widths = [Field.systolic, .diastolic].map { field -> CGFloat in
            let sample = field == .systolic ? "000" : "00", value = text(of: field)
            return InkMetrics(value.isEmpty ? sample : value, size: fittedSize(field, sample: sample, size: size, width: width)).width
        }
        return (widths.max() ?? 0) + 18
    }

    /// Eine Zahl, dahinter Name und Einheit. Aktiv: Marke hinter der Zahl, Linie darunter und Name in Violett. Noch leer: eine Linie, auf
    /// der die Zahl stehen wird.
    private func numberField(_ field: Field, sample: String, size full: CGFloat, width: CGFloat, column: CGFloat) -> some View {
        let value = text(of: field)
        let isActive = isMarked(field)
        let label = Praxis.size(17, max: 26)
        let small = Praxis.size(15, relativeTo: .footnote, max: 22)
        let size = fittedSize(field, sample: sample, size: full, width: width)
        let height = InkMetrics("0", size: full).height
        let ink = InkMetrics(value, size: size)
        let line = value.isEmpty ? InkMetrics(sample, size: size).width : ink.width
        let tint = isActive ? Praxis.accent : Praxis.mute
        let names = max(column, line + 18)
        return Button { tap(field) } label: {
            ZStack(alignment: .topLeading) {
                InkNumber(value, size: size, color: color(field)).offset(y: height - ink.height)
                if value.isEmpty || isActive {
                    Capsule().fill(isActive ? Praxis.accent : Praxis.dusk).frame(width: line + 4, height: isActive ? 2.5 : 1.5).offset(y: height + 7)
                }
                if isActive { Caret(height: ink.height).offset(x: value.isEmpty ? 0 : ink.width + 6, y: height - ink.height) }
                BaseText(text: name(field), size: label, weight: isActive ? .semibold : .regular, color: tint, x: names,
                         baseline: height - small * 1.35)
                BaseText(text: unit(field), size: small, color: tint, x: names, baseline: height)
            }
            .frame(width: width, height: height + 12, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .modifier(FieldButton(name: "\(name(field)), \(unit(field))", value: value, isActive: isActive, id: "entry.\(field)") { tap(field) })
    }

    @ViewBuilder
    private var message: some View {
        if numbersCheck == .implausible, !isTyping {
            hint(startsWithZero ? T("entry.check.zero") : T("entry.check"), strong: true)
        } else if !weightIsFine {
            hint(T("entry.weight.check"), strong: true)
        } else if isFirstEver, systolic.isEmpty {
            hint(T("entry.autoadvance"), strong: false)
        }
    }

    private func hint(_ text: String, strong: Bool) -> some View {
        Text(text).font(Praxis.text(17, strong ? .semibold : .regular))
            .foregroundStyle(strong ? Praxis.ink : Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Tasten

    private func text(of field: Field) -> String {
        switch field {
        case .systolic: return systolic
        case .diastolic: return diastolic
        default: return pulse
        }
    }

    private func put(_ text: String, for field: Field) {
        switch field {
        case .systolic: systolic = text
        case .diastolic: diastolic = text
        default: pulse = text
        }
    }

    private func select(_ field: Field) {
        active = field
        replaces = !text(of: field).isEmpty
    }

    private func tap(_ field: Field) {
        select(field)
        wantsKeys = true
    }

    private func enter(_ digit: Int) {
        Haptics.tick()
        let next = Self.typed(text(of: active), digit: digit, replacing: replaces)
        replaces = false
        put(next, for: active)
        guard Self.isComplete(next, field: active) else { return }
        switch active {
        case .systolic: move(to: .diastolic, T("value.bottom"))
        case .diastolic: move(to: .pulse, T("value.pulse"))
        // Puls fertig: Der Hinweis bei einem sehr hohen Wert bekommt wieder den ganzen Platz.
        default: wantsKeys = false
        }
    }

    private func move(to field: Field, _ name: String) {
        select(field)
        AccessibilityNotification.Announcement(name).post()
    }

    /// Löscht die letzte Ziffer. Ist die Zahl schon leer, geht es zur vorigen zurück.
    private func deleteDigit() {
        Haptics.tick()
        replaces = false
        let current = text(of: active)
        if !current.isEmpty {
            put(String(current.dropLast()), for: active)
        } else if active == .pulse {
            active = .diastolic
        } else if active == .diastolic {
            active = .systolic
        }
    }

    /// Eine Ziffer anhängen. Nach drei Ziffern ist Schluss; eine angetippte fertige Zahl beginnt neu.
    static func typed(_ current: String, digit: Int, replacing: Bool) -> String {
        digits((replacing ? "" : current) + String(digit))
    }

    /// Keine Messung beginnt mit 0. Passiert es doch, ist vorher eine Ziffer zu viel getippt worden: Aus „1200“ und „80“ wird
    /// sonst still 120 zu 80, weil die vierte Ziffer schon in das nächste Feld läuft.
    static func startsWithZero(_ numbers: [String]) -> Bool {
        numbers.contains { $0.hasPrefix("0") }
    }

    /// Höchstens drei Ziffern, alles andere fällt weg (auch eingefügter Text).
    static func digits(_ text: String) -> String {
        String(text.filter { ("0"..."9").contains($0) }.prefix(3))
    }

    /// Eingabe vollständig? Drei Ziffern, oder zwei, wenn eine dritte über den möglichen Bereich hinausginge.
    static func isComplete(_ digits: String, field: Field) -> Bool {
        guard let value = Int(digits) else { return false }
        if digits.count >= 3 { return true }
        switch field {
        case .systolic: return digits.count == 2 && value >= 31
        case .diastolic: return digits.count == 2 && value >= 21
        default: return false
        }
    }

    // MARK: Zeit, Arm, Haltung

    /// „Jetzt · Linker Arm · Sitzend“ und rechts „Ändern“.
    private var detailsRow: some View {
        Button { showDetails = true } label: {
            HStack(spacing: 12) {
                Text(summary).font(Praxis.text(17, max: 24)).foregroundStyle(Praxis.ink)
                    .lineLimit(2).minimumScaleFactor(0.8).multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(T("entry.change")).font(Praxis.text(17, .semibold, max: 24)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).fixedSize()
            }
            .padding(.vertical, 6)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("entry.details")
    }

    private var summary: String {
        var parts = [T("entry.now")]
        if existing != nil || dateChosen {
            let time = date.shown(date: .omitted, time: .shortened)
            parts = [Calendar.current.isDate(date, inSameDayAs: AppClock.now) ? time : "\(date.weekdayDay), \(time)"]
        }
        parts += ReadingTag.allCases.filter(tags.contains).map(\.title)
        if case .success(let kilograms?) = Insights.weight(weight) { parts.append("\(kilograms.oneDecimal)\u{00A0}kg") }
        if !note.isEmpty { parts.append(note) }
        return parts.joined(separator: " · ")
    }

    // MARK: Laden, Speichern, Löschen

    private var chosenDate: Binding<Date> {
        Binding(get: { date }, set: { date = $0; dateChosen = true })
    }

    static func pulseText(_ pulse: Int) -> String { pulse > 0 ? "\(pulse)" : "" }
    static func weightText(_ weight: Double?) -> String { weight.map(\.oneDecimal) ?? "" }

    private func load() {
        if let existing {
            systolic = "\(existing.systolic)"
            diastolic = "\(existing.diastolic)"
            pulse = Self.pulseText(existing.pulse)
            weight = Self.weightText(existing.weightKg)
            note = existing.note
            tags = existing.tags
            date = existing.wallDate
            replaces = true
        } else {
            // Arm und Haltung der letzten Messung dieser Person vorschlagen: Beides bleibt meist gleich.
            let person = people.activeID
            var request = FetchDescriptor<Reading>(predicate: #Predicate { $0.person == person },
                                                   sortBy: [SortDescriptor(\.date, order: .reverse)])
            request.fetchLimit = 1
            let last = (try? context.fetch(request))?.first
            tags = (last?.tags ?? [.sitting]).filter { $0.group != nil }
            let part = Daypart(date: date)
            let all = (try? context.fetch(FetchDescriptor<Reading>(predicate: #Predicate { $0.person == person }))) ?? []
            earlier = all.filter { Calendar.current.isDate($0.wallDate, inSameDayAs: date) && $0.value.daypart == part }.count
            isFirstEver = last == nil
            #if DEBUG
            // Nur für automatische Bildschirmfotos: `-shotEntry 129/82/67` zeigt die Seite mit diesen Zahlen, das letzte Feld ist aktiv.
            let shot = (UserDefaults.standard.string(forKey: "shotEntry") ?? "").split(separator: "/").map(String.init)
            for (field, text) in zip([Field.systolic, .diastolic, .pulse], shot) {
                put(text, for: field)
                active = field == .systolic ? .diastolic : .pulse
            }
            #endif
        }
    }

    private func save() {
        guard canSave, let s = Int(systolic), let d = Int(diastolic), case .success(let kilograms) = Insights.weight(weight) else { return }
        let p = Int(pulse) ?? 0
        let draft = ReadingDraft(systolic: s, diastolic: d, pulse: p, weightKg: kilograms, tags: tags, note: note, date: dateChosen ? date : nil)
        // Nur Messungen der Hauptperson, die nicht selbst aus Apple Health stammen, gehen dorthin.
        let owner = existing?.person ?? people.activeID
        let exports = HealthSync.writes && owner == Person.mainID && (existing?.healthID ?? "").isEmpty
        let saved: Reading
        do {
            saved = try ReadingStore.save(draft, over: existing, person: owner, exports: exports, in: context)
        } catch {
            saveFailed = true
            return
        }
        isDone = true
        if exports {
            let item = HealthSync.Export(id: saved.exportID, date: saved.date, systolic: s, diastolic: d, pulse: p)
            Task { await HealthSync.write(item) }
        }
        let all = ((try? context.fetch(FetchDescriptor<Reading>())) ?? []).filter { $0.person == people.activeID }.map(\.value)
        // Vor dem Schließen: „Heute“ und die Frage nach einer Bewertung wissen dann schon von einem sehr hohen Wert.
        notes.update(all, person: people.activeID)
        if VeryHighNotes.isQuietDay(all, now: AppClock.now) {
            Haptics.tick()
        } else {
            Haptics.success()
            Achievements.evaluate(readings: all, badges: badges)
            core.notePositiveMoment()
        }
        onSaved()
        dismiss()
    }

    private func remove() {
        guard let existing, !isDone else { return }
        let healthID = existing.healthID
        let exportID = existing.exportID
        do {
            try ReadingStore.delete([existing], in: context)
        } catch {
            saveFailed = true
            return
        }
        isDone = true
        HealthSync.ignore(healthID)
        Task { await HealthSync.remove(exportID) }
        dismiss()
    }
}

/// Eingabemarke am aktiven Feld.
private struct Caret: View {
    let height: CGFloat
    var body: some View { Capsule().fill(Praxis.accent).frame(width: 2.5, height: height) }
}

/// Eine Zahl als Knopf: VoiceOver liest Namen und Wert, gewählt ist das Feld, das die Tasten füllen.
private struct FieldButton: ViewModifier {
    let name: String
    let value: String
    let isActive: Bool
    let id: String
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(name)
            .accessibilityValue(value)
            .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { action() }
            .accessibilityIdentifier(id)
    }
}

/// Zehn große Tasten. Ruhiger als die iPhone-Tastatur und immer an derselben Stelle.
private struct Keypad: View {
    let height: CGFloat
    let textSize: CGFloat
    let onDigit: (Int) -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            ForEach([1, 4, 7], id: \.self) { first in
                HStack(spacing: 6) { ForEach(first..<first + 3, id: \.self) { digit($0) } }
            }
            HStack(spacing: 6) {
                Color.clear.frame(maxWidth: .infinity, maxHeight: height)
                digit(0)
                Button(action: onDelete) {
                    Image(systemName: "delete.left").font(.system(size: textSize * 0.86)).foregroundStyle(Praxis.ink)
                        .frame(maxWidth: .infinity).frame(height: height)
                        .contentShape(Rectangle())
                }
                .buttonStyle(KeyStyle())
                .accessibilityLabel(T("entry.key.delete"))
                .accessibilityIdentifier("entry.key.delete")
            }
        }
    }

    private func digit(_ value: Int) -> some View {
        Button { onDigit(value) } label: {
            Text(verbatim: "\(value)")
                .font(.system(size: textSize))
                .foregroundStyle(Praxis.ink)
                .frame(maxWidth: .infinity).frame(height: height)
                .contentShape(Rectangle())
        }
        .buttonStyle(KeyStyle())
        .accessibilityIdentifier("entry.key.\(value)")
    }
}

private struct KeyStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Praxis.soft : Praxis.card, in: RoundedRectangle(cornerRadius: 16))
    }
}

/// Alles, was meist gleich bleibt oder selten gebraucht wird: Zeit, Arm, Haltung, Umstände, Gewicht, Notiz.
struct EntryDetails: View {
    @Binding var date: Date
    @Binding var tags: Set<ReadingTag>
    @Binding var weight: String
    @Binding var note: String
    @Environment(\.dismiss) private var dismiss

    private var weightIsFine: Bool {
        if case .failure = Insights.weight(weight) { return false }
        return true
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    DatePicker(T("entry.time"), selection: $date, in: ...AppClock.now)
                        .font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    ChoiceRow(label: T("entry.arm"), options: ReadingTag.arms, tags: $tags)
                    ChoiceRow(label: T("entry.posture"), options: ReadingTag.postures, tags: $tags)
                    VStack(spacing: 0) {
                        ForEach(ReadingTag.circumstances) { circumstance($0) }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(T("entry.weight")).foregroundStyle(Praxis.ink)
                            Spacer(minLength: 12)
                            TextField("–", text: $weight).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                                .frame(minWidth: 60, maxWidth: 140)
                                .accessibilityLabel(T("entry.weight"))
                            Text(verbatim: "kg").foregroundStyle(Praxis.mute)
                        }
                        .frame(minHeight: 44)
                        if !weightIsFine {
                            Text(T("entry.weight.check")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Rectangle().fill(Praxis.line).frame(height: 1)
                        TextField(T("entry.note"), text: $note, axis: .vertical).frame(minHeight: 44)
                    }
                    .font(Praxis.text(17))
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Praxis.paper)
            .navigationTitle(T("entry.details"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
        .tint(Praxis.ink)
    }

    private func circumstance(_ tag: ReadingTag) -> some View {
        Toggle(isOn: Binding(get: { tags.contains(tag) }, set: { _ in tags = ReadingTag.toggle(tag, in: tags) })) {
            Text(tag.title).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
        }
        .tint(Praxis.action)
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
    }
}
