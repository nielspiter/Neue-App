import SwiftUI

/// Tafel: wenige riesige Tasten für Eltern, Großeltern oder Kinder, in denselben Farben wie das Pult.
/// Das Schloss schützt nur die Lieblingssender: 2 s halten entsperrt das Ändern, Tippen sperrt wieder.
struct TafelView: View {
    @Environment(\.dynamicTypeSize) private var size
    @AppStorage(Prefs.favouritesKey) private var favouritesRaw = ""
    @State private var unlocked = ShotArgs.has("unlocked")
    @State private var editing: Int?
    @State private var draft = ""
    @State private var draftName = ""

    private var favourites: [Favourite] { Favourite.list(from: favouritesRaw) }

    var body: some View {
        GeometryReader { geo in
            let inset = geo.safeAreaInsets, large = size.isAccessibilitySize
            let height = geo.size.height + inset.top + inset.bottom
            if large && height < 750 {
                // Kleines iPhone mit größter Schrift: volle Maße, die Seite rollt, der Weg zurück bleibt fest.
                let layout = TafelLayout(size: CGSize(width: geo.size.width, height: 813), safeTop: 0, large: true)
                VStack(spacing: 0) {
                    ScrollView { canvas(layout).frame(width: layout.width, height: layout.power.maxY + 16) }
                    TafelBack(large: true).frame(height: 60)
                }
                .frame(width: geo.size.width)
            } else {
                let layout = TafelLayout(size: CGSize(width: geo.size.width, height: height), safeTop: inset.top, large: large)
                ZStack {
                    canvas(layout)
                    TafelBack(large: large).position(x: layout.width / 2, y: layout.backY)
                }
                .frame(width: layout.width, height: layout.height)
                .frame(width: geo.size.width)
                .offset(y: -inset.top)
            }
        }
        .pageBackground()
        .alert(T("tafel.editTitle"), isPresented: Binding(get: { editing != nil }, set: { if !$0 { editing = nil } })) {
            TextField(T("tafel.editName"), text: $draftName)
            TextField(T("tafel.editNumber"), text: $draft).keyboardType(.numberPad)
            Button(T("common.save")) { save() }
            Button(T("common.cancel"), role: .cancel) { editing = nil }
        }
    }

    private func canvas(_ layout: TafelLayout) -> some View {
        ZStack {
            TafelHead(layout: layout, unlocked: $unlocked, isEmpty: favourites.allSatisfy(\.isEmpty))
            TafelKeys(layout: layout)
            ForEach(0..<3, id: \.self) { i in
                FavouriteKey(favourite: favourites[i], side: layout.circles[i].width, large: layout.large, small: layout.small, unlocked: unlocked) {
                    draft = favourites[i].number; draftName = favourites[i].name; editing = i
                }
                .position(x: layout.circles[i].midX, y: layout.circles[i].midY)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func save() {
        guard let i = editing else { return }
        var list = favourites
        list[i] = Favourite(name: draftName, number: draft)
        favouritesRaw = Favourite.raw(list)
        editing = nil
    }
}

/// Titel, Schloss, Fernseher und daneben der Gerätename bzw. der nächste Schritt.
private struct TafelHead: View {
    @Environment(TVStore.self) private var store
    let layout: TafelLayout
    @Binding var unlocked: Bool
    let isEmpty: Bool

    private var hint: String? {
        if unlocked { return T("tafel.unlocked") }
        return isEmpty ? T("tafel.firstHint") : nil
    }

    var body: some View {
        // Auf dem kleinen iPhone steht der Fernseher zwischen Titel und Schloss.
        let titleWidth = layout.small ? layout.tv.minX - 24 - 8 : layout.width - 48 - 140
        let base: CGFloat = layout.small ? 28 : (layout.large ? 36 : 32)
        Text(T("tab.tafel")).font(.system(size: Fit.size([T("tab.tafel")], in: titleWidth, base, least: 0.5), weight: .semibold)).lineLimit(1)
            .foregroundStyle(Palette.ink)
            .frame(width: titleWidth, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .position(x: 24 + titleWidth / 2, y: layout.headY)
        TafelLock(large: layout.large, width: layout.small ? layout.width - layout.tv.maxX - 24 - 6 : 140, unlocked: $unlocked)
            .position(x: layout.width - 24 - (layout.small ? layout.width - layout.tv.maxX - 30 : 140) / 2, y: layout.headY)
        TVFace(size: layout.tv.size, echo: layout.small ? 24 : 30, mark: layout.small ? 22 : 28, showsNote: layout.small)
            .position(x: layout.tv.midX, y: layout.tv.midY)
        if layout.small { smallSide } else {
            let x = layout.tv.maxX + 20, w = layout.width - 24 - x
            StageSide(hint: hint).frame(width: w, height: layout.tv.height, alignment: .leading)
                .position(x: x + w / 2, y: layout.tv.midY)
        }
    }

    /// Kleines iPhone: kein Gerätename; „Prüfen“ liegt über der Wippe, der erste Hinweis im freien Platz der Sender.
    @ViewBuilder private var smallSide: some View {
        if store.link != .ready {
            StageSide().frame(width: layout.width - 32, height: 44)
                .position(x: layout.width / 2, y: layout.volume.minY - 26)
        } else if isEmpty && !unlocked {
            Text(T("tafel.firstHint")).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.sub)
                .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.8)
                .frame(width: layout.width - 80, height: layout.circles[0].height)
                .position(x: layout.width / 2, y: layout.circles[0].midY)
        }
    }
}

/// Schloss: Festhalten entsperrt; antippen sperrt wieder, und gesperrt sagt ein Tipp, wie es geht.
private struct TafelLock: View {
    let large: Bool
    let width: CGFloat
    @Binding var unlocked: Bool
    @State private var holding = false
    @State private var askedHow = false

    var body: some View {
        let words = ["tafel.lock.open", "tafel.lock.how", "tafel.lock.closed"].map { T($0) }
        HStack(spacing: 6) {
            Image(systemName: unlocked ? "lock.open" : "lock").font(.system(size: large ? 20 : 17, weight: .medium))
            Text(unlocked ? words[0] : (holding || askedHow ? words[1] : words[2]))
                .font(.system(size: Fit.size(words, in: width - 30, large ? 19 : 17, least: 0.65), weight: large ? .semibold : .medium)).lineLimit(1)
        }
        .foregroundStyle(unlocked ? Palette.blue : Palette.ink)
        .frame(width: width, height: 44, alignment: .trailing)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 2, pressing: { holding = $0 }) {
            guard !unlocked else { return }
            unlocked = true
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        .onTapGesture {
            if unlocked { unlocked = false } else {
                askedHow = true
                Task { try? await Task.sleep(for: .seconds(2)); askedHow = false }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { unlocked.toggle() }
        .accessibilityHint(T("tafel.toggleLock"))
    }
}

/// Die beiden Wippen und Ein/Aus.
private struct TafelKeys: View {
    @Environment(TVStore.self) private var store
    let layout: TafelLayout

    var body: some View {
        let ready = store.link == .ready
        Rocker(layout: layout, fill: ready ? Palette.tone : Palette.idle, color: ready ? Palette.onTone : Palette.sub,
               left: .init(symbol: "minus", word: T("tafel.quieter"), key: .volumeDown, dx: -1, dy: 0),
               right: .init(symbol: "plus", word: T("tafel.louder"), key: .volumeUp, dx: 1, dy: 0))
            .position(x: layout.volume.midX, y: layout.volume.midY)
        Rocker(layout: layout, fill: ready ? Palette.channel : Palette.idle, color: ready ? Palette.onChannel : Palette.sub,
               left: .init(symbol: "chevron.down", word: T("tafel.prev"), key: .channelDown, dx: 0, dy: 1),
               right: .init(symbol: "chevron.up", word: T("tafel.next"), key: .channelUp, dx: 0, dy: -1))
            .position(x: layout.channel.midX, y: layout.channel.midY)
        power
    }

    private var power: some View {
        let base: CGFloat = layout.large ? 34 : 24
        return Button { store.press(.power) } label: {
            HStack(spacing: 14) {
                Image(systemName: "power").font(.system(size: layout.large ? 32 : 28, weight: .semibold)).foregroundStyle(Palette.bad)
                Text(store.powerTitle).font(.system(size: Fit.size([store.powerTitle], in: layout.power.width - 110, base, least: 0.6), weight: .semibold))
                    .lineLimit(1).foregroundStyle(Palette.ink)
            }
            .frame(width: layout.power.width, height: layout.power.height)
            .background(Capsule().strokeBorder(Palette.rim, lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(store.powerTitle)
        .position(x: layout.power.midX, y: layout.power.midY)
    }
}

/// Wippe: eine Form, zwei ganz antippbare Hälften; Festhalten wiederholt.
private struct Rocker: View {
    struct Half {
        let symbol: String
        let word: String
        let key: TVKey
        let dx: CGFloat
        let dy: CGFloat
    }
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityDifferentiateWithoutColor) private var outlined
    let layout: TafelLayout
    let fill: Color
    let color: Color
    let left: Half
    let right: Half

    var body: some View {
        let size = layout.volume.size, shape = RoundedRectangle(cornerRadius: min(54, size.height / 2), style: .circular)
        HStack(spacing: 2) {
            half(left)
            half(right)
        }
        .foregroundStyle(color)
        .frame(width: size.width, height: size.height)
        .background(Palette.bg)
        .clipShape(shape)
        .overlay { if outlined { shape.stroke(Palette.rim, lineWidth: 1.5) } }
    }

    private func half(_ h: Half) -> some View {
        let room = layout.volume.width / 2 - 28
        // Bricht eines der Wörter um, bekommen beide zwei Zeilen: Sonst stünden die Zeichen verschieden hoch.
        let two = Fit.needsTwoLines([left.word, right.word], size: layout.large ? 30 : 20, width: room)
        let font: CGFloat = layout.large ? (two ? 28 : 30) : 20
        return RepeatArea { store.press(h.key, again: $0) } label: { pressed in
            VStack(spacing: layout.small ? 4 : 8) {
                NudgeSymbol(name: h.symbol, size: layout.small ? 28 : 34, pressed: pressed, dx: h.dx, dy: h.dy).frame(height: layout.small ? 32 : 40)
                Text(h.word).font(.system(size: font, weight: .semibold))
                    .multilineTextAlignment(.center).lineLimit(2, reservesSpace: two).minimumScaleFactor(0.6)
                    .frame(width: room)
            }
        }
        .background(fill)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(h.word)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { store.press(h.key) }
    }
}

/// Lieblingssender als Kreis. Leer: gesperrt unsichtbar, entsperrt ein Umriss zum Einrichten.
private struct FavouriteKey: View {
    @Environment(TVStore.self) private var store
    let favourite: Favourite
    let side: CGFloat
    let large: Bool
    let small: Bool
    let unlocked: Bool
    let onEdit: () -> Void

    var body: some View {
        if !favourite.isEmpty || unlocked {
            Button { if unlocked { onEdit() } else { tune() } } label: {
                face
                    .frame(width: side, height: side)
                    .background { shape }
                    .contentShape(Circle())
            }
            .buttonStyle(PressShrink())
            .accessibilityLabel(favourite.isEmpty ? T("tafel.choose") : [favourite.name, favourite.number].filter { !$0.isEmpty }.joined(separator: ", "))
        }
    }

    @ViewBuilder private var shape: some View {
        if favourite.isEmpty { Circle().strokeBorder(Palette.rim, lineWidth: 1) } else {
            Circle().fill(store.link == .ready ? Palette.channel : Palette.idle)
            if unlocked { Circle().strokeBorder(Palette.blue, lineWidth: 2) }
        }
    }

    @ViewBuilder private var face: some View {
        let color = store.link == .ready ? Palette.onChannel : Palette.sub
        if favourite.isEmpty {
            VStack(spacing: 4) {
                Image(systemName: "plus").font(.system(size: 22, weight: .semibold)).foregroundStyle(Palette.blue)
                Text(T("tafel.choose")).font(.system(size: large ? 19 : 15, weight: .medium)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.6).frame(width: side - 20)
            }
        } else if favourite.name.isEmpty {
            Text(favourite.number).font(.system(size: 34, weight: .semibold)).foregroundStyle(color)
                .lineLimit(1).minimumScaleFactor(0.5).frame(width: side - 20)
        } else {
            VStack(spacing: 2) {
                Text(favourite.name).font(.system(size: large ? 34 : (small ? 26 : 28), weight: .semibold)).foregroundStyle(color)
                    .lineLimit(1).minimumScaleFactor(0.4).frame(width: side - 18)
                Text(favourite.number).font(.system(size: large ? 28 : 17, weight: .medium)).foregroundStyle(Palette.sub)
            }
        }
    }

    /// Sender eintippen: Ziffern nacheinander, dann OK.
    private func tune() {
        let name = favourite.name.isEmpty ? favourite.number : favourite.name, number = favourite.number
        Task { @MainActor in
            for ch in number { if let n = Int(String(ch)) { store.press(.digit(n), saying: name); try? await Task.sleep(for: .milliseconds(250)) } }
            store.press(.ok, saying: name)
        }
    }
}

private struct TafelBack: View {
    @Environment(AppNav.self) private var nav
    let large: Bool

    var body: some View {
        Button { nav.close(.tafel) } label: {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left").font(.system(size: large ? 24 : 17, weight: .semibold))
                Text(T(large ? "tafel.back.short" : "tafel.back"))
                    .font(.system(size: large ? 28 : 17, weight: large ? .semibold : .medium)).lineLimit(1)
            }
            .foregroundStyle(Palette.ink)
            .fixedSize()
            .frame(minWidth: 220, minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
    }
}

/// Lieblingssender: Name (frei gewählt) und Sendernummer. Gespeichert als „1|ARD,2|ZDF,“ (ältere Fassung: nur Nummern).
struct Favourite: Equatable {
    var name: String
    var number: String

    var isEmpty: Bool { number.isEmpty }

    init(name: String = "", number: String = "") {
        self.number = String(number.filter(\.isNumber).prefix(4))
        self.name = String(name.filter { $0 != "," && $0 != "|" }.trimmingCharacters(in: .whitespaces).prefix(20))
    }

    /// Immer genau drei Felder.
    static func list(from raw: String) -> [Favourite] {
        let list = raw.split(separator: ",", omittingEmptySubsequences: false).map { part -> Favourite in
            let bits = part.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            return Favourite(name: bits.count > 1 ? bits[1] : "", number: bits.first ?? "")
        }
        return Array((list + [Favourite(), Favourite(), Favourite()]).prefix(3))
    }

    static func raw(_ list: [Favourite]) -> String {
        list.map { $0.isEmpty ? "" : "\($0.number)|\($0.name)" }.joined(separator: ",")
    }
}
