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

    static func of(_ date: Date, calendar: Calendar) -> DayLight {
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

    /// So wird es gezeichnet, überall gleich: Im hellen Aussehen sind Uhr und Batterie schwarz, deshalb steht abends die Dämmerung statt
    /// der Nacht. Derselbe Plan hat so in der Woche und auf seiner Seite dieselbe Farbe.
    func scene(inDark dark: Bool) -> DayLight {
        let light = shown(inDark: dark)
        return light == .night && !dark ? .dusk : light
    }
}

extension PlaceMotif {
    /// Name des Bildes in `Assets.xcassets/Orte`. `full`: Beide Plätze sind besetzt, auch das zweite Ding ist gefüllt.
    func imageName(_ light: DayLight, full: Bool = false) -> String { "ort-\(rawValue)-\(light.rawValue)" + (full ? "-voll" : "") }
}

/// Ausschnitt eines Ortsbilds. Jede Zeichnung ist 1200 × 1020 groß; je Rahmen steht hier das Fenster, das immer zu sehen sein muss
/// (das gefüllte und das leere Ding). Maße in Bildpunkten der Zeichnung ab ihrer linken oberen Ecke. Reine Rechnung, getestet.
enum PlaceCrop: CaseIterable {
    /// Hohes Bild über die ganze Breite (Einstieg, Zusage).
    case tall
    /// Kopf der Plan-Seite.
    case head
    /// Breites Bild in einer Seite (Woche, Treffen, leere Seiten).
    case wide
    /// Kleines Bild einer Zeile.
    case small
    /// Schmaler Streifen (Plus).
    case strip

    static let drawing = CGSize(width: 1_200, height: 1_020)

    func window(_ motif: PlaceMotif) -> CGRect {
        switch self {
        case .tall: return Self.tallWindow(motif)
        // Oben bleibt Himmel für Zurück und Menü frei. Nur die Bühne beginnt unter ihren Scheinwerfern.
        case .head: return CGRect(x: 0, y: motif == .stage ? 177 : 0, width: 1_200, height: 840)
        case .wide: return CGRect(x: 0, y: Self.wideTop(motif), width: 1_200, height: 640)
        case .small: return CGRect(x: 300, y: Self.smallTop(motif), width: 900, height: 580)
        case .strip: return Self.stripWindow(motif)
        }
    }

    private static func wideTop(_ motif: PlaceMotif) -> CGFloat {
        switch motif {
        case .market: return 300
        case .cafe: return 280
        case .museum: return 260
        // Die Räder stehen weit links: höher im Bild, damit die Kreise sie nicht verdecken.
        case .street: return 340
        case .ice: return 250
        case .reading, .stage, .water, .dinner, .park: return 230
        }
    }

    /// Rechts oben bleibt die Fläche hinter „Schließen“ frei (Zusage).
    private static func tallWindow(_ motif: PlaceMotif) -> CGRect {
        switch motif {
        case .reading: return CGRect(x: 465, y: 190, width: 735, height: 735)
        case .ice: return CGRect(x: 450, y: 140, width: 750, height: 770)
        case .market: return CGRect(x: 390, y: 100, width: 810, height: 845)
        case .museum: return CGRect(x: 410, y: 100, width: 790, height: 820)
        case .water: return CGRect(x: 410, y: 110, width: 790, height: 820)
        case .park: return CGRect(x: 390, y: 120, width: 790, height: 820)
        case .cafe: return CGRect(x: 448, y: 220, width: 752, height: 800)
        case .dinner: return CGRect(x: 410, y: 150, width: 790, height: 820)
        case .stage: return CGRect(x: 390, y: 200, width: 790, height: 820)
        case .street: return CGRect(x: 410, y: 120, width: 790, height: 820)
        }
    }

    private static func smallTop(_ motif: PlaceMotif) -> CGFloat {
        switch motif {
        case .stage: return 300
        case .market: return 320
        case .cafe: return 290
        case .ice: return 270
        case .museum, .street: return 250
        case .dinner: return 240
        case .reading: return 230
        case .water, .park: return 220
        }
    }

    /// Nur für die fünf Orte der Plus-Seite von Hand gewählt; jeder andere nimmt die Mitte seines hohen Bilds.
    private static func stripWindow(_ motif: PlaceMotif) -> CGRect {
        func strip(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: width * 1.82) }
        switch motif {
        case .reading: return strip(595, 260, 290)
        case .ice: return strip(570, 270, 290)
        case .market: return strip(575, 310, 290)
        case .museum: return strip(478, 50, 474)
        case .park: return strip(495, 260, 290)
        case .stage, .water, .cafe, .dinner, .street:
            let tall = tallWindow(motif)
            return strip(tall.midX - 200, tall.midY - 364, 400)
        }
    }

    /// Wo die ganze Zeichnung liegt, damit das Fenster den Rahmen füllt. Nie bleibt am Rand eine Lücke.
    func placed(_ motif: PlaceMotif, in frame: CGSize) -> CGRect {
        guard frame.width > 0, frame.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let target = window(motif), drawing = Self.drawing
        let scale = max(frame.width / target.width, frame.height / target.height, frame.width / drawing.width, frame.height / drawing.height)
        let size = CGSize(width: drawing.width * scale, height: drawing.height * scale)
        // Im breiten Bild stehen die zwei Dinge rechts: Wird der Rahmen höher, fällt links Kulisse weg, nie der freie Platz.
        let x = self == .wide ? frame.width - size.width : min(0, max(frame.width - size.width, frame.width / 2 - target.midX * scale))
        // Der Kopf hängt an seiner Oberkante: Die freie Fläche für die Knöpfe bleibt auf jedem Gerät.
        let wanted = self == .head ? -target.minY * scale : frame.height / 2 - target.midY * scale
        let y = min(0, max(frame.height - size.height, wanted))
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }
}

/// Das Ortsbild als Bühne der Woche (neue Fassung): Es füllt den oberen Teil des Bildschirms, die Überschrift steht im Himmel und die zwei
/// Kreise sitzen an ihrem Platz: im Sessel, über dem Stuhl, auf der Bank, am Teller, auf dem Rad. Wo die Zeichnung keine zwei Plätze hat
/// (Eis, Markt, Wasser, Park), stehen sie ruhig nebeneinander auf freier Fläche. Reine Rechnung, getestet.
enum PlaceStage {
    /// Maße in Bildpunkten der Zeichnung (`PlaceCrop.drawing`).
    struct Spot: Equatable {
        let left: CGPoint
        let right: CGPoint
        let circle: CGFloat
        /// Linker und rechter Rand dessen, was zu sehen sein soll.
        let sides: ClosedRange<CGFloat>
        /// Oberste und unterste Kante der zwei Dinge samt Kreisen. Nur das muss unter die Überschrift passen.
        let top: CGFloat
        let bottom: CGFloat
    }

    static func spot(_ motif: PlaceMotif) -> Spot {
        func spot(_ left: (CGFloat, CGFloat), _ right: (CGFloat, CGFloat), _ circle: CGFloat, _ sides: ClosedRange<CGFloat>,
                  _ top: CGFloat, _ bottom: CGFloat) -> Spot {
            Spot(left: CGPoint(x: left.0, y: left.1), right: CGPoint(x: right.0, y: right.1), circle: circle, sides: sides, top: top, bottom: bottom)
        }
        switch motif {
        // Über der Lichterkette, jeder über seinem Schlittschuh.
        case .ice: return spot((712, 300), (975, 300), 176, 560...1_200, 212, 790)
        // Vor dem Stand, unter den Kameras.
        case .market: return spot((700, 884), (920, 884), 200, 430...1_180, 355, 984)
        // Auf der Bank, unter den Bildern.
        case .museum: return spot((835, 712), (1_030, 712), 176, 490...1_180, 315, 845)
        case .reading: return spot((740, 500), (1_053, 500), 176, 514...1_200, 315, 790)
        case .stage: return spot((686, 725), (890, 725), 176, 500...1_080, 350, 920)
        // Über den Masten, jeder über seinem Boot.
        case .water: return spot((690, 370), (945, 370), 164, 540...1_100, 288, 720)
        case .cafe: return spot((590, 490), (1_086, 490), 176, 480...1_200, 345, 860)
        case .dinner: return spot((506, 606), (1_083, 606), 180, 390...1_200, 440, 780)
        // Auf dem Weg vor der Bank.
        case .park: return spot((690, 895), (910, 895), 200, 490...1_080, 355, 995)
        case .street: return spot((598, 520), (905, 528), 176, 430...1_190, 355, 835)
        }
    }

    /// Kleiner werden die Kreise nie, sonst wäre „Und Sie?“ nicht zu lesen.
    static let smallestCircle: CGFloat = 64
    /// Luft zwischen Überschrift und Bild.
    static let gap: CGFloat = 10
    /// Abstand der Überschrift und des runden Knopfs zur Uhrzeile. Auf kleinen iPhones endet der sichere Bereich direkt an der Uhr,
    /// dort braucht es mehr. Den Platz geben die Abstände unter dem Bild, das Bild bleibt gleich groß.
    static func clearance(roomy: Bool) -> CGFloat { roomy ? 4 : 12 }
    /// Anteil des Rahmens, der unter den Dingen bleibt.
    private static let foot: CGFloat = 0.04

    /// Höhe der Bühne: alles, was der Text darunter frei lässt, höchstens etwas mehr als quadratisch, mindestens so viel, dass
    /// Überschrift und Kreise Platz haben. Dann rollt die Seite.
    static func height(_ motif: PlaceMotif, width: CGFloat, viewport: CGFloat, head: CGFloat, below: CGFloat) -> CGFloat {
        let spot = Self.spot(motif)
        let scale: CGFloat = max(smallestCircle / spot.circle, width / PlaceCrop.drawing.width)
        let least: CGFloat = (head + gap + (spot.bottom - spot.top) * scale) / (1 - foot)
        let free: CGFloat = min(viewport - below, width * 1.3)
        return max(least, free)
    }

    /// Wo die ganze Zeichnung liegt. Über ihr darf Himmel frei bleiben (`DayLight.sky`), links, rechts und unten nie.
    static func placed(_ motif: PlaceMotif, in frame: CGSize, head: CGFloat) -> CGRect {
        guard frame.width > 0, frame.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let spot = Self.spot(motif), drawing = PlaceCrop.drawing
        let under: CGFloat = frame.height * foot
        let room: CGFloat = frame.height - under - head - gap
        let span: CGFloat = spot.bottom - spot.top
        let wide: CGFloat = frame.width / (spot.sides.upperBound - spot.sides.lowerBound)
        let scale: CGFloat = max(min(wide, room / span), frame.width / drawing.width)
        let size = CGSize(width: drawing.width * scale, height: drawing.height * scale)
        let middle: CGFloat = (spot.sides.lowerBound + spot.sides.upperBound) / 2
        let x: CGFloat = min(0, max(frame.width - size.width, frame.width / 2 - middle * scale))
        // Bleibt Luft, rückt das Bild etwas nach oben, aber nur so weit, wie unten noch Boden ist.
        let spare: CGFloat = max(0, room - span * scale)
        let ground: CGFloat = max(0, (drawing.height - spot.bottom) * scale - under)
        let raised: CGFloat = frame.height - under - spot.bottom * scale - min(spare * 0.3, ground)
        let y: CGFloat = max(raised, frame.height - size.height)
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    /// Mitte der zwei Kreise und ihr Durchmesser im Rahmen.
    static func seats(_ motif: PlaceMotif, placed: CGRect) -> (left: CGPoint, right: CGPoint, circle: CGFloat) {
        let spot = Self.spot(motif)
        let scale: CGFloat = placed.width / PlaceCrop.drawing.width
        func point(_ p: CGPoint) -> CGPoint { CGPoint(x: placed.minX + p.x * scale, y: placed.minY + p.y * scale) }
        return (point(spot.left), point(spot.right), spot.circle * scale)
    }
}
