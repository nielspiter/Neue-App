import SwiftUI

struct DayField: Identifiable {
    var hour: DayHour
    var state: DayState
    var id: DayPart { hour.part }
}

/// Kopf der Tabelle: Tageszeit und darunter die Stunde, über die geurteilt wird. Einmal für alle Sitze.
struct DayPlanHead: View {
    let hours: [DayHour]

    var body: some View {
        HStack(alignment: .top, spacing: DayPlanRow.gap) {
            ForEach(hours) { hour in
                VStack(alignment: .leading, spacing: 0) {
                    Text(hour.part.title).fontWeight(.semibold).foregroundStyle(AppRecipe.ink)
                    Text(SeatText.hour(hour.date)).foregroundStyle(AppRecipe.muted)
                }
                .jk(15)
                .lineLimit(1).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        // Jede Zeile nennt beim Vorlesen Tageszeit und Stunde selbst.
        .accessibilityHidden(true)
    }
}

/// Ein Sitz mit den Urteilen morgens, mittags, abends: Wort, Zeichen und Farbe, bündig unter den Spalten von `DayPlanHead`.
/// Bei sehr großer Schrift untereinander, dann mit Tageszeit und Stunde an jedem Urteil.
struct DayPlanRow: View {
    static let gap: CGFloat = 12

    let name: String
    let fields: [DayField]
    /// Sitz eines Mitjägers ohne Abo: kein Urteil.
    var isLocked = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(alignment: .top, spacing: Self.gap))
        VStack(alignment: .leading, spacing: 4) {
            Text(name).jk(17, .semibold).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
            if isLocked {
                Text(T("share.lockedShort")).jk(15).foregroundStyle(AppRecipe.muted)
            } else {
                layout {
                    ForEach(fields) { field($0.hour, $0.state, big) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func field(_ hour: DayHour, _ state: DayState, _ big: Bool) -> some View {
        let time: String = hour.part.title + ", " + SeatText.hour(hour.date)
        return VStack(alignment: .leading, spacing: 2) {
            if big { Text(time).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true) }
            switch state {
            case .fit(let fit): FitLabel(fit: fit, text: fit.title, size: 15)
            case .past: Text(T("day.past")).jk(15).foregroundStyle(AppRecipe.muted)
            case .unknown: Text(T("fit.unknown")).jk(15).foregroundStyle(AppRecipe.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(time + ": " + Self.word(state))
    }

    private static func word(_ state: DayState) -> String {
        switch state {
        case .fit(let fit): return fit.title
        case .past: return T("day.past")
        case .unknown: return T("fit.unknown")
        }
    }
}
