import SwiftUI
import PhotoCore

/// Ein Zeichen auf der Gefahr-Seite, das ein Kind ohne Lesen versteht.
enum DangerSign: Hashable {
    case noHands, noMouth, adult

    /// Apples Zeichen; `nil` = eigene Zeichnung (`EatingFace`): Lippen allein verschwanden unter dem Balken.
    var symbol: String? {
        switch self {
        case .noHands: return "hand.raised.fill"
        case .noMouth: return nil
        case .adult: return "figure.and.child.holdinghands"
        }
    }

    /// Kurzes Wort unter dem Zeichen: Ohne Text blieben die Zeichen ein Rätsel.
    var key: String {
        switch self {
        case .noHands: return "danger.sign.touch"
        case .noMouth: return "danger.sign.mouth"
        case .adult: return "danger.sign.adult"
        }
    }

    /// Verbote sind durchgestrichen, „hol einen Erwachsenen“ ist ein volles Schild.
    var isForbidden: Bool { self != .adult }

    /// Nur, was der Schutzsatz auch sagt: Bei „Stopp! Bleib weg davon“ geht es nicht ums Essen.
    static func all(for level: SafetyLevel) -> [DangerSign] {
        switch level {
        case .none: return []
        case .dontTouch: return [.noHands, .adult]
        case .dontEat, .askFirst, .askAdult: return [.noHands, .noMouth, .adult]
        case .keepAway: return [.noHands, .adult]
        }
    }
}

/// Größen der Gefahr-Seite: von reichlich Platz bis iPhone SE.
struct DangerSize: Hashable {
    let title: CGFloat
    let note: Font.TextStyle
    let sign: CGFloat
    /// Höhe der Wiese mit Fuchs und Fund. 0 = keine Wiese: Der Fund steht dann in der Kammer neben seinem Namen.
    let stage: CGFloat
    let gap: CGFloat
    /// Name und Erklärung, 1 = wie auf der bisherigen Seite.
    let words: CGFloat

    static let large = DangerSize(title: 44, note: .title2, sign: 84, stage: 206, gap: 12, words: 1)
    /// Kleine iPhones: Warnung, Zeichen, Fund, Name und Erklärung stehen zusammen im ersten Bild.
    static let tiny = DangerSize(title: 34, note: .headline, sign: 50, stage: 0, gap: 8, words: 0.8)

    /// Von groß nach klein in kleinen Schritten: So bleibt unter der Kammer kein leeres Feld.
    static let all: [DangerSize] = [
        large,
        DangerSize(title: 42, note: .title3, sign: 78, stage: 188, gap: 12, words: 1),
        DangerSize(title: 40, note: .title3, sign: 72, stage: 168, gap: 10, words: 0.95),
        DangerSize(title: 38, note: .title3, sign: 66, stage: 150, gap: 10, words: 0.9),
        DangerSize(title: 36, note: .headline, sign: 62, stage: 138, gap: 10, words: 0.85),
        DangerSize(title: 35, note: .headline, sign: 58, stage: 124, gap: 8, words: 0.8),
        tiny
    ]
}

/// Überschrift „Vorsicht!“ (oder „Stopp!“) und darunter der Rest des Schutzsatzes.
struct DangerHeader: View {
    let note: String
    let measure: DangerSize
    /// Schriftgröße des iPhones, 1 = normal.
    let scale: CGFloat

    /// Der Ausruf am Anfang wird zur Überschrift: „Vorsicht! Nicht anfassen …“. Beginnt der Satz ohne kurzen Ausruf, bleibt er ganz,
    /// und darüber steht der Ausruf des anderen Schutzsatzes.
    static func split(_ note: String) -> (head: String?, rest: String) {
        guard let mark = note.firstIndex(of: "!") else { return (nil, note) }
        let head = String(note[...mark])
        let rest = note[note.index(after: mark)...].trimmingCharacters(in: .whitespacesAndNewlines)
        return head.count > 14 || rest.isEmpty ? (nil, note) : (head, rest)
    }

    static func words(for note: String) -> (head: String?, rest: String) {
        let own = split(note)
        return (own.head ?? split(T("safety.ask_adult.note")).head, own.rest)
    }

    var body: some View {
        let words = Self.words(for: note)
        VStack(alignment: .leading, spacing: 4) {
            if let head = words.head {
                Text(head)
                    .font(.system(size: measure.title * min(1.2, scale), weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.foxAccentText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    // Frei für das Schließen-Kreuz.
                    .padding(.trailing, 56)
                    .accessibilityAddTraits(.isHeader)
            }
            SentenceLines(text: words.rest)
                .font(.fox(measure.note, .heavy))
                .foregroundStyle(Color.foxInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Die Zeichen nebeneinander auf einer Tafel, jedes mit seinem Wort: Schilder, keine Knöpfe. Verbote sind rund und durchgestrichen,
/// „Erwachsene holen“ ist eckig wie ein Hinweisschild. VoiceOver überspringt sie: Der Satz darüber sagt dasselbe.
struct DangerSigns: View {
    let signs: [DangerSign]
    let size: CGFloat

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            ForEach(signs, id: \.self) { sign in
                VStack(spacing: 5) {
                    picture(sign)
                    Text(T(sign.key))
                        .font(.fox(.subheadline, .heavy))
                        .foregroundStyle(Color.foxInk)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        // Drei Spalten: Noch größer bräche „Erwachsene“ mitten im Wort. Der Satz darüber wächst ganz mit.
                        .dynamicTypeSize(...DynamicTypeSize.large)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(Color.room, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }

    private func picture(_ sign: DangerSign) -> some View {
        // Halbe Seite = Kreis, kleine Ecken = eckiges Hinweisschild.
        let shape = RoundedRectangle(cornerRadius: sign.isForbidden ? size / 2 : size * 0.2)
        return figure(sign)
            .foregroundStyle(sign.isForbidden ? Color.foxInk : Color.white)
            .frame(width: size, height: size)
            .background(sign.isForbidden ? Color.room : Color.foxDeep, in: shape)
            .overlay { if sign.isForbidden { bar(edge: sign == .noMouth ? 8.5 : 11) } }
            .overlay { if sign.isForbidden { Circle().strokeBorder(Color.foxDeep, lineWidth: 5) } }
    }

    @ViewBuilder private func figure(_ sign: DangerSign) -> some View {
        if let symbol = sign.symbol {
            Image(systemName: symbol).font(.system(size: size * (sign == .noHands ? 0.52 : 0.46), weight: .semibold))
        } else {
            EatingFace().frame(width: size, height: size).clipShape(Circle())
        }
    }

    /// Schräger Balken mit hellem Rand, damit das Zeichen darunter erkennbar bleibt.
    private func bar(edge: CGFloat) -> some View {
        ZStack {
            Rectangle().fill(Color.room).frame(width: size, height: edge)
            Rectangle().fill(Color.foxDeep).frame(width: size, height: 5)
        }
        .rotationEffect(.degrees(45))
        // Erst die ganze Fläche, dann der Kreis: Sonst bliebe vom Balken nur ein Punkt in der Mitte.
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

/// Ein Kopf von der Seite mit offenem Mund, davor ein Löffel. Der Balken läuft durch den Hinterkopf: Mund und Löffel bleiben frei.
struct EatingFace: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addPath(Self.head)
        let bowl = CGAffineTransform(translationX: 22, y: 66).rotated(by: -8 * .pi / 180)
        path.addPath(Path(ellipseIn: CGRect(x: -13, y: -6.5, width: 26, height: 13)), transform: bowl)
        var handle = Path()
        handle.move(to: CGPoint(x: 12, y: 69))
        handle.addLine(to: CGPoint(x: -2, y: 77))
        path.addPath(handle.strokedPath(StrokeStyle(lineWidth: 6, lineCap: .round)))
        // Gezeichnet auf 100 x 100, hier auf die Größe des Zeichens gebracht.
        let unit: CGFloat = min(rect.width, rect.height) / 100
        let place = CGAffineTransform(translationX: rect.minX + 11 * unit, y: rect.minY + 15 * unit).scaledBy(x: 0.8 * unit, y: 0.8 * unit)
        return path.applying(place)
    }

    private static let head: Path = {
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
        var path = Path()
        // Hinterkopf und Nacken
        path.move(to: at(52, 14))
        path.addCurve(to: at(86, 47), control1: at(73, 13), control2: at(86, 28))
        path.addCurve(to: at(78, 76), control1: at(86, 60), control2: at(80, 68))
        path.addLine(to: at(79, 92))
        path.addLine(to: at(50, 92))
        // Kinn und offener Mund
        path.addCurve(to: at(42, 83), control1: at(50, 86), control2: at(48, 83))
        path.addCurve(to: at(31, 75), control1: at(35, 83), control2: at(31, 81))
        path.addLine(to: at(32, 70))
        path.addLine(to: at(47, 63))
        path.addLine(to: at(29, 59))
        // Oberlippe, Nase, Stirn
        path.addCurve(to: at(29, 53), control1: at(27, 57), control2: at(28, 55))
        path.addLine(to: at(23, 50))
        path.addCurve(to: at(23, 45), control1: at(21, 49), control2: at(21, 47))
        path.addLine(to: at(31, 33))
        path.addCurve(to: at(52, 14), control1: at(33, 21), control2: at(41, 14))
        path.closeSubpath()
        return path
    }()
}

/// „Das stimmt nicht“ leise als unterstrichenes Wort, 44 Punkt hoch: „Vorlesen“ daneben ist wichtiger.
struct WrongButton: View {
    var inset: CGFloat = 14
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(T("result.wrong"))
                .font(.fox(.callout, .bold))
                .underline()
                .foregroundStyle(Color.foxQuiet)
                .multilineTextAlignment(.center)
                .padding(.horizontal, inset)
                .padding(.vertical, 6)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
