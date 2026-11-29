import SwiftUI
import PhotoCore

/// Der Prüfbericht: Urteil groß, dann eigene Treffer getrennt nach "enthält", "Spuren" und "möglich",
/// dann die Zutatenliste mit Markierungen. Wird im Ergebnis direkt nach dem Foto und im Verlauf genutzt.
struct CheckReport: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let analysis: AllergenAnalysis
    let profile: AllergyProfile
    let productName: String
    let brand: String
    let photos: [UIImage]
    /// Unterschiede zur letzten Prüfung desselben Produkts (nil = keine frühere Prüfung).
    let changes: [RecipeChange]?
    let previousDate: Date?
    /// Beide Listen vollständig gelesen? Sonst kein „gleich geblieben“.
    var comparable: Bool = true
    /// Name der Person, wenn nicht "ich".
    var personName: String? = nil
    /// Berichtigung des gelesenen Texts (nil = nicht möglich).
    var onCorrect: (() -> Void)? = nil

    @State private var showOthers = false
    @State private var showTranslations = true

    private var verdict: Verdict { AllergenCheck.verdict(for: analysis, profile: profile) }

    static let ingredientsID = "ingredients"

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VerdictBanner(verdict: verdict, productName: productName, brand: brand)
            nextStepCard
            if analysis.kind == .label { readingLine }
            if let claims = analysis.claims, !claims.isEmpty { claimsLine(claims) }
            if !photos.isEmpty { photoStrip }
            if let changes { changeCard(changes) }
            if profile.isEmpty { emptyProfileCard }
            if analysis.kind == .label && analysis.listReadable != .full { readabilityCard }
            hitSection(T("report.contains"), hits: verdict.contains, footer: nil)
            hitSection(T("report.traces"), hits: verdict.traces,
                       footer: analysis.tracesStatement.isEmpty ? nil : "„\(analysis.tracesStatement)“")
            hitSection(T("report.possible"), hits: verdict.possible, footer: T("report.possible.footer"))
            if analysis.kind == .menu && !analysis.dishes.isEmpty { dishesSection }
            if !analysis.ingredients.isEmpty { ingredientsSection.id(CheckReport.ingredientsID) }
            let others = AllergenCheck.others(in: analysis, profile: profile)
            if !others.isEmpty { othersSection(others) }
            notes
        }
    }

    // MARK: Hauptschritt und Lesestand

    private var nextStepCard: some View {
        Label {
            Text(AllergenCheck.nextStep(verdict, personName: personName))
                .font(theme.font(.headline, weight: .semibold))
        } icon: {
            Image(systemName: "arrow.right.circle.fill").foregroundStyle(theme.accent)
        }
        .padding(.horizontal, 4)
    }

    private var readingLine: some View {
        let (symbol, text): (String, String) = {
            switch analysis.listReadable {
            case .full: return ("checkmark.circle", T("report.read.full", analysis.ingredients.count))
            case .partial: return ("circle.lefthalf.filled", T("report.read.partial"))
            case .none: return ("xmark.circle", T("report.read.none"))
            }
        }()
        return Label(text, systemImage: symbol)
            .font(theme.font(.footnote, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
    }

    /// Was der Hersteller selbst angibt (z. B. "glutenfrei"). Wie bei Is It GF: Information, du entscheidest selbst.
    private func claimsLine(_ claims: [String]) -> some View {
        Label(T("report.claims", claims.joined(separator: ", ")), systemImage: "tag")
            .font(theme.font(.footnote))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
    }

    // MARK: Fotos

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(photos.enumerated()), id: \.offset) { _, image in
                    Image(uiImage: image)
                        .resizable().scaledToFill()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Rezeptur geändert?

    private func changeCard(_ changes: [RecipeChange]) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                if changes.isEmpty && !comparable {
                    Label(T("report.same.unsure", previousText), systemImage: "questionmark.circle.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(.orange)
                } else if changes.isEmpty {
                    Label(T("report.same", previousText), systemImage: "equal.circle.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(theme.accent)
                } else {
                    Label(T("report.changed", previousText), systemImage: "arrow.triangle.2.circlepath.circle.fill")
                        .font(theme.font(.headline, weight: .semibold))
                        .foregroundStyle(FindingStatus.traces.color)
                    ForEach(changes) { change in
                        HStack(spacing: 8) {
                            Image(systemName: change.isWorse ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                                .foregroundStyle(change.isWorse ? FindingStatus.contains.color : .secondary)
                            Text(change.title).font(theme.font(.subheadline, weight: .semibold))
                            Spacer()
                            Text("\(change.before?.title ?? T("status.none")) → \(change.after?.title ?? T("status.none"))")
                                .font(theme.font(.footnote))
                                .foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    Text(T("report.changed.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var previousText: String {
        previousDate?.formatted(date: .abbreviated, time: .omitted) ?? ""
    }

    private var emptyProfileCard: some View {
        Card {
            Label(T("report.noProfile"), systemImage: "person.crop.circle.badge.exclamationmark")
                .font(theme.font(.subheadline))
        }
    }

    private var readabilityCard: some View {
        Label {
            Text(analysis.listReadable == .none ? T("report.unreadable.none") : T("report.unreadable.partial"))
        } icon: {
            Image(systemName: "eye.trianglebadge.exclamationmark").foregroundStyle(FindingStatus.possible.color)
        }
        .font(theme.font(.subheadline))
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FindingStatus.possible.color.opacity(0.12), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
    }

    // MARK: Treffer

    @ViewBuilder
    private func hitSection(_ title: String, hits: [Hit], footer: String?) -> some View {
        if !hits.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title, trailing: "\(hits.count)")
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(hits) { hit in
                            HStack(alignment: .top, spacing: 12) {
                                if let allergen = hit.allergen {
                                    AllergenLetter(allergen: allergen, tint: hit.status.color)
                                } else {
                                    Image(systemName: "plus.circle.fill").font(.title3).foregroundStyle(hit.status.color).frame(width: 26)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(hit.title).font(theme.font(.headline, weight: .semibold))
                                    Text(hit.reason).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                    if !hit.fromText {
                                        Text(T("report.fromAI")).font(theme.font(.caption2, weight: .semibold)).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer(minLength: 0)
                                Image(systemName: hit.status.symbol).foregroundStyle(hit.status.color)
                            }
                            .accessibilityElement(children: .combine)
                        }
                        if let footer {
                            Text(footer).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    // MARK: Speisekarte

    private var dishesSection: some View {
        let flagged = analysis.dishes.filter { !AllergenCheck.personalHits($0, profile: profile).isEmpty }
        let rest = analysis.dishes.filter { AllergenCheck.personalHits($0, profile: profile).isEmpty }
        return VStack(alignment: .leading, spacing: 10) {
            if !flagged.isEmpty {
                SectionHeader(T("report.dishes.flagged"), trailing: "\(flagged.count)")
                ForEach(flagged, id: \.self) { dish in dishRow(dish, hits: AllergenCheck.personalHits(dish, profile: profile)) }
            }
            if !rest.isEmpty {
                SectionHeader(T("report.dishes.rest"), trailing: "\(rest.count)")
                ForEach(rest, id: \.self) { dish in dishRow(dish, hits: []) }
                Text(T("report.dishes.ask")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    private func dishRow(_ dish: MenuDish, hits: [String]) -> some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(dish.name).font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    HStack(spacing: 3) {
                        ForEach(dish.allergens, id: \.self) { allergen in
                            AllergenLetter(allergen: allergen, tint: profile.contains(allergen) ? FindingStatus.contains.color : .secondary,
                                           filled: profile.contains(allergen))
                        }
                    }
                }
                if !hits.isEmpty {
                    Text(T("report.dish.hits", hits.joined(separator: ", ")))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(FindingStatus.contains.color)
                }
                if !dish.note.isEmpty {
                    Text(dish.note).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Zutatenliste

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionHeader(T("report.ingredients"))
                if analysis.ingredients.contains(where: { $0.shownTranslation != nil }) {
                    Toggle(T("report.translate"), isOn: $showTranslations)
                        .toggleStyle(.button)
                        .font(theme.font(.caption, weight: .semibold))
                        .tint(theme.accent)
                }
            }
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(analysis.ingredients.enumerated()), id: \.offset) { _, ingredient in
                        ingredientRow(ingredient)
                    }
                    if !analysis.tracesStatement.isEmpty {
                        Divider()
                        Text(analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal)
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                }
            }
            Text(T("report.matching", AllergenTable.stand)).font(theme.font(.caption)).foregroundStyle(.secondary)
            if let onCorrect {
                Button(action: onCorrect) { Label(T("report.correct"), systemImage: "pencil.line") }
                    .buttonStyle(.secondary)
            }
        }
    }

    private func ingredientRow(_ ingredient: Ingredient) -> some View {
        let personal = AllergenCheck.isPersonal(ingredient, profile: profile)
        let found = Detector.allergens(in: ingredient)
        return HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(personal ? FindingStatus.contains.color : (found.isEmpty ? Color.secondary.opacity(0.3) : Color.secondary))
                .frame(width: 8, height: 8)
                .padding(.top, 7)
            VStack(alignment: .leading, spacing: 2) {
                Text(ingredient.text)
                    .font(theme.font(.body, weight: personal ? .bold : .regular))
                    .foregroundStyle(personal ? FindingStatus.contains.color : .primary)
                if showTranslations, let translation = ingredient.shownTranslation {
                    Text(translation).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            HStack(spacing: 3) {
                ForEach(found, id: \.self) { allergen in
                    AllergenLetter(allergen: allergen, tint: profile.contains(allergen) ? FindingStatus.contains.color : .secondary,
                                   filled: profile.contains(allergen))
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(personal ? T("report.ingredient.a11y", ingredient.text) : ingredient.text)
    }

    // MARK: Weitere Allergene

    private func othersSection(_ others: [OtherFinding]) -> some View {
        Card {
            DisclosureGroup(isExpanded: $showOthers) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(others) { other in
                        HStack(spacing: 10) {
                            AllergenLetter(allergen: other.allergen, tint: .secondary, filled: false)
                            Text(other.allergen.title).font(theme.font(.subheadline))
                            Spacer()
                            Text(other.detection.status.title).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                    }
                    Text(T("report.others.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                .padding(.top, 8)
            } label: {
                Text(T("report.others", others.count)).font(theme.font(.subheadline, weight: .semibold))
            }
            .tint(theme.accent)
        }
    }

    // MARK: Hinweise

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !analysis.note.isEmpty {
                Label(analysis.note, systemImage: "text.bubble.fill")
                    .font(theme.font(.subheadline))
            }
            if !analysis.tip.isEmpty {
                Label(analysis.tip, systemImage: "lightbulb.fill")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
            if profile.severity == .severe {
                Label(T("report.severe"), systemImage: "cross.case.fill")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(FindingStatus.contains.color)
            }
            if verdict.level != .nothingFound {
                Label(T("report.ask.source"), systemImage: "person.fill.questionmark")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
            if let support = core.config.legal.support {
                Link(destination: support) {
                    Label(T("report.wrong"), systemImage: "exclamationmark.bubble")
                        .font(theme.font(.footnote, weight: .semibold))
                }
                .tint(theme.accent)
            }
            MedicalDisclaimer(text: T("report.disclaimer"))
        }
    }
}
