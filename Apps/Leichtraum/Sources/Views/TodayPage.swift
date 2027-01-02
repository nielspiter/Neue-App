import SwiftUI
import SwiftData
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`) von „Heute“, solange eine Aufgabe offen ist: das Raumfoto in voller Farbe, randlos bis unter die Uhr, mit
/// gelbem Rahmen um die Ecke, die dran ist, darunter eine Karte mit Aufgabe und Knopf. Ist nur noch eine Ecke offen und lässt sie sich sauber
/// lösen, steht sie stattdessen freigestellt und groß auf der Seite. Ein Tipp auf das Bild öffnet den Raum mit Grund und Schritten aller Aufgaben.
struct TodayPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.displayScale) private var displayScale
    let space: Space
    let task: PlanTask
    /// Die letzte offene Aufgabe überhaupt: „Noch eine Ecke, dann fertig“.
    let isLast: Bool
    /// Geschaffte Zonen, die schon genannt werden: Eine neue erscheint erst, wenn der Block darüber zu ist.
    let done: Set<String>
    /// Länge des nächsten Blocks.
    let minutes: Int
    /// Ein anderer Raum, dem nur noch das Nachher-Foto fehlt.
    let ready: Space?
    let onScan: () -> Void
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void

    private struct Found {
        let name: String
        let image: UIImage
    }

    /// Freisteller der letzten Zone aus einem eigenen Foto.
    @State private var found: Found?

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var zone: Zone? { space.zones.first { $0.name == task.zone } }

    var body: some View {
        let isAlone: Bool = TodayRoom.isLastZone(space.tasks)
        let own: UIImage? = isAlone ? zone?.cutout.flatMap { UIImage(named: $0) } : nil
        let name: String? = isAlone && own == nil ? Cutouts.name(zone?.box, photo: space.beforePhoto) : nil
        let free: UIImage? = name != nil && found?.name == name ? found?.image : nil
        ZStack {
            if let own {
                freePage(own, feet: GroundShadow.feet(zone?.cutout))
            } else if let free {
                freePage(free, feet: [])
            } else {
                photoPage
            }
        }
        .onChange(of: name, initial: true) { _, name in
            if let name, let known = Cutouts.known(name) { take(known, name) }
        }
        .task(id: name) { await search(name) }
    }

    // MARK: Freisteller der letzten Ecke

    private func take(_ cutout: Cutout, _ name: String) {
        guard found?.name != name, let box = zone?.box, HeroFit.isSafe(cutout.box, zone: box) else { return }
        guard HeroFit.isLarge(HeroFit.pixels(cutout.image), display: displayScale) else { return }
        found = Found(name: name, image: cutout.image)
    }

    /// Meist ist die Kontur gleich da. Dauert es länger, bleibt das Foto mit Rahmen bis zum nächsten Öffnen: Die Seite baut sich nicht um,
    /// während man sie liest.
    @MainActor private func search(_ name: String?) async {
        guard let name, found?.name != name, let box = zone?.box, let photo = PhotoStore.sharp(space.beforePhoto) else { return }
        let start = Date()
        guard let result = await Cutouts.find(name, box: box, photo: photo) else { return }
        guard !Task.isCancelled, Date().timeIntervalSince(start) < 0.7 else { return }
        withAnimation(.easeInOut(duration: 0.25)) { take(result, name) }
    }

    // MARK: Foto und Karte

    private var photoPage: some View {
        let image: UIImage? = PhotoStore.image(space.beforePhoto)
        let marked: Zone? = image == nil ? nil : TodayRoom.marked(task.zone, zones: space.zones)
        return PhotoCardPage(least: isLarge ? TodayRoom.leastLarge : TodayRoom.least) { page in
            guard let image else { return page.height * 0.4 }
            return PhotoStage.tallest(photo: image.size, zone: marked?.box, page: page)
        } photo: { top in
            NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
                picture(image, marked, top)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.open.hint"))
        } card: {
            VStack(alignment: .leading, spacing: 0) {
                title
                if isLarge { startButton.padding(.top, 14) }
                VStack(alignment: .leading, spacing: 4) {
                    if let now = nowLine(isNamed: marked != nil) { caption(now) }
                    freeAgain
                }
                .padding(.top, 8)
                Spacer(minLength: isLarge ? 8 : 18)
                actions
            }
        }
    }

    @ViewBuilder private func picture(_ image: UIImage?, _ marked: Zone?, _ top: CGFloat) -> some View {
        if let image {
            RoomPhoto(image: image, tidy: space.tidy(), marked: marked, top: top)
        } else {
            NoPhoto(kind: space.kind)
        }
    }

    // MARK: Letzte Ecke, freigestellt

    private func freePage(_ picture: UIImage, feet: [CGPoint]) -> some View {
        GeometryReader { page in
            ScrollView {
                StageStack(page: page.size.height) {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 4) {
                            title
                            if let now = nowLine(isNamed: false) { caption(now) }
                        }
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 8)
                        hero(picture, feet)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        if isLarge { startButton.padding(.bottom, 10) }
                        freeAgain
                        Spacer(minLength: isLarge ? 8 : 14)
                        actions
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .leichtPage()
        }
    }

    private func hero(_ picture: UIImage, _ feet: [CGPoint]) -> some View {
        GeometryReader { room in
            NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
                ZoneHero(picture: picture, feet: feet, room: room.size)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.open.hint"))
        }
        .frame(minHeight: isLarge ? TodayRoom.leastLarge : TodayRoom.least, maxHeight: .infinity)
        .padding(.top, TodayRoom.gap)
        // Im Dunkeln reicht der Lichtschein hinter Überschrift und Aufgabe.
        .zIndex(-1)
    }

    // MARK: Worte

    /// Die Aufgabe ist die Überschrift: Sie sagt, was zu tun ist.
    private var title: some View {
        PageTitle(text: task.title, size: TodayRoom.titleSize(task.title), tallest: 44, isStrong: true)
    }

    /// „Noch eine Ecke, dann fertig“ oder „Jetzt: Regal“; steht die Zone schon auf dem Schild im Foto, entfällt „Jetzt“.
    private func nowLine(isNamed: Bool) -> String? {
        if isLast { return T("home.left.last") }
        return isNamed ? nil : T("home.now", task.zone.isEmpty ? space.name : task.zone)
    }

    private func caption(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// „Schon geschafft: Regal, Boden“, ohne Haken: Der stünde neben der offenen Aufgabe und hakte scheinbar sie ab.
    /// Der Platz der Zeile ist schon frei, bevor sie erscheint: So rückt nichts.
    @ViewBuilder private var freeAgain: some View {
        let reached: Set<String> = space.goneZones
        let shown: Set<String> = done.intersection(reached)
        let names: [String] = space.zones.map(\.name).filter { (shown.isEmpty ? reached : shown).contains($0) }
        if !names.isEmpty {
            caption(T("home.done.zones", TodayRoom.short(names)))
                .opacity(shown.isEmpty ? 0 : 1)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("home.done.zones", names.joined(separator: ", ")))
                .accessibilityHidden(shown.isEmpty)
        }
    }

    /// „Zimmerecke. Offen: Stuhl links“
    private var spoken: String {
        guard !task.zone.isEmpty else { return space.name }
        let place: String? = ZoneLayout.of(space.zones).place(of: task.zone).word
        let open: String = place.map { "\(task.zone) \($0)" } ?? task.zone
        return "\(space.name). \(T("photo.a11y.open", open))"
    }

    // MARK: Knöpfe

    private var startButton: some View {
        Button { onStart(space) } label: {
            Text(isLarge ? T("home.start.short", minutes) : startText(minutes)).frame(minHeight: CameraCircle.side)
        }
        .buttonStyle(.yellow)
    }

    /// In beiden Fassungen gleich und an derselben Stelle. In größter Schrift steht der gelbe Knopf schon weiter oben.
    private var actions: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge {
                HStack(spacing: 10) {
                    startButton
                    CameraCircle(action: onScan)
                }
                .padding(.bottom, 6)
            }
            links.dynamicTypeSize(...DynamicTypeSize.accessibility2)
            if let ready {
                Button { onAfter(ready) } label: { ValueRow(title: T("home.after.row", ready.name), symbol: "camera") }
                    .buttonStyle(.plain)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            if isLarge {
                Button(action: onScan) { Label(T("home.camera.short"), systemImage: "camera") }
                    .buttonStyle(.soft)
                    .padding(.top, 16)
                    .padding(.bottom, 16)
            }
        }
    }

    /// „Dauer ändern“ links, „8 weitere Aufgaben“ rechts; passt das nicht nebeneinander, untereinander.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                duration
                Spacer(minLength: 16)
                moreTasks
            }
            VStack(alignment: .leading, spacing: 0) {
                duration
                moreTasks
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var duration: some View {
        LimitMenu(namesMost: true) { _ in TodayLink(text: T("limit.change"), symbol: "chevron.down") }
    }

    /// Sind noch mehr Aufgaben offen, führt eine Zeile zu allen.
    @ViewBuilder private var moreTasks: some View {
        let others: Int = space.openTasks - 1
        if others > 0 {
            NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
                TodayLink(text: others == 1 ? T("home.more.one") : T("home.more.many", others), symbol: "chevron.right")
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.open.hint"))
        }
    }
}

/// Kräftige Worte mit Winkel: zum Antippen, aber ohne Fläche, damit der gelbe Knopf führt.
private struct TodayLink: View {
    let text: String
    let symbol: String

    var body: some View {
        HStack(spacing: 6) {
            Text(text).font(.callout.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.6)
            Image(systemName: symbol).font(.footnote.weight(.bold)).accessibilityHidden(true)
        }
        .foregroundStyle(Style.ink)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// Maße der Seite. Reine Rechnung (getestet).
enum TodayRoom {
    static let gap: CGFloat = 8
    /// Niedriger wird das Bild nicht; dann rollt die Seite.
    static let least: CGFloat = 160
    /// Dasselbe in den Bedienungshilfen-Größen: Dort zählt, dass der Knopf im ersten Blick steht.
    static let leastLarge: CGFloat = 120

    /// Höchstens drei Namen, dann „+2“. VoiceOver liest alle.
    static func short(_ names: [String]) -> String {
        guard names.count > 3 else { return names.joined(separator: ", ") }
        return names.prefix(3).joined(separator: ", ") + " +\(names.count - 3)"
    }

    /// Eine lange Aufgabe steht kleiner, damit dem Bild genug Platz bleibt.
    static func titleSize(_ title: String) -> CGFloat { title.count > 34 ? 27 : 31 }

    /// „Noch eine Ecke, dann fertig“ steht nur da, wenn es stimmt: eine offene hier, schon etwas geschafft und auch in keinem anderen Raum eine offene.
    static func isLast(_ tasks: [PlanTask], othersOpen: Bool) -> Bool {
        let open: Int = tasks.filter { !$0.isDone }.count
        return open == 1 && tasks.count > 1 && !othersOpen
    }

    /// Nur noch eine Zone hat offene Aufgaben: Sie darf freigestellt und groß stehen. Sonst zeigt das Foto, welche Ecke gemeint ist.
    static func isLastZone(_ tasks: [PlanTask]) -> Bool { Set(tasks.filter { !$0.isDone }.map(\.zone)).count == 1 }

    /// Die Zone, die im Foto hervortritt. `nil`, wenn die App ihre Lage nicht kennt oder die Zone ohnehin das ganze Foto ist.
    static func marked(_ name: String, zones: [Zone]) -> Zone? {
        guard ZoneLayout.of(zones) != .whole, let zone = zones.first(where: { $0.name == name }), let box = zone.box else { return nil }
        return box.width > 0.9 && box.height > 0.9 ? nil : zone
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

    /// Reichen die Bildpunkte auch für die größte Fläche? Dann reichen sie für jede kleinere.
    static func isLarge(_ pixels: CGSize, display: CGFloat) -> Bool {
        size(pixels: pixels, room: CGSize(width: 400, height: 400), display: display) != nil
    }

    static func pixels(_ image: UIImage) -> CGSize {
        CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
    }
}

/// Die letzte offene Zone, freigestellt und so groß, wie Platz ist.
struct ZoneHero: View {
    @Environment(\.displayScale) private var displayScale
    @Environment(\.colorScheme) private var scheme
    let picture: UIImage
    let feet: [CGPoint]
    let room: CGSize

    var body: some View {
        // Im Dunkeln bleibt oben und unten Luft für den Lichtschein.
        let edge: CGFloat = scheme == .dark ? 16 : 0
        let free = CGSize(width: room.width - 2 * Style.gutter, height: room.height - 2 * edge)
        ZStack {
            if let size = HeroFit.size(pixels: HeroFit.pixels(picture), room: free, display: displayScale) {
                FreeThing(image: picture, size: size, feet: feet)
                    .background { if scheme == .dark { Glow(thing: size, room: room) } }
            }
        }
        .frame(width: room.width, height: room.height)
        .contentShape(Rectangle())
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
