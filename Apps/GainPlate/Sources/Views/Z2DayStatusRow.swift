import SwiftUI
import PhotoCore

/// GP-0172: ruhige Zeile „Erfassungsstand: …“ unter der Eintragsliste eines vergangenen Tages (Regel `Z2DayStatusLink`).
/// Antippen öffnet das vorhandene Blatt `DayStatusSheet`. Farben und Maße nur über `SurfaceStyle.current`.
struct Z2DayStatusRow: View {
    let day: Date
    let dayMeals: [Meal]
    @State private var showsSheet = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let status: DayStatus = DayStatusRules.status(dayMeals: dayMeals, mark: DayCompleteness.mark(for: day))
        Button {
            showsSheet = true
        } label: {
            HStack(spacing: style.spacing.s) {
                Image(systemName: status.symbol)
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
                Text(Z2DayStatusLink.line(status))
                    .font(.subheadline)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("gp172.hint"))
        .sheet(isPresented: $showsSheet) { DayStatusSheet(day: day) }
    }
}
