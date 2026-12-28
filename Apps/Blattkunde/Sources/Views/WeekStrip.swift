import SwiftUI
import PhotoCore

/// Wochenstreifen unter der Fotowand: je Gartenpflanze eine Zeile, Montag bis Sonntag. Punkt = gegossen, Tropfen = gießen, Blatt = düngen;
/// der heutige Tag steht auf einer ruhigen Säule. Farben wie überall: Blau = Wasser, Jade = Blatt.
struct WeekStrip: View {
    let plants: [Specimen]
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    static let dayWidth: CGFloat = 26

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("week.title")).padding(.bottom, 8)
            header
            ForEach(plants) { plant in
                NavigationLink { SpecimenDetailView(specimen: plant) } label: { row(plant) }
                    .buttonStyle(.plain)
                HairLine()
            }
            legend.padding(.top, 12)
        }
    }

    private var days: [Date] { Watering.weekDays(now: today) }
    private func isToday(_ day: Date) -> Bool { Calendar.current.isDate(day, inSameDayAs: today) }

    private var header: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            ForEach(days, id: \.self) { day in
                Text(day.formatted(.dateTime.weekday(.narrow).locale(PlantLanguage.locale)))
                    .font(HerbFont.scaled(13, weight: isToday(day) ? .semibold : .regular))
                    .foregroundStyle(isToday(day) ? Herb.ink : Herb.mute)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .frame(width: Self.dayWidth, height: 28)
                    .background(isToday(day) ? Herb.card : Color.clear)
            }
        }
        .accessibilityHidden(true)
    }

    private func row(_ plant: Specimen) -> some View {
        let marks = Watering.weekMarks(for: plant, now: today)
        let name = Text(plant.displayName)
            .font(HerbFont.scaled(17))
            .foregroundStyle(Herb.ink)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.leading)
        return Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    name
                    HStack(spacing: 0) { Spacer(minLength: 0); dots(marks) }
                }
                .padding(.vertical, 10)
            } else {
                HStack(spacing: 8) {
                    name
                    Spacer(minLength: 0)
                    dots(marks)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spoken(name: plant.displayName, marks: marks, days: days))
        .accessibilityAddTraits(.isButton)
    }

    private func dots(_ marks: [Watering.DayMark]) -> some View {
        HStack(spacing: 0) {
            ForEach(marks.indices, id: \.self) { index in
                DayMarkView(mark: marks[index])
                    .frame(width: Self.dayWidth, height: 48)
                    .background(isToday(days[index]) ? Herb.card : Color.clear)
            }
        }
    }

    /// „Farn. gegossen: Montag. gießen: Donnerstag, Sonntag.“
    static func spoken(name: String, marks: [Watering.DayMark], days: [Date]) -> String {
        func line(_ key: String, _ isOn: (Watering.DayMark) -> Bool) -> String? {
            let names = zip(marks, days).filter { isOn($0.0) }.map { $0.1.formatted(.dateTime.weekday(.wide).locale(PlantLanguage.locale)) }
            return names.isEmpty ? nil : T(key) + ": " + names.joined(separator: ", ")
        }
        return ([name] + [line("week.legend.watered") { $0.watered }, line("week.legend.due") { $0.waterDue },
                          line("week.legend.fertilize") { $0.fertilizeDue }].compactMap { $0 }).joined(separator: ". ")
    }

    private var legend: some View {
        Adaptive(spacing: 16) {
            entry(T("week.legend.watered")) { Circle().fill(Herb.water).frame(width: 7, height: 7) }
            entry(T("week.legend.due")) { Image(systemName: "drop.fill").foregroundStyle(Herb.water) }
            entry(T("week.legend.fertilize")) { Image(systemName: "leaf.fill").foregroundStyle(Herb.jade) }
        }
        .font(HerbFont.scaled(13))
        .foregroundStyle(Herb.mute)
        .accessibilityHidden(true)
    }

    private func entry(_ text: String, @ViewBuilder icon: () -> some View) -> some View {
        HStack(spacing: 5) {
            icon()
            Text(text).lineLimit(1).minimumScaleFactor(0.8)
        }
    }
}

/// Ein Tag im Streifen. Fallen Gießen und Düngen zusammen, stehen beide übereinander.
struct DayMarkView: View {
    let mark: Watering.DayMark

    var body: some View {
        VStack(spacing: 3) {
            if mark.waterDue {
                Image(systemName: "drop.fill").font(.system(size: 15)).foregroundStyle(Herb.water)
            } else if mark.watered {
                Circle().fill(Herb.water).frame(width: 7, height: 7)
            }
            if mark.fertilizeDue {
                Image(systemName: "leaf.fill").font(.system(size: 11)).foregroundStyle(Herb.jade)
            }
        }
    }
}
