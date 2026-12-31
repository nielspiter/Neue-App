import SwiftUI
import PhotoCore

extension Color {
    /// Kräftige Farbe des Foto-Knopfs und der Warnzeichen: Weiß darauf bleibt gut lesbar.
    static let foxDeep = Color(uiColor: UIColor(rgb: 0xC23F0B))
}

/// Maße der Szene auf der neuen Startseite. Der Knopf und die Kammer wachsen mit dem Platz, der Fuchs bekommt den Rest.
struct StartScene: Equatable {
    /// Höhe der Graslinie, auf der der Fuchs steht.
    let hill: CGFloat
    let foxHeight: CGFloat
    /// Durchmesser des Knopfs, ohne den weißen Ring.
    let button: CGFloat
    let ring: CGFloat
    let buttonTop: CGFloat
    let roomTop: CGFloat
    let roomHeight: CGFloat

    static let smallestFox: CGFloat = 84

    /// Breite und Schriftgröße der Beschriftung: Sie steht unter der Mitte, dort ist der Kreis schon schmaler.
    var labelWidth: CGFloat { button * 0.62 }
    var labelSize: CGFloat { button * 0.13 }

    init(height: CGFloat) {
        let grow = min(1, max(0, (height - 380) / 170))
        let ring = 9 + 2 * grow
        let above = 17 + 4 * grow
        let tunnel = 18 + 10 * grow
        let room = 110 + 26 * grow
        let bottom = 8 + 4 * grow
        let fixed = above + tunnel + room + bottom
        // Ist der Platz sehr knapp (lange Aufgabe, große Schrift), wird zuerst der Knopf etwas kleiner.
        let wanted = 126 + 64 * grow
        let button = max(100, min(wanted, height - fixed - Self.smallestFox))
        let hill = max(0, height - fixed - button)
        self.ring = ring
        self.button = button
        self.hill = hill
        foxHeight = min(196, max(0, hill - 2))
        buttonTop = hill + above
        roomTop = hill + above + button + tunnel
        roomHeight = room
    }
}

/// Neue Startseite: oben die Aufgabe, auf der Wiese der Fuchs, darunter ein großer runder Knopf, der in den Bau führt.
struct BoldStart: View {
    let speech: [String]
    let dot: KidColor?
    let finds: [Find]
    let solution: Find?
    let asleep: Bool
    let waiting: [URL]
    let reader: ReadAloud
    let size: CGSize
    let onDiscover: (URL?) -> Void
    let onParents: () -> Void

    /// Wächst mit der Schriftgröße des iPhones.
    @ScaledMetric(relativeTo: .largeTitle) private var scaled: CGFloat = 40

    /// iPhone SE und ähnliche.
    private var isLow: Bool { size.height < 650 }
    private var margin: CGFloat { isLow ? 20 : 24 }
    private var titleSize: CGFloat { (isLow ? 35 : 46) * min(1.15, scaled / 40) }

    var body: some View {
        VStack(spacing: 0) {
            // „Vorlesen“ hat oben links seinen eigenen Platz, weit weg von der Überschrift.
            PageHeader(onParents: onParents)
                .overlay(alignment: .leading) {
                    ReadCapsule(reader: reader, parts: speech.map { .init($0) })
                        .padding(.leading, margin)
                        .padding(.top, 6)
                }
            VStack(alignment: .leading, spacing: isLow ? 4 : 8) {
                headline
                if speech.count > 1 { rule(speech[1]) }
            }
            .padding(.horizontal, margin)
            .padding(.top, isLow ? 6 : 12)
            GeometryReader { area in
                scene(StartScene(height: area.size.height), width: area.size.width)
            }
            .padding(.top, 6)
        }
        .background(Color.burrowSky)
    }

    // MARK: Aufgabe

    private var headline: some View {
        words
            .font(.system(size: titleSize, weight: .heavy, design: .rounded))
            .foregroundStyle(Color.foxInk)
            .lineLimit(3)
            .minimumScaleFactor(0.5)
            // Platz für zwei Zeilen; eine lange Aufgabe wird kleiner und nimmt eine dritte.
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: titleSize * 2.45, alignment: .topLeading)
            .accessibilityLabel(speech[0])
            .accessibilityAddTraits(.isHeader)
    }

    /// Der Farbfleck gehört zur letzten Zeile und bricht nie allein um.
    private var words: Text {
        let title = Text(speech[0])
        guard let dot else { return title }
        let spot = Text(Image(systemName: "circle.fill")).foregroundColor(dot.color)
        return title + Text("\u{00A0}") + spot
    }

    /// Der Schutzsatz unter jeder Aufgabe, mit demselben Zeichen wie bei den Funden.
    private func rule(_ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: SafetyLevel.dontTouch.symbol)
                .foregroundStyle(Color.foxAccentText)
                .accessibilityHidden(true)
            // Eine Zeile, sonst je Satz eine; nur wenn auch das nicht passt, bricht der Text frei um.
            ViewThatFits(in: .horizontal) {
                Text(text).lineLimit(1)
                Text(Self.bySentence(text)).lineLimit(2).fixedSize(horizontal: false, vertical: true)
                Text(text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Color.foxInk)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
        }
        .font(.fox(.headline, .heavy))
    }

    /// Umbruch nach dem ersten Satz: „Zusammen mit einem Erwachsenen.“ / „Nur anschauen.“
    static func bySentence(_ text: String) -> String {
        guard let end = text.range(of: ". ") else { return text }
        return text.replacingCharacters(in: end, with: ".\n")
    }

    // MARK: Szene

    private func scene(_ plan: StartScene, width: CGFloat) -> some View {
        let hill = Hill(left: plan.hill + 24, top: plan.hill, right: plan.hill + 20)
        return ZStack(alignment: .topLeading) {
            Meadow(hill: hill, tufts: [0.03, 0.09, 0.86, 0.93, 0.98])
            room(plan)
                .frame(width: max(0, width - 2 * margin + 12), height: plan.roomHeight)
                .offset(x: margin - 6, y: plan.roomTop)
            fox(plan, width: width)
            if let solution { found(solution, plan: plan, width: width) }
            photoButton(plan)
                .offset(x: width / 2 - plan.button / 2 - plan.ring, y: plan.buttonTop - plan.ring)
        }
        .frame(width: width, alignment: .topLeading)
    }

    /// Der Fuchs steht über dem Knopf; ist für heute Schluss, schläft er dort.
    private func fox(_ plan: StartScene, width: CGFloat) -> some View {
        let pose = asleep ? FoxView.Pose.curl : .sniff
        let box = pose.box
        let height = asleep ? plan.foxHeight * 0.8 : plan.foxHeight
        let wide = min(width * 0.62, height * box.width / box.height)
        let tall = wide * box.height / box.width
        let sink = pose.foot * wide / box.width
        let left = asleep ? width / 2 - wide / 2 : width / 2 - wide * 0.62
        return FoxView(pose: pose, width: wide, look: CGPoint(x: 0.6, y: asleep ? 0 : -0.3), mood: asleep ? nil : .calm)
            .offset(x: left, y: plan.hill - tall + sink + 3)
    }

    /// Der Fund, der die Aufgabe geschafft hat, steht rechts neben dem Fuchs auf der Wiese.
    private func found(_ find: Find, plan: StartScene, width: CGFloat) -> some View {
        let side = min(96, max(52, plan.foxHeight * 0.55), width * 0.22)
        return FindSticker(find: find, size: side, standing: true)
            .accessibilityElement()
            .accessibilityLabel(find.shownName)
            .offset(x: width - 14 - side, y: plan.hill + 12 - side)
    }

    private func photoButton(_ plan: StartScene) -> some View {
        let whole = plan.button + 2 * plan.ring
        return Button { onDiscover(nil) } label: {
            VStack(spacing: plan.button * 0.03) {
                Image(systemName: "camera")
                    .font(.system(size: plan.button * 0.3, weight: .semibold))
                    .accessibilityHidden(true)
                Text(T("home.go"))
                    .font(.system(size: plan.labelSize, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .frame(width: plan.labelWidth)
            }
            .foregroundStyle(Color.white)
            .frame(width: plan.button, height: plan.button)
            .background(Color.foxDeep, in: Circle())
            .frame(width: whole, height: whole)
            .background(Color.room, in: Circle())
            .contentShape(Circle())
        }
        .buttonStyle(RoundPressStyle())
        .accessibilityLabel(T("home.go"))
    }

    // MARK: Kammer

    private func room(_ plan: StartScene) -> some View {
        Group {
            if let first = waiting.first {
                // Wartende Fotos gehen vor: Die Funde stehen weiter im Bau.
                Button(T("home.waiting", waiting.count)) { onDiscover(first) }
                    .buttonStyle(SkyButtonStyle())
            } else if finds.isEmpty {
                Text(T("home.empty"))
                    .font(.fox(.title3, .heavy))
                    .foregroundStyle(Color.foxInk)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.center)
            } else {
                recent(plan)
            }
        }
        .padding(.horizontal, 26)
        .padding(.top, 16)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ChamberBackground(seed: 4)
                .tunnelUp(seed: 4, width: 56, fromChamber: false)
        }
    }

    private func recent(_ plan: StartScene) -> some View {
        let tall = plan.roomHeight - 16 - 12 - 22 - 6 - DenFloor.height
        return VStack(alignment: .leading, spacing: 6) {
            Text(T("home.recent"))
                .font(.fox(.headline, .heavy))
                .foregroundStyle(Color.foxInk)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: 22)
            HStack(spacing: 14) {
                ForEach(finds) { find in
                    FindSticker(find: find, size: tall * 1.15, standing: true, tall: tall)
                        .accessibilityElement()
                        .accessibilityLabel(find.shownName)
                }
                if finds.count < 3 {
                    // Nur ein ruhiger Satz: Ein Rahmen sähe wie ein Knopf aus.
                    Text(T("home.empty"))
                        .font(.fox(.subheadline, .semibold))
                        .foregroundStyle(Color.foxQuiet)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .multilineTextAlignment(.trailing)
                } else {
                    Spacer(minLength: 0)
                }
            }
            .frame(height: tall)
            .padding(.bottom, DenFloor.height)
            .background(alignment: .bottom) { DenFloor() }
        }
    }
}

/// Der runde Knopf gibt beim Drücken nur leicht nach.
private struct RoundPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.85 : 1)
    }
}
