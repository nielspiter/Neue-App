import CoreGraphics
import Foundation

/// Welches gezeichnete Ortsbild zu einem Plan gehört. Es wird aus dem Text des Plans gelesen („Eislaufen am Rathausplatz“ →
/// Eisfläche), in allen acht Sprachen. Findet sich nichts, steht eine Straße da. Reine Regel, nur auf dem iPhone.
enum PlaceMotif: String, CaseIterable {
    case ice, market, museum, reading, stage, water, cafe, dinner, park, street

    /// Wortteile je Ort, klein und ohne Akzente. Mit „=“ davor muss das ganze Wort passen.
    private var hints: [String] {
        switch self {
        case .ice:
            return ["eislauf", "eisbahn", "schlittschuh", "skating", "ice rink", "patin a glace", "patinoire", "patinaje", "patinag",
                    "pattinag", "schaats", "łyzw", "lyzw", "lodowisk"]
        case .market:
            return ["markt", "market", "marche aux", "marche de", "brocante", "mercad", "mercat", "feira", "=targ", "streetfood",
                    "street food"]
        case .museum:
            return ["museu", "museo", "musee", "muzeum", "ausstellung", "exhibition", "exposi", "mostra", "tentoonstelling", "wystaw",
                    "galerie", "galler", "galeri", "bruegel", "bruegla", "=khm", "hamburger bahnhof"]
        case .reading:
            return ["lesung", "literatur", "buch", "bibliothek", "book", "=reading", "librar", "=lecture", "livre", "=lectura", "libro",
                    "=lettura", "libri", "=leitura", "livro", "=lezing", "boek", "czytani", "ksiaz", "ksieg"]
        case .stage:
            return ["konzert", "concert", "concierto", "koncert", "theat", "teatr", "=oper", "opera", "=kino", "cinema", "cine", "=film",
                    "movie", "bioscoop", "kabarett", "comedy", "=jazz"]
        case .water:
            return ["kanal", "canal", "donau", "danube", "=spree", "fluss", "ufer", "river", "=lake", "=seine", "riviere", "=rio", "fiume",
                    "=lago", "=lac", "gracht", "rivier", "rzek", "jezior", "wisł", "wisl", "hafen", "bootsfahrt", "strand", "beach"]
        case .cafe:
            return ["kaffee", "cafe", "coffee", "caffe", "koffie", "=kawa", "=kawe", "=kawy", "kawiarn", "kuchen", "=cake", "=melange",
                    "fruhstuck", "breakfast", "brunch", "=tee", "=tea"]
        case .dinner:
            return ["abendessen", "=essen", "restaurant", "=wein", "=bar", "=glas", "cocktail", "=bier", "dinner", "=wine", "=drink", "diner",
                    "=vin", "=verre", "=cena", "=vino", "=copa", "jantar", "vinho", "=wijn", "kolacj", "=wino", "=wina", "pizza", "=pasta", "sushi",
                    "kochen", "cooking"]
        case .park:
            return ["park", "parc", "=parque", "spazier", "=walk", "balade", "promenade", "=paseo", "passeggiata", "passeio", "wandel",
                    "spacer", "prater", "=feld", "garten", "garden", "jardin", "giardin", "wandern", "hike", "hiking", "drachen", "picknick",
                    "picnic", "=wald", "=zoo"]
        case .street:
            return []
        }
    }

    /// Zuerst zählt, was vor dem Komma steht („Lesung, danach ein Glas“ → Lesung), dann der ganze Satz.
    static func of(_ what: String) -> PlaceMotif {
        let text = what.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
        let first = text.split(separator: ",").first.map(String.init) ?? text
        return match(first) ?? match(text) ?? .street
    }

    private static func match(_ text: String) -> PlaceMotif? {
        let words = Set(text.split { !$0.isLetter }.map(String.init))
        return allCases.first { motif in
            motif.hints.contains { hint in
                hint.hasPrefix("=") ? words.contains(String(hint.dropFirst())) : text.contains(hint)
            }
        }
    }
}

/// Licht im Ortsbild: Es folgt der Uhrzeit des Plans. So sieht man schon am Himmel, ob es ein Vormittag oder ein Abend wird.
enum DayLight: String, CaseIterable {
    case day, dusk, night

    static func of(_ date: Date, calendar: Calendar = .current) -> DayLight {
        switch calendar.component(.hour, from: date) {
        case 6..<16: return .day
        case 16..<19: return .dusk
        default: return .night
        }
    }
}

extension DayLight {
    /// Im dunklen Aussehen zeigt jedes Ortsbild die Nachtfassung: Eine helle Szene blendet auf schwarzem Grund.
    func shown(inDark dark: Bool) -> DayLight { dark ? .night : self }
}

extension PlaceMotif {
    /// Senkrechter Ausschnitt der Zeichnung (0 = oben, 1 = unten), damit das Wichtige im flachen Bild bleibt.
    var focusY: CGFloat {
        switch self {
        case .reading: return 0.42
        case .museum: return 0.20
        case .market: return 0.36
        case .cafe: return 0.70
        case .dinner: return 0.54
        case .park: return 0.60
        case .ice, .stage, .water, .street: return 0.50
        }
    }

    /// Name des Bildes in `Assets.xcassets/Orte`.
    func imageName(_ light: DayLight) -> String { "ort-\(rawValue)-\(light.rawValue)" }
}
