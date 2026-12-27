import SwiftUI

/// Was der kleine Fernseher in der Geräteliste zeigt.
enum ListFace: Equatable {
    /// Nicht gewählt, noch nicht gefragt, ohne Verbindung oder ohne Kopplung: grau. Zapuno behauptet nichts.
    case gray
    /// Er hat geantwortet: die drei Formen in Farbe.
    case lit
    case off, muted
    case echo(TVStore.Echo, TVStore.Tint?)
}

extension TVStore {
    /// Farbig wird nur der gewählte, und nur nach einer Antwort. Alles Weitere zeigt er wie auf dem Pult.
    func listFace(of d: TVDevice) -> ListFace {
        guard d.id == current?.id, reachable == true, link == .ready, !isWaiting else { return .gray }
        if looksOff { return .off }
        if let echo { return .echo(echo, tint) }
        return isMuted ? .muted : .lit
    }

    /// Der Zustand des gewählten als Wort für VoiceOver. nil: noch nicht gefragt.
    var spokenState: String? {
        switch link {
        case .silent: T("tv.silent")
        case .unpaired: T("tv.repair")
        case .ready: reachable == true ? (looksOff ? T("key.power") : T("a11y.connected")) : nil
        }
    }
}

/// Der Fernseher des Pults, 64 × 48, nur zum Ansehen.
struct ListTV: View {
    static let size = CGSize(width: 64, height: 48)
    let face: ListFace

    var body: some View {
        TVDrawing(size: Self.size, line: 2, color: isLit ? Palette.tvEdge : Palette.sub) {
            content
                .frame(width: Self.size.width, height: Self.size.height)
                .background { screen.clipShape(RoundedRectangle(cornerRadius: Self.size.height * 0.19, style: .continuous)) }
        }
        .animation(.easeInOut(duration: 0.25), value: face)
        .accessibilityHidden(true)
    }

    private var isLit: Bool { face != .gray && face != .off }

    @ViewBuilder private var screen: some View {
        switch face {
        case .echo(let e, let tint?): EchoScreen(tint: tint, echo: e, height: Self.size.height, animates: false)
        case .muted: Palette.mute
        default: Palette.bg
        }
    }

    @ViewBuilder private var content: some View {
        switch face {
        case .gray: RestMark(height: 22, still: true, gray: Palette.quiet)
        case .lit: RestMark(height: 22)
        case .off: word(T("key.power"), Palette.sub)
        case .muted: symbol("speaker.slash", Palette.onMute)
        case .echo(let e, let tint): answer(e, tint.map { EchoLook.ink($0, e) } ?? Palette.ink)
        }
    }

    @ViewBuilder private func answer(_ e: TVStore.Echo, _ ink: Color) -> some View {
        switch e {
        case .volume(let v): if v.muted { symbol("speaker.slash", ink) } else { LevelText(share: v.share, size: Self.size, animates: false) { word("\(v.level)", $0) } }
        case .arrow(let key): symbol(Self.arrow(key), ink)
        case .text(let s): word(s, ink)
        case .off, .on, .station: word(e.words, ink)
        }
    }

    private static func arrow(_ key: TVKey) -> String {
        switch key {
        case .up: "chevron.up"
        case .down: "chevron.down"
        case .left: "chevron.left"
        default: "chevron.right"
        }
    }

    /// Bis zwei Zeilen; ein langes Wort wird kleiner, nie abgeschnitten.
    static func fit(_ text: String) -> (lines: [String], size: CGFloat) {
        let lines = EchoText(text, size: 40).lines
        return (lines, Fit.size(lines, in: size.width - 10, lines.count > 1 ? 15 : 18, least: 0.3))
    }

    private func word(_ text: String, _ color: Color) -> some View {
        let look = Self.fit(text)
        return Text(look.lines.joined(separator: "\n")).font(.system(size: look.size, weight: .semibold)).monospacedDigit()
            .foregroundStyle(color).multilineTextAlignment(.center).fixedSize()
    }

    private func symbol(_ name: String, _ color: Color) -> some View {
        Image(systemName: name).font(.system(size: 18, weight: .semibold)).foregroundStyle(color)
    }
}

/// Platz für den nächsten Fernseher: derselbe Umriss, gestrichelt, mit Plus.
struct AddTV: View {
    var body: some View {
        Image(systemName: "plus").font(.system(size: 20, weight: .semibold)).foregroundStyle(Palette.blue)
            .frame(width: ListTV.size.width, height: ListTV.size.height)
            .overlay(TVOutline().stroke(Palette.sub, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [5, 6])))
            .accessibilityHidden(true)
    }
}

/// Maße einer Zeile in „Geräte“; daraus folgt der Platz für den Namen.
enum DeviceLineMetrics {
    static let edge: CGFloat = 10
    static let check: CGFloat = 22
    static var lead: CGFloat { Screen.isNarrow ? 14 : 20 }
    static var gap: CGFloat { Screen.isNarrow ? 12 : 16 }

    /// Größte Schrift: Haken und Punkte stehen übereinander, auf 320 pt ist auch der Fernseher kleiner.
    static func largeEdge(narrow: Bool) -> CGFloat { narrow ? 4 : 10 }
    static func scale(narrow: Bool, large: Bool) -> CGFloat { narrow && large ? 0.8125 : 1 }
    /// Höchstens so groß werden Name, Angaben und „Fernseher hinzufügen“.
    static func namePoints(narrow: Bool) -> CGFloat { narrow ? 26 : 34 }
    static func briefPoints(narrow: Bool) -> CGFloat { narrow ? 19 : 23 }
    static func addPoints(narrow: Bool) -> CGFloat { narrow ? 24 : 30 }

    /// Breite für Name und Angaben.
    static func room(_ screen: CGFloat, narrow: Bool, large: Bool) -> CGFloat {
        let lead: CGFloat = narrow ? 14 : 20, gap: CGFloat = narrow ? 12 : 16
        let right: CGFloat = large ? largeEdge(narrow: narrow) : check + edge
        return screen - 32 - lead - scale(narrow: narrow, large: large) * ListTV.size.width - gap - 44 - right
    }
}

/// Fernseher links, Worte daneben.
struct DeviceLine<Picture: View, Words: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    let picture: Picture
    @ViewBuilder let words: () -> Words

    var body: some View {
        let scale = DeviceLineMetrics.scale(narrow: Screen.isNarrow, large: size.isAccessibilitySize)
        HStack(spacing: DeviceLineMetrics.gap) {
            // Die Beine reichen unter die Fläche.
            picture.scaleEffect(scale).frame(width: scale * ListTV.size.width, height: scale * ListTV.size.height).padding(.bottom, 5)
            words().multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, DeviceLineMetrics.lead)
        .padding(.vertical, 14)
    }
}

/// Name und Angaben eines Fernsehers. Kein Wort reißt, kein Punkt hängt am Rand, und alle Zeilen der Liste sind gleich gesetzt.
struct DeviceWords: View {
    @Environment(\.dynamicTypeSize) private var size
    let device: TVDevice
    let all: [TVDevice]

    var body: some View {
        let large = size.isAccessibilitySize, room = DeviceLineMetrics.room(Screen.size.width, narrow: Screen.isNarrow, large: large)
        let name = Fit.size(device.name.split(separator: " ").map(String.init), in: room, StyleFont.namePoints, least: 0.6)
        VStack(alignment: .leading, spacing: 4) {
            // Höchstens drei Zeilen je Gerät, wenn die Schrift groß ist.
            Text(device.name).font(.system(size: name, weight: .semibold)).foregroundStyle(Palette.ink).lineLimit(large ? 2 : nil)
            if large {
                let lines = all.map { dotted($0.brief, large: false) }
                Text(dotted(device.brief, large: false)).font(.system(size: Fit.size(lines, in: room, min(StyleFont.points(15), DeviceLineMetrics.briefPoints(narrow: Screen.isNarrow)), least: 0.5, weight: .regular)))
                    .foregroundStyle(Palette.sub).lineLimit(1)
            } else {
                let look = DetailLines.fit(all.map(\.details), in: room, StyleFont.points(15))
                Text(look.split.text(device.details)).font(.system(size: look.size)).foregroundStyle(Palette.sub)
            }
        }
    }
}

/// Marke, Modell, Baujahr: in einer Zeile, wenn sie bei allen passt, sonst die Marke für sich, sonst jede Angabe in ihrer eigenen.
enum DetailLines {
    enum Split {
        case one, brandFirst, each

        func text(_ parts: [String]) -> String {
            let each = parts.filter { !$0.isEmpty }
            switch self {
            case .one: return dotted(each, large: false)
            case .brandFirst where each.count > 1: return each[0] + "\n" + dotted(Array(each.dropFirst()), large: false)
            case .brandFirst, .each: return dotted(each, large: true)
            }
        }
    }

    static func fit(_ all: [[String]], in room: CGFloat, _ size: CGFloat) -> (split: Split, size: CGFloat) {
        for split in [Split.one, .brandFirst] {
            let lines = all.flatMap { split.text($0).components(separatedBy: "\n") }
            let fits = Fit.size(lines, in: room, size, least: 0.1, weight: .regular)
            if fits >= size * 0.92 { return (split, fits) }
        }
        return (.each, size)
    }
}
