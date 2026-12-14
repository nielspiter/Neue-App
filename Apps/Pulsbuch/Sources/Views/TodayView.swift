import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ nach Design-Abstimmung (Astra Runde 1/2, `entwuerfe/c2`): Messsäule mit dem letzten Wert und dem
/// eingetragenen Ziel, Zahlen beschriftet (Oben, Unten, Puls), darunter Morgens/Abends als Protokollzeilen und der eine
/// Knopf „Wert eintragen“. Keine Deutung: nur Vergleich mit dem selbst eingetragenen Ziel.
struct TodayView: View {
    let onAdd: () -> Void
    @Query(sort: \Reading.date, order: .reverse) private var readings: [Reading]
    @State private var target = TargetRange.load()
    @State private var plan = ReminderPlan.load()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    PraxisTitle(text: T("tab.today"), sub: Date.now.shown(date: .complete, time: .omitted))
                    if let last = readings.first?.value {
                        latest(last)
                        if Insights.isVeryHigh(last) { VeryHighNotice() }
                    } else {
                        emptyState
                    }
                    dayRows
                    NotADoctorLine().padding(.top, 4)
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            Button(action: onAdd) { Text(T("entry.add")) }
                .buttonStyle(ActionButtonStyle())
                .accessibilityIdentifier("today.add")
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 10)
        }
        .background(Praxis.paper)
        .onAppear {
            target = TargetRange.load()
            plan = ReminderPlan.load()
        }
    }

    private func latest(_ last: ReadingValue) -> some View {
        HStack(alignment: .top, spacing: 14) {
            MeasureColumn(systolic: last.systolic, diastolic: last.diastolic, target: target)
                .frame(height: 300)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("today.latest", last.date.shown(date: .omitted, time: .shortened)))
                    .font(Praxis.text(15, .bold, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
                valueLine(T("value.top"), "\(last.systolic)", unit: "mmHg", size: 60)
                valueLine(T("value.bottom"), "\(last.diastolic)", unit: "mmHg", size: 60)
                valueLine(T("value.pulse"), "\(last.pulse)", unit: T("unit.perMinute"), size: 34)
                Text(target.map { T("today.goal", $0.text) } ?? T("today.goal.none"))
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func valueLine(_ label: String, _ value: String, unit: String, size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label).font(Praxis.text(16, .semibold, relativeTo: .callout)).foregroundStyle(Praxis.ink)
                .frame(minWidth: 52, alignment: .leading)
            Text(value).font(Praxis.number(size, relativeTo: .largeTitle)).foregroundStyle(Praxis.ink)
                .monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
            Text(unit).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("today.empty.title")).font(Praxis.text(22, .bold, relativeTo: .title2)).foregroundStyle(Praxis.ink)
            Text(T("today.empty.message")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
        }
        .padding(.vertical, 12)
    }

    /// Morgens/Abends heute: „Eingetragen 7:12“ (nur was die App weiß) oder „Erinnerung 20:00“ bzw. „noch offen“.
    private var dayRows: some View {
        let today = readings.map(\.value).filter { Calendar.current.isDateInToday($0.date) }
        return VStack(spacing: 0) {
            Rectangle().fill(Praxis.ink).frame(height: Praxis.border)
            ForEach([Daypart.morning, Daypart.evening], id: \.self) { part in
                LedgerRow(label: part.title) {
                    Text(status(for: part, today: today))
                        .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                }
            }
        }
    }

    private func status(for part: Daypart, today: [ReadingValue]) -> String {
        if let done = today.filter({ $0.daypart == part }).max(by: { $0.date < $1.date }) {
            return T("today.done", done.date.shown(date: .omitted, time: .shortened))
        }
        let on = part == .morning ? plan.morningOn : plan.eveningOn
        guard on else { return T("today.open") }
        let hour = part == .morning ? plan.morningHour : plan.eveningHour
        let minute = part == .morning ? plan.morningMinute : plan.eveningMinute
        let time = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
        return T("today.reminderAt", time.shown(date: .omitted, time: .shortened))
    }
}
