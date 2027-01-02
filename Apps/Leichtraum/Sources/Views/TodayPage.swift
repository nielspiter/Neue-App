import SwiftUI
import SwiftData
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`) von „Heute“, solange eine Aufgabe offen ist: Was gerade dran ist, liegt freigestellt und groß auf der
/// Seite. Oben steht, was zu tun ist, darunter klein, wie weit es noch ist. Geschaffte Zonen stehen in einer Zeile unter dem Bild. Ein Tipp auf das Bild öffnet den Raum mit Grund und Schritten aller Aufgaben.
struct TodayPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let space: Space
    let task: PlanTask
    /// Unter der Aufgabe: „Noch eine Ecke, dann fertig“ oder „Jetzt: Regal“. `nil`, wenn das Schild im Foto die Zone schon nennt.
    let line: String?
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
                    // In größter Schrift kommt auch der Knopf vor dem Bild und rollt mit.
                    if isLarge { largeStart }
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
        // Im Dunkeln reicht der Lichtschein hinter Überschrift und Aufgabe.
        .zIndex(-1)
    }

    /// Die Aufgabe ist die Überschrift: Sie sagt, was zu tun ist.
    private var head: some View {
        let size: CGFloat = TodayRoom.titleSize(task.title)
        return VStack(alignment: .leading, spacing: 4) {
            if isLarge {
                PageTitle(text: task.title, size: size, tallest: 44).padding(.horizontal, Style.gutter).padding(.top, 8)
            } else {
                PageHeader(title: task.title, size: size, tallest: 44) { RoundButton(symbol: "camera", label: T("home.camera.new"), action: onScan) }
            }
            if let line {
                Text(line).font(.body).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, Style.gutter)
            }
        }
    }

    private var startButton: some View {
        Button { onStart(space) } label: { Text(isLarge ? T("home.start.short", minutes) : startText(minutes)) }
            .buttonStyle(.yellow)
    }

    private var largeStart: some View {
        VStack(spacing: 4) {
            startButton
            LimitMenu(namesMost: true) { _ in LimitLink() }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 12)
    }

    // MARK: Unter dem Bild

    private var facts: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Eine Zeile: Sind noch mehrere offen, nennt sie den Stand und führt zu allen, sonst nennt sie das Geschaffte.
            if space.openTasks > 1 { allTasks } else { freeAgain }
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
        .padding(.top, isLarge ? 16 : 8)
    }

    /// „Schon geschafft: Regal, Boden“, ohne Haken: Der stünde direkt unter dem Bild der offenen Aufgabe und hakte scheinbar sie ab.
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

    /// „Geschafft: 1 von 9 Aufgaben“; ist noch nichts geschafft, „Offene Aufgaben: 9“.
    private var progress: String {
        let all: Int = space.tasks.count
        let reached: Int = all - space.openTasks
        return reached > 0 ? T("home.progress", reached, all) : T("home.open.tasks", space.openTasks)
    }

    /// Sind noch mehr Aufgaben offen, führt eine Zeile zu allen.
    private var allTasks: some View {
        NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
            HStack(spacing: 6) {
                Text(progress).font(.body)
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

    /// Eine lange Aufgabe steht kleiner, damit dem Bild genug Platz bleibt.
    static func titleSize(_ title: String) -> CGFloat { title.count > 34 ? 28 : 34 }

    /// „Noch eine Ecke, dann fertig“ steht nur da, wenn es stimmt: eine offene hier, schon etwas geschafft und auch in keinem anderen Raum eine offene.
    static func isLast(_ tasks: [PlanTask], othersOpen: Bool) -> Bool {
        let open: Int = tasks.filter { !$0.isDone }.count
        return open == 1 && tasks.count > 1 && !othersOpen
    }

    /// Die Zone, die im Foto hervortritt. `nil`, wenn die App ihre Lage nicht kennt oder die Zone ohnehin das ganze Foto ist.
    static func marked(_ name: String, zones: [Zone]) -> Zone? {
        guard ZoneLayout.of(zones) != .whole, let zone = zones.first(where: { $0.name == name }), let box = zone.box else { return nil }
        return box.width > 0.9 && box.height > 0.9 ? nil : zone
    }

    /// Nennt schon das Schild im Foto die Zone? Dann entfällt „Jetzt: Regal“ darüber. Ein mitgelieferter Freisteller trägt kein Schild.
    static func isNamedInPhoto(_ name: String, zones: [Zone], hasPhoto: Bool) -> Bool {
        guard hasPhoto, let zone = marked(name, zones: zones) else { return false }
        return zone.cutout == nil
    }

    /// Der sichtbare Teil der Zone als geschlossener Umriss: Wo sie über den Rand hinausgeht, läuft er knapp innen am Bildrand entlang.
    static func outline(_ zone: Path, frame: CGSize) -> Path {
        let inner: CGRect = CGRect(origin: .zero, size: frame).insetBy(dx: 5, dy: 5)
        return zone.intersection(Path(roundedRect: inner, cornerRadius: 10))
    }

    /// Die Mitte dessen, was von der Zone im Ausschnitt zu sehen ist. `nil`, wenn sie ganz außerhalb liegt.
    static func spot(_ zone: CGRect, frame: CGSize) -> CGPoint? {
        let seen: CGRect = zone.intersection(CGRect(origin: .zero, size: frame))
        guard !seen.isNull, seen.width > 1, seen.height > 1 else { return nil }
        return CGPoint(x: seen.midX, y: seen.midY)
    }

    /// Platz des Schilds: neben der Stelle zur freieren Seite und etwas darunter, unten am Rand darüber. Es liegt ganz im Bild und nie auf der Stelle.
    static func flag(_ spot: CGPoint, size: CGSize, frame: CGSize) -> CGRect {
        let edge: CGFloat = 12, away: CGFloat = 30
        let drop: CGFloat = size.height / 2 + 22
        let wanted: CGFloat = spot.x > frame.width / 2 ? spot.x - away - size.width : spot.x + away
        let x: CGFloat = max(edge, min(wanted, frame.width - edge - size.width))
        let isLow: Bool = spot.y + drop + size.height / 2 > frame.height - edge
        let middle: CGFloat = isLow ? spot.y - drop : spot.y + drop
        return CGRect(x: x, y: middle - size.height / 2, width: size.width, height: size.height)
    }
}

/// „Dauer ändern“ unter dem gelben Knopf, in Textgröße und Tinte, aber ohne Fläche. Die Zahl steht erst im Menü: Auf der Seite führt die Zeit auf dem Knopf.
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
        // Im Dunkeln bleibt oben und unten Luft für den Lichtschein.
        let edge: CGFloat = scheme == .dark ? 16 : 0
        let free = CGSize(width: wide - 2 * Style.gutter, height: height - 2 * edge)
        ZStack {
            if let picture, let size = HeroFit.size(pixels: Self.pixels(picture), room: free, display: displayScale) {
                FreeThing(image: picture, size: size, feet: own == nil ? [] : GroundShadow.feet(zone?.cutout))
                    .frame(width: wide, height: height)
                    .background { if scheme == .dark { Glow(thing: size, room: CGSize(width: wide, height: height)) } }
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
            // Das Foto bleibt in voller Farbe, ein gelber Umriss und ein Schild zeigen die Zone: So ist zu sehen, welche Stelle gemeint ist.
            let marked: Zone? = TodayRoom.marked(zoneName, zones: space.zones)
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

/// Im Dunkeln liegt hinter dem Ding ein weicher, runder Lichtschein: Davor sind schwarze Stuhlbeine und dunkle Kleidung zu sehen.
/// Er läuft nach allen Seiten ohne Kante in den Seitengrund aus.
private struct Glow: View {
    private static let light = Color(hex: 0x7C828E)
    let thing: CGSize
    let room: CGSize

    var body: some View {
        let size: CGSize = HeroGlow.size(thing: thing, room: room)
        let stops: [Gradient.Stop] = HeroGlow.fall.map { Gradient.Stop(color: Self.light.opacity($0.opacity), location: $0.place) }
        EllipticalGradient(stops: stops, center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(width: size.width, height: size.height)
            .offset(y: HeroGlow.drop(thing: thing))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Größe und Verlauf des Lichtscheins. Reine Rechnung (getestet).
enum HeroGlow {
    /// Reicht ringsum über das Ding hinaus; ein flaches Ding bekommt trotzdem einen runden Schein.
    static func size(thing: CGSize, room: CGSize) -> CGSize {
        let tall: CGFloat = max(1.4 * thing.height, min(thing.width, room.height))
        return CGSize(width: 1.4 * room.width, height: tall)
    }

    /// Etwas tiefer als die Mitte: Unten stehen die dunklen Beine.
    static func drop(thing: CGSize) -> CGFloat { 0.08 * thing.height }

    /// In der Mitte gleichmäßig, dann als halbe Kosinuswelle bis ganz durchsichtig: ohne Knick und ohne Band.
    static let fall: [(place: CGFloat, opacity: Double)] = {
        let flat: Double = 0.4, peak: Double = 0.8
        let steps: [Double] = (0...10).map { Double($0) / 10 }
        return steps.map { step in
            let opacity: Double = peak * (cos(Double.pi * step) + 1) / 2
            return (place: CGFloat(flat + (1 - flat) * step), opacity: max(0, opacity))
        }
    }()
}

/// Ein freigestelltes Ding, das auf dem Boden steht.
private struct FreeThing: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let size: CGSize
    let feet: [CGPoint]

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .frame(width: size.width, height: size.height)
            .photoTone(scheme)
            .background { ground }
            .accessibilityHidden(true)
    }

    /// Ein weicher Schatten auf dem Boden und je Fuß ein kleiner genau dort, wo er aufsteht.
    private var ground: some View {
        let wide: CGRect = GroundShadow.wide(size, feet: feet)
        return ZStack {
            disc(wide, opacity: 0.18)
            ForEach(feet.indices, id: \.self) { index in
                disc(GroundShadow.contact(size, foot: feet[index]), opacity: 0.45)
            }
        }
        .frame(width: size.width, height: size.height)
    }

    private func disc(_ place: CGRect, opacity: Double) -> some View {
        let color: Color = Style.onYellow
        let light = EllipticalGradient(colors: [color.opacity(opacity), color.opacity(0)], center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
        return Rectangle().fill(light)
            .frame(width: place.width, height: place.height)
            .position(x: place.midX, y: place.midY)
    }
}

/// Wo der Schatten liegt. Reine Rechnung (getestet).
enum GroundShadow {
    /// Wo die Füße des mitgelieferten Stuhls aufstehen, als Anteil von Breite und Höhe des Bildes.
    static func feet(_ cutout: String?) -> [CGPoint] {
        guard cutout == "zone-stuhl" else { return [] }
        return [CGPoint(x: 0.07, y: 0.999), CGPoint(x: 0.184, y: 0.821), CGPoint(x: 0.761, y: 0.992)]
    }

    /// Der weiche Schatten: bei bekannten Füßen zwischen ihnen, sonst genau auf der Unterkante des Dings.
    static func wide(_ size: CGSize, feet: [CGPoint]) -> CGRect {
        let width: CGFloat = size.width * (feet.isEmpty ? 0.9 : 1)
        let height: CGFloat = feet.isEmpty ? min(width * 0.1, 24) : size.height * 0.17
        let left: CGFloat = feet.map(\.x).min() ?? 0.5
        let right: CGFloat = feet.map(\.x).max() ?? 0.5
        let x: CGFloat = size.width * (left + right) / 2
        let y: CGFloat = size.height * (feet.isEmpty ? 1 : 0.945)
        return CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height)
    }

    static func contact(_ size: CGSize, foot: CGPoint) -> CGRect {
        let width: CGFloat = size.width * 0.15
        let height: CGFloat = size.height * 0.024
        return CGRect(x: size.width * foot.x - width / 2, y: size.height * foot.y - height / 2, width: width, height: height)
    }
}
