import SwiftUI
import PhotoCore

/// Gratis-Grenze für neue Dokumente: ohne Abo drei Angebote oder Rechnungen, dann die Bezahlseite.
@MainActor
enum NewDocument {
    static let freeDocuments = 3

    static func mayCreate(store: BillingStore, core: CoreServices) -> Bool {
        if core.purchases.hasAccess || store.documentCount < freeDocuments { return true }
        core.isPaywallPresented = true
        return false
    }
}

/// Blatt hinter dem Plus (Entwurf Leiste-B1): „Was möchten Sie schreiben?“ mit drei großen Wegen.
struct NewDocumentSheet: View {
    enum Choice { case invoice, offer, photo }

    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let onChoose: (Choice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("new.title"))
                .font(.title2.weight(.bold))
                .padding(.top, 24)
            option(.invoice, symbol: "doc.text.fill", title: T("new.invoice"), detail: T("new.invoice.sub"))
            option(.offer, symbol: "doc.badge.clock.fill", title: T("new.offer"), detail: T("new.offer.sub"))
            option(.photo, symbol: "camera.viewfinder", title: T("new.photo"), detail: T("new.photo.sub"))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func option(_ choice: Choice, symbol: String, title: String, detail: String) -> some View {
        Button {
            Haptics.tap()
            dismiss()
            onChoose(choice)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 48, height: 48)
                    .background(theme.accent, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline).foregroundStyle(.primary)
                    Text(detail).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 76)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }
}
