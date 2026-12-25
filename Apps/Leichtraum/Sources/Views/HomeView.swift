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
                NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: { picture(space) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("home.open.hint"))
                    .padding(.top, 8)
                VStack(alignment: .leading, spacing: 4) {
                    SectionTitle(task.title)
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
                    VStack(spacing: 12) {
                        limitField(task)
                        Button(action: onScan) { Label(T("home.camera.short"), systemImage: "camera") }.buttonStyle(.soft)
                    }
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
        .bottomArea {
            if !large { limitField(task) }
            Button { onStart(space) } label: {
                Text(large ? T("home.start.short", min(task.timerMinutes, limit)) : startText(min(task.timerMinutes, limit)))
            }
            .buttonStyle(.yellow)
        }
        .task(id: Progress(space: space.persistentModelID, gone: space.goneZones, isCovered: isCovered)) { await settle(space) }
    }

    /// „Nur noch: Kleiderstange“, bei mehreren offenen Zonen „Jetzt: Schrankboden“.
    private func title(_ space: Space, _ task: PlanTask) -> String {
        let zone = task.zone.isEmpty ? space.name : task.zone
        let openZones = Set(space.tasks.filter { !$0.isDone }.map(\.zone))
        return openZones.count == 1 && space.tasks.contains { $0.isDone } ? T("home.left.one", zone) : T("home.now", zone)
    }

    private func picture(_ space: Space) -> some View {
        let isKnown = shownSpace == space.persistentModelID
        return ZonePhoto(name: space.name, kind: space.kind, image: PhotoStore.image(space.beforePhoto), zones: space.zones,
                         gone: isKnown ? gone : space.goneZones, fading: isKnown ? fading : [])
    }

    private struct Progress: Equatable {
        let space: PersistentIdentifier
        let gone: Set<String>
        let isCovered: Bool
    }

    /// Neu geschaffte Zonen verblassen erst, dann schließt sich ihr Platz.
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

    /// „Diese Aufgabe: 10 Min.“ links, „Mein Limit: 15 Min.“ rechts zum Ändern.
    private func limitField(_ task: PlanTask) -> some View {
        LimitMenu { value in
            Group {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("limit.title")).font(.body)
                        HStack(spacing: 12) {
                            Text(TimeText.limit(value)).font(.body.weight(.semibold))
                            Image(systemName: "chevron.down").font(.headline)
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    HStack(spacing: 8) {
                        Text(T("home.this", TimeText.limit(task.timerMinutes))).foregroundStyle(Style.mute)
                        Spacer(minLength: 4)
                        Text(T("home.limit", TimeText.limit(value))).fontWeight(.semibold)
                        Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
                    }
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                }
            }
            .foregroundStyle(Style.ink)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: typeSize.isAccessibilitySize ? 28 : 14, style: .continuous))
        }
    }

    private var cameraButton: some View { RoundButton(symbol: "camera", label: T("scan.title"), action: onScan) }

    // MARK: Leerstände

    /// Alle Aufgaben erledigt, das Nachher-Foto fehlt noch.
    private func allDone(_ space: Space) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: T("after.finished", space.name)) { cameraButton }
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(space.zones, id: \.name) { DoneLabel(text: $0.name) }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 16)
                Text(T("home.after.sub")).font(.body).foregroundStyle(Style.ink)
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
        .bottomArea { Button(T("space.after")) { onAfter(space) }.buttonStyle(.yellow) }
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
                if let image = Demo.image(.deskBefore) {
                    PhotoSlice(image: image, top: 0.14, height: 0.8)
                        .overlay(alignment: .topTrailing) { PhotoTag(text: T("example")).padding(12) }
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
