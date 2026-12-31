import SwiftUI
import PhotoCore

enum TimeUp {
    /// Verschwindet die Zone mit dieser Aufgabe aus dem Foto? Nur, wenn dort nichts anderes offen und ihre Lage bekannt ist.
    static func vanishes(_ task: PlanTask, zones: [Zone], tasks: [PlanTask], struck: [String] = []) -> Bool {
        guard ZoneLayout.of(zones) != .whole else { return false }
        let after: [PlanTask] = tasks.map { own in
            var own = own
            if own.id == task.id { own.isDone = true }
            return own
        }
        return Tally.goneZones(zones: zones, tasks: after, struck: struck).contains(task.zone)
    }
}

/// Neue Gestaltung (`LookVariant.bold`), wenn die Uhr abgelaufen ist: Du darfst aufhören. Über jedem der beiden Knöpfe steht,
/// was danach geschieht.
struct TimeUpPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let space: Space
    let task: PlanTask
    /// So viele Schritte sind abgehakt.
    let checked: Int

    var body: some View {
        let isGone = TimeUp.vanishes(task, zones: space.zones, tasks: space.tasks, struck: space.struckZones)
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                PageTitle(text: T("timer.rem"), size: 38, tallest: 48).padding(.bottom, 14)
                SectionTitle(task.title)
                if task.steps.count > 1 {
                    Text(T("timeup.steps", checked, task.steps.count)).font(.body).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let care = task.care {
                    Text(care.note).font(.body).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
            }
            .padding(.horizontal, Style.gutter)
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 16) {
                    answer("timer.notyet", "timeup.stays")
                    answer("timer.finish", isGone ? "timeup.gone" : "timeup.done")
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 20)
            } else {
                pictures(isGone).padding(.top, 18)
                HStack(alignment: .top, spacing: 10) {
                    caption("timer.notyet", "timeup.stays")
                    caption("timer.finish", isGone ? "timeup.gone" : "timeup.done")
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 12)
            }
        }
        .padding(.top, 4)
        .padding(.bottom, 28)
    }

    /// Die Worte des Knopfs stehen gleich darunter; vorgelesen gehören sie zum Satz.
    private func caption(_ title: String, _ text: String) -> some View {
        Text(T(text)).font(.body).foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(T(title) + ": " + T(text))
    }

    private func answer(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T(title)).font(.body.weight(.semibold))
            Text(T(text)).font(.body)
        }
        .foregroundStyle(Style.ink)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Links die Zone, wie sie ist, rechts, wie sie nach „Geschafft“ verblasst.
    @ViewBuilder private func pictures(_ isGone: Bool) -> some View {
        if let image = PhotoStore.image(space.beforePhoto) {
            HStack(spacing: 2) {
                picture(image)
                picture(image)
                    .overlay {
                        if isGone { Style.page.opacity(0.82) }
                    }
                    .overlay {
                        if isGone {
                            FreeCaption(name: task.zone, showsFree: false)
                                .foregroundStyle(Style.ink)
                                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                                .padding(.horizontal, 12)
                        } else {
                            DoneMark(size: 32).padding(3).background(Style.page, in: Circle())
                        }
                    }
            }
            .accessibilityHidden(true)
        }
    }

    private func picture(_ image: UIImage) -> some View {
        let box = space.zones.first { $0.name == task.zone }?.box
        let veils: [Zone] = space.goneAreas.filter { $0.name != task.zone }.map(\.closed)
        return PhotoTile(share: 0.4) { size in
            FocusPhoto(image: image, box: box, veils: veils, tidy: space.tidy(showing: task.zone), height: size.height)
        }
    }
}
