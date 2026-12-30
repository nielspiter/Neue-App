import SwiftUI

struct DayField: Identifiable {
    var hour: DayHour
    var state: DayState
    var id: DayPart { hour.part }
}

/// Ein Sitz mit den Feldern morgens, mittags, abends: Wort, Zeichen und Farbe. Bei sehr großer Schrift untereinander.
struct DayPlanRow: View {
    let name: String
    let fields: [DayField]
    /// Sitz eines Mitjägers ohne Abo: kein Urteil.
    var isLocked = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(alignment: .top, spacing: 6))
        VStack(alignment: .leading, spacing: 6) {
            Text(name).jk(16, .semibold).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
            if isLocked {
                Text(T("share.lockedShort")).jk(15).foregroundStyle(AppRecipe.muted)
            } else {
                layout {
                    ForEach(fields) { field($0.hour, $0.state) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func field(_ hour: DayHour, _ state: DayState) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(hour.part.title + ", " + SeatText.hour(hour.date)).jk(13).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
            switch state {
            case .fit(let fit): FitLabel(fit: fit, text: fit.title, size: 15)
            case .past: Text(T("day.past")).jk(15).foregroundStyle(AppRecipe.muted)
            case .unknown: Text(T("fit.unknown")).jk(15).foregroundStyle(AppRecipe.muted)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppRecipe.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
