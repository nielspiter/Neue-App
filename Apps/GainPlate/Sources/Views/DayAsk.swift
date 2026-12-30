import SwiftUI
import SwiftData
import PhotoCore

/// Die eine Rückfrage für alle Wege, auf denen etwas auf einen Tag kommt, ohne durch das Blatt „Eintragen“ zu gehen:
/// „Nochmal“, „Heute wieder“, „Gegessen“ beim Plan, Einfügen, Kopieren und Verschieben. Eine Ansicht hält `DayAsk` als
/// Zustand und hängt `.dayAsk(...)` an ihren Inhalt; gefragt wird mit denselben Worten wie beim normalen Eintragen.
@MainActor
@Observable
final class DayAsk {
    var conflict: BookingConflict?
    var adjustSum: SheetDay?
    @ObservationIgnored private var perform: (@MainActor (Booking.Resolution) -> Void)?

    /// Führt `perform` sofort aus, wenn alle Tage frei sind, sonst erst nach der Antwort. Bei `.none` lässt der Weg Tage mit
    /// Summe aus. `afterSheet`: Der Weg kommt aus einem Blatt, das gerade schließt; die Frage wartet, bis es zu ist.
    func ask(days: [Date], in context: ModelContext, afterSheet: Bool = false,
             perform: @escaping @MainActor (Booking.Resolution) -> Void) {
        var sums: [Date] = []
        var nothing: [Date] = []
        for day in days {
            switch DayConflict.find(on: day, in: context) {
            case .daySummary: sums.append(day)
            case .nothingEaten: nothing.append(day)
            case .none: break
            }
        }
        let found: BookingConflict
        if let first = sums.first {
            found = BookingConflict(kind: .daySummary, day: first, count: sums.count, others: days.count - sums.count)
        } else if let first = nothing.first {
            found = BookingConflict(kind: .nothingEaten, day: first)
        } else {
            self.perform = nil
            perform(.none)
            return
        }
        self.perform = perform
        guard afterSheet else {
            conflict = found
            return
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            self.conflict = found
        }
    }

    /// Einen fertigen Eintrag buchen: Doppeltipp-Schutz, Rückfrage, dann `Booking.commit` mit einem „Rückgängig“ für alles.
    func log(_ meal: Meal, planItemID: UUID? = nil, planDay: Date? = nil, registerUndo: Bool = true, afterSheet: Bool = false,
             in context: ModelContext, done: @escaping @MainActor (Booking.Resolution) -> Void = { _ in }) {
        guard BookingGuard.shared.claimTap(meal.bookingTapKey) else { return }
        let slots: [MealSlotDef] = MealSlots.load()
        let when: Date = meal.date
        let slotID: String = MealSlots.resolvedID(slotID: meal.slotID, date: when, in: slots)
        ask(days: [when], in: context, afterSheet: afterSheet) { resolution in
            let undo: Bool = registerUndo || resolution == .replaceSummary
            let booked: [Meal] = Booking.commit([meal], day: when, slotID: slotID, date: when, planItemID: planItemID,
                                                planDay: planDay, resolution: resolution, context: context, slots: slots,
                                                registerUndo: undo)
            guard !booked.isEmpty else { return }
            // Die Leiste „Eingetragen“ bringt in Stufe 2 schon ihr eigenes Tippgefühl mit.
            if !undo || !UndoBar.isActive() { Haptics.success() }
            done(resolution)
        }
    }

    /// Einen Eintrag auf einen anderen Tag oder eine andere Uhrzeit legen. Innerhalb seines Tages wird nie gefragt.
    func move(_ meal: Meal, to date: Date, in context: ModelContext, done: @escaping @MainActor () -> Void = {}) {
        let sameDay: Bool = Calendar.app.isDate(date, inSameDayAs: meal.date)
        ask(days: sameDay ? [] : [date], in: context) { resolution in
            let before: Date = meal.date
            let change: DayChange = sameDay ? DayChange()
                : (DayConflict.clear(date, resolution: resolution, in: context) ?? DayChange())
            Z2Motion.change(.snappy) { meal.date = date }
            EntryService(context: context).save()
            // Wurde dafür eine Summe oder „Nichts gegessen“ aufgelöst, kommt beides mit „Rückgängig“ zurück.
            if !change.removed.isEmpty, UndoBar.isActive() {
                UndoBar.shared.show(.changed, text: T("undo.saved", meal.name), undo: { ctx in
                    if meal.modelContext != nil { meal.date = before }
                    change.restore(in: ctx)
                    EntryService(context: ctx).save()
                })
            }
            done()
        }
    }

    func answer(_ resolution: Booking.Resolution) {
        let action = perform
        perform = nil
        action?(resolution)
    }

    func adjust(_ day: Date) {
        perform = nil
        adjustSum = SheetDay(day: day)
    }
}

extension View {
    @MainActor
    func dayAsk(_ ask: DayAsk) -> some View { modifier(DayAskModifier(ask: ask)) }
}

private struct DayAskModifier: ViewModifier {
    @Bindable var ask: DayAsk

    func body(content: Content) -> some View {
        content
            .bookingConflictDialog($ask.conflict, onBook: { resolution in ask.answer(resolution) },
                                   onAdjustSum: { day in ask.adjust(day) })
            .sheet(item: $ask.adjustSum) { target in DaySummarySheet(day: target.day) }
    }
}

/// „Heute“: Ein Eintrag von Uhr oder Widget wartet, weil der Tag schon eine Summe hat oder „Nichts gegessen“ heißt.
/// Verschwindet nicht von selbst, sondern erst mit der Entscheidung.
struct HeldMealsCard: View {
    @Environment(\.modelContext) private var context
    @Query private var stored: [ReplacedMeal]
    /// Nur zum Neuzeichnen: Kommt eine Summe dazu oder fällt sie weg, ändern sich Satz und Auswahl.
    @Query(filter: #Predicate<Meal> { $0.isDaySummary }) private var sums: [Meal]
    @AppStorage(HeldMeals.storageKey) private var raw = ""
    @State private var asking = false
    @State private var adjustSum: SheetDay?
    @State private var saveFailed = false

    private var items: [ReplacedMeal] { HeldMeals.next(in: stored, raw: raw) }

    var body: some View {
        let _ = sums.count
        let waiting: [ReplacedMeal] = items
        if let first = waiting.first {
            let kind: DayConflict = DayConflict.find(on: first.date, in: context)
            card(waiting, day: first.date, kind: kind)
                .confirmationDialog(T("held.title"), isPresented: $asking, titleVisibility: .visible) {
                    choices(waiting, day: first.date, kind: kind)
                } message: {
                    Text(kind == .daySummary ? T("book4.conflict.summary.msg") : line(kind, day: first.date))
                }
                .sheet(item: $adjustSum) { target in
                    // Erst mit der gespeicherten Summe ist entschieden; „Abbrechen“ lässt den Eintrag weiter warten.
                    DaySummarySheet(day: target.day, onSaved: { HeldMeals.forget(waiting.map { $0.id.uuidString }) })
                }
                .alert(T("z2.save.failed.title"), isPresented: $saveFailed) {
                    Button(T("common.close"), role: .cancel) {}
                } message: {
                    Text(T("z2.save.failed.body"))
                }
        }
    }

    private func card(_ waiting: [ReplacedMeal], day: Date, kind: DayConflict) -> some View {
        let style: SurfaceStyle = SurfaceStyle.current
        let names: String = waiting.map(\.name).filter { !$0.isEmpty }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T("held.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                if !names.isEmpty {
                    Text(names)
                        .font(.body)
                        .foregroundColor(style.primaryText.color)
                }
                Text(line(kind, day: day))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            .fixedSize(horizontal: false, vertical: true)
            Button { asking = true } label: {
                Text(T("held.decide"))
                    .font(.body.weight(.semibold))
                    .foregroundColor(style.accentTint.color)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func line(_ kind: DayConflict, day: Date) -> String {
        let date: String = day.shown(.dateTime.day().month(.wide))
        switch kind {
        case .daySummary: return T("held.sum", date)
        case .nothingEaten: return T("held.nothing", date)
        case .none: return T("held.free", date)
        }
    }

    @ViewBuilder
    private func choices(_ waiting: [ReplacedMeal], day: Date, kind: DayConflict) -> some View {
        if kind == .daySummary {
            Button(T("book4.conflict.adjustSum")) { adjustSum = SheetDay(day: day) }
            Button(T("book4.conflict.replaceSum")) { book(waiting, .replaceSummary) }
            Button(T("held.keepSum")) { HeldMeals.forget(waiting.map { $0.id.uuidString }) }
        } else {
            Button(T("plan3.repeat.save")) { book(waiting, .none) }
            Button(T("held.drop"), role: .destructive) { HeldMeals.drop(waiting, in: context) }
        }
        Button(T("held.later"), role: .cancel) {}
    }

    private func book(_ waiting: [ReplacedMeal], _ resolution: Booking.Resolution) {
        guard HeldMeals.book(waiting, resolution: resolution, in: context) else {
            saveFailed = true
            return
        }
        if !UndoBar.isActive() { Haptics.success() }
    }
}
