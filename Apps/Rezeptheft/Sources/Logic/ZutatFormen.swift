import Foundation

// Erzeugt von tools/formen.py. Nicht von Hand ändern: Zeichnungen dort anpassen und das Skript erneut starten.

/// Eine Zutat als flache, aufgeschnittene Form im Feld 100 × 100. Gezeichnet wird in Views/ZutatView.swift.
enum ZutatForm: String, CaseIterable, Sendable {
    case zitrone
    case zitroneGanz
    case limette
    case orange
    case apfel
    case birne
    case erdbeere
    case blaubeere
    case kirsche
    case banane
    case zwiebel
    case zwiebelRot
    case knoblauch
    case ingwer
    case paprika
    case chili
    case tomate
    case tomateGanz
    case zucchini
    case gurke
    case moehre
    case kartoffel
    case pilz
    case aubergine
    case kuerbis
    case brokkoli
    case blumenkohl
    case lauch
    case mais
    case erbsen
    case salat
    case spinat
    case rotebete
    case petersilie
    case oregano
    case olive
    case kapern
    case feta
    case tofu
    case mozzarella
    case kaese
    case parmesan
    case butter
    case ei
    case milch
    case reis
    case reisGross
    case linsen
    case bohnen
    case kichererbsen
    case bruehe
    case weissweinGlas
    case rotweinGlas
    case oel
    case sojasosse
    case essig
    case zucker
    case mehl
    case paprikapulver
    case kurkuma
    case gewuerz
    case zimt
    case backpulver
    case kreuzkuemmel
    case salz
    case pfeffer
    case spaghetti
    case nudeln
    case brot
    case nuss
    case mandel
    case schokolade
    case honig
    case senf
    case dose
    case wasser
    case fleisch
    case hackfleisch
    case haehnchen
    case speck
    case schinken
    case fisch
    case lachs
    case garnele
    case wuerfelGruen
    case wuerfelGrau

    /// Flächen von unten nach oben: Farbe, Strichbreite (0 = gefüllt) und Pfad aus M, L, C und Z.
    var parts: [ZutatPart] {
        switch self {
        case .zitrone: return Self.zitroneParts
        case .zitroneGanz: return Self.zitroneGanzParts
        case .limette: return Self.limetteParts
        case .orange: return Self.orangeParts
        case .apfel: return Self.apfelParts
        case .birne: return Self.birneParts
        case .erdbeere: return Self.erdbeereParts
        case .blaubeere: return Self.blaubeereParts
        case .kirsche: return Self.kirscheParts
        case .banane: return Self.bananeParts
        case .zwiebel: return Self.zwiebelParts
        case .zwiebelRot: return Self.zwiebelRotParts
        case .knoblauch: return Self.knoblauchParts
        case .ingwer: return Self.ingwerParts
        case .paprika: return Self.paprikaParts
        case .chili: return Self.chiliParts
        case .tomate: return Self.tomateParts
        case .tomateGanz: return Self.tomateGanzParts
        case .zucchini: return Self.zucchiniParts
        case .gurke: return Self.gurkeParts
        case .moehre: return Self.moehreParts
        case .kartoffel: return Self.kartoffelParts
        case .pilz: return Self.pilzParts
        case .aubergine: return Self.aubergineParts
        case .kuerbis: return Self.kuerbisParts
        case .brokkoli: return Self.brokkoliParts
        case .blumenkohl: return Self.blumenkohlParts
        case .lauch: return Self.lauchParts
        case .mais: return Self.maisParts
        case .erbsen: return Self.erbsenParts
        case .salat: return Self.salatParts
        case .spinat: return Self.spinatParts
        case .rotebete: return Self.rotebeteParts
        case .petersilie: return Self.petersilieParts
        case .oregano: return Self.oreganoParts
        case .olive: return Self.oliveParts
        case .kapern: return Self.kapernParts
        case .feta: return Self.fetaParts
        case .tofu: return Self.tofuParts
        case .mozzarella: return Self.mozzarellaParts
        case .kaese: return Self.kaeseParts
        case .parmesan: return Self.parmesanParts
        case .butter: return Self.butterParts
        case .ei: return Self.eiParts
        case .milch: return Self.milchParts
        case .reis: return Self.reisParts
        case .reisGross: return Self.reisGrossParts
        case .linsen: return Self.linsenParts
        case .bohnen: return Self.bohnenParts
        case .kichererbsen: return Self.kichererbsenParts
        case .bruehe: return Self.brueheParts
        case .weissweinGlas: return Self.weissweinGlasParts
        case .rotweinGlas: return Self.rotweinGlasParts
        case .oel: return Self.oelParts
        case .sojasosse: return Self.sojasosseParts
        case .essig: return Self.essigParts
        case .zucker: return Self.zuckerParts
        case .mehl: return Self.mehlParts
        case .paprikapulver: return Self.paprikapulverParts
        case .kurkuma: return Self.kurkumaParts
        case .gewuerz: return Self.gewuerzParts
        case .zimt: return Self.zimtParts
        case .backpulver: return Self.backpulverParts
        case .kreuzkuemmel: return Self.kreuzkuemmelParts
        case .salz: return Self.salzParts
        case .pfeffer: return Self.pfefferParts
        case .spaghetti: return Self.spaghettiParts
        case .nudeln: return Self.nudelnParts
        case .brot: return Self.brotParts
        case .nuss: return Self.nussParts
        case .mandel: return Self.mandelParts
        case .schokolade: return Self.schokoladeParts
        case .honig: return Self.honigParts
        case .senf: return Self.senfParts
        case .dose: return Self.doseParts
        case .wasser: return Self.wasserParts
        case .fleisch: return Self.fleischParts
        case .hackfleisch: return Self.hackfleischParts
        case .haehnchen: return Self.haehnchenParts
        case .speck: return Self.speckParts
        case .schinken: return Self.schinkenParts
        case .fisch: return Self.fischParts
        case .lachs: return Self.lachsParts
        case .garnele: return Self.garneleParts
        case .wuerfelGruen: return Self.wuerfelGruenParts
        case .wuerfelGrau: return Self.wuerfelGrauParts
        }
    }
}

struct ZutatPart: Sendable {
    let hex: UInt32
    let line: Double
    let path: String

    init(_ hex: UInt32, _ line: Double, _ path: String) {
        self.hex = hex
        self.line = line
        self.path = path
    }
}

private extension ZutatForm {
    static let zitroneParts: [ZutatPart] = [
        ZutatPart(0xFFD02B, 0, "M96 50C96 75.4 75.4 96 50 96C24.6 96 4 75.4 4 50C4 24.6 24.6 4 50 4C75.4 4 96 24.6 96 50Z"),
        ZutatPart(0xFFF6CF, 0, "M89 50C89 71.5 71.5 89 50 89C28.5 89 11 71.5 11 50C11 28.5 28.5 11 50 11C71.5 11 89 28.5 89 50Z"),
        ZutatPart(0xFFDC4A, 0, "M56 52.5L71.9 51.8L83.3 53.2C84.4 60.7 81.9 66.7 75.8 71.3L66.8 64.2Z"),
        ZutatPart(0xFFDC4A, 0, "M52.5 56L64.2 66.8L71.3 75.8C66.7 81.9 60.7 84.4 53.2 83.3L51.8 71.9Z"),
        ZutatPart(0xFFDC4A, 0, "M47.5 56L48.2 71.9L46.8 83.3C39.3 84.4 33.3 81.9 28.7 75.8L35.8 66.8Z"),
        ZutatPart(0xFFDC4A, 0, "M44 52.5L33.2 64.2L24.2 71.3C18.1 66.7 15.6 60.7 16.7 53.2L28.1 51.8Z"),
        ZutatPart(0xFFDC4A, 0, "M44 47.5L28.1 48.2L16.7 46.8C15.6 39.3 18.1 33.3 24.2 28.7L33.2 35.8Z"),
        ZutatPart(0xFFDC4A, 0, "M47.5 44L35.8 33.2L28.7 24.2C33.3 18.1 39.3 15.6 46.8 16.7L48.2 28.1Z"),
        ZutatPart(0xFFDC4A, 0, "M52.5 44L51.8 28.1L53.2 16.7C60.7 15.6 66.7 18.1 71.3 24.2L64.2 33.2Z"),
        ZutatPart(0xFFDC4A, 0, "M56 47.5L66.8 35.8L75.8 28.7C81.9 33.3 84.4 39.3 83.3 46.8L71.9 48.2Z")
    ]
    static let zitroneGanzParts: [ZutatPart] = [
        ZutatPart(0xFFD02B, 0, "M4 55C6 49 11 47 15 41C22 27 36 19 51 19C67 19 79 27 85 38C88 43 94 43 97 48C98 52 94 55 90 58C84 72 69 83 51 83C35 83 22 76 15 65C11 61 3 61 4 55Z"),
        ZutatPart(0xF2B90F, 0, "M90 58C84 72 69 83 51 83C35 83 22 76 15 65C32 73 66 74 85 40C88 43 94 43 97 48C98 52 94 55 90 58Z"),
        ZutatPart(0xF2B90F, 2.6, "M24 48C27 42 32 37 38 34"),
        ZutatPart(0xF2B90F, 2.6, "M50 31L52 31"),
        ZutatPart(0xF2B90F, 2.6, "M64 36L66 36"),
        ZutatPart(0xF2B90F, 2.6, "M52 46L54 46")
    ]
    static let limetteParts: [ZutatPart] = [
        ZutatPart(0x7DB82F, 0, "M96 50C96 75.4 75.4 96 50 96C24.6 96 4 75.4 4 50C4 24.6 24.6 4 50 4C75.4 4 96 24.6 96 50Z"),
        ZutatPart(0xF2F9D8, 0, "M89 50C89 71.5 71.5 89 50 89C28.5 89 11 71.5 11 50C11 28.5 28.5 11 50 11C71.5 11 89 28.5 89 50Z"),
        ZutatPart(0xBFDD68, 0, "M56 52.5L71.9 51.8L83.3 53.2C84.4 60.7 81.9 66.7 75.8 71.3L66.8 64.2Z"),
        ZutatPart(0xBFDD68, 0, "M52.5 56L64.2 66.8L71.3 75.8C66.7 81.9 60.7 84.4 53.2 83.3L51.8 71.9Z"),
        ZutatPart(0xBFDD68, 0, "M47.5 56L48.2 71.9L46.8 83.3C39.3 84.4 33.3 81.9 28.7 75.8L35.8 66.8Z"),
        ZutatPart(0xBFDD68, 0, "M44 52.5L33.2 64.2L24.2 71.3C18.1 66.7 15.6 60.7 16.7 53.2L28.1 51.8Z"),
        ZutatPart(0xBFDD68, 0, "M44 47.5L28.1 48.2L16.7 46.8C15.6 39.3 18.1 33.3 24.2 28.7L33.2 35.8Z"),
        ZutatPart(0xBFDD68, 0, "M47.5 44L35.8 33.2L28.7 24.2C33.3 18.1 39.3 15.6 46.8 16.7L48.2 28.1Z"),
        ZutatPart(0xBFDD68, 0, "M52.5 44L51.8 28.1L53.2 16.7C60.7 15.6 66.7 18.1 71.3 24.2L64.2 33.2Z"),
        ZutatPart(0xBFDD68, 0, "M56 47.5L66.8 35.8L75.8 28.7C81.9 33.3 84.4 39.3 83.3 46.8L71.9 48.2Z")
    ]
    static let orangeParts: [ZutatPart] = [
        ZutatPart(0xF78A1D, 0, "M96 50C96 75.4 75.4 96 50 96C24.6 96 4 75.4 4 50C4 24.6 24.6 4 50 4C75.4 4 96 24.6 96 50Z"),
        ZutatPart(0xFFEBCB, 0, "M89 50C89 71.5 71.5 89 50 89C28.5 89 11 71.5 11 50C11 28.5 28.5 11 50 11C71.5 11 89 28.5 89 50Z"),
        ZutatPart(0xFFAE4A, 0, "M56.1 52.2L71.9 51.8L83.3 53.2C84.8 59.7 82.9 64.9 77.6 69L68 62.7Z"),
        ZutatPart(0xFFAE4A, 0, "M53.2 55.6L65.6 65.5L73.5 73.9C70.4 79.8 65.6 82.6 59 82.3L55.6 71.3Z"),
        ZutatPart(0xFFAE4A, 0, "M48.9 56.4L52 71.9L52.6 83.4C46.5 85.9 41 85 36.1 80.5L40.6 69.9Z"),
        ZutatPart(0xFFAE4A, 0, "M45 54.2L37.5 68.1L30.5 77.3C24.2 75.3 20.6 71 19.8 64.4L30 59.2Z"),
        ZutatPart(0xFFAE4A, 0, "M43.5 50L28.8 55.8L17.6 58.4C14 52.8 14 47.2 17.6 41.6L28.8 44.2Z"),
        ZutatPart(0xFFAE4A, 0, "M45 45.8L30 40.8L19.8 35.6C20.6 29 24.2 24.7 30.5 22.7L37.5 31.9Z"),
        ZutatPart(0xFFAE4A, 0, "M48.9 43.6L40.6 30.1L36.1 19.5C41 15 46.5 14.1 52.6 16.6L52 28.1Z"),
        ZutatPart(0xFFAE4A, 0, "M53.2 44.4L55.6 28.7L59 17.7C65.6 17.4 70.4 20.2 73.5 26.1L65.6 34.5Z"),
        ZutatPart(0xFFAE4A, 0, "M56.1 47.8L68 37.3L77.6 31C82.9 35.1 84.8 40.3 83.3 46.8L71.9 48.2Z")
    ]
    static let apfelParts: [ZutatPart] = [
        ZutatPart(0x7A5A3A, 5, "M50 24C50 16 52 10 57 5"),
        ZutatPart(0xD8402F, 0, "M50 24C58 12 93 12 93 48C93 76 73 97 60 95C54 94 46 94 40 95C27 97 7 76 7 48C7 12 42 12 50 24Z"),
        ZutatPart(0xF6F8DA, 0, "M50 29.4C56.7 19.4 86.1 19.4 86.1 49.6C86.1 73.1 69.3 90.8 58.4 89.1C53.4 88.2 46.6 88.2 41.6 89.1C30.7 90.8 13.9 73.1 13.9 49.6C13.9 19.4 43.3 19.4 50 29.4Z"),
        ZutatPart(0xD3E3A2, 0, "M50 34C62 42 64 66 50 78C36 66 38 42 50 34Z"),
        ZutatPart(0x5B3A22, 0, "M44 48C50 54 49 62 43 66C39 60 39 53 44 48Z"),
        ZutatPart(0x5B3A22, 0, "M56 48C50 54 51 62 57 66C61 60 61 53 56 48Z")
    ]
    static let birneParts: [ZutatPart] = [
        ZutatPart(0x7A5A3A, 5, "M50 16C50 11 52 7 57 4"),
        ZutatPart(0xA9C93C, 0, "M50 14C62 14 65 26 68 38C72 50 88 56 88 72C88 88 70 96 50 96C30 96 12 88 12 72C12 56 28 50 32 38C35 26 38 14 50 14Z"),
        ZutatPart(0xF4F6D2, 0, "M50 21.4C60.1 21.4 62.6 31.4 65.1 41.5C68.5 51.6 81.9 56.6 81.9 70.1C81.9 83.5 66.8 90.2 50 90.2C33.2 90.2 18.1 83.5 18.1 70.1C18.1 56.6 31.5 51.6 34.9 41.5C37.4 31.4 39.9 21.4 50 21.4Z"),
        ZutatPart(0xDCE5A6, 0, "M50 52C60 58 61 74 50 82C39 74 40 58 50 52Z"),
        ZutatPart(0x6B5230, 0, "M45 60C49 65 48 71 44 74C41 69 41 64 45 60Z"),
        ZutatPart(0x6B5230, 0, "M55 60C51 65 52 71 56 74C59 69 59 64 55 60Z")
    ]
    static let erdbeereParts: [ZutatPart] = [
        ZutatPart(0xE3303F, 0, "M50 26C62 14 92 18 92 42C92 66 66 92 50 96C34 92 8 66 8 42C8 18 38 14 50 26Z"),
        ZutatPart(0xFF8F92, 0, "M50 38C58 30 76 32 76 46C76 60 60 78 50 82C40 78 24 60 24 46C24 32 42 30 50 38Z"),
        ZutatPart(0xFFE3DF, 0, "M50 48C56 44 64 47 63 54C61 63 54 70 50 72C46 70 39 63 37 54C36 47 44 44 50 48Z"),
        ZutatPart(0xFFD9A0, 0, "M17.8 44.3C17.5 46.1 16.4 47.3 15.4 47.2C14.5 47 13.9 45.4 14.2 43.7C14.5 41.9 15.6 40.7 16.6 40.8C17.5 41 18.1 42.6 17.8 44.3Z"),
        ZutatPart(0xFFD9A0, 0, "M85.8 43.7C86.1 45.4 85.5 47 84.6 47.2C83.6 47.3 82.5 46.1 82.2 44.3C81.9 42.6 82.5 41 83.4 40.8C84.4 40.7 85.5 41.9 85.8 43.7Z"),
        ZutatPart(0xFFD9A0, 0, "M25.6 63.1C26.4 64.6 26.5 66.3 25.6 66.8C24.7 67.3 23.3 66.4 22.4 64.9C21.6 63.4 21.5 61.7 22.4 61.2C23.3 60.7 24.7 61.6 25.6 63.1Z"),
        ZutatPart(0xFFD9A0, 0, "M77.6 64.9C76.7 66.4 75.3 67.3 74.4 66.8C73.5 66.3 73.6 64.6 74.4 63.1C75.3 61.6 76.7 60.7 77.6 61.2C78.5 61.7 78.4 63.4 77.6 64.9Z"),
        ZutatPart(0xFFD9A0, 0, "M38.4 78.8C39.5 80.2 39.8 81.8 39.1 82.5C38.3 83.1 36.8 82.5 35.6 81.2C34.5 79.8 34.2 78.2 34.9 77.5C35.7 76.9 37.2 77.5 38.4 78.8Z"),
        ZutatPart(0xFFD9A0, 0, "M64.4 81.2C63.2 82.5 61.7 83.1 60.9 82.5C60.2 81.8 60.5 80.2 61.6 78.8C62.8 77.5 64.3 76.9 65.1 77.5C65.8 78.2 65.5 79.8 64.4 81.2Z"),
        ZutatPart(0x3F9A4A, 0, "M50 30C42 32 30 32 22 24C30 20 38 18 42 18C38 14 36 10 37 5C43 7 48 11 50 15C52 11 57 7 63 5C64 10 62 14 58 18C62 18 70 20 78 24C70 32 58 32 50 30Z")
    ]
    static let blaubeereParts: [ZutatPart] = [
        ZutatPart(0x4C5FA8, 0, "M54 34C54 47.3 43.3 58 30 58C16.7 58 6 47.3 6 34C6 20.7 16.7 10 30 10C43.3 10 54 20.7 54 34Z"),
        ZutatPart(0x33407F, 0, "M30 22L33.4 29.3L41.4 30.3L35.5 35.8L37 43.7L30 39.8L22.9 43.7L24.5 35.8L18.6 30.3L26.6 29.3Z"),
        ZutatPart(0x4C5FA8, 0, "M94 38C94 50.7 83.7 61 71 61C58.3 61 48 50.7 48 38C48 25.3 58.3 15 71 15C83.7 15 94 25.3 94 38Z"),
        ZutatPart(0x33407F, 0, "M71 26.5L74.2 33.5L81.9 34.5L76.2 39.7L77.8 47.3L71 43.5L64.2 47.3L65.8 39.7L60.1 34.5L67.8 33.5Z"),
        ZutatPart(0x4C5FA8, 0, "M70 73C70 85.7 59.7 96 47 96C34.3 96 24 85.7 24 73C24 60.3 34.3 50 47 50C59.7 50 70 60.3 70 73Z"),
        ZutatPart(0x33407F, 0, "M47 61.5L50.2 68.5L57.9 69.5L52.2 74.7L53.8 82.3L47 78.5L40.2 82.3L41.8 74.7L36.1 69.5L43.8 68.5Z")
    ]
    static let kirscheParts: [ZutatPart] = [
        ZutatPart(0x4E8F3A, 4.5, "M30 62C32 40 44 20 66 8C66 30 68 44 72 56"),
        ZutatPart(0x5FA646, 0, "M66 8C78 4 92 10 96 22C84 26 70 20 66 8Z"),
        ZutatPart(0xB3213F, 0, "M52 72C52 84.7 41.7 95 29 95C16.3 95 6 84.7 6 72C6 59.3 16.3 49 29 49C41.7 49 52 59.3 52 72Z"),
        ZutatPart(0xB3213F, 0, "M95 68C95 80.7 84.7 91 72 91C59.3 91 49 80.7 49 68C49 55.3 59.3 45 72 45C84.7 45 95 55.3 95 68Z")
    ]
    static let bananeParts: [ZutatPart] = [
        ZutatPart(0xFFD23B, 0, "M22 8C28 6 32 9 32 14C32 44 52 68 88 72C94 73 96 78 92 82C78 94 52 92 34 74C18 58 12 36 18 14C18 11 19 9 22 8Z"),
        ZutatPart(0xE9AE1E, 0, "M18 14C12 36 18 58 34 74C52 92 78 94 92 82C70 84 48 76 36 62C24 48 20 32 18 14Z"),
        ZutatPart(0x7A5A3A, 0, "M19 11C20 5 32 4 32 10L32 16C28 14 22 14 18 16Z")
    ]
    static let zwiebelParts: [ZutatPart] = [
        ZutatPart(0xB98A5E, 3, "M42 86C42 91 40 93 36 97"),
        ZutatPart(0xB98A5E, 3, "M50 86C50 91 50 93 50 97"),
        ZutatPart(0xB98A5E, 3, "M58 86C58 91 60 93 64 97"),
        ZutatPart(0xD98A45, 0, "M50 6C53 18 60 24 70 30C86 39 95 50 95 63C95 79 76 88 50 88C24 88 5 79 5 63C5 50 14 39 30 30C40 24 47 18 50 6Z"),
        ZutatPart(0xFFF3E4, 0, "M50 24C56 32 64 35 71 39C81 45 87 53 87 62C87 74 71 81 50 81C29 81 13 74 13 62C13 53 19 45 29 39C36 35 44 32 50 24Z"),
        ZutatPart(0xF0BE92, 4.2, "M49 32C40 42 26 46 26 61C26 69 36 74 46 76"),
        ZutatPart(0xF0BE92, 4.2, "M51 32C60 42 74 46 74 61C74 69 64 74 54 76"),
        ZutatPart(0xF0BE92, 4.2, "M49 44C44 50 38 54 38 62C38 67 42 70 47 72"),
        ZutatPart(0xF0BE92, 4.2, "M51 44C56 50 62 54 62 62C62 67 58 70 53 72"),
        ZutatPart(0xE2B06F, 0, "M50 52C54 57 55 64 50 73C45 64 46 57 50 52Z"),
        ZutatPart(0xB98A5E, 0, "M42.5 80L57.5 80C59.4 80 61 81.6 61 83.5L61 83.5C61 85.4 59.4 87 57.5 87L42.5 87C40.6 87 39 85.4 39 83.5L39 83.5C39 81.6 40.6 80 42.5 80Z")
    ]
    static let zwiebelRotParts: [ZutatPart] = [
        ZutatPart(0x9C7A84, 3, "M42 86C42 91 40 93 36 97"),
        ZutatPart(0x9C7A84, 3, "M50 86C50 91 50 93 50 97"),
        ZutatPart(0x9C7A84, 3, "M58 86C58 91 60 93 64 97"),
        ZutatPart(0x8E2F66, 0, "M50 6C53 18 60 24 70 30C86 39 95 50 95 63C95 79 76 88 50 88C24 88 5 79 5 63C5 50 14 39 30 30C40 24 47 18 50 6Z"),
        ZutatPart(0xF9E3EF, 0, "M50 24C56 32 64 35 71 39C81 45 87 53 87 62C87 74 71 81 50 81C29 81 13 74 13 62C13 53 19 45 29 39C36 35 44 32 50 24Z"),
        ZutatPart(0xC46C9F, 4.2, "M49 32C40 42 26 46 26 61C26 69 36 74 46 76"),
        ZutatPart(0xC46C9F, 4.2, "M51 32C60 42 74 46 74 61C74 69 64 74 54 76"),
        ZutatPart(0xC46C9F, 4.2, "M49 44C44 50 38 54 38 62C38 67 42 70 47 72"),
        ZutatPart(0xC46C9F, 4.2, "M51 44C56 50 62 54 62 62C62 67 58 70 53 72"),
        ZutatPart(0xA8447C, 0, "M50 52C54 57 55 64 50 73C45 64 46 57 50 52Z"),
        ZutatPart(0x9C7A84, 0, "M42.5 80L57.5 80C59.4 80 61 81.6 61 83.5L61 83.5C61 85.4 59.4 87 57.5 87L42.5 87C40.6 87 39 85.4 39 83.5L39 83.5C39 81.6 40.6 80 42.5 80Z")
    ]
    static let knoblauchParts: [ZutatPart] = [
        ZutatPart(0xDCCBE8, 0, "M58 3C60 14 66 22 74 32C86 46 92 58 88 72C84 86 72 92 58 93L40 93C24 92 10 84 9 66C8 48 24 36 38 26C47 19 54 12 58 3Z"),
        ZutatPart(0xFFE9B4, 0, "M56 24C66 34 76 46 79 58C82 72 74 83 60 86C51 78 46 68 47 54C48 43 51 33 56 24Z"),
        ZutatPart(0xF1CF86, 0, "M79 58C82 72 74 83 60 86C57 83 54 80 52 76C64 76 74 70 79 58Z"),
        ZutatPart(0xF3EAF8, 0, "M56 24C44 36 38 50 40 64C42 76 50 83 60 86C52 74 50 62 52 48L57 40Z"),
        ZutatPart(0xAF90C8, 3.2, "M44 29C30 40 20 52 21 66C22 74 25 79 29 83"),
        ZutatPart(0xAF90C8, 3.2, "M36 48C32 56 31 66 36 78"),
        ZutatPart(0xAF90C8, 3.2, "M64 27C76 40 85 54 82 68"),
        ZutatPart(0xA98A66, 0, "M36 90C44 87 56 87 64 90C64 96 58 98 50 98C42 98 36 96 36 90Z")
    ]
    static let ingwerParts: [ZutatPart] = [
        ZutatPart(0xE2B878, 0, "M10 60C6 46 18 36 32 42C34 28 38 12 52 12C64 12 64 26 60 38C74 32 92 34 94 48C95 60 82 64 70 62C74 72 74 88 60 90C46 92 44 78 44 68C32 74 14 74 10 60Z"),
        ZutatPart(0xFFE9B0, 0, "M60.5 24C60.5 29.2 56.7 33.5 52 33.5C47.3 33.5 43.5 29.2 43.5 24C43.5 18.8 47.3 14.5 52 14.5C56.7 14.5 60.5 18.8 60.5 24Z"),
        ZutatPart(0xC69650, 3, "M22 50C24 54 24 58 22 62"),
        ZutatPart(0xC69650, 3, "M78 42C76 46 76 50 78 54"),
        ZutatPart(0xC69650, 3, "M50 76C55 78 60 77 64 75")
    ]
    static let paprikaParts: [ZutatPart] = [
        ZutatPart(0xE2331F, 0, "M50 24C60 14 84 14 91 32C96 48 86 62 82 76C79 90 68 97 60 91C56 88 53 88 50 91C47 88 44 88 40 91C32 97 21 90 18 76C14 62 4 48 9 32C16 14 40 14 50 24Z"),
        ZutatPart(0xF9775E, 0, "M42 34C36 27 23 27 19 37C16 48 24 60 27 73C29 82 35 85 39 80C44 74 44 58 44 48Z"),
        ZutatPart(0xF9775E, 0, "M58 34C64 27 77 27 81 37C84 48 76 60 73 73C71 82 65 85 61 80C56 74 56 58 56 48Z"),
        ZutatPart(0xFFE9D6, 0, "M50 26C58 26 65 32 64 40C63 48 56 50 54 58C53 64 53 72 50 78C47 72 47 64 46 58C44 50 37 48 36 40C35 32 42 26 50 26Z"),
        ZutatPart(0xF2B04A, 0, "M43.2 39.2C42.3 40.8 40.5 41.5 39.4 40.9C38.2 40.2 37.9 38.3 38.8 36.8C39.7 35.2 41.5 34.5 42.6 35.1C43.8 35.8 44.1 37.7 43.2 39.2Z"),
        ZutatPart(0xF2B04A, 0, "M49.5 45.4C49.1 47.2 47.8 48.5 46.4 48.2C45.1 48 44.2 46.4 44.5 44.6C44.9 42.8 46.2 41.5 47.6 41.8C48.9 42 49.8 43.6 49.5 45.4Z"),
        ZutatPart(0xF2B04A, 0, "M56.5 45.6C56.8 47.4 55.9 49 54.6 49.2C53.2 49.5 51.9 48.2 51.5 46.4C51.2 44.6 52.1 43 53.4 42.8C54.8 42.5 56.1 43.8 56.5 45.6Z"),
        ZutatPart(0xF2B04A, 0, "M61.2 36.8C62.1 38.3 61.8 40.2 60.6 40.9C59.5 41.5 57.7 40.8 56.8 39.2C55.9 37.7 56.2 35.8 57.4 35.1C58.5 34.5 60.3 35.2 61.2 36.8Z"),
        ZutatPart(0xF2B04A, 0, "M52.5 36C52.5 37.8 51.4 39.3 50 39.3C48.6 39.3 47.5 37.8 47.5 36C47.5 34.2 48.6 32.7 50 32.7C51.4 32.7 52.5 34.2 52.5 36Z"),
        ZutatPart(0x3F8F3C, 0, "M26 21C34 14 42 16 45 16C45 11 43 7 40 5C44 1 52 1 55 4C54 9 55 13 56 16C62 15 68 15 74 21C68 26 58 23 50 29C42 23 32 26 26 21Z")
    ]
    static let chiliParts: [ZutatPart] = [
        ZutatPart(0x3F8F3C, 6, "M80 18C84 14 87 10 88 5"),
        ZutatPart(0xE23A24, 0, "M66 16C78 10 92 20 90 34C86 62 50 88 8 94C4 94 4 90 8 88C40 72 52 52 58 30C60 24 62 19 66 16Z"),
        ZutatPart(0xB82A18, 0, "M90 34C86 62 50 88 8 94C44 80 72 58 84 24C88 27 90 30 90 34Z"),
        ZutatPart(0x3F8F3C, 0, "M62 20C64 11 80 9 88 20C90 24 89 28 87 28C80 22 72 20 64 24C62 24 61 22 62 20Z")
    ]
    static let tomateParts: [ZutatPart] = [
        ZutatPart(0xE2331F, 0, "M96 50C96 75.4 75.4 96 50 96C24.6 96 4 75.4 4 50C4 24.6 24.6 4 50 4C75.4 4 96 24.6 96 50Z"),
        ZutatPart(0xF5644C, 0, "M89 50C89 71.5 71.5 89 50 89C28.5 89 11 71.5 11 50C11 28.5 28.5 11 50 11C71.5 11 89 28.5 89 50Z"),
        ZutatPart(0xFFA48C, 0, "M36 40C31 20 69 20 64 40C61 46 39 46 36 40Z"),
        ZutatPart(0xFFE59A, 0, "M44.9 34.7C44.2 36.4 42.9 37.6 41.8 37.2C40.8 36.8 40.5 35.1 41.1 33.3C41.8 31.6 43.1 30.4 44.2 30.8C45.2 31.2 45.5 32.9 44.9 34.7Z"),
        ZutatPart(0xFFE59A, 0, "M52 31C52 32.9 51.1 34.4 50 34.4C48.9 34.4 48 32.9 48 31C48 29.1 48.9 27.6 50 27.6C51.1 27.6 52 29.1 52 31Z"),
        ZutatPart(0xFFE59A, 0, "M58.9 33.3C59.5 35.1 59.2 36.8 58.2 37.2C57.1 37.6 55.8 36.4 55.1 34.7C54.5 32.9 54.8 31.2 55.8 30.8C56.9 30.4 58.2 31.6 58.9 33.3Z"),
        ZutatPart(0xFFA48C, 0, "M65.7 42.9C85.5 48.5 66.5 81.5 51.7 67.1C48 61.5 59 42.5 65.7 42.9Z"),
        ZutatPart(0xFFE59A, 0, "M65.8 53.2C64.6 51.8 64.3 50 65.2 49.3C66 48.6 67.7 49.2 68.9 50.7C70.1 52.1 70.4 53.8 69.5 54.5C68.7 55.3 67 54.7 65.8 53.2Z"),
        ZutatPart(0xFFE59A, 0, "M65.5 61.2C63.8 60.3 63 58.8 63.5 57.8C64.1 56.8 65.8 56.8 67.5 57.8C69.1 58.7 70 60.2 69.4 61.2C68.8 62.2 67.1 62.2 65.5 61.2Z"),
        ZutatPart(0xFFE59A, 0, "M60 66C58.2 65.7 56.8 64.6 57 63.5C57.2 62.4 58.9 61.8 60.7 62.1C62.6 62.4 63.9 63.6 63.7 64.7C63.5 65.7 61.9 66.4 60 66Z"),
        ZutatPart(0xFFA48C, 0, "M48.3 67.1C33.5 81.5 14.5 48.5 34.3 42.9C41 42.5 52 61.5 48.3 67.1Z"),
        ZutatPart(0xFFE59A, 0, "M39.3 62.1C41.1 61.8 42.8 62.4 43 63.5C43.2 64.6 41.8 65.7 40 66C38.1 66.4 36.5 65.7 36.3 64.7C36.1 63.6 37.4 62.4 39.3 62.1Z"),
        ZutatPart(0xFFE59A, 0, "M32.5 57.8C34.2 56.8 35.9 56.8 36.5 57.8C37 58.8 36.2 60.3 34.5 61.2C32.9 62.2 31.2 62.2 30.6 61.2C30 60.2 30.9 58.7 32.5 57.8Z"),
        ZutatPart(0xFFE59A, 0, "M31.1 50.7C32.3 49.2 34 48.6 34.8 49.3C35.7 50 35.4 51.8 34.2 53.2C33 54.7 31.3 55.3 30.5 54.5C29.6 53.8 29.9 52.1 31.1 50.7Z")
    ]
    static let tomateGanzParts: [ZutatPart] = [
        ZutatPart(0xE2331F, 0, "M50 22C74 12 96 28 95 54C94 80 74 95 50 95C26 95 6 80 5 54C4 28 26 12 50 22Z"),
        ZutatPart(0xC22413, 0, "M95 50C96 80 74 95 50 95C32 95 16 87 9 73C40 88 78 78 92 38C94 42 95 46 95 50Z"),
        ZutatPart(0x3F8F3C, 0, "M50 30C44 34 38 42 36 50C32 42 32 36 34 30C26 32 20 32 14 28C22 22 32 20 42 21C43 14 46 9 51 5C55 6 57 9 56 12C54 15 53 18 54 21C66 19 76 20 86 26C78 32 72 32 65 30C68 36 68 42 66 49C62 41 56 34 50 30Z")
    ]
    static let zucchiniParts: [ZutatPart] = [
        ZutatPart(0x2E8B4E, 0, "M96 50C96 75.4 75.4 96 50 96C24.6 96 4 75.4 4 50C4 24.6 24.6 4 50 4C75.4 4 96 24.6 96 50Z"),
        ZutatPart(0x9BCB6B, 0, "M89.5 50C89.5 71.8 71.8 89.5 50 89.5C28.2 89.5 10.5 71.8 10.5 50C10.5 28.2 28.2 10.5 50 10.5C71.8 10.5 89.5 28.2 89.5 50Z"),
        ZutatPart(0xE2F2B4, 0, "M86 50C86 69.9 69.9 86 50 86C30.1 86 14 69.9 14 50C14 30.1 30.1 14 50 14C69.9 14 86 30.1 86 50Z"),
        ZutatPart(0xA9CF6E, 0, "M70.7 62C69.8 63.5 66.6 63.3 63.6 61.5C60.5 59.8 58.7 57.1 59.6 55.6C60.5 54 63.7 54.2 66.8 56C69.8 57.7 71.6 60.4 70.7 62Z"),
        ZutatPart(0xA9CF6E, 0, "M50 73.9C48.2 73.9 46.8 71 46.8 67.5C46.8 64 48.2 61.1 50 61.1C51.8 61.1 53.2 64 53.2 67.5C53.2 71 51.8 73.9 50 73.9Z"),
        ZutatPart(0xA9CF6E, 0, "M29.3 61.9C28.4 60.4 30.2 57.7 33.2 56C36.3 54.2 39.5 54 40.4 55.6C41.3 57.1 39.5 59.8 36.4 61.5C33.4 63.3 30.2 63.5 29.3 61.9Z"),
        ZutatPart(0xA9CF6E, 0, "M29.3 38C30.2 36.5 33.4 36.7 36.4 38.5C39.5 40.2 41.3 42.9 40.4 44.5C39.5 46 36.3 45.8 33.2 44C30.2 42.3 28.4 39.6 29.3 38Z"),
        ZutatPart(0xA9CF6E, 0, "M50 26.1C51.8 26.1 53.2 29 53.2 32.5C53.2 36 51.8 38.9 50 38.9C48.2 38.9 46.8 36 46.8 32.5C46.8 29 48.2 26.1 50 26.1Z"),
        ZutatPart(0xA9CF6E, 0, "M70.7 38C71.6 39.6 69.8 42.3 66.8 44C63.7 45.8 60.5 46 59.6 44.4C58.7 42.9 60.5 40.2 63.6 38.5C66.6 36.7 69.8 36.5 70.7 38Z")
    ]
    static let gurkeParts: [ZutatPart] = [
        ZutatPart(0x1F7A45, 0, "M96 50C96 75.4 75.4 96 50 96C24.6 96 4 75.4 4 50C4 24.6 24.6 4 50 4C75.4 4 96 24.6 96 50Z"),
        ZutatPart(0xA5DB9A, 0, "M89.5 50C89.5 71.8 71.8 89.5 50 89.5C28.2 89.5 10.5 71.8 10.5 50C10.5 28.2 28.2 10.5 50 10.5C71.8 10.5 89.5 28.2 89.5 50Z"),
        ZutatPart(0xD8F0C2, 0, "M86 50C86 69.9 69.9 86 50 86C30.1 86 14 69.9 14 50C14 30.1 30.1 14 50 14C69.9 14 86 30.1 86 50Z"),
        ZutatPart(0x8CC98A, 0, "M70.7 62C69.8 63.5 66.6 63.3 63.6 61.5C60.5 59.8 58.7 57.1 59.6 55.6C60.5 54 63.7 54.2 66.8 56C69.8 57.7 71.6 60.4 70.7 62Z"),
        ZutatPart(0x8CC98A, 0, "M50 73.9C48.2 73.9 46.8 71 46.8 67.5C46.8 64 48.2 61.1 50 61.1C51.8 61.1 53.2 64 53.2 67.5C53.2 71 51.8 73.9 50 73.9Z"),
        ZutatPart(0x8CC98A, 0, "M29.3 61.9C28.4 60.4 30.2 57.7 33.2 56C36.3 54.2 39.5 54 40.4 55.6C41.3 57.1 39.5 59.8 36.4 61.5C33.4 63.3 30.2 63.5 29.3 61.9Z"),
        ZutatPart(0x8CC98A, 0, "M29.3 38C30.2 36.5 33.4 36.7 36.4 38.5C39.5 40.2 41.3 42.9 40.4 44.5C39.5 46 36.3 45.8 33.2 44C30.2 42.3 28.4 39.6 29.3 38Z"),
        ZutatPart(0x8CC98A, 0, "M50 26.1C51.8 26.1 53.2 29 53.2 32.5C53.2 36 51.8 38.9 50 38.9C48.2 38.9 46.8 36 46.8 32.5C46.8 29 48.2 26.1 50 26.1Z"),
        ZutatPart(0x8CC98A, 0, "M70.7 38C71.6 39.6 69.8 42.3 66.8 44C63.7 45.8 60.5 46 59.6 44.4C58.7 42.9 60.5 40.2 63.6 38.5C66.6 36.7 69.8 36.5 70.7 38Z")
    ]
    static let moehreParts: [ZutatPart] = [
        ZutatPart(0x4C9A3F, 0, "M61.2 31.3C57.1 20.7 59.7 7.8 70 1C72.6 10.4 70.1 18.4 67.2 23.6C72.5 15.3 81.2 7.3 90.2 6.9C89.6 18.8 78.5 25 69.9 28.1C78.5 25 85.5 25.5 91.7 30.3C84.1 36.8 71.6 37 62.1 33.3Z"),
        ZutatPart(0xF5822B, 0, "M63.6 28.2C74 33.9 75.1 42.1 68.3 49.2C51.1 68 27.7 86.9 8.3 99C15.4 77.3 28 50 42.1 28.8C47.4 20.5 55.6 19.5 63.6 28.2Z"),
        ZutatPart(0xFFB45E, 0, "M57.6 35.9C62.2 39.5 61.3 43.8 57 47.8C44.2 62.6 31.1 74.6 19.1 85.2C26.4 71 34.9 55.4 46.2 39.4C49 34.2 53 32.3 57.6 35.9Z"),
        ZutatPart(0xD9651A, 2.9, "M34.5 40.1L39.3 45.1"),
        ZutatPart(0xD9651A, 2.9, "M46.5 64.4L50.9 66.6"),
        ZutatPart(0xD9651A, 2.9, "M23.9 61.6L27.1 65.4")
    ]
    static let kartoffelParts: [ZutatPart] = [
        ZutatPart(0xB98A55, 0, "M22 26C38 8 74 8 88 28C100 48 92 80 70 88C46 96 14 88 8 64C4 50 10 38 22 26Z"),
        ZutatPart(0xFBE08C, 0, "M25.9 29.4C39.7 13.9 70.6 13.9 82.7 31.1C93 48.3 86.1 75.8 67.2 82.7C46.6 89.6 19 82.7 13.9 62C10.4 50 15.6 39.7 25.9 29.4Z"),
        ZutatPart(0xE2B95A, 0, "M40.3 35.5C41 36.7 39.7 38.9 37.3 40.3C34.9 41.6 32.4 41.7 31.7 40.5C31 39.3 32.3 37.1 34.7 35.7C37.1 34.4 39.6 34.3 40.3 35.5Z"),
        ZutatPart(0xE2B95A, 0, "M69.8 35.4C69.3 36.5 67.3 36.8 65.2 36.1C63.2 35.3 61.8 33.8 62.2 32.6C62.7 31.5 64.7 31.2 66.8 31.9C68.8 32.7 70.2 34.2 69.8 35.4Z"),
        ZutatPart(0xE2B95A, 0, "M63.3 65.1C63.6 66.6 61.4 68.2 58.5 68.8C55.5 69.3 53 68.5 52.7 66.9C52.4 65.4 54.6 63.8 57.5 63.2C60.5 62.7 63 63.5 63.3 65.1Z"),
        ZutatPart(0xE2B95A, 0, "M33.1 63.8C32.6 64.8 30.7 64.7 29 63.7C27.3 62.7 26.3 61.2 26.9 60.2C27.4 59.2 29.3 59.3 31 60.3C32.7 61.3 33.7 62.8 33.1 63.8Z")
    ]
    static let pilzParts: [ZutatPart] = [
        ZutatPart(0xB98F6E, 0, "M50 8C78 8 96 28 95 46C95 56 86 60 76 58C70 56 66 55 63 56L66 84C67 92 60 95 50 95C40 95 33 92 34 84L37 56C34 55 30 56 24 58C14 60 5 56 5 46C4 28 22 8 50 8Z"),
        ZutatPart(0xFAEFE2, 0, "M50 16C73 16 88 31 88 45C88 52 80 52 73 50C66 48 60 47 56 50L59 83C59 87 56 88 50 88C44 88 41 87 41 83L44 50C40 47 34 48 27 50C20 52 12 52 12 45C12 31 27 16 50 16Z"),
        ZutatPart(0x9A7152, 0, "M14 47C20 40 32 38 44 41L43 52C39 47 34 48 27 50C22 52 16 51 14 47Z"),
        ZutatPart(0x9A7152, 0, "M86 47C80 40 68 38 56 41L57 52C61 47 66 48 73 50C78 52 84 51 86 47Z")
    ]
    static let aubergineParts: [ZutatPart] = [
        ZutatPart(0x5B2E72, 0, "M70 22C82 30 84 46 80 58C74 80 54 96 34 95C14 94 4 78 8 62C14 42 36 44 48 30C54 22 62 17 70 22Z"),
        ZutatPart(0x4C9A3F, 0, "M58 30C54 24 56 17 62 14C68 10 74 10 78 12L88 4C92 3 95 7 93 10L84 20C88 28 86 36 80 42C78 36 74 32 70 32C66 34 62 34 58 30Z")
    ]
    static let kuerbisParts: [ZutatPart] = [
        ZutatPart(0x5F8A3A, 9, "M50 24C49 16 53 9 60 7"),
        ZutatPart(0xEE7A1C, 0, "M41 58C41 75.1 32.5 89 22 89C11.5 89 3 75.1 3 58C3 40.9 11.5 27 22 27C32.5 27 41 40.9 41 58Z"),
        ZutatPart(0xEE7A1C, 0, "M97 58C97 75.1 88.5 89 78 89C67.5 89 59 75.1 59 58C59 40.9 67.5 27 78 27C88.5 27 97 40.9 97 58Z"),
        ZutatPart(0xF8943A, 0, "M55 57C55 76.3 46.5 92 36 92C25.5 92 17 76.3 17 57C17 37.7 25.5 22 36 22C46.5 22 55 37.7 55 57Z"),
        ZutatPart(0xF8943A, 0, "M83 57C83 76.3 74.5 92 64 92C53.5 92 45 76.3 45 57C45 37.7 53.5 22 64 22C74.5 22 83 37.7 83 57Z"),
        ZutatPart(0xFFB061, 0, "M63 57C63 76.9 57.2 93 50 93C42.8 93 37 76.9 37 57C37 37.1 42.8 21 50 21C57.2 21 63 37.1 63 57Z")
    ]
    static let brokkoliParts: [ZutatPart] = [
        ZutatPart(0x9CCB62, 0, "M40 52L62 52C62 64 66 70 66 88C66 94 60 96 51 96C42 96 36 94 36 88C36 72 42 64 40 52Z"),
        ZutatPart(0x9CCB62, 9, "M40 66L26 52"),
        ZutatPart(0x9CCB62, 9, "M62 66L76 52"),
        ZutatPart(0x2F8B46, 0, "M39 44C39 53.4 31.4 61 22 61C12.6 61 5 53.4 5 44C5 34.6 12.6 27 22 27C31.4 27 39 34.6 39 44Z"),
        ZutatPart(0x2F8B46, 0, "M95 44C95 53.4 87.4 61 78 61C68.6 61 61 53.4 61 44C61 34.6 68.6 27 78 27C87.4 27 95 34.6 95 44Z"),
        ZutatPart(0x2F8B46, 0, "M54 26C54 35.9 45.9 44 36 44C26.1 44 18 35.9 18 26C18 16.1 26.1 8 36 8C45.9 8 54 16.1 54 26Z"),
        ZutatPart(0x2F8B46, 0, "M82 26C82 35.9 73.9 44 64 44C54.1 44 46 35.9 46 26C46 16.1 54.1 8 64 8C73.9 8 82 16.1 82 26Z"),
        ZutatPart(0x2F8B46, 0, "M67 46C67 55.4 59.4 63 50 63C40.6 63 33 55.4 33 46C33 36.6 40.6 29 50 29C59.4 29 67 36.6 67 46Z"),
        ZutatPart(0x55AE5E, 0, "M23 39C23 41.8 20.8 44 18 44C15.2 44 13 41.8 13 39C13 36.2 15.2 34 18 34C20.8 34 23 36.2 23 39Z"),
        ZutatPart(0x55AE5E, 0, "M40 19C40 22.3 37.3 25 34 25C30.7 25 28 22.3 28 19C28 15.7 30.7 13 34 13C37.3 13 40 15.7 40 19Z"),
        ZutatPart(0x55AE5E, 0, "M68 18C68 21.3 65.3 24 62 24C58.7 24 56 21.3 56 18C56 14.7 58.7 12 62 12C65.3 12 68 14.7 68 18Z"),
        ZutatPart(0x55AE5E, 0, "M53.5 40C53.5 43 51 45.5 48 45.5C45 45.5 42.5 43 42.5 40C42.5 37 45 34.5 48 34.5C51 34.5 53.5 37 53.5 40Z"),
        ZutatPart(0x55AE5E, 0, "M81 37C81 39.8 78.8 42 76 42C73.2 42 71 39.8 71 37C71 34.2 73.2 32 76 32C78.8 32 81 34.2 81 37Z")
    ]
    static let blumenkohlParts: [ZutatPart] = [
        ZutatPart(0x8FC45A, 0, "M10 44C4 66 20 94 50 94C80 94 96 66 90 44C84 52 76 58 66 60L34 60C24 58 16 52 10 44Z"),
        ZutatPart(0xE9EEF2, 0, "M42 44C42 52.8 34.8 60 26 60C17.2 60 10 52.8 10 44C10 35.2 17.2 28 26 28C34.8 28 42 35.2 42 44Z"),
        ZutatPart(0xE9EEF2, 0, "M90 44C90 52.8 82.8 60 74 60C65.2 60 58 52.8 58 44C58 35.2 65.2 28 74 28C82.8 28 90 35.2 90 44Z"),
        ZutatPart(0xE9EEF2, 0, "M55 26C55 35.4 47.4 43 38 43C28.6 43 21 35.4 21 26C21 16.6 28.6 9 38 9C47.4 9 55 16.6 55 26Z"),
        ZutatPart(0xE9EEF2, 0, "M79 26C79 35.4 71.4 43 62 43C52.6 43 45 35.4 45 26C45 16.6 52.6 9 62 9C71.4 9 79 16.6 79 26Z"),
        ZutatPart(0xE9EEF2, 0, "M69 50C69 60.5 60.5 69 50 69C39.5 69 31 60.5 31 50C31 39.5 39.5 31 50 31C60.5 31 69 39.5 69 50Z"),
        ZutatPart(0xC6D1DC, 0, "M28 50C28 52.2 26.2 54 24 54C21.8 54 20 52.2 20 50C20 47.8 21.8 46 24 46C26.2 46 28 47.8 28 50Z"),
        ZutatPart(0xC6D1DC, 0, "M45.5 32C45.5 34.5 43.5 36.5 41 36.5C38.5 36.5 36.5 34.5 36.5 32C36.5 29.5 38.5 27.5 41 27.5C43.5 27.5 45.5 29.5 45.5 32Z"),
        ZutatPart(0xC6D1DC, 0, "M67.5 34C67.5 36.5 65.5 38.5 63 38.5C60.5 38.5 58.5 36.5 58.5 34C58.5 31.5 60.5 29.5 63 29.5C65.5 29.5 67.5 31.5 67.5 34Z"),
        ZutatPart(0xC6D1DC, 0, "M57 57C57 59.8 54.8 62 52 62C49.2 62 47 59.8 47 57C47 54.2 49.2 52 52 52C54.8 52 57 54.2 57 57Z"),
        ZutatPart(0xC6D1DC, 0, "M80 50C80 52.2 78.2 54 76 54C73.8 54 72 52.2 72 50C72 47.8 73.8 46 76 46C78.2 46 80 47.8 80 50Z")
    ]
    static let lauchParts: [ZutatPart] = [
        ZutatPart(0x2E8B4E, 0, "M41.8 44.7L54.8 1L61.1 17.1L73.7 10.3L70.3 23.6L89.8 23.6L54.9 53.8Z"),
        ZutatPart(0xA9D77A, 0, "M48.2 35.5L61.3 44.7L44.2 67.8L32.4 59.5Z"),
        ZutatPart(0xEEF6D8, 0, "M35.1 55.6L46.9 63.9L30.4 87.5C26.7 92.7 14.9 84.5 18.6 79.2Z"),
        ZutatPart(0xC9DDA2, 2.1, "M38.1 59.7L22.5 82"),
        ZutatPart(0xC9DDA2, 2.1, "M42.1 62.4L26.5 84.7"),
        ZutatPart(0xBFA57A, 2.1, "M18.5 85L11.2 89.7"),
        ZutatPart(0xBFA57A, 2.1, "M21.7 87.3L17.1 93.8"),
        ZutatPart(0xBFA57A, 2.1, "M25 89.6L23 98")
    ]
    static let maisParts: [ZutatPart] = [
        ZutatPart(0xFFC928, 0, "M78 4.5C87.9 14.7 80.5 35.3 67 56.9C53.4 78.4 40.5 89 32 84.1C23.5 79.2 26.3 62.7 38.1 40.2C50 17.7 64.2 1 78 4.5Z"),
        ZutatPart(0xEDA80F, 0, "M68.6 10.3C67.6 12 65.8 12.8 64.6 12.1C63.3 11.3 63.1 9.4 64 7.7C65 6 66.8 5.2 68.1 6C69.3 6.7 69.6 8.7 68.6 10.3Z"),
        ZutatPart(0xEDA80F, 0, "M73.4 17.6C72.5 19.3 70.6 20.1 69.4 19.4C68.1 18.6 67.9 16.7 68.8 15C69.8 13.3 71.6 12.5 72.9 13.3C74.2 14 74.4 16 73.4 17.6Z"),
        ZutatPart(0xEDA80F, 0, "M82.2 18.2C81.2 19.9 79.4 20.6 78.1 19.9C76.8 19.2 76.6 17.2 77.6 15.5C78.6 13.8 80.4 13.1 81.6 13.8C82.9 14.5 83.1 16.5 82.2 18.2Z"),
        ZutatPart(0xEDA80F, 0, "M62.7 20.5C61.8 22.2 59.9 23 58.7 22.2C57.4 21.5 57.2 19.6 58.2 17.9C59.1 16.2 60.9 15.4 62.2 16.1C63.5 16.9 63.7 18.8 62.7 20.5Z"),
        ZutatPart(0xEDA80F, 0, "M67.6 27.8C66.6 29.5 64.8 30.3 63.5 29.5C62.2 28.8 62 26.9 63 25.2C63.9 23.5 65.8 22.7 67 23.4C68.3 24.2 68.5 26.1 67.6 27.8Z"),
        ZutatPart(0xEDA80F, 0, "M76.3 28.3C75.3 30 73.5 30.8 72.2 30.1C71 29.3 70.7 27.4 71.7 25.7C72.7 24 74.5 23.2 75.8 24C77 24.7 77.3 26.7 76.3 28.3Z"),
        ZutatPart(0xEDA80F, 0, "M56.9 30.7C55.9 32.4 54.1 33.1 52.8 32.4C51.5 31.7 51.3 29.7 52.3 28C53.3 26.4 55.1 25.6 56.3 26.3C57.6 27 57.8 29 56.9 30.7Z"),
        ZutatPart(0xEDA80F, 0, "M61.7 38C60.7 39.7 58.9 40.4 57.6 39.7C56.4 39 56.1 37 57.1 35.3C58.1 33.7 59.9 32.9 61.2 33.6C62.4 34.3 62.7 36.3 61.7 38Z"),
        ZutatPart(0xEDA80F, 0, "M70.4 38.5C69.4 40.2 67.6 41 66.4 40.2C65.1 39.5 64.9 37.6 65.8 35.9C66.8 34.2 68.6 33.4 69.9 34.1C71.2 34.9 71.4 36.8 70.4 38.5Z"),
        ZutatPart(0xEDA80F, 0, "M51 40.9C50 42.5 48.2 43.3 46.9 42.6C45.7 41.9 45.4 39.9 46.4 38.2C47.4 36.5 49.2 35.8 50.5 36.5C51.7 37.2 52 39.2 51 40.9Z"),
        ZutatPart(0xEDA80F, 0, "M55.8 48.2C54.8 49.8 53 50.6 51.8 49.9C50.5 49.2 50.3 47.2 51.2 45.5C52.2 43.8 54 43.1 55.3 43.8C56.5 44.5 56.8 46.5 55.8 48.2Z"),
        ZutatPart(0xEDA80F, 0, "M64.5 48.7C63.6 50.4 61.8 51.1 60.5 50.4C59.2 49.7 59 47.7 60 46C60.9 44.4 62.8 43.6 64 44.3C65.3 45 65.5 47 64.5 48.7Z"),
        ZutatPart(0xEDA80F, 0, "M45.1 51C44.1 52.7 42.3 53.5 41.1 52.8C39.8 52 39.6 50.1 40.5 48.4C41.5 46.7 43.3 45.9 44.6 46.7C45.9 47.4 46.1 49.3 45.1 51Z"),
        ZutatPart(0xEDA80F, 0, "M49.9 58.3C49 60 47.2 60.8 45.9 60.1C44.6 59.3 44.4 57.4 45.4 55.7C46.3 54 48.1 53.2 49.4 54C50.7 54.7 50.9 56.6 49.9 58.3Z"),
        ZutatPart(0xEDA80F, 0, "M58.7 58.9C57.7 60.5 55.9 61.3 54.6 60.6C53.4 59.9 53.1 57.9 54.1 56.2C55.1 54.5 56.9 53.8 58.1 54.5C59.4 55.2 59.6 57.2 58.7 58.9Z"),
        ZutatPart(0xEDA80F, 0, "M39.2 61.2C38.3 62.9 36.5 63.7 35.2 62.9C33.9 62.2 33.7 60.2 34.7 58.6C35.6 56.9 37.5 56.1 38.7 56.8C40 57.6 40.2 59.5 39.2 61.2Z"),
        ZutatPart(0xEDA80F, 0, "M44.1 68.5C43.1 70.2 41.3 71 40 70.2C38.8 69.5 38.5 67.5 39.5 65.9C40.5 64.2 42.3 63.4 43.5 64.1C44.8 64.9 45 66.8 44.1 68.5Z"),
        ZutatPart(0xEDA80F, 0, "M52.8 69C51.8 70.7 50 71.5 48.8 70.8C47.5 70 47.3 68.1 48.2 66.4C49.2 64.7 51 63.9 52.3 64.7C53.5 65.4 53.8 67.3 52.8 69Z"),
        ZutatPart(0x4C9A3F, 0, "M26.1 94.3C12.1 79.4 15.4 54.2 35.1 31.7C37.7 46.8 37.4 66.9 32 84.1C44.2 70.8 61.5 60.5 75.8 55.2C66.2 83.6 46 99 26.1 94.3Z")
    ]
    static let erbsenParts: [ZutatPart] = [
        ZutatPart(0x4C9A3F, 0, "M6 24C4 14 14 12 18 20C30 46 56 62 84 62C92 62 97 66 95 70C88 82 60 88 36 72C18 60 8 42 6 24Z"),
        ZutatPart(0x9BD35A, 0, "M32.5 43C32.5 48.2 28.2 52.5 23 52.5C17.8 52.5 13.5 48.2 13.5 43C13.5 37.8 17.8 33.5 23 33.5C28.2 33.5 32.5 37.8 32.5 43Z"),
        ZutatPart(0x9BD35A, 0, "M47.5 57C47.5 62.2 43.2 66.5 38 66.5C32.8 66.5 28.5 62.2 28.5 57C28.5 51.8 32.8 47.5 38 47.5C43.2 47.5 47.5 51.8 47.5 57Z"),
        ZutatPart(0x9BD35A, 0, "M65.5 66C65.5 71.2 61.2 75.5 56 75.5C50.8 75.5 46.5 71.2 46.5 66C46.5 60.8 50.8 56.5 56 56.5C61.2 56.5 65.5 60.8 65.5 66Z"),
        ZutatPart(0x9BD35A, 0, "M83.5 69C83.5 74.2 79.2 78.5 74 78.5C68.8 78.5 64.5 74.2 64.5 69C64.5 63.8 68.8 59.5 74 59.5C79.2 59.5 83.5 63.8 83.5 69Z"),
        ZutatPart(0x4C9A3F, 4, "M10 18C8 13 6 10 4 9")
    ]
    static let salatParts: [ZutatPart] = [
        ZutatPart(0x6DB545, 0, "M50 96C38 92 22 88 18 76C10 74 6 64 10 56C4 48 8 36 16 34C16 22 28 14 36 18C42 6 58 6 64 18C72 14 84 22 84 34C92 36 96 48 90 56C94 64 90 74 82 76C78 88 62 92 50 96Z"),
        ZutatPart(0xD7EDA6, 5.5, "M50 92L50 34"),
        ZutatPart(0xD7EDA6, 3.6, "M50 78L30 66"),
        ZutatPart(0xD7EDA6, 3.6, "M50 78L70 66"),
        ZutatPart(0xD7EDA6, 3.6, "M50 60L28 46"),
        ZutatPart(0xD7EDA6, 3.6, "M50 60L72 46"),
        ZutatPart(0xD7EDA6, 3.6, "M50 44L38 32"),
        ZutatPart(0xD7EDA6, 3.6, "M50 44L62 32")
    ]
    static let spinatParts: [ZutatPart] = [
        ZutatPart(0x8FC45A, 7, "M50 97L50 60"),
        ZutatPart(0x2F8B46, 0, "M50 4C72 14 88 34 84 54C82 68 66 72 54 72L46 72C34 72 18 68 16 54C12 34 28 14 50 4Z"),
        ZutatPart(0x7CC07A, 4, "M50 72L50 22"),
        ZutatPart(0x7CC07A, 3, "M50 60L32 48"),
        ZutatPart(0x7CC07A, 3, "M50 60L68 48"),
        ZutatPart(0x7CC07A, 3, "M50 42L36 30"),
        ZutatPart(0x7CC07A, 3, "M50 42L64 30")
    ]
    static let rotebeteParts: [ZutatPart] = [
        ZutatPart(0xB3315F, 6, "M50 34C50 24 44 14 38 6"),
        ZutatPart(0xB3315F, 6, "M50 34C52 22 58 14 66 8"),
        ZutatPart(0x4C9A3F, 0, "M40 14C30 14 24 8 24 1C34 0 42 4 44 12Z"),
        ZutatPart(0x4C9A3F, 0, "M62 16C62 6 70 0 80 1C81 10 74 17 64 18Z"),
        ZutatPart(0x8E1F4C, 0, "M50 30C74 26 92 40 90 60C88 78 66 84 52 98C40 84 12 78 10 60C8 40 26 26 50 30Z"),
        ZutatPart(0xD4608F, 4, "M50 42C32 42 24 52 26 62C28 70 38 74 50 78C62 74 72 70 74 62C76 52 68 42 50 42Z"),
        ZutatPart(0xD4608F, 4, "M50 54C42 54 39 58 40 62C42 66 46 67 50 68C54 67 58 66 60 62C61 58 58 54 50 54Z")
    ]
    static let petersilieParts: [ZutatPart] = [
        ZutatPart(0x2B8148, 4.1, "M50 91.4C50 77.7 50 66.8 50 52.1"),
        ZutatPart(0x2B8148, 3.7, "M50 74.1C44.5 66.8 39 63.1 31.7 59.4"),
        ZutatPart(0x2B8148, 3.7, "M50 74.1C55.5 66.8 61 63.1 68.3 59.4"),
        ZutatPart(0x2E9E5B, 0, "M34.5 61.3C27.7 64.5 18.8 70.4 11.1 66.5C6.4 67.1 2.2 61.6 5.8 57C1 52.2 3.8 45.9 8 46C3.2 41.1 7.4 35.8 13.2 39.3C12.1 35.3 17.6 31 23.4 34.5C27 29.8 33.3 32.7 33.9 37.4C39.5 43.9 36 53.9 34.5 61.3Z"),
        ZutatPart(0x2E9E5B, 0, "M65.5 61.3C64 53.9 60.5 43.9 66.1 37.4C66.7 32.7 73 29.8 76.6 34.5C82.4 31 87.9 35.3 86.8 39.3C92.6 35.8 96.8 41.1 92 46C96.2 45.9 99 52.2 94.2 57C97.8 61.6 93.6 67.1 88.9 66.5C81.2 70.4 72.3 64.5 65.5 61.3Z"),
        ZutatPart(0x3FB06A, 0, "M50 54C41.4 49.6 28.4 45.3 26.3 34.5C22 30.2 24.1 21.6 31.7 21.6C32.7 13 41.4 10.8 44.6 15.1C45.7 6.5 54.3 6.5 55.4 15.1C58.6 10.8 67.3 13 68.3 21.6C75.9 21.6 78 30.2 73.7 34.5C71.6 45.3 58.6 49.6 50 54Z")
    ]
    static let oreganoParts: [ZutatPart] = [
        ZutatPart(0x7E9A52, 4, "M50 97C52 72 48 48 50 20"),
        ZutatPart(0x6E9440, 0, "M50 78C35.9 86 22.8 79 21.5 62.9C35.6 54.9 48.7 61.9 50 78Z"),
        ZutatPart(0x8DB356, 0, "M50 78C51.3 61.9 64.4 54.9 78.5 62.9C77.2 79 64.1 86 50 78Z"),
        ZutatPart(0x6E9440, 0, "M50 54C37.3 61.2 25.4 54.9 24.3 40.3C37 33.1 48.9 39.4 50 54Z"),
        ZutatPart(0x8DB356, 0, "M50 54C51.1 39.4 63 33.1 75.7 40.3C74.6 54.9 62.7 61.2 50 54Z"),
        ZutatPart(0x6E9440, 0, "M50 32C39.6 37.9 29.8 32.7 28.9 20.8C39.3 14.9 49.1 20 50 32Z"),
        ZutatPart(0x8DB356, 0, "M50 32C50.9 20 60.7 14.9 71.1 20.8C70.2 32.7 60.4 37.9 50 32Z"),
        ZutatPart(0x8DB356, 0, "M50 24C40.8 18.1 40.8 8 50 2.2C59.2 8 59.2 18.1 50 24Z")
    ]
    static let oliveParts: [ZutatPart] = [
        ZutatPart(0x4A4768, 0, "M49 23.1C53.2 32.1 48.1 43.4 37.6 48.3C27.1 53.2 15.2 49.9 11 40.9C6.8 31.9 11.9 20.6 22.4 15.7C32.9 10.8 44.8 14.1 49 23.1Z"),
        ZutatPart(0xE8562F, 0, "M46.6 27.4C46.6 31 43.6 34 40 34C36.3 34 33.4 31 33.4 27.4C33.4 23.7 36.3 20.8 40 20.8C43.6 20.8 46.6 23.7 46.6 27.4Z"),
        ZutatPart(0x4A4768, 0, "M90.7 49.2C87.3 58.5 75.7 62.9 64.8 58.9C53.9 54.9 47.9 44.2 51.3 34.8C54.7 25.5 66.3 21.1 77.2 25.1C88.1 29.1 94.1 39.8 90.7 49.2Z"),
        ZutatPart(0xE8562F, 0, "M87.9 45.8C87.9 49.4 85 52.4 81.3 52.4C77.7 52.4 74.7 49.4 74.7 45.8C74.7 42.1 77.7 39.2 81.3 39.2C85 39.2 87.9 42.1 87.9 45.8Z"),
        ZutatPart(0x4A4768, 0, "M60.7 77.6C59 87.4 48.3 93.7 36.9 91.7C25.5 89.7 17.6 80.1 19.3 70.4C21 60.6 31.7 54.3 43.1 56.3C54.5 58.3 62.4 67.9 60.7 77.6Z"),
        ZutatPart(0xE8562F, 0, "M57.4 75.9C57.4 79.6 54.5 82.5 50.8 82.5C47.2 82.5 44.2 79.6 44.2 75.9C44.2 72.3 47.2 69.3 50.8 69.3C54.5 69.3 57.4 72.3 57.4 75.9Z")
    ]
    static let kapernParts: [ZutatPart] = [
        ZutatPart(0x6F9A3C, 0, "M40.8 28.3C39.7 34.5 33.1 38.6 26 37.3C18.9 36.1 14.1 30 15.2 23.7C16.3 17.5 22.9 13.4 30 14.7C37.1 15.9 41.9 22 40.8 28.3Z"),
        ZutatPart(0xA9C76A, 0, "M19 25.4C24.1 19.2 33.2 19.8 37.4 24.6C32.3 24.7 25 25.5 22.2 30.1C20.1 30.7 18.4 28.4 19 25.4Z"),
        ZutatPart(0x4E7429, 3, "M39.8 28.1L44.7 29"),
        ZutatPart(0x6F9A3C, 0, "M77.3 15.5C80.4 21 78 28.4 71.8 32C65.5 35.5 57.9 34 54.7 28.5C51.6 23 54 15.6 60.2 12C66.5 8.5 74.1 10 77.3 15.5Z"),
        ZutatPart(0xA9C76A, 0, "M58.7 27.4C58.7 19.3 66 13.9 72.3 14.9C68.5 18.3 63.4 23.5 64.2 28.8C62.9 30.7 60.2 30 58.7 27.4Z"),
        ZutatPart(0x4E7429, 3, "M76.4 16L80.7 13.5"),
        ZutatPart(0x6F9A3C, 0, "M56 62.4C51.9 67.2 44.1 67.4 38.6 62.8C33.1 58.2 32 50.5 36 45.6C40.1 40.8 47.9 40.6 53.4 45.2C58.9 49.8 60 57.5 56 62.4Z"),
        ZutatPart(0xA9C76A, 0, "M38.5 49C46 46.2 53.6 51.2 54.8 57.5C50.3 55 43.7 52.1 39 54.6C36.8 54.1 36.5 51.3 38.5 49Z"),
        ZutatPart(0x4E7429, 3, "M55.2 61.7L59 64.9"),
        ZutatPart(0x6F9A3C, 0, "M95 56C95 62.4 89.2 67.5 82 67.5C74.8 67.5 69 62.4 69 56C69 49.6 74.8 44.5 82 44.5C89.2 44.5 95 49.6 95 56Z"),
        ZutatPart(0xA9C76A, 0, "M73 57C77 50 86 49 91 53C86 54 79 56 77 61C75 62 73 60 73 57Z"),
        ZutatPart(0x4E7429, 3, "M94 56L99 56"),
        ZutatPart(0x6F9A3C, 0, "M32.2 69.6C34.4 75.5 30.7 82.4 23.9 84.8C17.2 87.3 10 84.4 7.8 78.4C5.6 72.5 9.3 65.6 16.1 63.2C22.8 60.7 30 63.6 32.2 69.6Z"),
        ZutatPart(0xA9C76A, 0, "M11.9 78C13.2 70.1 21.4 66.1 27.4 68.1C23.1 70.8 17.2 75 17 80.4C15.5 82 12.9 80.8 11.9 78Z"),
        ZutatPart(0x4E7429, 3, "M31.3 69.9L36 68.2"),
        ZutatPart(0x6F9A3C, 0, "M73.8 89.5C71.1 95.3 63.6 97.5 57.1 94.4C50.6 91.4 47.5 84.3 50.2 78.5C52.9 72.7 60.4 70.5 66.9 73.6C73.4 76.6 76.5 83.7 73.8 89.5Z"),
        ZutatPart(0xA9C76A, 0, "M53.4 81.1C60 76.4 68.6 79.3 71.4 85.1C66.5 83.9 59.3 82.7 55.4 86.4C53.1 86.5 52.2 83.8 53.4 81.1Z"),
        ZutatPart(0x4E7429, 3, "M72.9 89.1L77.4 91.2")
    ]
    static let fetaParts: [ZutatPart] = [
        ZutatPart(0xA9CBEE, 0, "M12 34L22 31L36 33L52 30L68 33L84 31L90 36L88 48L91 60L88 72L90 80L84 84L14 84C10 84 8 82 8 78L8 40C8 36.7 9.3 34.7 12 34Z"),
        ZutatPart(0xF4F9FF, 0, "M12 34L22 31L36 33L52 30L68 33L76 32L74 44L78 56L74 66L76 76L14 76C10 76 8 74 8 70L8 40C8 36.7 9.3 34.7 12 34Z"),
        ZutatPart(0xA9CBEE, 0, "M28.6 47C28.6 49 26.5 50.6 24 50.6C21.5 50.6 19.4 49 19.4 47C19.4 45 21.5 43.4 24 43.4C26.5 43.4 28.6 45 28.6 47Z"),
        ZutatPart(0xA9CBEE, 0, "M47 42C47 43.3 45.7 44.4 44 44.4C42.3 44.4 41 43.3 41 42C41 40.7 42.3 39.6 44 39.6C45.7 39.6 47 40.7 47 42Z"),
        ZutatPart(0xA9CBEE, 0, "M62 56C62 58.1 59.8 59.8 57 59.8C54.2 59.8 52 58.1 52 56C52 53.9 54.2 52.2 57 52.2C59.8 52.2 62 53.9 62 56Z"),
        ZutatPart(0xA9CBEE, 0, "M36.6 63C36.6 64.5 35 65.8 33 65.8C31 65.8 29.4 64.5 29.4 63C29.4 61.5 31 60.2 33 60.2C35 60.2 36.6 61.5 36.6 63Z"),
        ZutatPart(0xA9CBEE, 0, "M66.4 41C66.4 42.1 65.3 43 64 43C62.7 43 61.6 42.1 61.6 41C61.6 39.9 62.7 39 64 39C65.3 39 66.4 39.9 66.4 41Z"),
        ZutatPart(0xA9CBEE, 0, "M19.4 63C19.4 64.1 18.3 65 17 65C15.7 65 14.6 64.1 14.6 63C14.6 61.9 15.7 61 17 61C18.3 61 19.4 61.9 19.4 63Z"),
        ZutatPart(0xA9CBEE, 0, "M66 80L74 73L86 74L95 82L92 92L70 93Z"),
        ZutatPart(0xF4F9FF, 0, "M66 80L74 73L83 74L88 80L84 88L70 89Z"),
        ZutatPart(0xA9CBEE, 0, "M78.6 81C78.6 82.1 77.4 83 76 83C74.6 83 73.4 82.1 73.4 81C73.4 79.9 74.6 79 76 79C77.4 79 78.6 79.9 78.6 81Z"),
        ZutatPart(0x2F8B46, 0, "M28 32C24 18 36 8 50 10C52 24 42 34 28 32Z"),
        ZutatPart(0x5FA646, 0, "M48 31C50 18 62 13 73 18C71 29 60 35 48 31Z"),
        ZutatPart(0xBFE59A, 2.4, "M33 28C38 24 42 19 46 14"),
        ZutatPart(0xDDF2B8, 2.4, "M53 28C58 25 63 22 68 20")
    ]
    static let tofuParts: [ZutatPart] = [
        ZutatPart(0xC5CEDA, 0, "M15 26L75 26C78.9 26 82 29.1 82 33L82 77C82 80.9 78.9 84 75 84L15 84C11.1 84 8 80.9 8 77L8 33C8 29.1 11.1 26 15 26Z"),
        ZutatPart(0xF1F4F8, 0, "M15 26L65 26C68.9 26 72 29.1 72 33L72 71C72 74.9 68.9 78 65 78L15 78C11.1 78 8 74.9 8 71L8 33C8 29.1 11.1 26 15 26Z"),
        ZutatPart(0xAEBAC7, 0, "M47 46L87 46C90.9 46 94 49.1 94 53L94 85C94 88.9 90.9 92 87 92L47 92C43.1 92 40 88.9 40 85L40 53C40 49.1 43.1 46 47 46Z"),
        ZutatPart(0xDDE4EC, 0, "M47 46L79 46C82.9 46 86 49.1 86 53L86 79C86 82.9 82.9 86 79 86L47 86C43.1 86 40 82.9 40 79L40 53C40 49.1 43.1 46 47 46Z"),
        ZutatPart(0x3F9A4A, 0, "M31.5 22C31.5 25.3 28.1 28 24 28C19.9 28 16.5 25.3 16.5 22C16.5 18.7 19.9 16 24 16C28.1 16 31.5 18.7 31.5 22Z"),
        ZutatPart(0xD7EDA6, 0, "M27.4 22C27.4 23.4 25.9 24.6 24 24.6C22.1 24.6 20.6 23.4 20.6 22C20.6 20.6 22.1 19.4 24 19.4C25.9 19.4 27.4 20.6 27.4 22Z"),
        ZutatPart(0x3F9A4A, 0, "M47.5 19C47.5 22.3 44.1 25 40 25C35.9 25 32.5 22.3 32.5 19C32.5 15.7 35.9 13 40 13C44.1 13 47.5 15.7 47.5 19Z"),
        ZutatPart(0xD7EDA6, 0, "M43.4 19C43.4 20.4 41.9 21.6 40 21.6C38.1 21.6 36.6 20.4 36.6 19C36.6 17.6 38.1 16.4 40 16.4C41.9 16.4 43.4 17.6 43.4 19Z"),
        ZutatPart(0x3F9A4A, 0, "M63.5 22C63.5 25.3 60.1 28 56 28C51.9 28 48.5 25.3 48.5 22C48.5 18.7 51.9 16 56 16C60.1 16 63.5 18.7 63.5 22Z"),
        ZutatPart(0xD7EDA6, 0, "M59.4 22C59.4 23.4 57.9 24.6 56 24.6C54.1 24.6 52.6 23.4 52.6 22C52.6 20.6 54.1 19.4 56 19.4C57.9 19.4 59.4 20.6 59.4 22Z")
    ]
    static let mozzarellaParts: [ZutatPart] = [
        ZutatPart(0xB4C0D0, 0, "M95 54C95 76.1 74.9 94 50 94C25.1 94 5 76.1 5 54C5 31.9 25.1 14 50 14C74.9 14 95 31.9 95 54Z"),
        ZutatPart(0xE6ECF3, 0, "M90 48C90 66.8 71.2 82 48 82C24.8 82 6 66.8 6 48C6 29.2 24.8 14 48 14C71.2 14 90 29.2 90 48Z"),
        ZutatPart(0xB4C0D0, 3, "M62 72C72 68 80 60 82 50")
    ]
    static let kaeseParts: [ZutatPart] = [
        ZutatPart(0xF29A1C, 0, "M4 74L82 16C88.7 13.3 93.3 15.3 96 22L96 78C96 83.3 93.3 86 88 86L10 86C4.7 86 2.7 82 4 74Z"),
        ZutatPart(0xFFC93A, 0, "M4 74L82 16C84 15.3 85.3 16 86 18L86 78L4 78Z"),
        ZutatPart(0xE08A10, 0, "M76.5 44C76.5 48.7 72.7 52.5 68 52.5C63.3 52.5 59.5 48.7 59.5 44C59.5 39.3 63.3 35.5 68 35.5C72.7 35.5 76.5 39.3 76.5 44Z"),
        ZutatPart(0xE08A10, 0, "M51 64C51 67.9 47.9 71 44 71C40.1 71 37 67.9 37 64C37 60.1 40.1 57 44 57C47.9 57 51 60.1 51 64Z"),
        ZutatPart(0xE08A10, 0, "M76.5 67C76.5 70 74 72.5 71 72.5C68 72.5 65.5 70 65.5 67C65.5 64 68 61.5 71 61.5C74 61.5 76.5 64 76.5 67Z"),
        ZutatPart(0xE08A10, 0, "M31 70C31 72.2 29.2 74 27 74C24.8 74 23 72.2 23 70C23 67.8 24.8 66 27 66C29.2 66 31 67.8 31 70Z")
    ]
    static let parmesanParts: [ZutatPart] = [
        ZutatPart(0xA9651A, 0, "M30 12C32.7 8 36 6.7 40 8L92 26C95.3 27.3 97 30 97 34L97 84C97 88 94.7 90 90 90L80 90L80 30Z"),
        ZutatPart(0xF2B632, 0, "M12 84L20 70L17 58L26 46L24 34L31 24L30 12L84 30L84 90L16 90C12 90 10.7 88 12 84Z"),
        ZutatPart(0xFFDB70, 0, "M12 84L20 70L17 58L26 46L24 34L31 24L30 12L74 27L70 42L75 56L69 70L72 82L12 82Z"),
        ZutatPart(0xFFF3C4, 0, "M42.8 35C42.4 36.2 40.8 36.6 39.2 36.1C37.7 35.5 36.8 34.1 37.2 33C37.6 31.8 39.2 31.4 40.8 31.9C42.3 32.5 43.2 33.9 42.8 35Z"),
        ZutatPart(0xFFF3C4, 0, "M59 43.5C59.2 44.7 58 45.9 56.4 46.2C54.8 46.5 53.3 45.7 53 44.5C52.8 43.3 54 42.1 55.6 41.8C57.2 41.5 58.7 42.3 59 43.5Z"),
        ZutatPart(0xFFF3C4, 0, "M38.9 58.8C38.6 60 37 60.6 35.4 60.1C33.8 59.7 32.8 58.4 33.1 57.2C33.4 56 35 55.4 36.6 55.9C38.2 56.3 39.2 57.6 38.9 58.8Z"),
        ZutatPart(0xFFF3C4, 0, "M57 66C57 67.2 55.7 68.2 54 68.2C52.3 68.2 51 67.2 51 66C51 64.8 52.3 63.8 54 63.8C55.7 63.8 57 64.8 57 66Z"),
        ZutatPart(0xFFF3C4, 0, "M33 74.5C32.7 75.7 31.2 76.5 29.6 76.2C28 75.9 26.8 74.7 27 73.5C27.3 72.3 28.8 71.5 30.4 71.8C32 72.1 33.2 73.3 33 74.5Z"),
        ZutatPart(0xE0A024, 3, "M44 48L52 53"),
        ZutatPart(0xE0A024, 3, "M42 74L49 70"),
        ZutatPart(0xFFDB70, 5, "M4 95C8 88 14 90 16 95"),
        ZutatPart(0xF2B632, 5, "M88 96C90 91 95 91 97 95")
    ]
    static let butterParts: [ZutatPart] = [
        ZutatPart(0xE9B21E, 0, "M15 32L69 32C71.8 32 74 34.2 74 37L74 75C74 77.8 71.8 80 69 80L15 80C12.2 80 10 77.8 10 75L10 37C10 34.2 12.2 32 15 32Z"),
        ZutatPart(0xFFE062, 0, "M15 32L65 32C67.8 32 70 34.2 70 37L70 69C70 71.8 67.8 74 65 74L15 74C12.2 74 10 71.8 10 69L10 37C10 34.2 12.2 32 15 32Z"),
        ZutatPart(0xFFF0A8, 0, "M14 32L66 32C68.2 32 70 33.8 70 36L70 37C70 39.2 68.2 41 66 41L14 41C11.8 41 10 39.2 10 37L10 36C10 33.8 11.8 32 14 32Z"),
        ZutatPart(0x8FB8DE, 0, "M52 28L58 32L64 28L70 32L76 28L82 32L88 28L92 31L92 78C92 82 90 84 86 84L52 84L56 76L51 68L56 60L51 52L56 44L51 36Z"),
        ZutatPart(0xC9DDF1, 0, "M52 28L58 32L64 28L70 32L76 28L82 32L82 78L54 78L56 76L51 68L56 60L51 52L56 44L51 36Z"),
        ZutatPart(0xE9B21E, 0, "M5.3 51.6L25.1 48.8C27.3 48.5 29.3 50 29.6 52.2L34.1 83.9C34.4 86.1 32.9 88.1 30.7 88.4L10.9 91.2C8.7 91.5 6.7 90 6.4 87.8L1.9 56.1C1.6 53.9 3.1 51.9 5.3 51.6Z"),
        ZutatPart(0xFFE97F, 0, "M5.6 51.3L21.4 49.1C23.6 48.8 25.6 50.3 25.9 52.5L29.8 80.2C30.1 82.4 28.6 84.4 26.4 84.7L10.6 86.9C8.4 87.2 6.4 85.7 6.1 83.5L2.2 55.8C1.9 53.6 3.4 51.6 5.6 51.3Z")
    ]
    static let eiParts: [ZutatPart] = [
        ZutatPart(0xCBD5E2, 0, "M50 3C70 3 87 34 87 60C87 83 71 97 50 97C29 97 13 83 13 60C13 34 30 3 50 3Z"),
        ZutatPart(0xEEF2F7, 0, "M50 11C65 11 79 37 79 60C79 78 67 89 50 89C33 89 21 78 21 60C21 37 35 11 50 11Z"),
        ZutatPart(0xFFA62B, 0, "M70 62C70 73 61 82 50 82C39 82 30 73 30 62C30 51 39 42 50 42C61 42 70 51 70 62Z")
    ]
    static let milchParts: [ZutatPart] = [
        ZutatPart(0xB9C5D5, 0, "M17 6L83 6L76 88C75 93 72 96 67 96L33 96C28 96 25 93 24 88Z"),
        ZutatPart(0xD5DDE8, 0, "M25 26L75 26L69 84C69 87 67 89 64 89L36 89C33 89 31 87 31 84Z"),
        ZutatPart(0xF3F6FA, 0, "M25 26C33 21 41 31 50 26C59 21 67 31 75 26L71 66L29 66Z")
    ]
    static let reisParts: [ZutatPart] = [
        ZutatPart(0xCDD6E2, 0, "M10 50C12 26 30 12 50 12C70 12 88 26 90 50Z"),
        ZutatPart(0xB4C0D0, 0, "M41.3 14.8C44.4 11.7 56.2 15.4 59.2 20C59.6 21.5 58.4 23 56.1 23.1C50.8 23.2 41.7 19.2 41.3 14.8Z"),
        ZutatPart(0xF3F6FA, 0, "M26 33.1C24.2 29.1 31.7 19.3 37 18.1C38.6 18.2 39.6 19.8 38.9 22.1C37.1 27 30.3 34.2 26 33.1Z"),
        ZutatPart(0xF3F6FA, 0, "M63.8 18.3C68.2 18.7 73 30.1 71.3 35.3C70.5 36.6 68.5 36.7 67 34.9C63.5 30.9 60.7 21.4 63.8 18.3Z"),
        ZutatPart(0xB4C0D0, 0, "M39.3 37.2C39.7 32.8 51.1 28 56.3 29.7C57.6 30.5 57.7 32.5 55.9 34C51.9 37.5 42.4 40.3 39.3 37.2Z"),
        ZutatPart(0xF3F6FA, 0, "M12.9 36C16.9 34.2 26.7 41.7 27.9 47C27.8 48.6 26.2 49.6 23.9 48.9C19 47.1 11.8 40.3 12.9 36Z"),
        ZutatPart(0xF3F6FA, 0, "M32.8 52.7C29.7 49.6 33.4 37.8 38 34.8C39.5 34.4 41 35.6 41.1 37.9C41.2 43.2 37.2 52.3 32.8 52.7Z"),
        ZutatPart(0xB4C0D0, 0, "M59.4 34.9C63.7 34.6 70.5 45 69.7 50.4C69.1 51.9 67.2 52.3 65.4 50.8C61.3 47.4 56.8 38.5 59.4 34.9Z"),
        ZutatPart(0xF3F6FA, 0, "M71.9 46.6C71.6 42.3 82 35.5 87.4 36.3C88.9 36.9 89.3 38.8 87.8 40.6C84.4 44.7 75.5 49.2 71.9 46.6Z"),
        ZutatPart(0x4F6BB0, 0, "M3 48L97 48C97 70 84 86 66 91L34 91C16 86 3 70 3 48Z"),
        ZutatPart(0x3E5796, 0, "M97 48C97 70 84 86 66 91L52 91C72 84 82 68 83 48Z"),
        ZutatPart(0xC9D5F5, 2.6, "M10 58L88 58"),
        ZutatPart(0xC9D5F5, 2.6, "M15 67L82 67")
    ]
    static let reisGrossParts: [ZutatPart] = [
        ZutatPart(0xCDD6E2, 0, "M10 6.8C12.8 4 23.4 7.3 26 11.4C26.4 12.7 25.3 14.1 23.2 14.2C18.5 14.2 10.4 10.7 10 6.8Z"),
        ZutatPart(0xCDD6E2, 0, "M31.1 17.4C28.3 14.6 31.6 4 35.7 1.4C37 1 38.4 2.1 38.5 4.2C38.5 8.9 35 17.1 31.1 17.4Z"),
        ZutatPart(0xCDD6E2, 0, "M43.6 15C42.6 11.2 50.7 3.6 55.6 3.4C57 3.7 57.6 5.4 56.6 7.2C54.3 11.3 47.2 16.6 43.6 15Z"),
        ZutatPart(0xB4C0D0, 0, "M63.2 1.8C67.1 2.1 71.4 12.4 69.9 17C69.2 18.2 67.4 18.3 66 16.7C63 13.1 60.4 4.6 63.2 1.8Z"),
        ZutatPart(0xCDD6E2, 0, "M74.9 13.8C74.6 9.9 83.9 3.8 88.8 4.5C90.1 5 90.4 6.7 89.1 8.4C86.1 12.1 78.1 16 74.9 13.8Z"),
        ZutatPart(0xCDD6E2, 0, "M1.4 22.8C4.2 20.1 14.8 23.3 17.4 27.5C17.8 28.8 16.7 30.2 14.6 30.3C9.9 30.3 1.7 26.7 1.4 22.8Z"),
        ZutatPart(0xCDD6E2, 0, "M22.4 33.5C19.7 30.7 22.9 20.1 27.1 17.5C28.4 17.1 29.8 18.2 29.9 20.3C29.9 25 26.3 33.2 22.4 33.5Z"),
        ZutatPart(0xB4C0D0, 0, "M35 31C34 27.2 42.1 19.7 47 19.5C48.4 19.8 49 21.4 48 23.3C45.7 27.4 38.5 32.7 35 31Z"),
        ZutatPart(0xCDD6E2, 0, "M54.6 17.9C58.5 18.2 62.8 28.4 61.3 33.1C60.6 34.3 58.8 34.3 57.4 32.8C54.3 29.2 51.8 20.6 54.6 17.9Z"),
        ZutatPart(0xCDD6E2, 0, "M66.3 29.8C66 25.9 75.3 19.9 80.2 20.6C81.4 21.1 81.8 22.8 80.5 24.5C77.5 28.1 69.5 32.1 66.3 29.8Z"),
        ZutatPart(0xCDD6E2, 0, "M81.4 27.1C82.4 23.3 93.3 20.9 97.6 23.1C98.6 24.1 98.4 25.8 96.6 26.9C92.5 29.3 83.6 30.3 81.4 27.1Z"),
        ZutatPart(0xB4C0D0, 0, "M15 49.6C12.2 46.8 15.5 36.2 19.6 33.6C21 33.2 22.3 34.2 22.4 36.3C22.4 41.1 18.9 49.2 15 49.6Z"),
        ZutatPart(0xCDD6E2, 0, "M27.5 47.1C26.5 43.3 34.7 35.8 39.6 35.6C40.9 35.9 41.6 37.5 40.6 39.3C38.2 43.5 31.1 48.8 27.5 47.1Z"),
        ZutatPart(0xCDD6E2, 0, "M47.1 33.9C51 34.3 55.4 44.5 53.9 49.2C53.1 50.4 51.4 50.4 50 48.8C46.9 45.2 44.4 36.7 47.1 33.9Z"),
        ZutatPart(0xCDD6E2, 0, "M58.8 45.9C58.5 42 67.8 36 72.7 36.6C74 37.2 74.3 38.9 73 40.5C70 44.2 62.1 48.2 58.8 45.9Z"),
        ZutatPart(0xB4C0D0, 0, "M73.9 43.2C75 39.4 85.8 36.9 90.1 39.2C91.1 40.2 90.9 41.9 89.1 43C85 45.4 76.2 46.4 73.9 43.2Z"),
        ZutatPart(0xCDD6E2, 0, "M6.4 65.7C3.6 62.9 6.9 52.3 11 49.6C12.3 49.2 13.7 50.3 13.8 52.4C13.8 57.1 10.3 65.3 6.4 65.7Z"),
        ZutatPart(0xCDD6E2, 0, "M18.9 63.2C17.9 59.4 26.1 51.8 31 51.6C32.3 51.9 32.9 53.6 32 55.4C29.6 59.6 22.5 64.8 18.9 63.2Z"),
        ZutatPart(0xCDD6E2, 0, "M38.5 50C42.4 50.4 46.7 60.6 45.3 65.3C44.5 66.4 42.7 66.5 41.3 64.9C38.3 61.3 35.7 52.8 38.5 50Z"),
        ZutatPart(0xB4C0D0, 0, "M50.2 62C49.9 58.1 59.2 52.1 64.1 52.7C65.4 53.3 65.7 55 64.4 56.6C61.4 60.3 53.4 64.2 50.2 62Z"),
        ZutatPart(0xCDD6E2, 0, "M65.3 59.3C66.3 55.5 77.2 53 81.5 55.3C82.5 56.2 82.3 58 80.5 59.1C76.4 61.5 67.6 62.5 65.3 59.3Z"),
        ZutatPart(0xCDD6E2, 0, "M83.2 52.5C86.8 50.8 95.6 57.5 96.7 62.3C96.6 63.7 95.1 64.6 93.1 64C88.7 62.4 82.2 56.3 83.2 52.5Z"),
        ZutatPart(0xCDD6E2, 0, "M11.4 79.3C10.4 75.5 18.6 67.9 23.5 67.7C24.8 68 25.5 69.7 24.5 71.5C22.2 75.6 15 80.9 11.4 79.3Z"),
        ZutatPart(0xB4C0D0, 0, "M31.1 66.1C35 66.4 39.3 76.7 37.8 81.3C37 82.5 35.3 82.6 33.9 81C30.8 77.4 28.3 68.9 31.1 66.1Z"),
        ZutatPart(0xCDD6E2, 0, "M42.8 78.1C42.4 74.2 51.8 68.1 56.6 68.8C57.9 69.3 58.3 71 57 72.7C54 76.4 46 80.3 42.8 78.1Z"),
        ZutatPart(0xCDD6E2, 0, "M57.9 75.4C58.9 71.6 69.7 69.1 74.1 71.4C75.1 72.3 74.8 74.1 73 75.2C69 77.6 60.1 78.6 57.9 75.4Z"),
        ZutatPart(0xCDD6E2, 0, "M75.8 68.6C79.3 66.9 88.2 73.6 89.2 78.4C89.1 79.8 87.6 80.7 85.7 80.1C81.2 78.5 74.7 72.3 75.8 68.6Z"),
        ZutatPart(0xB4C0D0, 0, "M2.8 95.3C1.8 91.5 10 84 14.9 83.8C16.2 84.1 16.9 85.7 15.9 87.6C13.6 91.7 6.4 97 2.8 95.3Z"),
        ZutatPart(0xCDD6E2, 0, "M22.4 82.2C26.3 82.5 30.7 92.7 29.2 97.4C28.4 98.6 26.7 98.6 25.3 97.1C22.2 93.5 19.7 84.9 22.4 82.2Z"),
        ZutatPart(0xCDD6E2, 0, "M34.2 94.1C33.8 90.2 43.2 84.2 48 84.9C49.3 85.4 49.6 87.1 48.4 88.8C45.3 92.4 37.4 96.4 34.2 94.1Z"),
        ZutatPart(0xCDD6E2, 0, "M49.2 91.4C50.3 87.6 61.1 85.2 65.4 87.4C66.5 88.4 66.2 90.1 64.4 91.2C60.3 93.6 51.5 94.6 49.2 91.4Z"),
        ZutatPart(0xB4C0D0, 0, "M67.1 84.6C70.7 83 79.6 89.7 80.6 94.5C80.5 95.9 79 96.8 77 96.1C72.6 94.6 66.1 88.4 67.1 84.6Z"),
        ZutatPart(0xCDD6E2, 0, "M88.1 81.8C91.9 82.8 94.4 93.6 92.1 98C91.2 99 89.4 98.7 88.3 97C85.9 92.9 84.9 84 88.1 81.8Z")
    ]
    static let linsenParts: [ZutatPart] = [
        ZutatPart(0xC96A3A, 0, "M36.2 19.6C38.1 24.7 34.2 30.9 27.4 33.4C20.7 35.9 13.7 33.6 11.8 28.4C9.9 23.3 13.8 17.1 20.6 14.6C27.3 12.1 34.3 14.4 36.2 19.6Z"),
        ZutatPart(0xE59364, 0, "M29 18.9C29.9 21.3 27.5 24.4 23.6 25.8C19.7 27.2 15.8 26.5 15 24.1C14.1 21.7 16.5 18.6 20.4 17.2C24.3 15.8 28.2 16.5 29 18.9Z"),
        ZutatPart(0xC96A3A, 0, "M70.6 21.4C69.1 26.7 62.3 29.5 55.4 27.7C48.5 25.8 44 20 45.4 14.6C46.9 9.3 53.7 6.5 60.6 8.3C67.5 10.2 72 16 70.6 21.4Z"),
        ZutatPart(0xE59364, 0, "M63.2 17.4C62.6 19.9 58.8 21 54.8 19.9C50.8 18.9 48.1 16 48.8 13.6C49.4 11.1 53.2 10 57.2 11.1C61.2 12.1 63.9 15 63.2 17.4Z"),
        ZutatPart(0xC96A3A, 0, "M94 48.4C90.4 52.6 83.1 52.3 77.6 47.7C72.1 43 70.5 35.9 74 31.6C77.6 27.4 84.9 27.7 90.4 32.3C95.9 37 97.5 44.1 94 48.4Z"),
        ZutatPart(0xE59364, 0, "M87.7 42.3C86.1 44.3 82.2 43.7 79 41C75.9 38.4 74.6 34.6 76.3 32.7C77.9 30.7 81.8 31.3 85 34C88.1 36.6 89.4 40.4 87.7 42.3Z"),
        ZutatPart(0xC96A3A, 0, "M56.8 45.7C57.8 51.2 52.8 56.6 45.7 57.8C38.7 59.1 32.2 55.7 31.2 50.3C30.2 44.8 35.2 39.4 42.3 38.2C49.3 36.9 55.8 40.3 56.8 45.7Z"),
        ZutatPart(0xE59364, 0, "M49.4 44.2C49.8 46.7 46.9 49.3 42.8 50C38.7 50.7 35.1 49.3 34.6 46.8C34.2 44.3 37.1 41.7 41.2 41C45.3 40.3 48.9 41.7 49.4 44.2Z"),
        ZutatPart(0xC96A3A, 0, "M27.3 66.5C24.5 71.3 17.2 72.3 11 68.7C4.8 65.1 2 58.3 4.7 53.5C7.5 48.7 14.8 47.7 21 51.3C27.2 54.9 30 61.7 27.3 66.5Z"),
        ZutatPart(0xE59364, 0, "M20.5 61.2C19.2 63.5 15.3 63.6 11.7 61.5C8.1 59.4 6.2 56 7.5 53.8C8.8 51.5 12.7 51.4 16.3 53.5C19.9 55.6 21.8 59 20.5 61.2Z"),
        ZutatPart(0xC96A3A, 0, "M81.8 62.5C84.1 67.5 80.7 74 74.2 77.1C67.7 80.1 60.6 78.5 58.2 73.5C55.9 68.5 59.3 62 65.8 58.9C72.3 55.9 79.4 57.5 81.8 62.5Z"),
        ZutatPart(0xE59364, 0, "M74.8 62.3C75.9 64.6 73.7 67.9 69.9 69.7C66.2 71.4 62.3 71 61.2 68.7C60.1 66.4 62.3 63.1 66.1 61.3C69.8 59.6 73.7 60 74.8 62.3Z"),
        ZutatPart(0xC96A3A, 0, "M52.8 84.3C51.8 89.7 45.3 93.1 38.3 91.8C31.2 90.6 26.2 85.2 27.2 79.7C28.2 74.3 34.7 70.9 41.7 72.2C48.8 73.4 53.8 78.8 52.8 84.3Z"),
        ZutatPart(0xE59364, 0, "M45.4 80.8C44.9 83.3 41.3 84.7 37.2 84C33.1 83.3 30.2 80.7 30.6 78.2C31.1 75.7 34.7 74.3 38.8 75C42.9 75.7 45.8 78.3 45.4 80.8Z"),
        ZutatPart(0xC96A3A, 0, "M99 88C99 93.5 93.2 98 86 98C78.8 98 73 93.5 73 88C73 82.5 78.8 78 86 78C93.2 78 99 82.5 99 88Z"),
        ZutatPart(0xE59364, 0, "M91.5 85.5C91.5 88 88.1 90.1 84 90.1C79.9 90.1 76.5 88 76.5 85.5C76.5 83 79.9 80.9 84 80.9C88.1 80.9 91.5 83 91.5 85.5Z")
    ]
    static let bohnenParts: [ZutatPart] = [
        ZutatPart(0x8C2F33, 0, "M11.9 32.7C7.8 21.4 17.7 13.6 28.5 13.9C34.8 13.7 36.8 7.7 44.2 10.3C51.9 13.9 52.2 26.6 43.5 31.9C32.9 37.8 16 44 11.9 32.7Z"),
        ZutatPart(0xC46064, 0, "M17.8 28.4C17 23.4 22 19.5 27.9 18.4C26.2 22.2 23.1 25.5 22.6 29.9C21.4 32.5 18.8 31.3 17.8 28.4Z"),
        ZutatPart(0x8C2F33, 0, "M54.5 24.2C61.4 14.3 73.5 17.9 79.4 27C83.1 32 89.3 30.2 91.3 37.8C92.8 46.1 82.6 53.7 73.3 49.6C62.3 44.3 47.6 34 54.5 24.2Z"),
        ZutatPart(0xC46064, 0, "M61.4 26.5C65 23 71.1 24.8 75.4 29.1C71.3 29.8 66.8 29.2 62.9 31.3C60.1 31.8 59.6 29 61.4 26.5Z"),
        ZutatPart(0x8C2F33, 0, "M8 60.5C10 48.7 22.6 46.8 31.7 52.5C37.3 55.5 42.1 51.3 47.1 57.2C52 64.2 46 75.3 35.8 75.6C23.6 75.4 5.9 72.3 8 60.5Z"),
        ZutatPart(0xC46064, 0, "M15.2 59.7C17.1 55 23.3 54.1 29 56.1C25.6 58.5 21.3 59.8 18.6 63.4C16.3 65 14.7 62.7 15.2 59.7Z"),
        ZutatPart(0x8C2F33, 0, "M51.7 87.7C45.7 77.3 54.1 67.9 64.7 66.3C70.9 65.1 71.9 58.7 79.6 60.1C87.8 62.3 90.3 74.7 82.7 81.4C73.3 89.1 57.7 98.1 51.7 87.7Z"),
        ZutatPart(0xC46064, 0, "M56.7 82.5C55.1 77.7 59.3 72.9 65 70.8C63.9 74.9 61.4 78.6 61.7 83.1C61 85.8 58.2 85.1 56.7 82.5Z")
    ]
    static let kichererbsenParts: [ZutatPart] = [
        ZutatPart(0xE3B261, 0, "M22.5 7.3C27.6 9.7 43.3 6.1 49.5 23C53.6 34.3 45.9 42.4 36.5 45.9C27.1 49.3 16 48 11.9 36.7C5.7 19.8 20.1 12.5 22.5 7.3Z"),
        ZutatPart(0xF6D693, 0, "M17.8 32.4C15 24.9 19.7 20.1 24 17.4C22.9 23.1 22.4 27.6 24.4 33.2C24.5 36.4 19.5 37.1 17.8 32.4Z"),
        ZutatPart(0xC28E3C, 3, "M23.2 9.2L28.6 24.2"),
        ZutatPart(0xE3B261, 0, "M83 12.9C84.5 18.4 97.3 28.1 88.3 43.7C82.3 54.1 71.2 53.5 62.5 48.5C53.8 43.5 47.7 34.1 53.7 23.7C62.7 8.1 77.5 14.4 83 12.9Z"),
        ZutatPart(0xF6D693, 0, "M60.7 25.5C64.7 18.6 71.4 19 76.3 20.6C71.2 23.4 67.4 25.9 64.4 31.1C62.1 33.2 58.2 29.8 60.7 25.5Z"),
        ZutatPart(0xC28E3C, 3, "M82 14.7L74 28.5"),
        ZutatPart(0xE3B261, 0, "M27.8 50.3C31.1 55 46.5 59.7 43.3 77.4C41.3 89.3 30.5 92.4 20.7 90.7C10.9 89 1.9 82.3 4 70.5C7.1 52.8 23.2 53.6 27.8 50.3Z"),
        ZutatPart(0xF6D693, 0, "M11.2 69.7C12.6 61.9 19 60 24.1 59.8C20.3 64.2 17.6 67.8 16.6 73.7C15.1 76.5 10.3 74.7 11.2 69.7Z"),
        ZutatPart(0xC28E3C, 3, "M27.5 52.3L24.7 68.1"),
        ZutatPart(0xE3B261, 0, "M55 56.9C60.5 58.4 75.3 52.1 84.3 67.7C90.3 78.1 84.2 87.5 75.5 92.5C66.8 97.5 55.7 98.1 49.7 87.7C40.7 72.1 53.5 62.4 55 56.9Z"),
        ZutatPart(0xF6D693, 0, "M54.7 82.5C50.7 75.6 54.4 70 58.3 66.6C58.2 72.4 58.4 76.9 61.4 82.1C62.1 85.2 57.2 86.8 54.7 82.5Z"),
        ZutatPart(0xC28E3C, 3, "M56 58.7L64 72.5")
    ]
    static let brueheParts: [ZutatPart] = [
        ZutatPart(0x8E9AAC, 7, "M12 46L4 46L4 58L12 58"),
        ZutatPart(0x8E9AAC, 7, "M88 46L96 46L96 58L88 58"),
        ZutatPart(0xB4C0D0, 0, "M10 34L90 34L90 80C90 90 85 95 75 95L25 95C15 95 10 90 10 80Z"),
        ZutatPart(0xCDD6E2, 0, "M10 34L80 34L80 80C80 87.3 76.3 91 69 91L25 91C15 91 10 87.3 10 80Z"),
        ZutatPart(0x8E9AAC, 0, "M10.5 28L89.5 28C92 28 94 30 94 32.5L94 32.5C94 35 92 37 89.5 37L10.5 37C8 37 6 35 6 32.5L6 32.5C6 30 8 28 10.5 28Z"),
        ZutatPart(0xF7981D, 0, "M18 50C27 45 35 55 45 50C55 45 63 55 73 50C77 48 80 48 82 49L82 77C82 83.7 78.7 87 72 87L28 87C21.3 87 18 83.7 18 77Z"),
        ZutatPart(0xE67C0C, 0, "M74 50C77 48 80 48 82 49L82 77C82 83.7 78.7 87 72 87L58 87C70 80 75 66 74 50Z"),
        ZutatPart(0xFF6A1F, 0, "M47 68C47 73 43 77 38 77C33 77 29 73 29 68C29 63 33 59 38 59C43 59 47 63 47 68Z"),
        ZutatPart(0xFFA94D, 0, "M42.4 68C42.4 70.4 40.4 72.4 38 72.4C35.6 72.4 33.6 70.4 33.6 68C33.6 65.6 35.6 63.6 38 63.6C40.4 63.6 42.4 65.6 42.4 68Z"),
        ZutatPart(0xFFC766, 0, "M62 62C62 64.2 60.2 66 58 66C55.8 66 54 64.2 54 62C54 59.8 55.8 58 58 58C60.2 58 62 59.8 62 62Z"),
        ZutatPart(0xFFC766, 0, "M30 58C30 59.7 28.7 61 27 61C25.3 61 24 59.7 24 58C24 56.3 25.3 55 27 55C28.7 55 30 56.3 30 58Z"),
        ZutatPart(0xFFC766, 0, "M59 78C59 79.7 57.7 81 56 81C54.3 81 53 79.7 53 78C53 76.3 54.3 75 56 75C57.7 75 59 76.3 59 78Z"),
        ZutatPart(0xFFC766, 0, "M70.6 72C70.6 73.4 69.4 74.6 68 74.6C66.6 74.6 65.4 73.4 65.4 72C65.4 70.6 66.6 69.4 68 69.4C69.4 69.4 70.6 70.6 70.6 72Z"),
        ZutatPart(0x2F8B46, 0, "M50 50C46 40 52 34 60 34C62 43 58 49 50 50Z"),
        ZutatPart(0x5FA646, 0, "M38 49C30 46 27 40 29 34C37 35 41 41 38 49Z"),
        ZutatPart(0xC6D1DC, 4, "M42 20C38 15 46 11 42 5"),
        ZutatPart(0xC6D1DC, 4, "M58 20C54 15 62 11 58 5")
    ]
    static let weissweinGlasParts: [ZutatPart] = [
        ZutatPart(0xB4C0D0, 0, "M49 56L51 56C52.7 56 54 57.3 54 59L54 87C54 88.7 52.7 90 51 90L49 90C47.3 90 46 88.7 46 87L46 59C46 57.3 47.3 56 49 56Z"),
        ZutatPart(0xB4C0D0, 0, "M31.5 88L68.5 88C70.4 88 72 89.6 72 91.5L72 91.5C72 93.4 70.4 95 68.5 95L31.5 95C29.6 95 28 93.4 28 91.5L28 91.5C28 89.6 29.6 88 31.5 88Z"),
        ZutatPart(0xCDD6E2, 0, "M25 5L75 5C79 40 70 63 50 63C30 63 21 40 25 5Z"),
        ZutatPart(0xCFDD62, 0, "M29 26C36 22 43 30 50 26C57 22 64 30 71 26C71 45 64 57 50 57C36 57 29 45 29 26Z"),
        ZutatPart(0xAEBF38, 0, "M71 26C71 45 64 57 50 57C60 50 63 40 62 28C66 28 69 27 71 26Z")
    ]
    static let rotweinGlasParts: [ZutatPart] = [
        ZutatPart(0xB4C0D0, 0, "M49 56L51 56C52.7 56 54 57.3 54 59L54 87C54 88.7 52.7 90 51 90L49 90C47.3 90 46 88.7 46 87L46 59C46 57.3 47.3 56 49 56Z"),
        ZutatPart(0xB4C0D0, 0, "M31.5 88L68.5 88C70.4 88 72 89.6 72 91.5L72 91.5C72 93.4 70.4 95 68.5 95L31.5 95C29.6 95 28 93.4 28 91.5L28 91.5C28 89.6 29.6 88 31.5 88Z"),
        ZutatPart(0xCDD6E2, 0, "M25 5L75 5C79 40 70 63 50 63C30 63 21 40 25 5Z"),
        ZutatPart(0xA02246, 0, "M29 26C36 22 43 30 50 26C57 22 64 30 71 26C71 45 64 57 50 57C36 57 29 45 29 26Z"),
        ZutatPart(0x7E1738, 0, "M71 26C71 45 64 57 50 57C60 50 63 40 62 28C66 28 69 27 71 26Z")
    ]
    static let oelParts: [ZutatPart] = [
        ZutatPart(0x6B7A2A, 0, "M45 2L55 2C57.2 2 59 3.8 59 6L59 11C59 13.2 57.2 15 55 15L45 15C42.8 15 41 13.2 41 11L41 6C41 3.8 42.8 2 45 2Z"),
        ZutatPart(0xCDD6E2, 0, "M43 15L57 15L57 30C57 38 74 40 74 54L74 89C74 94.3 71.3 97 66 97L34 97C28.7 97 26 94.3 26 89L26 54C26 40 43 38 43 30Z"),
        ZutatPart(0xE0C62E, 0, "M32 54L68 54L68 85C68 89 66 91 62 91L38 91C34 91 32 89 32 85Z"),
        ZutatPart(0xC3A81E, 0, "M55 54L68 54L68 85C68 89 66 91 62 91L55 91Z")
    ]
    static let sojasosseParts: [ZutatPart] = [
        ZutatPart(0xC2352A, 0, "M45 2L55 2C57.2 2 59 3.8 59 6L59 11C59 13.2 57.2 15 55 15L45 15C42.8 15 41 13.2 41 11L41 6C41 3.8 42.8 2 45 2Z"),
        ZutatPart(0xCDD6E2, 0, "M43 15L57 15L57 30C57 38 74 40 74 54L74 89C74 94.3 71.3 97 66 97L34 97C28.7 97 26 94.3 26 89L26 54C26 40 43 38 43 30Z"),
        ZutatPart(0x4A2B20, 0, "M32 54L68 54L68 85C68 89 66 91 62 91L38 91C34 91 32 89 32 85Z"),
        ZutatPart(0x33190F, 0, "M55 54L68 54L68 85C68 89 66 91 62 91L55 91Z")
    ]
    static let essigParts: [ZutatPart] = [
        ZutatPart(0x8E9AAC, 0, "M45 2L55 2C57.2 2 59 3.8 59 6L59 11C59 13.2 57.2 15 55 15L45 15C42.8 15 41 13.2 41 11L41 6C41 3.8 42.8 2 45 2Z"),
        ZutatPart(0xCDD6E2, 0, "M43 15L57 15L57 30C57 38 74 40 74 54L74 89C74 94.3 71.3 97 66 97L34 97C28.7 97 26 94.3 26 89L26 54C26 40 43 38 43 30Z"),
        ZutatPart(0xD98A5C, 0, "M32 54L68 54L68 85C68 89 66 91 62 91L38 91C34 91 32 89 32 85Z"),
        ZutatPart(0xBD6E42, 0, "M55 54L68 54L68 85C68 89 66 91 62 91L55 91Z")
    ]
    static let zuckerParts: [ZutatPart] = [
        ZutatPart(0xA9BFDA, 0, "M34 7L64 7C67.3 7 70 9.7 70 13L70 43C70 46.3 67.3 49 64 49L34 49C30.7 49 28 46.3 28 43L28 13C28 9.7 30.7 7 34 7Z"),
        ZutatPart(0xDCE6F2, 0, "M34 7L57 7C60.3 7 63 9.7 63 13L63 36C63 39.3 60.3 42 57 42L34 42C30.7 42 28 39.3 28 36L28 13C28 9.7 30.7 7 34 7Z"),
        ZutatPart(0xFFFFFF, 0, "M36 12L50 12C51.7 12 53 13.3 53 15L53 15C53 16.7 51.7 18 50 18L36 18C34.3 18 33 16.7 33 15L33 15C33 13.3 34.3 12 36 12Z"),
        ZutatPart(0xA9BFDA, 0, "M10 51L40 51C43.3 51 46 53.7 46 57L46 87C46 90.3 43.3 93 40 93L10 93C6.7 93 4 90.3 4 87L4 57C4 53.7 6.7 51 10 51Z"),
        ZutatPart(0xDCE6F2, 0, "M10 51L33 51C36.3 51 39 53.7 39 57L39 80C39 83.3 36.3 86 33 86L10 86C6.7 86 4 83.3 4 80L4 57C4 53.7 6.7 51 10 51Z"),
        ZutatPart(0xFFFFFF, 0, "M12 56L26 56C27.7 56 29 57.3 29 59L29 59C29 60.7 27.7 62 26 62L12 62C10.3 62 9 60.7 9 59L9 59C9 57.3 10.3 56 12 56Z"),
        ZutatPart(0xA9BFDA, 0, "M57 51L87 51C90.3 51 93 53.7 93 57L93 87C93 90.3 90.3 93 87 93L57 93C53.7 93 51 90.3 51 87L51 57C51 53.7 53.7 51 57 51Z"),
        ZutatPart(0xDCE6F2, 0, "M57 51L80 51C83.3 51 86 53.7 86 57L86 80C86 83.3 83.3 86 80 86L57 86C53.7 86 51 83.3 51 80L51 57C51 53.7 53.7 51 57 51Z"),
        ZutatPart(0xFFFFFF, 0, "M59 56L73 56C74.7 56 76 57.3 76 59L76 59C76 60.7 74.7 62 73 62L59 62C57.3 62 56 60.7 56 59L56 59C56 57.3 57.3 56 59 56Z")
    ]
    static let mehlParts: [ZutatPart] = [
        ZutatPart(0x9A6236, 8, "M66 44L92 8"),
        ZutatPart(0xC68B57, 3, "M69 38L90 9"),
        ZutatPart(0xDDE4ED, 0, "M3 84C20 82 30 28 50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L12 92C8 92 2 90 3 84Z"),
        ZutatPart(0xBCC8D7, 0, "M50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L60 92C70 76 62 44 50 22Z"),
        ZutatPart(0xBCC8D7, 2.6, "M22 74C30 66 34 56 40 44"),
        ZutatPart(0xBCC8D7, 2.6, "M34 80C40 72 44 64 47 54")
    ]
    static let paprikapulverParts: [ZutatPart] = [
        ZutatPart(0xE8593C, 0, "M3 84C20 82 30 28 50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L12 92C8 92 2 90 3 84Z"),
        ZutatPart(0xCB3A1E, 0, "M50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L60 92C70 76 62 44 50 22Z"),
        ZutatPart(0xFF9A7E, 0, "M43.9 48C43.9 49 43 49.9 42 49.9C41 49.9 40.1 49 40.1 48C40.1 47 41 46.1 42 46.1C43 46.1 43.9 47 43.9 48Z"),
        ZutatPart(0xFF9A7E, 0, "M35.9 66C35.9 67 35 67.9 34 67.9C33 67.9 32.1 67 32.1 66C32.1 65 33 64.1 34 64.1C35 64.1 35.9 65 35.9 66Z"),
        ZutatPart(0xFF9A7E, 0, "M49.9 74C49.9 75 49 75.9 48 75.9C47 75.9 46.1 75 46.1 74C46.1 73 47 72.1 48 72.1C49 72.1 49.9 73 49.9 74Z"),
        ZutatPart(0xFF9A7E, 0, "M26.9 80C26.9 81 26 81.9 25 81.9C24 81.9 23.1 81 23.1 80C23.1 79 24 78.1 25 78.1C26 78.1 26.9 79 26.9 80Z"),
        ZutatPart(0xFF9A7E, 0, "M53.9 58C53.9 59 53 59.9 52 59.9C51 59.9 50.1 59 50.1 58C50.1 57 51 56.1 52 56.1C53 56.1 53.9 57 53.9 58Z")
    ]
    static let kurkumaParts: [ZutatPart] = [
        ZutatPart(0xF2AE27, 0, "M3 84C20 82 30 28 50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L12 92C8 92 2 90 3 84Z"),
        ZutatPart(0xD88E10, 0, "M50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L60 92C70 76 62 44 50 22Z"),
        ZutatPart(0xFFD577, 0, "M43.9 48C43.9 49 43 49.9 42 49.9C41 49.9 40.1 49 40.1 48C40.1 47 41 46.1 42 46.1C43 46.1 43.9 47 43.9 48Z"),
        ZutatPart(0xFFD577, 0, "M35.9 66C35.9 67 35 67.9 34 67.9C33 67.9 32.1 67 32.1 66C32.1 65 33 64.1 34 64.1C35 64.1 35.9 65 35.9 66Z"),
        ZutatPart(0xFFD577, 0, "M49.9 74C49.9 75 49 75.9 48 75.9C47 75.9 46.1 75 46.1 74C46.1 73 47 72.1 48 72.1C49 72.1 49.9 73 49.9 74Z"),
        ZutatPart(0xFFD577, 0, "M26.9 80C26.9 81 26 81.9 25 81.9C24 81.9 23.1 81 23.1 80C23.1 79 24 78.1 25 78.1C26 78.1 26.9 79 26.9 80Z"),
        ZutatPart(0xFFD577, 0, "M53.9 58C53.9 59 53 59.9 52 59.9C51 59.9 50.1 59 50.1 58C50.1 57 51 56.1 52 56.1C53 56.1 53.9 57 53.9 58Z")
    ]
    static let gewuerzParts: [ZutatPart] = [
        ZutatPart(0xC98A4B, 0, "M3 84C20 82 30 28 50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L12 92C8 92 2 90 3 84Z"),
        ZutatPart(0xA86C32, 0, "M50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92L60 92C70 76 62 44 50 22Z"),
        ZutatPart(0xE9B67E, 0, "M43.9 48C43.9 49 43 49.9 42 49.9C41 49.9 40.1 49 40.1 48C40.1 47 41 46.1 42 46.1C43 46.1 43.9 47 43.9 48Z"),
        ZutatPart(0xE9B67E, 0, "M35.9 66C35.9 67 35 67.9 34 67.9C33 67.9 32.1 67 32.1 66C32.1 65 33 64.1 34 64.1C35 64.1 35.9 65 35.9 66Z"),
        ZutatPart(0xE9B67E, 0, "M49.9 74C49.9 75 49 75.9 48 75.9C47 75.9 46.1 75 46.1 74C46.1 73 47 72.1 48 72.1C49 72.1 49.9 73 49.9 74Z"),
        ZutatPart(0xE9B67E, 0, "M26.9 80C26.9 81 26 81.9 25 81.9C24 81.9 23.1 81 23.1 80C23.1 79 24 78.1 25 78.1C26 78.1 26.9 79 26.9 80Z"),
        ZutatPart(0xE9B67E, 0, "M53.9 58C53.9 59 53 59.9 52 59.9C51 59.9 50.1 59 50.1 58C50.1 57 51 56.1 52 56.1C53 56.1 53.9 57 53.9 58Z")
    ]
    static let zimtParts: [ZutatPart] = [
        ZutatPart(0xA85A34, 0, "M5.3 56.5L70 9.5C74 6.6 79.7 7.5 82.6 11.5L83.8 13.1C86.7 17.1 85.8 22.8 81.8 25.7L17.1 72.7C13 75.6 7.4 74.7 4.5 70.7L3.3 69.1C0.4 65.1 1.3 59.4 5.3 56.5Z"),
        ZutatPart(0xE3A57C, 0, "M82.8 12.6C85.8 16.8 85.6 22.2 82.2 24.6C78.9 27 73.7 25.6 70.6 21.4C67.6 17.2 67.8 11.8 71.2 9.4C74.5 7 79.7 8.4 82.8 12.6Z"),
        ZutatPart(0x7E3F22, 2.8, "M73.2 12.1C78.4 10.8 83.1 17.3 79.6 21C75.8 22.6 72.9 18.5 76.1 16.2"),
        ZutatPart(0x7E3F22, 2.6, "M11 61L51.5 31.6"),
        ZutatPart(0x7E3F22, 2.6, "M27.5 56.5L64.7 29.4"),
        ZutatPart(0xC1764D, 0, "M18.2 74.3L82.9 27.3C87 24.4 92.6 25.3 95.5 29.3L96.7 30.9C99.6 34.9 98.7 40.6 94.7 43.5L30 90.5C26 93.4 20.3 92.5 17.4 88.5L16.2 86.9C13.3 82.9 14.2 77.2 18.2 74.3Z"),
        ZutatPart(0xE3A57C, 0, "M95.7 30.4C98.8 34.6 98.5 40 95.2 42.4C91.8 44.8 86.6 43.4 83.6 39.2C80.5 35 80.8 29.6 84.1 27.2C87.5 24.8 92.7 26.2 95.7 30.4Z"),
        ZutatPart(0x8F4A2A, 2.8, "M86.1 29.9C91.3 28.6 96 35.1 92.6 38.8C88.8 40.4 85.8 36.3 89 34"),
        ZutatPart(0x8F4A2A, 2.6, "M24 78.8L64.4 49.4"),
        ZutatPart(0x8F4A2A, 2.6, "M40.4 74.3L77.6 47.2")
    ]
    static let backpulverParts: [ZutatPart] = [
        ZutatPart(0x8FB8DE, 0, "M19 10L25 5L31 10L37 5L43 10L50 5L57 10L63 5L69 10L75 5L81 10L81 90L75 95L69 90L63 95L57 90L50 95L43 90L37 95L31 90L25 95L19 90Z"),
        ZutatPart(0x6E9FCD, 0, "M19 20L81 20C81 20 81 20 81 20L81 25C81 25 81 25 81 25L19 25C19 25 19 25 19 25L19 20C19 20 19 20 19 20Z"),
        ZutatPart(0xFFFFFF, 0, "M69 58C69 68.5 60.5 77 50 77C39.5 77 31 68.5 31 58C31 47.5 39.5 39 50 39C60.5 39 69 47.5 69 58Z"),
        ZutatPart(0x8FB8DE, 0, "M37 64C43 63 45 52 50 50C55 52 57 63 63 64C64 67 61 68 59 68L41 68C39 68 36 67 37 64Z")
    ]
    static let kreuzkuemmelParts: [ZutatPart] = [
        ZutatPart(0xC98232, 0, "M11 14.5C19.7 11.4 33.6 19.4 37 29.5C26.6 31.6 12.7 23.6 11 14.5Z"),
        ZutatPart(0x8E5718, 2.2, "M16.2 17.5L31.8 26.5"),
        ZutatPart(0xC98232, 0, "M46.5 25.6C46.6 16.4 58.9 6.1 69.5 6.4C67.9 16.9 55.6 27.1 46.5 25.6Z"),
        ZutatPart(0x8E5718, 2.2, "M51.1 21.8L64.9 10.2"),
        ZutatPart(0xC98232, 0, "M76.5 23C85.6 24.7 93.6 38.6 91.5 49C81.4 45.6 73.4 31.7 76.5 23Z"),
        ZutatPart(0x8E5718, 2.2, "M79.5 28.2L88.5 43.8"),
        ZutatPart(0xC98232, 0, "M31.2 43.4C38.4 37.5 54.1 40.3 60.8 48.6C51.7 54.1 35.9 51.3 31.2 43.4Z"),
        ZutatPart(0x8E5718, 2.2, "M37.1 44.4L54.9 47.6"),
        ZutatPart(0xC98232, 0, "M8.5 69C5.4 60.3 13.4 46.4 23.5 43C25.6 53.4 17.6 67.3 8.5 69Z"),
        ZutatPart(0x8E5718, 2.2, "M11.5 63.8L20.5 48.2"),
        ZutatPart(0xC98232, 0, "M57.9 67.1C61.1 58.5 76.2 53 86.1 56.9C81 66.2 65.9 71.7 57.9 67.1Z"),
        ZutatPart(0x8E5718, 2.2, "M63.5 65.1L80.5 58.9"),
        ZutatPart(0xC98232, 0, "M30.4 68.5C39.6 68.6 49.9 80.9 49.6 91.5C39.1 89.9 28.9 77.6 30.4 68.5Z"),
        ZutatPart(0x8E5718, 2.2, "M34.2 73.1L45.8 86.9"),
        ZutatPart(0xC98232, 0, "M69.9 80.9C77.9 76.3 93 81.8 98.1 91.1C88.2 95 73.1 89.5 69.9 80.9Z"),
        ZutatPart(0x8E5718, 2.2, "M75.5 82.9L92.5 89.1")
    ]
    static let salzParts: [ZutatPart] = [
        ZutatPart(0xB4C0D0, 0, "M17.5 13.4L32.2 17.3C34 17.8 35.1 19.7 34.6 21.5L30.7 36.2C30.2 38 28.3 39.1 26.5 38.6L11.8 34.7C10 34.2 8.9 32.3 9.4 30.5L13.3 15.8C13.8 14 15.7 12.9 17.5 13.4Z"),
        ZutatPart(0xDDE4ED, 0, "M17.6 15L24.7 16.9C25.9 17.2 26.7 18.5 26.3 19.8L24.5 26.9C24.1 28.1 22.8 28.9 21.5 28.6L14.5 26.7C13.2 26.3 12.4 25 12.8 23.7L14.7 16.7C15 15.4 16.3 14.6 17.6 15Z"),
        ZutatPart(0xB4C0D0, 0, "M47.7 11.5L58.2 7.6C59.9 7 61.9 7.9 62.5 9.7L66.4 20.2C67 21.9 66.1 23.9 64.3 24.5L53.8 28.4C52.1 29 50.1 28.1 49.5 26.3L45.6 15.8C45 14.1 45.9 12.1 47.7 11.5Z"),
        ZutatPart(0xDDE4ED, 0, "M48.6 12.7L53.4 11C54.7 10.5 56.1 11.1 56.5 12.4L58.3 17.2C58.7 18.4 58.1 19.8 56.8 20.3L52 22C50.8 22.5 49.4 21.8 49 20.6L47.2 15.8C46.8 14.5 47.4 13.1 48.6 12.7Z"),
        ZutatPart(0xB4C0D0, 0, "M79.1 29.4L91.4 36.5C93 37.4 93.6 39.5 92.6 41.1L85.5 53.4C84.6 55 82.5 55.6 80.9 54.6L68.6 47.5C67 46.6 66.4 44.5 67.4 42.9L74.5 30.6C75.4 29 77.5 28.4 79.1 29.4Z"),
        ZutatPart(0xDDE4ED, 0, "M78.8 30.9L84.6 34.3C85.8 34.9 86.2 36.4 85.5 37.6L82.1 43.4C81.5 44.6 80 44.9 78.9 44.3L73 40.9C71.9 40.2 71.5 38.8 72.1 37.6L75.5 31.8C76.2 30.6 77.6 30.2 78.8 30.9Z"),
        ZutatPart(0xB4C0D0, 0, "M37.6 38.7L54.6 41.7C56.4 42 57.6 43.8 57.3 45.6L54.3 62.6C54 64.4 52.2 65.6 50.4 65.3L33.4 62.3C31.6 62 30.4 60.2 30.7 58.4L33.7 41.4C34 39.6 35.8 38.4 37.6 38.7Z"),
        ZutatPart(0xDDE4ED, 0, "M37.8 40.3L46.1 41.7C47.4 41.9 48.3 43.2 48.1 44.5L46.6 52.8C46.4 54.1 45.1 54.9 43.8 54.7L35.6 53.3C34.2 53 33.4 51.8 33.6 50.5L35.1 42.2C35.3 40.9 36.5 40 37.8 40.3Z"),
        ZutatPart(0xB4C0D0, 0, "M9.1 68.2L19.3 63.5C21 62.7 23 63.4 23.8 65.1L28.5 75.3C29.3 77 28.6 79 26.9 79.8L16.7 84.5C15 85.3 13 84.6 12.2 82.9L7.5 72.7C6.7 71 7.4 69 9.1 68.2Z"),
        ZutatPart(0xDDE4ED, 0, "M10.2 69.4L14.8 67.2C16 66.6 17.5 67.2 18 68.4L20.2 73C20.7 74.2 20.2 75.6 19 76.2L14.4 78.3C13.2 78.9 11.8 78.4 11.2 77.2L9 72.5C8.5 71.3 9 69.9 10.2 69.4Z"),
        ZutatPart(0xB4C0D0, 0, "M62.6 65.1L76.9 70.3C78.7 70.9 79.6 72.9 78.9 74.6L73.7 88.9C73.1 90.7 71.1 91.6 69.4 90.9L55.1 85.7C53.3 85.1 52.4 83.1 53.1 81.4L58.3 67.1C58.9 65.3 60.9 64.4 62.6 65.1Z"),
        ZutatPart(0xDDE4ED, 0, "M62.6 66.6L69.4 69.1C70.7 69.6 71.3 71 70.9 72.2L68.4 79.1C67.9 80.3 66.5 81 65.3 80.5L58.4 78C57.2 77.6 56.6 76.2 57 74.9L59.5 68.1C60 66.8 61.3 66.2 62.6 66.6Z")
    ]
    static let pfefferParts: [ZutatPart] = [
        ZutatPart(0x555B6A, 0, "M40 26C40 33.7 33.7 40 26 40C18.3 40 12 33.7 12 26C12 18.3 18.3 12 26 12C33.7 12 40 18.3 40 26Z"),
        ZutatPart(0x8E94A3, 2.2, "M19 24.6C23.2 17.6 28.8 24.6 32.3 19.7"),
        ZutatPart(0x8E94A3, 2.2, "M21.1 33C26 27.4 28.8 34.4 33 28.8"),
        ZutatPart(0x555B6A, 0, "M74 20C74 26.6 68.6 32 62 32C55.4 32 50 26.6 50 20C50 13.4 55.4 8 62 8C68.6 8 74 13.4 74 20Z"),
        ZutatPart(0x8E94A3, 2.2, "M56 18.8C59.6 12.8 64.4 18.8 67.4 14.6"),
        ZutatPart(0x8E94A3, 2.2, "M57.8 26C62 21.2 64.4 27.2 68 22.4"),
        ZutatPart(0x555B6A, 0, "M96 50C96 57.7 89.7 64 82 64C74.3 64 68 57.7 68 50C68 42.3 74.3 36 82 36C89.7 36 96 42.3 96 50Z"),
        ZutatPart(0x8E94A3, 2.2, "M75 48.6C79.2 41.6 84.8 48.6 88.3 43.7"),
        ZutatPart(0x8E94A3, 2.2, "M77.1 57C82 51.4 84.8 58.4 89 52.8"),
        ZutatPart(0x555B6A, 0, "M63 54C63 62.3 56.3 69 48 69C39.7 69 33 62.3 33 54C33 45.7 39.7 39 48 39C56.3 39 63 45.7 63 54Z"),
        ZutatPart(0x8E94A3, 2.2, "M40.5 52.5C45 45 51 52.5 54.8 47.2"),
        ZutatPart(0x8E94A3, 2.2, "M42.8 61.5C48 55.5 51 63 55.5 57"),
        ZutatPart(0x555B6A, 0, "M30 70C30 76.6 24.6 82 18 82C11.4 82 6 76.6 6 70C6 63.4 11.4 58 18 58C24.6 58 30 63.4 30 70Z"),
        ZutatPart(0x8E94A3, 2.2, "M12 68.8C15.6 62.8 20.4 68.8 23.4 64.6"),
        ZutatPart(0x8E94A3, 2.2, "M13.8 76C18 71.2 20.4 77.2 24 72.4"),
        ZutatPart(0x555B6A, 0, "M77 84C77 91.2 71.2 97 64 97C56.8 97 51 91.2 51 84C51 76.8 56.8 71 64 71C71.2 71 77 76.8 77 84Z"),
        ZutatPart(0x8E94A3, 2.2, "M57.5 82.7C61.4 76.2 66.6 82.7 69.8 78.2"),
        ZutatPart(0x8E94A3, 2.2, "M59.5 90.5C64 85.3 66.6 91.8 70.5 86.6")
    ]
    static let spaghettiParts: [ZutatPart] = [
        ZutatPart(0xFFDD80, 4.2, "M65.3 3.1C52.8 30.6 32.2 54.4 3.1 65.3"),
        ZutatPart(0xF4C44F, 4.2, "M71.6 9.4C56.1 33.9 34.9 57.1 9.4 71.6"),
        ZutatPart(0xFFDD80, 4.2, "M77.9 15.8C59.4 37.2 37.6 59.8 15.8 77.9"),
        ZutatPart(0xF4C44F, 4.2, "M84.2 22.1C62.8 40.6 40.2 62.4 22.1 84.2"),
        ZutatPart(0xFFDD80, 4.2, "M90.6 28.4C66.1 43.9 42.9 65.1 28.4 90.6"),
        ZutatPart(0xF4C44F, 4.2, "M96.9 34.7C69.4 47.2 45.6 67.8 34.7 96.9"),
        ZutatPart(0xD5513B, 0, "M47.2 41.7L58.3 52.8C59.5 54 59.5 56 58.3 57.2L57.2 58.3C56 59.5 54 59.5 52.8 58.3L41.7 47.2C40.5 46 40.5 44 41.7 42.8L42.8 41.7C44 40.5 46 40.5 47.2 41.7Z")
    ]
    static let nudelnParts: [ZutatPart] = [
        ZutatPart(0xFFD76B, 0, "M50 40C40 30 26 24 14 22L18 28L10 32L16 38L8 43L15 49L8 55L16 61L10 67L18 71L14 78C26 75 40 69 50 60C60 69 74 75 86 78L82 71L90 67L84 61L92 55L85 49L92 43L84 38L90 32L82 28L86 22C74 24 60 30 50 40Z"),
        ZutatPart(0xE8AE32, 0, "M50 38C56 38 60 44 60 50C60 56 56 62 50 62C44 62 40 56 40 50C40 44 44 38 50 38Z"),
        ZutatPart(0xE8AE32, 3, "M38 45C32 40 27 37 22 35"),
        ZutatPart(0xE8AE32, 3, "M38 56C32 60 27 63 22 65"),
        ZutatPart(0xE8AE32, 3, "M62 45C68 40 73 37 78 35"),
        ZutatPart(0xE8AE32, 3, "M62 56C68 60 73 63 78 65")
    ]
    static let brotParts: [ZutatPart] = [
        ZutatPart(0xC07F3E, 0, "M50 9C74 9 95 16 95 33C95 41 90 46 86 48L86 84C86 90 83 93 77 93L23 93C17 93 14 90 14 84L14 48C10 46 5 41 5 33C5 16 26 9 50 9Z"),
        ZutatPart(0xFBE3B4, 0, "M50 15.3C70.4 15.3 88.2 21.2 88.2 35.7C88.2 42.5 84 46.8 80.6 48.5L80.6 79C80.6 84.2 78 86.7 73 86.7L27.1 86.7C21.9 86.7 19.4 84.2 19.4 79L19.4 48.5C16 46.8 11.8 42.5 11.8 35.7C11.8 21.2 29.6 15.3 50 15.3Z"),
        ZutatPart(0xE9C481, 0, "M40.7 32.3C41.3 33.8 39.6 35.9 37 36.8C34.4 37.8 31.9 37.3 31.3 35.7C30.7 34.2 32.4 32.1 35 31.2C37.6 30.2 40.1 30.7 40.7 32.3Z"),
        ZutatPart(0xE9C481, 0, "M63.9 30.7C63.7 32 61.8 32.7 59.6 32.4C57.4 32 55.8 30.6 56.1 29.3C56.3 28 58.2 27.3 60.4 27.6C62.6 28 64.2 29.4 63.9 30.7Z"),
        ZutatPart(0xE9C481, 0, "M71.5 55C70.5 56.2 68 55.9 66.1 54.3C64.1 52.7 63.4 50.3 64.5 49C65.5 47.8 68 48.1 69.9 49.7C71.9 51.3 72.6 53.7 71.5 55Z"),
        ZutatPart(0xE9C481, 0, "M46 60C46 61.4 44.2 62.6 42 62.6C39.8 62.6 38 61.4 38 60C38 58.6 39.8 57.4 42 57.4C44.2 57.4 46 58.6 46 60Z"),
        ZutatPart(0xE9C481, 0, "M62.7 74.3C63.3 75.8 61.6 77.9 59 78.8C56.4 79.8 53.9 79.3 53.3 77.7C52.7 76.2 54.4 74.1 57 73.2C59.6 72.2 62.1 72.7 62.7 74.3Z"),
        ZutatPart(0xE9C481, 0, "M34.8 77C34.4 78.1 32.9 78.4 31.3 77.9C29.8 77.3 28.8 76 29.2 75C29.6 73.9 31.1 73.6 32.7 74.1C34.2 74.7 35.2 76 34.8 77Z")
    ]
    static let nussParts: [ZutatPart] = [
        ZutatPart(0xB87B42, 0, "M50 4C78 4 95 26 95 52C95 78 76 96 50 96C24 96 5 78 5 52C5 26 22 4 50 4Z"),
        ZutatPart(0x7F4F26, 0, "M50 14C72 14 85 31 85 52C85 73 70 87 50 87C30 87 15 73 15 52C15 31 28 14 50 14Z"),
        ZutatPart(0xEBC58C, 0, "M47 22C42 16 32 22 32 29C24 31 21 40 25 45C19 50 20 60 26 63C25 72 34 78 40 75C43 80 47 79 47 74Z"),
        ZutatPart(0xEBC58C, 0, "M53 22C58 16 68 22 68 29C76 31 79 40 75 45C81 50 80 60 74 63C75 72 66 78 60 75C57 80 53 79 53 74Z"),
        ZutatPart(0xC4935A, 3, "M34 38C38 36 40 40 38 44"),
        ZutatPart(0xC4935A, 3, "M32 58C36 55 40 58 39 63"),
        ZutatPart(0xC4935A, 3, "M66 38C62 36 60 40 62 44"),
        ZutatPart(0xC4935A, 3, "M68 58C64 55 60 58 61 63")
    ]
    static let mandelParts: [ZutatPart] = [
        ZutatPart(0xB9743A, 0, "M18.2 10.9C38.5 17.2 51.3 31.2 54.1 47.5C57.1 61.5 52.3 68 45 71.2C37.7 74.5 29.7 73.7 21.3 62.1C11.1 49.1 9.2 30.2 18.2 10.9Z"),
        ZutatPart(0x8D5526, 2.6, "M23.9 23.7L40.9 62.1"),
        ZutatPart(0x8D5526, 2.6, "M21.4 37.9C23.7 47.9 27.8 54.8 32.9 61.3"),
        ZutatPart(0x8D5526, 2.6, "M36.1 31.4C41.9 39.8 44.3 47.5 45.7 55.6"),
        ZutatPart(0xCC894C, 0, "M82 30C89.5 49.9 86.4 68.6 75.3 80.8C66.1 91.8 58 92 51 88.3C43.9 84.5 39.6 77.7 43.5 63.9C47.5 47.9 61.3 34.8 82 30Z"),
        ZutatPart(0x9C6230, 2.6, "M75.4 42.3L55.7 79.4"),
        ZutatPart(0x9C6230, 2.6, "M62.7 49.2C56.2 57.1 53.4 64.6 51.4 72.6"),
        ZutatPart(0x9C6230, 2.6, "M76.8 56.7C73.9 66.5 69.3 73.1 63.7 79.2")
    ]
    static let schokoladeParts: [ZutatPart] = [
        ZutatPart(0x5A3322, 0, "M6.4 23.8C5.4 19.9 6.8 17.5 10.7 16.5L53.4 5.9L61.7 14.1L68.9 10.2L73.3 19.5L82 21.4L95.1 73.8C96.1 77.7 94.6 80.1 90.7 81.1L30.6 96.1C26.7 97 24.3 95.6 23.3 91.7Z"),
        ZutatPart(0x7B4A33, 0, "M14.6 21.7L27.2 18.6C28.6 18.2 29.9 19.1 30.3 20.4L33.9 35C34.2 36.3 33.4 37.6 32.1 38L19.4 41.1C18.1 41.5 16.7 40.6 16.4 39.3L12.8 24.8C12.5 23.4 13.3 22.1 14.6 21.7Z"),
        ZutatPart(0x96624A, 0, "M16.8 23.8L26.3 21.4C27.1 21.2 28 21.7 28.2 22.6L28.3 22.7C28.5 23.6 28 24.5 27.1 24.7L17.6 27.1C16.7 27.3 15.9 26.8 15.6 25.9L15.6 25.7C15.4 24.8 15.9 24 16.8 23.8Z"),
        ZutatPart(0x7B4A33, 0, "M20.7 46L33.3 42.8C34.6 42.5 36 43.3 36.3 44.7L39.9 59.2C40.3 60.5 39.4 61.9 38.1 62.2L25.5 65.4C24.2 65.7 22.8 64.9 22.5 63.6L18.8 49C18.5 47.7 19.3 46.3 20.7 46Z"),
        ZutatPart(0x96624A, 0, "M22.8 48L32.3 45.6C33.2 45.4 34 46 34.3 46.8L34.3 47C34.5 47.9 34 48.7 33.1 48.9L23.6 51.3C22.8 51.5 21.9 51 21.7 50.2L21.6 50C21.4 49.1 22 48.2 22.8 48Z"),
        ZutatPart(0x7B4A33, 0, "M26.7 70.2L39.3 67.1C40.7 66.8 42 67.6 42.3 68.9L46 83.5C46.3 84.8 45.5 86.2 44.2 86.5L31.5 89.6C30.2 90 28.8 89.2 28.5 87.8L24.9 73.3C24.5 71.9 25.4 70.6 26.7 70.2Z"),
        ZutatPart(0x96624A, 0, "M28.9 72.3L38.4 69.9C39.2 69.7 40.1 70.2 40.3 71.1L40.4 71.3C40.6 72.1 40 73 39.2 73.2L29.7 75.6C28.8 75.8 28 75.3 27.7 74.4L27.7 74.2C27.5 73.4 28 72.5 28.9 72.3Z"),
        ZutatPart(0x7B4A33, 0, "M36.9 16.2L49.5 13C50.9 12.7 52.2 13.5 52.6 14.8L56.2 29.4C56.5 30.7 55.7 32.1 54.4 32.4L41.8 35.6C40.4 35.9 39.1 35.1 38.7 33.7L35.1 19.2C34.8 17.8 35.6 16.5 36.9 16.2Z"),
        ZutatPart(0x96624A, 0, "M39.1 18.2L48.6 15.8C49.4 15.6 50.3 16.1 50.5 17L50.6 17.2C50.8 18 50.3 18.9 49.4 19.1L39.9 21.5C39 21.7 38.2 21.2 38 20.3L37.9 20.1C37.7 19.3 38.2 18.4 39.1 18.2Z"),
        ZutatPart(0x7B4A33, 0, "M43 40.4L55.6 37.3C56.9 36.9 58.3 37.8 58.6 39.1L62.2 53.6C62.6 55 61.8 56.3 60.4 56.7L47.8 59.8C46.5 60.2 45.1 59.3 44.8 58L41.2 43.4C40.8 42.1 41.6 40.7 43 40.4Z"),
        ZutatPart(0x96624A, 0, "M45.1 42.5L54.6 40.1C55.5 39.9 56.4 40.4 56.6 41.2L56.6 41.4C56.8 42.3 56.3 43.2 55.5 43.4L46 45.8C45.1 46 44.2 45.4 44 44.6L44 44.4C43.8 43.5 44.3 42.7 45.1 42.5Z"),
        ZutatPart(0x7B4A33, 0, "M49 64.7L61.6 61.5C63 61.2 64.3 62 64.7 63.3L68.3 77.9C68.6 79.2 67.8 80.6 66.5 80.9L53.9 84.1C52.5 84.4 51.2 83.6 50.8 82.3L47.2 67.7C46.9 66.4 47.7 65 49 64.7Z"),
        ZutatPart(0x96624A, 0, "M51.2 66.7L60.7 64.3C61.5 64.1 62.4 64.6 62.6 65.5L62.7 65.7C62.9 66.6 62.4 67.4 61.5 67.6L52 70C51.1 70.2 50.3 69.7 50.1 68.8L50 68.7C49.8 67.8 50.3 66.9 51.2 66.7Z"),
        ZutatPart(0x7B4A33, 0, "M65.3 34.9L77.9 31.7C79.2 31.4 80.6 32.2 80.9 33.5L84.6 48.1C84.9 49.4 84.1 50.8 82.7 51.1L70.1 54.3C68.8 54.6 67.4 53.8 67.1 52.4L63.5 37.9C63.1 36.5 63.9 35.2 65.3 34.9Z"),
        ZutatPart(0x96624A, 0, "M67.4 36.9L77 34.5C77.8 34.3 78.7 34.8 78.9 35.7L78.9 35.9C79.2 36.7 78.6 37.6 77.8 37.8L68.3 40.2C67.4 40.4 66.5 39.9 66.3 39L66.3 38.8C66.1 38 66.6 37.1 67.4 36.9Z"),
        ZutatPart(0x7B4A33, 0, "M71.3 59.1L84 56C85.3 55.6 86.6 56.4 87 57.8L90.6 72.3C90.9 73.7 90.1 75 88.8 75.4L76.2 78.5C74.8 78.8 73.5 78 73.1 76.7L69.5 62.1C69.2 60.8 70 59.4 71.3 59.1Z"),
        ZutatPart(0x96624A, 0, "M73.5 61.1L83 58.8C83.9 58.6 84.7 59.1 84.9 59.9L85 60.1C85.2 61 84.7 61.9 83.8 62.1L74.3 64.4C73.5 64.7 72.6 64.1 72.4 63.3L72.3 63.1C72.1 62.2 72.6 61.4 73.5 61.1Z")
    ]
    static let honigParts: [ZutatPart] = [
        ZutatPart(0x8E9AAC, 0, "M29 6L71 6C73.8 6 76 8.2 76 11L76 16C76 18.8 73.8 21 71 21L29 21C26.2 21 24 18.8 24 16L24 11C24 8.2 26.2 6 29 6Z"),
        ZutatPart(0xCDD6E2, 0, "M28 21L72 21C82 25 86 32 86 42L86 82C86 90 81 95 73 95L27 95C19 95 14 90 14 82L14 42C14 32 18 25 28 21Z"),
        ZutatPart(0xF6A623, 0, "M21 42C32 36 42 48 52 42C62 36 70 46 79 42L79 80C79 85 76 88 71 88L29 88C24 88 21 85 21 80Z"),
        ZutatPart(0xD98512, 0, "M66 43C71 44 75 44 79 42L79 80C79 85 76 88 71 88L60 88C68 78 68 58 66 43Z")
    ]
    static let senfParts: [ZutatPart] = [
        ZutatPart(0xC2352A, 0, "M29 6L71 6C73.8 6 76 8.2 76 11L76 16C76 18.8 73.8 21 71 21L29 21C26.2 21 24 18.8 24 16L24 11C24 8.2 26.2 6 29 6Z"),
        ZutatPart(0xCDD6E2, 0, "M28 21L72 21C82 25 86 32 86 42L86 82C86 90 81 95 73 95L27 95C19 95 14 90 14 82L14 42C14 32 18 25 28 21Z"),
        ZutatPart(0xE3B91F, 0, "M21 42C32 36 42 48 52 42C62 36 70 46 79 42L79 80C79 85 76 88 71 88L29 88C24 88 21 85 21 80Z"),
        ZutatPart(0xC49A0C, 0, "M66 43C71 44 75 44 79 42L79 80C79 85 76 88 71 88L60 88C68 78 68 58 66 43Z")
    ]
    static let doseParts: [ZutatPart] = [
        ZutatPart(0x8E9AAC, 0, "M21 6L79 6C82.9 6 86 9.1 86 13L86 89C86 92.9 82.9 96 79 96L21 96C17.1 96 14 92.9 14 89L14 13C14 9.1 17.1 6 21 6Z"),
        ZutatPart(0xCDD6E2, 0, "M21 6L69 6C72.9 6 76 9.1 76 13L76 89C76 92.9 72.9 96 69 96L21 96C17.1 96 14 92.9 14 89L14 13C14 9.1 17.1 6 21 6Z"),
        ZutatPart(0xB4C0D0, 0, "M15 6L85 6C87.2 6 89 7.8 89 10L89 11C89 13.2 87.2 15 85 15L15 15C12.8 15 11 13.2 11 11L11 10C11 7.8 12.8 6 15 6Z"),
        ZutatPart(0xB4C0D0, 0, "M15 88L85 88C87.2 88 89 89.8 89 92L89 93C89 95.2 87.2 97 85 97L15 97C12.8 97 11 95.2 11 93L11 92C11 89.8 12.8 88 15 88Z"),
        ZutatPart(0x3E7FC1, 0, "M14 24L86 24C86 24 86 24 86 24L86 78C86 78 86 78 86 78L14 78C14 78 14 78 14 78L14 24C14 24 14 24 14 24Z"),
        ZutatPart(0x5B9BDB, 0, "M14 24L76 24C76 24 76 24 76 24L76 78C76 78 76 78 76 78L14 78C14 78 14 78 14 78L14 24C14 24 14 24 14 24Z"),
        ZutatPart(0xFFFFFF, 0, "M29 38L61 38C63.2 38 65 39.8 65 42L65 42C65 44.2 63.2 46 61 46L29 46C26.8 46 25 44.2 25 42L25 42C25 39.8 26.8 38 29 38Z"),
        ZutatPart(0xBFD9F2, 0, "M28 54L48 54C49.7 54 51 55.3 51 57L51 57C51 58.7 49.7 60 48 60L28 60C26.3 60 25 58.7 25 57L25 57C25 55.3 26.3 54 28 54Z")
    ]
    static let wasserParts: [ZutatPart] = [
        ZutatPart(0xB9C5D5, 0, "M17 6L83 6L76 88C75 93 72 96 67 96L33 96C28 96 25 93 24 88Z"),
        ZutatPart(0xA9D0E8, 0, "M25 26L75 26L69 84C69 87 67 89 64 89L36 89C33 89 31 87 31 84Z"),
        ZutatPart(0xCFE6F4, 0, "M25 26C33 21 41 31 50 26C59 21 67 31 75 26L71 66L29 66Z")
    ]
    static let fleischParts: [ZutatPart] = [
        ZutatPart(0xF9C9BD, 0, "M30 10C52 2 84 8 93 32C100 54 84 72 68 78C54 84 52 96 34 94C14 92 4 72 6 50C8 32 14 16 30 10Z"),
        ZutatPart(0xD4483F, 0, "M33 18C52 11 78 16 85 36C90 53 77 64 64 69C50 74 48 87 35 86C20 84 13 69 14 51C15 36 21 23 33 18Z"),
        ZutatPart(0xF9D9CF, 0, "M45.5 38C45.5 42.7 41.2 46.5 36 46.5C30.8 46.5 26.5 42.7 26.5 38C26.5 33.3 30.8 29.5 36 29.5C41.2 29.5 45.5 33.3 45.5 38Z"),
        ZutatPart(0xC9A58C, 0, "M40.5 38C40.5 40.2 38.5 42 36 42C33.5 42 31.5 40.2 31.5 38C31.5 35.8 33.5 34 36 34C38.5 34 40.5 35.8 40.5 38Z"),
        ZutatPart(0xF59C90, 4, "M56 30C64 32 70 38 72 46"),
        ZutatPart(0xF59C90, 4, "M54 46C58 50 58 56 54 60"),
        ZutatPart(0xF59C90, 4, "M30 62C34 66 34 72 32 76")
    ]
    static let hackfleischParts: [ZutatPart] = [
        ZutatPart(0xB93A35, 0, "M6 78C4 58 22 34 50 32C78 34 96 58 94 78C94 88 82 92 50 92C18 92 6 88 6 78Z"),
        ZutatPart(0xE4675C, 7, "M18 76C16 66 28 62 32 70"),
        ZutatPart(0xE4675C, 7, "M42 78C38 66 54 62 56 74"),
        ZutatPart(0xE4675C, 7, "M68 76C66 64 82 64 82 74"),
        ZutatPart(0xF39488, 7, "M30 56C32 46 44 46 44 56"),
        ZutatPart(0xF39488, 7, "M56 58C54 46 70 46 70 56"),
        ZutatPart(0xF39488, 7, "M42 40C46 36 54 36 58 40")
    ]
    static let haehnchenParts: [ZutatPart] = [
        ZutatPart(0xE6EAEF, 0, "M33.2 59.1L41.1 66.2L24.5 84.6C31 88.1 26.5 98.3 18.8 95C14 99 7.4 93.1 11.5 88.5C4.3 83.2 10.7 73.4 16.6 77.5Z"),
        ZutatPart(0xE0924F, 0, "M81 13.9C95.7 29.5 88 51.2 72.3 63.3C59.7 73.4 47.7 72.1 36.5 74L26 64.5C26.6 53.2 24.1 41.4 32.8 27.7C43.2 10.9 64 1 81 13.9Z")
    ]
    static let speckParts: [ZutatPart] = [
        ZutatPart(0xC93F3A, 19.2, "M10.6 44.7C18 33.2 25.9 31.6 35.7 39.3C45.5 47.1 53.4 45.4 59.2 34.3C65 23.3 72.9 21.6 82.7 29.3"),
        ZutatPart(0xFFD9CF, 5.6, "M10.1 42.3C17.5 30.9 25.4 29.2 35.2 37C45 44.7 52.9 43 58.7 32C64.5 20.9 72.4 19.2 82.2 27"),
        ZutatPart(0xF08F88, 3.2, "M11.6 49.4C19 38 26.9 36.3 36.7 44C46.5 51.8 54.4 50.1 60.2 39C66 28 73.9 26.3 83.7 34"),
        ZutatPart(0xC93F3A, 19.2, "M17.3 76C24.7 64.6 32.5 62.9 42.4 70.7C52.2 78.4 60 76.7 65.9 65.7C71.7 54.6 79.5 52.9 89.4 60.7"),
        ZutatPart(0xFFD9CF, 5.6, "M16.8 73.7C24.2 62.2 32 60.6 41.9 68.3C51.7 76.1 59.5 74.4 65.4 63.3C71.2 52.3 79 50.6 88.9 58.3"),
        ZutatPart(0xF08F88, 3.2, "M18.3 80.7C25.7 69.3 33.5 67.6 43.4 75.4C53.2 83.1 61 81.4 66.9 70.4C72.7 59.3 80.5 57.6 90.4 65.4")
    ]
    static let schinkenParts: [ZutatPart] = [
        ZutatPart(0xFBCFC6, 0, "M50 8C80 6 97 28 94 54C91 80 70 94 46 92C20 90 4 72 6 46C8 22 26 10 50 8Z"),
        ZutatPart(0xF2848A, 0, "M50 17C74 15 88 32 86 53C83 75 66 86 47 84C26 82 13 68 15 47C17 28 30 19 50 17Z"),
        ZutatPart(0xFFC6C6, 5, "M30 40C40 34 48 40 56 36"),
        ZutatPart(0xFFC6C6, 5, "M46 62C56 56 66 62 74 54"),
        ZutatPart(0xFFC6C6, 4, "M28 62C32 60 34 62 36 64")
    ]
    static let fischParts: [ZutatPart] = [
        ZutatPart(0x7FA8C9, 0, "M4 50C18 26 48 20 70 40C78 34 88 28 97 26C92 40 92 60 97 74C88 72 78 66 70 60C48 80 18 74 4 50Z"),
        ZutatPart(0xDCE8F1, 0, "M4 50C22 56 48 58 70 54C71 58 70 60 70 60C48 80 18 74 4 50Z"),
        ZutatPart(0xFFFFFF, 0, "M25 45C25 47.8 22.8 50 20 50C17.2 50 15 47.8 15 45C15 42.2 17.2 40 20 40C22.8 40 25 42.2 25 45Z"),
        ZutatPart(0x1F2A38, 0, "M22.6 45C22.6 46.4 21.4 47.6 20 47.6C18.6 47.6 17.4 46.4 17.4 45C17.4 43.6 18.6 42.4 20 42.4C21.4 42.4 22.6 43.6 22.6 45Z"),
        ZutatPart(0x4F7C9F, 3.4, "M34 36C40 44 40 56 34 64"),
        ZutatPart(0xB4CFE2, 3, "M48 40C52 44 52 48 50 52"),
        ZutatPart(0xB4CFE2, 3, "M60 42C62 45 62 49 60 52")
    ]
    static let lachsParts: [ZutatPart] = [
        ZutatPart(0x8FA3B5, 0, "M50 8C82 8 97 32 94 58C92 78 82 92 72 92C64 92 62 78 58 66C55 58 45 58 42 66C38 78 36 92 28 92C18 92 8 78 6 58C3 32 18 8 50 8Z"),
        ZutatPart(0xFF8A66, 0, "M50 16C76 16 89 35 87 57C85 72 78 84 72 84C68 84 67 72 64 62C60 50 40 50 36 62C33 72 32 84 28 84C22 84 15 72 13 57C11 35 24 16 50 16Z"),
        ZutatPart(0xFFD0BC, 3.6, "M50 16L50 46"),
        ZutatPart(0xFFD0BC, 3.6, "M38 20C36 32 30 42 22 48"),
        ZutatPart(0xFFD0BC, 3.6, "M62 20C64 32 70 42 78 48"),
        ZutatPart(0xFFD0BC, 3.6, "M16 62C22 62 27 62 31 60"),
        ZutatPart(0xFFD0BC, 3.6, "M84 62C78 62 73 62 69 60"),
        ZutatPart(0xF3EDE6, 0, "M56 48C56 51.3 53.3 54 50 54C46.7 54 44 51.3 44 48C44 44.7 46.7 42 50 42C53.3 42 56 44.7 56 48Z"),
        ZutatPart(0x8FA3B5, 0, "M52.6 48C52.6 49.4 51.4 50.6 50 50.6C48.6 50.6 47.4 49.4 47.4 48C47.4 46.6 48.6 45.4 50 45.4C51.4 45.4 52.6 46.6 52.6 48Z")
    ]
    static let garneleParts: [ZutatPart] = [
        ZutatPart(0xF2795A, 0, "M78 20C52 8 20 18 12 46C6 70 26 92 52 88C62 86 66 78 60 74C46 74 34 66 36 52C38 40 54 36 68 40C80 42 88 36 88 30C88 25 84 22 78 20Z"),
        ZutatPart(0xE05A3B, 0, "M60 74C56 80 56 88 60 95C70 92 76 86 74 80C70 78 66 76 60 74Z"),
        ZutatPart(0xFFC0AA, 4, "M52 17C48 24 48 30 52 37"),
        ZutatPart(0xFFC0AA, 4, "M30 24C32 30 36 38 42 42"),
        ZutatPart(0xFFC0AA, 4, "M14 44C22 46 30 48 36 52"),
        ZutatPart(0xFFC0AA, 4, "M16 68C24 66 32 64 39 62"),
        ZutatPart(0xFFC0AA, 4, "M34 84C38 78 42 74 47 72"),
        ZutatPart(0x1F2A38, 0, "M79 28C79 29.7 77.7 31 76 31C74.3 31 73 29.7 73 28C73 26.3 74.3 25 76 25C77.7 25 79 26.3 79 28Z"),
        ZutatPart(0xE05A3B, 2.6, "M86 26C92 20 95 14 96 7")
    ]
    static let wuerfelGruenParts: [ZutatPart] = [
        ZutatPart(0x5FA02E, 0, "M34 7L64 7C67.3 7 70 9.7 70 13L70 43C70 46.3 67.3 49 64 49L34 49C30.7 49 28 46.3 28 43L28 13C28 9.7 30.7 7 34 7Z"),
        ZutatPart(0x8CCB4F, 0, "M34 7L57 7C60.3 7 63 9.7 63 13L63 36C63 39.3 60.3 42 57 42L34 42C30.7 42 28 39.3 28 36L28 13C28 9.7 30.7 7 34 7Z"),
        ZutatPart(0xDDF2B8, 0, "M36 12L50 12C51.7 12 53 13.3 53 15L53 15C53 16.7 51.7 18 50 18L36 18C34.3 18 33 16.7 33 15L33 15C33 13.3 34.3 12 36 12Z"),
        ZutatPart(0x5FA02E, 0, "M10 51L40 51C43.3 51 46 53.7 46 57L46 87C46 90.3 43.3 93 40 93L10 93C6.7 93 4 90.3 4 87L4 57C4 53.7 6.7 51 10 51Z"),
        ZutatPart(0x8CCB4F, 0, "M10 51L33 51C36.3 51 39 53.7 39 57L39 80C39 83.3 36.3 86 33 86L10 86C6.7 86 4 83.3 4 80L4 57C4 53.7 6.7 51 10 51Z"),
        ZutatPart(0xDDF2B8, 0, "M12 56L26 56C27.7 56 29 57.3 29 59L29 59C29 60.7 27.7 62 26 62L12 62C10.3 62 9 60.7 9 59L9 59C9 57.3 10.3 56 12 56Z"),
        ZutatPart(0x5FA02E, 0, "M57 51L87 51C90.3 51 93 53.7 93 57L93 87C93 90.3 90.3 93 87 93L57 93C53.7 93 51 90.3 51 87L51 57C51 53.7 53.7 51 57 51Z"),
        ZutatPart(0x8CCB4F, 0, "M57 51L80 51C83.3 51 86 53.7 86 57L86 80C86 83.3 83.3 86 80 86L57 86C53.7 86 51 83.3 51 80L51 57C51 53.7 53.7 51 57 51Z"),
        ZutatPart(0xDDF2B8, 0, "M59 56L73 56C74.7 56 76 57.3 76 59L76 59C76 60.7 74.7 62 73 62L59 62C57.3 62 56 60.7 56 59L56 59C56 57.3 57.3 56 59 56Z")
    ]
    static let wuerfelGrauParts: [ZutatPart] = [
        ZutatPart(0x94A3B6, 0, "M34 7L64 7C67.3 7 70 9.7 70 13L70 43C70 46.3 67.3 49 64 49L34 49C30.7 49 28 46.3 28 43L28 13C28 9.7 30.7 7 34 7Z"),
        ZutatPart(0xBCC8D6, 0, "M34 7L57 7C60.3 7 63 9.7 63 13L63 36C63 39.3 60.3 42 57 42L34 42C30.7 42 28 39.3 28 36L28 13C28 9.7 30.7 7 34 7Z"),
        ZutatPart(0xE6ECF3, 0, "M36 12L50 12C51.7 12 53 13.3 53 15L53 15C53 16.7 51.7 18 50 18L36 18C34.3 18 33 16.7 33 15L33 15C33 13.3 34.3 12 36 12Z"),
        ZutatPart(0x94A3B6, 0, "M10 51L40 51C43.3 51 46 53.7 46 57L46 87C46 90.3 43.3 93 40 93L10 93C6.7 93 4 90.3 4 87L4 57C4 53.7 6.7 51 10 51Z"),
        ZutatPart(0xBCC8D6, 0, "M10 51L33 51C36.3 51 39 53.7 39 57L39 80C39 83.3 36.3 86 33 86L10 86C6.7 86 4 83.3 4 80L4 57C4 53.7 6.7 51 10 51Z"),
        ZutatPart(0xE6ECF3, 0, "M12 56L26 56C27.7 56 29 57.3 29 59L29 59C29 60.7 27.7 62 26 62L12 62C10.3 62 9 60.7 9 59L9 59C9 57.3 10.3 56 12 56Z"),
        ZutatPart(0x94A3B6, 0, "M57 51L87 51C90.3 51 93 53.7 93 57L93 87C93 90.3 90.3 93 87 93L57 93C53.7 93 51 90.3 51 87L51 57C51 53.7 53.7 51 57 51Z"),
        ZutatPart(0xBCC8D6, 0, "M57 51L80 51C83.3 51 86 53.7 86 57L86 80C86 83.3 83.3 86 80 86L57 86C53.7 86 51 83.3 51 80L51 57C51 53.7 53.7 51 57 51Z"),
        ZutatPart(0xE6ECF3, 0, "M59 56L73 56C74.7 56 76 57.3 76 59L76 59C76 60.7 74.7 62 73 62L59 62C57.3 62 56 60.7 56 59L56 59C56 57.3 57.3 56 59 56Z")
    ]
}
