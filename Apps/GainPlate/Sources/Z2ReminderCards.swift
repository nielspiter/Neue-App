import SwiftUI
import PhotoCore

/// GP-0110 (D280, Stufe 2): Die vorhandenen Erinnerungen (Essen: Mittag und Abend, Wiegen) als Karten mit Schalter und
/// Uhrzeit. Gleiche Speicherung und gleiche Planung wie Stufe 1 (`ReminderTimes`, `MealReminders`); hier ist nur die
/// Darstellung neu. Ruhige Texte: keine Schuld, keine Dringlichkeit. Schutzfall: die Wiege-Karte gibt es dort nicht
/// (wie in Stufe 1, `ProtectionGate.notifyWeigh`). Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
enum Z2ReminderCards {
    enum Kind: String, CaseIterable { case meals, weigh }

    /// Nur neue Oberfläche und Stufe 2.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Welche Karten es gibt: Essen immer, Wiegen nur, wenn der Schutz die Wiege-Erinnerung zeigt.
    static func kinds(gate: GateState) -> [Kind] {
        ProtectionGate.shows(.notifyWeigh, gate) ? [.meals, .weigh] : [.meals]
    }

    static func noteKey(_ kind: Kind) -> String { kind == .meals ? "z2.rem.meals.note" : "z2.rem.weigh.note" }

    static func titleKey(_ kind: Kind) -> String { kind == .meals ? "profile.rem.meals" : "profile.rem.weight" }

    /// Alle Textschlüssel der Karten (für Prüfungen).
    static var textKeys: [String] {
        Kind.allCases.flatMap { [titleKey($0), noteKey($0)] } + ["rem6.lunch", "rem6.dinner", "rem6.weighDay", "rem6.weighHour"]
    }
}

struct Z2ReminderCardsSection: View {
    @Environment(PlanStore.self) private var planStore
    @Binding var mealReminders: Bool
    @Binding var weightReminder: Bool
    @Binding var lunchMinutes: Int
    @Binding var dinnerMinutes: Int
    @Binding var weighDay: Int
    @Binding var weighHour: Int
    let onMealsChanged: (Bool) -> Void
    let onWeightChanged: (Bool) -> Void

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Section {
            ForEach(Z2ReminderCards.kinds(gate: GateState.current(plan: planStore.plan)), id: \.rawValue) { kind in
                card(kind)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
            }
        } footer: {
            Text(T("profile.reminders.footer") + " " + T("prot4.rem.defaults"))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func card(_ kind: Z2ReminderCards.Kind) -> some View {
        let isOn: Binding<Bool> = kind == .meals ? $mealReminders : $weightReminder
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Toggle(isOn: Binding(get: { isOn.wrappedValue }, set: { new in
                isOn.wrappedValue = new
                if kind == .meals { onMealsChanged(new) } else { onWeightChanged(new) }
            })) {
                Text(T(Z2ReminderCards.titleKey(kind)))
                    .font(.body.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: 44)
            Text(T(Z2ReminderCards.noteKey(kind)))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if isOn.wrappedValue {
                if kind == .meals {
                    timeRow("rem6.lunch", $lunchMinutes)
                    timeRow("rem6.dinner", $dinnerMinutes)
                } else {
                    Picker(T("rem6.weighDay"), selection: $weighDay) {
                        ForEach([2, 3, 4, 5, 6, 7, 1], id: \.self) { day in
                            Text(Calendar.current.weekdaySymbols[day - 1]).tag(day)
                        }
                    }
                    .frame(minHeight: 44)
                    Picker(T("rem6.weighHour"), selection: $weighHour) {
                        ForEach(5...22, id: \.self) { hour in
                            Text(ReminderTimes.date(fromMinutes: hour * 60).formatted(date: .omitted, time: .shortened)).tag(hour)
                        }
                    }
                    .frame(minHeight: 44)
                }
            }
        }
        .padding(style.spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(style.card.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private func timeRow(_ key: String, _ minutes: Binding<Int>) -> some View {
        DatePicker(T(key),
                   selection: Binding(get: { ReminderTimes.date(fromMinutes: minutes.wrappedValue) },
                                      set: { minutes.wrappedValue = ReminderTimes.minutes(from: $0) }),
                   displayedComponents: .hourAndMinute)
            .frame(minHeight: 44)
    }
}
