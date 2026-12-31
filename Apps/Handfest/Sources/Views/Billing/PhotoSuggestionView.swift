import SwiftUI
import PhotoCore

/// Aus der Foto-Auswertung werden Vorschläge für Positionen. Jede Zeile ist als „Vorschlag – bitte prüfen“ markiert
/// und zählt erst, wenn der Nutzer sie übernimmt (Prüfliste und Summen ignorieren Vorschläge).
enum PhotoItems {
    /// Ein Vorschlag mit der Preisspanne, aus der sein Preis stammt (in Cent).
    struct Suggestion: Identifiable {
        let item: LineItem
        let low: Int
        let high: Int
        var id: UUID { item.id }
    }

    static func suggestions(from analysis: RepairAnalysis) -> [Suggestion] {
        let parts = analysis.costParts.filter { max($0.low, $0.high) > 0 }
        if !parts.isEmpty {
            return parts.map { part in
                let low = min(part.low, part.high), high = max(part.low, part.high)
                return suggestion(part.label, low: low, typical: (low + high) / 2, high: high)
            }
        }
        let cost = analysis.proCost.normalized
        guard cost.typical > 0 else { return [] }
        return [suggestion(analysis.issue.title, low: cost.low, typical: cost.typical, high: cost.high)]
    }

    static func lineItems(from analysis: RepairAnalysis) -> [LineItem] { suggestions(from: analysis).map(\.item) }

    private static func suggestion(_ title: String, low: Double, typical: Double, high: Double) -> Suggestion {
        let item = LineItem(title: title, detail: T("photo.range", low.whole, high.whole),
                            quantityMilli: 1000, unit: .lumpSum, unitPriceCents: cents(typical), isSuggestion: true)
        return Suggestion(item: item, low: cents(low), high: cents(high))
    }

    /// Ist das der Satz „KI-Schätzung 35–70 €“ von oben, in irgendeiner Sprache der App?
    static func isEstimate(_ detail: String) -> Bool {
        allTexts("photo.range").contains { template in
            let pieces = template.components(separatedBy: "%@")
            guard pieces.count == 3, detail.hasPrefix(pieces[0]), detail.hasSuffix(pieces[2]) else { return false }
            let inner = detail.dropFirst(pieces[0].count).dropLast(pieces[2].count)
            return inner.contains("–") && inner.allSatisfy { !$0.isLetter }
        }
    }

    /// Auf volle Euro gerundet: Vorschläge sind Schätzungen, keine Cent-Angaben.
    /// Unsinnige Antworten der KI (keine Zahl, riesig, negativ) werden begrenzt.
    static func cents(_ euros: Double) -> Int {
        guard euros.isFinite else { return 0 }
        return Int(min(max(euros, 0), 1_000_000).rounded()) * 100
    }
}

extension LineItem {
    /// Der Nutzer hat den Vorschlag geprüft. Die Preisspanne der KI war nur für ihn; sie gehört nicht auf das Blatt des Kunden.
    mutating func accept() {
        if isSuggestion, PhotoItems.isEstimate(detail) { detail = "" }
        isSuggestion = false
    }
}

/// Ergebnis „Aus Foto“: das Foto groß, darunter die erkannte Arbeit und je Vorschlag seine Preisspanne als Maßstab.
/// Unten fest die Summe der Vorschläge und EIN Hauptknopf; „Neues Foto“ und Schließen stehen oben.
struct PhotoSuggestionView: View {
    let image: UIImage
    let analysis: RepairAnalysis
    let isDemo: Bool
    let onClose: () -> Void
    let onRetake: () -> Void
    let onAdd: ([LineItem]) -> Void
    /// Ohne Vorschläge weiter von Hand (nur neue Gestaltung).
    let onWriteOwn: () -> Void
    @Environment(CoreServices.self) private var core
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Kleines iPhone (SE), nur für die neue Gestaltung.
    @State private var isCompact = false
    /// Einmal gebildet: Jeder Vorschlag behält beim Neuzeichnen seine Kennung.
    @State private var items: [PhotoItems.Suggestion]
    /// Die Vorschläge haben eine Auswertung gekostet: Kreuz und „Neues Foto“ fragen vorher nach.
    @State private var asksDiscard = false
    @State private var retakes = false

    private func leave(retaking: Bool) {
        retakes = retaking
        if items.isEmpty || isDemo { finishLeaving() } else { asksDiscard = true }
    }

    private func finishLeaving() {
        if retakes { onRetake() } else { onClose() }
    }

    init(image: UIImage, analysis: RepairAnalysis, isDemo: Bool, onClose: @escaping () -> Void, onRetake: @escaping () -> Void,
         onAdd: @escaping ([LineItem]) -> Void, onWriteOwn: @escaping () -> Void) {
        self.image = image
        self.analysis = analysis
        self.isDemo = isDemo
        self.onClose = onClose
        self.onRetake = onRetake
        self.onAdd = onAdd
        self.onWriteOwn = onWriteOwn
        _items = State(initialValue: PhotoItems.suggestions(from: analysis))
    }

    /// Die Seite „Keine Arbeit erkannt“ der neuen Gestaltung.
    private var showsNothing: Bool { LookVariant.shown(lookRaw) == .bold && items.isEmpty && analysis.showsNoWork }

    var body: some View {
        FooterPage(keepsFooter: true) {
            VStack(alignment: .leading, spacing: 0) {
                photo
                VStack(alignment: .leading, spacing: 0) {
                    if showsNothing { nothing } else { result }
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
            }
        } footer: {
            if showsNothing { nothingBar } else { bottomBar }
        }
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .onGeometryChange(for: Bool.self) { proxy in
            let insets = proxy.safeAreaInsets
            return proxy.size.height + insets.top + insets.bottom < 720
        } action: { isCompact = $0 }
        .alert(T("photo.discard.title"), isPresented: $asksDiscard) {
            Button(T("discard.confirm"), role: .destructive) { finishLeaving() }
            Button(T("discard.keep"), role: .cancel) {}
        } message: {
            Text(T("photo.discard.message"))
        }
    }

    @ViewBuilder
    private var header: some View {
        if showsNothing {
            HeaderBar(title: T("photo.nothing.header")) {
                HeaderButton(symbol: "xmark", label: T("common.close")) { leave(retaking: false) }
            } trailing: { EmptyView() }
        } else {
            SheetHeader(title: T("photo.title"), onClose: { leave(retaking: false) }) {
                if !items.isEmpty {
                    Button { leave(retaking: true) } label: { RoundIcon(symbol: "camera") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("photo.retake"))
                }
            }
        }
    }

    private var nothing: some View {
        // Gezählt wird nur ein brauchbares Ergebnis (`countsAsScan`); mit Abo gibt es nichts zu zählen.
        PhotoNothingView(saysFree: !analysis.isUsable && !core.purchases.hasAccess, isCompact: isCompact) {
            if isDemo { small(T("paper.example")).padding(.top, 8) }
            safety
        }
    }

    private var nothingBar: some View {
        VStack(spacing: 2) {
            Button(action: onRetake) { Label(T("photo.retake"), systemImage: "camera") }.buttonStyle(InkPillStyle())
            Button(T("item.own"), action: onWriteOwn).buttonStyle(QuietButtonStyle())
        }
    }

    @ViewBuilder
    private var result: some View {
        // Ohne erkannte Arbeit bleibt der Titel leer; eine leere Überschrift läse VoiceOver trotzdem vor.
        if !analysis.issue.title.isEmpty {
            Text(analysis.issue.title)
                .font(.app(.title2, .semibold))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
        }
        if !analysis.trade.isEmpty {
            Text(analysis.trade).font(.app(.body)).foregroundStyle(Palette.muted).padding(.top, 2)
        }
        // Ein Beispiel gibt es nur auf Bildschirmfotos (`AppRecipe.demoResult`); es heißt dort auch so.
        if isDemo { small(T("paper.example")).padding(.top, 8) }
        safety
        if items.isEmpty {
            Text(T("photo.none")).font(.app(.body)).foregroundStyle(Palette.ink).padding(.top, 20)
        } else {
            suggestions
        }
    }

    private var photo: some View {
        Color.clear
            .frame(height: showsNothing ? (isCompact ? 150 : 256) : 230)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipped()
            .accessibilityHidden(true)
    }

    /// Soll: Der Hinweis bei Strom, Gas, Statik und Asbest bleibt beim KI-Vorschlag immer sichtbar.
    @ViewBuilder
    private var safety: some View {
        if let hazard = analysis.safety.hazardTitle {
            let needsPro = analysis.safety.proOnly || Safety.proOnlyHazards.contains(analysis.safety.hazard)
            // Ohne eigene Warnung sagt der erste Handgriff, was zu tun ist; nur ohne beides steht der allgemeine Satz da.
            let advice = analysis.safety.warning.isEmpty ? analysis.safety.immediateActions.joined(separator: " ") : analysis.safety.warning
            VStack(alignment: .leading, spacing: 0) {
                Hairline()
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.app(.body, .medium))
                        .foregroundStyle(needsPro ? Palette.alert : Palette.ink)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(advice.isEmpty ? T("photo.safety.watch", hazard) : Self.warning(hazard, advice: advice))
                            .font(.app(.body, .medium))
                            .foregroundStyle(needsPro ? Palette.alert : Palette.ink)
                        if needsPro { small(T("photo.safety.pro")) }
                    }
                }
                .padding(.vertical, 14)
                Hairline()
            }
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
        }
    }

    /// „Wasser: Eckventile unter der Spüle zudrehen …“, die Gefahr mit dem Handgriff in einem Satz.
    static func warning(_ hazard: String, advice: String) -> String {
        let title: String = hazard.prefix(1).uppercased() + String(hazard.dropFirst())
        return T("photo.safety.do", title, advice)
    }

    private var suggestions: some View {
        let limit = items.map { max($0.high, $0.item.netCents) }.max() ?? 0
        return VStack(alignment: .leading, spacing: 0) {
            GroupTitle(title: T("photo.items"), trailing: T("photo.estimate"))
            ForEach(items) { entry in
                SuggestionRow(entry: entry, limit: limit)
                Hairline()
            }
            small(T("photo.footer")).padding(.top, 12)
        }
    }

    private func small(_ text: String) -> some View {
        Text(text).font(.app(.footnote)).foregroundStyle(Palette.muted)
    }

    @ViewBuilder
    private var bottomBar: some View {
        if items.isEmpty {
            Button(T("photo.retake"), action: onRetake).buttonStyle(InkPillStyle())
        } else {
            SumAndButton(title: T("photo.sum"), amount: items.reduce(0) { $0 + $1.item.netCents }.euro) {
                // Ein Beispiel wird nie zur Rechnungsposition.
                Button(T("photo.add")) { if isDemo { onClose() } else { onAdd(items.map(\.item)) } }.buttonStyle(InkPillStyle())
            }
        }
    }
}

/// Ein Vorschlag: Arbeit und Preis, darunter die Spanne der Schätzung auf einem Maßstab, der für alle Zeilen gleich lang ist.
private struct SuggestionRow: View {
    let entry: PhotoItems.Suggestion
    /// Rechtes Ende des Maßstabs in Cent.
    let limit: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 8) {
            SideBySide(alignment: .firstTextBaseline) {
                Text(entry.item.title.isEmpty ? T("item.untitled") : entry.item.title).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
            } trailing: {
                Text(entry.item.netCents.euro).font(.app(.body)).monospacedDigit().foregroundStyle(Palette.ink)
            }
            EstimateScale(low: entry.low, value: entry.item.netCents, high: entry.high, limit: limit, showsEnds: !isLarge)
            if isLarge, entry.low < entry.high {
                Text(T("photo.span", entry.low.wholeEuro, entry.high.wholeEuro))
                    .font(.app(.subheadline))
                    .monospacedDigit()
                    .foregroundStyle(Palette.muted)
            }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }
}

/// Preisspanne als Maßstab ab 0 €: grau die Spanne, der schwarze Strich ist der vorgeschlagene Preis.
struct EstimateScale: View {
    let low: Int
    let value: Int
    let high: Int
    let limit: Int
    /// Die Beträge stehen unter den Enden der Spanne (bei sehr großer Schrift als Satz darunter).
    var showsEnds = true

    private var hasEnds: Bool { showsEnds && low < high }

    var body: some View {
        Canvas { context, size in
            guard limit > 0 else { return }
            let width = size.width - 2
            func x(_ cents: Int) -> CGFloat { 1 + width * CGFloat(cents) / CGFloat(limit) }
            context.fill(Path(CGRect(x: x(low), y: 4, width: max(2, x(high) - x(low)), height: 10)), with: .color(Palette.term))
            let step = Self.step(limit: limit, width: width)
            for index in 0...(limit / step) {
                ScalePen.tick(context, x: x(index * step), y: 4, length: index % 5 == 0 ? 14 : 10, color: Palette.tick)
            }
            context.fill(Path(CGRect(x: x(value) - 1, y: 0, width: 2, height: 18)), with: .color(Palette.ink))
            if hasEnds { drawEnds(context, from: x(low), to: x(high), width: size.width) }
        }
        .frame(height: hasEnds ? 38 : 18)
        .accessibilityElement()
        .accessibilityLabel(T("photo.span", low.wholeEuro, high.wholeEuro))
        .accessibilityHidden(!hasEnds)
    }

    /// Liegen die Enden zu nah beieinander, stehen beide Beträge zusammen in der Mitte.
    private func drawEnds(_ context: GraphicsContext, from start: CGFloat, to end: CGFloat, width: CGFloat) {
        func draw(_ text: String, at x: CGFloat) {
            let half = ScalePen.width(text, size: 13) / 2
            let middle = min(max(x, half), width - half)
            context.draw(Text(verbatim: text).font(.appFixed(13)).foregroundColor(Palette.muted), at: CGPoint(x: middle, y: 30), anchor: .center)
        }
        let texts = [low.wholeEuro, high.wholeEuro]
        let room = texts.reduce(CGFloat(0)) { $0 + ScalePen.width($1, size: 13) } + 12
        if end - start < room {
            draw(texts.joined(separator: " – "), at: (start + end) / 2)
        } else {
            draw(texts[0], at: start)
            draw(texts[1], at: end)
        }
    }

    /// Ein Teilstrich in Cent: 1, 5, 10, 50, 100 € und so weiter, sodass die Striche mindestens 5 pt auseinander liegen.
    nonisolated static func step(limit: Int, width: CGFloat) -> Int {
        var euros = 1
        while width * CGFloat(euros * 100) / CGFloat(max(1, limit)) < 5, euros < 1_000_000 {
            euros *= String(euros).hasPrefix("1") ? 5 : 2
        }
        return euros * 100
    }
}
