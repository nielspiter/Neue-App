import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis einer Prüfung, für das frische Foto und für gespeicherte Produkte gleich: Was drin ist, steht weiß auf der Fläche,
/// Spuren stehen zwischen den Krümeln, und wenn nichts gefunden wurde, ist die Seite leer und sagt, dass das keine Garantie ist.
struct ReportScreen: View {
    /// Welche Knöpfe unten stehen.
    enum Mode: Equatable {
        case fresh(isDemo: Bool)
        case saved(isDue: Bool)
    }

    let analysis: AllergenAnalysis
    let mode: Mode
    let photos: [UIImage]
    let check: Check?
    /// Die letzte frühere Prüfung desselben Produkts.
    let previous: Check?
    var earlier: [Check] = []
    let onClose: () -> Void
    let onScan: () -> Void
    let onShowCard: () -> Void
    let onCorrected: (AllergenAnalysis) -> Void
    var onOpenEarlier: (Check) -> Void = { _ in }
    var onDelete: (() -> Void)?

    private enum Route: Hashable { case ingredients }

    private let household = HouseholdState()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var path: [Route] = []
    @State private var broken = false
    @State private var correcting = false
    @State private var choosing = false
    @State private var confirmDelete = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var profile: AllergyProfile { household.profile }
    private var personName: String? { household.person.isMe ? nil : household.person.name }

    /// Alles, was die Seite braucht, einmal je Aufbau gerechnet.
    private struct Facts {
        let verdict: Verdict
        let page: ReportPage
        let changes: [RecipeChange]?
        let since: String
        let contained: [FoundWord]
        let traces: [FoundWord]
        /// Gerichte einer Speisekarte mit eigenen Allergenen.
        let dishes: [(dish: MenuDish, hits: [String])]
        /// Eigene Wörter ohne jeden Fund.
        let rest: [String]
        var onBerry: Bool { !contained.isEmpty || !dishes.isEmpty }
    }

    private var facts: Facts {
        let verdict = AllergenCheck.verdict(for: analysis, profile: profile)
        let changes = previous?.analysis.map { ShelfInsights.changes(from: $0, to: analysis, custom: profile.custom) }
        let since = previous?.date.dayMonth ?? ""
        let hitKeys = Set(verdict.hits.map(\.key))
        let restAllergens = profile.allergens.filter { !hitKeys.contains($0.rawValue) }.map(\.short)
        let restCustom = profile.custom.filter { !hitKeys.contains("custom:" + Matching.key($0)) }
        let dishes = analysis.kind == .menu
            ? analysis.dishes.map { (dish: $0, hits: AllergenCheck.personalHits($0, profile: profile)) }.filter { !$0.hits.isEmpty }
            : []
        return Facts(
            verdict: verdict, page: ReportPage(verdict, profile: profile), changes: changes, since: since,
            contained: FoundWord.list(verdict.contains, in: analysis, changes: changes ?? [], since: since),
            traces: FoundWord.list(verdict.traces, in: analysis, changes: changes ?? [], since: since),
            dishes: dishes, rest: restAllergens + restCustom
        )
    }

    var body: some View {
        let facts = self.facts
        NavigationStack(path: $path) {
            Page(note: analysis.kind == .label ? T("result.foot") : T("result.foot.dish")) {
                if facts.onBerry {
                    plane(facts)
                    underPlane(facts)
                } else {
                    head(facts, title: title(facts))
                }
                rest(facts)
            } actions: {
                actions(facts)
            }
            .pageBar(onBerry: facts.onBerry)
            .toolbar { barItems(onBerry: facts.onBerry) }
            .navigationDestination(for: Route.self) { _ in
                IngredientsPage(analysis: analysis, profile: profile, photos: photos, changes: facts.changes, since: facts.since,
                                verdict: facts.verdict, onCorrect: analysis.kind == .label ? { correcting = true } : nil)
            }
        }
        .tint(Palette.ink)
        .onAppear(perform: start)
        .sheet(isPresented: $correcting) {
            CorrectionView(photo: photos.first, analysis: analysis) { onCorrected($0) }
        }
        .sheet(isPresented: $choosing) { PersonEditorSheet(personID: household.person.id) }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive) { onDelete?() }
        }
    }

    private func start() {
        // Nur für Bildschirmfotos: `-shotIngredients YES` zeigt gleich die gelesene Zutatenliste.
        if UserDefaults.standard.bool(forKey: "shotIngredients"), path.isEmpty { path = [.ingredients] }
        guard !broken else { return }
        if reduceMotion || UserDefaults.standard.object(forKey: "shotStage") != nil {
            broken = true
        } else {
            withAnimation(.easeOut(duration: 0.5).delay(0.35)) { broken = true }
        }
    }

    @ToolbarContentBuilder
    private func barItems(onBerry: Bool) -> some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(action: onClose) {
                Image(systemName: "xmark").foregroundStyle(onBerry ? Color.white : Palette.ink)
            }
            .accessibilityLabel(T("common.close"))
        }
        if household.people.count > 1 {
            ToolbarItem(placement: .principal) { PersonMenu(household: household, onBerry: onBerry, atMargin: false) }
        }
        if let check {
            ToolbarItem(placement: .primaryAction) { FavoriteButton(check: check, onBerry: onBerry) }
        }
    }

    // MARK: Kopf

    private func title(_ facts: Facts) -> String {
        switch facts.page {
        case .notForYou:
            return personName.map { T("result.notfor", $0) } ?? T("result.notforyou")
        case .tracesOnly:
            return T("verdict.traces")
        case .nothingFound:
            return T("result.none")
        case .noProfile:
            return T("result.noProfile")
        case .unclear:
            if analysis.kind != .label { return T("result.unclear.ask") }
            switch analysis.listReadable {
            case .full: return T("result.unclear.read")
            case .partial: return T("result.unclear.list")
            case .none: return T("report.read.none")
            }
        }
    }

    private var productLine: String {
        [check?.displayName ?? analysis.product.name, analysis.product.brand].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    @ViewBuilder
    private func head(_ facts: Facts, title: String) -> some View {
        let soft = facts.onBerry ? Color.white : Palette.soft
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Big(title, 34).accessibilityAddTraits(.isHeader)
                // Größte Schrift: Name, Datum und Foto stehen erst nach allen Treffern (`rest`).
                if !isLarge { productLines(soft) }
                if case .fresh(isDemo: true) = mode {
                    Text(CoreText.current("demo.pill")).font(.subheadline).foregroundStyle(soft).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
            }
            if !isLarge, let dishPhoto {
                Spacer(minLength: 0)
                picture(dishPhoto)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, sideMargin)
        .padding(.top, 8)
    }

    /// Foto des Gerichts. Bei Packung und Speisekarte zählt der Text, dort stehen die Fotos weiter unten.
    private var dishPhoto: UIImage? { analysis.kind == .dish ? photos.first : nil }

    private func picture(_ image: UIImage) -> some View {
        Image(uiImage: image)
            .resizable().scaledToFill()
            .frame(width: 112, height: 112)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .accessibilityHidden(true)
    }

    /// Welches Produkt und wann geprüft.
    @ViewBuilder
    private func productLines(_ color: Color) -> some View {
        if analysis.kind != .label, !isLarge, !productLine.isEmpty, case .saved = mode, let check {
            // Gericht: eine Zeile, damit darunter auch der letzte Hinweis ganz ins erste Bild passt.
            Text(productLine + ". " + T("detail.date", check.date.dayMonth)).font(.subheadline).foregroundStyle(color)
        } else {
            if !productLine.isEmpty { Text(productLine).font(.subheadline).foregroundStyle(color) }
            checkedLine(color)
        }
    }

    @ViewBuilder
    private func checkedLine(_ color: Color) -> some View {
        if case .saved(let isDue) = mode, let check {
            Text(isDue ? T("detail.old", check.date.dayMonth) : T("detail.date", check.date.dayMonth))
                .font(.subheadline)
                .foregroundStyle(color)
        }
    }

    // MARK: Fläche

    private func plane(_ facts: Facts) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head(facts, title: title(facts))
            VStack(alignment: .leading, spacing: 8) {
                if !facts.contained.isEmpty {
                    Lead(T("report.contains")).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    ForEach(facts.contained) { word in FoundWordRow(word: word, size: 40, weight: .semibold) }
                }
                if !facts.dishes.isEmpty {
                    Lead(T("report.dishes.flagged"))
                    ForEach(Array(facts.dishes.enumerated()), id: \.offset) { _, entry in
                        VStack(alignment: .leading, spacing: 2) {
                            Big(entry.dish.name, 28)
                            Text(T("report.dish.hits", entry.hits.joined(separator: ", "))).font(.subheadline)
                            if !entry.dish.note.isEmpty { Text(entry.dish.note).font(.subheadline) }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 8)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .padding(.horizontal, sideMargin)
            .padding(.top, 16)
            .padding(.bottom, 14)
        }
        .berryPlane()
    }

    /// Unter der Fläche: die Spuren zwischen den Krümeln, ohne Spuren nur die kurze Bruchkante.
    @ViewBuilder
    private func underPlane(_ facts: Facts) -> some View {
        if facts.traces.isEmpty {
            CrumbleEdge(recipe: .short(seed: 5)).padding(.bottom, 4)
        } else {
            // Größte Schrift: kurze Kante, damit auch die Spuren ins erste Bild passen.
            tracesSection(facts).padding(.top, isLarge ? 44 : 56).crumbsBehind(isLarge ? .short(seed: 5) : .long(170, seed: 11), shown: broken)
        }
    }

    private func tracesSection(_ facts: Facts) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Lead(T("verdict.traces")).dynamicTypeSize(...DynamicTypeSize.accessibility1).keepsCrumbsAway()
            ForEach(facts.traces) { word in FoundWordRow(word: word, size: 34, weight: .regular).keepsCrumbsAway() }
            Text(facts.verdict.tracesMatter
                 ? (facts.contained.isEmpty ? T("verdict.traces.severe") : T("result.severe")) : T("verdict.traces.sub"))
                .font(.subheadline)
                // Wie die Überschriften begrenzt: So steht die ganze Warnung in größter Schrift im ersten Bild.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .fixedSize(horizontal: false, vertical: true)
                .keepsCrumbsAway()
        }
        .padding(.horizontal, sideMargin)
        .padding(.bottom, 12)
        .accessibilityElement(children: .contain)
    }

    // MARK: Weiße Seite

    @ViewBuilder
    private func rest(_ facts: Facts) -> some View {
        if !facts.onBerry && !facts.traces.isEmpty {
            tracesSection(facts).padding(.top, 28)
                .crumbsBehind(Crumbs.Recipe(fall: 170, seed: 7, keep: 1.4, loose: 0.3), shown: broken)
        }
        VStack(alignment: .leading, spacing: facts.onBerry ? 24 : 16) {
            // Vermutungen gehen der Lücke im Text vor.
            if isPartlyRead { possible(facts) }
            // Die beiden leeren Seiten beginnen verschieden: hier die Lücke im Text, dort „keine Garantie“.
            if isPartlyRead || facts.page == .nothingFound { explanation(facts) }
            if asksStaff(facts) {
                // Erst der eine Satz, was zu tun ist, dann wonach man fragt. Alles Übrige folgt ruhig unter einer Linie.
                explanation(facts)
                askPiece(facts)
            } else {
                if !isPartlyRead { possible(facts) }
                searched(facts)
            }
            if !isPartlyRead && facts.page != .nothingFound && !asksStaff(facts) { explanation(facts) }
            if analysis.kind == .menu { otherDishes(facts) }
            if facts.page == .noProfile { allFound }
        }
        .padding(.horizontal, sideMargin)
        .padding(.top, facts.onBerry ? 4 : 16)
        if isLarge {
            VStack(alignment: .leading, spacing: 4) {
                productLines(Palette.soft)
                if let dishPhoto { picture(dishPhoto).padding(.top, 8) }
            }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, sideMargin)
                .padding(.top, 20)
        }
        // Knapp unter den Spuren, damit die Zeile samt „mit Grund je Fund“ ganz über den Knöpfen steht.
        listRow(facts).padding(.top, facts.onBerry ? 8 : 12)
        if asksStaff(facts) && analysis.ingredients.isEmpty { HairLine().padding(.horizontal, sideMargin).padding(.top, 14) }
        VStack(alignment: .leading, spacing: 14) {
            if analysis.kind == .label && profile.severity == .severe && facts.page != .nothingFound && facts.page != .noProfile {
                Text(T("report.severe")).font(.footnote.weight(.semibold))
            }
            if analysis.kind != .label {
                ReportNotes(analysis: analysis, profile: profile, verdict: facts.verdict, changes: facts.changes, since: facts.since,
                            photos: dishPhoto == nil ? photos : Array(photos.dropFirst()))
            }
            if !earlier.isEmpty { earlierChecks }
            if onDelete != nil {
                Button(T("detail.delete")) { confirmDelete = true }.buttonStyle(.textLink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, sideMargin)
        .padding(.top, 14)
    }

    // MARK: Nachfragen

    /// Gericht oder Speisekarte ohne sicheren Fund: Hier hilft nur nachfragen.
    private func asksStaff(_ facts: Facts) -> Bool {
        let suspects = !facts.verdict.possible.isEmpty && facts.dishes.isEmpty
        return analysis.kind != .label && !facts.onBerry && facts.page != .noProfile && (suspects || !facts.rest.isEmpty)
    }

    /// Im Stück mit der abgebrochenen Ecke steht, wonach man das Personal fragt: erst die Vermutung mit Grund, dann alles Übrige.
    private func askPiece(_ facts: Facts) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            possible(facts)
            searched(facts)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, Fragment.chipHeight)
        .background { outline(.chipped) }
    }

    /// Vermutungen, je mit Grund. Bei Speisekarten stehen sie schon bei den Gerichten.
    @ViewBuilder
    private func possible(_ facts: Facts) -> some View {
        let hits = facts.verdict.possible
        if !hits.isEmpty && facts.dishes.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Lead(analysis.kind == .label ? T("report.possible") : T("result.suspected"))
                ForEach(hits) { hit in
                    VStack(alignment: .leading, spacing: 2) {
                        Big(hit.short + "?", facts.onBerry ? 28 : 40)
                        Text(hit.reason).font(.subheadline).foregroundStyle(Palette.soft)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    /// Wörter ohne Fund: bei leerer Seite groß und leicht, sonst als eine Zeile.
    @ViewBuilder
    private func searched(_ facts: Facts) -> some View {
        if !facts.rest.isEmpty && !facts.onBerry {
            VStack(alignment: .leading, spacing: 4) {
                switch facts.page {
                case .nothingFound:
                    if fitsLens(facts.rest) {
                        lens(facts.rest)
                    } else {
                        Lead(T("result.searched"))
                        lightWords(facts.rest)
                    }
                case _ where analysis.kind != .label:
                    Lead(T("result.unseen"))
                    Big(facts.rest.joined(separator: ", "), 34, .light)
                case _ where analysis.listReadable != .full:
                    // Auch neben gefundenen Spuren: Halb gelesen heißt nie „nicht gefunden“.
                    Lead(T("result.notExcluded"))
                    Big(facts.rest.joined(separator: ", "), 28)
                default:
                    Lead(T("result.restNone"))
                    Text(facts.rest.joined(separator: ", ")).font(.body)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// Bis zu fünf kurze Wörter passen in die Lupe, mehr stehen als Liste da.
    private func fitsLens(_ words: [String]) -> Bool {
        !isLarge && words.count <= 5 && words.allSatisfy { $0.count <= 14 }
    }

    /// Die Lupe zeigt, wonach gesucht wurde. Sie sagt nichts über Sicherheit, darüber steht „Das ist keine Garantie.“
    private func lens(_ words: [String]) -> some View {
        let side: CGFloat = 280
        let glass = side * Lens.glass
        return ZStack(alignment: .topLeading) {
            Lens(side: side, ring: 3, handle: 11)
            VStack(spacing: 0) {
                Lead(T("result.searched")).padding(.bottom, 2)
                ForEach(Array(words.enumerated()), id: \.offset) { _, word in Big(word, words.count <= 4 ? 34 : 28, .light) }
            }
            .multilineTextAlignment(.center)
            .frame(width: glass * 0.76)
            .frame(width: glass, height: glass)
            // Die Wörter sind schon groß; ab hier würden sie über das Glas ragen.
            .dynamicTypeSize(...DynamicTypeSize.large)
        }
    }

    private func outline(_ piece: Fragment.Piece) -> some View {
        Fragment(piece: piece)
            .stroke(Palette.ink, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
            .padding(1.5)
            .accessibilityHidden(true)
    }

    private func lightWords(_ words: [String]) -> some View {
        let size: CGFloat = words.count <= 5 ? 46 : (words.count <= 9 ? 34 : 26)
        return ForEach(Array(words.enumerated()), id: \.offset) { _, word in Big(word, size, .light) }
    }

    @ViewBuilder
    private func explanation(_ facts: Facts) -> some View {
        switch facts.page {
        case .nothingFound:
            VStack(alignment: .leading, spacing: 4) {
                Big(T("result.none.g"), 22).accessibilityAddTraits(.isHeader)
                sentence(T("result.none.d"))
            }
        case .noProfile:
            sentence(T("report.noProfile"))
            if isPartlyRead { readGap }
        case .unclear, .notForYou, .tracesOnly:
            if analysis.kind != .label {
                sentence(T("result.ask.d"))
            } else if analysis.listReadable != .full {
                readGap
            } else if facts.page == .unclear {
                sentence(T("report.possible.footer"))
            }
        }
    }

    /// Packung, deren Liste nicht ganz zu lesen war.
    private var isPartlyRead: Bool { analysis.kind == .label && analysis.listReadable != .full }

    /// Durchgebrochenes Stück: oben, was lesbar war, unten schraffiert die fehlenden Zeilen. So sieht „unvollständig“ nie aus wie
    /// „nichts gefunden“.
    private var readGap: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Die Hälften greifen ineinander, dazwischen bleibt eine gleich breite Fuge.
            VStack(alignment: .leading, spacing: 8 - Fragment.crackDepth) {
                if !analysis.ingredients.isEmpty { readHalf }
                missingHalf
            }
            sentence(analysis.listReadable == .none ? T("report.unreadable.none") : T("report.unreadable.partial")).padding(.top, 4)
        }
    }

    private var readHalf: some View {
        let words = analysis.ingredients.map { $0.shownTranslation ?? $0.text }
        return VStack(alignment: .leading, spacing: 4) {
            Lead(T("report.readPart"))
            sentence(words.joined(separator: ", ")).lineLimit(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, Fragment.crackDepth + 6)
        .background { outline(.upper) }
    }

    private var missingHalf: some View {
        MissingLines(height: 22, lineWidth: 3, step: 11, spacing: 8)
            .padding(.horizontal, 16)
            .padding(.top, Fragment.crackDepth + 10)
            .padding(.bottom, 16)
            .background { outline(.lower) }
    }

    private func sentence(_ text: String) -> some View {
        Text(text).font(.body).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func otherDishes(_ facts: Facts) -> some View {
        let others = analysis.dishes.filter { AllergenCheck.personalHits($0, profile: profile).isEmpty }
        if !others.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Lead(T("report.dishes.rest"))
                ForEach(Array(others.enumerated()), id: \.offset) { _, dish in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(dish.name).font(.body)
                        if !dish.note.isEmpty { Text(dish.note).font(.subheadline).foregroundStyle(Palette.soft) }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
                sentence(T("report.dishes.ask"))
            }
        }
    }

    /// Ohne eigene Auswahl: alles, was auf der Packung steht, in Worten.
    @ViewBuilder
    private var allFound: some View {
        let found = AllergenCheck.others(in: analysis, profile: profile)
        if !found.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Lead(analysis.kind == .label ? T("result.allFound") : T("result.allFound.photo"))
                sentence(found.map { "\($0.allergen.short) (\($0.detection.status.title))" }.joined(separator: ", "))
            }
        }
    }

    // MARK: Gelesene Liste und frühere Prüfungen

    @ViewBuilder
    private func listRow(_ facts: Facts) -> some View {
        if analysis.kind == .label || !analysis.ingredients.isEmpty {
            let count = analysis.ingredients.count
            let amount = count == 1 ? T("result.count.one") : T("result.count", count)
            let hasHits = facts.verdict.hits.contains(where: \.fromText)
            // Ein Gericht hat keine Packung zum Vergleichen.
            let plain = analysis.kind == .label ? T("result.count.compare", amount) : amount
            Button { path = [.ingredients] } label: {
                RowLabel(analysis.listReadable == .full ? T("result.listfull") : T("list.title")) {
                    Text(count == 0 ? T("report.correct")
                         : (hasHits ? T("result.count.reason", amount) : plain))
                }
            }
            .buttonStyle(.plain)
            .overlay(alignment: .top) { HairLine() }
            .overlay(alignment: .bottom) { HairLine() }
            .padding(.horizontal, sideMargin)
        }
    }

    private var earlierChecks: some View {
        VStack(alignment: .leading, spacing: 0) {
            Lead(T("detail.earlier")).padding(.top, 10)
            ForEach(earlier) { old in
                if let item = ShelfItem(old, profile: profile) {
                    Button { onOpenEarlier(old) } label: {
                        RowLabel(old.date.dayMonth) { Text(item.summary) }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Knöpfe

    @ViewBuilder
    private func actions(_ facts: Facts) -> some View {
        if facts.page == .noProfile {
            Button(T("result.done"), action: onClose).buttonStyle(.quiet)
            Button(T("home.choose")) { choosing = true }.buttonStyle(.ink)
        } else if analysis.kind != .label {
            let done = Button(T("result.done"), action: onClose).buttonStyle(.quiet)
            let card = Button(action: onShowCard) { Label(T("home.card"), systemImage: "doc.text") }.buttonStyle(.ink)
            if isLarge {
                done
                card
            } else {
                HStack(spacing: 10) {
                    done.frame(width: 112)
                    card
                }
            }
        } else if case .saved(let isDue) = mode {
            let title = isPartlyRead ? T("result.retakeBetter") : (isDue ? T("shelf.recheck.short") : T("result.retake"))
            Button(action: onScan) { Label(title, systemImage: "camera") }.buttonStyle(.ink)
        } else if analysis.listReadable != .full {
            Button(T("result.done"), action: onClose).buttonStyle(.quiet)
            Button(action: onScan) { Label(T("result.retakeBetter"), systemImage: "camera") }.buttonStyle(.ink)
        } else {
            Button(action: onScan) { Label(T("result.next"), systemImage: "camera") }.buttonStyle(.ink)
        }
    }
}

/// Ein Treffer groß, daneben oder darunter, wozu er gehört und seit wann er neu ist.
private struct FoundWordRow: View {
    let word: FoundWord
    let size: CGFloat
    let weight: Font.Weight

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let change = word.change {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Big(word.word, size, weight).fixedSize()
                        Text(change).font(.subheadline).lineLimit(1).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Big(word.word, size, weight)
                        Text(change).font(.subheadline).fixedSize(horizontal: false, vertical: true).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    }
                }
            } else {
                Big(word.word, size, weight)
            }
            if let belongsTo = word.belongsTo {
                Text(T("result.belongs", belongsTo)).font(.subheadline).fixedSize(horizontal: false, vertical: true).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Alles Weitere zur Prüfung: Änderungen, Angaben des Herstellers, andere Allergene, Hinweise, Fotos.
struct ReportNotes: View {
    @Environment(CoreServices.self) private var core
    let analysis: AllergenAnalysis
    let profile: AllergyProfile
    let verdict: Verdict
    let changes: [RecipeChange]?
    let since: String
    let photos: [UIImage]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if analysis.kind != .label { dishWarnings }
            if let changes { changeBlock(changes) }
            if let claims = analysis.claims, !claims.isEmpty { claimsNote(claims.joined(separator: ", ")) }
            if !profile.isEmpty { othersBlock }
            if !analysis.note.isEmpty { note(analysis.note) }
            if !analysis.tip.isEmpty { note(analysis.tip) }
            if profile.severity == .severe && analysis.kind == .label { Text(T("report.severe")).font(.subheadline.weight(.semibold)) }
            if analysis.kind == .label && verdict.level != .nothingFound { note(T("report.ask.source")) }
            if !photos.isEmpty { photoStrip }
            if let support = core.config.legal.support {
                Link(destination: support) {
                    Text(T("report.wrong")).font(.subheadline.weight(.semibold)).underline().frame(minHeight: 44).contentShape(Rectangle())
                }
            }
            if analysis.kind == .label { Text(T("report.disclaimer")).font(.footnote).foregroundStyle(Palette.soft) }
        }
        .foregroundStyle(Palette.ink)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Gericht und Speisekarte: alle Warnungen an einer Stelle. Dieselben wie bei der Packung, nur ohne „Etikett“ und „Packung“.
    private var dishWarnings: some View {
        VStack(alignment: .leading, spacing: 6) {
            Lead(T("report.dish.notes"))
            if profile.severity == .severe { Text(T("report.severe")).font(.subheadline.weight(.semibold)) }
            note(T("report.ask.dish"))
            Text(T("report.disclaimer.dish")).font(.footnote).foregroundStyle(Palette.soft)
        }
    }

    private func claimsNote(_ claims: String) -> some View {
        note(analysis.kind == .label ? T("report.claims", claims) : T("report.claims.dish", claims))
    }

    private func note(_ text: String) -> some View { Text(text).font(.subheadline) }

    @ViewBuilder
    private func changeBlock(_ changes: [RecipeChange]) -> some View {
        if changes.isEmpty {
            note(T("report.same", since))
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Lead(T("report.changed", since))
                ForEach(changes) { change in
                    let before = change.before?.title ?? T("status.none")
                    let after = change.after?.title ?? T("status.none")
                    Text(T("report.change", change.title, before, after))
                        .font(.subheadline.weight(change.isWorse ? .semibold : .regular))
                }
                note(T("report.changed.hint")).foregroundStyle(Palette.soft)
            }
        }
    }

    @ViewBuilder
    private var othersBlock: some View {
        let others = AllergenCheck.others(in: analysis, profile: profile)
        if !others.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Lead(T("report.others"))
                note(others.map { "\($0.allergen.short) (\($0.detection.status.title))" }.joined(separator: ", "))
                note(T("report.others.hint")).foregroundStyle(Palette.soft)
            }
        }
    }

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(photos.enumerated()), id: \.offset) { _, image in
                    Image(uiImage: image)
                        .resizable().scaledToFill()
                        .frame(width: 88, height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                }
            }
        }
        .accessibilityHidden(true)
    }
}
