import SwiftUI
import PhotoCore

/// Maße der Seite „Training“ in der neuen Gestaltung, aus Breite und Höhe samt Uhr. Reine Rechnung, testbar.
struct BoldTrainingLook: Equatable {
    /// Radius einer 20-kg-Scheibe und ihre Mitte von oben.
    let radius: CGFloat
    let y: CGFloat
    /// Größte Zahl.
    let number: CGFloat
    let isSmall: Bool

    /// Vom iPhone SE (613 hoch ohne Menüleiste) bis zum größten iPhone (828).
    static func of(width: CGFloat, height: CGFloat) -> BoldTrainingLook {
        let share = min(max((height - 613) / 215, -0.2), 1.1)
        return BoldTrainingLook(radius: min(150 + 102 * share, width * 0.6), y: 196 + 128 * share, number: min(98 + 60 * share, 158),
                                isSmall: share < 0.3)
    }

    /// Nur ein echtes Gewicht auf Scheiben, an Kurzhantel, Kettlebell oder Block trägt eine ganze Seite. Alles andere (eigener Körper,
    /// Ausdauer, leere Stange, erstes Mal ohne Gewicht) zeigt die bisherige Ansicht.
    static func fits(_ item: PlannedLift, unit: WeightUnit = .current) -> Bool {
        guard let kg = item.todayKg, kg > 0 else { return false }
        switch Gear.of(item.lift, kg: kg) {
        case .barbell: return !plates(item, unit: unit).isEmpty
        case .dumbbell, .kettlebell, .stack: return true
        case .pin, .disc, .mat, .watch: return false
        }
    }

    /// Das Gewicht vom letzten Mal, nie der Vorschlag: Vor dem Annehmen liegt nichts Oranges auf der Stange.
    static func plates(_ item: PlannedLift, unit: WeightUnit = .current) -> [LoadPlate] {
        LiftLoad.plates(kg: item.todayKg, previous: nil, equipment: item.lift.equipment, unit: unit)
    }
}

/// Das Motiv der Trainingsseite: das Hantelende über den rechten Rand hinaus, sonst das Gerät der Übung.
struct BoldLoadImage: View {
    let item: PlannedLift
    let radius: CGFloat
    let y: CGFloat

    var body: some View {
        let unit = WeightUnit.current
        GeometryReader { geo in
            let center = UnitPoint(x: (geo.size.width - 128) / max(geo.size.width, 1), y: y / max(geo.size.height, 1))
            ZStack(alignment: .topLeading) {
                BoldGlow(center: center, reach: radius * 1.9)
                if Gear.of(item.lift, kg: item.todayKg) == .barbell {
                    let bar = BoldBar.make(BoldTrainingLook.plates(item, unit: unit), width: geo.size.width, y: y, radius: radius)
                    Arriving { seated in
                        BoldBarImage(bar: bar, unitText: unit.symbol.uppercased(), seated: seated)
                    }
                } else {
                    let side = min(geo.size.width * 0.6, radius * 1.7)
                    LiftImage(lift: item.lift, kg: item.todayKg, previous: nil, place: .alone)
                        .frame(width: side, height: side)
                        .offset(x: geo.size.width - side - 16, y: y - side / 2)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Übung mit Sätzen, darunter das Gewicht vom letzten Mal und der Vorschlag.
struct BoldLoadText: View {
    let item: PlannedLift
    let size: CGFloat
    let room: CGFloat
    /// Neben dem Motiv ist für den Namen nur ein Teil der Breite frei.
    let nameRoom: CGFloat
    var isSmall = false

    var body: some View {
        let number = BoldNumber.fit(item.number, unit: item.unit, room: room, largest: size)
        let line: CGFloat = isSmall ? 18 : 21
        VStack(alignment: .leading, spacing: 0) {
            (Text(item.name.softHyphens).font(Brand.sized(line, medium: true)).foregroundStyle(Brand.ink)
                + Text(" " + item.sets.replacingOccurrences(of: " ", with: "\u{00A0}")).font(Brand.sized(line)).foregroundStyle(Brand.muted))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: nameRoom, alignment: .leading)
            BoldNumber(value: item.number, unit: item.unit, size: number)
                .padding(.vertical, -number * 0.15)
                .padding(.leading, -number * 0.03)
            if let offer = item.offer {
                Text(offer)
                    .font(Brand.sized(line, medium: true))
                    .foregroundStyle(Brand.accent)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isSmall ? 2 : 6)
            } else if let note = item.note {
                Text(note)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isSmall ? 2 : 6)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Leiser Weg neben dem Hauptknopf: nur das Wort, 44 hoch.
struct QuietTextStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.font(.body))
            .foregroundStyle(Brand.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Maße der Seite „Ich“ in der neuen Gestaltung.
struct BoldMeLook: Equatable {
    let radius: CGFloat
    let number: CGFloat
    let best: CGFloat
    let isSmall: Bool

    static func of(width: CGFloat, height: CGFloat, isLargeType: Bool = false) -> BoldMeLook {
        let share = min(max((height - 613) / 215, 0), 1)
        let radius = isLargeType ? 70 : min(84 + 40 * share, width * 0.3)
        return BoldMeLook(radius: radius, number: 52 + 24 * share, best: 40 + 12 * share, isSmall: share < 0.3)
    }
}

/// Der Stapel über die ganze Breite und was eine Scheibe bedeutet.
struct BoldStackPicture: View {
    let stack: BoldStack
    let radius: CGFloat
    let unit: WeightUnit

    var body: some View {
        VStack(spacing: 0) {
            Arriving { seated in
                BoldStackImage(stack: stack, radius: radius, unitText: unit.symbol.uppercased(), seated: seated)
            }
            // Unten Platz für den Schatten.
            .frame(height: 2 * radius + 64)
            .background {
                GeometryReader { geo in
                    let side = geo.size.width * 1.6
                    BoldGlow(center: .center, reach: side / 2)
                        .frame(width: side, height: side)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
            Text(T("stats.slab", unit.movedText(stack.step)))
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.top, -12)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Ein Bestwert ohne Bild: Zahl groß, Name darunter.
struct BoldBest: View {
    let item: LiftLoad.Lifted
    let custom: [CustomLift]
    let size: CGFloat

    var body: some View {
        let unit = WeightUnit.current
        VStack(alignment: .leading, spacing: 0) {
            BoldNumber(value: unit.number(item.kg ?? 0), unit: unit.symbol, size: size, unitShare: 0.35)
                .padding(.vertical, -size * 0.06)
            Text(LiftLibrary.lift(item.liftID, custom: custom).name.softHyphens)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    /// Eine Größe für alle, damit die Zahlen auf einer Linie stehen.
    static func size(_ items: [LiftLoad.Lifted], room: CGFloat, largest: CGFloat) -> CGFloat {
        let unit = WeightUnit.current
        return items.map { BoldNumber.fit(unit.number($0.kg ?? 0), unit: unit.symbol, room: room, largest: largest, unitShare: 0.35) }.min() ?? largest
    }
}
