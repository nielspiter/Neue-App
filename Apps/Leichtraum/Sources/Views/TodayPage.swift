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

    @State private var page: CGSize = .zero
    @State private var headHeight: CGFloat = 0
    @State private var factsHeight: CGFloat = 0

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head.background { SizeReader { headHeight = $0.height } }
                // In größter Schrift kommen Aufgabe und Knopf vor dem Bild und rollen mit.
                if isLarge { largeTask }
                NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
                    ZoneHero(space: space, zoneName: task.zone, width: page.width, height: pictureHeight)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("home.open.hint"))
                .padding(.top, TodayRoom.gap)
                facts.background { SizeReader { factsHeight = $0.height } }
            }
            .padding(.bottom, TodayRoom.end)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background { SizeReader { page = $0 } }
        .leichtPage()
        .bottomArea(isShown: !isLarge) {
            VStack(spacing: 2) {
                LimitMenu { LimitSentence(minutes: $0) }
                startButton
            }
        }
    }

    private var pictureHeight: CGFloat {
        isLarge ? 260 : TodayRoom.picture(page: page.height, head: headHeight, facts: factsHeight)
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
                LimitMenu { LimitLine(minutes: $0) }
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

    /// „Wieder Platz: Regal, Boden“. Der Platz der Zeile ist schon frei, bevor sie erscheint: So rückt nichts.
    @ViewBuilder private var freeAgain: some View {
        let reached: Set<String> = space.goneZones
        let shown: Set<String> = done.intersection(reached)
        let names: [String] = space.zones.map(\.name).filter { (shown.isEmpty ? reached : shown).contains($0) }
        if !names.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Image(systemName: "checkmark").font(.subheadline.weight(.bold)).foregroundStyle(Style.ink)
                Text(T("home.free.again", TodayRoom.short(names))).font(.body).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 6)
            .opacity(shown.isEmpty ? 0 : 1)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("home.free.again", names.joined(separator: ", ")))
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

    /// Was zwischen Überschrift und Aufgabe frei ist. Solange nicht gemessen ist, ein mittlerer Wert.
    static func picture(page: CGFloat, head: CGFloat, facts: CGFloat) -> CGFloat {
        guard page > 0, head > 0, facts > 0 else { return 300 }
        let used: CGFloat = head + gap + facts + end
        return max(least, page - used)
    }

    /// Höchstens drei Namen, dann „+2“. VoiceOver liest alle.
    static func short(_ names: [String]) -> String {
        guard names.count > 3 else { return names.joined(separator: ", ") }
        return names.prefix(3).joined(separator: ", ") + " +\(names.count - 3)"
    }
}

/// „Mein Limit: höchstens 15 Min.“ in einer Zeile über dem gelben Knopf.
struct LimitSentence: View {
    let minutes: Int

    var body: some View {
        HStack(spacing: 6) {
            Text(T("limit.lead")).foregroundStyle(Style.mute)
            Text(TimeText.most(minutes)).fontWeight(.semibold)
            Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold))
        }
        .font(.callout)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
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
        let free = CGSize(width: wide - 2 * Style.gutter, height: height)
        ZStack {
            if let picture, let size = HeroFit.size(pixels: Self.pixels(picture), room: free, display: displayScale) {
                FreeThing(image: picture, size: size).transition(.opacity)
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
            FocusPhoto(image: image, box: near, veils: veils, tidy: space.tidy(), showsAll: true,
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

/// Ein freigestelltes Ding, das auf dem Boden steht. Im Dunkeln liegt statt des Schattens ein heller Schein dahinter, sonst verschwänden
/// dunkle Teile wie Stuhlbeine im Grund.
private struct FreeThing: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let size: CGSize

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .frame(width: size.width, height: size.height)
            .photoTone(scheme)
            .background(alignment: scheme == .dark ? .center : .bottom) {
                if scheme == .dark { glow } else { ground }
            }
            .accessibilityHidden(true)
    }

    private var glow: some View {
        let side: CGFloat = max(size.width, size.height) * 1.15
        return disc(side: side, color: Color(hex: 0xF3F4F7).opacity(0.32))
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
