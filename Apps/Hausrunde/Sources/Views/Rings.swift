import SwiftUI
import UIKit
import PhotoCore

/// Was gezeichnet wird, ohne die Strecke selbst: Daran erkennt `RingStore`, ob das Bild schon gerechnet ist.
struct RingPlan: Equatable {
    /// Runde und Stand ihrer Strecke.
    var id: String
    var count: Int
    /// Platz der Bestzeit, 0 = ältester Lauf.
    var best: Int?
    var style: RingStyle
    var verdicts: [RouteVerdict] = []
    var most: [Bool] = []
    var reversed = false

    init(id: String, count: Int, best: Int?, style: RingStyle, verdicts: [RouteVerdict] = [], most: [Bool] = [], reversed: Bool = false) {
        self.id = id; self.count = count; self.best = best; self.style = style; self.verdicts = verdicts; self.most = most; self.reversed = reversed
    }

    /// `runs`: neueste zuerst, wie überall.
    @MainActor init(route: HomeRoute, runs: [Activity], best: Activity?, style: RingStyle) {
        self.init(id: Self.id(of: route), count: runs.count, best: runs.firstIndex { $0.id == best?.id }.map { runs.count - 1 - $0 }, style: style)
    }

    @MainActor static func id(of route: HomeRoute) -> String { "\(route.id.uuidString) \(route.length) \(route.shapeData?.count ?? 0)" }

    func key(_ size: CGSize) -> String {
        let place = best.map { String($0) } ?? "-"
        let look = "\(style.gap) \(style.round) \(style.margin) \(style.leads)"
        return "\(id) \(count) \(place) \(look) \(Int(size.width))x\(Int(size.height)) \(verdicts.hashValue) \(most.hashValue) \(reversed)"
    }
}

/// Gerechnete Ringe, einmal je Runde und Größe: „Heute“ zeichnet öfter neu, als ein Lauf dazukommt, und die Liste rollt.
@MainActor enum RingStore {
    private static var kept: [String: RingPicture] = [:]
    private static var order: [String] = []
    private static let most = 80

    static func picture(_ key: String) -> RingPicture? { kept[key] }

    static func load(_ key: String, plan: RingPlan, size: CGSize, shape: [GeoPoint]) async -> RingPicture {
        if let known = kept[key] { return known }
        let made: RingPicture
        if DemoData.requested {
            // Bildschirmfotos warten nicht auf ein zweites Bild.
            made = make(plan, size, shape)
        } else {
            made = await Task.detached(priority: .userInitiated) { make(plan, size, shape) }.value
        }
        keep(made, for: key)
        return made
    }

    nonisolated private static func make(_ plan: RingPlan, _ size: CGSize, _ shape: [GeoPoint]) -> RingPicture {
        RingPicture.make(shape: shape, size: size, count: plan.count, best: plan.best, style: plan.style, verdicts: plan.verdicts, most: plan.most,
                         reversed: plan.reversed)
    }

    /// Alles, was eine Ansicht der Reihe nach zeigt: das fertige Bild, wenn es da ist, sonst erst nur die Strecke, dann die Ringe. Wird sie unterbrochen
    /// (anderer Reiter), rechnet das Bild zu Ende; beim nächsten Mal steht es sofort da.
    static func deliver(_ key: String, plan: RingPlan, size: CGSize, isEmpty: Bool, shape: () -> [GeoPoint]?, show: (RingPicture) -> Void) async {
        if let known = kept[key] { return show(known) }
        // `nil`: Die Runde wurde gerade gelöscht.
        guard let points = shape() else { return }
        if isEmpty { show(RingPicture.make(shape: points, size: size, count: plan.count, best: plan.best, style: plan.style, ringsToo: false)) }
        let ready = await load(key, plan: plan, size: size, shape: points)
        guard !Task.isCancelled else { return }
        show(ready)
    }

    private static func keep(_ picture: RingPicture, for key: String) {
        if kept[key] == nil { order.append(key) }
        kept[key] = picture
        while order.count > most { kept[order.removeFirst()] = nil }
    }
}

/// Holt das gerechnete Bild. Bis es da ist, steht nur die Strecke da.
struct RingLoader<Content: View>: View {
    let plan: RingPlan
    let size: CGSize
    let shape: () -> [GeoPoint]?
    @ViewBuilder let content: (RingPicture) -> Content
    @State private var made: RingPicture?

    var body: some View {
        let key = plan.key(size)
        ZStack {
            Color.clear
            if let picture = RingStore.picture(key) ?? made { content(picture) }
        }
        .task(id: key) {
            guard size.width > 40, size.height > 40 else { return }
            await RingStore.deliver(key, plan: plan, size: size, isEmpty: made == nil, shape: shape) { made = $0 }
        }
    }
}

/// Ein Wort rechts neben den Ringen mit einem Strich zu seinem Ring: „Bestzeit“ über „39:43“, „zuletzt“ über „+36 s“.
struct RingWord: Equatable {
    var title: String
    var value: String
    var isSlower = false
    /// Gehört zum grünen Ring, sonst zum äußersten oder zum gewählten.
    var isBest: Bool

    @MainActor static func words(best: Activity?, last: Activity?, on route: HomeRoute, bestOnly: Bool = false) -> [RingWord] {
        var out: [RingWord] = []
        if let best { out.append(RingWord(title: T("routes.best"), value: RouteMath.durationText(best.moving), isBest: true)) }
        guard !bestOnly, let last, last.id != best?.id else { return out }
        let title = T("routes.last", "").trimmingCharacters(in: .whitespaces)
        let fit = Library.fit(last, on: route)
        if fit == .whole, let best {
            let gap = RouteMath.shownGap(last.moving, best.moving)
            out.append(RingWord(title: title, value: Units.gap(gap), isSlower: gap > 0, isBest: false))
        } else if let note = Self.note(fit) {
            out.append(RingWord(title: title, value: note, isBest: false))
        }
        return out
    }

    /// Statt „zuletzt“ der gewählte Lauf: „4. Dez.“ über „+1:20“. War er nicht die ganze Runde, steht da, warum, und passt das nicht, seine Zeit.
    @MainActor static func chosen(_ run: Activity, best: Activity?, on route: HomeRoute, width: CGFloat, size: CGFloat) -> RingWord {
        let title = run.start.formatted(.appDate.day().month(.abbreviated)), time = RouteMath.durationText(run.moving)
        let fit = Library.fit(run, on: route)
        if fit == .whole, let best {
            let gap = RouteMath.shownGap(run.moving, best.moving)
            return RingWord(title: title, value: run.id == best.id ? time : Units.gap(gap), isSlower: gap > 0, isBest: run.id == best.id)
        }
        let word = Self.note(fit) ?? time
        return RingWord(title: title, value: TextWidth.of(word, "Jost-SemiBold", size * 0.75) <= width ? word : time, isBest: false)
    }

    /// „zuletzt kürzer“ ohne das erste Wort, das schon darüber steht.
    static func note(_ fit: RouteFit) -> String? {
        let key: String
        switch fit {
        case .whole: return nil
        case .shorter: key = "routes.last.short"
        case .longer: key = "routes.last.long"
        case .other: key = "routes.last.other"
        }
        let parts = T(key).split(separator: " ", maxSplits: 1)
        return parts.last.map { String($0) }
    }

    /// Höhen der Werte (Mitte): die Bestzeit bei 30 % der Bildhöhe, zuletzt bei 76 %, beide innerhalb der Ringe und nie übereinander.
    static func heights(count: Int, height: CGFloat, block: CGFloat, top: CGFloat, bottom: CGFloat) -> [CGFloat] {
        guard count > 1 else { return [max(top + 14, min(height * 0.3, (top + bottom) / 2), block * 0.72)] }
        let first = max(top + 14, height * 0.3, block * 0.8), second = min(bottom - 14, height * 0.76)
        guard second - first < block + 8 else { return [first, second] }
        let middle = (first + second) / 2 + 6
        return [middle - block / 2 - 4, middle + block / 2 + 4]
    }
}

/// Zeichnet die Strecke mit ihren Ringen und den Wörtern daneben.
struct RingDrawing: View, Animatable {
    /// So lange (s) läuft ein neuer Ring einmal um die Runde.
    static let lap = 1.2

    let picture: RingPicture
    /// 0…1: Wie weit der neueste Ring schon herum ist.
    var grow = 1.0
    var words: [RingWord] = []
    /// Linke Kante der Wörter und ihre Schriftgrößen.
    var wordsAt: CGFloat = 0
    /// Breite ihrer Spalte; 0 = so breit wie nötig.
    var wordsWidth: CGFloat = 0
    var titleSize: CGFloat = 14
    var valueSizes: [CGFloat] = []
    /// Name des Kilometers, den der Satz nennt („km 6“), außen neben seinem Stück.
    var mark: String?
    /// „Bestzeit“ mit einem Strich zu ihrem Ring, außen neben der Runde.
    var bestName: String?
    var bestSize: CGFloat = 13
    /// Der gewählte Lauf (0 = ältester): Sein Ring steht kräftig in Tinte, die anderen treten zurück; Grün bleibt.
    var chosen: Int?

    var animatableData: Double {
        get { grow }
        set { grow = newValue }
    }

    var body: some View {
        Canvas { ctx, size in
            var ctx = ctx
            let light = ctx.environment.colorScheme == .light
            if !picture.style.leads { ctx.translateBy(x: (size.width - picture.size.width) / 2, y: (size.height - picture.size.height) / 2) }
            rings(ctx, light: light)
            track(ctx)
            stems(ctx)
            let named = name(ctx)
            best(ctx, beside: named)
            runner(ctx)
        }
        .accessibilityHidden(true)
    }

    private func closed(_ points: [CGPoint]) -> Path {
        var path = Path()
        path.addLines(points)
        path.closeSubpath()
        return path
    }

    private func rings(_ ctx: GraphicsContext, light: Bool) {
        let style = picture.style
        for (i, old) in picture.core.enumerated() {
            let isTen = i < picture.tens
            var ctx = ctx
            if chosen != nil { ctx.opacity = 0.45 }
            ctx.stroke(closed(old), with: .color(isTen ? S.tens : S.ring), style: Self.round(isTen ? 1.6 : style.ring))
        }
        for ring in picture.rings {
            // Der neueste Ring läuft einmal um die Runde.
            let path = ring.isNewest && grow < 1 ? grown(ring) : closed(ring.points)
            if ring.isBest {
                let width = (ring.isNewest ? style.newestBest : style.best) + (ring.place == chosen ? 1.5 : 0)
                if style.hasEdge, light { ctx.stroke(path, with: .color(S.flagEdge), style: Self.round(width + 1)) }
                ctx.stroke(path, with: .color(S.flag), style: Self.round(width))
            } else if let chosen {
                var ctx = ctx
                if ring.place != chosen { ctx.opacity = 0.45 }
                ctx.stroke(path, with: .color(ring.place == chosen ? S.ink : S.ring), style: Self.round(ring.place == chosen ? 3.5 : style.ring))
            } else if ring.isNewest, picture.isOnLine {
                // Die Farben liegen auf der Strecke: Der Ring zeigt nur, dass es dieser Lauf ist.
                ctx.stroke(path, with: .color(S.sub), style: Self.round(1.5))
            } else if ring.isNewest, !picture.parts.isEmpty {
                var own = ctx
                if grow < 1 { own.clip(to: path.strokedPath(StrokeStyle(lineWidth: 12, lineCap: .butt, lineJoin: .round))) }
                for part in picture.parts { own.stroke(part, even: style.newest ?? 1) }
                for part in picture.parts { own.mark(part) }
            } else if ring.isNewest, let width = style.newest {
                ctx.stroke(path, with: .color(S.ink), style: Self.round(width))
            } else {
                ctx.stroke(path, with: .color(S.ring), style: Self.round(style.ring))
            }
        }
    }

    private func grown(_ ring: RingPicture.Ring) -> Path { closed(ring.points).trimmedPath(from: 0, to: max(0.001, grow)) }

    /// Der Läufer: ein Punkt an der Spitze des Rings, solange er wächst.
    private func runner(_ ctx: GraphicsContext) {
        guard grow < 1, picture.style.hasStart, let ring = picture.rings.last(where: \.isNewest), let tip = grown(ring).currentPoint else { return }
        ctx.dot(tip, radius: 6, color: S.ink)
    }

    private func track(_ ctx: GraphicsContext) {
        guard picture.line.count > 1 else { return }
        var path = Path()
        for (i, p) in picture.line.enumerated() {
            if i == 0 || picture.breaks.contains(i) { path.move(to: p) } else { path.addLine(to: p) }
        }
        if picture.isOnLine {
            // Gleich zuerst, der genannte Kilometer zuletzt: Auf hin und zurück liegen zwei übereinander.
            for part in picture.parts where part.verdict == .even { ctx.stroke(part, even: picture.style.line) }
            for part in picture.parts where part.verdict != .even && !part.isMost { ctx.stroke(part, even: picture.style.line) }
            for part in picture.parts where part.isMost { ctx.stroke(part, even: picture.style.line) }
            for part in picture.parts { ctx.mark(part) }
        } else {
            ctx.stroke(path, with: .color(S.ink), style: Self.round(picture.style.line))
        }
        if picture.style.hasStart, let start = picture.line.first { ctx.dot(start, radius: 6, color: S.ink) }
    }

    /// Schreibt „km 6“ und gibt zurück, wo es steht.
    private func name(_ ctx: GraphicsContext) -> CGRect? {
        guard let mark, grow >= 1, let part = picture.parts.first(where: \.isMost) else { return nil }
        let text = ctx.resolve(Text(verbatim: mark).font(.custom("Jost-SemiBold", fixedSize: 17)).foregroundStyle(part.verdict.color))
        guard let box = picture.markBox(text.measure(in: picture.size)) ?? picture.markBox(RingPicture.nameSize) else { return nil }
        ctx.draw(text, at: CGPoint(x: box.midX, y: box.midY))
        return box
    }

    private func best(_ ctx: GraphicsContext, beside mark: CGRect?) {
        guard let bestName, grow >= 1 else { return }
        // Passt das Wort in der größeren Schrift nirgends hin, steht es in 13 pt da.
        for size in bestSize > 13 ? [bestSize, 13] : [13] {
            let text = ctx.resolve(Text(verbatim: bestName).font(.custom("Jost-Medium", fixedSize: size)).foregroundStyle(S.ink))
            guard let place = picture.bestPlace(text.measure(in: picture.size), beside: mark) else { continue }
            var stem = Path()
            stem.move(to: place.foot)
            stem.addLine(to: place.edge)
            ctx.stroke(stem, with: .color(S.ink), style: Self.round(1))
            ctx.fill(Path(ellipseIn: CGRect(x: place.foot.x - 3, y: place.foot.y - 3, width: 6, height: 6)), with: .color(S.ink))
            ctx.draw(text, at: CGPoint(x: place.box.midX, y: place.box.midY))
            return
        }
    }

    private func stems(_ ctx: GraphicsContext) {
        let points = picture.rings.flatMap(\.points)
        guard !words.isEmpty, let top = points.map(\.y).min(), let bottom = points.map(\.y).max(), let outer = picture.rings.last else { return }
        let large = titleSize > 18, block: CGFloat = large ? 53 : 41
        let heights = RingWord.heights(count: words.count, height: picture.size.height, block: block, top: top, bottom: bottom)
        for (i, word) in words.enumerated() where i < valueSizes.count {
            // Das Wort zum letzten Lauf kommt, wenn sein Ring herum ist.
            if !word.isBest, grow < 1 { continue }
            let y = heights[i]
            // Ein älterer Lauf ohne eigenen Ring (nur mit VoiceOver zu wählen) bekommt keinen Strich zu einem fremden.
            let other = chosen == nil ? outer : picture.rings.first { $0.place == chosen }
            let ring = word.isBest ? (picture.rings.first { $0.isBest } ?? outer) : other
            if let ring, let x = RingPicture.rightmost(of: ring.points, at: y) {
                var stem = Path()
                stem.move(to: CGPoint(x: x, y: y))
                stem.addLine(to: CGPoint(x: wordsAt - 6, y: y))
                ctx.stroke(stem, with: .color(S.ink), style: Self.round(1.5))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 3, y: y - 3, width: 6, height: 6)), with: .color(S.ink))
            }
            // Ein langes Datum schrumpft in seine Spalte: Die Ringe bleiben beim Wählen gleich groß.
            let wide = TextWidth.of(word.title, "Jost-Medium", titleSize)
            let small: CGFloat = wordsWidth > 0 && wide > wordsWidth ? titleSize * wordsWidth / wide : titleSize
            let title = Text(verbatim: word.title).font(.custom("Jost-Medium", fixedSize: small)).foregroundStyle(S.sub)
            let value = Text(verbatim: word.value).font(.custom("Jost-SemiBold", fixedSize: valueSizes[i])).foregroundStyle(word.isSlower ? S.behind : S.ink)
            ctx.draw(title, at: CGPoint(x: wordsAt, y: y - (large ? 26 : 20.5)), anchor: .leading)
            ctx.draw(value, at: CGPoint(x: wordsAt, y: y), anchor: .leading)
        }
    }

    static func round(_ width: CGFloat) -> StrokeStyle { StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round) }
}

extension GraphicsContext {
    /// Punkt mit einem Rand in Grundfarbe.
    func dot(_ p: CGPoint, radius r: CGFloat, color: Color, rim: CGFloat = 2.5) {
        let wide = r + rim
        fill(Path(ellipseIn: CGRect(x: p.x - wide, y: p.y - wide, width: 2 * wide, height: 2 * wide)), with: .color(S.bg))
        fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)), with: .color(color))
    }

    /// Hohler Punkt auf einem schnelleren Stück, wie vor seiner Zahl in der Tafel.
    func ring(_ p: CGPoint) {
        fill(Path(ellipseIn: CGRect(x: p.x - 5.5, y: p.y - 5.5, width: 11, height: 11)), with: .color(S.bg))
        stroke(Path(ellipseIn: CGRect(x: p.x - 4.4, y: p.y - 4.4, width: 8.8, height: 8.8)), with: .color(S.ahead), lineWidth: 2.2)
    }

    func mark(_ part: RingPicture.Part) {
        if part.verdict == .faster, !part.isBack, !part.points.isEmpty { ring(part.points[part.points.count / 2]) }
    }

    /// Die Form sagt dasselbe wie die Farbe: gleich = dünn und grau, langsamer = voll, schneller = voll mit hohlem Punkt (`ring`), ohne Vergleich = graue Punkte.
    func stroke(_ path: Path, verdict: RouteVerdict, width: CGFloat, opacity: Double = 1, color: Color? = nil) {
        if verdict == .unknown {
            stroke(path, with: .color(verdict.color.opacity(opacity)), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round, dash: [0.01, 5.6]))
            return
        }
        stroke(path, with: .color((color ?? verdict.line).opacity(opacity)), style: StrokeStyle(lineWidth: width, lineCap: .butt, lineJoin: .round))
    }

    func stroke(_ part: RingPicture.Part, even: CGFloat) {
        var path = Path()
        path.addLines(part.points)
        if part.isLoop { path.closeSubpath() }
        // Die Rückseite einer offenen Strecke misst nichts: fein wie die Ringe davor, „gleich“ ist dreimal so dick.
        if part.isBack { return stroke(path, with: .color(S.ring), style: RingDrawing.round(1)) }
        stroke(path, verdict: part.verdict, width: part.verdict == .even ? even : part.verdict.width(isMost: part.isMost))
    }
}

/// „Heute“ und „Eine Runde“: Ringe links, die Wörter rechts am Rand. Kommt ein Lauf dazu, läuft sein Ring einmal um die Runde.
struct RouteRings: View {
    let route: HomeRoute
    /// Neueste zuerst.
    let runs: [Activity]
    let best: Activity?
    /// „Eine Runde“: Antippen oder waagrecht Ziehen wählt den Lauf eines Rings. nil auf „Heute“, dort ist nichts zu wählen.
    var chosen: Binding<UUID?>?
    @State private var grow = 1.0
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var titleSize = 14.0
    @ScaledMetric(relativeTo: .body) private var valueSize = 18.0

    var body: some View {
        // Sehr große Schrift: Das Wort zum letzten Lauf steht unter dem Namen.
        let usual = RingWord.words(best: best, last: runs.first, on: route, bestOnly: typeSize.isAccessibilitySize)
        let title = min(CGFloat(titleSize), 20), value = min(CGFloat(valueSize), 22)
        // Lange Wörter („por otro camino“) schrumpfen, sonst bliebe für die Ringe zu wenig.
        // Die Spalte richtet sich nach den Wörtern ohne Auswahl: Beim Wählen springt nichts.
        let wide = usual.map { word in
            let size = Self.size(of: word, value, room: 124, least: 13)
            return max(TextWidth.of(word.title, "Jost-Medium", title), TextWidth.of(word.value, "Jost-SemiBold", size))
        }
        let column = (wide.max() ?? 0).rounded(.up), picked = runs.first { $0.id == chosen?.wrappedValue }
        let words = picked.map { Self.words(usual, chosen: $0, best: best, on: route, width: column, size: value) } ?? usual
        let sizes = words.map { Self.size(of: $0, value, room: picked == nil ? 124 : min(column, 124), least: picked == nil ? 13 : 11) }
        GeometryReader { geo in
            let room = usual.isEmpty ? geo.size.width : geo.size.width - column - 34
            let size = CGSize(width: min(room, 300), height: geo.size.height)
            RingLoader(plan: RingPlan(route: route, runs: runs, best: best, style: .today), size: size, shape: { route.isGone ? nil : route.shape }) { picture in
                RingDrawing(picture: picture, grow: grow, words: words, wordsAt: geo.size.width - column, wordsWidth: picked == nil ? 0 : column, titleSize: title,
                            valueSizes: sizes, chosen: picked.flatMap { Self.place(of: $0, in: runs) })
                    .modifier(RingChoice(isOn: chosen != nil) { choose(picture.run(at: $0), drags: $1) })
            }
        }
        .onChange(of: runs.count) { old, new in
            guard new > old, !still else { return }
            grow = 0
            Task {
                // Erst wenn die Auswertung nach dem Speichern weg ist.
                try? await Task.sleep(for: .seconds(0.5))
                withAnimation(.easeInOut(duration: RingDrawing.lap)) { grow = 1 }
            }
        }
    }
}

extension RouteRings {
    /// Schriftgröße eines Werts: `size`, kleiner, wenn er sonst breiter als `room` wäre, nie unter `least`.
    static func size(of word: RingWord, _ size: CGFloat, room: CGFloat, least: CGFloat) -> CGFloat {
        min(size, max(least, size * room / max(TextWidth.of(word.value, "Jost-SemiBold", size), 1)))
    }

    /// Platz eines Laufs auf den Ringen, 0 = ältester; `runs`: neueste zuerst.
    static func place(of run: Activity, in runs: [Activity]) -> Int? { runs.firstIndex { $0.id == run.id }.map { runs.count - 1 - $0 } }

    /// Der gewählte Lauf ersetzt „zuletzt“, ist er die Bestzeit, bleibt nur sie mit ihrem Tag.
    static func words(_ usual: [RingWord], chosen run: Activity, best: Activity?, on route: HomeRoute, width: CGFloat, size: CGFloat) -> [RingWord] {
        let word = RingWord.chosen(run, best: best, on: route, width: width, size: size)
        return word.isBest ? [word] : usual.filter(\.isBest) + [word]
    }

    /// Ein Tipp auf den gewählten Ring oder daneben nimmt die Wahl zurück; beim Ziehen bleibt der letzte stehen.
    private func choose(_ place: Int?, drags: Bool) {
        guard let chosen else { return }
        let id = place.flatMap { runs.indices.contains(runs.count - 1 - $0) ? runs[runs.count - 1 - $0].id : nil }
        if drags, id == nil || id == chosen.wrappedValue { return }
        let next = id == chosen.wrappedValue ? nil : id
        guard next != chosen.wrappedValue else { return }
        chosen.wrappedValue = next
        Haptics.tick()
    }
}

/// Tippen oder waagrecht ziehen; senkrecht rollt die Seite weiter.
private struct RingChoice: ViewModifier {
    let isOn: Bool
    let at: (CGPoint, Bool) -> Void

    func body(content: Content) -> some View {
        if isOn {
            content.contentShape(Rectangle())
                .onTapGesture { at($0, false) }
                .gesture(DragGesture(minimumDistance: 12).onChanged { drag in
                    guard abs(drag.translation.width) > abs(drag.translation.height) else { return }
                    at(drag.location, true)
                })
        } else {
            content
        }
    }
}

/// Eine Runde in der Liste: klein, ohne Startpunkt. Je mehr Läufe, desto mehr Ringe.
struct RingThumb: View {
    let route: HomeRoute
    let runs: [Activity]
    let best: Activity?
    let size: CGSize
    var style = RingStyle.list
    @State private var grow = 1.0
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        RingLoader(plan: RingPlan(route: route, runs: runs, best: best, style: style), size: size, shape: { route.isGone ? nil : route.shape }) { RingDrawing(picture: $0, grow: grow) }
            .frame(width: size.width, height: size.height)
            .task(id: runs.count) {
                // Auf „Heute“ steht der Ring still da, dort wächst nur der große.
                guard style == .list, !route.isGone, RingSeen.isNew(route.id, count: runs.count), !still else { return }
                grow = 0
                try? await Task.sleep(for: .seconds(0.3))
                withAnimation(.easeInOut(duration: RingDrawing.lap)) { grow = 1 }
            }
    }
}

/// Wie viele Läufe die Liste je Runde schon gezeigt hat: Der neue Ring läuft dort nur beim ersten Öffnen nach einem neuen Lauf. Gilt bis zum Beenden der App.
@MainActor enum RingSeen {
    private static var counts: [UUID: Int] = [:]

    /// Stand beim Öffnen der App; schon Bekanntes bleibt.
    static func begin(_ all: [(id: UUID, count: Int)]) {
        for one in all where counts[one.id] == nil { counts[one.id] = one.count }
    }

    static func isNew(_ id: UUID, count: Int) -> Bool {
        defer { counts[id] = count }
        guard let known = counts[id] else { return false }
        return count > known
    }
}

/// Breite eines Worts in einer festen Schriftgröße.
enum TextWidth {
    static func of(_ text: String, _ font: String, _ size: CGFloat) -> CGFloat {
        let font = UIFont(name: font, size: size) ?? .systemFont(ofSize: size)
        return (text as NSString).size(withAttributes: [.font: font]).width
    }
}
