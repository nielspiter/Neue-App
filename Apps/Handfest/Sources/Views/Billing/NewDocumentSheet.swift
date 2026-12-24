import SwiftUI
import PhotoCore

/// Gratis-Grenze für neue Dokumente: ohne Abo drei Angebote oder Rechnungen, dann die Bezahlseite.
@MainActor
enum NewDocument {
    static let freeDocuments = 3

    static func mayCreate(store: BillingStore, core: CoreServices) -> Bool {
        allow(core.purchases.hasAccess || store.documentCount < freeDocuments, core)
    }

    /// Auch eine Kopie ist ein neues Dokument; nur der Ersatz für eine stornierte Rechnung geht immer.
    static func mayDuplicate(_ id: UUID, store: BillingStore, core: CoreServices) -> Bool {
        allow(isFree(copying: id, store: store) || core.purchases.hasAccess, core)
    }

    static func isFree(copying id: UUID, store: BillingStore) -> Bool {
        store.documentCount < freeDocuments || store.isCorrection(copying: id)
    }

    private static func allow(_ allowed: Bool, _ core: CoreServices) -> Bool {
        if !allowed { core.isPaywallPresented = true }
        return allowed
    }
}

/// Blatt hinter dem Plus (Schlussfassung v2, s3): zwei Karten nebeneinander – Rechnung (schwarz) und Angebot (hellgrau),
/// je mit der nächsten Nummer; darunter leise „Zuletzt: …“. „Aus Foto“ steht auf dem Blatt, nicht hier.
/// Bei sehr großer Schrift liegen die Karten untereinander und das Blatt rollt.
struct NewDocumentSheet: View {
    enum Choice { case invoice, offer }

    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onChoose: (Choice) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let cards = isLargeText ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("new.title"))
                    .font(.app(.title2, .semibold))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 28)
                    .padding(.bottom, 20)
                cards {
                    card(.invoice, kind: .invoice, title: T("new.invoice"), detail: T("new.invoice.short"), dark: true)
                    card(.offer, kind: .offer, title: T("new.offer"), detail: T("new.offer.short"), dark: false)
                }
                if let last {
                    Text(last)
                        .font(.app(.subheadline))
                        .foregroundStyle(Palette.muted)
                        .padding(.top, 18)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.card.ignoresSafeArea())
        .presentationDetents(isLargeText ? [.large] : [.height(360), .large])
        .presentationDragIndicator(.visible)
    }

    private var isLargeText: Bool { typeSize.isAccessibilitySize }

    private func choose(_ choice: Choice) {
        Haptics.tap()
        dismiss()
        onChoose(choice)
    }

    /// „Zuletzt: Rechnung an Hausverwaltung Ahornweg, gestern“.
    private var last: String? {
        guard let doc = store.latestDocument else { return nil }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = LanguageSettings.shared.locale
        formatter.dateTimeStyle = .named
        formatter.unitsStyle = .full
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: doc.issueDate), to: cal.startOfDay(for: store.today)).day ?? 0
        let when = formatter.localizedString(from: DateComponents(day: -max(0, days)))
        return T("new.last", doc.kind.title, doc.customer.name, when)
    }

    /// Eine Karte: oben leise „nächste Nummer“ mit der Nummer, unten groß die Art und ein kurzer Satz.
    private func card(_ choice: Choice, kind: DocumentKind, title: String, detail: String, dark: Bool) -> some View {
        Button { choose(choice) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("new.nextNumber"))
                    .font(.app(.footnote))
                    .foregroundStyle(dark ? AppRecipe.onInk.opacity(0.7) : Palette.muted)
                Text(store.nextNumber(for: kind))
                    .font(.app(.body, .medium))
                    .monospacedDigit()
                    .kerning(1)
                    .foregroundStyle(dark ? AppRecipe.onInk : Palette.ink)
                    .padding(.top, 2)
                Spacer(minLength: 24)
                Text(title)
                    .font(.app(.title2, .semibold))
                    .foregroundStyle(dark ? AppRecipe.onInk : Palette.ink)
                Text(detail)
                    .font(.app(.subheadline))
                    .foregroundStyle(dark ? AppRecipe.onInk.opacity(0.7) : Palette.muted)
                    .lineLimit(isLargeText ? nil : 2)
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
