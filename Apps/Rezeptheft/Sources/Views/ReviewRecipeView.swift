import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Prüfen vor dem Speichern. Neben dem Titel steht das Zeichen aus den gelesenen Zutaten: Wer eine Zeile ändert, sieht es sofort.
/// Nichts geht still verloren: Eine unsichere Zeile klappt an Ort und Stelle als Rückfrage mit klaren Antwortknöpfen auf
/// („Wie viel enthält die Dose?“ · 400 g · 800 g · Andere · Unbekannt). Solange eine offen ist, führt der Hauptknopf dorthin.
/// Wird auch zum Bearbeiten eines gespeicherten Rezepts benutzt (`isNew == false`).
struct ReviewRecipeView: View {
    @Binding var draft: RecipeDraft
    @Binding var books: Set<UUID>
    /// Kennung für die Zeichnung (Entwurfs- bzw. Rezept-Kennung): Farbe und Ränder bleiben nach dem Speichern gleich.
    var dishKey: String
    var isNew: Bool
    var isSaving: Bool
    /// Titel des schon gespeicherten Rezepts mit demselben Link.
    var duplicateTitle: String?
    var onCancel: () -> Void
    var onSave: () -> Void

    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]
    @State private var editIngredients = false
    @State private var editSteps = false
    @State private var pickBooks = false
    /// Stand beim Öffnen: Nur bei Änderungen fragt „Abbrechen“ nach.
    @State private var opened: RecipeDraft?
    @State private var openedBooks: Set<UUID> = []
    @State private var confirmDiscard = false
    /// Unsichere Zeilen, die der Nutzer mit „So lassen“ bestätigt hat (nur für diese Ansicht).
    @State private var kept: Set<String> = []
    @State private var showAllLines = false
    /// Die Frage nach den Personen ist beantwortet, auch mit „Weiß ich nicht“ (nur für diese Ansicht).
    @State private var servingsAnswered = false
    /// Schritte aufgeklappt (vor dem Speichern prüfbar).
    @State private var showSteps = false
    /// Schritte, die wie eine Zutat aussehen und bleiben sollen.
    @State private var keptSteps: Set<String> = []
    /// Zu den Schritten verschobene Zeilen: Die nächste kommt dahinter, so bleibt ihre Reihenfolge.
    @State private var movedToSteps = 0
    /// „Original ansehen“: Quelltext der Zeile und Link der Quelle.
    @State private var original: IngredientLine?
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize

    private var parsed: [IngredientLine] { draft.parsedIngredients }

    /// Link der Quelle, wenn vorhanden (für „Original ansehen“).
    private var sourceLink: URL? {
        guard let raw = draft.sourceURL, let url = URL(string: raw), let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http" else { return nil }
        return url
    }
    private var canSave: Bool { !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSaving }

    /// Offene Rückfragen mit ihrer Stelle in `draft.ingredients` (ohne die mit „Unbekannt“ / „So übernehmen“ bestätigten).
    private var openUnsure: [UnsureItem] {
        parsed.enumerated().compactMap { pair -> UnsureItem? in
            let line = pair.element
            guard let question = question(for: line) else { return nil }
            return UnsureItem(index: pair.offset, line: line, question: question)
        }
    }

    /// Offene Rückfrage zu einer Zeile (nil: klar oder schon bestätigt).
    private func question(for line: IngredientLine) -> ReviewQuestion? {
        kept.contains(line.raw) ? nil : ReviewQuestion.make(for: line, doubtful: draft.doubtful.contains(line.raw))
    }

    /// Stellen der Schritte, die wohl Zutaten sind.
    private var openSteps: [Int] {
        draft.steps.indices.filter { !keptSteps.contains(draft.steps[$0]) && LineMove.looksLikeIngredient(draft.steps[$0]) }
    }

    /// „1 Springform“ ist keine Personenzahl: nachfragen statt annehmen.
    private var askServings: Bool { isNew && !draft.servingsKnown && !servingsAnswered }

    struct UnsureItem: Identifiable {
        let index: Int
        let line: IngredientLine
        let question: ReviewQuestion
        var id: Int { index }
    }

    /// Erste Zeilen der Tabelle; der Rest klappt auf.
    private static let collapsedLines = 6

    var body: some View {
        ScrollViewReader { proxy in
            page(proxy)
        }
    }

    private func page(_ proxy: ScrollViewProxy) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                head
                ingredientsTable
                stepsSection
                bookSection
            }
            .rollEnde()
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBg()
        .festerFuss {
            mainButton(proxy)
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 10)
        }
        .navigationTitle(isNew ? T("review.title") : T("review.edit"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.cancel")) {
                    guard !isSaving else { return }
                    if hasInput { confirmDiscard = true } else { onCancel() }
                }
            }
        }
        .sheet(isPresented: $editIngredients) {
            LinesEditor(title: T("detail.ingredients"), hint: T("review.edit.ingredients.hint"), lines: $draft.ingredients)
        }
        .sheet(isPresented: $editSteps) {
            LinesEditor(title: T("detail.steps"), hint: T("review.edit.steps.hint"), lines: $draft.steps)
        }
        .sheet(isPresented: $pickBooks) {
            CookbookPicker(selection: $books)
        }
        // Eigene Farbe wie auf allen Blättern, gleich in welcher Umgebung die Seite steht.
        .tint(Palette.ink)
        .discardDialog(isPresented: $confirmDiscard, onDiscard: onCancel)
        .onAppear {
            if !openSteps.isEmpty { showSteps = true }
            fixDish()
            if opened == nil {
                opened = draft
                openedBooks = books
            }
        }
        .alert(T("review.original.title"), isPresented: Binding(get: { original != nil }, set: { if !$0 { original = nil } })) {
            if let link = sourceLink {
                Button(T("review.original.open")) {
                    original = nil
                    openURL(link)
                }
            }
            Button(T("common.close"), role: .cancel) { original = nil }
        } message: {
            Text(original.map { "„" + $0.raw + "“" } ?? "")
        }
    }

    /// „Rezept speichern“. Ist noch etwas offen, steht darunter „Noch 1 Frage“ und der Knopf führt dorthin.
    private func mainButton(_ proxy: ScrollViewProxy) -> some View {
        let open = isNew ? openUnsure : []
        let steps = isNew ? openSteps : []
        let count = open.count + steps.count + (askServings ? 1 : 0)
        return Button {
            if askServings {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo(Self.servingsID, anchor: .center) }
            } else if let first = open.first {
                Haptics.tick()
                showAllLines = true
                withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo(Self.askID(first.index), anchor: .center) }
            } else if let first = steps.first {
                Haptics.tick()
                showSteps = true
                withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo(Self.stepID(first), anchor: .center) }
            } else {
                onSave()
            }
        } label: {
            VStack(spacing: 1) {
                Text(isNew ? T("add.title") : T("common.save"))
                if count > 0 { Text(TN("review.ask.go", count)).font(Typo.small()) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .buttonStyle(FilledButtonStyle())
        .disabled(count == 0 ? !canSave : isSaving)
    }

    private static let servingsID = "ask-servings"
    private static func askID(_ index: Int) -> String { "ask-\(index)" }
    private static func stepID(_ index: Int) -> String { "step-\(index)" }

    private func moveToSteps(_ index: Int) {
        Haptics.tick()
        LineMove.toSteps(&draft, index: index, position: movedToSteps)
        movedToSteps += 1
    }

    private func moveToIngredients(_ index: Int) {
        Haptics.tick()
        showAllLines = true
        LineMove.toIngredients(&draft, index: index)
    }

    /// Ginge beim Abbrechen etwas verloren? Ein eingelesenes Rezept zählt immer, sonst nur Änderungen.
    private var hasInput: Bool {
        if isNew && draft.origin != "manual" { return true }
        guard let opened else { return false }
        return draft != opened || books != openedBooks
    }

    /// Zeichnung beim Öffnen einmal festlegen: Tippen am Titel lässt sie nicht springen, und sie wird mitgespeichert.
    private func fixDish() {
        guard draft.dishMotif.isEmpty else { return }
        draft.dishMotif = DishArt.style(key: dishKey, title: draft.title, ingredients: draft.parsedIngredients.filter(\.isFood).map(\.raw)).motif.rawValue
    }

    /// Kopf: Titel links, rechts das Bild (oder Foto); darunter „Von wem?“, Portionen und Dauer.
    private var head: some View {
        VStack(alignment: .leading, spacing: 14) {
            Adaptive(spacing: 14) {
                titleBlock
                picture
            }
            if let duplicateTitle { notice(T("review.duplicate", duplicateTitle)) }
            personField
            amounts
            if askServings {
                servingsQuestion
            } else if !draft.servingsKnown {
                notice(T("detail.servings.unknown"))
            }
        }
    }

    /// „Für wie viele Personen ist das Rezept?“ mit der Angabe aus dem Original und klaren Antworten.
    private var servingsQuestion: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("review.ask.servings"))
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let yield = draft.yieldText {
                Text(T("review.servings.yield", yield))
                    .font(Typo.note())
                    .foregroundStyle(Palette.subOnSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Adaptive(spacing: 8) {
                ForEach([2, 4, 6, 8], id: \.self) { count in
                    answerChip("\(count)") {
                        Haptics.tick()
                        draft.servings = count
                        draft.servingsKnown = true
                    }
                    .accessibilityLabel(TN("common.servings", count))
                }
            }
            answerChip(T("review.servings.keep")) {
                Haptics.tick()
                servingsAnswered = true
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .softFill(Palette.tile, radius: Look.askRadius)
        .id(Self.servingsID)
    }

    @ViewBuilder
    private var picture: some View {
        if let image = draft.imageData.flatMap({ UIImage(data: $0) }) {
            FotoBild(image: image, radius: 18).frame(width: 72, height: 72)
        } else {
            ZutatenKachel(zutaten: ZutatCache.zutaten(title: draft.title, ingredients: draft.ingredients, steps: draft.steps), width: 72)
        }
    }

    /// „Von wem? Oma“: macht aus einem Rezept ein Familienrezept.
    private var personField: some View {
        Adaptive(spacing: 12, alignment: .firstTextBaseline) {
            Text(T("review.person"))
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
            TextField(T("review.person.placeholder"), text: $draft.person)
                .font(Typo.body())
                .submitLabel(.done)
                .accessibilityLabel(T("review.person"))
        }
        .inputField(padding: 14)
    }

    /// Ruhiger Hinweis auf einer Kachel.
    private func notice(_ text: String) -> some View {
        Text(text)
            .font(Typo.note())
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .softFill(Palette.tile)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            TextField(T("review.title.placeholder"), text: $draft.title, axis: .vertical)
                .font(.system(.title, design: .default, weight: .semibold))
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .foregroundStyle(Palette.ink)
                .lineLimit(1...4)
            if let source = draft.sourceName ?? draft.sourceURL {
                Text(source)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Rückfrage an Ort und Stelle (ruhige Fläche): die Zeile wie gelesen, die Frage und klare Antwortknöpfe.
    /// Gebinde: übliche Größen (400 g · 800 g), „Andere“ (Zeile bearbeiten), „Unbekannt“ (ohne Größe übernehmen).
    /// Vage Menge: „Menge eingeben“, „Ohne Menge übernehmen“. Keine erfundenen Mengen: die Wahl trifft der Nutzer.
    /// „Original ansehen“ und „Zeile löschen“: langes Drücken (und „Bearbeiten“).
    private func unsureField(index: Int, line: IngredientLine, question: ReviewQuestion) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZutatZeile(line: line)
            Text(questionText(question))
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if question.kind == .step {
                Adaptive(spacing: 8) {
                    answerChip(T("review.move.steps")) { moveToSteps(index) }
                    answerChip(T("review.move.keepIngredient")) {
                        Haptics.tick()
                        kept.insert(line.raw)
                    }
                }
            } else {
            Adaptive(spacing: 8) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { _, option in
                    answerChip(option.label) {
                        Haptics.tick()
                        if index >= 0 && index < draft.ingredients.count {
                            draft.ingredients[index] = option.replacement
                        }
                    }
                }
                answerChip(question.kind == .check ? T("common.edit") : question.options.isEmpty ? T("review.answer.enter") : T("review.answer.other")) {
                    editIngredients = true
                }
            }
            // Gleichwertige Antwort, deshalb ein Knopf wie die anderen.
            answerChip(question.kind == .check ? T("review.answer.right")
                       : question.options.isEmpty ? T("review.answer.noAmount") : T("review.answer.unknown")) {
                Haptics.tick()
                kept.insert(line.raw)
            }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .softFill(Palette.tile, radius: Look.askRadius)
        .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: Look.askRadius, style: .continuous))
        .contextMenu {
            if sourceLink != nil {
                Button { original = line } label: { Label(T("review.original"), systemImage: "quote.opening") }
            }
            Button { moveToSteps(index) } label: { Label(T("review.move.steps"), systemImage: "arrow.down") }
            Button(role: .destructive) {
                Haptics.tick()
                if index >= 0 && index < draft.ingredients.count { draft.ingredients.remove(at: index) }
            } label: {
                Label(T("review.line.delete"), systemImage: "trash")
            }
        }
        .padding(.vertical, 6)
        .id(Self.askID(index))
    }

    /// „Wie viel enthält die Dose?“ / „Welche Menge?“
    private func questionText(_ question: ReviewQuestion) -> String {
        switch question.kind {
        case .size(let unit):
            switch unit {
            case .jar: return T("review.ask.size.jar")
            case .pack: return T("review.ask.size.pack")
            default: return T("review.ask.size.can")
            }
        case .amount:
            return T("review.ask.amount")
        case .check:
            return T("review.ask.check")
        case .step:
            return T("review.ask.step")
        }
    }

    /// Kleiner Knopf: weiße Kapsel mit feiner Linie, mindestens 44 pt hoch.
    private func answerChip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { kapsel(title) }
            .buttonStyle(.plain)
    }

    /// Eine Form für alle kleinen Knöpfe der Seite: Antworten, „Bearbeiten“ und Kochbücher (gewählt = dunkler Rand).
    private func kapsel(_ title: String, on: Bool = false) -> some View {
        Text(title)
            .font(Typo.bodyBold().monospacedDigit())
            .foregroundStyle(Palette.ink)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .frame(minHeight: 44)
            .background(Capsule().fill(Palette.bg))
            .overlay(Capsule().strokeBorder(on ? Palette.ink : Palette.line2, lineWidth: on ? 2 : Look.line))
            .contentShape(Capsule())
    }

    /// Portionen und Dauer, je eine Zeile: links der Name, rechts − Wert +.
    private var amounts: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            amountRow(T("detail.servings.label")) {
                MengenWahl(draft.servingsKnown ? "\(draft.servings)" : T("review.minutes.none"), less: T("detail.servings.less"), more: T("detail.servings.more"),
                           canLess: draft.servings > 1, canMore: draft.servings < 50, stretch: typeSize.isAccessibilitySize,
                           valueWidth: 108, spoken: draft.servingsKnown ? TN("common.servings", draft.servings) : T("detail.servings.unknown"),
                           onLess: { changeServings(-1) }, onMore: { changeServings(1) })
            }
            Hairline()
            amountRow(T("review.minutes")) {
                MengenWahl(draft.minutes.map { T("common.minutes", $0) } ?? T("review.minutes.none"),
                           less: T("review.minutes.less"), more: T("review.minutes.more"),
                           canLess: draft.minutes != nil, canMore: (draft.minutes ?? 0) < 600, stretch: typeSize.isAccessibilitySize,
                           valueWidth: 108,
                           onLess: { if let m = draft.minutes { draft.minutes = m > 5 ? m - 5 : nil } },
                           onMore: { draft.minutes = min(600, (draft.minutes ?? 0) + 5) })
            }
            Hairline()
        }
    }

    private func amountRow<Control: View>(_ title: String, @ViewBuilder control: @escaping () -> Control) -> some View {
        Adaptive(spacing: 8) {
            Text(title)
                .font(Typo.body())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
            control()
        }
        .padding(.vertical, typeSize.isAccessibilitySize ? 12 : 4)
    }

    private func changeServings(_ step: Int) {
        draft.servings = min(50, max(1, draft.servings + step))
        draft.servingsKnown = true
    }

    /// Zutaten mit Menge und Name; die unsichere Zeile klappt an ihrer Stelle als Rückfrage auf.
    private var ingredientsTable: some View {
        VStack(alignment: .leading, spacing: 0) {
            Adaptive(spacing: 8) {
                Text(T("detail.ingredients"))
                    .titleStyle()
                    .accessibilityAddTraits(.isHeader)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                answerChip(T("common.edit")) { editIngredients = true }
            }
            if parsed.isEmpty {
                Hairline()
                Button {
                    editIngredients = true
                } label: {
                    Label(T("review.ingredients.add"), systemImage: "plus")
                        .font(Typo.button())
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            ForEach(Array(visibleLines.enumerated()), id: \.offset) { index, line in
                if let question = question(for: line) {
                    unsureField(index: index, line: line, question: question)
                } else {
                    Hairline()
                    Menu {
                        Button { moveToSteps(index) } label: { Label(T("review.move.steps"), systemImage: "arrow.down") }
                        Button(role: .destructive) {
                            Haptics.tick()
                            if draft.ingredients.indices.contains(index) { draft.ingredients.remove(at: index) }
                        } label: {
                            Label(T("review.line.delete"), systemImage: "trash")
                        }
                    } label: {
                        ingredientRow(line)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("review.line.hint"))
                }
            }
            if hiddenCount > 0 {
                Hairline()
                Button {
                    showAllLines = true
                } label: {
                    Text(TN("review.more.lines", hiddenCount))
                        .font(Typo.note())
                        .foregroundStyle(Palette.sub)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func ingredientRow(_ line: IngredientLine) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZutatZeile(line: line)
            if line.quantity == nil, line.isFood {
                Text(line.needsCheck ? T("detail.check") : T("review.noAmount"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, typeSize.isAccessibilitySize ? 0 : 92)
            }
        }
        .padding(.vertical, 7)
        .frame(minHeight: 47)
        .accessibilityElement(children: .combine)
        // Am unteren Rand erscheint eine Zeile erst, wenn sie ganz zu sehen ist, statt halb angeschnitten.
        .scrollTransition(.animated(.easeOut(duration: 0.15)).threshold(.visible(1)), axis: .vertical) { zeile, phase in
            zeile.opacity(phase == .bottomTrailing ? 0 : 1)
        }
    }

    /// Zeilen der Tabelle: zuerst nur die ersten sechs, wenn der Rest sicher gelesen ist.
    private var visibleLines: [IngredientLine] {
        let rest = parsed.dropFirst(Self.collapsedLines)
        if showAllLines || rest.isEmpty || rest.contains(where: { ReviewQuestion.make(for: $0, doubtful: draft.doubtful.contains($0.raw)) != nil }) { return parsed }
        return Array(parsed.prefix(Self.collapsedLines))
    }

    private var hiddenCount: Int { parsed.count - visibleLines.count }

    /// „Zubereitung  5 Schritte ⌄“: aufklappbar, damit die Schritte vor dem Speichern prüfbar sind.
    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Adaptive(spacing: 8) {
                Text(T("detail.steps"))
                    .titleStyle()
                    .accessibilityAddTraits(.isHeader)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                if !draft.steps.isEmpty {
                    Button {
                        Haptics.tick()
                        withAnimation(.easeInOut(duration: 0.2)) { showSteps.toggle() }
                    } label: {
                        HStack(spacing: 6) {
                            Text(TN("detail.steps.count", draft.steps.count))
                            Image(systemName: showSteps ? "chevron.up" : "chevron.down")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .font(Typo.note())
                        .foregroundStyle(Palette.sub)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(showSteps ? T("review.steps.hide") : T("review.steps.show"))
                    .accessibilityAddTraits(showSteps ? .isSelected : [])
                }
            }
            if draft.steps.isEmpty {
                Button {
                    editSteps = true
                } label: {
                    Label(T("review.steps.add"), systemImage: "plus")
                        .font(Typo.button())
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if showSteps, !draft.steps.isEmpty {
                answerChip(T("common.edit")) { editSteps = true }
                Text(T("review.line.hint"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(Array(draft.steps.enumerated()), id: \.offset) { index, step in
                    Hairline()
                    stepRow(index: index, step: step)
                }
            }
        }
        .padding(.top, -6)
    }

    /// Ein Schritt: Antippen verschiebt oder löscht. Sieht er wie eine Zutat aus, steht die Rückfrage darunter.
    private func stepRow(index: Int, step: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Menu {
                Button { moveToIngredients(index) } label: { Label(T("review.move.ingredients"), systemImage: "arrow.up") }
                Button(role: .destructive) {
                    Haptics.tick()
                    if draft.steps.indices.contains(index) { draft.steps.remove(at: index) }
                } label: {
                    Label(T("review.line.delete"), systemImage: "trash")
                }
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text("\(index + 1)")
                        .font(Typo.section().monospacedDigit())
                        .foregroundStyle(Palette.ink)
                        .frame(minWidth: 24, alignment: .leading)
                    Text(step)
                        .font(Typo.body())
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("review.line.hint"))
            if !keptSteps.contains(step), LineMove.looksLikeIngredient(step) {
                Text(T("review.ask.ingredient"))
                    .font(Typo.bodyBold())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Adaptive(spacing: 8) {
                    answerChip(T("review.move.ingredients")) { moveToIngredients(index) }
                    answerChip(T("review.move.keepStep")) {
                        Haptics.tick()
                        keptSteps.insert(step)
                    }
                }
            }
        }
        .id(Self.stepID(index))
    }

    /// Kochbücher als Kapseln zum Antippen (gewählt = dunkler Rand), „+“ öffnet die Auswahl.
    private var bookSection: some View {
        Adaptive(spacing: 10) {
            Text(T("review.book"))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(cookbooks) { book in
                        let on = books.contains(book.id)
                        Button {
                            Haptics.tick()
                            if on { books.remove(book.id) } else { books.insert(book.id) }
                        } label: {
                            kapsel(book.name, on: on)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                    Button {
                        pickBooks = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Palette.bg))
                            .overlay(Circle().strokeBorder(Palette.line2, lineWidth: Look.line))
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("books.picker.title"))
                }
                .padding(.vertical, 2)
            }
        }
    }
}
