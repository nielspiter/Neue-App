import SwiftUI
import PhotoCore

/// Gratis-Grenze für neue Dokumente: ohne Abo drei Angebote oder Rechnungen, dann die Bezahlseite.
@MainActor
enum NewDocument {
    nonisolated static let freeDocuments = 3

    static func mayCreate(store: BillingStore, core: CoreServices) -> Bool {
        allow(isAllowed(count: store.documentCount, hasAccess: core.purchases.hasAccess), core)
    }

    /// Die Grenze selbst; jeder Weg zu einem neuen Dokument fragt hier.
    nonisolated static func isAllowed(count: Int, hasAccess: Bool) -> Bool { hasAccess || count < freeDocuments }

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

/// Blatt hinter „Neu“: drei schlichte Zeilen, Angebot und Rechnung mit ihrer nächsten Nummer und der kürzeste Weg von
/// der Baustelle, „Mit Aufmaß beginnen“. „Aus Foto“ steht beim Schreiben unter „Position hinzufügen“.
struct NewDocumentSheet: View {
    enum Choice { case invoice, offer, measure }

    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let onChoose: (Choice) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("new.title"))
                    .font(.app(.title2, .semibold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 30)
                    .padding(.bottom, 10)
                row(.offer, title: T("new.offer"), number: store.nextNumber(for: .offer))
                Hairline()
                row(.invoice, title: T("new.invoice"), number: store.nextNumber(for: .invoice))
                Hairline()
                measureRow
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.canvas.ignoresSafeArea())
        .presentationDetents(typeSize >= .xxxLarge ? [.large] : [.height(310), .large])
        .presentationDragIndicator(.visible)
    }

    private func choose(_ choice: Choice) {
        Haptics.tap()
        dismiss()
        onChoose(choice)
    }

    private func row(_ choice: Choice, title: String, number: String) -> some View {
        Button { choose(choice) } label: {
            HStack(spacing: 14) {
                SideBySide(alignment: .firstTextBaseline) {
                    Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                } trailing: {
                    Text(number).font(.app(.body)).monospacedDigit().foregroundStyle(Palette.muted)
                }
                RowArrow()
            }
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityHint(T("new.nextNumber") + " " + number)
        .accessibilityAddTraits(.isButton)
    }

    private var measureRow: some View {
        Button { choose(.measure) } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("new.measure")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                    Text(T("new.measure.sub")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                WallMini(measurement: .example)
                RowArrow()
            }
            .padding(.vertical, 11)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
