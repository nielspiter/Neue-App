import SwiftUI
import PhotoCore

/// Start „Wochenblatt“ (SOLL.md V1, V2; Grundstil „Doppelpunkt“): Pläne der kommenden sieben Tage nach Tag, Uhrzeit groß
/// und leicht, Person klein; im Kopf der eigene Wochenzähler „n Bewerbungen frei diese Woche“.
struct WeekView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav

    private var now: Date { .now }
    private var plus: Bool { core.purchases.hasAccess }
    private var city: City { Cities.city(dating.me.cityID) }
    private var plans: [DatePlan] { dating.weekPlans(now: now, cityID: city.id) }

    private struct DayGroup: Identifiable {
        let day: Date
        let plans: [DatePlan]
        var id: Date { day }
    }

    private var days: [DayGroup] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: now)
        let all = plans
        return (0..<7).compactMap { offset -> DayGroup? in
            guard let day = cal.date(byAdding: .day, value: offset, to: start) else { return nil }
            let list = all.filter { cal.isDate($0.start, inSameDayAs: day) }
            return list.isEmpty ? nil : DayGroup(day: day, plans: list)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    PausedBanner()
                    if days.isEmpty {
                        empty
                    } else {
                        ForEach(days) { entry in
                            dayBlock(entry.day, entry.plans)
                        }
                    }
                    Text(T("sample.note")).font(Typo.small).foregroundStyle(Palette.sub)
                        .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                PlanDetailView(planID: id)
            }
        }
    }

    /// Kopf nach Grundstil „Doppelpunkt“: Markenzeile, großer Titel, Woche und Stadt, daneben der eigene Wochenzähler
    /// (nur ausgehende Bewerbungen; eingehende Antworten zeigt „Meine“).
    private var header: some View {
        let week = Quota.week(containing: now)
        let last = week.end.addingTimeInterval(-1)
        let left = dating.applicationsLeft(plus: plus, now: now)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                DuoDots(size: 8)
                Text(T("app.name")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Text(city.name).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .padding(.top, 8)
            Text(T("week.title")).font(Typo.head(36, .largeTitle)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 22)
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                Text(T("week.kicker", Quota.weekNumber(now), "\(week.start.dayNumber)–\(last.dayMonth)", city.name))
                    .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                Spacer(minLength: 0)
                Button {
                    if left == 0 && !plus { core.isPaywallPresented = true }
                } label: {
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text("\(left)").font(Typo.mono(34, .title)).foregroundStyle(left == 0 ? Palette.warn : Palette.accent)
                        Text(T(left == 1 ? "week.left.caption.one" : "week.left.caption")).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.sub)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: 110, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("stamp.a11y", left))
            }
            .padding(.top, 6)
        }
        .padding(.bottom, 8)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("week.empty.title", city.name)).font(Typo.head(24)).foregroundStyle(Palette.ink)
            Text(T("week.empty.body")).font(Typo.body).foregroundStyle(Palette.sub)
            Button(T("week.empty.action")) { nav.showPropose = true }.buttonStyle(.block)
        }
        .padding(.vertical, 24)
    }

    /// Tagesname unterbricht eine feine Linie; darunter die Pläne des Tages, nach Uhrzeit sortiert.
    private func dayBlock(_ day: Date, _ list: [DatePlan]) -> some View {
        let applied = list.contains { dating.myApplication(for: $0.id) != nil }
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text(day.longDay).font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.sub)
                    .lineLimit(1)
                if applied { DuoDots(size: 6) }
                Hair()
            }
            .padding(.top, 26)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.longDay)
            .accessibilityAddTraits(.isHeader)
            ForEach(list.sorted { $0.start < $1.start }) { plan in
                NavigationLink(value: plan.id) {
                    PlanRow(plan: plan)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Eine Zeile im Wochenblatt: Uhrzeit groß und leicht in fester Spalte, rechts Aktivität, Stadtteil, Person klein.
/// Kein Kasten, keine Pille: die Uhrzeit trägt die Zeile (Grundstil „Doppelpunkt“).
struct PlanRow: View {
    @Environment(ActiveDatingService.self) private var dating
    let plan: DatePlan

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(plan.start.timeText).font(Typo.mono(34, .title)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 104, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.what).font(Typo.text(19, .medium, .headline)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(plan.district) · \(Durations.text(plan.durationMinutes))")
                    .font(Typo.text(15, .regular, .subheadline))
                    .foregroundStyle(Palette.sub)
                HStack {
                    if let person = dating.person(plan.ownerID) { PersonLine(person: person) }
                    Spacer(minLength: 4)
                    if let mine = dating.myApplication(for: plan.id) {
                        Label(T(mine.status == .pending ? "plan.applied" : "plan.answered"), systemImage: "checkmark")
                            .font(Typo.text(13, .semibold, .footnote))
                            .foregroundStyle(Palette.accent)
                    }
                }
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("plan.open.hint"))
    }
}

enum Durations {
    static func text(_ minutes: Int) -> String {
        if minutes % 60 == 0 { return T("duration.hours", minutes / 60) }
        if minutes == 90 { return T("duration.ninety") }
        return T("duration.minutes", minutes)
    }
}
