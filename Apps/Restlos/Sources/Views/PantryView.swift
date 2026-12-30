import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

// Der Vorrat selbst ist die Zeitleiste auf dem Start (HomeView, PantryTimeline). Hier: Blätter zum Ergänzen und Ändern,
// die Einkaufsliste und die Erinnerungen.

struct AddPantryItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name = ""
    @State private var amount = ""
    @State private var days = 3
    /// Zweimal schnell auf „Sichern“ getippt: nur ein Eintrag.
    @State private var isSaved = false
    @State private var notSaved = false

    /// Schon etwas eingetippt? Dann geht es nicht still verloren (`keepsDraft`). Getestet.
    static func hasDraft(name: String, amount: String) -> Bool {
        !(name + amount).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                // D27: Platzhalter in kräftigerem Warmgrau statt iOS-Hellgrau (1,7:1).
                TextField(T("pantry.add.name"), text: $name, prompt: Text(T("pantry.add.name")).foregroundColor(Kitchen.placeholder))
                TextField(T("pantry.add.amount"), text: $amount, prompt: Text(T("pantry.add.amount")).foregroundColor(Kitchen.placeholder))
                Stepper(days == 1 ? T("pantry.add.days.one") : T("pantry.add.days", days), value: $days, in: 0...60)
            }
            .kitchenSheet(height: 340)
            .navigationTitle(T("pantry.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .keepsDraft(Self.hasDraft(name: name, amount: amount))
            .saveAlert($notSaved)
        }
    }

    private func save() {
        guard !isSaved else { return }
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let useBy = TextLanguage.calendar.date(byAdding: .day, value: days, to: .now) ?? .now
        // Gruppe aus dem Namen: Hähnchen von Hand bekommt so auch die Warnung „zu verbrauchen bis“.
        context.insert(PantryItem(name: trimmed, amount: amount, category: Pantry.guessCategory(trimmed),
                                  useBy: useBy, estValue: 0))
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        isSaved = true
        Task { await PantryReminder.refresh(context: context) }
        dismiss()
    }
}

/// Lauf 7 (E14): Datum in Worten („Heute (27.12.)“, „Morgen (28.12.)“, „in 3 Tagen (30.12.)“, „seit 2 Tagen drüber“)
/// und die schnellen Knöpfe des Blatts „Bearbeiten“ (getestet).
enum UseByLabel {
    static let quickDays: [Int] = [1, 3]
    /// Kopfzeile, Bild mit Name, Menge, Datum, Knöpfe, Hinweis: so hoch wie der Inhalt. Lauf 10 (K10): 410 statt 470
    /// (eine Zeile weniger, vorher rund 100 pt leer unter dem Hinweis). Lauf 14 (N12): 426, unter dem Hinweis vorher nur
    /// rund 17 pt bis zur Kante (34 px im Bild), jetzt rund 33 pt.
    /// Lauf 15 (P16): 434, weil das Mengenfeld jetzt einen Rahmen von 36 pt Höhe hat (Zeile rund 8 pt höher).
    /// Lauf 24 (AI13): 458. Neu ist die Zeile „Verbraucht · Weggeworfen“ (48 pt + 16 Abstand), dafür entfällt der Satz
    /// unter dem Datum (≈ 40 pt). Im Bild „4-vorrat-bearbeiten“ (Lauf 23) endete der Satz bei y ≈ 845, die sichere Fläche
    /// bei 866; die Aktionen enden so ebenfalls über der Kante.
    static let sheetHeight: CGFloat = 458
    /// Lauf 24 (AI13): Höhe der beiden Aktionen.
    static let actionHeight: CGFloat = 48

    /// Lauf 14 (N12): Datum klein unter „Heute“ („28. Dez.“), ohne Jahr.
    static func shortDate(_ date: Date) -> String {
        date.formatted(.appDateTime.day().month(.abbreviated).locale(TextLanguage.dates))
    }

    /// Lauf 10 (K10): Stand eines Vorrats beim Öffnen des Blatts (für „Abbrechen“).
    struct Snapshot: Equatable {
        let name: String
        let amount: String
        let useBy: Date
    }

    /// Lauf 10 (K10): Datum nur in Worten („Heute“, „In 3 Tagen“, „Seit 2 Tagen drüber“), ohne das Datum in Klammern:
    /// Das steht schon in der Auswahl daneben.
    static func words(for date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let full: String = text(for: date, now: now, calendar: calendar)
        let suffix: String = " (" + date.formatted(.appDateTime.day().month(.twoDigits).locale(TextLanguage.dates)) + ")"
        return full.hasSuffix(suffix) ? String(full.dropLast(suffix.count)) : full
    }
    /// Lauf 8 (G7): Abstand zwischen den Gruppen im Blatt.
    static let sectionSpacing: CGFloat = 16

    /// Lauf 8 (G7): Heute oder schon drüber: das Datum in Worten steht rot da (sonst Warmgrau).
    static func isUrgent(_ date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let days: Int = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
        return days <= 0
    }

    static func text(for date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let days: Int = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
        let short: String = date.formatted(.appDateTime.day().month(.twoDigits).locale(TextLanguage.dates))
        switch days {
        case 0: return T("pantry.edit.today", short)
        case 1: return T("pantry.edit.tomorrow", short)
        case let n where n > 1: return T("pantry.edit.inDays", n, short)
        case -1: return T("pantry.edit.overOne", short)
        default: return T("pantry.edit.over", -days, short)
        }
    }

    /// Lauf 16 (F4): „Fertig“ nur mit Namen (Leerzeichen zählen nicht).
    static func canFinish(_ name: String) -> Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Lauf 16 (F4): Name beim Schließen: getrimmt; leer → der Name beim Öffnen.
    static func finalName(_ edited: String, original: String) -> String {
        let trimmed: String = edited.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? original : trimmed
    }

    /// Lauf 18 (V13): Knopf „−1 Tag“ neben +1 / +3.
    static let backDays: Int = 1
    /// Lauf 18 (V13): Platz links und rechts des Titels für „Abbrechen“ und „Fertig“.
    static let titleInset: CGFloat = 92

    /// Lauf 18 (V13): Titel des Blatts mit dem Namen („Spinat bearbeiten“); leerer Name → der beim Öffnen.
    /// Lauf 19 (X9): nur noch „Bearbeiten“ ohne Namen. „Reis vom Vortag bearbeit…“ war abgeschnitten, und der Name steht
    /// direkt darunter in der ersten Zeile des Blatts ohnehin. Die Parameter bleiben, damit der Aufruf gleich bleibt.
    static func title(for name: String, original: String) -> String {
        T("pantry.edit.title")
    }

    /// Lauf 18 (V13): Tage zurück, vom eingestellten Datum aus, auch in die Vergangenheit (dann „seit … drüber“).
    static func earlier(_ days: Int, from date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: -abs(days), to: calendar.startOfDay(for: date)) ?? date
    }

    /// Tage dazu, vom späteren der beiden Daten aus (Abgelaufenes: ab heute).
    static func adding(_ days: Int, to date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        let base: Date = max(calendar.startOfDay(for: date), calendar.startOfDay(for: now))
        return calendar.date(byAdding: .day, value: days, to: base) ?? date
    }
}

/// Haltbarkeit und Menge frei ändern (die Schätzung aus dem Foto ist nur ein Vorschlag).
struct EditPantryItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var item: PantryItem
    /// Lauf 24 (AI13): „Verbraucht“ und „Weggeworfen“ unten im Blatt; die Logik liegt beim Start (`HomeView.mark`, wie im
    /// Menü an jeder Sache), das Blatt schließt danach.
    var onUsed: (PantryItem) -> Void = { _ in }
    var onWasted: (PantryItem) -> Void = { _ in }
    /// Lauf 16 (F5): große Schrift → Menge untereinander.
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Lauf 10 (K10): Stand beim Öffnen, für „Abbrechen“.
    @State private var original: UseByLabel.Snapshot?
    /// Lauf 14 (N12): Kalender unter „Verbrauchen bis“ aufgeklappt.
    @State private var showCalendar = false

    var body: some View {
        NavigationStack {
            Form {
                // Lauf 8 (G7): Bild und Namensfeld in einer Zeile (vorher stand der Name doppelt: Kopf und erste Zeile).
                // D26: Felder als änderbar erkennbar (Stift), Platzhalter kräftiger (D27).
                SwiftUI.Section {
                    HStack(spacing: 12) {
                        FoodPicture(name: item.name, category: item.category, size: 30)
                            .frame(width: 40, height: 40)
                            .background(Kitchen.pictureGround, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .accessibilityHidden(true)
                        // Lauf 10 (K10): Felder ohne Stift (zwei Stifte wirkten unruhig); das Feld selbst zeigt die Eingabe.
                        TextField(T("pantry.add.name"), text: $item.name, prompt: Text(T("pantry.add.name")).foregroundColor(Kitchen.placeholder))
                            .font(.headline)
                    }
                    // Lauf 12 (M12): Menge mit Beschriftung links und − / + rechts (vorher nur „1 Schale“ ohne Hinweis,
                    // was das Feld ist). Die Knöpfe ändern die Zahl vorne („1 Schale“ → „2 Schalen“ bleibt Freitext).
                    // Lauf 16 (F5): Bei großer Schrift (ab `AmountField.stackFrom`) Beschriftung über Feld und − / +, das Feld
                    // füllt dann die Breite; sonst eine Zeile, und passt die nicht (lange Beschriftung, z. B. nl
                    // „Hoeveelheid“), ebenfalls untereinander (`ViewThatFits`). Vorher lief die Zeile über (Feld fest 110 pt).
                    if AmountField.stacked(dynamicTypeSize) {
                        amountStacked
                    } else {
                        ViewThatFits(in: .horizontal) {
                            amountRow
                            amountStacked
                        }
                    }
                }
                SwiftUI.Section {
                    // Lauf 10 (K10): das Datum nur einmal. Lauf 14 (N12): „Verbrauchen bis“ links, rechts in Worten „Heute“
                    // mit dem Datum klein darunter (vorher „28.12.2026“ in der Auswahl und „Heute“ links doppelt). Tippen
                    // klappt den Kalender darunter auf.
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { showCalendar.toggle() }
                    } label: {
                        HStack(spacing: 10) {
                            Text(T("pantry.edit.date"))
                                .foregroundStyle(Kitchen.ink)
                            Spacer(minLength: 8)
                            VStack(alignment: .trailing, spacing: 1) {
                                Text(UseByLabel.words(for: item.useBy))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(UseByLabel.isUrgent(item.useBy) ? Kitchen.today : Kitchen.ink)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                Text(UseByLabel.shortDate(item.useBy))
                                    .font(.caption)
                                    .foregroundStyle(Kitchen.secondary)
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Kitchen.neutralFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityHint(T("pantry.edit.date.hint"))
                    if showCalendar {
                        DatePicker(T("pantry.edit.date"), selection: $item.useBy, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .labelsHidden()
                            .tint(Kitchen.ink)
                    }
                    // Lauf 7 (E14): schnelle Knöpfe +1 / +3 Tage. Lauf 18 (V13): davor „−1 Tag“: Das Datum lässt sich auch
                    // zurück verschieben, bis in die Vergangenheit („seit 1 Tag drüber“); der Kalender erlaubt das ebenso.
                    HStack(spacing: 8) {
                        Spacer(minLength: 4)
                        Button(T("pantry.edit.minus.one")) {
                            item.useBy = UseByLabel.earlier(UseByLabel.backDays, from: item.useBy)
                            Haptics.tick()
                        }
                        .buttonStyle(KitchenChipButtonStyle())
                        ForEach(UseByLabel.quickDays, id: \.self) { days in
                            Button(days == 1 ? T("pantry.edit.plus.one") : T("pantry.edit.plus", days)) {
                                item.useBy = UseByLabel.adding(days, to: item.useBy)
                                Haptics.tick()
                            }
                            // In einer Zeile des Formulars: jeder Knopf einzeln antippbar, nicht die ganze Zeile.
                            .buttonStyle(KitchenChipButtonStyle())
                        }
                    }
                } footer: {
                    // Lauf 24 (AI13): Der allgemeine Satz „Restlos hat das Datum aus dem Foto geschätzt …“ entfällt (die
                    // Zeile sagt schon „Verbrauchen bis (geschätzt)“); sein Platz gehört den Aktionen darunter. Die
                    // Warnung bei Fleisch und Fisch bleibt.
                    if item.category == "meat_fish" {
                        // Lauf 5: Hinweis mit Warnsymbol statt Rot (Rot bleibt „heute“).
                        Label(T("pantry.meatWarn.long"), systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.ink)
                    }
                }
                // Lauf 24 (AI13): zwei Aktionen nebeneinander, „Verbraucht“ grün (zählt als gerettet), „Weggeworfen“
                // neutral. Dieselben Wörter und dieselbe Logik wie im Menü an jeder Sache.
                SwiftUI.Section {
                    HStack(spacing: 10) {
                        actionButton(T("pantry.used"), symbol: "checkmark", tint: Kitchen.savedText, fill: Kitchen.savedFill) {
                            onUsed(item)
                        }
                        actionButton(T("pantry.wasted"), symbol: "trash", tint: Kitchen.ink, fill: Kitchen.neutralFill) {
                            onWasted(item)
                        }
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
            // Lauf 8 (G7): 16 pt zwischen den Gruppen, Rand wie überall.
            .listSectionSpacing(UseByLabel.sectionSpacing)
            .contentMargins(.horizontal, Kitchen.edge, for: .scrollContent)
            // Lauf 7 (E14): Höhe passt zum Inhalt (vorher 120 pt leer unter dem Blatt bei weniger Zeilen).
            .kitchenSheet(height: UseByLabel.sheetHeight)
            .navigationTitle(T("pantry.edit"))
            .toolbar(.hidden, for: .navigationBar)
            // Lauf 8 (G7): eigene Kopfzeile, „Fertig“ als Text innerhalb des Blatts (die Kapsel von iOS ragte über die Kante).
            .safeAreaInset(edge: .top, spacing: 0) { sheetHeader }
            .onAppear {
                if original == nil { original = UseByLabel.Snapshot(name: item.name, amount: item.amount, useBy: item.useBy) }
            }
        }
        // Lauf 16 (F4): auch beim Wegwischen speichern und die Erinnerungen neu planen (vorher nur bei „Fertig“; die
        // Erinnerung nannte bis zum nächsten Start das alte Datum). Ein leerer Name bleibt nie stehen: der alte kommt zurück.
        .onDisappear { finish() }
    }

    /// Menge in einer Zeile: Beschriftung links, Feld und − / + rechts.
    private var amountRow: some View {
        HStack(spacing: 10) {
            Text(T("pantry.edit.amount.label"))
                .foregroundStyle(Kitchen.ink)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
            Spacer(minLength: 8)
            amountField(minWidth: AmountField.minWidth, maxWidth: AmountField.maxWidth, fixed: true)
            amountButtons
        }
    }

    /// Lauf 16 (F5): Menge untereinander: Beschriftung oben, darunter Feld (volle Breite, Mindestbreite `stackedMinWidth`)
    /// und − / +.
    private var amountStacked: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("pantry.edit.amount.label"))
                .foregroundStyle(Kitchen.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                amountField(minWidth: AmountField.stackedMinWidth, maxWidth: .infinity, fixed: false)
                amountButtons
            }
        }
    }

    /// Lauf 15 (P16): Menge als sichtbares Feld mit Rahmen (vorher „1 Schale“ als bloßer Text, nicht als änderbar
    /// erkennbar). Rahmen in Platzhalter-Grau (über 3:1 zur weißen Zeile), Fläche neutral.
    private func amountField(minWidth: CGFloat, maxWidth: CGFloat, fixed: Bool) -> some View {
        TextField(T("pantry.add.amount"), text: $item.amount, prompt: Text(T("pantry.add.amount")).foregroundColor(Kitchen.placeholder))
            .multilineTextAlignment(.trailing)
            .padding(.horizontal, 10)
            .frame(minWidth: minWidth, maxWidth: maxWidth, minHeight: AmountField.height)
            .fixedSize(horizontal: fixed, vertical: false)
            .background(Kitchen.neutralFill, in: RoundedRectangle(cornerRadius: AmountField.radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AmountField.radius, style: .continuous)
                    .strokeBorder(Kitchen.placeholder, lineWidth: AmountField.border)
            }
    }

    /// Lauf 14 (N12): − / + nur, wenn sich die Menge überhaupt zählen lässt (`AmountStep.canStep`); „1 Schale“ zeigte zwei
    /// gleich blasse Tasten (≈ 1,5:1), die beide nichts taten.
    @ViewBuilder private var amountButtons: some View {
        if AmountStep.canStep(item.amount) {
            amountButton("minus", label: T("pantry.edit.amount.less"), delta: -1)
            amountButton("plus", label: T("pantry.edit.amount.more"), delta: 1)
        }
    }

    /// Lauf 24 (AI13): Aktion unten im Blatt (volle halbe Breite, 48 pt hoch); schließt das Blatt nach der Aktion.
    private func actionButton(_ title: String, symbol: String, tint: Color, fill: Color,
                              action: @escaping () -> Void) -> some View {
        Button {
            action()
            dismiss()
        } label: {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: UseByLabel.actionHeight)
                .background(fill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }

    /// Lauf 16 (F4): Abschluss des Blatts, egal wie es zugeht (Fertig, Abbrechen, Wegwischen).
    private func finish() {
        item.name = UseByLabel.finalName(item.name, original: original?.name ?? "")
        context.keep()
        Task { await PantryReminder.refresh(context: context) }
    }

    private var sheetHeader: some View {
        ZStack {
            // Lauf 18 (V13): Titel mit dem Namen („Spinat bearbeiten“) statt allgemein „Bearbeiten“; Platz links und
            // rechts für „Abbrechen“ und „Fertig“.
            Text(UseByLabel.title(for: item.name, original: original?.name ?? item.name))
                .font(.headline)
                .foregroundStyle(Kitchen.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, UseByLabel.titleInset)
                .accessibilityAddTraits(.isHeader)
            HStack {
                // Lauf 10 (K10): links „Abbrechen“ als Gegenstück zu „Fertig“: setzt Name, Menge und Datum zurück.
                Button(T("common.cancel")) {
                    if let original {
                        item.name = original.name
                        item.amount = original.amount
                        item.useBy = original.useBy
                    }
                    dismiss()
                }
                .font(.body)
                .foregroundStyle(Kitchen.ink)
                .buttonStyle(KitchenTextButtonStyle(tight: false))
                Spacer(minLength: 0)
                // Lauf 16 (F4): bei leerem Namen gesperrt (sonst Karte ohne Namen); Speichern und Neuplanen in `finish`.
                Button(T("common.done")) {
                    // Gesichert wird beim Schließen (`finish`), damit „Nicht gesichert“ über der Seite erscheinen kann.
                    dismiss()
                }
                .disabled(!UseByLabel.canFinish(item.name))
                .font(.body.weight(.semibold))
                .foregroundStyle(UseByLabel.canFinish(item.name) ? Kitchen.ink : Kitchen.placeholder)
                .buttonStyle(KitchenTextButtonStyle(tight: false))
            }
        }
        .padding(.horizontal, Kitchen.edge)
        .padding(.top, 14)
        .background(Kitchen.background)
    }

    /// Lauf 12 (M12): runder − / + Knopf 32 pt (Tippfläche 44) für die Zahl vorn in der Menge (`AmountStep`).
    private func amountButton(_ symbol: String, label: String, delta: Int) -> some View {
        let next: String? = AmountStep.step(item.amount, by: delta)
        return Button {
            if let next {
                item.amount = next
                Haptics.tick()
            }
        } label: {
            // Lauf 14 (N12): aktive Taste in Textfarbe auf der Kapselfläche; gesperrte nur als feiner Ring mit
            // Platzhalter-Grau (vorher beide in Textfarbe mit 40 % Deckkraft, kaum zu unterscheiden).
            Image(systemName: symbol)
                .font(.footnote.weight(.bold))
                .foregroundStyle(next == nil ? Kitchen.placeholder : Kitchen.ink)
                .frame(width: 32, height: 32)
                .background(next == nil ? Color.clear : Kitchen.neutralFill, in: Circle())
                .overlay { Circle().strokeBorder(next == nil ? Kitchen.line : Color.clear, lineWidth: 1) }
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        // In einer Zeile des Formulars: jeder Knopf einzeln antippbar, nicht die ganze Zeile.
        .buttonStyle(.borderless)
        .disabled(next == nil)
        .accessibilityLabel(label)
    }
}

/// Lauf 15 (P16): Maße des Mengenfelds im Blatt „Bearbeiten“ (sichtbarer Rahmen; die ganze Zeile bleibt mindestens
/// 44 pt hoch). Getestet.
enum AmountField {
    static let minWidth: CGFloat = 110
    static let maxWidth: CGFloat = 180
    static let height: CGFloat = 36
    static let radius: CGFloat = 10
    static let border: CGFloat = 1
    /// Lauf 16 (F5): untereinander, Feld mindestens so breit (kleiner als `minWidth`, es füllt sonst die Zeile).
    static let stackedMinWidth: CGFloat = 60
    /// Lauf 16 (F5): ab dieser Schriftgröße immer untereinander.
    static let stackFrom: DynamicTypeSize = .accessibility1

    static func stacked(_ size: DynamicTypeSize) -> Bool { size >= stackFrom }
}

/// Lauf 12 (M12): Plus/Minus für die Menge im Freitext: ändert nur eine ganze Zahl ganz vorn („2 Schalen“ → „3 Schalen“,
/// „3“ → „4“, „1 kg“ → „2 kg“; Lauf 13: nicht „1 Schale“ → „2 Schale“), nie unter 1. Leer + Plus = „1“. Brüche („1/2 Packung“), Kommazahlen und Text ohne Zahl bleiben unberührt
/// (`nil` = Knopf aus). Getestet.
enum AmountStep {
    /// Lauf 13 (M12-Rest): Einheiten, die in der Mehrzahl gleich bleiben („1 kg“ → „2 kg“, „1 Bund“ → „2 Bund“).
    static let sameInPlural: Set<String> = ["g", "kg", "mg", "ml", "cl", "dl", "l", "liter", "gramm", "kilo", "x", "el", "tl",
                                            "stück", "stk", "bund", "becher", "pfund", "oz", "lb", "pck", "pkg"]

    /// Lauf 14 (N12): − oder + täte etwas (sonst stehen die Tasten gar nicht da).
    static func canStep(_ amount: String) -> Bool {
        step(amount, by: 1) != nil || step(amount, by: -1) != nil
    }

    static func step(_ amount: String, by delta: Int) -> String? {
        let trimmed: String = amount.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return delta > 0 ? "1" : nil }
        let digits: String = String(trimmed.prefix { $0.isASCII && $0.isNumber })
        guard !digits.isEmpty, let value = Int(digits) else { return nil }
        let rest: Substring = trimmed.dropFirst(digits.count)
        // Lauf 13 (M12-Rest): auch keine Spanne („2-3 Tomaten“ würde „3-3“).
        if let first = rest.first, first == "/" || first == "," || first == "." || first == "-" || first == "–" || first.isNumber {
            return nil
        }
        let next: Int = value + delta
        guard next >= 1, next <= 999 else { return nil }
        // Lauf 13 (M12-Rest): Zwischen 1 und mehr ändert sich das Wort danach („1 Schale“ → „2 Schalen“). Die Mehrzahl kennt
        // die App nicht sicher (acht Sprachen): dann kein Knopf, außer es folgt nichts oder eine Einheit aus `sameInPlural`.
        if (value == 1) != (next == 1) {
            let words: [Substring] = rest.split(separator: " ")
            let word: String = words.first.map { $0.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".")) } ?? ""
            if !word.isEmpty && !sameInPlural.contains(word) { return nil }
        }
        return String(next) + String(rest)
    }
}

// MARK: Einkaufsliste

/// Eigener Reiter „Einkauf“. Lauf 7 (E6): eigene Titelzeile wie auf den anderen Seiten (Serifen, Teilen in derselben
/// Zeile statt schwebend darüber), die Leiste von iOS ausgeblendet.
struct ShoppingScreen: View {
    /// Lauf 25 (AJ15): Profil oben rechts wie auf allen vier Reitern.
    var onOpenProfile: () -> Void = {}

    var body: some View {
        NavigationStack {
            ShoppingList(onOpenProfile: onOpenProfile)
                .background(Kitchen.background.ignoresSafeArea())
                // Lauf 24 (AI12): Titel = Name des Reiters („Einkauf“), wie „Rezepte“ und „Gerettet“.
                .navigationTitle(T("tab.shopping"))
                .toolbar(.hidden, for: .navigationBar)
        }
    }
}

/// Lauf 8 (G9): Abstände der Einkaufsliste (Rand überall `Kitchen.edge`, 20 pt).
enum ShoppingLayout {
    static let spacing: CGFloat = 12
    // Lauf 22 (AD7): `deleteSize` und `deleteSymbol` (sichtbares × je Zeile, Lauf 9) entfallen; eine Zeile hat ein
    // Aktionssymbol, Löschen geht über langes Drücken und VoiceOver.
    /// Lauf 21 (AC6): „Schon im Kühlschrank“ als weiße Karte (`kitchenCard`) wie auf dem Start; vorher Bildfläche zu
    /// 60 % auf dem Grund (fast derselbe Grauton).
    /// Lauf 22 (AD5, AD6): nur noch Überschrift und eine Zeile Namen (ohne Bild, ohne Tage, ohne Zweispalten-Raster:
    /// `haveColumns`, `haveSpacing`, `rows` entfallen). Das Raster trennte „Cherryto-maten“ und brach „Später · noch
    /// ca. 13 Tage“ dreizeilig.
    static let havePadding: CGFloat = 14
}

/// Lauf 7 (E6): Vorschläge unter der Einkaufsliste: was gemerkten, noch nicht gekochten Rezepten fehlt, ohne den
/// Grundvorrat und ohne das, was schon auf der Liste steht (getestet).
enum ShoppingSuggestions {
    struct Source {
        let title: String
        let missing: [String]
        let language: String
    }

    struct Suggestion: Equatable {
        let name: String
        let recipe: String
    }

    /// Lauf 8 (E6-Rest): nur Rezepte, die der Nutzer geöffnet hat und noch nicht gekocht hat. Nach einem Foto liegen alle
    /// gezeigten Vorschläge unter „Rezepte“ (`RecipeStore.keep`); deren Zutaten gehören nicht ungefragt auf die Liste.
    static func sources(_ recipes: [SavedRecipe]) -> [Source] {
        var out: [Source] = []
        for recipe: SavedRecipe in recipes where recipe.cookedAt == nil && recipe.openedAt != nil {
            guard let idea = recipe.idea, !idea.missing.isEmpty else { continue }
            out.append(Source(title: recipe.title, missing: idea.missing, language: recipe.recipeLanguage))
        }
        return out
    }

    static func make(_ sources: [Source], onList: [String], staples: [String], limit: Int) -> [Suggestion] {
        let listed: Set<String> = Set(onList.map { Pantry.normalized($0) })
        var out: [Suggestion] = []
        for source: Source in sources {
            for name: String in Staples.toBuy(source.missing, staples: staples, language: source.language) {
                let key: String = Pantry.normalized(name)
                if listed.contains(key) || out.contains(where: { Pantry.normalized($0.name) == key }) { continue }
                out.append(Suggestion(name: name, recipe: source.title))
                if out.count >= limit { return out }
            }
        }
        return out
    }
}

/// Lauf 18 (V10): Was die gemerkten, noch nicht gekochten Rezepte aus dem Kühlschrank nutzen (offener Vorrat, nach Datum),
/// höchstens `limit` Namen. Füllt die Einkaufsliste sinnvoll: „Schon im Kühlschrank – musst du nicht kaufen“. Getestet.
enum ShoppingHave {
    static let limit: Int = 8

    static func names(_ recipes: [SavedRecipe], pantry: [PantryItem]) -> [String] {
        items(recipes, pantry: pantry).map(\.name)
    }

    /// Lauf 19 (X20): dieselbe Auswahl als Vorrat (für die Kapseln mit Tagen wie im Kühlschrank), je Name einmal.
    /// Lauf 22 (AD6): nur Rezepte, für die noch etwas fehlt (die also einen Einkauf brauchen). Rezepte mit „Alles da“
    /// haben mit der Einkaufsliste nichts zu tun; vorher stand so der ganze Vorrat noch einmal auf der Liste.
    static func items(_ recipes: [SavedRecipe], pantry: [PantryItem]) -> [PantryItem] {
        var uses: [(use: String, language: String)] = []
        for recipe: SavedRecipe in recipes where recipe.cookedAt == nil && recipe.openedAt != nil {
            guard let idea = recipe.idea, !idea.missing.isEmpty else { continue }
            for use in idea.uses { uses.append((use: use, language: recipe.recipeLanguage)) }
        }
        var out: [PantryItem] = []
        for item: PantryItem in pantry where item.isOpen {
            guard uses.contains(where: { Pantry.usesItem($0.use, item.name, language: $0.language) }) else { continue }
            if !out.contains(where: { $0.name == item.name }) { out.append(item) }
            if out.count >= limit { break }
        }
        return out
    }
}

extension View {
    /// D26: Blatt so hoch wie sein Inhalt (größer ziehbar), fester Creme-Grund statt durchscheinendem Glas.
    func kitchenSheet(height: CGFloat) -> some View {
        scrollContentBackground(.hidden)
            .background(Kitchen.background.ignoresSafeArea())
            .presentationDetents([.height(height), .large])
            .presentationBackground(Kitchen.background)
            .presentationDragIndicator(.visible)
            .tint(Kitchen.ink)
    }
}

struct ShoppingList: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \ShoppingItem.addedAt) private var items: [ShoppingItem]
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    /// Lauf 18 (V10): offener Vorrat für „Schon im Kühlschrank“.
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    @State private var newItem = ""
    @FocusState private var focused: Bool
    /// Lauf 25 (AJ15): Profil oben rechts (`KitchenHeader`, wie Start, Rezepte, Gerettet).
    let onOpenProfile: () -> Void

    init(onOpenProfile: @escaping () -> Void = {}) {
        self.onOpenProfile = onOpenProfile
    }

    private var open: [ShoppingItem] { items.filter { !$0.done } }
    private var done: [ShoppingItem] { items.filter(\.done) }

    /// Höchstens vier Vorschläge aus geöffneten, nicht gekochten Rezepten (`ShoppingSuggestions`, Lauf 8 E6-Rest). Auch
    /// Abgehaktes zählt als „auf der Liste“: Sonst stand gerade Gekauftes sofort wieder unter „Fehlt in deinen Rezepten“.
    private var suggestions: [ShoppingSuggestions.Suggestion] {
        ShoppingSuggestions.make(ShoppingSuggestions.sources(recipes), onList: items.map(\.name), staples: Staples.load(), limit: 4)
    }

    /// Titelzeile: „Einkaufsliste“ in New York, rechts Teilen in derselben Zeile. Lauf 8 (G9): feste Höhe, damit nichts
    /// springt, wenn die Liste leer wird; „Beispieldaten“ steht unten wie auf den anderen Seiten.
    /// Lauf 25 (AJ15): dieselbe Kopfzeile wie Start, Rezepte und Gerettet (`KitchenHeader`): oben rechts die Aktion der
    /// Seite (Teilen) und das Profil, darunter der Titel. Vorher Teilen in der Titelzeile und kein Profil.
    private var header: some View {
        // Lauf 20 „Zeitleiste“: gerundete Titelschrift wie Start und Gerettet (Serifen entfallen).
        // Lauf 24 (AI12): „Einkauf“ wie der Reiter (vorher „Einkaufsliste“ über dem Reiter „Einkauf“).
        KitchenHeader(title: T("tab.shopping")) {
            if !open.isEmpty {
                ShareLink(item: open.map { "• \($0.name)" }.joined(separator: "\n"), subject: Text(T("shopping.title"))) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(Kitchen.ink)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("shopping.share"))
                .padding(.vertical, -10)
            }
            ProfileButton(action: onOpenProfile)
        }
        .padding(.top, 8)
    }

    /// Lauf 8 (G9): eine Spalte mit 20 pt Rand für Titel, Feld, Abschnitte und Karten (vorher Titel 37, Abschnitt 33,
    /// Feld 16 durch die eingerückte Liste von iOS). Löschen mit dem × je Zeile (Lauf 9), langem Drücken und VoiceOver.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ShoppingLayout.spacing) {
                header
                // Lauf 10 (K11): „Beispieldaten“ dezent als Kopfzeile unter dem Titel (vorher mitten in der Seite).
                SampleDataNote()
                addField
                if !open.isEmpty {
                    sectionTitle(T("shopping.open", open.count))
                    card { ForEach(Array(open.enumerated()), id: \.element.id) { index, item in listRow(item, first: index == 0) } }
                }
                if !done.isEmpty {
                    HStack(alignment: .firstTextBaseline) {
                        sectionTitle(T("shopping.done"))
                        Spacer(minLength: 8)
                        Button(T("shopping.clear")) {
                            remove(done, text: T("undo.cleared", done.count))
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Kitchen.ink)
                        .buttonStyle(KitchenTextButtonStyle())
                    }
                    card { ForEach(Array(done.enumerated()), id: \.element.id) { index, item in listRow(item, first: index == 0) } }
                }
                let ideas = suggestions
                if !ideas.isEmpty {
                    sectionTitle(T("shopping.suggest.title"))
                    card {
                        ForEach(Array(ideas.enumerated()), id: \.offset) { index, suggestion in
                            if index > 0 { divider }
                            suggestionRow(suggestion)
                        }
                    }
                } else {
                    emptyHint
                }
                // Lauf 18 (V10): Statt eines halben leeren Bildschirms: was für die gemerkten Rezepte schon im Kühlschrank
                // liegt (nicht kaufen), aus denselben Daten wie Kühlschrank und Rezepte (`ShoppingHave`).
                let have = ShoppingHave.names(recipes, pantry: pantry)
                if !have.isEmpty {
                    haveCard(ShoppingHave.items(recipes, pantry: pantry))
                        .padding(.top, 6)
                }
            }
            .padding(.horizontal, Kitchen.edge)
            .padding(.top, 8)
            // Lauf 12 (M1): Leiste (safeArea) + Streifen (`kitchenBarEdge`) + `endPadding`.
            .padding(.bottom, Kitchen.endPadding)
        }
        .kitchenBarEdge()
        .undoBar()
        .scrollDismissesKeyboard(.interactively)
        .tint(Kitchen.ink)
    }

    /// Feld mit „+“ in Espresso (vorher Grau 1,6:1); leer bleibt das „+“ Warmgrau (5,8:1), nicht blass.
    private var addField: some View {
        let empty: Bool = newItem.trimmingCharacters(in: .whitespaces).isEmpty
        return HStack(spacing: 10) {
            TextField(T("shopping.add"), text: $newItem, prompt: Text(T("shopping.add")).foregroundColor(Kitchen.placeholder))
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(add)
            Button(action: add) {
                // Lauf 24 (AI11): derselbe Plus-Knopf wie bei den Vorschlägen (`ShoppingPlus`), statt gefülltem Kreis.
                ShoppingPlus(active: !empty)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("shopping.addButton"))
        }
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .frame(minHeight: 52)
        .kitchenCard()
    }

    /// Leere Fläche unten: Zeichnung und Satz, wie Fehlendes auf die Liste kommt.
    private var emptyHint: some View {
        HStack(alignment: .center, spacing: 14) {
            HStack(spacing: -10) {
                Image("warm_tomato").resizable().scaledToFit().frame(width: 40, height: 40)
                Image("warm_bread").resizable().scaledToFit().frame(width: 40, height: 40)
                Image("warm_lemon").resizable().scaledToFit().frame(width: 40, height: 40)
            }
            .accessibilityHidden(true)
            Text(items.isEmpty ? T("shopping.empty") : T("shopping.hint"))
                .font(.footnote)
                .foregroundStyle(Kitchen.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.pictureGround.opacity(0.6), in: RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
        .padding(.top, 4)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Kitchen.secondary)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 6)
    }

    /// Lauf 18 (V10): Karte „Schon im Kühlschrank“: Zutaten der gemerkten Rezepte, die da sind, als kleine Kapseln.
    /// Lauf 19 (X20): statt kleiner grauer Kapseln dieselben Kapseln wie im Kühlschrank („Hat Zeit“: Bild, Name, Tage) in
    /// zwei Spalten, auf warmer Bildfläche. Kein neues Element: Die Liste zeigt jetzt, was zuerst verbraucht werden
    /// sollte, und füllt die Seite statt der großen Leerfläche (vorher endete der Inhalt bei y ≈ 650 von 815).
    /// Lauf 21 (AC1, AC5, AC6, AC14): weiße Karte wie auf dem Start (vorher fast grau auf grauem Grund), je Sache Bild,
    /// Name (bis zwei Zeilen, nie kleiner) und die Gruppe der Zeitleiste mit Schätzung („Heute · geschätzt“,
    /// „Morgen · geschätzt“, „Später · noch ca. 13 Tage“) statt „heute“ und „noch ca. 1 Tag“. Zwei Spalten, damit die
    /// Karte in Ruhelage über der Menüleiste endet.
    /// Lauf 22 (AD5, AD6): nur noch Überschrift, kurzer Satz und die Namen als eine Zeile („Cherrytomaten, Zucchini“),
    /// nur aus Rezepten, für die noch etwas fehlt (`ShoppingHave`). Entfernt: Bildfelder, Tage („Später · noch ca. 13
    /// Tage“) und das Zweispalten-Raster (`haveCell`). `UnbrokenText` bricht nur zwischen ganzen Wörtern.
    private func haveCard(_ items: [PantryItem]) -> some View {
        let names: [String] = items.map(\.name)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("shopping.have.title"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("shopping.have.sub"))
                .font(.footnote)
                .foregroundStyle(Kitchen.secondary)
                .fixedSize(horizontal: false, vertical: true)
            UnbrokenText(text: names.joined(separator: ", "))
                .font(.callout.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .padding(.top, 4)
        }
        .padding(ShoppingLayout.havePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kitchenCard()
        .accessibilityElement(children: .combine)
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) { content() }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .kitchenCard()
    }

    private var divider: some View {
        Rectangle().fill(Kitchen.line).frame(height: 1)
    }

    /// Zeile mit Trennlinie davor (außer der ersten). Löschen über langes Drücken und VoiceOver.
    /// Lauf 22 (AD7): Das sichtbare × rechts (Lauf 9) entfällt: Eine Zeile trägt genau ein Aktionssymbol (hier der
    /// Abhak-Kreis, bei Vorschlägen das blaue „+“). Abgehaktes räumt „Erledigte löschen“ weg.
    private func listRow(_ item: ShoppingItem, first: Bool) -> some View {
        VStack(spacing: 0) {
            if !first { divider }
            row(item)
                .padding(.vertical, 10)
                .contextMenu {
                    Button(role: .destructive) { delete(item) } label: { Label(T("shopping.delete"), systemImage: "trash") }
                }
                .accessibilityAction(named: T("shopping.delete")) { delete(item) }
        }
    }

    private func delete(_ item: ShoppingItem) {
        remove([item], text: T("undo.deleted", item.name))
    }

    /// Löschen ohne Nachfrage, dafür mit „Rückgängig“: Alles kommt mit altem Zeitpunkt zurück, also an seinen alten Platz.
    private func remove(_ gone: [ShoppingItem], text: String) {
        let backup: [KitchenBackup.Shopping] = gone.map { KitchenBackup.Shopping($0) }
        let context: ModelContext = self.context
        withAnimation { for item in gone { context.delete(item) } }
        guard context.keep() else { return }
        UndoCenter.shared.propose(text) {
            for entry in backup { context.insert(entry.model()) }
            return context.keep()
        }
    }

    /// Vorschlag: Name und „für Rezept“, rechts „+“ in Blau (Blau heißt „fehlt“).
    private func suggestionRow(_ suggestion: ShoppingSuggestions.Suggestion) -> some View {
        Button {
            context.insert(ShoppingItem(name: suggestion.name, fromRecipe: suggestion.recipe))
            if context.keep() { Haptics.tap() }
        } label: {
            HStack(spacing: 12) {
                // Lauf 22 (AD7): dieselbe Zeile wie „Noch kaufen“ (`ShoppingRowText`, Lebensmittel-Kachel); nur das
                // Aktionssymbol unterscheidet sich (blaues „+“ statt Abhak-Kreis).
                TimelinePicture(name: suggestion.name, category: Pantry.guessCategory(suggestion.name))
                ShoppingRowText(name: suggestion.name, recipe: suggestion.recipe, done: false)
                Spacer(minLength: 8)
                // Lauf 24 (AI11): ein Plus-Stil auf der Seite (vorher hellblau hier, dunkel gefüllt im Feld oben).
                ShoppingPlus(active: true)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("shopping.addButton"))
    }

    private func row(_ item: ShoppingItem) -> some View {
        Button {
            withAnimation { item.done.toggle() }
            if context.keep() { Haptics.tap() }
        } label: {
            // Lauf 22 (AD7): Lebensmittel-Kachel links wie bei den Vorschlägen, Abhak-Kreis rechts als einziges Symbol.
            HStack(spacing: 12) {
                TimelinePicture(name: item.name, category: Pantry.guessCategory(item.name))
                    .opacity(item.done ? 0.5 : 1)
                ShoppingRowText(name: item.name, recipe: item.fromRecipe, done: item.done)
                Spacer(minLength: 8)
                // Lauf 7 (E6): Abhak-Kreise in Espresso statt Blau (wirkte wie System-Blau, Blau bleibt „fehlt“).
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.done ? Kitchen.secondary : Kitchen.ink)
                    .frame(width: 32, height: 32)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(item.done ? .isSelected : [])
    }

    private func add() {
        let name = newItem.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        context.insert(ShoppingItem(name: name))
        // Nicht gesichert: Das Getippte bleibt im Feld stehen.
        guard context.keep() else { return }
        newItem = ""
        focused = true
    }
}

/// Lauf 24 (AI11): der eine Plus-Knopf der Einkaufsliste (Feld oben und Vorschläge): Plus in Tinte auf neutraler
/// Kreisfläche 32 pt; ohne Eingabe im Feld Plus in Text 2. Vorher zwei Stile (dunkel gefüllter Kreis im Feld, hellblauer
/// Kreis bei den Vorschlägen) neben dem Abhak-Kreis: drei Kontrollstile auf einer Seite.
struct ShoppingPlus: View {
    static let symbol: String = "plus"
    static let size: CGFloat = 32
    let active: Bool

    var body: some View {
        Image(systemName: Self.symbol)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(active ? Kitchen.ink : Kitchen.secondary)
            .frame(width: Self.size, height: Self.size)
            .background(Kitchen.neutralFill, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Lauf 22 (AD5, AD7): Name und „für <Rezept>“ einer Einkaufszeile, gleich für „Noch kaufen“, „Erledigt“ und
/// Vorschläge. Name wie in den Zeilen der Zeitleiste (16 halbfett), bis zwei Zeilen, nie verkleinert; einspaltig über
/// die ganze Breite, so bleibt „Cherrytomaten“ ganz.
struct ShoppingRowText: View {
    let name: String
    let recipe: String?
    let done: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(name)
                .font(.callout.weight(.semibold))
                .strikethrough(done)
                .foregroundStyle(done ? Kitchen.secondary : Kitchen.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            if let recipe {
                Text(T("shopping.for", recipe))
                    .font(.footnote)
                    .foregroundStyle(Kitchen.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: Erinnerungen

/// Schutzschicht um die Mitteilungszentrale von iOS. In der App die echte (`SystemReminderCenter`), in Tests eine
/// Attrappe: So ist auch der Zweig „Erinnerungen an und erlaubt“ prüfbar, ohne dass der Simulator Mitteilungen erlaubt.
protocol ReminderCenter {
    func isAuthorized() async -> Bool
    func pendingIDs() async -> [String]
    func add(_ request: UNNotificationRequest) async
    func remove(_ ids: [String])
    func removeDelivered()
}

struct SystemReminderCenter: ReminderCenter {
    func isAuthorized() async -> Bool { await Reminders.isAuthorized() }

    func pendingIDs() async -> [String] {
        let requests: [UNNotificationRequest] = await UNUserNotificationCenter.current().pendingNotificationRequests()
        return requests.map { $0.identifier }
    }

    func add(_ request: UNNotificationRequest) async {
        try? await UNUserNotificationCenter.current().add(request)
    }

    func remove(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    func removeDelivered() {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
}

@MainActor
enum PantryReminder {
    /// Frühere Fassung plante nur eine Erinnerung unter dieser Kennung.
    static let legacyID = "restlos.useby"
    /// Frühere Fassung: tägliche Abendfrage um 17:30, auch an Tagen mit „bald verbrauchen“ um 17:00. Wird beim
    /// Neuplanen entfernt; jetzt einzelne Abendfragen nur an Tagen ohne andere Mitteilung (`UseByPlan.eveningDates`).
    static let eveningID = "restlos.evening"

    /// Je Ding eine Erinnerung am Vortag und am Tag selbst um 17 Uhr (UseByPlan), an den übrigen Tagen die Abendfrage.
    /// Wird bei jedem Start, nach jeder Änderung am Vorrat und nach dem Kochen neu geplant.
    static func refresh(context: ModelContext) async {
        await refresh(context: context, center: SystemReminderCenter(), defaults: UserDefaults.standard, now: Date())
    }

    static func refresh(context: ModelContext, center: any ReminderCenter, defaults: UserDefaults, now: Date) async {
        let prefix: String = "\(UseByPlan.group).due."
        let planned: [String] = await center.pendingIDs()
        center.remove([legacyID, eveningID] + planned.filter { $0.hasPrefix(prefix) })
        // Lauf 5, L8: Was vorher geplant war und vorbei ist, kam an. Kam heute schon eine Mitteilung, wird nicht nachgeholt.
        // Lauf 6 (Q1): Dasselbe gilt für die Abendfrage (17:00 zugestellt, um 17:10 neu geplant: heute keine um 17:30).
        let lastSent: Date? = UseByPlan.noteDelivered(now: now, defaults: defaults)
        guard defaults.bool(forKey: RestlosKeys.reminder), await center.isAuthorized() else {
            UseByPlan.remember(planned: [], defaults: defaults)
            return
        }
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.useBy)]))) ?? []).filter(\.isOpen)
        // Nachholen höchstens einmal: Der Zeitpunkt wird gemerkt, danach zählt nur noch, was später dazukommt.
        let batches: [UseByPlan.Batch] = UseByPlan.planAndRemember(open, now: now, defaults: defaults)
        var dates: [Date] = []
        for batch in batches {
            let body = UseByPlan.body(for: batch)
            guard !body.isEmpty else { continue }
            await center.add(request(id: batch.id, title: T("rem.useby.title"), body: body, at: batch.date))
            dates.append(batch.date)
        }
        for date in UseByPlan.eveningDates(after: batches, now: now, lastSent: lastSent) {
            await center.add(request(id: UseByPlan.eveningID(date), title: "Restlos", body: T("rem.evening"), at: date))
            dates.append(date)
        }
        UseByPlan.remember(planned: dates, defaults: defaults)
    }

    private static func request(id: String, title: String, body: String, at date: Date) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.threadIdentifier = UseByPlan.group
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }

    /// Einschalten: fragt nach der Erlaubnis. Ohne Erlaubnis bleibt alles aus (nichts versprechen, was nicht kommt).
    @discardableResult
    static func enable(context: ModelContext) async -> Bool {
        guard await Reminders.requestPermission() else {
            UserDefaults.standard.set(false, forKey: RestlosKeys.reminder)
            return false
        }
        UserDefaults.standard.set(true, forKey: RestlosKeys.reminder)
        await refresh(context: context)
        return true
    }

    static func disable(context: ModelContext) async {
        UserDefaults.standard.set(false, forKey: RestlosKeys.reminder)
        await refresh(context: context)
    }

    /// Beim Start: Wurde die Erlaubnis in iOS entzogen, zeigt der Schalter „aus“ und nichts bleibt geplant.
    static func syncWithSystem(context: ModelContext) async {
        if UserDefaults.standard.bool(forKey: RestlosKeys.reminder), !(await Reminders.isAuthorized()) {
            await disable(context: context)
        } else {
            await refresh(context: context)
        }
    }

    /// Ist gerade wirklich eine Erinnerung möglich? (für Sätze wie „Restlos erinnert dich …“)
    static func isActive() async -> Bool {
        guard UserDefaults.standard.bool(forKey: RestlosKeys.reminder) else { return false }
        return await Reminders.isAuthorized()
    }

    /// „Alle Daten löschen“: geplante und schon zugestellte Mitteilungen weg.
    static func removeAll() async {
        await removeAll(center: SystemReminderCenter())
    }

    static func removeAll(center: any ReminderCenter) async {
        let planned: [String] = await center.pendingIDs()
        let own: [String] = planned.filter { $0.hasPrefix("\(UseByPlan.group).due.") }
        center.remove([eveningID, legacyID, CookingTimer.id] + own)
        center.removeDelivered()
    }
}
