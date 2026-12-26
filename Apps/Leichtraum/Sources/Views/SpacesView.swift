import SwiftUI
import SwiftData
import PhotoCore

/// Ziele in „Räume“.
enum SpacesRoute: Hashable {
    case space(Space)
    case item(Space, String)
}

/// Alle Räume als Fotos (geschaffte Zonen fehlen darin) und was mit den Dingen noch zu tun ist.
struct SpacesView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    let onScan: () -> Void
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void
    @State private var path: [SpacesRoute] = []
    @State private var showsAll = false
    @State private var shotIsOpen = false

    private struct Waiting: Identifiable {
        let space: Space
        let item: PlanItem
        var id: String { "\(space.persistentModelID.hashValue)|\(item.id)" }
    }

    /// Zuerst, was noch zu entscheiden ist, dann, was noch weggebracht wird.
    private var waiting: [Waiting] {
        let all = spaces.flatMap { space in space.items.map { Waiting(space: space, item: $0) } }
        return all.filter { $0.item.decision == nil } + all.filter { $0.item.isWaiting }
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if spaces.isEmpty { empty } else { list }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SpacesRoute.self) { route in
                switch route {
                case .space(let space): SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter)
                case .item(let space, let id): DecisionView(space: space, startID: id)
                }
            }
        }
        .task { await openShot() }
    }

    private var list: some View {
        let single = typeSize.isAccessibilitySize || spaces.count == 1
        let columns = Array(repeating: GridItem(.flexible(), spacing: 2, alignment: .top), count: single ? 1 : 2)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("tab.spaces")).padding(.horizontal, Style.gutter).padding(.top, 8)
                LazyVGrid(columns: columns, alignment: .leading, spacing: 24) {
                    ForEach(Array(spaces.enumerated()), id: \.element.persistentModelID) { index, space in
                        let inset: CGFloat = single || index % 2 == 0 ? Style.gutter : 12
                        NavigationLink(value: SpacesRoute.space(space)) { tile(space, inset) }.buttonStyle(.plain)
                    }
                }
                .padding(.top, 20)
                waitingList
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T(typeSize.isAccessibilitySize ? "home.camera.short" : "spaces.new"), action: onScan).buttonStyle(.yellow) }
    }

    private func tile(_ space: Space, _ inset: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if space.isFinished, let image = PhotoStore.image(space.afterPhoto) {
                PhotoSlice(image: image).accessibilityHidden(true)
            } else {
                ZonePhoto(name: space.name, kind: space.kind, image: PhotoStore.image(space.beforePhoto), zones: space.flatZones,
                          gone: space.goneZones, keepsPlace: true, labelInset: inset, places: space.zones)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(space.name).font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                Text(SpaceText.state(space)).font(.subheadline).foregroundStyle(Style.mute)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, inset)
            .padding(.trailing, 8)
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder private var waitingList: some View {
        let all = waiting
        if !all.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("spaces.open")).padding(.bottom, 4)
                let shown = showsAll ? all : Array(all.prefix(6))
                ForEach(shown) { entry in
                    if entry.id != shown.first?.id { Hairline() }
                    NavigationLink(value: SpacesRoute.item(entry.space, entry.item.id)) {
                        HStack(spacing: 12) {
                            if !typeSize.isAccessibilitySize { ItemPicture(item: entry.item, space: entry.space, side: 48) }
                            ItemLine(item: entry.item, spaceName: entry.space.name)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                if shown.count < all.count {
                    Hairline()
                    Button { withAnimation { showsAll = true } } label: { ValueRow(title: T("spaces.open.all", all.count), symbol: "chevron.down") }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 32)
        }
    }

    private var empty: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PageTitle(text: T("spaces.empty.title")).padding(.horizontal, Style.gutter).padding(.top, 8)
                Text(T("spaces.empty.body")).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                if let plan = Demo.plan("DemoPlan") { preview(plan).padding(.top, 10) }
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T("scan.title"), action: onScan).buttonStyle(.yellow) }
    }

    /// Blasse Fächer an der Stelle des Fotos: So teilt die App einen Raum auf, mit der Zeit je Fach aus dem Beispiel-Plan.
    private func preview(_ plan: DeclutterPlan) -> some View {
        let zones = plan.zones.map(\.flat).sorted { ($0.box?.top ?? 0) < ($1.box?.top ?? 0) }
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("example") + ": " + plan.space.name).font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, 6)
            ForEach(zones, id: \.name) { zone in
                let own = plan.tasks.filter { $0.zone == zone.name }
                let least: Int = own.reduce(0) { $0 + $1.minutesMin }
                let most: Int = own.reduce(0) { $0 + $1.minutesMax }
                let height: CGFloat = max(56, CGFloat(zone.box?.height ?? 0.3) * 300)
                PaleShelf(name: zone.name, value: T("time.range", least, most), height: height)
            }
        }
    }

    /// Nur für Bildschirmfotos: `-shotSpace open|done` öffnet einen Raum, `-shotItem YES` das erste offene Ding.
    @MainActor private func openShot() async {
        #if DEBUG
        let defaults = UserDefaults.standard
        let which = defaults.string(forKey: "shotSpace"), item = defaults.bool(forKey: "shotItem")
        guard !shotIsOpen, which != nil || item else { return }
        shotIsOpen = true
        try? await Task.sleep(for: .milliseconds(500))
        if item, let first = waiting.first {
            path = [.item(first.space, first.item.id)]
        } else if let which, let space = spaces.first(where: { $0.isFinished == (which == "done") }) {
            path = [.space(space)]
        }
        #endif
    }
}

enum SpaceText {
    /// „noch 10 Minuten“, „geschafft am 3. Jan.“ oder „bereit fürs Nachher-Foto“.
    static func state(_ space: Space) -> String {
        if let date = space.finishedAt { return T("spaces.done", date.formatted(.dateTime.day().month(.abbreviated))) }
        switch space.minutesLeft {
        case 0: return T("spaces.ready")
        case 1: return T("spaces.left.one")
        default: return T("spaces.left", space.minutesLeft)
        }
    }

    static func title(_ space: Space) -> String {
        if space.isFinished { return T("space.title.done") }
        switch space.minutesLeft {
        case 0: return T("space.title.ready")
        case 1: return T("space.title.left.one")
        default: return T("space.title.left", space.minutesLeft)
        }
    }
}
