import SwiftUI
import PhotoCore

// „Heute“ in der neuen Gestaltung (`LookVariant.bold`): großer Vers vor hellem Himmel und das ganze Buch mit den Kapitelzahlen an den
// Blättern. Das Buch ist dasselbe wie bisher (`BookPicture`), nur größer; so stimmt es bei jeder Kapitelzahl und Sprache.

/// Reine Rechnung hinter dem großen Buch, getestet.
enum BoldBook {
    /// Oberkante des Worts über der höchsten Zahl und Unterkante des Buchs mit seinem Schatten (Anteil der Bildhöhe).
    static let top: CGFloat = -0.015
    static let bottom: CGFloat = 0.935
    /// Linke und rechte Ecke des Einbands (Anteil der Bildbreite). Links und rechts davon ist das Bild leer.
    static let left: CGFloat = 0.085
    static let right: CGFloat = 0.939
    /// So viel Rand bleibt zwischen Einband und Bildschirmkante.
    static let margin: CGFloat = 20

    /// Bild auf der Seite: so groß wie möglich, das Buch ist immer ganz zu sehen. `room` ist der freie Platz zwischen Vers und Plan.
    static func frame(room: CGSize) -> CGRect {
        let ratio = BookTips.size.width / BookTips.size.height
        let byHeight = room.height / (bottom - top)
        let byWidth = (room.width - 2 * margin) / (right - left) / ratio
        let height = max(1, min(byHeight, byWidth))
        let width = height * ratio
        // Auf hohen Bildschirmen steht das Buch in der Mitte des freien Platzes.
        let spare = max(0, room.height - height * (bottom - top))
        return CGRect(x: room.width / 2 - width * (left + right) / 2, y: spare / 2 - height * top, width: width, height: height)
    }

    /// Was die Zahlen an den Blättern sind: „Psalm“ oder „Kapitel“. Aus mehreren Büchern trägt das erste Blatt jedes Buchs schon sein Kürzel.
    static func word(_ chapters: [ChapterRef]) -> String? {
        guard let book = chapters.first?.book, Set(chapters.prefix(BookLeaf.most).map(\.book)).count == 1 else { return nil }
        return book == "PSA" ? Bible.book(book)?.placeName : T("today.chapter")
    }

    /// Noch ohne Plan stehen drei Pläne als Blätter im Buch, der kürzeste zuerst: die Empfehlung und zwei bekannte.
    static func plans(known: Set<String>) -> [ReadingPlan] {
        let first = PlanCatalog.starter(known: known).map { [$0] } ?? []
        let liked = ["trost7", "psalmen30"].compactMap { PlanCatalog.plan($0) }
        var chosen: [ReadingPlan] = []
        for plan in first + liked + PlanCatalog.byLength where !known.contains(plan.id) {
            if chosen.count < 3, !chosen.contains(where: { $0.id == plan.id }) { chosen.append(plan) }
        }
        return chosen.sorted { $0.length < $1.length }
    }

    /// Größe des Tagesverses vor dem Mitwachsen: lange Verse und niedrige Bildschirme kleiner.
    static func verse(count: Int, isLow: Bool) -> CGFloat {
        let size: CGFloat = count > 200 ? 21 : (count > 130 ? 24 : 29)
        return isLow ? min(size, 23) : size
    }
}

/// Himmel hinter dem Vers.
struct BoldSky: View {
    private static let near = Palette.dynamic(0xFFFFFF, 0x2A3A92)
    private static let mid = Palette.dynamic(0xE3EAFB, 0x141C4C)
    private static let far = Palette.dynamic(0xBFCDF2, 0x0B0D1C)

    var body: some View {
        GeometryReader { geo in
            RadialGradient(stops: [.init(color: Self.near, location: 0), .init(color: Self.mid, location: 0.45), .init(color: Self.far, location: 1)],
                           center: UnitPoint(x: 0.26, y: 0.46), startRadius: 0, endRadius: max(1, geo.size.height * 0.6))
        }
        .accessibilityHidden(true)
    }
}
