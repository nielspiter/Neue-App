import SwiftUI
import SwiftData
import PhotoCore

/// GP-0096 (D266): Blatt „Auf anderen Tag kopieren“ im Eintrag-Detail (nur Stufe 2, Knopf in `MealDetailView`).
/// Ein oder mehrere Tage wählen, Uhrzeit bleibt wie im Original. Nach „Kopieren“ steht „Rückgängig“ in der einen Leiste.
struct Z2CopyToDaySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let meal: Meal
    @State private var days: Set<DateComponents> = []
    @State private var dayAsk = DayAsk()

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
                    Label(meal.name, systemImage: "doc.on.doc")
                        .fixedSize(horizontal: false, vertical: true)
                } footer: {
                    Text(T("z2.copy.purpose"))
                }
                Section {
                    // Video 10 (Koordination 10.12., Frage 13): nur heute und frühere Tage. Künftige Tage würden eine vorgeplante
                    // Mahlzeit anlegen, die die neue Oberfläche nirgends zeigt.
                    MultiDatePicker(T("z2.copy.days"), selection: $days, in: Date.distantPast..<Z2EntryCopy.endOfToday())
                } header: {
                    Text(T("z2.copy.days"))
                } footer: {
                    if futureCount > 0 { Text(T("plan3.paste.futureHint")) }
                }
            }
            .navigationTitle(T("z2.copy.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                        .frame(minHeight: 44)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("z2.copy.confirm")) {
                        let days: [Date] = chosenDays
                        dayAsk.ask(days: days, in: context) { resolution in
                            Z2EntryCopy.copy(meal, onto: days, resolution: resolution, in: context)
                            dismiss()
                        }
                    }
                    .frame(minHeight: 44)
                    .disabled(chosenDays.isEmpty)
                }
            }
            .dayAsk(dayAsk)
        }
    }
}
