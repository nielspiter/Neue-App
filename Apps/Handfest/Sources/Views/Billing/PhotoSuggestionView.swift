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
    /// Unsinnige Antworten der KI (keine Zahl, riesig, negativ) werden begrenzt.
    static func cents(_ euros: Double) -> Int {
        guard euros.isFinite else { return 0 }
        return Int(min(max(euros, 0), 1_000_000).rounded()) * 100
    }
}

/// Ergebnis „Aus Foto“: das Foto groß, darunter die erkannte Arbeit und die Vorschläge als Zeilen wie auf dem Blatt.
/// Unten fest die Summe der Vorschläge und EIN Hauptknopf; „Neues Foto“ steht oben.
struct PhotoSuggestionView: View {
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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    photo
                    VStack(alignment: .leading, spacing: 0) {
                        Text(analysis.issue.title)
                            .font(.app(.title2, .bold))
                            .foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                        if !analysis.trade.isEmpty {
                            Text(analysis.trade).font(.app(.body)).foregroundStyle(Palette.muted).padding(.top, 2)
                        }
                        if isDemo { small(T("photo.demo")).padding(.top, 8) }
                        safety
                        if items.isEmpty {
                            Text(T("photo.none")).font(.app(.body)).foregroundStyle(Palette.ink).padding(.top, 20)
                        } else {
                            suggestions(items)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 18)
                }
                .padding(.bottom, 32)
            }
            .background(Palette.canvas.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar(items) }
            .navigationTitle(T("photo.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !items.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(T("photo.retake"), action: onRetake).font(.app(.body, .semibold)).foregroundStyle(Palette.ink)
                    }
                }
            }
        }
    }

    private var photo: some View {
        Color.clear
            .frame(height: 230)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipped()
            .accessibilityHidden(true)
    }

    /// Soll: Der Hinweis bei Strom, Gas, Statik und Asbest bleibt beim KI-Vorschlag immer sichtbar.
    @ViewBuilder
    private var safety: some View {
        if let hazard = analysis.safety.hazardTitle {
            VStack(alignment: .leading, spacing: 4) {
                Text(hazard).font(.app(.headline)).foregroundStyle(Palette.alert)
                if !analysis.safety.warning.isEmpty {
                    Text(analysis.safety.warning).font(.app(.subheadline)).foregroundStyle(Palette.ink)
                }
                if analysis.safety.proOnly || Safety.proOnlyHazards.contains(analysis.safety.hazard) {
                    small(T("photo.safety.pro"))
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.alertSoft)
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
        }
    }

    private func suggestions(_ items: [LineItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GroupTitle(title: T("photo.items"))
            Rectangle().fill(Palette.ink).frame(height: 1.2)
            ForEach(items) { item in
                LineItemRow(item: item, isSmallBusiness: isSmallBusiness, showsBadge: false).padding(.vertical, 13)
                Rectangle().fill(Palette.line).frame(height: 1)
            }
            small(T("photo.footer")).padding(.top, 12)
        }
    }

    private func small(_ text: String) -> some View {
        Text(text).font(.app(.footnote)).foregroundStyle(Palette.muted)
    }

    private func bottomBar(_ items: [LineItem]) -> some View {
        ActionBar {
            if items.isEmpty {
                Button(T("photo.retake"), action: onRetake).buttonStyle(InkPillStyle())
            } else {
                SumAndButton(title: T("photo.sum"), amount: items.reduce(0) { $0 + $1.netCents }.euro) {
                    Button(T("photo.add")) { onAdd(items) }.buttonStyle(InkPillStyle())
                }
            }
        }
    }
}
