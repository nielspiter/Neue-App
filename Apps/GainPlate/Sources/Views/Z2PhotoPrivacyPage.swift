import SwiftUI

/// GP-0061 (D231): Seite vor dem ersten Fortschrittsfoto (nur Stufe 2). Drei kurze Abschnitte, ein Hauptknopf
/// „Foto auswählen“; „Schließen“ bricht ab, ohne die Seite als gesehen zu merken. Scrollt bei großer Schrift.
struct Z2PhotoPrivacyPage: View {
    let onContinue: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: style.spacing.m) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 44, weight: .regular))
                        .foregroundColor(style.primaryText.color)
                        .accessibilityHidden(true)
                    Text(T("photos.privacyPage.title"))
                        .font(.title2.weight(.bold))
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(Z2PhotoPrivacy.sections.enumerated()), id: \.offset) { _, section in
                        VStack(alignment: .leading, spacing: style.spacing.xs) {
                            Text(section.title)
                                .font(.headline)
                                .foregroundColor(style.primaryText.color)
                                .accessibilityAddTraits(.isHeader)
                            Text(section.text)
                                .font(.body)
                                .foregroundColor(style.secondaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .surfaceCard()
                    }
                    Button(T("photos.privacyPage.continue")) {
                        onContinue()
                    }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .frame(minHeight: 44)
                    .padding(.top, style.spacing.s)
                }
                .padding(style.spacing.m)
            }
            .background(style.background.color.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                        .foregroundColor(style.secondaryText.color)
                }
            }
        }
        .presentationDetents([.large])
    }
}
