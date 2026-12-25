import SwiftUI

/// Der Fuchs in acht Haltungen: steht, sitzt, winkt, springt, schnüffelt, sitzt mit dem Rücken zu uns, schläft und schaut aus
/// seinem Bau (`FoxPeek`). Jede gehört zu einer Lage: winken = Begrüßung, sitzen mit schiefem Kopf = er fragt nach, springen = geschafft.
/// Der Kopf ist überall derselbe. Er hat keinen Rand: Er wohnt hier, er ist kein Fund.
struct FoxView: View {
    enum Pose {
        case stand, sit, wave, leap, sniff, back, curl

        /// Feld der Zeichnung.
        var box: CGSize {
            switch self {
            case .stand: return CGSize(width: 320, height: 226)
            case .sit, .wave: return CGSize(width: 230, height: 250)
            case .leap: return CGSize(width: 340, height: 210)
            case .sniff: return CGSize(width: 330, height: 226)
            case .back: return CGSize(width: 250, height: 226)
            case .curl: return CGSize(width: 256, height: 176)
            }
        }

        /// So weit liegen die Füße über dem unteren Rand des Feldes.
        var foot: CGFloat {
            switch self {
            case .stand, .sniff: return 8
            case .back, .sit, .wave: return 4
            case .leap: return 11
            case .curl: return 8
            }
        }
    }

    var pose: Pose = .stand
    var width: CGFloat = 150
    /// Blickrichtung, -1 bis 1 (rechts und unten sind positiv).
    var look: CGPoint = .zero
    /// Schaut nach links statt nach rechts.
    var mirrored = false
    /// Neigt den Kopf, solange der Fuchs nachdenkt.
    var thinking = false

    private var scale: CGFloat { width / pose.box.width }

    var body: some View {
        ZStack(alignment: .topLeading) {
            switch pose {
            case .stand:
                FoxParts(parts: FoxArt.stand, box: pose.box, scale: scale)
                head(x: 232, y: 70, turn: 0, ears: (-6, 8))
            case .sit:
                FoxParts(parts: FoxArt.sit, box: pose.box, scale: scale)
                head(x: 108, y: 76, turn: 11, ears: (-2, 12), size: 0.78)
            case .wave:
                FoxParts(parts: FoxArt.wave, box: pose.box, scale: scale)
                head(x: 108, y: 76, turn: -3, ears: (-10, 10), size: 0.78)
            case .leap:
                FoxParts(parts: FoxArt.leap, box: pose.box, scale: scale)
                head(x: 262, y: 74, turn: -4, ears: (-16, -4))
            case .sniff:
                FoxParts(parts: FoxArt.sniff, box: pose.box, scale: scale)
                head(x: 262, y: 112, turn: 4, ears: (-6, 10))
            case .curl:
                FoxParts(parts: FoxArt.curl, box: pose.box, scale: scale)
                head(x: 150, y: 92, turn: 10, ears: (-8, 8), asleep: true)
                FoxParts(parts: FoxArt.curlFront, box: pose.box, scale: scale)
            case .back:
                FoxParts(parts: FoxArt.back, box: pose.box, scale: scale)
                FoxNod(active: thinking, rest: -7, anchor: UnitPoint(x: 100 / 250, y: 84 / 226)) {
                    FoxParts(parts: FoxArt.backHead, box: pose.box, scale: scale)
                }
            }
        }
        .frame(width: pose.box.width * scale, height: pose.box.height * scale, alignment: .topLeading)
        .scaleEffect(x: mirrored ? -1 : 1, y: 1)
        .accessibilityHidden(true)
    }

    private func head(x: CGFloat, y: CGFloat, turn: Double, ears: (Double, Double), size: CGFloat = 0.6, asleep: Bool = false) -> some View {
        FoxHead(scale: size * scale, look: look, ears: ears, asleep: asleep, turn: turn)
            .position(x: x * scale, y: (y - 15 * size) * scale)
    }
}

/// Der Fuchs stellt sich im Gang auf und schaut oben heraus. Der Rand des Eingangs liegt bei (110, 130) im Feld 220 × 420.
struct FoxPeek: View {
    static let box = CGSize(width: 220, height: 420)
    static let rim = CGPoint(x: 110, y: 130)

    var scale: CGFloat = 1
    var look = CGPoint(x: -0.7, y: -1.3)

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isUp = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            FoxParts(parts: FoxArt.peek, box: Self.box, scale: scale, origin: Self.rim)
            FoxHead(scale: 0.86 * scale, look: look, ears: (7, -3), turn: -6)
                .position(x: Self.rim.x * scale, y: (Self.rim.y - 36 - 12.9) * scale)
                .offset(y: isUp || reduceMotion ? 0 : 26 * scale)
            paw(-64)
            paw(64)
        }
        .frame(width: Self.box.width * scale, height: Self.box.height * scale, alignment: .topLeading)
        .onAppear {
            guard !reduceMotion, !isUp else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { isUp = true }
        }
        .accessibilityHidden(true)
    }

    private func paw(_ x: CGFloat) -> some View {
        FoxParts(parts: FoxArt.paw, box: Self.box, scale: scale, origin: CGPoint(x: Self.rim.x + x, y: Self.rim.y + 8))
    }
}

/// Zeichnet Umrisse; darf über das eigene Feld hinausragen (Schwanz, Ohren).
private struct FoxParts: View {
    let parts: [FoxArt.Part]
    let box: CGSize
    let scale: CGFloat
    var origin: CGPoint = .zero
    /// Beim Wechsel zwischen hell und dunkel neu zeichnen.
    @Environment(\.colorScheme) private var scheme

    private static let margin: CGFloat = 40

    var body: some View {
        let _ = scheme
        Canvas { context, _ in
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: Self.margin + origin.x, y: Self.margin + origin.y)
            for part in parts { part.draw(in: context) }
        }
        .frame(width: (box.width + 2 * Self.margin) * scale, height: (box.height + 2 * Self.margin) * scale)
        .frame(width: box.width * scale, height: box.height * scale)
        .allowsHitTesting(false)
    }
}

/// Kopf im Feld 200 × 150. Die Ohren sind eigene Teile und zucken ab und zu.
private struct FoxHead: View {
    let scale: CGFloat
    var look: CGPoint = .zero
    var ears: (Double, Double) = (0, 0)
    var asleep = false
    var turn: Double = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var twitch = false

    private static let box = CGSize(width: 200, height: 150)

    var body: some View {
        ZStack {
            ear.rotationEffect(.degrees(ears.0 - (twitch ? 12 : 0)), anchor: UnitPoint(x: 0.31, y: 62 / 150))
            ear.scaleEffect(x: -1, y: 1)
                .rotationEffect(.degrees(-ears.1), anchor: UnitPoint(x: 0.69, y: 62 / 150))
            FoxParts(parts: FoxArt.face, box: Self.box, scale: scale)
            Canvas { context, _ in
                context.scaleBy(x: scale, y: scale)
                drawEye(at: 66, in: context)
                drawEye(at: 134, in: context)
                context.translateBy(x: look.x * 3, y: look.y * 2)
                for part in FoxArt.nose { part.draw(in: context) }
                context.fill(Path(ellipseIn: CGRect(x: 90.2, y: 115.2, width: 9.6, height: 4.6)), with: .color(FoxArt.Tone.shine.value))
            }
        }
        .frame(width: Self.box.width * scale, height: Self.box.height * scale)
        .rotationEffect(.degrees(turn), anchor: UnitPoint(x: 0.5, y: 0.6))
        .task { await twitchNowAndThen() }
    }

    private var ear: some View { FoxParts(parts: FoxArt.ear, box: Self.box, scale: scale) }

    private func twitchNowAndThen() async {
        guard !reduceMotion, !asleep else { return }
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: UInt64.random(in: 6_000_000_000...9_000_000_000))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.09)) { twitch = true }
            try? await Task.sleep(nanoseconds: 110_000_000)
            withAnimation(.easeInOut(duration: 0.18)) { twitch = false }
        }
    }

    private func drawEye(at x: CGFloat, in context: GraphicsContext) {
        let ink = GraphicsContext.Shading.color(FoxArt.Tone.ink.value)
        if asleep {
            var lid = Path()
            lid.move(to: CGPoint(x: x - 11, y: 80))
            lid.addQuadCurve(to: CGPoint(x: x + 11, y: 80), control: CGPoint(x: x, y: 92))
            context.stroke(lid, with: ink, style: StrokeStyle(lineWidth: 5, lineCap: .round))
        } else {
            let eye = CGRect(x: x + look.x * 2.5 - 9.5, y: 81 + look.y * 2 - 11.5, width: 19, height: 23)
            let glint = CGRect(x: x + 3 + look.x * 5 - 3.6, y: 77 + look.y * 5 - 3.6, width: 7.2, height: 7.2)
            context.fill(Path(ellipseIn: eye), with: ink)
            context.fill(Path(ellipseIn: glint), with: .color(.white))
        }
    }
}

/// Langsames Kopfneigen beim Nachdenken.
private struct FoxNod<Content: View>: View {
    let active: Bool
    let rest: Double
    let anchor: UnitPoint
    @ViewBuilder let content: Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tilted = false

    var body: some View {
        content
            .rotationEffect(.degrees(tilted ? -rest * 0.7 : rest), anchor: anchor)
            .onAppear {
                guard active, !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { tilted = true }
            }
    }
}

/// Umrisse des Fuchses (Vorlage: Entwurf `fuchs.js`, dieselbe Figur wie im App-Symbol).
enum FoxArt {
    enum Tone {
        case orange, shade, white, chest, tip, tipShade, ink, paw, shine
        var value: Color {
            switch self {
            case .orange: return Color(uiColor: UIColor(rgb: 0xF0672A))
            case .shade: return Color(uiColor: UIColor(rgb: 0xD24A12))
            case .white: return .white
            case .chest: return Color(uiColor: UIColor(rgb: 0xDCE4F3))
            case .tip: return Color(uiColor: UIColor(rgb: 0xF3F6FC))
            case .tipShade: return Color(uiColor: UIColor(rgb: 0xCBD5EA))
            case .ink: return Color(uiColor: UIColor(rgb: 0x1B1F3B))
            // Dunkle Pfoten wären nachts auf dunkler Erde nicht zu sehen.
            case .paw: return .adaptive(light: 0x1B1F3B, dark: 0x3C4677)
            case .shine: return Color(uiColor: UIColor(rgb: 0x7A80A3))
            }
        }
    }

    struct Part {
        let path: Path
        let tone: Tone
        let opacity: Double
        /// Strich statt Fläche.
        let line: CGFloat?
        /// Haarbreite über den Rand hinaus, damit darunter kein Orange hervorschaut.
        let seam: CGFloat?

        init(_ outline: String, _ tone: Tone, opacity: Double = 1, seam: CGFloat? = nil, line: CGFloat? = nil) {
            path = FoxArt.path(outline)
            self.tone = tone
            self.opacity = opacity
            self.seam = seam
            self.line = line
        }

        func draw(in context: GraphicsContext) {
            let color = GraphicsContext.Shading.color(tone.value.opacity(opacity))
            if let line {
                context.stroke(path, with: color, style: StrokeStyle(lineWidth: line, lineCap: .round))
                return
            }
            context.fill(path, with: color)
            if let seam { context.stroke(path, with: color, style: StrokeStyle(lineWidth: seam, lineJoin: .round)) }
        }
    }

    static let stand: [Part] = [
        Part("M84 112 C65.8 83.2 25.9 79.6 0.3 104.3 C-20.9 125.5 -21.1 155.8 -10 177.6 C2.1 163.1 16.5 161.1 33.5 155.4 C56.6 148.5 76.4 137.2 90 127 Z", .orange),
        Part("M-10 177.6 C-21.1 155.8 -21.5 129.5 -4.4 108.7 C2 120.7 2.6 130.9 9.9 135.9 C15.1 142.7 22.7 145.8 27.1 157.5 C12.3 162.5 -0.2 164.8 -10 177.6 Z", .tip),
        Part("M-10 177.6 C-17.7 160.3 -20.4 143.8 -15 126.4 C-11.8 147 -1.3 158.6 18.6 160.4 C8 163.9 -1.4 166.6 -10 177.6 Z", .tipShade),
        Part("M108.7 150 L127.3 150 L110.4 210 C112.5 212 120 213 120 218 L98.3 218 L99 209 Z", .shade),
        Part("M104.7 180.6 L119.7 177.6 L110.4 210 C112.5 212 120 213 120 218 L98.3 218 L99 209 Z", .paw, seam: 1.6),
        Part("M204.7 142 L223.3 142 L232.4 210 C234.5 212 242 213 242 218 L220.3 218 L221 209 Z", .shade),
        Part("M212.3 176.2 L227.3 173.2 L232.4 210 C234.5 212 242 213 242 218 L220.3 218 L221 209 Z", .paw, seam: 1.6),
        Part("M74 128 C72 100 98 90 134 92 C168 94 190 92 210 78 L252 92 C256 122 246 150 222 158 C190 164 160 156 132 162 C100 168 76 158 74 128 Z", .orange),
        Part("M214 84 L252 84 C260 122 247 152 222 158 C212 160 204 160 196 159.5 C214 146 219 120 214 84 Z", .white, seam: 1.6),
        Part("M76 134 C80 112 112 110 118 134 C122 152 108 168 100 178 L84 176 C80 164 74 150 76 134 Z", .orange),
        Part("M118 142 C150 134 180 146 204 142 L204 159 C178 160 154 157 132 162 C124 164 116 165 110 165 Z", .shade, opacity: 0.45),
        Part("M116 130 C120 146 113 160 105 172", .shade, opacity: 0.7, line: 3),
        Part("M82.7 160 L101.3 160 L98.4 210 C100.5 212 108 213 108 218 L86.3 218 L87 209 Z", .orange),
        Part("M84.9 182 L99.9 179 L98.4 210 C100.5 212 108 213 108 218 L86.3 218 L87 209 Z", .paw, seam: 1.6),
        Part("M176 152 C172 118 210 110 214 142 C214 154 213 164 210 172 L193 172 C184 168 177 162 176 152 Z", .orange),
        Part("M192.7 150 L211.3 150 L202.4 210 C204.5 212 212 213 212 218 L190.3 218 L191 209 Z", .orange),
        Part("M192.5 177.2 L207.5 174.2 L202.4 210 C204.5 212 212 213 212 218 L190.3 218 L191 209 Z", .paw, seam: 1.6),
        Part("M214 92 C216 104 220 112 227 117 C238 116 248 110 254.5 101 L254 86 Z", .chest)
    ]
    static let sit: [Part] = [
        Part("M146 238 C176 248 214 236 222 204 C228 176 214 154 196 144 C194 164 180 170 168 186 C158 200 150 212 134 216 Z", .orange),
        Part("M196 144 C212 152 226 172 223 197 C214 189 208 189 201 188 C195 182 186 186 177 176 C186 165 193 158 196 144 Z", .tip),
        Part("M196 144 C212 152 226 172 223 197 C219 193 217 192 214 191 C216 172 208 156 196 144 Z", .tipShade),
        Part("M78 104 C60 134 40 166 42 206 C43 232 54 242 76 243 L140 243 C162 242 173 232 174 206 C176 166 156 134 138 104 Z", .orange),
        Part("M80 104 C78 126 90 146 98 166 L103 160 L108 180 L113 160 L118 166 C126 146 138 126 136 104 Z", .white, seam: 1.6),
        Part("M78 112 C88 128 98 134 108 134 C118 134 128 128 138 112 L136 102 L80 102 Z", .chest),
        Part("M96 190 C98 208 99 226 98 243 L118 243 C117 226 118 208 120 190 L108 184 Z", .shade, opacity: 0.6),
        Part("M46 232 C40 232 36 246 46 246 L82 246 C90 246 90 234 80 232 Z", .paw),
        Part("M170 232 C176 232 180 246 170 246 L134 246 C126 246 126 234 136 232 Z", .paw),
        Part("M72 176 C84 188 84 220 74 234", .shade, opacity: 0.7, line: 3),
        Part("M144 176 C132 188 132 220 142 234", .shade, opacity: 0.7, line: 3),
        Part("M75.1 169.2 C78.6 193 81.4 214.1 83.5 232.6 C84.6 247 101.5 245.8 100.5 231.4 C100 212.5 98.8 191 96.9 166.8 Z", .orange),
        Part("M80.2 206.1 C81.4 215.4 82.6 224.3 83.5 232.6 C84.6 247 101.5 245.8 100.5 231.4 C100.2 222.9 99.9 213.9 99.4 204.3 Z", .paw, seam: 1.6),
        Part("M119.1 166.8 C117.2 191 116 212.5 115.5 231.4 C114.5 245.8 131.4 247 132.5 232.6 C134.6 214.1 137.4 193 140.9 169.2 Z", .orange),
        Part("M116.6 204.3 C116.1 213.9 115.8 222.9 115.5 231.4 C114.5 245.8 131.4 247 132.5 232.6 C133.4 224.3 134.6 215.4 135.8 206.1 Z", .paw, seam: 1.6)
    ]
    static let wave: [Part] = [
        Part("M146 238 C176 248 214 236 222 204 C228 176 214 154 196 144 C194 164 180 170 168 186 C158 200 150 212 134 216 Z", .orange),
        Part("M196 144 C212 152 226 172 223 197 C214 189 208 189 201 188 C195 182 186 186 177 176 C186 165 193 158 196 144 Z", .tip),
        Part("M196 144 C212 152 226 172 223 197 C219 193 217 192 214 191 C216 172 208 156 196 144 Z", .tipShade),
        Part("M78 104 C60 134 40 166 42 206 C43 232 54 242 76 243 L140 243 C162 242 173 232 174 206 C176 166 156 134 138 104 Z", .orange),
        Part("M80 104 C78 126 90 146 98 166 L103 160 L108 180 L113 160 L118 166 C126 146 138 126 136 104 Z", .white, seam: 1.6),
        Part("M78 112 C88 128 98 134 108 134 C118 134 128 128 138 112 L136 102 L80 102 Z", .chest),
        Part("M46 232 C40 232 36 246 46 246 L82 246 C90 246 90 234 80 232 Z", .paw),
        Part("M170 232 C176 232 180 246 170 246 L134 246 C126 246 126 234 136 232 Z", .paw),
        Part("M72 176 C84 188 84 220 74 234", .shade, opacity: 0.7, line: 3),
        Part("M75.1 169.2 C78.6 193 81.4 214.1 83.5 232.6 C84.6 247 101.5 245.8 100.5 231.4 C100 212.5 98.8 191 96.9 166.8 Z", .orange),
        Part("M80.2 206.1 C81.4 215.4 82.6 224.3 83.5 232.6 C84.6 247 101.5 245.8 100.5 231.4 C100.2 222.9 99.9 213.9 99.4 204.3 Z", .paw, seam: 1.6),
        Part("M137 158.6 C171.5 162.9 192.3 146.5 199.4 109.6 C202 93.6 183.3 90.5 180.6 106.4 C177 133.5 164.5 142.5 143 133.4 Z", .orange),
        Part("M186.4 144.3 C193 135.5 197.3 123.9 199.4 109.6 C202 93.6 183.3 90.5 180.6 106.4 C178.4 117.7 174.9 125.6 169.9 130 Z", .paw, seam: 1.6)
    ]
    static let leap: [Part] = [
        Part("M88 112 C74 80.9 35 71.8 6.2 92.7 C-17.8 110.8 -22.2 140.7 -14.2 163.8 C-0.2 151.2 14.3 151.2 31.9 147.9 C55.8 144.4 77 135.9 91.8 127.7 Z", .orange),
        Part("M-14.2 163.8 C-22.2 140.7 -18.9 114.6 0.9 96.4 C5.6 109.2 4.8 119.3 11.3 125.4 C15.5 132.8 22.6 136.9 25.3 149.2 C9.9 152 -2.7 152.6 -14.2 163.8 Z", .tip),
        Part("M-14.2 163.8 C-19.4 145.7 -19.8 128.9 -12 112.5 C-11.7 133.3 -3 146.3 16.5 150.8 C5.5 152.9 -4.2 154.2 -14.2 163.8 Z", .tipShade),
        Part("M100.3 120.6 C88.2 140.7 69.4 155.6 44.1 165.3 C32.6 168.5 36.5 182 47.9 178.7 C78.6 172.4 103.8 159.3 123.7 139.4 Z", .shade),
        Part("M77.6 146.2 C68.1 153.9 56.9 160.3 44.1 165.3 C32.6 168.5 36.5 182 47.9 178.7 C63.1 175.7 76.9 171.1 89.4 164.8 Z", .paw, seam: 1.6),
        Part("M220.2 130.5 C247.6 143.1 276.9 143.9 308.1 132.7 C319.5 129.1 315.2 115.7 303.9 119.3 C276.4 126.8 252.4 123.5 231.8 109.5 Z", .shade),
        Part("M258.9 140.8 C274.8 141.6 291.2 138.9 308.1 132.7 C319.5 129.1 315.2 115.7 303.9 119.3 C288.5 123.4 274.3 124.1 261.2 121.4 Z", .paw, seam: 1.6),
        Part("M78 122 C76 100 100 86 136 88 C170 90 196 84 222 62 L278 92 C280 124 258 148 226 150 C190 152 160 142 132 148 C102 154 80 146 78 122 Z", .orange),
        Part("M240 72 L280 88 C282 122 260 147 230 150 C222 150.5 214 150.5 206 150 C228 138 242 112 240 72 Z", .white, seam: 1.6),
        Part("M130 134 C156 126 184 138 206 134 C196 144 182 147 168 144.5 C152 142 142 146 130 148.5 Z", .shade, opacity: 0.45),
        Part("M82.5 119.3 C83 149.5 73.2 171.5 52.9 185.2 C41.3 190.4 47.5 204.1 59.1 198.8 C92.2 188.5 115.6 165.1 129.5 128.7 Z", .orange),
        Part("M73.4 161.8 C68.7 171 61.9 178.8 52.9 185.2 C41.3 190.4 47.5 204.1 59.1 198.8 C72.5 195.1 84.6 189.1 95.2 180.7 Z", .paw, seam: 1.6),
        Part("M200.7 132.9 C225 162.1 255.2 172.9 291.2 165.4 C303.8 163.3 301.3 148.5 288.8 150.6 C260.8 153.7 240.3 141.9 227.3 115.1 Z", .orange),
        Part("M242.2 164.2 C257.4 169.1 273.7 169.5 291.2 165.4 C303.8 163.3 301.3 148.5 288.8 150.6 C274.3 151.8 261.9 149.2 251.8 142.8 Z", .paw, seam: 1.6),
        Part("M238 90 C242 106 250 114 262 117 C274 114 282 104 285 94 L284 78 L240 78 Z", .chest)
    ]
    static let sniff: [Part] = [
        Part("M76 104 C94.9 75.7 82 37.8 49 24.4 C21 13.7 -6.8 25.8 -22.1 44.8 C-4 50 3.7 62.3 15.8 75.5 C31.5 93.9 49.9 107.3 64.7 115.5 Z", .orange),
        Part("M-22.1 44.8 C-6.8 25.8 17.1 14.8 43.1 21.9 C34.7 32.6 25.7 37.3 24 46.1 C19.9 53.5 20.2 61.7 11.3 70.5 C0.7 59 -6.5 48.6 -22.1 44.8 Z", .tip),
        Part("M-22.1 44.8 C-9.5 30.7 4.5 21.5 22.6 19.4 C5.1 30.7 -1.3 45 5.2 64 C-2.3 55.7 -8.7 48.2 -22.1 44.8 Z", .tipShade),
        Part("M102.7 150 L121.3 150 L109.4 210 C111.5 212 119 213 119 218 L97.3 218 L98 209 Z", .shade),
        Part("M100.9 180.6 L115.9 177.6 L109.4 210 C111.5 212 119 213 119 218 L97.3 218 L98 209 Z", .paw, seam: 1.6),
        Part("M206 158 C214 180 236 200 262 206 C270 208 272 218 266 218 L236 218 C214 212 196 192 190 170 Z", .shade),
        Part("M238 199 C248 203 256 205 262 206 C270 208 272 218 266 218 L236 218 C230 216 226 213 222 210 Z", .paw, seam: 1.6),
        Part("M66 122 C64 94 92 84 124 92 C156 100 184 104 206 96 C218 91 226 84 234 76 L288 112 C286 146 262 176 232 186 C216 190 198 187 184 182 C158 172 140 164 118 164 C88 164 68 150 66 122 Z", .orange),
        Part("M238 104 L288 110 C287 146 262 178 232 186 C214 190 198 187 180 180 C214 172 238 142 238 104 Z", .white, seam: 1.6),
        Part("M238 118 C246 136 258 146 268 147 C278 143 285 133 288 120 L288 106 L240 106 Z", .chest),
        Part("M68 130 C72 108 106 108 112 132 C116 152 102 166 95 178 L78 176 C74 162 66 148 68 130 Z", .orange),
        Part("M76.7 160 L95.3 160 L89.4 210 C91.5 212 99 213 99 218 L77.3 218 L78 209 Z", .orange),
        Part("M77.7 182 L92.7 179 L89.4 210 C91.5 212 99 213 99 218 L77.3 218 L78 209 Z", .paw, seam: 1.6),
        Part("M178 166 C182 190 200 206 224 208 C234 210 236 218 230 218 L200 218 C180 212 164 192 162 170 Z", .orange),
        Part("M196 203 C204 206 214 208 224 208 C234 210 236 218 230 218 L200 218 C194 216 188 213 184 209 Z", .paw, seam: 1.6)
    ]
    static let curl: [Part] = [
        Part("M30 118 C22 66 72 30 134 34 C196 38 232 74 226 118 C222 150 176 160 128 160 C76 160 36 152 30 118 Z", .orange),
        Part("M40 96 C52 58 96 38 140 46 C108 48 68 66 52 118 C44 114 40 106 40 96 Z", .shade, opacity: 0.3)
    ]
    static let curlFront: [Part] = [
        Part("M226 104 C240 140 204 168 150 168 C112 168 84 160 70 142 C92 146 104 134 124 132 C160 130 200 140 226 104 Z", .orange),
        Part("M70 142 C92 146 104 134 124 132 C120 140 126 144 120 150 C122 156 116 160 118 165.5 C96 162 80 154 70 142 Z", .white)
    ]
    static let back: [Part] = [
        Part("M44 214 C30 170 48 108 100 108 C152 108 170 170 156 214 C152 222 48 222 44 214 Z", .orange),
        Part("M100 108 C152 108 170 170 156 214 C154 218 140 220 122 220 C146 190 144 140 100 108 Z", .shade, opacity: 0.35),
        Part("M50 140 C76 160 124 160 150 140 C142 118 126 108 100 108 C74 108 58 118 50 140 Z", .shade, opacity: 0.5),
        Part("M136 218 C166 224 208 218 224 188 C236 164 228 136 214 120 C206 140 190 144 176 162 C164 178 150 192 124 194 Z", .orange),
        Part("M214 120 C228 136 236 160 227 183 C218 174 214 170 206 168 C200 162 190 164 182 155 C194 143 206 138 214 120 Z", .tip),
        Part("M214 120 C228 136 236 160 227 183 C224 179 222 177 219 175 C224 156 222 138 214 120 Z", .tipShade)
    ]
    static let backHead: [Part] = [
        Part("M36 76 C27 46 31 19 42 13 C54 13 77 33 88 52 Z", .orange),
        Part("M36 76 C27 46 31 19 42 13 C46 13 52 16 58 20 C48 34 46 54 50 70 Z", .paw, seam: 1.6),
        Part("M164 76 C173 46 169 19 158 13 C146 13 123 33 112 52 Z", .orange),
        Part("M164 76 C173 46 169 19 158 13 C154 13 148 16 142 20 C152 34 154 54 150 70 Z", .paw, seam: 1.6),
        Part("M100 40 C141 40 170 62 176 88 C182 94 185 100 187 106 C178 107 172 110 166 114 C146 128 124 132 100 132 C76 132 54 128 34 114 C28 110 22 107 13 106 C15 100 18 94 24 88 C30 62 59 40 100 40 Z", .orange)
    ]
    static let peek: [Part] = [
        Part("M44 248 C70 262 96 248 100 216 C102 190 90 178 78 170 C76 188 62 192 52 206 C46 216 40 226 30 230 Z", .orange),
        Part("M78 170 C90 178 102 190 100 214 C94 206 86 204 82 206 C78 198 68 202 62 196 C70 190 77 184 78 170 Z", .tipShade),
        Part("M-47 4 C-43 -14 43 -14 47 4 C51 40 47 90 48 141 C51 174.8 63 203 59 248 C54 260 48 266 42 268 L-42 268 C-48 266 -57 260 -59 248 C-63 203 -51 174.8 -48 141 C-47 90 -51 40 -47 4 Z", .orange),
        Part("M-14 268 C-10 222 10 222 14 268 Z", .shade, opacity: 0.6),
        Part("M-46 10 C-30 32 30 32 46 10 L42 3 L-42 3 Z", .shade, opacity: 0.55),
        Part("M-24 0 C-28 40 -22 67.7 -15 95.9 L-10 88.8 L-5 110 L0 97.3 L5 110 L10 88.8 L15 95.9 C22 67.7 28 40 24 0 Z", .white),
        Part("M-26 18 C-14 27 14 27 26 18 L24 0 L-24 0 Z", .tipShade),
        Part("M-14 260 L-46 256 C-44 268 -48 272 -54 275 C-62 278 -62 282 -56 282 L-16 282 C-12 282 -12 272 -14 260 Z", .paw),
        Part("M14 260 L46 256 C44 268 48 272 54 275 C62 278 62 282 56 282 L16 282 C12 282 12 272 14 260 Z", .paw)
    ]
    static let paw: [Part] = [
        Part("M-17 -2 C-17 -17 17 -17 17 -2 C18 10 15 19 9 19 C6 19 5 17 4 15 C3 19 -3 19 -4 15 C-5 17 -6 19 -9 19 C-15 19 -18 10 -17 -2 Z", .paw),
        Part("M-5 5 L-5 13 M5 5 L5 13", .shine, line: 2)
    ]
    static let ear: [Part] = [
        Part("M36 76 C27 46 31 19 42 13 C54 13 77 33 88 52 Z", .orange),
        Part("M45 60 C39 43 41 31 45.5 27.5 C53 31 63 41 70 50 Z", .ink)
    ]
    static let face: [Part] = [
        Part("M100 37 C141 37 172 58 177 84 C184 90 187 97 189 104 C181 104 176 105 172 107 C174 111 174 114 174 118 C164 114 158 113 152 114 C136 124 118 146 100 146 C82 146 64 124 48 114 C42 113 36 114 26 118 C26 114 26 111 28 107 C24 105 19 104 11 104 C13 97 16 90 23 84 C28 58 59 37 100 37 Z", .orange),
        Part("M12 103.5 C16 95 21 89 26 86 C42 79 66 85 78 99 C88 110 94 113 100 113 C106 113 112 110 122 99 C134 85 158 79 174 86 C179 89 184 95 188 103.5 C181 104 176 105 172 107 C174 111 174 114 174 118 C164 114 158 113 152 114 C136 124 118 146 100 146 C82 146 64 124 48 114 C42 113 36 114 26 118 C26 114 26 111 28 107 C24 105 19 104 12 103.5 Z", .white, seam: 1.6),
        Part("M66 126 C78 137 88 146 100 146 C112 146 122 137 134 126 C122 134 112 137 100 137 C88 137 78 134 66 126 Z", .chest)
    ]
    static let nose: [Part] = [
        Part("M86 121 C86 114 93 112 100 112 C107 112 114 114 114 121 C114 129 106 134 100 134 C94 134 86 129 86 121 Z", .ink)
    ]

    /// Liest die Umriss-Sprache der Vorlage: M (Start), L (Linie), C (Kurve), Z (schließen), alles in festen Koordinaten.
    static func path(_ text: String) -> Path {
        var path = Path()
        var numbers: [CGFloat] = []
        var command = ""
        func finish() {
            let points = stride(from: 0, to: numbers.count - 1, by: 2).map { CGPoint(x: numbers[$0], y: numbers[$0 + 1]) }
            switch command {
            case "M": if let p = points.first { path.move(to: p) }
            case "L": points.forEach { path.addLine(to: $0) }
            case "C":
                for start in stride(from: 0, to: points.count - 2, by: 3) {
                    path.addCurve(to: points[start + 2], control1: points[start], control2: points[start + 1])
                }
            case "Z": path.closeSubpath()
            default: break
            }
            numbers = []
        }
        for token in text.replacingOccurrences(of: "([A-Z])", with: " $1 ", options: .regularExpression).split(separator: " ") {
            if let value = Double(token) {
                numbers.append(CGFloat(value))
            } else {
                finish()
                command = String(token)
            }
        }
        finish()
        return path
    }
}
