import SwiftUI

/// D48, D89 (Leitbild Nr. 25): so sieht eine Erinnerung auf dem Sperrbildschirm aus. Im Foto-Ergebnis vor der Frage
/// und auf der Seite „Erinnerungen“ (nur neue Oberfläche). Eigene Gestaltung, kein Bild von Apple.
struct ReminderPreviewCard: View {
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "fork.knife")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(RoundedRectangle(cornerRadius: 7).fill(Color.accentColor))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(AppName.display).font(.footnote.weight(.semibold))
                Text(T("rem.preview")).font(.footnote).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 14).fill(.thinMaterial))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("rem.preview.a11y") + " " + T("rem.preview"))
    }
}
