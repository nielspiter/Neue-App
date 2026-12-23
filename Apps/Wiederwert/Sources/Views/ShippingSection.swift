import SwiftUI
import PhotoCore

/// Paketgröße und „Versand inklusive“ in der Inseratskarte. Die App schlägt eine Größe vor; gerechnet wird erst nach der Wahl.
struct ShippingSection: View {
    @Environment(\.theme) private var theme
    @Binding var selection: ShippingSelection
    /// Vorschlag aus der Art des Teils (`.unset` = keiner).
    let suggestion: ParcelSize
    let platform: ListingPlatform
    /// Erklärzeilen zum Porto (Tarif, Quelle, Vergleich) gleich mit zeigen. `false`: Sie stehen an anderer Stelle
    /// aufklappbar (`ShippingNotes`), hier bleiben nur die Wahl und der Schalter.
    var showsNotes: Bool = true

    var body: some View {
        let plan = Selling.shippingPlan(selection, platform: platform)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Label(T("parcel.title"), systemImage: "shippingbox")
                    .font(theme.font(.footnote))
                Spacer(minLength: 0)
                Menu {
                    ForEach(ParcelSize.choices) { size in
                        Button {
                            Haptics.tick()
                            selection.size = size
                        } label: {
                            if selection.size == size {
                                Label(Selling.parcelMenuTitle(size), systemImage: "checkmark")
                            } else {
                                Text(Selling.parcelMenuTitle(size))
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(selection.size == .unset ? T("parcel.choose") : selection.size.title)
                        Image(systemName: "chevron.up.chevron.down").font(.caption2)
                    }
                    .font(theme.font(.footnote))
                    .tapTarget(alignment: .trailing)
                }
                .tint(theme.link)
                .accessibilityLabel(T("parcel.title"))
                .accessibilityValue(selection.size.title)
            }
            if selection.size == .unset {
                if suggestion != .unset {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(T("parcel.suggestion", suggestion.title))
                            .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        TextButton(T("parcel.suggestion.take"), strong: false) {
                            Haptics.tick()
                            selection.size = suggestion
                        }
                    }
                } else {
                    Text(T("parcel.unset.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if platform.sellerMayIncludeShipping, plan.postage != nil {
                Toggle(T("parcel.included"), isOn: $selection.included)
                    .font(theme.font(.footnote))
                    .tint(NewSurface.isOn ? SurfaceStyle.current.toggleOn.color : theme.accent)
            }
            if showsNotes { ShippingNotes(selection: selection, platform: platform) }
        }
    }
}

/// Erklärzeilen zum Porto: wer es zahlt, Tarif mit Maßen, Quelle und Stand, dazu der Vergleich mit Hermes.
/// Eigene Ansicht, damit das Ergebnis sie zusammen mit der Rechnung aufklappbar zeigen kann.
struct ShippingNotes: View {
    @Environment(\.theme) private var theme
    let selection: ShippingSelection
    let platform: ListingPlatform

    var body: some View {
        let plan = Selling.shippingPlan(selection, platform: platform)
        VStack(alignment: .leading, spacing: 8) {
            if let note = Selling.shippingNote(plan, platform: platform) {
                Text(note).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if plan.postage != nil, let hermes = Selling.hermesNote(for: selection.size) {
                Text(hermes).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
