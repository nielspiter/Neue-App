import SwiftUI
import SwiftData
import PhotoCore

/// Prüfen vor dem Speichern (Bonschiene: Korrekturbon). Nichts geht still verloren: unsichere Zeilen stehen gestempelt oben.
/// Wird auch zum Bearbeiten eines gespeicherten Rezepts benutzt (`isNew == false`).
struct ReviewRecipeView: View {
    @Binding var draft: RecipeDraft
    @Binding var books: Set<UUID>
    var isNew: Bool
    var isSaving: Bool
    var onCancel: () -> Void
    var onSave: () -> Void

    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]
    @State private var editIngredients = false
    @State private var editSteps = false
    @State private var pickBooks = false
    /// Unsichere Zeilen, die der Nutzer mit „So lassen“ bestätigt hat (nur für diese Ansicht).
    @State private var kept: Set<String> = []
    @State private var showAllLines = false
    /// Schritte aufgeklappt (vor dem Speichern prüfbar).
    @State private var showSteps = false
    /// „Original ansehen“: Quelltext der Zeile und Link der Quelle.
    @State private var original: IngredientLine?
    @Environment(\.openURL) private var openURL

    private var parsed: [IngredientLine] { draft.parsedIngredients }

    /// Link der Quelle, wenn vorhanden (für „Original ansehen“).
    private var sourceLink: URL? {
        guard let raw = draft.sourceURL, let url = URL(string: raw), let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http" else { return nil }
        return url
    }
    private var canSave: Bool { !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSaving }

    /// Unsichere Zeilen mit ihrer Stelle in `draft.ingredients` (ohne die mit „So lassen“ bestätigten).
    private var openUnsure: [UnsureItem] {
        parsed.enumerated()
            .filter { !$0.element.confident && !kept.contains($0.element.raw) }
            .map { UnsureItem(index: $0.offset, line: $0.element) }
    }

    struct UnsureItem: Identifiable {
        let index: Int
        let line: IngredientLine
        var id: Int { index }
    }

    /// Erste Zeilen der Tabelle; der Rest klappt auf.
    private static let collapsedLines = 6

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                receipt
                stepsSection
                bookSection
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
        .steelBackground()
        .safeAreaInset(edge: .bottom) {
            Button {
                onSave()
            } label: {
                Text(T("common.save"))
            }
            .buttonStyle(FilledButtonStyle(height: 60))
            .disabled(!canSave)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Palette.bg)
        }
        .navigationTitle(isNew ? T("review.title") : T("review.edit"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.cancel")) { onCancel() }
                    .disabled(isSaving)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(T("common.save")) { onSave() }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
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

    /// Korrekturbon: Titel, Angaben, oben das Unsichere gestempelt, darunter die Zutaten-Tabelle.
    private var receipt: some View {
        VStack(alignment: .leading, spacing: 12) {
            // „1 Angabe prüfen“ / „3 Angaben prüfen“ statt eines Anteils (keine Genauigkeits-Prozentangabe).
            if !openUnsure.isEmpty {
                HStack {
                    Spacer()
                    Text(openUnsure.count == 1 ? T("review.check.one") : T("review.check.many", openUnsure.count))
                        .font(Typo.button(17, heavy: true))
                        .foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.trailing)
                }
            }
            TextField(T("review.title.placeholder"), text: $draft.title, axis: .vertical)
                .font(Typo.dishTitle())
                .foregroundStyle(Palette.ink)
                .lineLimit(1...4)
            if let source = draft.sourceName ?? draft.sourceURL {
                Text(source)
                    .font(Typo.amount(14))
                    .foregroundStyle(Palette.mute)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            pills
            ForEach(openUnsure) { item in
                unsureField(index: item.index, line: item.line)
            }
            ingredientsTable
        }
        .bon(padding: 16, torn: true)
    }

    /// Feld „Nicht sicher gelesen“ mit drei Antworten: so übernehmen, Menge ergänzen, Original ansehen
    /// (ohne Quelle stattdessen Löschen). Keine erfundenen Mengen.
    private func unsureField(index: Int, line: IngredientLine) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Stamp(T("review.unsure.stamp"), color: Palette.onHi)
            Text(verbatim: "„" + line.raw + "“")
                .font(Typo.section(18))
                .foregroundStyle(Palette.onHi)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                unsureButton(T("review.keep")) {
                    Haptics.tick()
                    kept.insert(line.raw)
                }
                unsureButton(T("review.amount.add")) {
                    editIngredients = true
                }
                if sourceLink != nil {
                    unsureButton(T("review.original")) {
                        Haptics.tick()
                        original = line
                    }
                } else {
                    unsureButton(T("common.delete")) {
                        Haptics.tick()
                        if index >= 0 && index < draft.ingredients.count {
                            draft.ingredients.remove(at: index)
                        }
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.hi)
    }

    private func unsureButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typo.button(15))
                .foregroundStyle(Palette.onHi)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 52)
                .overlay(Rectangle().strokeBorder(Palette.onHi, lineWidth: Bon.border))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Portionen und Minuten mit eckigen Knöpfen.
    private var pills: some View {
        HStack(spacing: 8) {
            stepper(value: T("common.servings", draft.servings),
                    less: T("detail.servings.less"), more: T("detail.servings.more"),
                    onLess: { if draft.servings > 1 { draft.servings -= 1; Haptics.tick() } },
                    onMore: { if draft.servings < 50 { draft.servings += 1; Haptics.tick() } })
            stepper(value: draft.minutes.map { T("common.minutes", $0) } ?? T("review.minutes.none"),
                    less: T("review.minutes.less"), more: T("review.minutes.more"),
                    onLess: { if let m = draft.minutes { draft.minutes = m > 5 ? m - 5 : nil; Haptics.tick() } },
                    onMore: { draft.minutes = min(600, (draft.minutes ?? 0) + 5); Haptics.tick() })
        }
    }

    private func stepper(value: String, less: String, more: String,
                         onLess: @escaping () -> Void, onMore: @escaping () -> Void) -> some View {
        HStack(spacing: 0) {
            SquareIconButton(symbol: "minus", label: less, size: 44, action: onLess)
            Text(value)
                .font(Typo.amount(14))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 4)
            SquareIconButton(symbol: "plus", label: more, size: 44, action: onMore)
        }
        .frame(maxWidth: .infinity)
    }

    private var ingredientsTable: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                Kicker(T("detail.ingredients"))
                Spacer(minLength: 4)
                Button {
                    editIngredients = true
                } label: {
                    Text(T("common.edit"))
                        .font(Typo.button(16))
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if parsed.isEmpty {
                DashedRule()
                Button {
                    editIngredients = true
                } label: {
                    Label(T("review.ingredients.add"), systemImage: "plus")
                        .font(Typo.button(17))
                        .foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            ForEach(Array(visibleLines.enumerated()), id: \.offset) { _, line in
                DashedRule()
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(IngredientFormat.amount(line).isEmpty ? "–" : IngredientFormat.amount(line))
                        .font(Typo.amount(16))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: 76, alignment: .trailing)
                    Text(line.confident ? line.name : line.raw)
                        .font(Typo.body())
                        .foregroundStyle(line.confident ? Palette.ink : Palette.onHi)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
            if hiddenCount > 0 {
                DashedRule()
                Button {
                    showAllLines = true
                } label: {
                    Text(T("review.more.lines", hiddenCount))
                        .font(Typo.note())
                        .foregroundStyle(Palette.mute)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Zeilen der Tabelle: zuerst nur die ersten sechs, wenn der Rest sicher gelesen ist.
    private var visibleLines: [IngredientLine] {
        let rest = parsed.dropFirst(Self.collapsedLines)
        if showAllLines || rest.isEmpty || rest.contains(where: { !$0.confident }) { return parsed }
        return Array(parsed.prefix(Self.collapsedLines))
    }

    private var hiddenCount: Int { parsed.count - visibleLines.count }

    /// „Zubereitung · 5 Schritte – ansehen ⌄“: aufklappbar, damit die Schritte vor dem Speichern prüfbar sind.
    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                Text(T("detail.steps.head", draft.steps.count))
                    .font(Typo.section(17))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 4)
                if !draft.steps.isEmpty {
                    Button {
                        Haptics.tick()
                        withAnimation(.easeInOut(duration: 0.2)) { showSteps.toggle() }
                    } label: {
                        HStack(spacing: 4) {
                            Text(showSteps ? T("review.steps.hide") : T("review.steps.show"))
                            Image(systemName: showSteps ? "chevron.up" : "chevron.down")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .font(Typo.button(16))
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(showSteps ? .isSelected : [])
                }
                Button {
                    editSteps = true
                } label: {
                    Text(T("common.edit"))
                        .font(Typo.button(16))
                        .foregroundStyle(Palette.accent)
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
                        .font(Typo.button(17))
                        .foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if showSteps {
                ForEach(Array(draft.steps.enumerated()), id: \.offset) { index, step in
                    DashedRule()
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("\(index + 1)")
                            .font(Typo.amount(17))
                            .foregroundStyle(Palette.accent)
                            .frame(minWidth: 24, alignment: .leading)
                        Text(step)
                            .font(Typo.body(16))
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(.horizontal, 2)
    }

    /// Kochbücher als Etiketten zum Antippen (gewählt = gefüllt), „+ Neu“ öffnet die Auswahl.
    private var bookSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Kicker(T("review.book"), color: Palette.mute)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(cookbooks) { book in
                        let on = books.contains(book.id)
                        Button {
                            Haptics.tick()
                            if on { books.remove(book.id) } else { books.insert(book.id) }
                        } label: {
                            Text(book.name.uppercased(with: AppLanguage.locale))
                                .font(Typo.label(14))
                                .tracking(Typo.labelTracking)
                                .lineLimit(1)
                                .foregroundStyle(on ? Palette.card : Palette.ink)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(on ? Palette.ink : Palette.card)
                                .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.stamp))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                    Button {
                        pickBooks = true
                    } label: {
                        Text("+ " + T("books.newShort").uppercased(with: AppLanguage.locale))
                            .font(Typo.label(14))
                            .tracking(Typo.labelTracking)
                            .lineLimit(1)
                            .foregroundStyle(Palette.ink)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 44)
                            .background(Palette.card)
                            .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: Bon.stamp))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("books.picker.title"))
                }
                .padding(.vertical, 1)
            }
        }
    }
}
