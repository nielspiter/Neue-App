import SwiftUI
import SwiftData
import PhotoCore

/// Alle gemerkten Rezepte auf schwarzen Brettern, das mit der fälligsten Zutat zuerst. Rot nur neben dem, was heute weg muss.
struct RecipesView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }) private var pantry: [PantryItem]
    let onScan: () -> Void
    @State private var opened: SavedRecipe?
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 38

    private struct Entry: Identifiable {
        let recipe: SavedRecipe
        let idea: RecipeIdea
        /// Fälligste Zutat, `nil` = nichts davon im Kühlschrank.
        let due: Faellig?
        var days: Int? { due?.days }
        var id: PersistentIdentifier { recipe.persistentModelID }
    }

    private var things: [Faellig] { pantry.map(\.faellig) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private var open: [Entry] {
        let things = self.things
        return recipes.enumerated().compactMap { offset, recipe -> (Int, Entry)? in
            guard recipe.cookedAt == nil, let idea = recipe.idea else { return nil }
            return (offset, Entry(recipe: recipe, idea: idea, due: RecipeOrder.used(idea, things).first))
        }
        .sorted { a, b in
            let daysA = a.1.days ?? Int.max, daysB = b.1.days ?? Int.max
            return daysA == daysB ? a.0 < b.0 : daysA < daysB
        }
        .map { $0.1 }
    }

    private var cooked: [SavedRecipe] {
        recipes.filter { $0.cookedAt != nil }.sorted { ($0.cookedAt ?? .distantPast) > ($1.cookedAt ?? .distantPast) }
    }

    var body: some View {
        let open = self.open
        let cooked = self.cooked
        let isDue = (open.first?.days ?? 1) <= 0
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(text: T("tab.recipes")).padding(.horizontal, Kante.rand).padding(.top, 8)
                if let first = open.first {
                    row(first, onRed: isDue && !isLarge)
                    below(first, onRed: isDue && !isLarge)
                }
                ForEach(open.dropFirst()) { entry in
                    laterRow(entry)
                    below(entry, onRed: false)
                }
                if recipes.isEmpty {
                    LeeresBrett(wort: T("saved.empty.title"), text: T("saved.empty.body"), schwarz: true)
                }
                if !cooked.isEmpty {
                    Text(T("recipes.cooked")).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand).padding(.top, 36)
                    ForEach(cooked) { cookedRow($0) }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 20)
        }
        .seite()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(action: onScan) { Label(T("scan.title"), systemImage: "camera") }
                .buttonStyle(KantenKnopf())
                .padding(.horizontal, Kante.rand)
                .padding(.vertical, 12)
                .background(Kante.grund)
                .weicherRand(true)
        }
        .fullScreenCover(item: $opened) { recipe in RecipeDetailView(saved: recipe).schriftgrenze() }
    }

    private func row(_ entry: Entry, onRed: Bool) -> some View {
        let rot = Kante.rotBreite(gross: false)
        let size = Kante.passend(entry.idea.title, titleSize, platz: Kante.breite - 2 * Kante.rand - (isLarge ? 0 : rot - Kante.rand))
        return Button { opened = entry.recipe } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .lastTextBaseline, spacing: 0) {
                    Text(entry.idea.title)
                        .font(.system(size: size, weight: .semibold)).tracking(-0.025 * size)
                        .multilineTextAlignment(.leading)
                        .padding(.leading, Kante.rand)
                    Spacer(minLength: 8)
                    if onRed, let days = entry.days {
                        Text(Tage.kurz(days))
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color.white)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.horizontal, 6)
                            .frame(width: rot)
                    }
                }
                .padding(.vertical, onRed ? 8 : 0)
                .background(alignment: .trailing) {
                    // Das Rot ist nur so hoch wie die Titelzeile, das Foto darunter hat die volle Breite.
                    if onRed { Kante.rot.frame(width: rot).accessibilityHidden(true) }
                }
                .padding(.top, onRed ? 20 : 28)
                .padding(.bottom, onRed ? 0 : 4)
                if let datei = Beispielbild.datei(entry.idea) {
                    GerichtFoto(datei: datei, hoehe: 160).padding(.top, onRed ? 0 : 6)
                }
                Brett(dicke: 8, farbe: Kante.tinte)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .contextMenu { deleteButton(entry.recipe) }
    }

    /// Weitere Rezepte: Name links, der ganze Teller klein rechts, wie bei den Vorschlägen. Ohne Foto oder in größter Schrift die volle Zeile.
    @ViewBuilder
    private func laterRow(_ entry: Entry) -> some View {
        if !isLarge, let datei = Beispielbild.datei(entry.idea) {
            compactRow(entry, datei)
        } else {
            row(entry, onRed: false)
        }
    }

    private func compactRow(_ entry: Entry, _ datei: String) -> some View {
        let photo: CGFloat = 162
        let size = Kante.passend(entry.idea.title, 28, platz: Kante.breite - photo - Kante.rand - 24)
        return Button { opened = entry.recipe } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom, spacing: 12) {
                    Text(entry.idea.title)
                        .font(.system(size: size, weight: .semibold)).tracking(-0.025 * size)
                        .multilineTextAlignment(.leading)
                        .padding(.leading, Kante.rand)
                        .padding(.bottom, 6)
                    Spacer(minLength: 0)
                    GerichtFoto(datei: datei, hoehe: photo / 1.5, klein: true).frame(width: photo)
                }
                Brett(dicke: 8, farbe: Kante.tinte)
            }
            .padding(.top, 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .contextMenu { deleteButton(entry.recipe) }
    }

    /// Ohne Rot sagt eine eigene Zeile, wessen Tage gemeint sind: „Cherrytomaten: noch 2 Tage“.
    private func below(_ entry: Entry, onRed: Bool) -> some View {
        let due = onRed ? nil : entry.due
        // Mehrere gerettete Zutaten nennt weiter die Zeile mit Zeit und Fehlendem.
        let namesRescued = due == nil || RecipeOrder.rescued(entry.idea, things).count > 1
        return VStack(alignment: .leading, spacing: 6) {
            if let due { Text(T("recipes.due", due.name, Tage.lang(due.days))).fixedSize(horizontal: false, vertical: true) }
            unbroken(RecipeOrder.line(entry.idea, things, namesRescued: namesRescued)).foregroundStyle(Kante.grau)
            let expired = RecipeChoice.expired(entry.idea, items: pantry)
            if !expired.isEmpty { Warnung(text: T("recipe.expiredMeat", expired.map(\.name).joined(separator: ", "))) }
            if !RecipeChoice.isSafe(entry.idea) { Warnung(text: T("recipe.notSafe")) }
        }
        .padding(.horizontal, Kante.rand)
        .padding(.top, 12)
    }

    /// Bricht nur zwischen Wörtern um: Das System trennte sonst „Cherryto-maten“.
    private func unbroken(_ text: String) -> some View {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let size = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits).pointSize
        // Etwas Luft, weil `umbruch` die engere halbfette Schrift misst.
        return Text(Kante.umbruch(text, size, platz: (Kante.breite - 2 * Kante.rand) * 0.93))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(text)
    }

    private func cookedRow(_ recipe: SavedRecipe) -> some View {
        Button { opened = recipe } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(recipe.title).wort(25).multilineTextAlignment(.leading)
                    if !isLarge {
                        Spacer(minLength: 0)
                        Text(day(recipe.cookedAt)).foregroundStyle(Kante.grau).fixedSize()
                    }
                }
                .padding(.horizontal, Kante.rand)
                .padding(.top, 14)
                if let datei = recipe.idea.flatMap({ Beispielbild.datei($0) }) {
                    GerichtFoto(datei: datei, hoehe: 160).padding(.top, 10)
                }
                Brett(farbe: Kante.tinte)
                if isLarge { Text(day(recipe.cookedAt)).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand).padding(.top, 6) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .contextMenu { deleteButton(recipe) }
    }

    private func deleteButton(_ recipe: SavedRecipe) -> some View {
        Button(role: .destructive) {
            withAnimation { context.delete(recipe) }
            try? context.save()
        } label: { Label(T("recipe.delete"), systemImage: "trash") }
    }

    /// Letzte sechs Tage als Wochentag, davor als Datum.
    private func day(_ date: Date?) -> String {
        guard let date else { return "" }
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return T("days.today") }
        let age = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: .now)).day ?? 0
        return age < 7 ? date.formatted(.dateTime.weekday(.wide)) : date.formatted(.dateTime.day().month(.abbreviated))
    }
}
