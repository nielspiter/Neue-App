import SwiftUI
import PhotoCore

/// Ein Zeichen auf der Gefahr-Seite, das ein Kind ohne Lesen versteht.
enum DangerSign: Hashable {
    case noHands, noMouth, adult

    var symbol: String {
        switch self {
        case .noHands: return "hand.raised.fill"
        case .noMouth: return "mouth.fill"
        case .adult: return "figure.and.child.holdinghands"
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
struct DangerSize: Equatable {
    let title: CGFloat
    let note: Font.TextStyle
    let sign: CGFloat
    /// Höhe der Wiese mit Fuchs und Fund.
    let stage: CGFloat
    let gap: CGFloat
    /// Name und Erklärung, 1 = wie auf der bisherigen Seite.
    let words: CGFloat

    static let large = DangerSize(title: 44, note: .title2, sign: 100, stage: 206, gap: 12, words: 1)
    static let medium = DangerSize(title: 40, note: .title3, sign: 86, stage: 172, gap: 10, words: 0.9)
    static let small = DangerSize(title: 35, note: .headline, sign: 70, stage: 136, gap: 8, words: 0.8)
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
            Text(words.rest)
                .font(.fox(measure.note, .heavy))
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Die runden Zeichen nebeneinander. VoiceOver überspringt sie: Der Satz darüber sagt dasselbe.
struct DangerSigns: View {
    let signs: [DangerSign]
    let size: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(signs.enumerated()), id: \.offset) { index, sign in
                if index > 0 { Spacer(minLength: 10) }
                picture(sign)
            }
        }
        .frame(maxWidth: signs.count > 2 ? .infinity : size * 2.6, alignment: .leading)
        .accessibilityHidden(true)
    }

    private func picture(_ sign: DangerSign) -> some View {
        Image(systemName: sign.symbol)
            .font(.system(size: size * (sign == .noMouth ? 0.36 : 0.46), weight: .semibold))
            .foregroundStyle(sign.isForbidden ? Color.foxInk : Color.white)
            .frame(width: size, height: size)
            .background(sign.isForbidden ? Color.room : Color.foxDeep, in: Circle())
            .overlay { if sign.isForbidden { bar } }
            .overlay { if sign.isForbidden { Circle().strokeBorder(Color.foxDeep, lineWidth: 5) } }
    }

    /// Schräger Balken mit hellem Rand, damit das Zeichen darunter erkennbar bleibt.
    private var bar: some View {
        ZStack {
            Rectangle().fill(Color.room).frame(width: size, height: 11)
            Rectangle().fill(Color.foxDeep).frame(width: size, height: 5)
        }
        .rotationEffect(.degrees(45))
        .clipShape(Circle())
    }
}

/// „Das stimmt nicht“ als erkennbarer Knopf: Kapsel mit Rand, 44 Punkt hoch.
struct WrongButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(T("result.wrong"))
                .font(.fox(.callout, .bold))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .frame(minHeight: 44)
                .overlay { Capsule().strokeBorder(Color.foxOutline, lineWidth: 1.5) }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
