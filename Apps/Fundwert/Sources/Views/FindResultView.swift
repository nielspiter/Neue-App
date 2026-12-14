import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto, aufgebaut wie ein Eintrag im Auktionskatalog:
/// Objekt, Datierung, Schätzwert, Merkmale, Echtheit, Zustand, nächste Schritte.
struct FindResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    let analysis: AntiqueAnalysis
    let isDemo: Bool
    /// Preis am Flohmarkt-Stand (0 = normale Einschätzung).
    let askingPrice: Double
    /// Kurzer Weg „Marke zeigen“: Marke zuerst, alles als Ähnlichkeit.
    var markLookup = false
    let onRetake: () -> Void
    /// Schließen; optional mit dem Menüpunkt, der danach gezeigt werden soll.
    let onDone: (String?) -> Void

    @State private var savedFind: Find?
    @State private var showDetail = false
    @State private var showBuyPrice = false
    @State private var paidText = ""
    @State private var showRefine = false
    @State private var showAsk = false
    /// Selbst nachgesehener Wert (verkaufte Stücke), wird beim Speichern übernommen.
    @State private var checkedValue: Double = 0

    private var isFlea: Bool { askingPrice > 0 }
    private var undetermined: Bool { Valuation.isUndetermined(analysis) }

    /// Dieselbe Aussage wie später in der Flohmarkt-Liste (mit selbst nachgesehenem Wert, falls eingetragen).
    private var priceCall: Valuation.PriceCall {
        if checkedValue > 0 {
            if askingPrice > checkedValue { return .leave }
            return Valuation.isAuthenticityProven(analysis) ? .worth : .worthIfGenuine
        }
        return Valuation.priceCall(for: analysis, price: askingPrice)
    }
    private var value: PriceEstimate { analysis.value.normalized }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .solidHeader()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(savedFind == nil ? nil : (isFlea ? "flea" : "collection")) }
                }
            }
            .sheet(isPresented: $showRefine) {
                if let savedFind {
                    RefineSheet(find: savedFind) {
                        try? context.save()
                        showDetail = true
                    }
                }
            }
            .sheet(isPresented: $showAsk, onDismiss: { try? context.save() }) {
                if let savedFind { AskSheet(find: savedFind) }
            }
            .navigationDestination(isPresented: $showDetail) {
                if let savedFind { FindDetailView(find: savedFind) }
            }
            .alert(T("flea.bought.title"), isPresented: $showBuyPrice) {
                TextField(T("flea.bought.field"), text: $paidText).keyboardType(.decimalPad)
                Button(T("flea.bought.save")) { saveFlea(bought: true) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("flea.bought.message"))
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if isFlea {
                    VerdictBanner(
                        call: priceCall,
                        asking: askingPrice,
                        offer: Valuation.offer(asking: askingPrice, value: checkedValue > 0 ? PriceEstimate(low: checkedValue, typical: checkedValue, high: checkedValue, currency: value.currency) : value),
                        currency: value.currency,
                        worthUpTo: checkedValue > 0 ? nil : Valuation.worthUpTo(value),
                        checkNow: Valuation.checkNow(analysis),
                        certainty: Certainty(analysis.valueConfidence)
                    )
                }
                plate
                if markLookup { markFirst }
                titleBlock
                valueBlock.id("value")
                // Platz 1 nach Abstimmung mit Astra: „Original oder Nachbau?“ immer sichtbar, dann „Was hilft jetzt?“,
                // alles Weitere in aufklappbaren Abschnitten.
                AuthenticityCard(risk: analysis.reproductionRisk, signals: analysis.authenticitySignals)
                RecommendationCard(recommendation: Valuation.recommendation(for: analysis, asking: askingPrice))
                if Valuation.appraisalAdvised(analysis) { AppraisalCard(appraisal: analysis.appraisal) }
                if !isFlea && !undetermined { NextStepShare(analysis: analysis) }
                VStack(spacing: 0) {
                    InvAbschnitt(title: T("inv.section.why"), startsOpen: markLookup) {
                        if !markLookup { MarksSection(marks: analysis.marks) }
                        checklistPreview
                        ConditionCard(condition: analysis.condition)
                    }
                    InvAbschnitt(title: T("inv.section.age")) { periodBlock }
                    InvAbschnitt(title: T("inv.section.sell")) {
                        if !undetermined { DreiMaerkte(analysis: analysis) }
                        adviceBlock.id("advice")
                    }
                }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
        .onAppear {
            // Nur für automatische Bildschirmfotos: `-shotScroll value|advice` zeigt den unteren Teil des Ergebnisses.
            if let target = UserDefaults.standard.string(forKey: "shotScroll") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { proxy.scrollTo(target, anchor: .top) }
            }
        }
        }
    }

    /// „Marke zeigen“: erkannte Marke ganz oben, ausdrücklich als Ähnlichkeit.
    private var markFirst: some View {
        VStack(alignment: .leading, spacing: 8) {
            MarksSection(marks: analysis.marks)
            Label(T("mark.result.note"), systemImage: "info.circle")
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Foto wie auf einer Katalogtafel: groß, mit Passepartout.
    private var plate: some View {
        Image(uiImage: image)
            .resizable().scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: 260)
            .clipped()
            .padding(10)
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                Label(analysis.object.categoryTitle, systemImage: analysis.object.categorySymbol)
                    .font(theme.font(.caption, weight: .bold))
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(18)
            }
            .accessibilityHidden(true)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(analysis.object.title)
                .font(theme.heading(.title))
                .fixedSize(horizontal: false, vertical: true)
            if !byline.isEmpty {
                Text(byline).font(theme.font(.headline)).italic().foregroundStyle(.secondary)
            }
            if !analysis.object.material.isEmpty {
                Text(analysis.object.material).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            if !analysis.period.label.isEmpty {
                Text(T("inv.result.period", analysis.period.label)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            if let identification = analysis.identification { IdentityNote(identification: identification) }
            AlternativesNote(alternatives: analysis.alternatives ?? [])
            if !isFlea {
                HStack(spacing: 18) {
                    Button {
                        _ = insertFind()
                        evaluate()
                        showAsk = true
                    } label: {
                        Label(T("result.ask"), systemImage: "bubble.left.and.text.bubble.right")
                    }
                    Button {
                        _ = insertFind()
                        evaluate()
                        showRefine = true
                    } label: {
                        Label(T("result.refine"), systemImage: "pencil.and.list.clipboard")
                    }
                }
                .font(theme.font(.subheadline, weight: .semibold))
                .buttonStyle(.plain)
                .foregroundStyle(theme.accent)
            }
        }
    }

    private var periodBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(analysis.period.label).font(theme.heading(.title3))
                Spacer()
                Text(T("confidence.\(["low", "medium", "high"].contains(analysis.period.confidence) ? analysis.period.confidence : "low")"))
                    .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            }
            if analysis.period.yearTo > 0 { EraBar(period: analysis.period) }
            if let reason = analysis.periodReason, !reason.isEmpty {
                Text(T("period.because", reason)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var byline: String {
        [analysis.object.maker, analysis.object.style, analysis.object.origin].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var valueBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            CatalogHeading(T("result.value"))
            if undetermined {
                // Messlatte Nr. 37/38: Bestimmung unsicher, also keine Spanne, erst ein weiteres Foto.
                Label(T("result.undetermined"), systemImage: "questionmark.circle.fill")
                    .font(theme.heading(.title3)).foregroundStyle(.orange)
                Text(T("result.undetermined.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ValueRange(estimate: value)
                // Direkt unter der Spanne: wofür sie gilt und wie sicher sie ist (Astra Runde 1, Ergebnis Nr. 1).
                BezugsZeile(certainty: Certainty(analysis.valueConfidence))
                // Markenzeichen Wert-Lineal: Spanne auf einer Skala, am Flohmarkt mit Standpreis-Dreieck.
                WertLineal(estimate: value, asking: isFlea ? askingPrice : 0)
                ValueEvidence(analysis: analysis, showsDealer: false)
                Text(T("result.value.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            SoldItemsBox(analysis: analysis, checkedValue: $checkedValue) {
                if let savedFind { savedFind.checkedValue = checkedValue; try? context.save() }
            }
        }
    }

    private var checklistPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            CatalogHeading(T("result.checklist"))
            ForEach(analysis.checklist) { item in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: item.symbol).foregroundStyle(theme.accent).frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title).font(theme.font(.subheadline, weight: .semibold))
                        Text(item.place).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 4)
                    CheckStatusIcon(status: item.status)
                }
            }
            Text(T("result.checklist.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
        }
    }

    private var adviceBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            CatalogHeading(T("result.advice"))
            KeyValueRow(T("result.channel"), value: analysis.selling.channelTitle, systemImage: "arrow.triangle.branch")
            if !analysis.selling.note.isEmpty {
                Text(analysis.selling.note).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            ForEach(analysis.careTips, id: \.self) { tip in
                Label(tip, systemImage: "hand.raised.fill")
                    .font(theme.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var actions: some View {
        VStack(spacing: 8) {
            if undetermined {
                Button(action: onRetake) {
                    Label(T("result.undetermined.retake"), systemImage: "camera.fill")
                }
                .buttonStyle(.primary)
            }
            if !undetermined && !isFlea && Certainty(analysis.valueConfidence) == .low {
                Button {
                    _ = insertFind()
                    evaluate()
                    showRefine = true
                } label: {
                    Label(T("inv.result.addphoto"), systemImage: "camera.badge.ellipsis")
                }
                .buttonStyle(.secondary)
            }
            if isFlea {
                Button {
                    paidText = String(Int(askingPrice.rounded()))
                    showBuyPrice = true
                } label: {
                    Label(T("flea.bought"), systemImage: "cart.fill.badge.plus")
                }
                .modifier(MainButton(isMain: !undetermined))
                Button(T("flea.skip")) { saveFlea(bought: false) }
                    .buttonStyle(.secondary)
            } else {
                Button { saveToCollection() } label: {
                    Label(savedFind == nil ? T("result.save") : T("result.open"), systemImage: "building.columns.fill")
                }
                .modifier(MainButton(isMain: !undetermined))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func insertFind() -> Find {
        if let savedFind { return savedFind }
        let find = Find(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image), askingPrice: askingPrice)
        find.checkedValue = checkedValue
        context.insert(find)
        savedFind = find
        return find
    }

    private func evaluate() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
    }

    /// Speichert das Stück in der Sammlung und öffnet die Merkmal-Prüfung.
    private func saveToCollection() {
        Haptics.tap()
        _ = insertFind()
        evaluate()
        showDetail = true
    }

    /// Flohmarkt: gekauft (kommt in die Sammlung) oder nur gemerkt.
    private func saveFlea(bought: Bool) {
        let find = insertFind()
        if bought {
            let paid = Double(paidText.replacingOccurrences(of: ",", with: ".")) ?? askingPrice
            find.paidPrice = max(paid, 0)
            find.inCollection = true
            Haptics.success()
        } else {
            find.inCollection = false
        }
        evaluate()
        onDone("flea")
    }
}

/// Symbol für den Stand eines Merkmals laut Foto.
struct CheckStatusIcon: View {
    let status: String

    var body: some View {
        let (icon, tint, label): (String, Color, String) = {
            switch status {
            case "found": return ("eye.fill", .green, T("check.found"))
            case "unclear": return ("eye.trianglebadge.exclamationmark", .orange, T("check.unclear"))
            default: return ("eye.slash", .secondary, T("check.not_visible"))
            }
        }()
        Image(systemName: icon)
            .foregroundStyle(tint)
            .accessibilityLabel(label)
    }
}

/// Hinweis auf einen Gutachter, wenn sich der Blick vom Fachmann lohnt.
struct AppraisalCard: View {
    @Environment(\.theme) private var theme
    let appraisal: Appraisal

    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "building.columns.fill")
                    .font(.title2)
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 46, height: 46)
                    .background(theme.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("appraisal.title")).font(theme.heading(.headline))
                    if !appraisal.reason.isEmpty {
                        Text(appraisal.reason).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                    }
                    if appraisal.expert != "none" {
                        Text(T("appraisal.who", appraisal.expertTitle))
                            .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                    }
                    Text(T("appraisal.note")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
    }
}

/// Erkannte Marken, Signaturen und Stempel.
struct MarksSection: View {
    @Environment(\.theme) private var theme
    let marks: [Mark]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CatalogHeading(T("result.marks"))
            if marks.isEmpty {
                Text(T("result.marks.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            ForEach(marks, id: \.self) { mark in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "seal.fill").foregroundStyle(AppRecipe.brass).font(.title3)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(mark.name).font(theme.font(.subheadline, weight: .bold))
                        Text(mark.location).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        Text(mark.meaning).font(theme.font(.footnote)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

/// Wie wahrscheinlich eine Nachbildung ist, mit Beobachtungen.
struct AuthenticityCard: View {
    @Environment(\.theme) private var theme
    let risk: String
    let signals: [String]

    private var level: Int { ["low": 1, "medium": 2, "high": 3][risk] ?? 2 }
    private var tint: Color { [1: Color.green, 2: .orange, 3: .red][level] ?? .orange }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(T("auth.title")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 4) {
                        ForEach(1...3, id: \.self) { index in
                            Capsule().fill(index <= level ? tint : Color.secondary.opacity(0.2)).frame(width: 18, height: 6)
                        }
                    }
                    .accessibilityHidden(true)
                }
                Text(T("auth.risk.\(["low", "medium", "high"].contains(risk) ? risk : "medium")"))
                    .font(theme.heading(.headline)).foregroundStyle(tint)
                ForEach(signals, id: \.self) { signal in
                    Label(signal, systemImage: "eye")
                        .font(theme.font(.subheadline))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("auth.disclaimer")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }
}

/// Zustand mit vier Stufen und den sichtbaren Schäden.
struct ConditionCard: View {
    @Environment(\.theme) private var theme
    let condition: ObjectCondition

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(T("result.condition")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 4) {
                        ForEach(1...4, id: \.self) { index in
                            Image(systemName: index <= condition.level ? "diamond.fill" : "diamond")
                                .font(.caption2)
                                .foregroundStyle(index <= condition.level ? AppRecipe.brass : Color.secondary.opacity(0.4))
                        }
                    }
                    .accessibilityHidden(true)
                }
                Text(condition.title).font(theme.heading(.headline))
                if !condition.summary.isEmpty {
                    Text(condition.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(condition.damages, id: \.self) { damage in
                    Label(damage, systemImage: "bandage.fill")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.orange)
                }
            }
        }
    }
}
