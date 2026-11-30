import SwiftUI
import PhotoCore

/// Farbe, Symbol und Worte je Urteil. Bewusst ohne grünes Häkchen: "nichts gefunden" ist kein "sicher".
struct VerdictStyle {
    let color: Color
    let symbol: String
    let title: String
    let subtitle: String

    init(_ verdict: Verdict, theme: Theme) {
        switch verdict.level {
        case .contains:
            color = Color(red: 0.80, green: 0.16, blue: 0.20)
            symbol = "xmark.octagon.fill"
            title = T("verdict.contains")
            subtitle = T("verdict.contains.sub")
        case .traces:
            color = Color(red: 0.88, green: 0.42, blue: 0.08)
            symbol = "exclamationmark.triangle.fill"
            title = T("verdict.traces")
            subtitle = verdict.tracesMatter ? T("verdict.traces.severe") : T("verdict.traces.sub")
        case .unclear:
            color = Color(red: 0.72, green: 0.52, blue: 0.0)
            symbol = "questionmark.diamond.fill"
            title = verdict.hits.isEmpty ? T("verdict.unclear.empty") : T("verdict.unclear")
            switch verdict.kind {
            case .dish, .menu: subtitle = T("verdict.unclear.ask")
            default: subtitle = verdict.readable == .full ? T("verdict.unclear.sub") : T("verdict.unclear.unreadable")
            }
        case .nothingFound:
            color = theme.accent
            symbol = "magnifyingglass.circle.fill"
            title = T("verdict.none")
            subtitle = T("verdict.none.sub")
        }
    }
}

/// Großes farbiges Band oben im Ergebnis.
struct VerdictBanner: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    let productName: String
    let brand: String

    var body: some View {
        let style = VerdictStyle(verdict, theme: theme)
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: style.symbol)
                    .font(.system(size: 44, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                VStack(alignment: .leading, spacing: 4) {
                    Text(style.title).font(theme.heading(.title2))
                    Text(style.subtitle).font(theme.font(.subheadline)).opacity(0.9)
                }
            }
            if !verdict.hits.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(verdict.hits) { hit in
                        HStack(spacing: 5) {
                            if let allergen = hit.allergen { Text(allergen.letter).font(.caption2.weight(.heavy)) }
                            Text(hit.title).font(theme.font(.footnote, weight: .semibold))
                            Text("· " + hit.status.title).font(theme.font(.caption)).opacity(0.85)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white.opacity(0.22)))
                    }
                }
            }
            if !productName.isEmpty {
                Divider().overlay(Color.white.opacity(0.4))
                VStack(alignment: .leading, spacing: 2) {
                    Text(productName).font(theme.font(.headline, weight: .semibold))
                    if !brand.isEmpty { Text(brand).font(theme.font(.subheadline)).opacity(0.85) }
                }
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: theme.cornerRadius + 6, style: .continuous).fill(style.color.gradient))
        .accessibilityElement(children: .combine)
    }
}

/// Runder Buchstabe der Allergen-Kennzeichnung (A bis R), wie auf vielen Speisekarten.
struct AllergenLetter: View {
    let allergen: Allergen
    var tint: Color
    var filled = true

    var body: some View {
        Text(allergen.letter)
            .font(.system(.footnote, design: .rounded, weight: .heavy))
            .frame(width: 26, height: 26)
            .foregroundStyle(filled ? .white : tint)
            .background(Circle().fill(filled ? AnyShapeStyle(tint) : AnyShapeStyle(tint.opacity(0.14))))
            .accessibilityHidden(true)
    }
}

/// Farbe je Befund.
extension FindingStatus {
    var color: Color {
        switch self {
        case .contains: return Color(red: 0.80, green: 0.16, blue: 0.20)
        case .traces: return Color(red: 0.88, green: 0.42, blue: 0.08)
        case .possible: return Color(red: 0.72, green: 0.52, blue: 0.0)
        }
    }
    var symbol: String {
        switch self {
        case .contains: return "xmark.circle.fill"
        case .traces: return "exclamationmark.triangle.fill"
        case .possible: return "questionmark.circle.fill"
        }
    }
}

/// Kleiner Punkt in der Farbe des Urteils (Listen).
struct VerdictDot: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict

    var body: some View {
        let style = VerdictStyle(verdict, theme: theme)
        Image(systemName: style.symbol)
            .font(.title3)
            .foregroundStyle(style.color)
            .accessibilityLabel(style.title)
    }
}

/// Auswahl, für wen gerade geprüft wird. Erscheint nur, wenn es mehr als eine Person gibt.
struct PersonPicker: View {
    @Environment(\.theme) private var theme
    let people: [Person]
    @Binding var activeID: String

    var body: some View {
        if people.count > 1 {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(people) { person in
                        let selected = person.id == Household.active(people, id: activeID).id
                        Button {
                            Haptics.tick()
                            activeID = person.id
                        } label: {
                            Label(person.name, systemImage: person.isMe ? "person.fill" : "person.2.fill")
                                .font(theme.font(.subheadline, weight: .semibold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .foregroundStyle(selected ? theme.onAccent : .primary)
                                .background(Capsule().fill(selected ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(theme.accent.opacity(0.1))))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("person.for", person.name))
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }
}

/// Stern für die Merkliste "passt für mich" der gerade gewählten Person.
struct FavoriteButton: View {
    @Environment(\.modelContext) private var context
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    @Bindable var check: Check

    var body: some View {
        let on = check.isFavorite(for: activeID)
        Button {
            Haptics.tick()
            check.toggleFavorite(for: activeID)
            try? context.save()
        } label: {
            Image(systemName: on ? "star.fill" : "star")
        }
        .accessibilityLabel(on ? T("favorite.remove") : T("favorite.add"))
    }
}
