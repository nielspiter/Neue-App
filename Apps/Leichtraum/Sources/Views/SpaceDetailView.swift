import SwiftUI
import SwiftData
import PhotoCore

/// Ein Raum: Foto, Aufgaben Zone für Zone (änderbar), die Dinge und das Nachher-Foto.
struct SpaceDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dismiss) private var dismiss
    let space: Space
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void

    @State private var confirmDelete = false
    @State private var confirmDeleteAfter = false
    @State private var addingTask = false
    @State private var newTaskTitle = ""
    @State private var renamingZone: String?
    @State private var newZoneName = ""
    /// Den neuen Namen trägt schon eine andere Zone; `takenZone` ist die, die umbenannt werden sollte.
    @State private var zoneIsTaken = false
    @State private var takenZone: String?
    @State private var renamingRoom = false
    @State private var newRoomName = ""
    /// Die zuletzt gestrichene Aufgabe. Jede andere Änderung nimmt das Angebot weg, damit „Zurücknehmen“ nichts Neues überschreibt.
    @State private var struck: StruckTask?
    @State private var saveFailed = false
    /// Beim Öffnen schon geschaffte Fächer stehen unten. Beim Abhaken springt nichts, erst beim nächsten Öffnen.
    @State private var settled: Set<String> = []

    var body: some View {
        // Gelöscht, auch aus einem anderen Reiter heraus: Seine Felder darf niemand mehr lesen.
        if space.isGone {
            Color.clear.onAppear { dismiss() }
        } else {
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: SpaceText.title(space)).padding(.top, 12)
                    if !space.changes.isEmpty {
                        Text(space.changes.map(TimeText.sentence).joined(separator: " ")).font(.body).foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                    }
                    tasks.padding(.top, 12)
                    things
                    if !space.storageTip.isEmpty {
                        Text(space.storageTip).font(.body).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 24)
                    }
                    actions.padding(.top, 24)
                }
                .padding(.horizontal, Style.gutter)
            }
            .padding(.bottom, 28)
        }
        .subHeader(space.name) {
            // Teilen ist immer frei: Liste der vier Stapel als Text (z. B. für die Spenden-Abgabe).
            ShareLink(item: ExportText.boxes(for: space)) { RoundFace(symbol: "square.and.arrow.up") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("space.share"))
        }
        .leichtPage()
        .onAppear {
            settled = Set(space.tasks.map(\.zone)).subtracting(space.tasks.filter { !$0.isDone }.map(\.zone))
            #if DEBUG
            // Nur für Bildschirmfotos: `-shotStruck YES` streicht die erste Aufgabe.
            if UserDefaults.standard.bool(forKey: "shotStruck"), struck == nil, let first = space.tasks.first { remove(first) }
            #endif
        }
        .onDisappear { struck = nil }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                if let struck {
                    UndoLine(text: T("task.removed", struck.task.title)) { putBack(struck) }
                        .padding(.horizontal, Style.gutter)
                        .padding(.vertical, 8)
                        .background(Style.page)
                }
                mainButton
            }
        }
        .saveAlert($saveFailed)
        .confirmationDialog(T("space.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("space.delete"), role: .destructive, action: deleteSpace)
        } message: {
            // Mit dem Raum gehen auch seine losgelassenen Dinge aus der Zählung.
            if space.letGoDone > 0 { Text(space.letGoDone == 1 ? T("space.delete.gone.one") : T("space.delete.gone", space.letGoDone)) }
        }
        .confirmationDialog(T("space.after.delete.confirm"), isPresented: $confirmDeleteAfter, titleVisibility: .visible) {
            Button(T("space.after.delete"), role: .destructive, action: deleteAfterPhoto)
        }
        .alert(T("task.add"), isPresented: $addingTask) {
            TextField(T("task.add.placeholder"), text: $newTaskTitle)
            Button(T("task.add.save"), action: addTask)
            Button(T("task.add.cancel"), role: .cancel) { newTaskTitle = "" }
        }
        .alert(T("zone.rename"), isPresented: Binding(get: { renamingZone != nil }, set: { if !$0 { renamingZone = nil } })) {
            TextField(T("zone.rename"), text: $newZoneName)
            Button(T("task.add.save"), action: renameZone)
            Button(T("task.add.cancel"), role: .cancel) { renamingZone = nil }
        }
        .alert(T("zone.rename.taken", newZoneName.trimmingCharacters(in: .whitespacesAndNewlines)), isPresented: $zoneIsTaken) {
            Button(T("zone.rename"), action: renameAgain)
            Button(T("task.add.cancel"), role: .cancel) {}
        }
        .alert(T("space.rename"), isPresented: $renamingRoom) {
            TextField(T("space.rename"), text: $newRoomName)
            Button(T("task.add.save"), action: renameRoom)
            Button(T("task.add.cancel"), role: .cancel) {}
        }
    }

    @ViewBuilder private var photo: some View {
        if let after = PhotoStore.image(space.afterPhoto) {
            BeforeAfterSlider(before: PhotoStore.image(space.beforePhoto), after: after, kind: space.kind, proportion: 408)
        } else {
            ZonePhoto(name: space.name, kind: space.kind, image: PhotoStore.image(space.beforePhoto), zones: space.flatZones, gone: space.goneZones, gap: 2,
                      shelfHeight: 44, closeUps: space.closeUps, closeUpHeight: 230, places: space.zones, tidy: space.tidy())
        }
    }

    @ViewBuilder private var mainButton: some View {
        if let next = space.nextTask, !space.isFinished {
            let minutes = min(next.timerMinutes, AppRecipe.sessionMinutes)
            fixed(typeSize.isAccessibilitySize ? T("home.start.short", minutes) : startText(minutes)) { onStart(space) }
        } else if space.afterPhoto == nil {
            fixed(T("space.after")) { onAfter(space) }
        }
    }

    private func fixed(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.yellow)
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 12)
            .background(Style.page)
            .overlay(alignment: .top) {
                LinearGradient(colors: [Style.page.opacity(0), Style.page], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                    .offset(y: -24)
                    .allowsHitTesting(false)
            }
    }

    // MARK: Aufgaben

    private var zoneNames: [String] {
        let used = Set(space.tasks.map(\.zone))
        let names = Tally.zoneOrder(zones: space.zones, tasks: space.tasks).filter { used.contains($0) }
        return names.filter { !settled.contains($0) } + names.filter { settled.contains($0) }
    }

    private var tasks: some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(zoneNames, id: \.self) { zone in
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 8) {
                        SectionTitle(zone.isEmpty ? T("zone.other") : zone)
                        if !zone.isEmpty {
                            Button {
                                newZoneName = zone
                                renamingZone = zone
                            } label: { Image(systemName: "pencil").foregroundStyle(Style.mute).frame(width: 44, height: 44).contentShape(Rectangle()) }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(T("zone.rename")): \(zone)")
                        }
                    }
                    // Ist der Raum als geschafft markiert, steht das oben; dann kein „Offen“ mehr je Zone.
                    if !space.isFinished {
                        Text(stateText(Tally.zoneState(zone, tasks: space.tasks))).font(.subheadline).foregroundStyle(Style.mute)
                            .padding(.bottom, 4)
                    }
                    let own = space.tasks.filter { $0.zone == zone }
                    ForEach(own) { task in
                        if task.id != own.first?.id { Hairline() }
                        taskRow(task)
                    }
                }
            }
            // Unter den Aufgaben, damit die erste im ersten Bild steht.
            if !space.hiddenNote.isEmpty {
                Text(space.hiddenNote).font(.subheadline).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true)
            }
            Button {
                newTaskTitle = ""
                addingTask = true
            } label: { ValueRow(title: T("task.add"), symbol: "plus") }
                .buttonStyle(.plain)
        }
    }

    private func stateText(_ state: ZoneState) -> String {
        switch state {
        case .open: return T("zone.state.open")
        case .started: return T("zone.state.started")
        case .done: return T("zone.state.done")
        }
    }

    private func taskRow(_ task: PlanTask) -> some View {
        HStack(alignment: .center, spacing: 4) {
            Button { space.toggleDone(taskID: task.id); Haptics.tick(); save() } label: {
                HStack(spacing: 12) {
                    CheckCircle(isOn: task.isDone)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(task.title).font(.body).foregroundStyle(task.isDone ? Style.mute : Style.ink)
                        Text(taskDetail(task)).font(.subheadline).foregroundStyle(Style.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8)
                .frame(minHeight: 54)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(task.isDone ? .isSelected : [])
            .accessibilityHint(T(task.isDone ? "item.undo" : "task.mark"))
            Menu {
                if !task.isDone {
                    Button { move(task, toFront: true) } label: { Label(T("task.first"), systemImage: "arrow.up.to.line") }
                    Button { move(task, toFront: false) } label: { Label(T("task.later"), systemImage: "arrow.down.to.line") }
                }
                Button(role: .destructive) { remove(task) } label: { Label(T("task.remove"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis").foregroundStyle(Style.mute).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("\(T("task.menu")): \(task.title)")
        }
    }

    private func taskDetail(_ task: PlanTask) -> String {
        if task.isOwn { return T("task.meta", TimeText.range(task), T("task.own")) }
        return task.isDone ? TimeText.range(task) : TimeText.timed(task)
    }

    // MARK: Dinge

    @ViewBuilder private var things: some View {
        if !space.items.isEmpty {
            SectionTitle(T("result.items")).padding(.top, 32)
            Text(T("result.items.hint")).font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            ForEach(space.items) { item in
                if item.id != space.items.first?.id { Hairline() }
                HStack(spacing: 12) {
                    if item.decision != nil {
                        Button { space.toggleDone(itemID: item.id); Haptics.tick(); save() } label: {
                            CheckCircle(isOn: item.isDone).frame(width: 44, height: 44, alignment: .leading).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(item.name): \(item.decision?.doneLabel ?? "")")
                        .accessibilityAddTraits(item.isDone ? .isSelected : [])
                    }
                    NavigationLink { DecisionView(space: space, startID: item.id) } label: { ItemLine(item: item) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Nachher-Foto und Löschen

    private var actions: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Steht das Nachher-Foto schon als großer Knopf unten, kommt es hier nicht noch einmal.
            if space.afterPhoto != nil || space.nextTask != nil {
                Button { onAfter(space) } label: { ValueRow(title: T(space.afterPhoto == nil ? "space.after" : "space.after.again"), symbol: "camera") }
                    .buttonStyle(.plain)
                Hairline()
            }
            if space.afterPhoto != nil {
                Button { confirmDeleteAfter = true } label: { ValueRow(title: T("space.after.delete"), symbol: nil) }.buttonStyle(.plain)
                Hairline()
            }
            Button {
                newRoomName = space.name
                renamingRoom = true
            } label: { ValueRow(title: T("space.rename"), symbol: "pencil") }
                .buttonStyle(.plain)
            Hairline()
            if space.afterPhoto != nil, !space.isFinished {
                Button { space.finishedAt = .now; Haptics.success(); save() } label: { ValueRow(title: T("after.finish"), symbol: "checkmark") }.buttonStyle(.plain)
                Hairline()
            }
            Button { confirmDelete = true } label: { ValueRow(title: T("space.delete"), symbol: "trash") }.buttonStyle(.plain)
        }
    }

    private func deleteAfterPhoto() {
        struck = nil
        space.afterPhoto = nil
        space.changes = []
        space.finishedAt = nil
        if !context.keep() { saveFailed = true }
    }

    private func renameRoom() {
        let sessions = (try? context.fetch(FetchDescriptor<FocusSession>())) ?? []
        let spaces = (try? context.fetch(FetchDescriptor<Space>())) ?? []
        space.rename(newRoomName, sessions: sessions, others: spaces)
        save()
    }

    private func deleteSpace() {
        // Erst zurück, dann löschen: so liest keine Ansicht mehr einen gelöschten Raum.
        let target = space, store = context
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            store.delete(target)
            store.keepOrTell()
        }
    }

    // MARK: Ändern

    /// Reihenfolge frei wählen: „Als Nächstes“ oder „Später“.
    private func move(_ task: PlanTask, toFront: Bool) {
        let others = space.tasks.filter { $0.id != task.id }
        space.tasks = toFront ? [task] + others : others + [task]
        Haptics.tick()
        save()
    }

    private func remove(_ task: PlanTask) {
        let removed = space.strike(taskID: task.id)
        save()
        withAnimation(.easeInOut(duration: 0.2)) { struck = removed }
        if let removed { AccessibilityNotification.Announcement(T("task.removed", removed.task.title)).post() }
    }

    private func putBack(_ removed: StruckTask) {
        Haptics.tick()
        space.putBack(removed)
        save()
    }

    private func addTask() {
        let title = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        newTaskTitle = ""
        guard !title.isEmpty else { return }
        let minutes = AppRecipe.sessionMinutes
        let task = PlanTask(title: title, zone: space.currentZone ?? space.zones.first?.name ?? "",
                            minutesMin: max(1, minutes / 2), minutesMax: minutes, isOwn: true)
        space.add(CareGuard.task(task, CareGuard.words))
        save()
    }

    private func renameZone() {
        guard let old = renamingZone else { return }
        renamingZone = nil
        switch space.renameZone(old, to: newZoneName) {
        case .done: save()
        case .unchanged: break
        case .taken:
            takenZone = old
            afterAlert { zoneIsTaken = true }
        }
    }

    /// Zurück zum Eingabefeld, das Getippte steht noch darin.
    private func renameAgain() {
        let old = takenZone
        afterAlert { renamingZone = old }
    }

    /// Erst muss die vorige Meldung weg sein, sonst erscheint die nächste nicht.
    private func afterAlert(_ next: @escaping @MainActor () -> Void) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 400_000_000)
            next()
        }
    }

    /// Jede andere Änderung nimmt das Angebot „Zurücknehmen“ weg.
    private func save() {
        struck = nil
        if !context.keep() { saveFailed = true }
        Achievements.evaluate(context: context, badges: badges)
    }
}
