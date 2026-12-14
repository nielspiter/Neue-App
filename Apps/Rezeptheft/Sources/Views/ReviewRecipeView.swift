import SwiftUI
import SwiftData
import PhotoCore

/// Prüfen vor dem Speichern (Entwurf Pruefen-A1). Nichts geht still verloren: unsichere Zeilen sind gelb markiert.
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

    private var parsed: [IngredientLine] { draft.parsedIngredients }
    private var sureCount: Int { parsed.filter(\.confident).count }
    private var unsure: [IngredientLine] { parsed.filter { !$0.confident } }
    private var canSave: Bool { !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSaving }

    private var bookNames: String {
        let names = cookbooks.filter { books.contains($0.id) }.map(\.name)
        return names.isEmpty ? T("review.book.none") : names.joined(separator: ", ")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if isNew && draft.origin != "manual" && !parsed.isEmpty { status }
                header
                pills
                ingredientsSection
                if !unsure.isEmpty { unsureBanner }
                stepsSection
                bookRow
                Button(T("common.save")) { onSave() }
                    .buttonStyle(FilledButtonStyle())
                    .disabled(!canSave)
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
        .paperBackground()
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
    }

    private var status: some View {
        HStack(spacing: 6) {
            Image(systemName: unsure.isEmpty ? "checkmark.circle" : "exclamationmark.circle")
                .foregroundStyle(unsure.isEmpty ? Palette.basil : Palette.warn)
            Text(T("review.read"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(unsure.isEmpty ? Palette.basil : Palette.warn)
            Text("· " + T("review.sure", sureCount, parsed.count))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            RecipeImage(data: draft.imageData, title: draft.title, cornerRadius: 14)
                .frame(width: 72, height: 72)
            VStack(alignment: .leading, spacing: 4) {
                TextField(T("review.title.placeholder"), text: $draft.title, axis: .vertical)
                    .font(.heft(.title))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1...3)
                if let source = draft.sourceName ?? draft.sourceURL {
                    Label(source, systemImage: "link")
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                        .lineLimit(1)
                }
            }
        }
    }

    private var pills: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    if draft.servings > 1 { draft.servings -= 1; Haptics.tick() }
                } label: {
                    Image(systemName: "minus")
                }
                .accessibilityLabel(T("detail.servings.less"))
                Label(T("common.servings", draft.servings), systemImage: "person.2")
                    .font(.subheadline.weight(.medium))
                    .monospacedDigit()
                Button {
                    if draft.servings < 50 { draft.servings += 1; Haptics.tick() }
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(T("detail.servings.more"))
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 40)
            .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 1))

            HStack(spacing: 10) {
                Button {
                    if let m = draft.minutes { draft.minutes = m > 5 ? m - 5 : nil; Haptics.tick() }
                } label: {
                    Image(systemName: "minus")
                }
                .accessibilityLabel(T("review.minutes.less"))
                Label(draft.minutes.map { T("common.minutes", $0) } ?? T("review.minutes.none"), systemImage: "clock")
                    .font(.subheadline.weight(.medium))
                    .monospacedDigit()
                Button {
                    draft.minutes = min(600, (draft.minutes ?? 0) + 5)
                    Haptics.tick()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(T("review.minutes.more"))
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 40)
            .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 1))
        }
        .foregroundStyle(Palette.ink)
        .buttonStyle(.borderless)
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("detail.ingredients")) {
                Button(T("common.edit")) { editIngredients = true }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.tomato)
            }
            Text(T("review.columns"))
                .font(.footnote)
                .foregroundStyle(Palette.muted)
            VStack(spacing: 0) {
                if parsed.isEmpty {
                    Button {
                        editIngredients = true
                    } label: {
                        Label(T("review.ingredients.add"), systemImage: "plus")
                            .foregroundStyle(Palette.tomato)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                }
                ForEach(Array(parsed.enumerated()), id: \.offset) { index, line in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(IngredientFormat.amount(line).isEmpty ? "–" : IngredientFormat.amount(line))
                            .font(.body.weight(.semibold))
                            .foregroundStyle(IngredientFormat.amount(line).isEmpty ? Palette.line : Palette.ink)
                            .monospacedDigit()
                            .frame(width: 76, alignment: .trailing)
                        Text(line.confident ? line.name : line.raw)
                            .font(.body)
                            .foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if !line.confident {
                            Button(T("review.check")) { editIngredients = true }
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Palette.warn)
                                .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 9)
                    .padding(.horizontal, 6)
                    .background(line.confident ? Color.clear : Palette.warnSoft, in: RoundedRectangle(cornerRadius: 8))
                    .accessibilityElement(children: .combine)
                    if index < parsed.count - 1 {
                        Rectangle().fill(Palette.line).frame(height: 1)
                    }
                }
            }
            .heftCard(padding: 12, radius: 16)
        }
    }

    private var unsureBanner: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("review.unsure.title"))
                    .font(.subheadline.weight(.bold))
                Text(unsure.count == 1
                     ? "„\(unsure[0].raw)“"
                     : T("review.unsure.many", unsure.count))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            Button(T("review.check")) { editIngredients = true }
                .buttonStyle(OutlineButtonStyle(tint: Palette.warn))
        }
        .foregroundStyle(Palette.warn)
        .padding(14)
        .background(Palette.warnSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Palette.warn.opacity(0.3), lineWidth: 1))
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("detail.steps")) {
                Button(T("common.edit")) { editSteps = true }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.tomato)
            }
            VStack(alignment: .leading, spacing: 10) {
                if draft.steps.isEmpty {
                    Button {
                        editSteps = true
                    } label: {
                        Label(T("review.steps.add"), systemImage: "plus")
                            .foregroundStyle(Palette.tomato)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                }
                ForEach(Array(draft.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Palette.tomato)
                            .frame(width: 24, height: 24)
                            .overlay(Circle().strokeBorder(Palette.tomato.opacity(0.6), lineWidth: 1))
                        Text(step)
                            .font(.subheadline)
                            .foregroundStyle(Palette.ink)
                            .lineLimit(4)
                    }
                }
            }
            .heftCard(padding: 14, radius: 16)
        }
    }

    private var bookRow: some View {
        Button {
            pickBooks = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "book.closed")
                    .foregroundStyle(Palette.ink)
                Text(T("review.book"))
                    .foregroundStyle(Palette.muted)
                Spacer(minLength: 8)
                Text(bookNames)
                    .font(.headline)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.muted)
            }
            .heftCard(padding: 16, radius: 16)
        }
        .buttonStyle(.plain)
    }
}
