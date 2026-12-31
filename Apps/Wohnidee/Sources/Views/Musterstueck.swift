import SwiftUI
import UIKit
import PhotoCore

/// Das Beispielzimmer nach jedem Schritt des Beispiel-Vorschlags: 0 = vorher, 5 = fertig. Alle Bilder haben denselben Ausschnitt.
/// Mit KI erzeugte Beispielbilder, darum überall als Beispiel beschriftet und nie im Foto des Nutzers.
enum Beispielraum {
    static let names = ["DemoBefore", "DemoStep1", "DemoProgress", "DemoStep3", "DemoStep4", "DemoRoom"]
    static var last: Int { names.count - 1 }
    /// Das rechte Kissen: Darauf soll keine Nummer liegen. In Anteilen von Breite und Höhe, in allen sechs Bildern gleich.
    static let pillow = CGRect(x: 0.585, y: 0.515, width: 0.12, height: 0.12)

    /// Die große Papierleuchte; es gibt sie ab dem vierten Schritt.
    static let lamp = CGRect(x: 0.575, y: 0.155, width: 0.165, height: 0.215)

    /// Die Tasse auf dem Couchtisch, in allen sechs Bildern gleich.
    static let cup = CGRect(x: 0.498, y: 0.675, width: 0.035, height: 0.055)
    /// Steckdose und Kabel neben der Kommode; mit der Kommode verschwindet im letzten Schritt auch das Kabel.
    static let cable = CGRect(x: 0.73, y: 0.62, width: 0.04, height: 0.105)

    /// Was im Zimmer nach so vielen Schritten keine Nummer verdecken oder berühren soll.
    static func keepsFree(after steps: Int) -> [CGRect] {
        var things = [pillow, cup]
        if steps >= 4 { things.append(lamp) }
        if steps < last { things.append(cable) }
        return things
    }

    /// Sofa, Couchtisch (Platte und Beine), Kommode oder Pflanze und Leuchte: Preisschilder stehen daneben oder darüber.
    static func furniture(after steps: Int) -> [CGRect] {
        let sofa = CGRect(x: 0.312, y: 0.516, width: 0.412, height: 0.257)
        let top = CGRect(x: 0.354, y: 0.694, width: 0.219, height: 0.092)
        let legs = CGRect(x: 0.364, y: 0.785, width: 0.193, height: 0.094)
        let corner = CGRect(x: 0.758, y: 0.46, width: 0.16, height: 0.3)
        let small = CGRect(x: 0.628, y: 0.065, width: 0.06, height: 0.191)
        return [sofa, top, legs, corner, steps >= 4 ? lamp : small]
    }

    static func image(after steps: Int) -> UIImage? { names.indices.contains(steps) ? UIImage(named: names[steps]) : nil }
}

/// Zeigt an einem Ausschnitt aus dem fertigen Beispielzimmer, was für ein Stück ein Schritt meint. Die KI liefert kein Bild: Darum
/// erscheint er nur, wenn der Schritt das Stück eindeutig nennt, neben dem Text und immer als Beispiel beschriftet.
enum Musterstueck: String, CaseIterable {
    case vorhang, tisch, leuchte, pflanze

    /// Quadratischer Ausschnitt aus dem fertigen Beispielzimmer: Mitte in Anteilen von Breite und Höhe, Seite in Anteilen der Höhe.
    var crop: (x: CGFloat, y: CGFloat, side: CGFloat) {
        switch self {
        case .vorhang: return (0.125, 0.47, 0.32)
        case .tisch: return (0.465, 0.775, 0.38)
        case .leuchte: return (0.657, 0.25, 0.32)
        case .pflanze: return (0.833, 0.53, 0.44)
        }
    }

    // MARK: Welches Stück passt

    /// `room`: Raumart. Draußen und im Bad passen die Stücke nicht.
    static func passend(zu change: InteriorProposal.Change, room: String?) -> Musterstueck? {
        guard let room, RoomKind.indoor.contains(room), room != "bathroom" else { return nil }
        let title = plain(change.title)
        func has(_ parts: [String]) -> Bool { parts.contains { title.contains($0) } }
        switch change.kind {
        case "textile": return has(curtain) && !has(unlike) ? .vorhang : nil
        case "furniture": return has(table) && !has(unlike) ? .tisch : nil
        case "light": return has(paper) && !has(unlike) ? .leuchte : nil
        case "plants": return has(plant) && has(large) ? .pflanze : nil
        default: return nil
        }
    }

    /// Kleinbuchstaben ohne Akzente.
    private static func plain(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
            .replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "ß", with: "ss")
    }

    // Wortstämme in allen acht Sprachen.
    private static let table = ["couchtisch", "sofatisch", "coffee table", "table basse", "mesa de centro", "tavolino basso", "tavolino da salotto", "salontafel",
                                "niski stolik", "stolik kawowy"]
    private static let paper = ["papier", "paper", "papel", "carta"]
    private static let curtain = ["vorhang", "gardine", "curtain", "rideau", "cortina", "tende ", "tenda", "gordijn", "zaslon"]
    private static let plant = ["pflanze", "plant", "pianta", "roslin"]
    private static let large = ["gros", "large", "tall", "big ", "grand", "gran ", "alta", "alto", "haute", "hohe", "duz", "wysok", "grot", "hoge"]
    /// Material oder Farbe, die dem Beispielstück widerspricht, oder nur eine Stange.
    private static let unlike = ["glas", "verre", "vidrio", "cristal", "vetro", "vidro", "szkl", "marmor", "marbl", "marbre", "marmol", "marmo", "marmur",
                                 "metal", "schwarz", "black", "noir", "negr", "nero", "pret", "zwart", "czarn", "dunk", "dark", "fonce", "oscur", "escur",
                                 "scur", "donker", "ciemn", "nussbaum", "walnut", "noyer", "nogal", "noce", "nogueira", "noten", "orzech", "stange"]
}

/// Der Ausschnitt mit seinem Schild, für die Stelle neben dem Titel.
struct MusterKarte: View {
    let piece: Musterstueck
    var side: CGFloat = 104

    var body: some View {
        let crop = piece.crop
        VStack(spacing: 3) {
            FotoAusschnitt(image: Beispielraum.image(after: Beispielraum.last) ?? UIImage(), x: crop.x, y: crop.y, share: crop.side, side: side)
            Text(T("ideas.example.label")).font(Grundriss.small).foregroundStyle(Grundriss.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: side)
        }
        .accessibilityHidden(true)
    }
}

/// Quadratischer Ausschnitt aus einem Foto: Mitte in Anteilen von Breite und Höhe, `share` = Seite in Anteilen der kürzeren Bildseite.
/// Am Rand rückt er so weit nach innen, dass er ganz im Bild liegt.
struct FotoAusschnitt: View {
    let image: UIImage
    let x: CGFloat
    let y: CGFloat
    let share: CGFloat
    let side: CGFloat
    var radius: CGFloat = Grundriss.radius

    var body: some View {
        let scale = side / max(share * min(image.size.width, image.size.height), 1)
        let width = image.size.width * scale
        let height = image.size.height * scale
        Image(uiImage: image).resizable()
            .frame(width: width, height: height)
            .offset(x: min(max(side / 2 - width * x, side - width), 0), y: min(max(side / 2 - height * y, side - height), 0))
            .frame(width: side, height: side, alignment: .topLeading)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .accessibilityHidden(true)
    }
}
