import SwiftUI
import PhotoCore

/// Der Prüfbericht: Urteil groß in einer Zeile, darunter das Markenzeichen "angestrichenes Etikett": die gelesene
/// Zutatenliste als Fließtext, Treffer auf rotem Balken, Spuren auf gelbem (bei schwerer Allergie auf rotem mit
/// gestrichelter Innenlinie, D6). Jede Aussage steht nur einmal.
/// Wird im Ergebnis direkt nach dem Foto und im Verlauf genutzt.
struct CheckReport: View {
    @Environment(\.theme) private var theme
    let analysis: AllergenAnalysis
    let profile: AllergyProfile
    let productName: String
    let brand: String
    let photos: [UIImage]
    /// Unterschiede zur letzten Prüfung desselben Produkts (nil = keine frühere Prüfung).
    let changes: [RecipeChange]?
    let previousDate: Date?
    /// Name der Person, wenn nicht "ich".
    var personName: String? = nil
    /// Berichtigung des gelesenen Texts (nil = nicht möglich).
    var onCorrect: (() -> Void)? = nil

    @State private var showOthers = false
    @State private var showTranslations = true
    @State private var spot: SpotRequest?

    private var verdict: Verdict { AllergenCheck.verdict(for: analysis, profile: profile) }

    static let ingredientsID = "ingredients"
    /// D18 (Lauf 4): gedrängterer Prüfbericht. Zeilenabstand im Fließtext 2 pt, Wörter oben/unten 1 pt.
    static let lineSpacing: CGFloat = 2
    static let wordVerticalPadding: CGFloat = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            VerdictHeader(verdict: verdict, personName: personName, productName: productName, brand: brand)
            if showsNextStep { nextStepLine }
            // Geänderte Rezeptur ist eine Warnung und steht oben. "Gleiche Allergene wie am …" steht unter den
            // Begründungen und nur, wenn die frühere Prüfung an einem anderen Tag war (Design-Prüfung Lauf 2).
            if let changes, !changes.isEmpty { changeCard(changes) }
            if analysis.kind == .label || !analysis.ingredients.isEmpty { labelSection.id(CheckReport.ingredientsID) }
            if let changes, changes.isEmpty, CheckReport.showsSameCard(previousDate: previousDate) { changeCard(changes) }
            if !photos.isEmpty && analysis.ingredients.isEmpty { photoStrip }
            if analysis.kind == .menu && !analysis.dishes.isEmpty { dishesSection }
            if let claims = analysis.claims, !claims.isEmpty { claimsLine(claims) }
            let others = AllergenCheck.others(in: analysis, profile: profile)
            if !others.isEmpty { othersSection(others) }
            notes
        }
        .sheet(item: $spot) { request in
            PhotoSpotView(image: request.image, term: request.term)
        }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotSpot YES` öffnet die Stelle des ersten Treffers im Foto.
            if UserDefaults.standard.bool(forKey: "shotSpot"), spot == nil, let photo = photos.first,
               let first = LabelMarking.make(analysis, profile: profile, translated: false).ingredients.first(where: { $0.status != nil }) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { spot = SpotRequest(image: photo, term: first.term) }
            }
        }
    }

    /// Hauptschritt nur, wenn er etwas Neues sagt (bei "enthält" steht alles schon in der Überschrift).
    private var showsNextStep: Bool {
        verdict.level == .unclear || verdict.level == .nothingFound || analysis.kind != .label
    }

    private var nextStepLine: some View {
        Text(AllergenCheck.nextStep(verdict, personName: personName))
            .font(theme.font(.body))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Angestrichenes Etikett

    private var labelSection: some View {
        let marking = LabelMarking.make(analysis, profile: profile, translated: showTranslations)
        let hasTranslation = analysis.ingredients.contains { $0.shownTranslation != nil }
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(readingText)
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(Color.readableSecondary)
                Spacer()
                if hasTranslation {
                    Button(showTranslations ? T("report.original") : T("report.translate")) {
                        showTranslations.toggle()
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                    .tint(theme.accent)
                }
            }
            if marking.ingredients.isEmpty {
                Text(analysis.listReadable == .none ? T("report.unreadable.none") : T("report.unreadable.partial"))
                    .font(theme.font(.body))
                    .foregroundStyle(Palette.ink)
            } else {
                WordFlow(lineSpacing: CheckReport.lineSpacing) {
                    ForEach(marking.ingredients) { word in wordView(word) }
                    if analysis.listReadable != .full { gapView }
                }
            }
            if !marking.traces.isEmpty {
                WordFlow(lineSpacing: CheckReport.lineSpacing) {
                    ForEach(marking.traces) { word in wordView(word) }
                }
            }
            if !reasons.isEmpty { reasonsList }
            Text(T("report.matching", AllergenTable.stand))
                .font(theme.font(.caption))
                .foregroundStyle(Color.readableSecondary)
            if let onCorrect {
                Button(action: onCorrect) { Label(T("report.correct"), systemImage: "pencil.line") }
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
            }
        }
    }

    private var readingText: String {
        switch analysis.listReadable {
        case .full: return T("report.read.full", analysis.ingredients.count)
        case .partial: return T("report.read.partial")
        case .none: return T("report.read.none")
        }
    }

    /// D12: Der Balken umfasst nur das Wort (3 pt Innenabstand, Ecke 3 pt); Satzzeichen und Leerzeichen stehen
    /// unmarkiert daneben, damit der Balken nicht am Folgewort klebt.
    @ViewBuilder
    private func wordView(_ word: MarkedWord) -> some View {
        if let status = word.status {
            let tone = status.tone(tracesMatter: profile.severity.tracesMatter)
            HStack(spacing: 0) {
                if !word.lead.isEmpty { plainText(word.lead) }
                Button {
                    if let photo = photos.first { spot = SpotRequest(image: photo, term: word.term) }
                } label: {
                    Text(word.text)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(tone.onFill)
                        .padding(.vertical, CheckReport.wordVerticalPadding)
                        .padding(.horizontal, 3)
                        .background(MarkFill(tone: tone))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("report.mark.a11y", word.term, status.title))
                .accessibilityHint(photos.isEmpty ? "" : T("report.mark.hint"))
                plainText(word.tail)
                    .padding(.leading, 1)
                    .accessibilityHidden(true)
            }
        } else {
            plainText(word.full)
        }
    }

    private func plainText(_ text: String) -> some View {
        Text(text)
            .font(.title3)
            .foregroundStyle(Palette.rest)
            .padding(.vertical, CheckReport.wordVerticalPadding)
    }

    /// Nicht gelesene Stelle als schraffierte Lücke im Text.
    private var gapView: some View {
        Text(T("report.gap"))
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Hatching().clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous)))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Palette.rest.opacity(0.6), lineWidth: 1))
            .accessibilityLabel(T("report.gap.a11y"))
    }

    /// Warum etwas markiert ist (Begründung), und was nur die KI vermutet (steht nicht im Text).
    private var reasons: [Hit] { verdict.hits }

    private var reasonsList: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(reasons) { hit in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    MarkDot(tone: hit.status.tone(tracesMatter: profile.severity.tracesMatter))
                    Text(hit.fromText ? hit.reason : hit.reason + " · " + T("report.fromAI"))
                        .font(theme.font(.footnote))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Fotos (Gericht, Speisekarte)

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
        VStack(alignment: .leading, spacing: 8) {
            if changes.isEmpty {
                Label(T("report.same", previousText), systemImage: "equal.circle")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
            } else {
                Label(T("report.changed", previousText), systemImage: "arrow.triangle.2.circlepath")
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                ForEach(changes) { change in
                    HStack(spacing: 8) {
                        Image(systemName: change.isWorse ? "arrow.up" : "arrow.down")
                            .foregroundStyle(change.isWorse ? Palette.redInk : Color.readableSecondary)
                        Text(change.title).font(theme.font(.subheadline, weight: .semibold))
                        Spacer()
                        Text("\(change.before?.title ?? T("status.none")) → \(change.after?.title ?? T("status.none"))")
                            .font(theme.font(.footnote))
                            .foregroundStyle(Color.readableSecondary)
                    }
                    .accessibilityElement(children: .combine)
                }
                Text(T("report.changed.hint")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    /// "Gleiche Allergene wie bei deiner Prüfung am …" nur, wenn diese Prüfung an einem anderen Tag war als heute
    /// (am selben Tag wirkt die Karte leer: "wie am heute").
    static func showsSameCard(previousDate: Date?, now: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let previousDate else { return false }
        return !calendar.isDate(previousDate, inSameDayAs: now)
    }

    private var previousText: String {
        previousDate?.formatted(date: .abbreviated, time: .omitted) ?? ""
    }

    /// Was der Hersteller selbst angibt (z. B. "glutenfrei"). Information, du entscheidest selbst.
    private func claimsLine(_ claims: [String]) -> some View {
        Label(T("report.claims", claims.joined(separator: ", ")), systemImage: "tag")
            .font(theme.font(.footnote))
            .foregroundStyle(Color.readableSecondary)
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
                Text(T("report.dishes.ask")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
        }
    }

    private func dishRow(_ dish: MenuDish, hits: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(dish.name).font(theme.font(.headline, weight: .semibold))
                Spacer()
                HStack(spacing: 3) {
                    ForEach(dish.allergens, id: \.self) { allergen in
                        AllergenLetter(allergen: allergen, tint: profile.contains(allergen) ? Palette.red : Palette.rest,
                                       filled: profile.contains(allergen))
                    }
                }
            }
            if !hits.isEmpty {
                Text(T("report.dish.hits", hits.joined(separator: ", ")))
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.redInk)
            }
            if !dish.note.isEmpty {
                Text(dish.note).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
            Divider().padding(.top, 4)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Weitere Allergene

    private func othersSection(_ others: [OtherFinding]) -> some View {
        DisclosureGroup(isExpanded: $showOthers) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(others) { other in
                    HStack(spacing: 10) {
                        AllergenLetter(allergen: other.allergen, tint: Palette.rest, filled: false)
                        Text(other.allergen.title).font(theme.font(.subheadline))
                        Spacer()
                        Text(other.detection.status.title).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                    }
                }
                Text(T("report.others.hint")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
            .padding(.top, 8)
        } label: {
            Text(T("report.others", others.count)).font(theme.font(.subheadline, weight: .semibold))
        }
        .tint(theme.accent)
    }

    // MARK: Hinweise

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !analysis.note.isEmpty {
                Text(analysis.note)
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
            }
            if !analysis.tip.isEmpty {
                Label(analysis.tip, systemImage: "lightbulb")
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
            }
            if profile.severity == .severe {
                Label(T("report.severe"), systemImage: "cross.case")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(Palette.ink)
            }
            if verdict.level != .nothingFound {
                Label(T("report.ask.source"), systemImage: "person.fill.questionmark")
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
            }
            mistakeButton
            MedicalDisclaimer(text: T("report.disclaimer"))
        }
    }

    /// "Fehler melden": Mail an die Support-Adresse, solange keine eingetragen ist derselbe Text zum Teilen.
    @ViewBuilder
    private var mistakeButton: some View {
        let title = VerdictStyle(verdict, theme: theme).title
        let report = MistakeReport.body(analysis: analysis, verdict: verdict, verdictTitle: title,
                                        productName: productName, brand: brand)
        let subject = MistakeReport.subject(productName: productName)
        if let url = MistakeReport.mailURL(subject: subject, body: report) {
            Link(destination: url) {
                Label(T("report.wrong"), systemImage: "envelope")
                    .font(theme.font(.footnote, weight: .semibold))
            }
            .tint(theme.accent)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                ShareLink(item: report, subject: Text(subject)) {
                    Label(T("report.share"), systemImage: "square.and.arrow.up")
                        .font(theme.font(.footnote, weight: .semibold))
                }
                .tint(theme.accent)
                Text(T("report.share.hint")).font(theme.font(.caption)).foregroundStyle(Color.readableSecondary)
            }
        }
    }
}

/// Welche Stelle im Foto gezeigt werden soll.
struct SpotRequest: Identifiable {
    let id = UUID()
    let image: UIImage
    let term: String
}
