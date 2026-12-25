import SwiftUI
import PhotoCore

/// Filter der Woche: wen, Alter, Absicht, Stadtteil (eine Auswahlzeile für alle Stadtteile). Jede Änderung wirkt sofort; der Knopf nennt die Zahl der Treffer.
struct FilterView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss

    private var city: City { Cities.city(dating.me.cityID) }

    var body: some View {
        let filter = dating.filter
        let hits = dating.weekPlans(now: nav.now, cityID: city.id).count
        VStack(spacing: 0) {
            SheetTop { dismiss() }.padding(.top, 8)
            FootPage {
                Txt(T("filter.title"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
                seekingSection(filter)
                ageSection(filter)
                intentSection(filter)
                districtSection(filter)
            } foot: {
                Pill(P("filter.show", hits)) { dismiss() }
                if filter != PlanFilter() {
                    Pill(T("filter.reset"), .second) { change { $0 = PlanFilter() } }
                }
            }
        }
        .paperBackground()
    }

    private func change(_ edit: (inout PlanFilter) -> Void) {
        var filter = dating.filter
        edit(&filter)
        dating.setFilter(filter)
        Haptics.tick()
    }

    private func seekingSection(_ filter: PlanFilter) -> some View {
        section(T("q.seeking.title")) {
            ChipRow {
                ForEach(Seeking.allCases) { value in
                    Chip(title: T(value.titleKey), selected: filter.seeking == value) { change { $0.seeking = value } }
                }
            }
        }
    }

    private func ageSection(_ filter: PlanFilter) -> some View {
        section(T("filter.age")) {
            SideBySide {
                agePicker(T("filter.age.from"), value: filter.minAge, range: PlanFilter.ages.lowerBound...filter.maxAge) { age in
                    change { $0.minAge = age }
                }
                agePicker(T("filter.age.to"), value: filter.maxAge, range: filter.minAge...PlanFilter.ages.upperBound) { age in
                    change { $0.maxAge = age }
                }
            }
        }
    }

    private func intentSection(_ filter: PlanFilter) -> some View {
        section(T("me.intent")) {
            ChipRow {
                Chip(title: T("filter.any"), selected: filter.intent == nil) { change { $0.intent = nil } }
                ForEach(Intent.allCases) { value in
                    Chip(title: T(value.titleKey), selected: filter.intent == value) { change { $0.intent = value } }
                }
            }
        }
    }

    private func districtSection(_ filter: PlanFilter) -> some View {
        let chosen = filter.districts(in: city.id)
        let shown = chosen.isEmpty ? T("filter.any") : chosen.joined(separator: ", ")
        return section(T("propose.district.kicker", city.name)) {
            Menu {
                Toggle(T("filter.any"), isOn: Binding(get: { chosen.isEmpty }, set: { _ in
                    change { f in f.districts.removeAll { city.districts.contains($0) } }
                }))
                Divider()
                ForEach(city.districts, id: \.self) { name in
                    Toggle(name, isOn: Binding(get: { filter.districts.contains(name) }, set: { _ in toggle(name) }))
                }
            } label: {
                ChipLabel(title: shown, symbol: "chevron.up.chevron.down", wide: true)
            }
            // Mehrere Stadtteile nacheinander antippen, ohne dass sich die Liste jedes Mal schließt.
            .menuActionDismissBehavior(.disabled)
            .buttonStyle(.plain)
            .accessibilityLabel(T("propose.district.kicker", city.name) + ": " + shown)
            .accessibilityIdentifier("districtMenu")
        }
    }

    private func toggle(_ district: String) {
        change { f in
            if f.districts.contains(district) { f.districts.removeAll { $0 == district } } else { f.districts.append(district) }
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading(title)
            content()
        }
        .padding(.top, 28)
    }

    private func agePicker(_ title: String, value: Int, range: ClosedRange<Int>, set: @escaping (Int) -> Void) -> some View {
        let shown = value == PlanFilter.ages.upperBound ? "\(value)+" : "\(value)"
        return Menu {
            Picker(title, selection: Binding(get: { value }, set: set)) {
                ForEach(Array(range), id: \.self) { age in
                    Text(age == PlanFilter.ages.upperBound ? "\(age)+" : "\(age)").tag(age)
                }
            }
        } label: {
            ChipLabel(title: title + " " + shown, symbol: "chevron.up.chevron.down", wide: true)
        }
        .buttonStyle(.plain)
    }
}
