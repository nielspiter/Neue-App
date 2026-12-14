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

/// Blatt hinter dem Plus (Leiste V2, nach Astra Runde 1): nur zwei Wege – Rechnung oder Angebot. „Aus Foto“ ist eine
/// Eingabeart und steht im Formular („Positionen aus Foto“), nicht hier. `.photo` bleibt für spätere Varianten erhalten.
struct NewDocumentSheet: View {
    enum Choice { case invoice, offer, photo }

    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let onChoose: (Choice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("new.title"))
                .font(.system(size: 30, weight: .heavy, design: .default).width(.condensed))
                .textCase(.uppercase)
                .padding(.top, 28)
                .padding(.bottom, 16)
            Rectangle().fill(.primary).frame(height: 2)
            row(.invoice, title: T("new.invoice"), detail: T("new.invoice.sub"))
            Rectangle().fill(.primary.opacity(0.25)).frame(height: 1)
            row(.offer, title: T("new.offer"), detail: T("new.offer.sub"))
            Rectangle().fill(.primary.opacity(0.25)).frame(height: 1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func choose(_ choice: Choice) {
        Haptics.tap()
        dismiss()
        onChoose(choice)
    }

    /// Rechnung und Angebot als große Textzeilen mit Linie, ohne Symbol-Kästchen und Schatten.
    private func row(_ choice: Choice, title: String, detail: String) -> some View {
        Button { choose(choice) } label: {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 22, weight: .bold).width(.condensed))
                        .textCase(.uppercase)
                        .foregroundStyle(.primary)
                    Text(detail).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                Text("→").font(.title3.weight(.bold)).foregroundStyle(.primary)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
