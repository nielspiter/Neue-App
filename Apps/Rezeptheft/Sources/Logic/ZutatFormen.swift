import Foundation

/// Eine Zutat im Bild. Der Name ist zugleich die Saat des Zufalls: Dasselbe Rezept sieht auf jedem iPhone und bei jedem Start gleich aus.
enum ZutatForm: String, CaseIterable, Sendable {
    case zitrone, limette, orange, apfel, birne, erdbeere, blaubeere, kirsche, banane, tomate, dose, paprika
    case chili, zwiebel, zwiebelRot, knoblauch, ingwer, moehre, kuerbis, kartoffel, zucchini, gurke, aubergine
    case lauch, rotebete, brokkoli, blumenkohl, pilz, erbsen, mais, spinat, salat, petersilie, oregano, olive
    case kapern, feta, tofu, mozzarella, kaese, parmesan, butter, ei, milch, bruehe, wasser, weissweinGlas
    case rotweinGlas, oel, essig, sojasosse, honig, senf, reis, vorrat, linsen, bohnen, kichererbsen, spaghetti
    case nudeln, mehl, zucker, backpulver, salz, pfeffer, paprikapulver, kurkuma, gewuerz, zimt, kreuzkuemmel
    case brot, nuss, mandel, schokolade, fleisch, hackfleisch, haehnchen, speck, schinken, fisch, lachs, garnele
    case wuerfelGruen, wuerfelGrau
}

/// Wie eine Zutat von oben aussieht: Form, Farben, Farbe des Grundes, wenn sie dem Gericht den Namen gibt, und ihre Rolle im fertigen Gericht.
struct Stoff: Equatable, Sendable {
    enum Gefaess: Equatable, Sendable { case topf, glas, schale }
    enum Muster: Equatable, Sendable { case schnitt, loch, rund, faser, kruste, riegel, streif, lamelle, fett, glatt }
    enum Korn: Equatable, Sendable { case korn, staub, wuerfel, span, faden, stange, blatt, kugel, wurm, bogen }

    enum Form: Equatable, Sendable {
        case zitrus, apfel, tomate, dose, paprika, zwiebel, zehe, scheibe, roeschen, pilz, ei
        /// Flüssiges steht im Gefäß.
        case fluss(Gefaess)
        case block(Muster)
        /// Loses: Größe eines Zeichens und wie viel Gramm es bedeutet.
        case lose(Korn, z: Double, je: Double)
    }

    /// Im fertigen Gericht: als Stück, als Körner, obenauf gestreut, als Ei oder aufgegangen.
    enum Rolle: Equatable, Sendable { case stueck, korn, oben, ei, weg }

    let form: Form
    /// Reihenfolge je Form wie im Maler (Logic/MengenMaler.swift).
    let farben: [UInt32]
    let grund: UInt32
    let rolle: Rolle

    init(_ form: Form, _ farben: [UInt32], grund: UInt32, _ rolle: Rolle = .stueck) {
        self.form = form
        self.farben = farben
        self.grund = grund
        self.rolle = rolle
    }

    var istLose: Bool { if case .lose = form { return true } else { return false } }
    var istFluss: Bool { if case .fluss = form { return true } else { return false } }
    var istBlock: Bool { if case .block = form { return true } else { return false } }

    private static let alle: [ZutatForm: Stoff] = {
        var table: [ZutatForm: Stoff] = [:]
        for form in ZutatForm.allCases { table[form] = stoff(form) }
        return table
    }()

    static func von(_ form: ZutatForm) -> Stoff { alle[form] ?? stoff(form) }

    private static func stoff(_ form: ZutatForm) -> Stoff {
        switch form {
        case .zitrone: return Stoff(.zitrus, [0xFFA800, 0xFFE052, 0xFFF3A6], grund: 0xFFCF2E)
        case .limette: return Stoff(.zitrus, [0x4E9A1F, 0xC9E86B, 0xEDF9BE], grund: 0xA6D94B)
        case .orange: return Stoff(.zitrus, [0xF26A0F, 0xFFA53A, 0xFFD08A], grund: 0xFFB27A)
        case .apfel: return Stoff(.apfel, [0xE0312D, 0xF1FAC9, 0x5A2A1E], grund: 0xA6D94B)
        case .birne: return Stoff(.apfel, [0x7FA82A, 0xF7FADB, 0x5A2A1E], grund: 0xCFE86E)
        case .erdbeere: return Stoff(.lose(.kugel, z: 13, je: 12), [0xE3263B, 0xFF8F92], grund: 0xFFB7C5)
        case .blaubeere: return Stoff(.lose(.kugel, z: 8, je: 2), [0x3E4FA8, 0x26337A], grund: 0xB9C4FA)
        case .kirsche: return Stoff(.lose(.kugel, z: 11, je: 8), [0xB3123A, 0xF2718B], grund: 0xFFB7C5)
        case .banane: return Stoff(.scheibe, [0xF5B800, 0xFFE27A, 0xFFF6C9, 0xE8C65A], grund: 0xFFDE59)
        case .tomate: return Stoff(.tomate, [0xC81E1E, 0xFF6A4D, 0xE63A2A, 0xFFD9A0], grund: 0xF0432E)
        case .dose: return Stoff(.dose, [0xC81E1E, 0xFF6A4D, 0xE63A2A, 0xFFD9A0], grund: 0xF0432E)
        case .paprika: return Stoff(.paprika, [0xD81F26, 0xFF6B57, 0xFFE3DC, 0xFFF6D8], grund: 0xFFB7C5)
        case .chili: return Stoff(.lose(.stange, z: 15, je: 6), [0xD81F26], grund: 0xFFB7C5, .oben)
        case .zwiebel: return Stoff(.zwiebel, [0xE8567C, 0xF6A6BC, 0xFFFFFF], grund: 0xFFC4D3, .weg)
        case .zwiebelRot: return Stoff(.zwiebel, [0x8E1F66, 0xC2559B, 0xFFFFFF], grund: 0xF1B8DC)
        case .knoblauch: return Stoff(.zehe, [0xFFFFFF, 0xD9C8F2], grund: 0xCDB9F0, .weg)
        case .ingwer: return Stoff(.block(.faser), [0xF6D978, 0xD9A93F], grund: 0xFFE873, .weg)
        case .moehre: return Stoff(.scheibe, [0xEE6A12, 0xFF9A3C, 0xFFB45E, 0xF5862A], grund: 0xFFB27A)
        case .kuerbis: return Stoff(.scheibe, [0xE05A00, 0xFFA02E, 0xFFC04D, 0xFFF1C9], grund: 0xFFB27A)
        case .kartoffel: return Stoff(.scheibe, [0xB98A3A, 0xFFE9A0, 0xFFF0B5], grund: 0xA9C6F2)
        case .zucchini: return Stoff(.scheibe, [0x137A46, 0x7CCB62, 0xE2F5B8, 0xA9D877], grund: 0xBDE58A)
        case .gurke: return Stoff(.scheibe, [0x1F7A3D, 0xA8DB8C, 0xEAF8D6, 0xC3E6A4], grund: 0xBDE58A)
        case .aubergine: return Stoff(.scheibe, [0x3D1B52, 0xE9DDF2, 0xFBF6E8, 0xD3BE8F], grund: 0xCDB9F0)
        case .lauch: return Stoff(.zwiebel, [0x2F9150, 0xA9DB8C, 0xFFFFFF], grund: 0xBDE58A, .weg)
        case .rotebete: return Stoff(.zwiebel, [0x7A0F3E, 0xC2185B, 0xE04B86], grund: 0xF1B8DC)
        case .brokkoli: return Stoff(.roeschen, [0x2E8B45, 0x54B15A, 0xC9E8A0], grund: 0xBDE58A)
        case .blumenkohl: return Stoff(.roeschen, [0xF3F6EC, 0xFFFFFF, 0xBDE08F], grund: 0xA6D94B)
        case .pilz: return Stoff(.pilz, [0xA9866B, 0xFFFFFF, 0xD8C3B2], grund: 0xA9C6F2)
        case .erbsen: return Stoff(.lose(.kugel, z: 6.5, je: 2), [0x55A630, 0xA6D94B], grund: 0xBDE58A)
        case .mais: return Stoff(.lose(.kugel, z: 6.5, je: 2), [0xFFC400, 0xFFE873], grund: 0xFFDE59)
        case .spinat: return Stoff(.lose(.blatt, z: 15, je: 6), [0x1F7A3D], grund: 0x9ADBA0)
        case .salat: return Stoff(.lose(.blatt, z: 18, je: 8), [0x55B04A], grund: 0xBDE58A)
        case .petersilie: return Stoff(.lose(.blatt, z: 9, je: 1), [0x1F8A4C], grund: 0x9ADBA0, .oben)
        case .oregano: return Stoff(.lose(.blatt, z: 9, je: 1), [0x1F8A4C], grund: 0x9ADBA0, .oben)
        case .olive: return Stoff(.lose(.kugel, z: 17, je: 5), [0x17142E, 0xF0593E], grund: 0x8C82E0, .korn)
        case .kapern: return Stoff(.lose(.kugel, z: 7, je: 2), [0x5E9E2E, 0xCBE87A], grund: 0xC4E27F, .oben)
        case .feta: return Stoff(.block(.loch), [0xFFFFFF, 0xC9DBF5], grund: 0x8FBCF7, .oben)
        case .tofu: return Stoff(.block(.loch), [0xFFFBEA, 0xE8DFC0], grund: 0xBDE58A)
        case .mozzarella: return Stoff(.scheibe, [0xE3EBF6, 0xFFFFFF, 0xFFFFFF], grund: 0xA9C6F2, .oben)
        case .kaese: return Stoff(.block(.rund), [0xFFD23F, 0xF0AE1E], grund: 0xFFE873, .oben)
        case .parmesan: return Stoff(.lose(.span, z: 7, je: 1), [0xFFF6B8], grund: 0xFFC94A, .oben)
        case .butter: return Stoff(.block(.schnitt), [0xFFF08F, 0xF2CF45], grund: 0xFFE873, .weg)
        case .ei: return Stoff(.ei, [0xFFFFFF, 0xDCE6F4, 0xC9D6EA], grund: 0xFFC83D, .ei)
        case .milch: return Stoff(.fluss(.schale), [0xFFFFFF, 0xE6EEF8], grund: 0xA9C6F2, .weg)
        case .bruehe: return Stoff(.fluss(.topf), [0xFF8438, 0xFFB375], grund: 0xFFB27A, .weg)
        case .wasser: return Stoff(.fluss(.glas), [0xBFE4FF, 0xE4F4FF], grund: 0xA9C6F2, .weg)
        case .weissweinGlas: return Stoff(.fluss(.glas), [0xF2E88A, 0xFFFBD0], grund: 0xDCEB8A, .weg)
        case .rotweinGlas: return Stoff(.fluss(.glas), [0xB3123A, 0xD9476A], grund: 0xF1B8DC, .weg)
        case .oel: return Stoff(.fluss(.schale), [0xE3C400, 0xFFF08A], grund: 0xF3E05A, .weg)
        case .essig: return Stoff(.fluss(.schale), [0xC9622B, 0xEFA05F], grund: 0xFFB27A, .weg)
        case .sojasosse: return Stoff(.fluss(.schale), [0x3A1C18, 0x6E3A30], grund: 0xF2966B, .weg)
        case .honig: return Stoff(.fluss(.schale), [0xFFA914, 0xFFD978], grund: 0xFFDE59, .weg)
        case .senf: return Stoff(.fluss(.schale), [0xF2BE00, 0xFFE36A], grund: 0xFFDE59, .weg)
        case .reis: return Stoff(.lose(.korn, z: 5.4, je: 1), [0xFFFFFF], grund: 0xA9C6F2, .korn)
        case .vorrat: return Stoff(.lose(.korn, z: 6, je: 1.5), [0xF1F5FB], grund: 0xA9C6F2, .korn)
        case .linsen: return Stoff(.lose(.staub, z: 6.5, je: 1), [0xA8521E], grund: 0xF2966B, .korn)
        case .bohnen: return Stoff(.lose(.korn, z: 9.5, je: 3), [0x8E1F2D], grund: 0xFFB7C5, .korn)
        case .kichererbsen: return Stoff(.lose(.kugel, z: 8.5, je: 3), [0xF0BC58, 0xFFE3A0], grund: 0xA9C6F2, .korn)
        case .spaghetti: return Stoff(.lose(.faden, z: 34, je: 4), [0xFFE27A], grund: 0xF0593E, .korn)
        case .nudeln: return Stoff(.lose(.stange, z: 10, je: 2), [0xFFE27A], grund: 0xF0593E, .korn)
        case .mehl: return Stoff(.lose(.staub, z: 4.4, je: 1), [0xFFFFFF], grund: 0xA9C6F2, .weg)
        case .zucker: return Stoff(.lose(.wuerfel, z: 5, je: 1), [0xE9F4FF], grund: 0xA9C6F2, .weg)
        case .backpulver: return Stoff(.lose(.staub, z: 3, je: 1), [0xFFFFFF], grund: 0xA9C6F2, .weg)
        case .salz: return Stoff(.lose(.staub, z: 2.6, je: 0.5), [0xFFFFFF], grund: 0xA9C6F2, .weg)
        case .pfeffer: return Stoff(.lose(.staub, z: 3.4, je: 0.5), [0x23252C], grund: 0xA9C6F2, .weg)
        case .paprikapulver: return Stoff(.lose(.staub, z: 6, je: 1), [0x7E0F14], grund: 0xF0432E, .weg)
        case .kurkuma: return Stoff(.lose(.staub, z: 5, je: 1), [0xF08A00], grund: 0xFFDE59, .weg)
        case .gewuerz: return Stoff(.lose(.staub, z: 5, je: 1), [0x7A3B12], grund: 0xF2966B, .weg)
        case .zimt: return Stoff(.lose(.stange, z: 17, je: 1), [0xB4502B], grund: 0xF2966B, .weg)
        case .kreuzkuemmel: return Stoff(.lose(.korn, z: 7, je: 1), [0x7A3B12], grund: 0xF2966B, .weg)
        case .brot: return Stoff(.block(.kruste), [0xF2B65C, 0xB86A1E], grund: 0xA9C6F2)
        case .nuss: return Stoff(.lose(.kugel, z: 9, je: 3), [0xA8602A, 0xD99A5B], grund: 0xF2966B, .oben)
        case .mandel: return Stoff(.lose(.blatt, z: 9, je: 1.5), [0xB8692C], grund: 0xF2966B, .oben)
        case .schokolade: return Stoff(.block(.riegel), [0x4A2418, 0x6E3A28], grund: 0xFFB7C5, .oben)
        case .fleisch: return Stoff(.block(.fett), [0xC9323F, 0xFFC9CC], grund: 0xFFB7C5)
        case .hackfleisch: return Stoff(.lose(.wurm, z: 9, je: 4), [0xC9404A, 0xE8737A], grund: 0xFFB7C5)
        case .haehnchen: return Stoff(.block(.fett), [0xFFC4AE, 0xFFE6DB], grund: 0xA9C6F2)
        case .speck: return Stoff(.block(.streif), [0xD9485A, 0xFFE3E1], grund: 0xFFC4D3)
        case .schinken: return Stoff(.scheibe, [0xE88AA0, 0xF9B9C4, 0xFBC8D0], grund: 0xA6D94B)
        case .fisch: return Stoff(.block(.fett), [0xF1F6FC, 0xB9CBE4], grund: 0x8FBCF7)
        case .lachs: return Stoff(.block(.lamelle), [0xFF8A62, 0xFFD3BF], grund: 0x8FBCF7)
        case .garnele: return Stoff(.lose(.bogen, z: 15, je: 14), [0xFF8F70, 0xFFD0BF], grund: 0x8FBCF7)
        case .wuerfelGruen: return Stoff(.scheibe, [0x2E9B57, 0x8AD07A, 0xD5F0B4], grund: 0xBDE58A)
        case .wuerfelGrau: return Stoff(.block(.glatt), [0xD7DEE9], grund: 0xA9C6F2)
        }
    }
}
