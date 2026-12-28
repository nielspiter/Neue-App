import SwiftUI
import SwiftData
import PhotoCore

/// „Heute“: das Foto des Raums ohne die geschafften Zonen, die nächste Aufgabe und ein Knopf.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @AppStorage(AppRecipe.limitKey) private var storedLimit = 0

    /// Der Block liegt gerade darüber: Das Verblassen wartet, bis man es sieht.
    let isCovered: Bool
    let onScan: () -> Void
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void

    @State private var shownSpace: PersistentIdentifier?
    @State private var gone: Set<String> = []
    @State private var fading: Set<String> = []

    private var openSpaces: [Space] { spaces.filter { !$0.isFinished } }
    private var nextSpace: Space? { openSpaces.first { $0.nextTask != nil } }
    private var readyForAfter: Space? { openSpaces.first { $0.nextTask == nil } }
    private var limit: Int { storedLimit > 0 ? storedLimit : AppRecipe.sessionMinutes }

    var body: some View {
        NavigationStack {
            Group {
                if let space = nextSpace, let task = space.nextTask {
                    working(space, task)
                } else if let space = readyForAfter {
                    allDone(space)
                } else if let last = spaces.first {
                    nextCorner(last)
                } else {
                    firstPhoto
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Es gibt eine Aufgabe

    private func working(_ space: Space, _ task: PlanTask) -> some View {
        let large = typeSize.isAccessibilitySize
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if large {
                    PageTitle(text: title(space, task)).padding(.horizontal, Style.gutter).padding(.top, 8)
                } else {
                    PageHeader(title: title(space, task)) { cameraButton }
                }
                // In größter Schrift kommen Aufgabe und Knopf vor dem Foto. Der Knopf rollt mit: Fest am unteren Rand blendete er
                // den Satz unter dem Foto aus.
                if large {
                    VStack(alignment: .leading, spacing: 16) {
                        SectionTitle(task.title)
                        startButton(space, task)
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 12)
                    .padding(.bottom, 12)
                }
                NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: { picture(space) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("home.open.hint"))
                    .padding(.top, 8)
                VStack(alignment: .leading, spacing: 4) {
                    if !large { SectionTitle(task.title) }
                    if !task.why.isEmpty {
                        Text(TimeText.sentence(task.why)).font(.body).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 20)
                if large {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(space.zones.filter { space.goneZones.contains($0.name) }, id: \.name) { DoneLabel(text: $0.name) }
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 20)
                    LimitMenu { ValueRow(title: T("limit.title"), value: TimeText.limit($0), symbol: "chevron.down") }
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 20)
                    Button(action: onScan) { Label(T("home.camera.short"), systemImage: "camera") }
                        .buttonStyle(.soft)
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 24)
                }
                if let ready = readyForAfter {
                    Button { onAfter(ready) } label: { ValueRow(title: T("home.after.row", ready.name), symbol: "camera") }
                        .buttonStyle(.plain)
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 12)
                }
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea(isShown: !large) {
            HStack(spacing: 10) {
                // Die Uhr öffnet die Wahl des Limits; die einzige Zeitangabe der Seite bleibt die auf dem Knopf.
                LimitMenu { _ in limitFace }
                startButton(space, task)
            }
        }
        .task(id: Progress(space: space.persistentModelID, gone: space.goneZones, isCovered: isCovered)) { await settle(space) }
    }

    private func startButton(_ space: Space, _ task: PlanTask) -> some View {
        let minutes = min(task.timerMinutes, limit)
        return Button { onStart(space) } label: {
            Text(typeSize.isAccessibilitySize ? T("home.start.short", minutes) : startText(minutes))
        }
        .buttonStyle(.yellow)
    }

    /// „Nur noch: Stuhl“, bei mehreren offenen Zonen „Jetzt: Boden“.
    private func title(_ space: Space, _ task: PlanTask) -> String {
        let zone = task.zone.isEmpty ? space.name : task.zone
        let openZones = Set(space.tasks.filter { !$0.isDone }.map(\.zone))
        return openZones.count == 1 && space.tasks.contains { $0.isDone } ? T("home.left.one", zone) : T("home.now", zone)
    }

    private func picture(_ space: Space) -> some View {
        let isKnown = shownSpace == space.persistentModelID
        return ZonePhoto(name: space.name, kind: space.kind, image: PhotoStore.image(space.beforePhoto), zones: space.flatZones,
                         gone: isKnown ? gone : space.goneZones, fading: isKnown ? fading : [], gap: 2,
                         closeUps: space.closeUps, places: space.zones, tidy: space.tidy())
            // Auch die leeren Flächen öffnen den Raum.
            .contentShape(Rectangle())
    }

    private struct Progress: Equatable {
        let space: PersistentIdentifier
        let gone: Set<String>
        let isCovered: Bool
    }

    /// Neu geschaffte Zonen verblassen erst, dann bleibt ein leeres Fach.
    @MainActor private func settle(_ space: Space) async {
        guard !isCovered else {
            if shownSpace == nil { shownSpace = space.persistentModelID; gone = space.goneZones }
            return
        }
        let target = space.goneZones
        let isNew = target.subtracting(gone).count > 0
        guard shownSpace == space.persistentModelID, isNew else {
            shownSpace = space.persistentModelID
            gone = target
            fading = []
            return
        }
        try? await Task.sleep(for: .milliseconds(450))
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.3)) { gone = target }
            return
        }
        withAnimation(.easeInOut(duration: 0.9)) { fading = target }
        try? await Task.sleep(for: .milliseconds(900))
        withAnimation(.easeInOut(duration: 0.5)) { gone = target }
    }

    private var limitFace: some View {
        Image(systemName: "timer")
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(Style.ink)
            .frame(width: 56, height: 56)
            .background(Style.soft, in: Circle())
            .contentShape(Circle())
    }

    private var cameraButton: some View { RoundButton(symbol: "camera", label: T("scan.title"), action: onScan) }

    // MARK: Leerstände

    /// Alle Aufgaben erledigt, das Nachher-Foto fehlt noch.
    private func allDone(_ space: Space) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: space.tasks.isEmpty ? T("home.empty.title") : T("after.finished", space.name)) { cameraButton }
                // Ohne Aufgaben ist nichts geschafft: Das Foto bleibt, wie es ist.
                if space.tasks.isEmpty { picture(space).padding(.top, 16) }
                VStack(spacing: 2) {
                    ForEach(space.zones.filter { space.goneZones.contains($0.name) }, id: \.name) { zone in
                        FreeShelf(name: zone.name).frame(height: typeSize.isAccessibilitySize ? 84 : 60)
                    }
                }
                .padding(.top, 16)
                Text(T(space.tasks.isEmpty ? "home.empty.sub" : "home.after.sub")).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 24)
                NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: { ValueRow(title: T("home.open")) }
                    .buttonStyle(.plain)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 12)
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T(space.afterPhoto == nil ? "space.after" : "space.after.again")) { onAfter(space) }.buttonStyle(.yellow) }
    }

    /// Alles fertig: das echte Nachher-Foto und die Frage nach der nächsten Ecke.
    private func nextCorner(_ last: Space) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("home.new.title")).padding(.horizontal, Style.gutter).padding(.top, 8)
                if let image = PhotoStore.image(last.afterPhoto) {
                    PhotoSlice(image: image).padding(.top, 14).accessibilityLabel(T("home.new.photo.a11y", last.name))
                }
                Text(T("home.new.sub", last.name)).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 14)
                freeNote
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T("spaces.new"), action: onScan).buttonStyle(.yellow) }
    }

    private var firstPhoto: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("home.first.title")).padding(.horizontal, Style.gutter).padding(.top, 8)
                if let image = Demo.image(.drawerBefore) {
                    PhotoSlice(image: image, top: 0.1, height: 0.9)
                        .exampleTag()
                        .accessibilityHidden(true)
                        .padding(.top, 14)
                }
                Text(T("home.first.sub")).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 14)
                freeNote
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T("scan.title"), action: onScan).buttonStyle(.yellow) }
    }

    @ViewBuilder private var freeNote: some View {
        if !core.purchases.hasAccess {
            Text(FreeText.left(core.gate.freeScansLeft)).font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Style.gutter)
                .padding(.top, 8)
        }
    }
}

func startText(_ minutes: Int) -> String {
    minutes == 1 ? T("home.start.one") : T("home.start", minutes)
}

enum FreeText {
    /// „noch 2 Fotos gratis“
    static func left(_ count: Int) -> String {
        switch count {
        case 0: return T("free.none")
        case 1: return T("free.one")
        default: return T("free.many", count)
        }
    }
}
