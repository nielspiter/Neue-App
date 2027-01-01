import SwiftUI
import SwiftData
import PhotoCore

/// Ziele in „Räume“.
enum SpacesRoute: Hashable {
    case space(Space)
    case item(Space, String)

    var spaceID: PersistentIdentifier {
        switch self {
        case .space(let space), .item(let space, _): return space.persistentModelID
        }
    }

    /// Offene Seiten ohne die zu gelöschten Räumen.
    static func kept(_ path: [SpacesRoute], among ids: [PersistentIdentifier]) -> [SpacesRoute] {
        path.filter { ids.contains($0.spaceID) }
    }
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
    /// Alle Dinge der Liste stehen frei oder alle sind Kacheln.
    @State private var isFree = false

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
        .onChange(of: spaces.map(\.persistentModelID)) { _, ids in path = SpacesRoute.kept(path, among: ids) }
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

    /// Nebeneinander sind alle Bilder gleich hoch, untereinander hat jedes seine eigene Höhe.
    @ViewBuilder
    private func picture(_ space: Space, _ inset: CGFloat) -> some View {
        let after = space.isFinished ? PhotoStore.image(space.afterPhoto) : nil
        let single = typeSize.isAccessibilitySize || spaces.count == 1
        if single {
            content(space, after, inset)
        } else {
            let photo = after ?? PhotoStore.image(space.beforePhoto)
            Color.clear
                .aspectRatio(CGFloat(1 / PhotoCrop.tallest), contentMode: .fit)
                .overlay {
                    if let photo {
                        GeometryReader { geo in
                            let ratio = PhotoCrop(size: photo.size).ratio
                            let wide = TileFill.width(ratio: ratio, tile: geo.size)
                            let over = (wide - geo.size.width) / 2
                            content(space, after, inset + over)
                                .frame(width: wide)
                                .offset(x: -over)
                        }
                    } else {
                        NoPhoto(kind: space.kind)
                    }
                }
                .clipped()
        }
    }

    @ViewBuilder
    private func content(_ space: Space, _ after: UIImage?, _ inset: CGFloat) -> some View {
        if let after {
            PhotoSlice(image: after).accessibilityHidden(true)
        } else {
            ZonePhoto(name: space.name, kind: space.kind, image: PhotoStore.image(space.beforePhoto), zones: space.flatZones,
                      gone: space.goneZones, keepsPlace: true, labelInset: inset,
                      closeUps: space.tileCloseUps, places: space.zones, tidy: space.tidy())
        }
    }

    private func tile(_ space: Space, _ inset: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            picture(space, inset)
                .frame(maxWidth: .infinity)
                // Ein breites Foto ragt über die Kachel hinaus und darf keine Tipps der Nachbarkachel annehmen.
                .allowsHitTesting(false)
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
                // Der Raum steht nur dabei, wenn die Dinge aus mehreren Räumen kommen.
                let isMixed = Set(all.map(\.space.persistentModelID)).count > 1
                ForEach(shown) { entry in
                    if entry.id != shown.first?.id { Hairline() }
                    NavigationLink(value: SpacesRoute.item(entry.space, entry.item.id)) {
                        HStack(spacing: 12) {
                            if !typeSize.isAccessibilitySize { ItemPicture(item: entry.item, space: entry.space, side: 48, isFree: isFree) }
                            ItemLine(item: entry.item, spaceName: isMixed ? entry.space.name : nil)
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
            .task(id: all.map(\.id)) {
                let clean = await Cutouts.allClean(all.filter { !$0.space.isGone }.map { (item: $0.item, photo: $0.space.beforePhoto) })
                if !Task.isCancelled { isFree = clean }
            }
        }
    }

    private var empty: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PageTitle(text: T("spaces.empty.title")).padding(.horizontal, Style.gutter).padding(.top, 8)
                Text(T("spaces.empty.body")).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                FloorExample(top: 0.16, height: 0.84)
                Text(T("spaces.empty.example")).font(.subheadline).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T("scan.title"), action: onScan).buttonStyle(.yellow) }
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
        if let date = space.finishedAt { return T("spaces.done", DayText.short(date)) }
        switch space.minutesLeft {
        case 0: return T(space.tasks.isEmpty ? "spaces.notasks" : "spaces.ready")
        case 1: return T("spaces.left.one")
        default: return T("spaces.left", space.minutesLeft)
        }
    }

    static func title(_ space: Space) -> String {
        if space.isFinished { return T("space.title.done") }
        switch space.minutesLeft {
        case 0: return T(space.tasks.isEmpty ? "home.empty.title" : "space.title.ready")
        case 1: return T("space.title.left.one")
        default: return T("space.title.left", space.minutesLeft)
        }
    }
}
