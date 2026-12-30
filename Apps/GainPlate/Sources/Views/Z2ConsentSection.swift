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

/// GP-0375: Profil › Datenschutz. Oben der Stand der Zustimmung mit „Zurücknehmen“, darunter dieselben Einzelheiten wie vor
/// dem ersten Foto und die beiden Datenschutzerklärungen.
struct Z2PrivacyPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            Z2ConsentSection()
            Section {
                ConsentDetails(sections: Z2ConsentGuide.pageSections(service: core.config.aiService.name))
                    .padding(.vertical, SurfaceStyle.current.spacing.s)
            } header: {
                Text(T("gp375.consent.exact"))
            }
            Section {
                Button { openURL(core.config.legal.privacy) } label: { link(AppName.display) }
                Button { openURL(core.config.aiService.privacy) } label: { link(core.config.aiService.name) }
            } header: {
                Text(T("np13.legal.privacy"))
            }
        }
        .navigationTitle(T("gp375.privacy.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func link(_ name: String) -> some View {
        Label(name, systemImage: "arrow.up.right.square")
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }
}
