import SwiftUI
import PhotoCore

/// Paket WW-0011, nur mit `NewSurface.isOn`: Kategorie bei Kleinanzeigen oder Vinted als Auswahlzeile wie Marke, Größe und
/// Zustand (`FactPickRows`). Wert rechts ist der Pfad oder „bitte wählen“; Antippen öffnet die Auswahl. Was gezeigt und
/// gewählt wird, steht in `PlatformCategory` (Test `PlatformCategoryTests`).
struct PlatformCategoryRow: View {
    @Environment(\.theme) private var theme
    let analysis: ResaleAnalysis
    let platform: ListingPlatform
    @Binding var confirmed: Set<String>

    @State private var picking = false

    var body: some View {
        let style = SurfaceStyle.current
        let row = PlatformCategory.row(analysis, confirmed: confirmed, platform: platform)
        Button {
            picking = true
        } label: {
            HStack(alignment: .center, spacing: style.spacing.s) {
                Image(systemName: row.isChosen ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(row.isChosen ? Color.goodText : Color.secondary)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(row.label).font(theme.font(.body)).foregroundStyle(Color.primary)
                    // Ehrlich: ein Vorschlag, den der Verkäufer ändern kann; die Plattform kann ihn anders nennen.
                    Text(T("pcat.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                Text(row.shownValue)
                    .font(theme.font(.body, weight: row.value == nil ? .regular : .semibold))
                    .foregroundStyle(row.value == nil ? Color.openText : Color.primary)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, style.spacing.s)
            .frame(minHeight: PremiumMetrics.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(row.label + ": " + row.shownValue)
        .accessibilityValue(row.isChosen ? T("check.ok") : T("check.tap"))
        // WW-0018: Der sichtbare Hinweis steckt im überschriebenen Etikett; er wird hier vorgelesen.
        .accessibilityHint(T("pcat.hint"))
        .confirmationDialog(T("pcat.dialog"), isPresented: $picking, titleVisibility: .visible) {
            ForEach(PlatformCategory.options(analysis, confirmed: confirmed, platform: platform), id: \.self) { option in
                Button(PlatformCategory.title(option)) {
                    Haptics.tick()
                    confirmed = PlatformCategory.applying(option, to: confirmed)
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}
