import SwiftUI
import PhotoCore

/// Pendel-Leiste: die nächsten Tage als durchgehendes Band in den zwei Zuhause-Farben,
/// jede Übergabe als Kerbe mit Uhrzeit darüber.
struct PendelBar: View {
    let calculator: PlanCalculator
    let start: CivilDay
    var days = 14

    private var range: DayRange { DayRange(start, start.adding(days: days - 1)) }

    var body: some View {
        let list = range.days
        let changes = Dictionary(uniqueKeysWithValues: calculator.changeovers(in: range).map { ($0.day, $0) })
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 0) {
                ForEach(list, id: \.self) { day in
                    Text(changes[day].map { Fmt.time($0.minutes) } ?? " ")
                        .font(Style.number(.caption2, weight: .bold))
                        .foregroundStyle(Style.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .fixedSize(horizontal: changes[day] != nil, vertical: false)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            HStack(spacing: 0) {
                ForEach(list, id: \.self) { day in
                    Rectangle()
                        .fill(Style.home(calculator.caretaker(on: day)))
                        .frame(height: 30)
                        .overlay(alignment: .leading) {
                            if changes[day] != nil {
                                // Kerbe: Einschnitt in das Band, darüber die Uhrzeit.
                                Rectangle().fill(Style.ink).frame(width: 3).padding(.vertical, -6)
                            }
                        }
                        .overlay {
                            if day == start {
                                Rectangle().stroke(Style.ink, lineWidth: 2)
                            }
                        }
                }
            }
            HStack(spacing: 0) {
                ForEach(list, id: \.self) { day in
                    VStack(spacing: 0) {
                        Text(Fmt.weekdayShort(day))
                            .font(Style.text(.caption2, weight: day == start ? .bold : .regular))
                        Text("\(day.day)")
                            .font(Style.number(.caption2, weight: day == start ? .bold : .regular))
                    }
                    .foregroundStyle(day == start ? Style.ink : Style.mute)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(changes: Array(changes.values)))
    }

    private func accessibilityText(changes: [Changeover]) -> String {
        let sorted = changes.sorted { $0.day < $1.day }
        guard !sorted.isEmpty else { return T("today.bar.none") }
        return sorted.map { T("today.bar.change", Fmt.dayShort($0.day), Fmt.time($0.minutes)) }.joined(separator: ", ")
    }
}

/// Anteils-Waage: links bei mir, rechts beim anderen Elternteil, der Balken teilt sich nach dem Anteil.
struct ShareScale: View {
    let share: CareShare
    let names: ParentNames

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                let total = max(share.total, 1)
                let left = proxy.size.width * CGFloat(share.me) / CGFloat(total)
                ZStack(alignment: .topLeading) {
                    HStack(spacing: 0) {
                        Rectangle().fill(Style.homeA).frame(width: left)
                        Rectangle().fill(Style.homeB)
                    }
                    .frame(height: 10)
                    // Drehpunkt der Waage in der Mitte.
                    Triangle()
                        .fill(Style.ink)
                        .frame(width: 14, height: 10)
                        .offset(x: proxy.size.width / 2 - 7, y: 12)
                }
            }
            .frame(height: 24)
            HStack(alignment: .firstTextBaseline) {
                side(.me, alignment: .leading)
                Spacer(minLength: 8)
                side(.other, alignment: .trailing)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("scale.a11y", names(.me), "\(share.me)", "\(share.percentMe)",
                              names(.other), "\(share.other)", "\(share.percentOther)"))
    }

    private func side(_ role: ParentRole, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text("\(share.percent(role)) %")
                .font(Style.number(.title3))
                .foregroundStyle(Style.home(role))
            Text(T("scale.days", T("at.\(role.rawValue)", names(role)), "\(share.days(role))"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
                .multilineTextAlignment(alignment == .leading ? .leading : .trailing)
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Hinweis auf Plus mit Knopf zur Bezahlseite (ehrlich: was fehlt, kostet was, sonst bleibt alles gratis).
struct PlusLock: View {
    @Environment(CoreServices.self) private var core
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            FieldLabel(Brand.plusName)
            Text(title).font(Style.head(.title3)).foregroundStyle(Style.ink)
            Text(message).font(Style.text(.body)).foregroundStyle(Style.mute)
            Button(T("plus.open")) { core.isPaywallPresented = true }
                .buttonStyle(BlockButtonStyle())
        }
        .ticket()
    }
}

/// Eingabe einer Uhrzeit als Minuten nach Mitternacht.
struct MinutesPicker: View {
    let title: String
    @Binding var minutes: Int

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { CivilDay(2000, 1, 1).date(minutes: minutes) },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            }
        ), displayedComponents: .hourAndMinute)
    }
}

/// Eingabe eines Tages.
struct DayPicker: View {
    let title: String
    @Binding var day: CivilDay

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { day.date(minutes: 12 * 60) },
            set: { day = CivilDay($0) }
        ), displayedComponents: .date)
    }
}

/// Schalter „ich / der andere Elternteil“.
struct ParentPicker: View {
    @Environment(DataStore.self) private var store
    let title: String
    @Binding var role: ParentRole

    var body: some View {
        Picker(title, selection: $role) {
            ForEach(ParentRole.allCases, id: \.self) { role in
                Text(store.name(role)).tag(role)
            }
        }
    }
}
