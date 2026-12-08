import SwiftUI
import PhotoCore

/// Wiederwert-Soll 3: Beim Warten baut sich das Inserat sichtbar auf, statt Sprüche. Zeigt nur, was der Vermittler
/// schon fertig und geprüft gemeldet hat (Art und Marke, Titel, Text, Zustand, Preis-Orientierung), in dieser Reihenfolge.
/// Kein Schein-Aufbau: Was noch nicht da ist, steht auch nicht da.
struct ListingBuildUpModel: Equatable {
    var kindLine: String?
    var title: String?
    var description: String?
    var condition: String?
    var price: String?

    init(_ partial: PartialAnalysis, locale: Locale = .current) {
        let kind = [partial.string("item.brand"), partial.string("item.category")].compactMap { $0 }
        kindLine = kind.isEmpty ? nil : kind.joined(separator: " · ")
        title = partial.string("listing.title")
        description = partial.string("listing.description")
        condition = partial.decode(Condition.self, at: "condition").map { T("buildup.condition", $0.title) }
        if let estimate = partial.decode(PriceEstimate.self, at: "price"), estimate.high > 0 {
            price = T("buildup.price", Money.range(estimate, locale: locale))
        } else {
            price = nil
        }
    }
}

struct ListingBuildUp: View {
    let partial: PartialAnalysis
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let model = ListingBuildUpModel(partial)
        VStack(alignment: .leading, spacing: 12) {
            Text(T("buildup.heading"))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.7))
            if let kind = model.kindLine {
                Text(kind)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                    .transition(.opacity)
            }
            if let title = model.title {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
            if let description = model.description {
                Text(description)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
            if let condition = model.condition {
                Label(condition, systemImage: "checkmark.seal")
                    .font(.subheadline)
                    .transition(.opacity)
            }
            if let price = model.price {
                Label(price, systemImage: "tag")
                    .font(.subheadline.weight(.semibold))
                    .transition(.opacity)
            }
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .environment(\.colorScheme, .dark)
        // Je Feld eingeblendet; bei „Bewegung reduzieren“ ohne Animation.
        .animation(WWMotion.animation(reduceMotion: reduceMotion, surfaceOn: true), value: partial.count)
        .accessibilityElement(children: .combine)
    }
}
