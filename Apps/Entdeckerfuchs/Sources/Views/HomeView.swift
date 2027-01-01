import SwiftUI
import SwiftData
import PhotoCore

/// Start: die Aufgabe des Tages, darunter der Fuchsbau. Der Fuchs streckt sich aus dem Eingang, in der Kammer neben ihm
/// liegen die zwei neuesten Funde. Ein großer Knopf macht das Foto.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var reader = ReadAloud()
    @State private var waiting: [URL] = []
    @State private var today = Date()
    @ScaledMetric(relativeTo: .largeTitle) private var taskSize: CGFloat = 40
    /// Etwas liegt gerade darüber. Danach kann ein wartendes Foto dazugekommen oder weg sein.
    var isCovered = false
    /// Mit einem Foto, das ohne Internet gewartet hat, sonst `nil`.
    let onDiscover: (URL?) -> Void
    let onParents: () -> Void

    private var mission: Mission { Mission.today(today) }
    /// Der Fund, der die Aufgabe von heute erfüllt hat.
    private var solution: Find? {
        finds.first { Calendar.current.isDate($0.date, inSameDayAs: today) && mission.isMet(by: $0) }
    }
    private var asleep: Bool { ShotArgs.flag("shotAsleep") || !core.purchases.hasAccess && DailyAllowance.left(now: today) == 0 }

    var body: some View {
        let solution = self.solution
        // Erste Zeile groß, die zweite (immer mit einem Erwachsenen, nur anschauen) klein darunter.
        let speech = solution == nil ? mission.spoken : [T("home.mission.done")]
        GeometryReader { proxy in
            if typeSize.isAccessibilitySize {
                bigPage(speech, solution, size: proxy.size)
            } else if LookVariant.isBold(lookRaw, typeSize) {
                BoldStart(speech: speech, dot: solution == nil ? mission.dotColor : nil, finds: others(than: solution, limit: 3),
                          solution: solution, asleep: asleep, waiting: waiting, reader: reader, size: proxy.size,
                          onDiscover: onDiscover, onParents: onParents)
            } else {
                page(speech, solution, size: proxy.size)
            }
        }
        .background { SkyAndEarth() }
        .topBar(.burrowSky)
        .followsTheDay($today)
        .onAppear(perform: readWaiting)
        .onChange(of: isCovered) { _, covered in
            if !covered { readWaiting() }
        }
        .onDisappear { reader.stop() }
    }

    private func readWaiting() {
        waiting = ShotArgs.flag("shotWaiting") ? [URL(fileURLWithPath: "/1.jpg"), URL(fileURLWithPath: "/2.jpg")] : PendingPhotos.all()
    }

    private func page(_ speech: [String], _ solution: Find?, size: CGSize) -> some View {
        // Kopfzeile, Aufgabe, „Vorlesen“ und Knöpfe haben feste Plätze, der Bau bekommt den Rest.
        let rest = size.height - (speech.count > 1 ? 342 : 312) - (waiting.isEmpty ? 0 : 64)
        let k = min(1.15, max(0.55, rest / BurrowScene.height))
        return VStack(spacing: 0) {
            PageHeader(onParents: onParents)
            VStack(alignment: .leading, spacing: 14) {
                Text(speech[0])
                    .font(.system(size: taskSize, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.foxInk)
                    .lineLimit(3)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .accessibilityAddTraits(.isHeader)
                if speech.count > 1 { rule(speech[1]) }
                ReadCapsule(reader: reader, parts: speech.map { .init($0) })
            }
            .frame(height: speech.count > 1 ? 188 : 158)
            .padding(.horizontal, 20)
            .zIndex(1)
            Spacer(minLength: 0)
            BurrowScene(finds: others(than: solution), solution: solution, asleep: asleep, width: size.width, k: k)
            VStack(spacing: 8) { buttons }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 20)
                .background(Color.earth)
        }
        .background(Color.burrowSky)
    }

    /// Sehr große Schrift: Alles rollt, nur der Knopf bleibt stehen.
    private func bigPage(_ speech: [String], _ solution: Find?, size: CGSize) -> some View {
        // Kopfzeile, Aufgabe (höchstens drei Zeilen), „Vorlesen“ und Knopf brauchen zusammen 474 Punkt, der Schutzsatz 60. Der Bau bekommt den Rest:
        // So stehen auch Füße und Schwanz des Fuchses über dem Knopf.
        let rest = size.height - (speech.count > 1 ? 534 : 474) - (waiting.isEmpty ? 0 : 72)
        let k = min(0.7, max(0.45, rest / BurrowScene.height))
        return VStack(spacing: 0) {
            PageHeader(onParents: onParents)
            ScrollView {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(speech[0])
                            .font(.fox(.largeTitle, .heavy))
                            .foregroundStyle(Color.foxInk)
                            .lineLimit(3)
                            .minimumScaleFactor(0.5)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        if speech.count > 1 { rule(speech[1]) }
                        ReadCapsule(reader: reader, parts: speech.map { .init($0) })
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                    BurrowScene(finds: others(than: solution), solution: solution, asleep: asleep, width: size.width, k: k, bigFinds: true)
                    Color.earth.frame(height: 28)
                }
                .background(Color.burrowSky)
                .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -399) }
            }
            // Ist der Inhalt kürzer als der Platz, geht darunter die Erde weiter, nicht der Himmel.
            .background(Color.earth)
            .scrollIndicators(.hidden)
            EarthFooter(spacing: 8) { buttons }
        }
        .background(Color.burrowSky)
    }

    /// Der Satz unter jeder Aufgabe.
    private func rule(_ text: String) -> some View {
        Text(text)
            .font(.fox(.footnote, .bold))
            .foregroundStyle(Color.foxInk)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var buttons: some View {
        let big = typeSize.isAccessibilitySize
        Button { onDiscover(nil) } label: {
            PhotoLabel(text: big ? T("home.go.short") : T("home.go"))
        }
        .buttonStyle(FoxButtonStyle())
        .accessibilityLabel(T("home.go"))
        if let first = waiting.first {
            Button(T("home.waiting", waiting.count)) { onDiscover(first) }
                .buttonStyle(SkyButtonStyle(onEarth: true))
        }
    }

    private func others(than solution: Find?, limit: Int = 2) -> [Find] {
        Array(finds.filter { $0.persistentModelID != solution?.persistentModelID }.prefix(limit))
    }
}

/// Der Bau auf der Startseite: Wiese mit Eingang, Gang und Kammer. Entwurfsmaß 393 × 400, `k` staucht ihn auf kleinen iPhones.
struct BurrowScene: View {
    static let height: CGFloat = 400

    let finds: [Find]
    let solution: Find?
    let asleep: Bool
    let width: CGFloat
    let k: CGFloat
    /// Sehr große Schrift: Überschrift in einer Zeile, darunter die Funde, soweit neben dem Fuchs Platz ist.
    var bigFinds = false

    private var hill: Hill { Hill(left: 142, top: 102, right: 128, peak: 0.618).scaled(k) }
    private var entrance: CGFloat { width * 0.618 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Meadow(hill: hill, tufts: [0.036, 0.107, 0.234, 0.916, 0.967])
            ChamberBackground(seed: 4)
                .frame(width: width - 24, height: 192 * k)
                .offset(x: 12, y: 208 * k)
            Tunnel(width: 98 * k, gap: 124 * k - 2 * TunnelShape.overlap, mouthTop: false)
                .offset(x: entrance - 49 * k - 24, y: 102 * k - 4)
                .frame(width: width, height: Self.height * k, alignment: .topLeading)
                // Der Gang beginnt erst unter dem Gras: Die Wiese läuft hinter dem Fuchs weiter.
                .mask { HillGround(hill: hill) }
            Meadow(hill: hill, tufts: [], fill: .none)
            chamberContent
            if let solution { found(solution) }
            if asleep {
                FoxView(pose: .curl, width: 176 * k)
                    .offset(x: width - 40 - 176 * k, y: 272 * k)
            } else {
                FoxPeek(scale: k)
                    .offset(x: entrance - FoxPeek.rim.x * k, y: (112 - FoxPeek.rim.y) * k)
            }
        }
        .frame(width: width, height: Self.height * k, alignment: .topLeading)
    }

    private var chamberContent: some View {
        let oneLine = bigFinds && !finds.isEmpty
        let captionHeight: CGFloat = oneLine ? 26 : (bigFinds ? 110 : 44) * k
        let findHeight: CGFloat = bigFinds ? max(36, min(84, 130 * k - 30)) : 84 * k
        return VStack(alignment: .leading, spacing: oneLine ? 4 : 8 * k) {
            Text(finds.isEmpty ? T("home.empty") : T("home.recent"))
                .font(.fox(.callout, .heavy))
                .foregroundStyle(Color.foxInk)
                .lineLimit(oneLine ? 1 : bigFinds ? 3 : 2)
                .minimumScaleFactor(oneLine ? 0.4 : 0.6)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.leading, 6)
                .frame(maxWidth: .infinity, maxHeight: captionHeight, alignment: .leading)
            HStack(spacing: 6) {
                ForEach(finds) { find in
                    FindSticker(find: find, size: bigFinds ? min(72, 120 * k) : 66 * k, standing: true, tall: findHeight)
                        .accessibilityElement()
                        .accessibilityLabel(find.shownName)
                }
            }
            .padding(.bottom, DenFloor.height)
            .background(alignment: .bottom) { if !finds.isEmpty { DenFloor() } }
        }
        .frame(width: max(60, entrance - 62 * k - 12 - 34), height: 150 * k, alignment: .topLeading)
        .offset(x: 34, y: 232 * k)
    }

    /// Die Lösung der Aufgabe liegt auf der Wiese neben dem Eingang.
    private func found(_ find: Find) -> some View {
        let x = width * 0.2
        return FindSticker(find: find, size: 84 * k, standing: true)
            .accessibilityElement()
            .accessibilityLabel(find.shownName)
            .offset(x: x - 42 * k, y: hill.height(at: x, width: width) - 78 * k)
    }
}
