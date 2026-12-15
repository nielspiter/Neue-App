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

/// Blatt hinter dem Plus (Schlussfassung v2, s3): zwei Karten nebeneinander – Rechnung (schwarz) und Angebot (hellgrau),
/// je mit der nächsten Nummer; darunter leise „Zuletzt: …“. „Aus Foto“ steht im Formular, nicht hier.
/// `.photo` bleibt für spätere Varianten erhalten.
struct NewDocumentSheet: View {
    enum Choice { case invoice, offer, photo }

    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onChoose: (Choice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("new.title"))
                .font(.title2.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .padding(.top, 28)
                .padding(.bottom, 20)
            HStack(spacing: 12) {
                card(.invoice, kind: .invoice, title: T("new.invoice"), detail: T("new.invoice.short"), dark: true)
                card(.offer, kind: .offer, title: T("new.offer"), detail: T("new.offer.short"), dark: false)
            }
            if let last {
                Text(last)
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 18)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .background(Palette.card.ignoresSafeArea())
        .presentationDetents([.height(360), .large])
        .presentationDragIndicator(.visible)
    }

    private func choose(_ choice: Choice) {
        Haptics.tap()
        dismiss()
        onChoose(choice)
    }

    /// „Zuletzt: Rechnung an Hausverwaltung Ahornweg, gestern“.
    private var last: String? {
        guard let doc = store.documents.max(by: { $0.issueDate < $1.issueDate }), !doc.customer.name.isEmpty else { return nil }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = LanguageSettings.shared.locale
        formatter.dateTimeStyle = .named
        formatter.unitsStyle = .full
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: doc.issueDate), to: cal.startOfDay(for: .now)).day ?? 0
        let when = formatter.localizedString(from: DateComponents(day: -max(0, days)))
        return T("new.last", doc.kind.title, doc.customer.name, when)
    }

    /// Eine Karte: oben leise „nächste Nummer“ mit der Nummer, unten groß die Art und ein kurzer Satz.
    private func card(_ choice: Choice, kind: DocumentKind, title: String, detail: String, dark: Bool) -> some View {
        Button { choose(choice) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("new.nextNumber"))
                    .font(.footnote)
                    .foregroundStyle(dark ? AppRecipe.onInk.opacity(0.7) : Palette.muted)
                Text(store.nextNumber(for: kind))
                    .font(.body.weight(.medium))
                    .monospacedDigit()
                    .kerning(1)
                    .foregroundStyle(dark ? AppRecipe.onInk : Palette.ink)
                    .padding(.top, 2)
                Spacer(minLength: 24)
                Text(title)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(dark ? AppRecipe.onInk : Palette.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(dark ? AppRecipe.onInk.opacity(0.7) : Palette.muted)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(dark ? AppRecipe.ink : Palette.canvas, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("new.nextNumber") + " " + store.nextNumber(for: kind))
    }
}
