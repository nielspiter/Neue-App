import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Prüfen vor dem Speichern. Das Glas füllt sich mit den gelesenen Zutaten: Wer eine Zeile ändert, sieht es sofort.
/// Nichts geht still verloren: Eine unsichere Zeile klappt an Ort und Stelle als Rückfrage mit klaren Antwortknöpfen auf
/// („Wie viel enthält die Dose?“ · 400 g · 800 g · Andere · Unbekannt).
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
    /// Schritte aufgeklappt (vor dem Speichern prüfbar).
    @State private var showSteps = false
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
            guard !kept.contains(line.raw), let question = ReviewQuestion.make(for: line) else { return nil }
            return UnsureItem(index: pair.offset, line: line, question: question)
        }
    }

    struct UnsureItem: Identifiable {
        let index: Int
        let line: IngredientLine
        let question: ReviewQuestion
        var id: Int { index }
    }

    /// Erste Zeilen der Tabelle; der Rest klappt auf.
    private static let collapsedLines = 6

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                head
                ingredientsTable
                stepsSection
                bookSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBg()
        .safeAreaInset(edge: .bottom) {
            Button {
                onSave()
            } label: {
                Text(isNew ? T("add.title") : T("common.save"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(FilledButtonStyle())
            .disabled(!canSave)
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 10)
            .softFooter()
        }
        .navigationTitle(isNew ? T("review.title") : T("review.edit"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.cancel")) {
                    if hasInput { confirmDiscard = true } else { onCancel() }
                }
                    .disabled(isSaving)
            }
            ToolbarItem(placement: .confirmationAction) {
                // „1 Rückfrage“ statt eines Anteils (keine Genauigkeits-Prozentangabe). Gespeichert wird mit dem großen Knopf unten.
                if !openUnsure.isEmpty {
                    Text(openUnsure.count == 1 ? T("review.ask.one") : T("review.ask.many", openUnsure.count))
                        .font(Typo.note().weight(.semibold))
                        .foregroundStyle(Palette.ink)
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
        .discardDialog(isPresented: $confirmDiscard, onDiscard: onCancel)
        .onAppear {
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

    /// Ginge beim Abbrechen etwas verloren? Ein eingelesenes Rezept zählt immer, sonst nur Änderungen.
    private var hasInput: Bool {
        if isNew && draft.origin != "manual" { return true }
        guard let opened else { return false }
        return draft != opened || books != openedBooks
    }

    /// Zeichnung beim Öffnen einmal festlegen: Tippen am Titel lässt sie nicht springen, und sie wird mitgespeichert.
    private func fixDish() {
        guard draft.dishMotif.isEmpty else { return }
        draft.dishMotif = DishArt.style(key: dishKey, title: draft.title, ingredients: draft.ingredients).motif.rawValue
    }

    /// Kopf: Titel links, rechts das Glas (oder Foto) auf dem Brett; darunter „Von wem?“, Portionen und Minuten.
    private var head: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 0) {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 12) {
                        titleBlock
                        jar
                    }
                } else {
                    HStack(alignment: .bottom, spacing: 14) {
                        titleBlock.padding(.bottom, 14)
                        jar
                    }
                }
                ShelfBoard(bleed: 20)
            }
            if let duplicateTitle { notice(T("review.duplicate", duplicateTitle)) }
            personField
            pills
            if !draft.servingsKnown { notice(T("review.servings.unknown")) }
        }
    }

    @ViewBuilder
    private var jar: some View {
        if let data = draft.imageData, let image = UIImage(data: data) {
            PhotoStand(image: image, width: 104, height: 128)
        } else if draft.ingredients.isEmpty {
            JarView(layers: [], width: 104, look: .open)
        } else {
            JarView(layers: JarCache.layers(ingredients: draft.ingredients, steps: draft.steps),
                    seed: DishArt.stableHash(dishKey), width: 104)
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

    /// Ruhiger Hinweis in Safran-Tönung.
    private func notice(_ text: String) -> some View {
        Text(text)
            .font(Typo.note())
            .foregroundStyle(Palette.onTint)
            .fixedSize(horizontal: false, vertical: true)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .softFill(Palette.tint)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            TextField(T("review.title.placeholder"), text: $draft.title, axis: .vertical)
                .font(Typo.dishTitle())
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

    /// Rückfrage an Ort und Stelle (ruhige Fläche): mit Safran-Rand die Zeile wie gelesen, die Frage und klare Antwortknöpfe.
    /// Gebinde: übliche Größen (400 g · 800 g), „Andere“ (Zeile bearbeiten), „Unbekannt“ (ohne Größe übernehmen).
    /// Vage Menge: „Menge eingeben“, „Ohne Menge übernehmen“. Keine erfundenen Mengen: die Wahl trifft der Nutzer.
    private func unsureField(index: Int, line: IngredientLine, question: ReviewQuestion) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if let q = line.quantity {
                    Text([Quantity.format(q), line.unit?.label(for: q)].compactMap { $0 }.joined(separator: " "))
                        .font(Typo.bodyBold().monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: typeSize.isAccessibilitySize ? nil : 78, alignment: .leading)
                }
                Text(verbatim: line.quantity == nil ? line.raw : line.name)
                    .font(Typo.body())
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.ink)
            Text(questionText(question))
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Adaptive(spacing: 8) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { _, option in
                    answerChip(option.label) {
                        Haptics.tick()
                        if index >= 0 && index < draft.ingredients.count {
                            draft.ingredients[index] = option.replacement
                        }
                    }
                }
                answerChip(question.options.isEmpty ? T("review.answer.enter") : T("review.answer.other")) {
                    editIngredients = true
                }
            }
            textAction(question.options.isEmpty ? T("review.answer.noAmount") : T("review.answer.unknown"), bold: true) {
                Haptics.tick()
                kept.insert(line.raw)
            }
            Adaptive(spacing: 20) {
                if sourceLink != nil {
                    textAction(T("review.original"), symbol: "quote.opening") {
                        Haptics.tick()
                        original = line
                    }
                }
                textAction(T("review.line.delete"), symbol: "trash") {
                    Haptics.tick()
                    if index >= 0 && index < draft.ingredients.count {
                        draft.ingredients.remove(at: index)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .softFill(Palette.soft, radius: 16)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Palette.accent, lineWidth: Look.border))
        .padding(.vertical, 6)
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
        }
    }

    /// Antwortknopf: weiße Kapsel mit feiner Linie, mindestens 44 pt hoch.
    private func answerChip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typo.bodyBold().monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(Capsule().fill(Palette.card))
                .overlay(Capsule().strokeBorder(Palette.line2, lineWidth: Look.line))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func textAction(_ title: String, symbol: String? = nil, bold: Bool = false,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let symbol { Image(systemName: symbol).font(.system(size: 12, weight: .regular)) }
                Text(title)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(bold ? Typo.note().weight(.semibold) : Typo.note())
            .foregroundStyle(bold ? Palette.ink : Palette.sub)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Portionen und Minuten mit − und +.
    private var pills: some View {
        Adaptive(spacing: 8) {
            stepper(value: TN("common.servings", draft.servings),
                    less: T("detail.servings.less"), more: T("detail.servings.more"),
                    onLess: { changeServings(-1) },
                    onMore: { changeServings(1) })
            stepper(value: draft.minutes.map { T("common.minutes", $0) } ?? T("review.minutes.none"),
                    less: T("review.minutes.less"), more: T("review.minutes.more"),
                    onLess: { if let m = draft.minutes { draft.minutes = m > 5 ? m - 5 : nil; Haptics.tick() } },
                    onMore: { draft.minutes = min(600, (draft.minutes ?? 0) + 5); Haptics.tick() })
        }
    }

    private func changeServings(_ step: Int) {
        draft.servings = min(50, max(1, draft.servings + step))
        draft.servingsKnown = true
        Haptics.tick()
    }

    private func stepper(value: String, less: String, more: String,
                         onLess: @escaping () -> Void, onMore: @escaping () -> Void) -> some View {
        HStack(spacing: 0) {
            RoundIconButton(symbol: "minus", label: less, size: 44, action: onLess)
            Text(value)
                .font(Typo.note().monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 4)
            RoundIconButton(symbol: "plus", label: more, size: 44, action: onMore)
        }
        .frame(maxWidth: .infinity)
        .overlay(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous).strokeBorder(Palette.line2, lineWidth: Look.line))
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Zutaten als Tabelle Menge | Einheit | Zutat; die unsichere Zeile klappt an ihrer Stelle als Rückfrage auf.
    private var ingredientsTable: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                if typeSize.isAccessibilitySize {
                    Text(T("detail.ingredients"))
                } else {
                    Text(T("review.col.amount"))
                        .frame(width: 52, alignment: .leading)
                    Text(T("review.col.unit"))
                        .frame(width: 64, alignment: .leading)
                    Text(T("review.col.name"))
                }
                Spacer(minLength: 4)
                Button {
                    editIngredients = true
                } label: {
                    Text(T("common.edit"))
                        .font(Typo.note().weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .font(Typo.small())
            .foregroundStyle(Palette.sub)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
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
                if !kept.contains(line.raw), let question = ReviewQuestion.make(for: line) {
                    unsureField(index: index, line: line, question: question)
                } else {
                    Hairline()
                    ingredientRow(line)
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

    @ViewBuilder
    private func ingredientRow(_ line: IngredientLine) -> some View {
        let number = line.quantity.map { Quantity.format($0) } ?? ""
        let unit = line.quantity == nil ? "" : (line.unit?.label(for: line.quantity) ?? "")
        Group {
            if typeSize.isAccessibilitySize {
                AmountColumn(amount: [number, unit].filter { !$0.isEmpty }.joined(separator: " ")) { ingredientName(line) }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(number)
                        .font(Typo.body().monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: 52, alignment: .leading)
                    Text(unit)
                        .font(Typo.body())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: 64, alignment: .leading)
                    ingredientName(line)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .foregroundStyle(Palette.ink)
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }

    private func ingredientName(_ line: IngredientLine) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(line.confident ? line.name : line.raw)
                .font(Typo.body())
                .fixedSize(horizontal: false, vertical: true)
            if line.quantity == nil {
                Text(T("review.noAmount"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Zeilen der Tabelle: zuerst nur die ersten sechs, wenn der Rest sicher gelesen ist.
    private var visibleLines: [IngredientLine] {
        let rest = parsed.dropFirst(Self.collapsedLines)
        if showAllLines || rest.isEmpty || rest.contains(where: { ReviewQuestion.make(for: $0) != nil }) { return parsed }
        return Array(parsed.prefix(Self.collapsedLines))
    }

    private var hiddenCount: Int { parsed.count - visibleLines.count }

    /// „Zubereitung · 5 Schritte ⌄“: aufklappbar, damit die Schritte vor dem Speichern prüfbar sind.
    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                if draft.steps.isEmpty {
                    Text(TN("detail.steps.head", draft.steps.count))
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                } else {
                    Button {
                        Haptics.tick()
                        withAnimation(.easeInOut(duration: 0.2)) { showSteps.toggle() }
                    } label: {
                        HStack(spacing: 6) {
                            Text(TN("detail.steps.head", draft.steps.count))
                                .multilineTextAlignment(.leading)
                            Image(systemName: showSteps ? "chevron.up" : "chevron.down")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(showSteps ? T("review.steps.hide") : T("review.steps.show"))
                    .accessibilityAddTraits(showSteps ? .isSelected : [])
                }
                Spacer(minLength: 4)
                Button {
                    editSteps = true
                } label: {
                    Text(T("common.edit"))
                        .font(Typo.note().weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
            if showSteps {
                ForEach(Array(draft.steps.enumerated()), id: \.offset) { index, step in
                    Hairline()
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("\(index + 1)")
                            .font(Typo.quantity())
                            .foregroundStyle(Palette.ink)
                            .frame(minWidth: 24, alignment: .leading)
                        Text(step)
                            .font(Typo.body())
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(.top, -6)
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
                            Text(book.name)
                                .font(Typo.note().weight(.medium))
                                .lineLimit(1)
                                .foregroundStyle(Palette.ink)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(Capsule().fill(Palette.card))
                                .overlay(Capsule().strokeBorder(on ? Palette.ink : Palette.line2, lineWidth: on ? 2 : Look.line))
                                .contentShape(Capsule())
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
                            .background(Circle().fill(Palette.card))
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
