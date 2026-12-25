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

/// Blatt hinter dem Plus: zwei kleine Blätter nebeneinander, Angebot und Rechnung, je mit der nächsten Nummer. Darunter der
/// kürzeste Weg von der Baustelle: „Mit Aufmaß beginnen“. „Aus Foto“ steht auf dem Blatt, nicht hier.
/// Bei sehr großer Schrift liegen die Blätter untereinander und die Seite rollt.
struct NewDocumentSheet: View {
    enum Choice { case invoice, offer, measure }

    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onChoose: (Choice) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let papers = isLargeText ? AnyLayout(VStackLayout(spacing: 14)) : AnyLayout(HStackLayout(spacing: 14))
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("new.title"))
                    .font(.app(.title2, .semibold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 30)
                    .padding(.bottom, 20)
                papers {
                    paper(.offer, kind: .offer, title: T("new.offer"), detail: T("new.offer.short"))
                    paper(.invoice, kind: .invoice, title: T("new.invoice"), detail: T("new.invoice.short"))
                }
                measureRow.padding(.top, 18)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.desk.ignoresSafeArea())
        .presentationDetents(isLargeText ? [.large] : [.height(400), .large])
        .presentationDragIndicator(.visible)
    }

    private var isLargeText: Bool { typeSize >= .xxxLarge }

    private func choose(_ choice: Choice) {
        Haptics.tap()
        dismiss()
        onChoose(choice)
    }

    /// Ein kleines Blatt: oben die Art, darunter die Nummer, die es bekommt, unten ein kurzer Satz.
    private func paper(_ choice: Choice, kind: DocumentKind, title: String, detail: String) -> some View {
        let number = store.nextNumber(for: kind)
        return Button { choose(choice) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.app(.title3, .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(number)
                    .font(.app(.subheadline))
                    .monospacedDigit()
                    .foregroundStyle(Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.top, 2)
                Rectangle().fill(Palette.ink).frame(height: 1.2).padding(.top, 10)
                // Leere Zeilen, die gleich ausgefüllt werden.
                ForEach(0..<2, id: \.self) { _ in
                    Rectangle().fill(Palette.line).frame(height: 1).padding(.top, 15)
                }
                Spacer(minLength: 16)
                Text(detail)
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.leading)
            }
            .foregroundStyle(Palette.ink)
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 172, alignment: .leading)
            .paperSurface(marks: false)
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
            HStack(spacing: 16) {
                WallSketch(walls: [CGSize(width: 4.8, height: 2.5)], showsLabels: false)
                    .frame(width: 108, height: 76)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("new.measure")).font(.app(.body, .semibold)).foregroundStyle(Palette.ink)
                    Text(T("new.measure.sub")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.app(.footnote, .semibold))
                    .foregroundStyle(Palette.faint)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
