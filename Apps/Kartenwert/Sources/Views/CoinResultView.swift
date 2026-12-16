import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis für Münzen (Entwurf Ergebnis A1, Münz-Fassung): Urteil oben, Name, Land/Jahr/Prägezeichen, Seltenheit als Regler,
/// Wert je Erhaltungsgrad als Spanne, Metall und Gewicht (kein Schmelzwert in Euro), „Echte Verkäufe ansehen“, „In die Sammlung“.
struct CoinResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context

    let image: UIImage
    let analysis: CoinAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    var canReanalyze: Bool = false
    var onCorrect: ([String: String]) -> Void = { _ in }
    let onDone: (Bool) -> Void

    @State private var saved: CollectedCoin?
    @State private var confirmed: Bool?
    @State private var showCorrection = false

    private var isConfirmed: Bool { confirmed ?? (Confidence(analysis.identificationConfidence) != .low) }
    private var price: PriceEstimate { analysis.price.normalized }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .kwScreen()
            // Echter Titel, solange die Münze offen ist (Blindtest Claude Runde 4, Ausgabe Nr. 2).
            .navigationTitle(analysis.isUsable && !isConfirmed ? T("coin.choose.navTitle") : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved != nil) }
                }
            }
            // Leisten-Knöpfe neutral; der Akzent steht nur, wo er ausdrücklich gesetzt ist (Blindtest Claude Runde 5 Nr. 2).
            .tint(KWStyle.fg)
            .sheet(isPresented: $showCorrection) {
                CorrectionSheet(title: T("coin.fix.title"), fields: [
                    CorrectionField(label: T("fix.name"), value: analysis.coin.name),
                    CorrectionField(label: T("coin.fix.country"), value: analysis.coin.country),
                    CorrectionField(label: T("coin.fix.year"), placeholder: "1972", value: analysis.coin.year),
                    CorrectionField(label: T("coin.fix.mint"), placeholder: "D", value: analysis.coin.mintMark)
                ]) { changes in
                    onCorrect(changes)
                }
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "circle.dashed").font(.system(size: 64)).foregroundStyle(.secondary)
            Text(T("coin.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("coin.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.kwFilled)
        }
        .padding(28)
    }

    private var content: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 16) {
                    if isConfirmed {
                        // Münz-Fassung des Ergebnisses (Blindtest Claude Runde 3): Etikett (Land/Jahr/Zeichen) → gleich darunter die
                        // Wert-Karte mit Spanne, einem Urteil-Satz und einem Hinweis → Seltenheit → Zustand. Keine Urteil-Kapsel mehr.
                        header
                        valueCard
                        KWLabel {
                            // Beschriftung ist schon ein Wort wie „häufig“: keine zweite Skala darunter (sonst steht „häufig“ doppelt).
                            RarityMeter(fraction: analysis.rarityFraction, caption: Valuation.rarityWord(analysis.rarityFraction), showsScale: false)
                                .foregroundStyle(KWStyle.fg)
                        }
                        conditionCard
                        if !analysis.coin.metalLine.isEmpty { metalCard }
                        if analysis.authenticity.concerns { AuthenticityCard(authenticity: analysis.authenticity) }
                        VStack(alignment: .leading, spacing: 8) {
                            if !analysis.note.isEmpty {
                                Label(analysis.note, systemImage: "info.circle")
                                    .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                            }
                            if isDemo { DemoPill() }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        // Münz-Schritt wie bei Karten (Blindtest Claude Runde 4, Ausgabe): nur Überschrift, dein Foto und
                        // Frage für Frage; Wert, Seltenheit, Zustand und „In die Sammlung“ erst nach der Bestätigung.
                        editionChoice
                        if isDemo {
                            DemoPill().frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                // Münz-Schritt füllt den Bildschirm, damit die Antworten unten in der Daumenzone stehen (Blindtest Claude
                // Runde 5, Ausgabe Nr. 3); bei großer Schrift wird einfach gescrollt.
                .frame(minHeight: isConfirmed ? nil : max(proxy.size.height - 32, 0), alignment: .top)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if isConfirmed { actionBar }
        }
    }

    private var soldURL: URL? { CoinValuation.soldItemsURL(analysis) }

    /// Ergebnis-Moment wie bei Karten (Blindtest Claude Runde 5 Nr. 1, Runde 6 Nr. 2 und Münze Nr. 1): dein Münzfoto oben
    /// (höchstens 200 pt hoch), darunter Name, eine graue Unterzeile (Münze · Land · Jahr) und eine Zeile kleiner Abzeichen
    /// (Nennwert, Serie, Variante, Sicherheit); gleich danach die Wert-Karte als Held, ohne Scrollen sichtbar.
    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            ResultHeroPhoto(image: image)
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.coin.name)
                    .font(KWStyle.head(28, relativeTo: .title))
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text([T("kind.coin"), analysis.coin.issueLine].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                KWFlowLayout(spacing: 6) {
                    ForEach(coinChips, id: \.self) { text in
                        KWChip(text: text)
                    }
                    KWConfidenceChip(confidence: Confidence(analysis.identificationConfidence))
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 4)
        }
        .foregroundStyle(KWStyle.fg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Bei Unsicherheit Auswahl statt Raten (Kernablauf B3, Münz-Fassung): Überschrift, rundes Foto mit dem Erkannten in
    /// Grau, dann Frage für Frage mit Ja / Nein / Weiß nicht; kein Preis, solange die Münze offen ist.
    private var editionChoice: some View {
        // Ohne zweite Überschrift (Blindtest Claude Runde 5, Ausgabe Nr. 1): „Münze prüfen“ steht in der Leiste, die Frage
        // selbst ist die große Überschrift; die Antworten stehen unten (Spacer im `EditionPicker`).
        VStack(alignment: .leading, spacing: 20) {
            EditionPhoto(image: image, round: true, caption: recognisedLine)
            EditionPicker(options: coinOptions, isCoin: true, onFix: fixAction)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .foregroundStyle(KWStyle.fg)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    /// Abzeichen aus Nennwert, Serie und Variante („2 Euro“, „Bundesländer“), ohne doppelte Einträge.
    private var coinChips: [String] {
        var seen = Set<String>()
        return [analysis.coin.denomination, analysis.coin.series, analysis.coin.variant]
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
    }

    /// „5 Mark · Deutschland · 1975 · Prägezeichen D“ unter dem Foto.
    private var recognisedLine: String {
        [analysis.coin.name, analysis.coin.issueLine].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var fixAction: (() -> Void)? {
        guard canReanalyze else { return nil }
        return { showCorrection = true }
    }

    private var coinOptions: [EditionOption] {
        var list = [EditionOption(
            id: 0, code: "", title: analysis.coin.name, detail: analysis.coin.issueLine,
            hint: analysis.coin.variant,
            action: { withAnimation(.spring) { confirmed = true } }
        )]
        if canReanalyze {
            let candidates = (analysis.alternatives ?? []).filter { !$0.label.isEmpty }.prefix(3)
            let correct = onCorrect
            for (offset, candidate) in candidates.enumerated() {
                list.append(EditionOption(
                    id: offset + 1, code: "",
                    title: candidate.name.isEmpty ? analysis.coin.name : candidate.name,
                    detail: [candidate.year, candidate.mintMark.isEmpty ? "" : T("coin.mintMark", candidate.mintMark)]
                        .filter { !$0.isEmpty }.joined(separator: " · "),
                    hint: candidate.variant,
                    action: { correct([T("coin.fix.coin"): candidate.label]) }
                ))
            }
        }
        return list
    }

    /// Wert-Etikett: Spanne in Titelschrift (ohne Wertband), ein Urteil-Satz, Wert je Erhaltungsgrad (der geschätzte
    /// Zustand ist markiert), ein Hinweis mit (i) und „Echte Verkäufe ansehen“ als Textlink (Blindtest Claude Runde 3).
    private var valueCard: some View {
        let tier = CoinValuation.tier(of: analysis)
        return KWLabel {
            VStack(alignment: .leading, spacing: 10) {
                KWLabelHead(text: T("coin.value"))
                Text(Valuation.coarseRangeText(price.low, price.high, currency: price.currency))
                    .font(KWStyle.number(44))
                    .lineLimit(1).minimumScaleFactor(0.5)
                VerdictLine(tier: tier, sentence: T("coin.tier.\(tier.rawValue).tip"), presumed: true)
                let grades = analysis.gradePrices ?? []
                if !grades.isEmpty {
                    VStack(spacing: 2) {
                        ForEach(grades, id: \.self) { row in
                            let isCurrent = row.grade == analysis.condition.grade
                            // „deine“-Zeile leicht getönt, Pille mit Akzent-Schrift auf Weiß statt satter Akzent-Fläche
                            // (Blindtest Claude Runde 6, Münze Nr. 3: der Preis bleibt das Stärkste).
                            HStack {
                                Text(row.title).font(KWStyle.body(15, weight: isCurrent ? .semibold : .regular, relativeTo: .subheadline))
                                if isCurrent {
                                    Text(T("coin.grade.yours"))
                                        .font(KWStyle.body(12, weight: .semibold, relativeTo: .caption2))
                                        .foregroundStyle(KWStyle.ac)
                                        .padding(.horizontal, 8).padding(.vertical, 2)
                                        .background(KWStyle.card, in: Capsule())
                                }
                                Spacer()
                                Text(Valuation.coarseRangeText(row.low, row.high, currency: price.currency))
                                    .font(isCurrent ? KWStyle.price(15) : KWStyle.body(15, relativeTo: .subheadline).monospacedDigit())
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(isCurrent ? KWStyle.acTint : Color.clear,
                                        in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .padding(.horizontal, -10)
                        }
                    }
                } else {
                    Text(T("coin.faceValue")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                }
                // Genau ein Hinweis; aufgeklappt: für welchen Zustand, keine Kauf- oder Anlage-Empfehlung, Echtheit, Link.
                KWCaveat(text: T("caveat.estimate"), details: [
                    T("coin.value.basis", analysis.condition.title),
                    T("coin.disclaimer"),
                    soldURL != nil ? T("sold.footnote") : ""
                ])
                SoldItemsButton(url: soldURL)
            }
            .foregroundStyle(KWStyle.fg)
        }
    }

    /// Zustand in einfachen Worten, immer „nach Foto geschätzt“.
    private var conditionCard: some View {
        KWLabel {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    KWLabelHead(text: T("coin.condition"))
                    Text(analysis.condition.title).font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                }
                if !analysis.condition.wear.isEmpty {
                    Label(analysis.condition.wear, systemImage: "hand.point.up.left").font(KWStyle.body(15, relativeTo: .subheadline))
                }
                if !analysis.condition.scratches.isEmpty {
                    Label(analysis.condition.scratches, systemImage: "scribble").font(KWStyle.body(15, relativeTo: .subheadline))
                }
                if !analysis.condition.toning.isEmpty {
                    Label(analysis.condition.toning, systemImage: "drop.halffull").font(KWStyle.body(15, relativeTo: .subheadline))
                }
                Text(T("coin.condition.photo")).font(KWStyle.body(12, relativeTo: .caption)).foregroundStyle(KWStyle.mute)
            }
            .foregroundStyle(KWStyle.fg)
        }
    }

    private var metalCard: some View {
        KWLabel {
            HStack(spacing: 12) {
                Image(systemName: "scalemass").font(.title3).foregroundStyle(KWStyle.fg)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("coin.metal")).font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                    Text(analysis.coin.metalLine).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    if analysis.coin.isPrecious {
                        Text(T("coin.metal.noMelt")).font(KWStyle.body(12, relativeTo: .caption)).foregroundStyle(KWStyle.mute)
                    }
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(KWStyle.fg)
        }
    }

    /// Unten nur ein Hauptknopf „In die Sammlung“; „Echte Verkäufe ansehen“ steht als Textlink in der Wert-Karte.
    private var actionBar: some View {
        VStack(spacing: 10) {
            if saved == nil {
                Button { save() } label: {
                    Label(T("result.add"), systemImage: "plus")
                }
                .buttonStyle(.kwFilled)
                .disabled(!analysis.isUsable)
            } else {
                Label(T("coin.added"), systemImage: "checkmark.circle.fill")
                    .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline)).foregroundStyle(KWStyle.fg)
                Button { onRetake() } label: {
                    Label(T("coin.next"), systemImage: "viewfinder")
                }
                .buttonStyle(.kwFilled)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background {
            VStack(spacing: 0) {
                Rectangle().fill(KWStyle.line).frame(height: KWStyle.hairline)
                KWStyle.bg
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    private func save() {
        Haptics.success()
        let coin = CollectedCoin(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image))
        coin.identityConfirmed = isConfirmed
        context.insert(coin)
        try? context.save()
        withAnimation { saved = coin }
    }
}
