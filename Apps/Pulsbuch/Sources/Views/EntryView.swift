import SwiftUI
import SwiftData
import PhotoCore

/// Kernablauf „Wert eintragen“ auf einer ruhigen Seite: derselbe Strich wie auf Heute, er wächst mit den Zahlen. Nach jeder Zahl geht
/// es von selbst weiter. Zeit, Arm und Haltung stehen als eine Zeile da; alles Weitere hinter „Ändern“.
/// Ziel: 3 Zahlen + 1 Tipp bis gespeichert.
struct EntryView: View {
    let existing: Reading?
    var onSaved: () -> Void = {}

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(People.self) private var people

    enum Field: Hashable { case systolic, diastolic, pulse, weight, note }
    /// Welche der drei Zahlen die Tasten gerade füllen.
    @State private var active: Field = .systolic
    /// Eine schon ausgefüllte Zahl angetippt: Die nächste Ziffer beginnt sie neu.
    @State private var replaces = false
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

    private var numbersCheck: EntryCheck {
        Insights.check(systolic: Int(systolic), diastolic: Int(diastolic), pulse: Int(pulse))
    }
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
        let field: CGFloat
        let digits: CGFloat
        let pulse: CGFloat
        let key: CGFloat
        let keyText: CGFloat

        init(height: CGFloat, isLarge: Bool) {
            let isRoomy = height > 700
            field = isLarge ? (isRoomy ? 206 : 176) : (isRoomy ? 250 : 196)
            digits = isLarge ? (isRoomy ? 100 : 84) : (isRoomy ? 112 : 92)
            pulse = isLarge ? 60 : 56
            key = isLarge ? (isRoomy ? 59 : 46) : (isRoomy ? 58 : 48)
            keyText = isLarge ? 38 : 29
        }
    }

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(title: title) {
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
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        numbers(sizes)
                        message
                        if isVeryHigh { VeryHighNotice().id("veryhigh") }
                    }
                    .padding(.horizontal, Praxis.gutter)
                    .padding(.top, isLarge ? 12 : 20)
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
                .onChange(of: isVeryHigh) { _, high in
                    guard high else { return }
                    withAnimation { proxy.scrollTo("veryhigh", anchor: .bottom) }
                }
            }
            VStack(spacing: 0) {
                detailsRow
                Keypad(height: sizes.key, textSize: sizes.keyText, onDigit: enter, onDelete: deleteDigit)
                    .padding(.top, 4)
                Button { save() } label: { Text(T("entry.save")) }
                    .buttonStyle(ActionButtonStyle())
                    .disabled(!canSave)
                    .accessibilityIdentifier("entry.save")
                    .padding(.vertical, 12)
            }
            .padding(.horizontal, Praxis.gutter)
            .modifier(FootEdge(showsLine: isVeryHigh))
        }
    }

    private var title: String {
        if people.hasSeveral { return T("entry.for", people.active.title) }
        return existing == nil ? T("entry.add") : T("entry.title.edit")
    }

    /// „Messung 132/84 von Mi. 24. Dez., 7:42 löschen?“
    private var deleteQuestion: String {
        guard let existing else { return T("entry.delete") }
        let when = existing.wallDate
        return T("entry.delete.confirm", existing.value.pressure, "\(when.weekdayDay), \(when.shown(date: .omitted, time: .shortened))")
    }

    private var isVeryHigh: Bool {
        guard numbersCheck == .ok, !isTyping, let s = Int(systolic), let d = Int(diastolic) else { return false }
        return Insights.isVeryHigh(systolic: s, diastolic: d)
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

    /// Zahlen an denselben Plätzen wie auf Heute, rechts unten der freiwillige Puls.
    private func numbers(_ sizes: Sizes) -> some View {
        GeometryReader { geo in
            let x: CGFloat = 46
            let label = Praxis.size(17, max: 26)
            let digits = InkMetrics("0", size: sizes.digits).height
            let pulseSize = pulse.count > 2 ? sizes.pulse * 0.78 : sizes.pulse
            let pulseWidth = max(sizes.pulse * 1.2, InkMetrics(pulse, size: pulseSize).width) + 8
            let pulseX = geo.size.width - pulseWidth
            ZStack(alignment: .topLeading) {
                gauge(height: sizes.field)
                numberField(.systolic, size: sizes.digits, label: label, width: geo.size.width - x)
                    .offset(x: x)
                numberField(.diastolic, size: sizes.digits, label: label, width: max(pulseX - x - 10, 0))
                    .offset(x: x, y: sizes.field - digits)
                pulseField(size: pulseSize, label: label, width: pulseWidth)
                    .offset(x: pulseX, y: sizes.field - Self.pulseHeight(pulseSize, label: label))
            }
        }
        .frame(height: sizes.field)
    }

    /// Der Strich wächst mit: ein Punkt am oberen Ende, sobald der obere Wert steht, nach dem unteren ganz. Farbe nach Tageszeit.
    private func gauge(height: CGFloat) -> some View {
        let top = Self.isComplete(systolic, field: .systolic)
        let bottom = Self.isComplete(diastolic, field: .diastolic)
        let filled: CGFloat = top && bottom ? height : (top || bottom ? 22 : 0)
        return Capsule().fill(Praxis.track)
            .overlay(alignment: bottom && !top ? .bottom : .top) {
                Capsule().fill(Daypart(date: date).color).frame(height: filled)
            }
            .frame(width: 22, height: height)
            .animation(.easeOut(duration: 0.3), value: filled)
            .accessibilityHidden(true)
    }

    private func name(_ field: Field) -> String {
        switch field {
        case .systolic: return T("value.top")
        case .diastolic: return T("value.bottom")
        default: return T("value.pulse")
        }
    }

    private func color(_ field: Field) -> Color { active == field && replaces ? Praxis.mute : Praxis.ink }

    private func numberField(_ field: Field, size: CGFloat, label: CGFloat, width: CGFloat) -> some View {
        let value = text(of: field)
        let isActive = active == field
        let ink = InkMetrics(value, size: size)
        let caret: CGFloat = value.isEmpty ? 0 : ink.width + 6
        // Noch leer: eine Linie, auf der die Zahl stehen wird, wie beim Puls. Der Name steht schon dort, wo er bleibt.
        let line = InkMetrics(field == .systolic ? "000" : "00", size: size).width
        let fits = line + 18 + Praxis.width(name(field), label) * 1.06 <= width
        let labelX = value.isEmpty ? (fits ? line + 18 : 16) : ink.width + (isActive ? 18 : 12)
        return Button { select(field) } label: {
            ZStack(alignment: .topLeading) {
                InkNumber(value, size: size, color: color(field))
                if value.isEmpty {
                    Capsule().fill(isActive ? Praxis.accent : Praxis.dusk).frame(width: min(line, width), height: 2)
                        .offset(y: fits ? ink.height - 2 : ink.height + 6)
                }
                if isActive { Caret(height: ink.height).offset(x: caret) }
                if labelX + Praxis.width(name(field), label) <= width {
                    BaseText(text: name(field), size: label, weight: isActive ? .semibold : .regular,
                             color: isActive ? Praxis.accent : Praxis.mute, x: labelX, baseline: ink.height)
                }
                if field == .systolic, !isLarge {
                    BaseText(text: "mmHg", size: 15, x: labelX, baseline: ink.height - label * 1.3)
                }
            }
            .frame(width: width, height: ink.height, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .modifier(FieldButton(name: "\(name(field)), mmHg", value: value, isActive: isActive, id: "entry.\(field)") { select(field) })
    }

    private static func pulseHeight(_ size: CGFloat, label: CGFloat) -> CGFloat { InkMetrics("0", size: size).height + 14 + label }

    private func pulseField(size: CGFloat, label: CGFloat, width: CGFloat) -> some View {
        let isActive = active == .pulse
        let ink = InkMetrics(pulse, size: size)
        let height = Self.pulseHeight(size, label: label)
        let small = Praxis.size(15, max: 18)
        return Button { select(.pulse) } label: {
            ZStack(alignment: .topLeading) {
                BaseText(text: name(.pulse), size: label, weight: isActive ? .semibold : .regular,
                         color: isActive ? Praxis.accent : Praxis.mute, x: 0, baseline: label)
                if pulse.isEmpty {
                    Text(T("entry.optional")).font(.system(size: small)).foregroundStyle(Praxis.mute)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(width: width, height: 24, alignment: .leading)
                        .offset(x: isActive ? 8 : 0, y: height - 30)
                    Capsule().fill(isActive ? Praxis.accent : Praxis.dusk).frame(width: width, height: 2).offset(y: height - 2)
                }
                InkNumber(pulse, size: size, color: color(.pulse)).offset(y: height - ink.height)
                if isActive {
                    let caret = pulse.isEmpty ? 26 : ink.height
                    Caret(height: caret).offset(x: pulse.isEmpty ? 0 : ink.width + 5, y: height - caret - (pulse.isEmpty ? 6 : 0))
                }
            }
            .frame(width: width, height: height, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .modifier(FieldButton(name: "\(name(.pulse)), \(T("entry.optional"))", value: pulse, isActive: isActive, id: "entry.pulse") { select(.pulse) })
    }

    @ViewBuilder
    private var message: some View {
        if numbersCheck == .implausible, !isTyping {
            hint(T("entry.check"), strong: true)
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

    private func enter(_ digit: Int) {
        Haptics.tick()
        let next = Self.typed(text(of: active), digit: digit, replacing: replaces)
        replaces = false
        put(next, for: active)
        guard Self.isComplete(next, field: active) else { return }
        switch active {
        case .systolic: move(to: .diastolic, T("value.bottom"))
        case .diastolic: move(to: .pulse, T("value.pulse"))
        default: break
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
        let text = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let saved: Reading
        if let existing {
            existing.systolic = s
            existing.diastolic = d
            existing.pulse = p
            existing.weightKg = kilograms
            existing.note = text
            existing.tags = tags
            if dateChosen {
                existing.date = min(date, AppClock.now)
                existing.utcOffset = TimeZone.current.secondsFromGMT(for: existing.date)
            }
            saved = existing
        } else {
            saved = Reading(date: dateChosen ? min(date, AppClock.now) : AppClock.now, systolic: s, diastolic: d, pulse: p, weightKg: kilograms,
                            tags: tags, note: text, person: people.activeID)
            context.insert(saved)
        }
        // Nur Messungen der Hauptperson, die nicht selbst aus Apple Health stammen, gehen dorthin.
        let exports = HealthSync.writes && saved.person == Person.mainID && saved.healthID.isEmpty
        if exports, saved.exportID.isEmpty { saved.exportID = UUID().uuidString }
        do {
            try context.save()
        } catch {
            context.rollback()
            saveFailed = true
            return
        }
        isDone = true
        Haptics.success()
        if exports {
            let item = HealthSync.Export(id: saved.exportID, date: saved.date, systolic: s, diastolic: d, pulse: p)
            Task { await HealthSync.write(item) }
        }
        let all = ((try? context.fetch(FetchDescriptor<Reading>())) ?? []).filter { $0.person == people.activeID }.map(\.value)
        Achievements.evaluate(readings: all, badges: badges)
        core.notePositiveMoment()
        onSaved()
        dismiss()
    }

    private func remove() {
        guard let existing, !isDone else { return }
        let healthID = existing.healthID
        let exportID = existing.exportID
        context.delete(existing)
        do {
            try context.save()
        } catch {
            context.rollback()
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
                .buttonStyle(KeyStyle(filled: false))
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
        .buttonStyle(KeyStyle(filled: true))
        .accessibilityIdentifier("entry.key.\(value)")
    }
}

private struct KeyStyle: ButtonStyle {
    let filled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Praxis.soft : (filled ? Praxis.card : Color.clear), in: RoundedRectangle(cornerRadius: 16))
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
