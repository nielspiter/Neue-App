import SwiftUI
import PhotoCore

/// Aus der Foto-Auswertung werden Vorschläge für Positionen. Jede Zeile ist als „Vorschlag – bitte prüfen“ markiert
/// und zählt erst, wenn der Nutzer sie übernimmt (Prüfliste und Summen ignorieren Vorschläge).
enum PhotoItems {
    static func lineItems(from analysis: RepairAnalysis) -> [LineItem] {
        let parts = analysis.costParts.filter { max($0.low, $0.high) > 0 }
        if !parts.isEmpty {
            return parts.map { part in
                let low = min(part.low, part.high), high = max(part.low, part.high)
                return LineItem(title: part.label, detail: T("photo.range", low.whole, high.whole),
                                quantityMilli: 1000, unit: .lumpSum, unitPriceCents: cents((low + high) / 2), isSuggestion: true)
            }
        }
        let cost = analysis.proCost.normalized
        guard cost.typical > 0 else { return [] }
        return [LineItem(title: analysis.issue.title, detail: T("photo.range", cost.low.whole, cost.high.whole),
                         quantityMilli: 1000, unit: .lumpSum, unitPriceCents: cents(cost.typical), isSuggestion: true)]
    }

    /// Auf volle Euro gerundet: Vorschläge sind Schätzungen, keine Cent-Angaben.
    static func cents(_ euros: Double) -> Int { Int((euros.rounded()) * 100) }
}

/// Ergebnis „Aus Foto“: erkannte Arbeit, Vorschläge mit Spanne, Knopf „Als Vorschläge übernehmen“.
struct PhotoSuggestionView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let analysis: RepairAnalysis
    let isDemo: Bool
    /// Kleinunternehmer: Vorschläge ohne „19 % MwSt.“ zeigen (FREIGABE.md Nr. 4).
    var isSmallBusiness = false
    let onRetake: () -> Void
    let onAdd: ([LineItem]) -> Void

    var body: some View {
        let items = PhotoItems.lineItems(from: analysis)
        NavigationStack {
            List {
                // Soll: Sicherheits-Sperre (Strom, Gas, Statik, Asbest) bleibt als Hinweis beim KI-Vorschlag erhalten.
                if let hazard = analysis.safety.hazardTitle {
                    Section {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(hazard).font(.headline)
                                if !analysis.safety.warning.isEmpty { Text(analysis.safety.warning).font(.subheadline) }
                                if analysis.safety.proOnly || Safety.proOnlyHazards.contains(analysis.safety.hazard) {
                                    Text(T("photo.safety.pro")).font(.footnote).foregroundStyle(.secondary)
                                }
                            }
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                Section {
                    HStack(spacing: 12) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 72, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(analysis.issue.title).font(.headline)
                            if !analysis.trade.isEmpty {
                                Text(analysis.trade).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                    }
                    if isDemo {
                        Label(T("photo.demo"), systemImage: "info.circle")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                if items.isEmpty {
                    Section {
                        Text(T("photo.none"))
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Section {
                        ForEach(items) { item in
                            LineItemRow(item: item, isSmallBusiness: isSmallBusiness)
                        }
                    } header: {
                        Text(T("photo.items"))
                    } footer: {
                        Text(T("photo.footer"))
                    }
                }
                Section {
                    if !items.isEmpty {
                        Button {
                            onAdd(items)
                        } label: {
                            Label(T("photo.add"), systemImage: "plus.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.primary)
                        .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                        .listRowBackground(Color.clear)
                    }
                    Button {
                        onRetake()
                    } label: {
                        Text(T("photo.retake")).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.secondary)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle(T("photo.title"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
