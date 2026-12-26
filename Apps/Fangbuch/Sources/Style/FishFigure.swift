import CoreGraphics

/// Naturgetreues Bild einer Art von der Seite (mit KI erzeugt, kein echter Fang), Maul links. Das Bild ist so beschnitten, dass die linke Kante das Maul und die rechte das
/// Schwanzende ist: Breite = Länge. So liegt er am Lineal genau wie beim echten Messen.
enum FishFigure: String, CaseIterable {
    case pike, perch, zander, trout, carp, bream, roach, eel, burbot, catfish, sturgeon

    static func of(_ species: FishSpecies) -> FishFigure {
        switch species {
        case .pike: return .pike
        case .perch, .ruffe: return .perch
        case .zander: return .zander
        case .brown_trout, .rainbow_trout, .lake_trout, .sea_trout, .brook_trout, .char, .grayling, .huchen, .salmon, .whitefish:
            return .trout
        case .carp, .crucian_carp, .prussian_carp, .tench: return .carp
        case .bream, .white_bream, .bitterling: return .bream
        case .eel: return .eel
        case .burbot, .bullhead: return .burbot
        case .catfish: return .catfish
        case .sturgeon: return .sturgeon
        case .asp, .roach, .rudd, .chub, .ide, .dace, .nase, .barbel, .vimba, .bleak, .gudgeon, .minnow, .other:
            return .roach
        }
    }

    /// Bild im Asset-Katalog.
    var assetName: String {
        switch self {
        case .pike: return "fisch-hecht"
        case .perch: return "fisch-barsch"
        case .zander: return "fisch-zander"
        case .trout: return "fisch-forelle"
        case .carp: return "fisch-karpfen"
        case .bream: return "fisch-brachse"
        case .roach: return "fisch-rotauge"
        case .eel: return "fisch-aal"
        case .burbot: return "fisch-rutte"
        case .catfish: return "fisch-wels"
        case .sturgeon: return "fisch-stoer"
        }
    }

    /// Höhe geteilt durch Länge, wie im Bild (getestet).
    var ratio: CGFloat {
        switch self {
        case .pike: return 0.2875
        case .perch: return 0.4683
        case .zander: return 0.3292
        case .trout: return 0.3592
        case .carp: return 0.4817
        case .bream: return 0.5802
        case .roach: return 0.4008
        case .eel: return 0.0967
        case .burbot: return 0.2517
        case .catfish: return 0.2617
        case .sturgeon: return 0.2375
        }
    }
}
