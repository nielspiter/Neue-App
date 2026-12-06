import SwiftUI

/// GP-0004: Größen der neuen Oberfläche, die mit der Systemschrift wachsen (bis zu den größten Bedienungshilfen-Stufen).
/// Reine Rechnung, damit sie ohne Bildschirm getestet werden kann.
enum NewTypeScaling {
    /// Faktor je Schriftstufe: 1 bis „Large“ (Standard), danach stufenweise bis 2,3 bei der größten Stufe.
    static func factor(_ size: DynamicTypeSize) -> CGFloat {
        switch size {
        case .xSmall, .small, .medium, .large: return 1.0
        case .xLarge: return 1.1
        case .xxLarge: return 1.2
        case .xxxLarge: return 1.3
        case .accessibility1: return 1.5
        case .accessibility2: return 1.7
        case .accessibility3: return 1.9
        case .accessibility4: return 2.1
        case .accessibility5: return 2.3
        @unknown default: return 2.3
        }
    }

    /// Höhe eines Diagramms: Grundhöhe mal Faktor, damit Achsenbeschriftungen nicht abgeschnitten werden.
    static func chartHeight(base: CGFloat, size: DynamicTypeSize) -> CGFloat {
        (base * factor(size)).rounded()
    }

    /// Kantenlänge des Ring-Symbols in den Foto-Schnellblättern („Training“, „Gewicht“).
    static func ringSide(base: CGFloat = 150, size: DynamicTypeSize) -> CGFloat {
        (base * factor(size)).rounded()
    }
}
