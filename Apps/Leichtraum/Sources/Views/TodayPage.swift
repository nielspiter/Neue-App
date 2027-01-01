import SwiftUI
import SwiftData
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`) von „Heute“, solange eine Aufgabe offen ist: Was gerade dran ist, liegt freigestellt und groß auf der
/// Seite. Geschaffte Zonen stehen in einer Zeile darunter. Ein Tipp auf das Bild öffnet den Raum mit Grund und Schritten aller Aufgaben.
struct TodayPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let space: Space
    let task: PlanTask
    let title: String
    /// Geschaffte Zonen, die schon genannt werden: Eine neue erscheint erst, wenn der Block darüber zu ist.
    let done: Set<String>
    /// Länge des nächsten Blocks.
    let minutes: Int
    /// Ein anderer Raum, dem nur noch das Nachher-Foto fehlt.
    let ready: Space?
    let onScan: () -> Void
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { page in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    // In größter Schrift kommen Aufgabe und Knopf vor dem Bild und rollen mit.
                    if isLarge { largeTask }
                    hero
                    facts
                }
                .padding(.bottom, TodayRoom.end)
                // Mindestens so hoch wie die Seite: Das Bild bekommt allen Platz, den Überschrift und Aufgabe frei lassen.
                .frame(minHeight: page.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .leichtPage()
        .bottomArea(isShown: !isLarge) {
            VStack(spacing: 0) {
                startButton
                LimitMenu(namesMost: true) { _ in LimitLink() }
            }
        }
    }

    /// Die Höhe kommt direkt aus dem Aufbau, nicht aus einer nachträglichen Messung: Die blieb am Gerät beim kleinsten Wert stehen.
    private var hero: some View {
        GeometryReader { room in
            NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
                ZoneHero(space: space, zoneName: task.zone, width: room.size.width, height: room.size.height)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.open.hint"))
        }
        .frame(minHeight: isLarge ? TodayRoom.large : TodayRoom.least, maxHeight: isLarge ? TodayRoom.large : .infinity)
        .padding(.top, TodayRoom.gap)
        // Im Dunkeln reicht die graue Fläche hinter Überschrift und Aufgabe.
        .zIndex(-1)
    }

    @ViewBuilder private var head: some View {
        if isLarge {
            PageTitle(text: title).padding(.horizontal, Style.gutter).padding(.top, 8)
        } else {
            PageHeader(title: title) { RoundButton(symbol: "camera", label: T("scan.title"), action: onScan) }
        }
    }

    private var startButton: some View {
        Button { onStart(space) } label: { Text(isLarge ? T("home.start.short", minutes) : startText(minutes)) }
            .buttonStyle(.yellow)
    }

    private var largeTask: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionTitle(task.title)
            VStack(spacing: 4) {
                startButton
                LimitMenu(namesMost: true) { _ in LimitLink() }
            }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 12)
    }

    // MARK: Unter dem Bild

    private var facts: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge { SectionTitle(task.title) }
            freeAgain
            if space.openTasks > 1 { allTasks }
            if let ready {
                Button { onAfter(ready) } label: { ValueRow(title: T("home.after.row", ready.name), symbol: "camera") }
                    .buttonStyle(.plain)
            }
            if isLarge {
                Button(action: onScan) { Label(T("home.camera.short"), systemImage: "camera") }
                    .buttonStyle(.soft)
                    .padding(.top, 24)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, Style.gutter)
        .padding(.top, 16)
    }

    /// „Schon geschafft: Regal, Boden“, ohne Haken: Der stünde direkt unter der offenen Aufgabe und hakte scheinbar sie ab.
    /// Der Platz der Zeile ist schon frei, bevor sie erscheint: So rückt nichts.
    @ViewBuilder private var freeAgain: some View {
        let reached: Set<String> = space.goneZones
        let shown: Set<String> = done.intersection(reached)
        let names: [String] = space.zones.map(\.name).filter { (shown.isEmpty ? reached : shown).contains($0) }
        if !names.isEmpty {
            Text(T("home.done.zones", TodayRoom.short(names))).font(.body).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
                .opacity(shown.isEmpty ? 0 : 1)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("home.done.zones", names.joined(separator: ", ")))
                .accessibilityHidden(shown.isEmpty)
        }
    }

    /// Sind noch mehr Aufgaben offen, führt eine Zeile zu allen.
    private var allTasks: some View {
        NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
            HStack(spacing: 6) {
                Text(T("home.open.tasks", space.openTasks)).font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Style.ink)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.open.hint"))
    }
}

/// Maße der Seite. Reine Rechnung (getestet).
enum TodayRoom {
    static let gap: CGFloat = 8
    static let end: CGFloat = 16
    /// Niedriger wird das Bild nicht; dann rollt die Seite.
    static let least: CGFloat = 150

    /// Feste Höhe in den Bedienungshilfen-Größen.
    static let large: CGFloat = 260

    /// Höchstens drei Namen, dann „+2“. VoiceOver liest alle.
    static func short(_ names: [String]) -> String {
        guard names.count > 3 else { return names.joined(separator: ", ") }
        return names.prefix(3).joined(separator: ", ") + " +\(names.count - 3)"
    }

    /// „Noch eine Ecke“ steht nur da, wenn es stimmt: eine offene hier, schon etwas geschafft und auch in keinem anderen Raum eine offene.
    static func isLast(_ tasks: [PlanTask], othersOpen: Bool) -> Bool {
        let open: Int = tasks.filter { !$0.isDone }.count
        return open == 1 && tasks.count > 1 && !othersOpen
    }

    /// Die Zone, die im Foto hervortritt. `nil`, wenn die App ihre Lage nicht kennt oder die Zone ohnehin das ganze Foto ist.
    static func marked(_ name: String, zones: [Zone]) -> Zone? {
        guard ZoneLayout.of(zones) != .whole, let zone = zones.first(where: { $0.name == name }), let box = zone.box else { return nil }
        return box.width > 0.9 && box.height > 0.9 ? nil : zone
    }
}

/// „Zeitlimit ändern“ unter dem gelben Knopf, in Textgröße und Tinte, aber ohne Fläche. Die Zahl steht erst im Menü: Auf der Seite führt die Zeit auf dem Knopf.
struct LimitLink: View {
    var body: some View {
        HStack(spacing: 6) {
            Text(T("limit.change")).lineLimit(1).minimumScaleFactor(0.6)
            Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
        }
        .font(.body)
        .foregroundStyle(Style.ink)
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// Darf eine Zone freigestellt groß auf der Seite stehen? Reine Rechnung (getestet).
enum HeroFit {
    /// Der Freisteller zeigt den Großteil der Zone und ist nirgends gerade abgeschnitten. Leere und zerfranste Ergebnisse hat `LabelGrid` schon verworfen.
    static func isSafe(_ found: PhotoBox, zone: PhotoBox) -> Bool {
        let area = Cutouts.searchArea(zone)
        let x = area.width * 0.01, y = area.height * 0.01
        // Bis an den Rand der Suchfläche heißt: Das Ding geht dort weiter.
        let isWhole = found.left > area.left + x && found.right < area.right - x && found.top > area.top + y && found.bottom < area.bottom - y
        // Eine Vase im Regal steht nicht für das Regal.
        return isWhole && found.width >= zone.width * 0.6 && found.height >= zone.height * 0.6
    }

    /// Größe in der Fläche, höchstens zweieinhalbfach vergrößert. `nil` = zu wenig Bildpunkte für ein großes Bild.
    static func size(pixels: CGSize, room: CGSize, display: CGFloat) -> CGSize? {
        guard pixels.width > 0, pixels.height > 0, room.width > 0, room.height > 0 else { return nil }
        let fit: CGFloat = min(room.width / pixels.width, room.height / pixels.height)
        let scale: CGFloat = min(fit, 2.5 / max(display, 1))
        let size = CGSize(width: pixels.width * scale, height: pixels.height * scale)
        let needed: CGFloat = min(160, 0.8 * min(room.width, room.height))
        return max(size.width, size.height) >= needed ? size : nil
    }

    /// Höhe des Fotoausschnitts in derselben Fläche: füllt sie, solange die Zone dabei in ganzer Breite zu sehen bleibt.
    static func cropHeight(photo: CGSize, zone: PhotoBox?, room: CGSize) -> CGFloat {
        guard photo.width > 0, photo.height > 0, room.width > 0 else { return room.height }
        let whole: CGFloat = room.width * photo.height / photo.width
        let share: CGFloat = CGFloat(min(1, max(0.05, zone?.width ?? 1)))
        return min(room.height, whole / share)
    }
}

/// Die Zone, die dran ist: freigestellt, wenn das iPhone eine saubere Kontur findet, sonst der Ausschnitt des Fotos. Die Fläche bleibt gleich,
/// darum rückt nichts, wenn der Freisteller fertig ist.
struct ZoneHero: View {
    @Environment(\.displayScale) private var displayScale
    @Environment(\.colorScheme) private var scheme
    let space: Space
    let zoneName: String
    let width: CGFloat
    let height: CGFloat

    private struct Found {
        let name: String
        let image: UIImage
    }

    @State private var found: Found?
    /// Für diese Kennung wird nicht länger gewartet: Der Ausschnitt darf erscheinen.
    @State private var givenUp: String?

    var body: some View {
        let zone: Zone? = space.zones.first { $0.name == zoneName }
        let own: UIImage? = zone?.cutout.flatMap { UIImage(named: $0) }
        let name: String? = own == nil ? Cutouts.name(zone?.box, photo: space.beforePhoto) : nil
        let picture: UIImage? = own ?? cutout(name, zone)
        let wide: CGFloat = width > 0 ? width : UIScreen.main.bounds.width
        // Im Dunkeln liegt das Ding auf einer grauen Fläche und stößt oben und unten nicht an.
        let edge: CGFloat = scheme == .dark ? 16 : 0
        let free = CGSize(width: wide - 2 * Style.gutter, height: height - 2 * edge)
        ZStack {
            if let picture, let size = HeroFit.size(pixels: Self.pixels(picture), room: free, display: displayScale) {
                FreeThing(image: picture, size: size)
                    .frame(width: wide, height: height)
                    .background(alignment: .top) { if scheme == .dark { Backdrop(height: height) } }
                    .transition(.opacity)
            } else {
                crop(zone, CGSize(width: wide, height: height))
                    .opacity(name == nil || picture != nil || givenUp == name ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .task(id: name) { await search(name, zone) }
        .task(id: name) {
            // Meist ist die Kontur gleich da. Dauert es länger, steht so lange der Ausschnitt.
            try? await Task.sleep(for: .milliseconds(700))
            if !Task.isCancelled { giveUp(name) }
        }
    }

    private static func pixels(_ image: UIImage) -> CGSize {
        CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
    }

    private func cutout(_ name: String?, _ zone: Zone?) -> UIImage? {
        guard let name else { return nil }
        if let found, found.name == name { return found.image }
        guard let known = Cutouts.known(name), let box = zone?.box, HeroFit.isSafe(known.box, zone: box) else { return nil }
        return known.image
    }

    @MainActor private func search(_ name: String?, _ zone: Zone?) async {
        guard let name, let box = zone?.box, let photo = PhotoStore.sharp(space.beforePhoto) else {
            giveUp(name)
            return
        }
        let result: Cutout? = await Cutouts.find(name, box: box, photo: photo)
        guard !Task.isCancelled else { return }
        if let result, HeroFit.isSafe(result.box, zone: box) {
            withAnimation(.easeInOut(duration: 0.25)) { found = Found(name: name, image: result.image) }
        } else {
            giveUp(name)
        }
    }

    @MainActor private func giveUp(_ name: String?) {
        guard givenUp != name else { return }
        withAnimation(.easeInOut(duration: 0.2)) { givenUp = name }
    }

    @ViewBuilder private func crop(_ zone: Zone?, _ room: CGSize) -> some View {
        if let image = PhotoStore.image(space.beforePhoto) {
            let near: PhotoBox? = space.tileCloseUps[zoneName] ?? zone?.box
            let veils: [Zone] = space.goneAreas.filter { $0.name != zoneName }.map(\.closed)
            let tidy: TidyPhoto? = space.tidy()
            // Der Rest des Zimmers tritt zurück: So ist zu sehen, wo die Aufgabe liegt. Im aufgeräumten Beispiel ist es ohnehin klar.
            let marked: Zone? = tidy == nil ? TodayRoom.marked(zoneName, zones: space.zones) : nil
            FocusPhoto(image: image, box: near, veils: veils, tidy: tidy, marked: marked, showsAll: true,
                       height: HeroFit.cropHeight(photo: image.size, zone: near, room: room))
        } else {
            NoPhoto(kind: space.kind)
        }
    }

    /// „Zimmerecke. Offen: Stuhl links“
    private var spoken: String {
        guard !zoneName.isEmpty else { return space.name }
        let place: String? = ZoneLayout.of(space.zones).place(of: zoneName).word
        let open: String = place.map { "\(zoneName) \($0)" } ?? zoneName
        return "\(space.name). \(T("photo.a11y.open", open))"
    }
}

/// Im Dunkeln steht das Ding vor einer ruhigen mittelgrauen Fläche: Davor heben sich schwarze Stuhlbeine und helle Wolle gleich gut ab.
/// Sie beginnt hinter der Überschrift und endet hinter der Aufgabe, oben und unten ohne Kante.
private struct Backdrop: View {
    private static let wall = Color(hex: 0x62666F)
    /// So weit reicht sie über das Bild hinaus: oben bis an die Uhrzeit, in größter Schrift steht dort schon der Knopf.
    private static let below: CGFloat = 80
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Höhe des Bilds.
    let height: CGFloat

    private var above: CGFloat { typeSize.isAccessibilitySize ? 16 : 64 }

    var body: some View {
        let whole: CGFloat = above + height + Self.below
        let full: CGFloat = (above + 0.22 * height) / whole
        let end: CGFloat = (above + height - 20) / whole
        let fall: [Gradient.Stop] = Self.rise(from: 1, to: end).reversed()
        LinearGradient(stops: Self.rise(from: 0, to: full) + fall, startPoint: .top, endPoint: .bottom)
            .frame(height: whole)
            .offset(y: -above)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Weicher Anstieg von durchsichtig bis ganz grau.
    private static func rise(from: CGFloat, to: CGFloat) -> [Gradient.Stop] {
        let steps: [(part: CGFloat, opacity: Double)] = [(0, 0), (0.25, 0.16), (0.5, 0.5), (0.75, 0.84), (1, 1)]
        return steps.map { Gradient.Stop(color: wall.opacity($0.opacity), location: from + (to - from) * $0.part) }
    }
}

/// Ein freigestelltes Ding, das auf dem Boden steht.
private struct FreeThing: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let size: CGSize

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .frame(width: size.width, height: size.height)
            .photoTone(scheme)
            .background(alignment: .bottom) { ground }
            .accessibilityHidden(true)
    }

    private var ground: some View {
        let side: CGFloat = size.width * 0.9
        return disc(side: side, color: Style.onYellow.opacity(0.16))
            .scaleEffect(x: 1, y: 0.13)
            .frame(width: side, height: side * 0.13)
    }

    private func disc(side: CGFloat, color: Color) -> some View {
        Circle()
            .fill(RadialGradient(colors: [color, color.opacity(0)], center: .center, startRadius: 0, endRadius: side / 2))
            .frame(width: side, height: side)
    }
}
