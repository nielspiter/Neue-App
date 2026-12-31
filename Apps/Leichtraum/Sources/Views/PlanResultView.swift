import SwiftUI
import SwiftData
import PhotoCore

/// Was nach dem Ergebnis passieren soll.
enum ResultExit {
    case close
    case startSession(Space)
    case openSpace
}

/// Ergebnis: das Foto in Zonen mit Reihenfolge und der ersten Aufgabe, oder beim Nachher-Foto der Vergleich.
struct PlanResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    /// Gelesen, damit der Knopf der Wahl neben ihm sofort folgt.
    @AppStorage(AppRecipe.limitKey) private var storedLimit = 0

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    let image: UIImage
    let plan: DeclutterPlan
    let isDemo: Bool
    /// So viele Fotos hat die KI gesehen. Veränderungen zählen nur bei zweien.
    var photos = 1
    /// Gesetzt = Nachher-Foto für diesen Raum.
    let afterFor: Space?
    let onRetake: () -> Void
    let onDone: (ResultExit) -> Void

    @State private var space: Space?
    @State private var shown: DeclutterPlan?
    /// Nachher-Foto, bei dem noch gefragt wird, ob es derselbe Raum ist.
    @State private var asksForRoom = false
    /// Das Sichern hat nicht geklappt: Dann steht nirgends „gespeichert“.
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Group {
                let current = shown ?? plan
                if !current.isUsable(after: afterFor != nil) {
                    if LookVariant.shown(lookRaw) == .bold {
                        RetryPhotoPage(advice: PhotoAdvice.make(problem: current.photoProblem, summary: current.space.summary,
                                                                isSpace: current.isSpace, isAfter: afterFor != nil),
                                       image: unusablePicture, before: afterFor.flatMap { PhotoStore.image($0.beforePhoto) },
                                       onRetake: onRetake, onClose: { onDone(.close) })
                    } else {
                        unusable(current)
                    }
                } else if let afterFor, asksForRoom {
                    SameRoomPage(name: afterFor.name, before: PhotoStore.image(afterFor.beforePhoto), after: afterPicture,
                                 onYes: { save(current, compared: false) }, onRetake: onRetake, onClose: { onDone(.close) })
                } else if let afterFor {
                    afterContent(afterFor, current)
                } else {
                    beforeContent(current)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(Style.ink)
        .saveAlert($saveFailed)
        .onAppear(perform: saveOnce)
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close")) { onDone(space == nil ? .close : .openSpace) }
    }

    // MARK: Unbrauchbares Foto

    private func unusable(_ plan: DeclutterPlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: T("result.none.title")) { closeButton }
                PhotoSlice(image: unusablePicture).padding(.top, 14).accessibilityHidden(true)
                Text(problemText(plan)).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 14)
                Text(T("result.none.free")).font(.subheadline).foregroundStyle(Style.mute)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 8)
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T("result.none.retake"), action: onRetake).buttonStyle(.yellow) }
    }

    private func problemText(_ plan: DeclutterPlan) -> String {
        if !plan.space.summary.isEmpty { return plan.space.summary }
        switch plan.photoProblem {
        case "too_dark": return T("result.none.too_dark")
        case "too_close": return T("result.none.too_close")
        case "blurry": return T("result.none.blurry")
        case "no_room": return T("result.none.no_room")
        default: return T("result.none.body")
        }
    }

    // MARK: Vorher

    private func beforeContent(_ plan: DeclutterPlan) -> some View {
        let tasks = space?.tasks ?? plan.tasks
        let first = tasks.first { !$0.isDone }
        let large = typeSize.isAccessibilitySize
        let order = Tally.zoneOrder(zones: plan.zones, tasks: tasks)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: beginText(plan.zones, first?.zone), tallest: large ? 44 : 56) { closeButton }
                // In größter Schrift kommen die Marke 1 im nahen Ausschnitt und die Aufgabe vor dem Foto, sonst stünden sie erst nach dem Rollen da.
                if large, let first {
                    startCloseUp(plan, order, first)
                    firstTask(first).padding(.horizontal, Style.gutter).padding(.top, 14)
                }
                ZonePhoto(name: plan.space.name, kind: plan.space.kind, image: image, zones: plan.zones,
                          gone: space?.goneZones ?? [], gap: 5, numbers: order, focus: first?.zone)
                    .exampleTag(isDemo)
                    .padding(.top, 14)
                VStack(alignment: .leading, spacing: 0) {
                    if !large, let first { firstTask(first) }
                    summary(plan, tasks)
                    // In größter Schrift ist unten nur Platz für den Knopf.
                    if large, space?.nextTask != nil {
                        LimitMenu { ValueRow(title: T("limit.title"), value: TimeText.most($0), symbol: "chevron.down") }.padding(.top, 20)
                    }
                    rest(plan, order, tasks)
                    things
                    tips(plan)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 16)
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea {
            if let space, let next = space.nextTask {
                let minutes = AppRecipe.blockMinutes(next, limit: storedLimit > 0 ? storedLimit : AppRecipe.sessionMinutes)
                HStack(spacing: 10) {
                    if !typeSize.isAccessibilitySize { LimitMenu { LimitFace(minutes: $0) } }
                    Button(typeSize.isAccessibilitySize ? T("home.start.short", minutes) : startText(minutes)) { onDone(.startSession(space)) }
                        .buttonStyle(.yellow)
                }
            } else {
                Button(T("after.done")) { onDone(space == nil ? .close : .openSpace) }.buttonStyle(.yellow)
            }
        }
    }

    /// Die erste Zone nah, mit ihrer Marke: das Ding, um das es in der Aufgabe geht, sonst die ganze Zone.
    @ViewBuilder
    private func startCloseUp(_ plan: DeclutterPlan, _ order: [String], _ task: PlanTask) -> some View {
        if let zone = plan.zones.first(where: { $0.name == task.zone }), let place = zone.box, let index = order.firstIndex(of: zone.name) {
            let thing = plan.items.first { $0.zone == zone.name && $0.box != nil }
            FocusPhoto(image: image, box: thing?.box ?? place, height: 190)
                .overlay(alignment: .bottomLeading) { ZoneSign(number: index + 1, name: zone.name).padding(12) }
                .exampleTag(isDemo)
                .accessibilityHidden(true)
                .padding(.top, 14)
        }
    }

    /// „Fang unten an“, wenn die Lage bekannt ist, sonst „Fang hier an“.
    private func beginText(_ zones: [Zone], _ zone: String?) -> String {
        switch ZoneLayout.of(zones).place(of: zone) {
        case .top: return T("result.begin.top")
        case .middle: return T("result.begin.middle")
        case .bottom: return T("result.begin.bottom")
        case .left: return T("result.begin.left")
        case .right: return T("result.begin.right")
        case .unknown: return T("result.begin.here")
        }
    }

    private func firstTask(_ task: PlanTask) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            SectionTitle(task.title)
            // Die Zeit steht auf dem Knopf, die Spanne je Aufgabe weiter unten im Plan.
            if !task.why.isEmpty {
                Text(TimeText.sentence(task.why)).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.bottom, 10)
    }

    private func summary(_ plan: DeclutterPlan, _ tasks: [PlanTask]) -> some View {
        let total = tasks.reduce(0) { $0 + $1.minutesMax }
        return Group { if total > 0 { Text(T("result.total", total)) } }
        .font(.subheadline)
        .foregroundStyle(Style.mute)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Alle Zonen in ihrer Reihenfolge, je mit Aufgaben und Zeit.
    private func rest(_ plan: DeclutterPlan, _ order: [String], _ tasks: [PlanTask]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("result.tasks")).padding(.top, 40)
            VStack(alignment: .leading, spacing: 4) {
                if !plan.space.hiddenNote.isEmpty { Text(plan.space.hiddenNote) }
                if !saveFailed { Text(T("result.saved")) }
            }
            .font(.subheadline).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
            if !plan.space.summary.isEmpty {
                Text(plan.space.summary).font(.subheadline).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            ForEach(Array(order.enumerated()), id: \.element) { index, name in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(index + 1)  \(name.isEmpty ? T("zone.other") : name)").font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                    if let note = plan.zones.first(where: { $0.name == name })?.note, !note.isEmpty {
                        Text(note).font(.subheadline).foregroundStyle(Style.mute)
                    }
                    ForEach(tasks.filter { $0.zone == name }) { task in
                        ValueRow(title: task.title, detail: TimeText.range(task), symbol: nil)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
            }
        }
    }

    @ViewBuilder private var things: some View {
        if let space, !space.items.isEmpty {
            SectionTitle(T("result.items")).padding(.top, 32)
            Text(T("result.items.hint")).font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            ForEach(space.items) { item in
                NavigationLink { DecisionView(space: space, startID: item.id) } label: { ItemLine(item: item) }
                    .buttonStyle(.plain)
                Hairline()
            }
        }
    }

    @ViewBuilder
    private func tips(_ plan: DeclutterPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !plan.storageTip.isEmpty { Text(plan.storageTip).font(.body).foregroundStyle(Style.ink) }
            if !plan.encouragement.isEmpty { Text(plan.encouragement).font(.body).foregroundStyle(Style.mute) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 28)
    }

    // MARK: Nachher

    private func afterContent(_ target: Space, _ plan: DeclutterPlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: target.isFinished ? T("after.finished", target.name) : T(target.changes.isEmpty ? "after.title.plain" : "after.title"))
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 8)
                BeforeAfterSlider(before: PhotoStore.image(target.beforePhoto), after: PhotoStore.image(target.afterPhoto) ?? image, kind: target.kind)
                    .exampleTag(isDemo)
                    .padding(.top, 14)
                VStack(alignment: .leading, spacing: 10) {
                    if !target.changes.isEmpty {
                        // Höchstens zwei Sätze, der Vergleich steht im Bild.
                        Text(target.changes.prefix(2).map(TimeText.sentence).joined(separator: " ")).font(.body).foregroundStyle(Style.ink)
                    }
                    if !plan.tasks.isEmpty {
                        SectionTitle(T("after.left")).padding(.top, 12)
                        ForEach(plan.tasks) { task in
                            ValueRow(title: task.title, detail: TimeText.range(task), symbol: nil)
                        }
                        Text(T("after.left.note")).font(.subheadline).foregroundStyle(Style.mute)
                    }
                    if !target.isFinished, target.openTasks > 0 {
                        Text(target.openTasks == 1 ? T("after.open.one") : T("after.open", target.openTasks)).font(.body).foregroundStyle(Style.ink)
                    }
                    // Ist alles geschafft, sagt es schon der Titel. Ohne Vergleich lobt die App nichts, was sie nicht gesehen hat.
                    if !plan.encouragement.isEmpty, !target.changes.isEmpty, !target.isFinished {
                        Text(plan.encouragement).font(.body).foregroundStyle(Style.mute)
                    }
                    // Der Aufbewahrungstipp steht auch auf der Seite des Raums.
                    if !plan.storageTip.isEmpty, !target.isFinished { Text(plan.storageTip).font(.subheadline).foregroundStyle(Style.mute) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Style.gutter)
                .padding(.top, 16)
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea {
            Button(T(target.isFinished ? "after.done" : "common.close")) { onDone(.openSpace) }.buttonStyle(.yellow)
            // Fertig ist der Raum erst, wenn alles abgehakt ist oder der Mensch es sagt.
            if !target.isFinished {
                Button(T("after.finish")) { finish(target) }.font(.body.weight(.semibold)).foregroundStyle(Style.ink).frame(minHeight: 44)
            }
        }
    }

    private func finish(_ target: Space) {
        withAnimation(.easeInOut(duration: 0.25)) { target.finishedAt = .now }
        celebrate()
        if !context.keep() { saveFailed = true }
        Achievements.evaluate(context: context, badges: badges)
    }

    private func celebrate() {
        Haptics.success()
        core.notePositiveMoment()
    }

    // MARK: Speichern

    /// Ergebnis sofort speichern, damit nichts verloren geht. Beim Nachher-Foto nur, wenn es sicher derselbe Raum ist; sonst fragt die App erst.
    private func saveOnce() {
        guard space == nil, shown == nil else { return }
        // Bei automatischen Bildschirmfotos gibt es für das Nachher-Foto ein eigenes Beispiel.
        let current = (isDemo && afterFor != nil ? Demo.plan("DemoAfter") ?? plan : plan).prepared()
        #if DEBUG
        // Nur für Bildschirmfotos: `-shotProblem too_dark` zeigt die Seite für ein unbrauchbares Foto.
        if let problem = UserDefaults.standard.string(forKey: "shotProblem") {
            var broken = current
            broken.isSpace = false
            broken.photoProblem = problem
            broken.space.summary = ""
            shown = broken
            return
        }
        #endif
        shown = current
        guard current.isUsable(after: afterFor != nil) else { return }
        if afterFor != nil, verdict(current) != .yes {
            asksForRoom = true
        } else {
            save(current, compared: true)
        }
    }

    private func verdict(_ plan: DeclutterPlan) -> SameSpace {
        #if DEBUG
        // Nur für Bildschirmfotos: die Frage, ob es derselbe Raum ist.
        if UserDefaults.standard.bool(forKey: "shotSameRoom") { return .unclear }
        #endif
        return AfterShots.verdict(plan, photos: photos, isDemo: isDemo)
    }

    private func save(_ current: DeclutterPlan, compared: Bool) {
        let photo = photoToSave()
        if let target = afterFor {
            target.applyAfter(current, photo: photo, compared: compared)
            if target.isFinished { celebrate() }
            space = target
            asksForRoom = false
        } else {
            let new = Space(plan: current, photo: photo)
            context.insert(new)
            space = new
        }
        if !context.keep() { saveFailed = true }
        Achievements.evaluate(context: context, badges: badges)
    }

    private var afterPicture: UIImage {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotAfter") { return Demo.image(.cornerAfter) ?? image }
        #endif
        return image
    }

    /// Das unbrauchbare Foto. Für Bildschirmfotos ist das Beispiel künstlich dunkel.
    private var unusablePicture: UIImage {
        #if DEBUG
        if UserDefaults.standard.string(forKey: "shotProblem") == "too_dark" {
            return UIGraphicsImageRenderer(size: image.size).image { context in
                image.draw(at: .zero)
                UIColor.black.withAlphaComponent(0.86).setFill()
                context.fill(CGRect(origin: .zero, size: image.size), blendMode: .normal)
            }
        }
        #endif
        return image
    }

    private func photoToSave() -> Data? {
        #if DEBUG
        // Nur für Bildschirmfotos: Das Beispielfoto des Kerns zeigt die volle Ecke, hier wird die aufgeräumte gebraucht.
        if afterFor != nil, UserDefaults.standard.bool(forKey: "shotAfter") { return Demo.data(.cornerAfter) }
        #endif
        return ImagePrep.resized(image, maxSide: PhotoStore.savedSide).jpegData(compressionQuality: 0.8)
    }
}
