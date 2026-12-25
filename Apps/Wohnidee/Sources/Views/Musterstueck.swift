import SwiftUI
import PhotoCore

/// Freigestellte Beispielstücke aus dem eigenen Beispielzimmer (`marke/szenen/freisteller.py`). Sie zeigen, was für ein Stück ein Schritt
/// meint. Die KI liefert kein Bild: Darum erscheint ein Stück nur, wenn der Schritt es eindeutig nennt, und immer als Beispiel beschriftet.
enum Musterstueck: String, CaseIterable {
    case vorhang = "Vorhang"
    case tisch = "Tisch"
    case leuchte = "Leuchte"
    case pflanze = "Pflanze"

    var imageName: String { "Muster-\(rawValue)" }

    /// Größe in Anteilen der langen Seite des Fotos, wie im Beispielzimmer. Im fremden Zimmer ist sie nur ungefähr richtig.
    private var share: CGSize {
        switch self {
        case .vorhang: return CGSize(width: 0.081, height: 0.423)
        case .tisch: return CGSize(width: 0.216, height: 0.163)
        case .leuchte: return CGSize(width: 0.138, height: 0.153)
        case .pflanze: return CGSize(width: 0.142, height: 0.354)
        }
    }

    /// Punkt des Stücks, der auf der Stelle des Schritts liegt: beim Tisch die Platte, sonst etwa die Mitte.
    private var grip: CGPoint {
        switch self {
        case .vorhang: return CGPoint(x: 0.46, y: 0.52)
        case .tisch: return CGPoint(x: 0.5, y: 0.19)
        case .leuchte: return CGPoint(x: 0.46, y: 0.45)
        case .pflanze: return CGPoint(x: 0.62, y: 0.58)
        }
    }

    /// Lage des Stücks auf dem Bildschirm; `area` ist das ganze Foto (`SpotMap.fill`), `point` die Stelle des Schritts.
    func rect(at point: CGPoint, area: CGRect) -> CGRect {
        let side = max(area.width, area.height)
        let size = CGSize(width: side * share.width, height: side * share.height)
        return CGRect(x: point.x - size.width * grip.x, y: point.y - size.height * grip.y, width: size.width, height: size.height)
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

/// Das Beispielstück auf einer ruhigen Fläche, für die Stelle neben dem Titel.
struct MusterKarte: View {
    let piece: Musterstueck

    var body: some View {
        VStack(spacing: 3) {
            Image(piece.imageName).resizable().scaledToFit()
                .padding(8)
                .frame(width: 92, height: 92)
                .background(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).fill(Grundriss.card))
            Text(T("ideas.example.label")).font(Grundriss.small).foregroundStyle(Grundriss.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: 92)
        }
        .accessibilityHidden(true)
    }
}
