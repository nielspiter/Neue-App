import SwiftUI
import PhotoCore

/// GP-0190: Abschnitt „Zustimmung zur Auswertung“ unter Profil › Daten (Regel `Z2ConsentLink`).
struct Z2ConsentSection: View {
    @Environment(CoreServices.self) private var core
    @State private var confirm = false

    var body: some View {
        Section {
            Text(Z2ConsentLink.line(hasConsent: core.hasAIConsent, service: core.config.aiService.name))
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if core.hasAIConsent {
                Button(role: .destructive) {
                    confirm = true
                } label: {
                    Label(T("gp190.withdraw"), systemImage: "hand.raised")
                }
            }
        } header: {
            Text(T("gp190.title"))
        }
        .confirmationDialog(T("gp190.confirm.title"), isPresented: $confirm, titleVisibility: .visible) {
            Button(T("gp190.confirm.ok"), role: .destructive) { core.withdrawAIConsent() }
            Button(T("gp190.confirm.cancel"), role: .cancel) {}
        } message: {
            Text(T("gp190.confirm.message"))
        }
    }
}
