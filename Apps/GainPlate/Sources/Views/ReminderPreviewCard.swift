import SwiftUI

/// D48, D89 (Leitbild Nr. 25): so sieht eine Erinnerung auf dem Sperrbildschirm aus. Im Foto-Ergebnis vor der Frage
/// und auf der Seite „Erinnerungen“ (nur neue Oberfläche). Eigene Gestaltung, kein Bild von Apple.
struct ReminderPreviewCard: View {
    /// D96: nur die Wiege-Erinnerung ist an (Seite „Erinnerungen“); dann ein passender Text mit Waage.
    var weighOnly = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var text: String { weighOnly ? T("ns.rem.preview.weigh") : T("rem.preview") }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: weighOnly ? "scalemass" : "fork.knife")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(SurfaceStyle.current.primaryButtonText.color)
                .frame(minWidth: 30, minHeight: 30)
                .padding(typeSize.isAccessibilitySize ? 6 : 0)
                .background(RoundedRectangle(cornerRadius: 7).fill(SurfaceStyle.current.primaryButtonFill.color))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(AppName.display).font(.footnote.weight(.semibold))
                Text(text).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: SurfaceStyle.current.cardRadius, style: .continuous).fill(SurfaceStyle.current.card.color))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("rem.preview.a11y") + " " + text)
    }
}
