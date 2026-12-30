import SwiftUI
import SwiftData
import PhotoCore

/// GP-0373: auf „Heute“ in einer Sekunde eintragen: was die Person um diese Zeit oft isst, steht mit einem Plus gleich unter
/// dem Teller; darunter der Weg zu allem anderen. Dieselbe Auswahl (`Z2OftenNow`) und dieselbe Buchung mit Rückfrage wie im
/// Blatt „Eintragen“. Erfindet nichts: ohne Gewohnheit steht hier nur der Knopf.
enum Z2TodayQuickRule {
    /// So viele der jüngsten Einträge zählen (die Liste ist nach Datum absteigend sortiert).
    static let window = 240

    /// Stelle der einen Mahlzeit, die vorgeschlagen wird: oft um diese Zeit und heute weder eingetragen noch geplant.
    static func pick(names: [String], dates: [Date], isSummary: [Bool], todayNames: [String], isToday: Bool,
                     now: Date = .now, calendar: Calendar = .app) -> Int? {
        guard isToday else { return nil }
        let result: Z2OftenNow.Result = Z2OftenNow.pick(names: names, dates: dates, skip: isSummary, now: now, calendar: calendar)
        guard result.isOften else { return nil }
        let eaten: Set<String> = Set(todayNames.map { Z2MealsTab.key($0) })
        return result.indices.first { !eaten.contains(Z2MealsTab.key(names[$0])) }
    }
}

struct Z2TodayQuick: View {
    /// Alle Einträge, neueste zuerst.
    let meals: [Meal]
    let dayMeals: [Meal]
    /// GP-0388: Was darüber als geplant steht, nicht darunter noch einmal vorschlagen.
    var plannedNames: [String] = []
    let isToday: Bool
    let showsNumbers: Bool
    /// Im Schutzfall nie etwas zu essen vorschlagen (G-14): dann nur der Knopf.
    let allowsSuggestion: Bool
    let action: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var conflict: BookingConflict?
    @State private var waiting: Meal?
    @State private var adjustSum: SheetDay?
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var suggestion: Meal? {
        guard allowsSuggestion else { return nil }
        let recent: [Meal] = Array(meals.prefix(Z2TodayQuickRule.window))
        let index: Int? = Z2TodayQuickRule.pick(names: recent.map(\.name), dates: recent.map(\.date),
                                                isSummary: recent.map(\.isDaySummary), todayNames: dayMeals.map(\.name) + plannedNames,
                                                isToday: isToday)
        return index.map { recent[$0] }
    }

    var body: some View {
        Group {
            if let meal = suggestion {
                VStack(spacing: 0) {
                    again(meal)
                    Divider()
                    Button(action: action) {
                        Text(T("gp373.today.other"))
                            .font(.body.weight(.semibold))
                            .foregroundColor(style.accentTint.color)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                }
                .padding(.horizontal, style.spacing.m)
                .background(style.card.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
            } else {
                Button(action: action) {
                    Label(T("gp294.add"), systemImage: "plus")
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
        }
        .bookingConflictDialog($conflict, onBook: { resolution in
            guard let meal = waiting else { return }
            waiting = nil
            book(meal, resolution: resolution)
        }, onAdjustSum: { day in
            waiting = nil
            adjustSum = SheetDay(day: day)
        })
        .sheet(item: $adjustSum) { target in
            DaySummarySheet(day: target.day)
        }
    }

    private func again(_ meal: Meal) -> some View {
        HStack(spacing: style.spacing.s) {
            Z2XxlStack(spacing: style.spacing.s) {
                Z2FoodImage(data: meal.photo, name: meal.name, side: typeSize.isAccessibilitySize ? 92 : 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("gp370.entry.often"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Z2WholeWords.text(meal.name)
                        .font(.body.weight(.medium))
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    if showsNumbers {
                        Text(meal.kcalText)
                            .font(.footnote)
                            .monospacedDigit()
                            .foregroundColor(style.secondaryText.color)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            Button { logAgain(meal) } label: {
                Image(systemName: "plus")
                    .font(.title3.weight(.medium))
                    .foregroundColor(style.accentTint.color)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("gp294.logAgain.a11y", meal.name))
        }
        .padding(.vertical, style.spacing.s)
    }

    /// Wie im Blatt „Eintragen“: gleicher Doppeltipp-Schutz und gleiche Rückfrage bei Tagessumme oder „nichts gegessen“.
    private func logAgain(_ meal: Meal) {
        let target: BookingDraft = Z2EntryDay.draft(day: nil)
        let copy: Meal = meal.repeated(at: target.date)
        guard BookingGuard.shared.claimTap(copy.bookingTapKey) else { return }
        let kind: DayConflict = DayConflict.check(dayMeals: meals.on(target.day))
        guard kind == .none else {
            waiting = copy
            conflict = BookingConflict(kind: kind, day: target.day)
            return
        }
        book(copy, resolution: .none)
    }

    private func book(_ copy: Meal, resolution: Booking.Resolution) {
        let target: BookingDraft = Z2EntryDay.draft(day: nil)
        guard !Booking.commit([copy], day: target.day, slotID: target.slotID, date: target.date, resolution: resolution,
                              context: context).isEmpty else { return }
        Haptics.success()
    }
}
