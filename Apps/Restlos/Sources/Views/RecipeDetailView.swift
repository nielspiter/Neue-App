import SwiftUI
import SwiftData
import AudioToolbox
import PhotoCore

/// Rezept Schritt für Schritt, als Fahrplan. Am Ende: "Gekocht!" mit Feier.
/// Lauf 5 „Küchentisch“: oben das gezeichnete Gericht auf warmem Verlauf, darüber ein cremiges Blatt mit Titel (New York),
/// Zeit, Portionen und kcal, grüner Kasten „Rettet …“, Zutaten als Zeilen mit Bild (rot nur „heute verbrauchen“, blau nur
/// „fehlt noch“ mit „+ Einkaufsliste“), Schritte, unten „Jetzt kochen“.
struct RecipeDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Bindable var saved: SavedRecipe
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    @Query(sort: \ShoppingItem.addedAt) private var shopping: [ShoppingItem]

    @State private var currentStep = 0
    @State private var cooking = false
    /// Nach dem Kochen: Der Ring „gerettet“ füllt sich um das Abgebuchte (`RescueRing`).
    @State private var rescueStep: RescueStep?
    /// Ließ sich etwas nicht sichern, sagt es diese Seite selbst (sie liegt auch im Foto-Ablauf).
    @State private var notSaved = false
    @State private var timerEnd: Date?
    /// Nach dem Kochen aus dem Vorrat abgebucht (sichtbar, mit „Rückgängig“).
    @State private var usedNow: [PantryItem] = []
    /// Timer ohne Mitteilungs-Erlaubnis: Hinweis statt stiller Erwartung.
    @State private var timerNote: String?

    /// Lauf 20 „Zeitleiste“ (E-3): statt des großen Bildes mit Blatt (Lauf 18: 244 pt) oben links das Gericht als weiße
    /// Kachel 128 pt, rechts Titel, Zeit, Portionen und kcal. Darunter „Zutaten · Alles da“ als 2er-Kacheln mit dem Tag
    /// („heute · 1 Schale“), dann der Ablauf als Minuten-Leiste, unten die feste Knopfleiste „Jetzt kochen“.
    /// Lauf 23 (AF4, AF5): Titel über der Bildkachel (88 pt), Kacheln einer Reihe gleich hoch, nur der Tag farbig.
    static let pictureSize: CGFloat = RecipeTiles.pictureSize

    var body: some View {
        ZStack {
            if let idea = saved.idea {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header(idea)
                        if cooking || saved.cookedAt != nil {
                            RoadmapView(steps: roadmap(idea))
                            if saved.cookedAt == nil { stopCookingButton }
                        } else {
                            ingredients(idea)
                            stepsPreview(idea)
                            // Lauf 24 (AI3): „Jetzt kochen“ als normale Zeile am Ende des Inhalts (scrollt mit) statt
                            // fest unten: Die Minuten-Leiste lief in Ruhelage unter Knopf und Dock (Bild „4-rezept“,
                            // y ≈ 780), ein halber Schritt stand über dem Knopf. Weggelassen: Dock und `safeAreaInset`.
                            // Lauf 25 (AJ6): Als Zeile im Inhalt lag der Knopf in Ruhelage unter dem Bildrand (Bild
                            // „4-rezept“, Lauf 24: nur die Oberkante bei y 885 von 900 sichtbar). Jetzt wieder fest unten
                            // (`cookBar`), aber mit dem sanften Verlauf darüber statt harter Dock-Linie: Was weiterläuft,
                            // blendet erkennbar aus, der Knopf steht ganz über dem Home-Balken.
                        }
                    }
                    .padding(.horizontal, Kitchen.edge)
                    .padding(.top, 8)
                    // Lauf 24 (AI3): 24 pt Luft unter der letzten Zeile. Lauf 25 (AJ6): Den Platz des festen Knopfs hält
                    // `safeAreaInset`; ganz unten beim Scrollen endet der letzte Schritt 24 pt über dem Verlauf.
                    .padding(.bottom, RecipeTiles.endGap)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .safeAreaInset(edge: .top) { timerBanner }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let idea = saved.idea, !cooking, saved.cookedAt == nil {
                cookBar(idea)
            }
        }
        .background(Kitchen.background.ignoresSafeArea())
        .onChange(of: cooking) { _, on in
            UIApplication.shared.isIdleTimerDisabled = on
            rememberCooking()
        }
        .onChange(of: currentStep) { _, _ in rememberCooking() }
        .onChange(of: timerEnd) { _, _ in rememberCooking() }
        .onAppear { resumeCooking() }
        .task(id: timerEnd) { await ringWhenDone() }
        .saveAlert($notSaved)
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        // Lauf 8 (E6-Rest): Geöffnet = gemerkt; nur solche Rezepte liefern Einkaufs-Vorschläge. Beispiel-Rezepte liegen nicht
        // im Speicher (`modelContext` leer) und bleiben unberührt.
        .onAppear {
            guard saved.openedAt == nil, saved.modelContext != nil else { return }
            saved.openedAt = .now
            try? context.save()
        }
        .navigationTitle(saved.title)
        .navigationBarTitleDisplayMode(.inline)
        // Lauf 20: Leiste im Grundton (kein Bild mehr darunter).
        .toolbarBackground(Kitchen.background, for: .navigationBar)
        // Lauf 7 (E7): Auf der Unterseite keine Menüleiste unter „Jetzt kochen“ (vorher drei Ebenen übereinander).
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            // Der Titel steht groß auf dem Blatt; oben über dem Bild bleibt nur der Zurück-Knopf.
            ToolbarItem(placement: .principal) { Text("").accessibilityHidden(true) }
        }
        .tint(Kitchen.ink)
    }

    /// Lauf 20 (E-3): Gericht als weiße Kachel (128 pt, Radius 22) neben Titel (gerundet fett), Zeit, Portionen, kcal.
    /// Bei großer Schrift steht der Text unter dem Bild.
    private func dishTile(_ idea: RecipeIdea) -> some View {
        Image(DishArt.match(idea.title).assetName)
            .resizable()
            .scaledToFit()
            .padding(RecipeTiles.pictureSize * 0.08)
            .frame(width: RecipeTiles.pictureSize, height: RecipeTiles.pictureSize)
            .kitchenCard(radius: 22)
            .accessibilityHidden(true)
    }

    /// Lauf 23 (AF5): Kopf entlastet. Der Titel steht über die volle Breite (vorher zweizeilig neben der Bildkachel), die
    /// Kachel ist 88 statt 128 pt; daneben nur zwei Zeilen („15 Min. · 2 Portionen“ zusammengelegt, kcal) und die Kapsel.
    /// Weggelassen: das eigene Portionen-Symbol (eine Zeile mit der Zeit).
    private func header(_ idea: RecipeIdea) -> some View {
        VStack(alignment: .leading, spacing: RecipeTiles.headerGap) {
            Text(idea.title)
                .font(Kitchen.titleMedium)
                .foregroundStyle(Kitchen.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 14) {
                    dishTile(idea)
                    factsBlock(idea)
                }
            } else {
                HStack(alignment: .center, spacing: 16) {
                    dishTile(idea)
                    factsBlock(idea)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if saved.cookedAt != nil {
                KitchenPill(text: T("recipe.cooked"), systemImage: "checkmark", kind: .neutral)
            }
            // J11: Mit den heutigen Angaben neu geprüft (Ernährung oder Allergien können sich seit dem Speichern geändert haben).
            ForEach(warnings(idea), id: \.self) { warning in
                KitchenNotice(text: warning)
            }
            // Lauf 21 (AC10): Der grüne Kasten „Rettet Reis vom Vortag, Spinat und Feta“ entfällt: Er wiederholte die
            // Namen, die direkt darunter in den Kacheln mit ihrem Tag stehen. Die Zahl steht als Kapsel „Rettet 3“ neben
            // dem Bild (`titleBlock`), wie auf den Karten der Rezeptliste.
            if !usedNow.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 12) {
                        if let rescueStep { RescueRing(step: rescueStep).id(rescueStep.after) }
                        Label(T("recipe.usedNow", NameList.joined(usedNow.map(\.name), limit: 4)), systemImage: "checkmark.circle")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Kitchen.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // Einzeln zurücklegen: Falsch Abgebuchtes kommt zurück, der Rest bleibt verbraucht.
                    ForEach(usedNow) { item in
                        Button {
                            undoUsed(item)
                        } label: {
                            Label(T("recipe.usedNow.back", item.name), systemImage: "arrow.uturn.backward")
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Kitchen.ink)
                        .buttonStyle(KitchenTextButtonStyle(tight: false))
                    }
                }
            }
            if let timerNote {
                Label(timerNote, systemImage: "bell.slash")
                    .font(.caption)
                    .foregroundStyle(Kitchen.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if cooking && saved.cookedAt == nil {
                Label(T("recipe.screenOn"), systemImage: "sun.max")
                    .font(.caption)
                    .foregroundStyle(Kitchen.secondary)
            }
        }
    }

    /// Neben der Bildkachel: „15 Min. · 2 Portionen“ und kcal (Text 2), darunter „Rettet 3“.
    /// Lauf 23 (AF5): Der Titel steht darüber (`header`); Zeit und Portionen in einer Zeile mit einem Symbol.
    private func factsBlock(_ idea: RecipeIdea) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Label(RecipeTiles.facts(minutes: idea.minutes, servings: idea.servings), systemImage: "clock")
                Label(idea.kcalText, systemImage: ProgressLayout.kcalSymbol)
            }
            .font(.subheadline)
            .foregroundStyle(Kitchen.secondary)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            let rescued: [String] = rescuedNames(idea)
            if !rescued.isEmpty && saved.cookedAt == nil {
                // Lauf 22 (AD10): ohne Symbol (las sich bei 11 pt wie „11“), wie die Kapseln der Rezeptliste.
                // Lauf 24 (AI6): „Rettet 3 (bald fällig)“: sagt, welche Zutaten zählen (die mit Tag Heute, Morgen oder In 2
                // Tagen darunter; Eier „Später“ nicht). Die Zahl bleibt dieselbe wie auf der Karte („Rettet 3“).
                KitchenPill(text: T("recipe.rescuesSoon", rescued.count), kind: .saved)
                    .accessibilityLabel(T("recipe.rescuesNames", NameList.joined(rescued)))
            }
        }
    }

    /// Hinweise aus `RecipeSafety.warnings` mit den aktuellen Antworten aus dem Fragebogen, in der Sprache des Rezepts
    /// (Lauf 5, L9: nicht der heutigen iPhone-Sprache).
    private func warnings(_ idea: RecipeIdea) -> [String] {
        let profile = RecipeSafety.profile()
        return RecipeSafety.warnings(for: idea, diet: profile.diet, allergies: profile.allergies, language: saved.recipeLanguage)
    }

    /// Was dieses Rezept von dem verbraucht, was im Kühlschrank bald weg muss. Lauf 22 (AD1): dieselbe Funktion wie
    /// `Pantry.rescueCount` (eine Zählweise für Start, Rezeptliste und Rezeptseite).
    private func rescuedNames(_ idea: RecipeIdea) -> [String] {
        Pantry.rescuedUses(idea, urgent: Pantry.urgentNames(pantry), language: saved.recipeLanguage)
    }

    /// Lauf 6 (Q8): Abgleich in der Sprache des Rezepts, wie die Warnungen. Lauf 16 (F1): zuerst das früheste noch nicht
    /// abgelaufene Ding (`RecipeUseNote.item`), Abgelaufenes nur, wenn es nichts anderes gibt.
    private func pantryItem(for use: String) -> PantryItem? {
        RecipeUseNote.item(for: use, in: pantry, language: saved.recipeLanguage)
    }

    private func isOnList(_ name: String) -> Bool {
        let key = Pantry.normalized(name)
        return shopping.contains { !$0.done && Pantry.normalized($0.name) == key }
    }

    private func ingredients(_ idea: RecipeIdea) -> some View {
        // Lauf 16 (F7): dieselbe Rechnung wie auf der Karte (`RecipeNeeds`, Grundvorrat abgezogen).
        let needs: RecipeNeeds.Count = RecipeNeeds.count(idea, staples: Staples.load(), language: saved.recipeLanguage)
        let toBuy: [String] = needs.toBuy
        let have: Int = needs.have
        let total: Int = needs.total
        return VStack(alignment: .leading, spacing: 0) {
            // Lauf 20 „Zeitleiste“ (E-3): Kopf als kleine Versalien-Zeile „ZUTATEN · ALLES DA“.
            // Lauf 15 (P15): eine Angabe, wie auf der Karte: „Alles da“ statt „4 von 4 Zutaten da“ (`RecipeHave`).
            // Lauf 16 (F7): ohne Zutaten kein „Alles da“ über einer leeren Liste.
            Text(RecipeTiles.header(total > 0 ? RecipeHave.text(have: have, total: total) : nil))
                .font(.footnote.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(Kitchen.secondary)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 10)
            // Lauf 19 (X6): gerettete Zutaten zuerst, in derselben Reihenfolge wie auf den Karten (`RescueOrder`).
            // Lauf 20: als Kacheln zu zweit (`LazyVGrid`), bei großer Schrift eine je Reihe.
            let uses: [String] = RescueOrder.uses(idea.uses, urgent: Pantry.urgentNames(pantry), language: saved.recipeLanguage)
            // Lauf 23 (AF4): Reihen statt `LazyVGrid`, damit beide Kacheln einer Reihe gleich hoch sind (vorher Reis 115,
            // Spinat 95 pt): jede Reihe nimmt die Höhe ihrer höchsten Kachel (`fixedSize` + `maxHeight: .infinity`).
            let useCells: [RecipeTiles.Cell] = uses.map { name in RecipeTiles.Cell.use(name) }
            let otherCells: [RecipeTiles.Cell] = idea.missing.map { name in
                toBuy.contains(name) ? RecipeTiles.Cell.missing(name) : RecipeTiles.Cell.staple(name)
            }
            let cells: [RecipeTiles.Cell] = useCells + otherCells
            let columns: Int = RecipeTiles.columnCount(dynamicTypeSize)
            VStack(alignment: .leading, spacing: RecipeTiles.spacing) {
                ForEach(Array(RecipeTiles.rows(cells, columns: columns).enumerated()), id: \.offset) { _, row in
                    HStack(alignment: .top, spacing: RecipeTiles.spacing) {
                        ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                            tileCell(cell, recipe: idea.title)
                        }
                        if row.count < columns {
                            Color.clear
                                .frame(maxWidth: .infinity, maxHeight: 0)
                                .accessibilityHidden(true)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
            if toBuy.count > 1 && !toBuy.allSatisfy({ isOnList($0) }) {
                Button { addMissing(toBuy, recipe: idea.title) } label: {
                    Label(T("recipe.addToList"), systemImage: "cart.badge.plus")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.missing)
                .buttonStyle(KitchenTextButtonStyle(tight: false))
            }
            // Nichts stillschweigend voraussetzen (Soll F2).
            // Lauf 23 (AF4): „geschätzt“ einmal als Fußnote („Tage geschätzt“) statt in jeder Kachel („Heute ·“ / „geschätzt“
            // brach mit dem Punkt am Zeilenende um); nur, wenn mindestens eine Kachel einen Tag zeigt.
            VStack(alignment: .leading, spacing: 2) {
                if uses.contains(where: { pantryItem(for: $0) != nil }) {
                    Text(T("recipe.daysEstimated"))
                }
                Text(T("recipe.basics"))
            }
            .font(.caption)
            .foregroundStyle(Kitchen.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
        }
    }

    /// Lauf 23 (AF4): eine Kachel des Rasters (Zutat da, fehlt oder Grundvorrat).
    @ViewBuilder
    private func tileCell(_ cell: RecipeTiles.Cell, recipe: String) -> some View {
        switch cell {
        case .use(let name): useRow(name)
        case .missing(let name): missingRow(name, recipe: recipe)
        case .staple(let name): stapleRow(name)
        }
    }

    private func picture(_ name: String, ground: Color) -> some View {
        FoodPicture(name: name, category: Pantry.guessCategory(name, language: saved.recipeLanguage), size: 30)
            .frame(width: RecipeTiles.tilePicture, height: RecipeTiles.tilePicture)
            .background(ground, in: RoundedRectangle(cornerRadius: Kitchen.pictureRadius, style: .continuous))
    }

    /// Lauf 20: eine Kachel (weiße Karte, Bildfeld 38, Name 16 halbfett bis zwei Zeilen, Zeile darunter).
    private func tile<Sub: View>(_ name: String, nameColor: Color, ground: Color, @ViewBuilder sub: () -> Sub) -> some View {
        HStack(alignment: .center, spacing: 10) {
            picture(name, ground: ground)
            VStack(alignment: .leading, spacing: 2) {
                // Lauf 25 (AJ7): erst einzeilig in 16 pt, sonst einzeilig eine Stufe kleiner (15 pt), erst dann zwei
                // Zeilen. „Reis (gekocht)“ brach in Lauf 24 als einzige Kachel zweizeilig um (Grundlinien ungleich).
                ViewThatFits(in: .horizontal) {
                    Text(name)
                        .font(.callout.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize()
                    Text(name)
                        .font(RecipeTiles.nameFallbackFont)
                        .lineLimit(1)
                        .fixedSize()
                    Text(name)
                        .font(.callout.weight(.semibold))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(nameColor)
                sub()
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        // Lauf 23 (AF4): `maxHeight: .infinity` füllt die Reihe (gleich hoch wie die Nachbar-Kachel).
        .frame(maxWidth: .infinity, minHeight: RecipeTiles.minHeight, maxHeight: .infinity, alignment: .leading)
        .kitchenCard()
    }

    /// Zutat, die da ist: „heute · 1 Schale“, „morgen · ½ Packung“, „später · 4“; der Tag in seiner Farbe der Zeitleiste.
    /// Lauf 16 (F1): Abgelaufenes rot „drüber“ wie im Kühlschrank, nie „heute verbrauchen“ (`RecipeTiles.day`).
    /// Lauf 21 (AC4, AC14): zwei Zeilen statt einer verkleinerten („morgen · 1/2 Pa…“): oben die Gruppe der Zeitleiste
    /// mit Schätzung („Heute · geschätzt“), darunter die Menge, wie man sie liest („½ Packung“, „4 Stück“).
    /// Lauf 24 (AI5): ohne Vorratsmenge. „4 Stück“ bei den Eiern war der Vorrat, nicht der Bedarf für 2 Portionen; das
    /// Rezept liefert keine Mengen (`RecipeIdea.uses` sind Namen). Die Kachel nennt den Namen und den Tag, sonst nichts.
    private func useRow(_ use: String) -> some View {
        let item: PantryItem? = pantryItem(for: use)
        let days: Int? = item.map { $0.daysLeft() }
        let day: (text: String, kind: TimelineKind)? = RecipeTiles.day(daysLeft: days)
        return tile(use, nameColor: Kitchen.ink, ground: Kitchen.pictureGround) {
            if let day {
                Text(day.text)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(day.kind.color)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Zutat, die fehlt: Name und „fehlt noch“ in Blau, Kachel antippen setzt sie auf die Einkaufsliste.
    private func missingRow(_ name: String, recipe: String) -> some View {
        Button {
            if !isOnList(name) { addMissing([name], recipe: recipe) }
        } label: {
            tile(name, nameColor: Kitchen.missing, ground: Kitchen.missingFill) {
                // Lauf 21 (AC5): bis zwei Zeilen statt verkleinert.
                if isOnList(name) {
                    Label(T("recipe.onListShort"), systemImage: "checkmark")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Kitchen.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Label(T("recipe.toList"), systemImage: "plus")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Kitchen.missing)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isOnList(name))
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("recipe.missingNow"))
    }

    /// Grundvorrat („Das habe ich immer da“): kommt nicht auf die Liste.
    private func stapleRow(_ name: String) -> some View {
        tile(T("recipe.staple", name), nameColor: Kitchen.secondary, ground: Kitchen.pictureGround) {
            EmptyView()
        }
    }

    /// Lauf 20 „Zeitleiste“ (E-3): „ABLAUF“ als Minuten-Leiste: links die Minute (15 fett, nur wenn sie sich ändert),
    /// Punkt auf einer Linie, rechts der Schritt. Ohne Zeitangaben in den Schritten stehen Nummern da (`RecipeMinutes`).
    /// Lauf 25 (AJ5): Zeitmarken für alle Schritte oder keine (`RecipeMinutes.labels(_:total:)`); ohne Minuten die
    /// Nummern in schmaler Spalte (`RecipeMinutes.columnWidth`).
    private func stepsPreview(_ idea: RecipeIdea) -> some View {
        let labels: [String] = RecipeMinutes.labels(idea.steps, total: idea.minutes)
        let column: CGFloat = RecipeMinutes.columnWidth(idea.steps, total: idea.minutes)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("recipe.flow").uppercased())
                .font(.footnote.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(Kitchen.secondary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(T("recipe.steps", idea.steps.count))
                .padding(.bottom, 12)
            ForEach(Array(idea.steps.enumerated()), id: \.offset) { index, step in
                let minute: String = index < labels.count ? labels[index] : ""
                let spokenMinute: String = column > RecipeSteps.numberWidth ? minute : ""
                let spoken: String = [T("recipe.stepTitle", index + 1), spokenMinute, step].filter { !$0.isEmpty }.joined(separator: ", ")
                HStack(alignment: .top, spacing: 0) {
                    Text(minute)
                        .font(.subheadline.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(Kitchen.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(width: column, alignment: .leading)
                    Color.clear.frame(width: RecipeMinutes.lane, height: 1)
                    Text(step)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Kitchen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.bottom, index == idea.steps.count - 1 ? 0 : RecipeTiles.stepGap)
                .overlay(alignment: .topLeading) {
                    StepLane(isFirst: index == 0, isLast: index == idea.steps.count - 1)
                        .frame(width: RecipeMinutes.lane)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.leading, column)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken)
            }
        }
    }

    private func roadmap(_ idea: RecipeIdea) -> [RoadmapStep] {
        let done = saved.cookedAt != nil
        return idea.steps.enumerated().map { index, step in
            let state: RoadmapStep.Status = done || index < currentStep ? .done : index == currentStep ? .current : .upcoming
            let isLast = index == idea.steps.count - 1
            let minutes = state == .current ? Pantry.timerMinutes(in: step) : nil
            return RoadmapStep(
                id: "s\(index)",
                title: T("recipe.stepTitle", index + 1),
                detail: step,
                state: state,
                actionTitle: state == .current ? (isLast ? T("recipe.finish") : T("recipe.next")) : nil,
                action: state == .current ? { advance(isLast: isLast) } : nil,
                secondaryTitle: minutes.map { T("recipe.timer", $0) },
                secondaryAction: minutes.map { m in { startTimer(minutes: m) } }
            )
        }
    }

    /// Lauf 24 (AI3): „Jetzt kochen“ als letzte Zeile des Inhalts (vorher `bottomBar` fest unten im Dock). Nur vor dem
    /// Kochen; danach führt der Fahrplan.
    /// Lauf 25 (AJ6): wieder fest unten (`safeAreaInset`), über dem Knopf der Verlauf `KitchenBottomFade` (28 pt), unter
    /// ihm deckender Grund bis zum Rand; der Knopf endet `RecipeTiles.barBottom` über dem Home-Balken.
    private func cookBar(_ idea: RecipeIdea) -> some View {
        // Lauf 10 (K4) → Lauf 12 (M5): Die Zeile „5 Schritte · 15 Min.“ über dem Knopf ist weg; Lauf 17 (S4): nur
        // „Jetzt kochen“.
        Button {
            Haptics.tap()
            withAnimation(.spring) { cooking = true }
        } label: {
            Text(RecipeSteps.buttonTitle(idea))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .buttonStyle(KitchenPrimaryButtonStyle())
        .padding(.horizontal, Kitchen.edge)
        .padding(.top, RecipeTiles.barFade)
        .padding(.bottom, RecipeTiles.barBottom)
        .background { KitchenBottomFade(height: RecipeTiles.barFade) }
    }

    @ViewBuilder
    private var timerBanner: some View {
        if let timerEnd {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let left = max(0, Int(timerEnd.timeIntervalSince(timeline.date)))
                HStack(spacing: 12) {
                    // Lauf 7 (Rest): fertig nicht in Rot (Rot heißt nur „heute verbrauchen“), sondern Espresso mit Glocke.
                    Image(systemName: left == 0 ? "bell.fill" : "timer")
                        .font(.title3)
                        .foregroundStyle(TimerLook.tint(secondsLeft: left))
                    Text(left == 0 ? T("recipe.timer.done") : String(format: "%d:%02d", left / 60, left % 60))
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(Kitchen.ink)
                    Spacer()
                    Button(T("recipe.timer.stop")) { stopTimer() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Kitchen.ink)
                        .buttonStyle(KitchenTextButtonStyle())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Kitchen.surface, in: Capsule())
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                .padding(.horizontal, 20)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func startTimer(minutes: Int) {
        Haptics.tap()
        let end = Date.now.addingTimeInterval(Double(minutes) * 60)
        withAnimation(.spring) { timerEnd = end }
        // Vor dem Warten lesen: Das Rezept kann währenddessen gelöscht werden.
        let title = saved.title
        Task {
            let allowed = await Reminders.requestPermission()
            // Ohne Erlaubnis kein stilles Nichtstun: sagen, dass der Timer nur bei offener App klingelt.
            timerNote = TimerNote.text(notificationsAllowed: allowed)
            // Inzwischen beendet oder neu gestellt? Dann klingelt dieser nicht mehr.
            if allowed, timerEnd == end {
                await Reminders.scheduleOnce(id: CookingTimer.id, at: end, title: title, body: T("recipe.timer.notify", minutes))
            }
        }
    }

    private func stopTimer() {
        Reminders.cancel([CookingTimer.id])
        withAnimation { timerEnd = nil }
    }

    /// Ohne Mitteilungs-Erlaubnis klingelt die Seite selbst (Ton und Vibration), wie es der Hinweis verspricht.
    private func ringWhenDone() async {
        guard let end = timerEnd, end > .now else { return }
        try? await Task.sleep(for: .seconds(end.timeIntervalSinceNow))
        guard !Task.isCancelled, timerEnd == end else { return }
        let allowed: Bool = await Reminders.isAuthorized()
        guard CookingTimer.ringsInApp(end: end, now: .now, notificationsAllowed: allowed) else { return }
        AudioServicesPlayAlertSound(1005)
    }

    /// Zurück auf der Seite: beim selben Schritt weiterkochen, ein laufender Timer steht wieder oben.
    private func resumeCooking() {
        guard !cooking, saved.cookedAt == nil, let idea = saved.idea,
              let session = CookingSession.load(title: saved.title, savedAt: saved.savedAt) else { return }
        currentStep = CookingSession.validStep(session.step, count: idea.steps.count)
        timerEnd = session.timerEnd
        cooking = true
    }

    /// Schritt und Timer merken, solange gekocht wird; danach vergessen.
    private func rememberCooking() {
        if cooking && saved.cookedAt == nil {
            CookingSession.save(CookingSession(title: saved.title, savedAt: saved.savedAt, step: currentStep,
                                               timerEnd: timerEnd, touchedAt: .now))
        } else {
            CookingSession.clear(title: saved.title, savedAt: saved.savedAt)
        }
    }

    /// Zurück zu Zutaten und Übersicht. Ruhig, damit es niemand statt „Erledigt, weiter“ trifft.
    private var stopCookingButton: some View {
        Button {
            stopTimer()
            withAnimation(.easeInOut(duration: 0.25)) {
                cooking = false
                currentStep = 0
            }
        } label: {
            Label(T("recipe.stopCooking"), systemImage: "xmark")
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Kitchen.secondary)
        .buttonStyle(KitchenTextButtonStyle(tight: false))
    }

    /// Nur, was wirklich fehlt: Der Grundvorrat ist schon herausgefiltert (`Staples.toBuy`).
    private func addMissing(_ names: [String], recipe: String) {
        let existing = Set(((try? context.fetch(FetchDescriptor<ShoppingItem>())) ?? []).filter { !$0.done }.map { Pantry.normalized($0.name) })
        for name in names where !existing.contains(Pantry.normalized(name)) {
            context.insert(ShoppingItem(name: name, fromRecipe: recipe))
        }
        do {
            try context.save()
            Haptics.success()
        } catch {
            context.rollback()
            notSaved = true
        }
    }

    /// Nach dem Kochen: passende Dinge im Vorrat als verbraucht markieren (nur ganze Wörter, `Pantry.usedBy`), in der
    /// Sprache des Rezepts (Lauf 6, Q8: `SavedRecipe.usedPantry`).
    private func markPantryUsed(_ idea: RecipeIdea) -> [PantryItem] {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        let used = Pantry.usedBy(idea, in: open, language: saved.recipeLanguage)
        for item in used { item.usedAt = .now }
        return used
    }

    /// Falsch abgebucht? Dieses eine Ding zurück in den Kühlschrank (`Pantry.putBack`, getestet).
    private func undoUsed(_ item: PantryItem) {
        let rest = Pantry.putBack(item, from: usedNow)
        // Lauf 8 (E12-Rest): „gerettet“ zählt nur, was abgebucht bleibt.
        saved.rescuedCount = rest.count
        do {
            try context.save()
        } catch {
            item.usedAt = .now
            saved.rescuedCount = usedNow.count
            notSaved = true
            return
        }
        withAnimation {
            usedNow = rest
            if let step = rescueStep { rescueStep = RescueStep(before: step.before, added: rest.count, goal: step.goal) }
        }
        Task { await PantryReminder.refresh(context: context) }
    }

    private func advance(isLast: Bool) {
        // Zweimal schnell getippt: Das zweite Mal fand nichts mehr abzubuchen und setzte „gerettet“ auf 0.
        guard saved.cookedAt == nil else { return }
        Haptics.success()
        if let end = timerEnd, end <= .now { stopTimer() }
        if isLast {
            saved.cookedAt = .now
            if let idea = saved.idea { usedNow = markPantryUsed(idea) }
            // Lauf 8 (E12-Rest): „3 gerettet“ = abgebuchte Vorräte, nicht die Zahl der Zutaten.
            saved.rescuedCount = usedNow.count
            do {
                try context.save()
            } catch {
                // Nichts gilt als gekocht, das nicht gesichert ist: zurück auf den letzten Schritt.
                saved.cookedAt = nil
                saved.rescuedCount = nil
                for item in usedNow { item.usedAt = nil }
                usedNow = []
                notSaved = true
                return
            }
            let all: [PantryItem] = (try? context.fetch(FetchDescriptor<PantryItem>())) ?? []
            let now: Int = RescueGoal.monthItems(all).count
            rescueStep = RescueStep(before: now - usedNow.count, added: usedNow.count,
                                    goal: RescueGoal.monthlyGoal(weekly: Achievements.weeklyGoal))
            stopTimer()
            cooking = false
            rememberCooking()
            Achievements.evaluate(context: context, badges: badges)
            Task { await PantryReminder.refresh(context: context) }
        } else {
            withAnimation(.spring) { currentStep += 1 }
        }
    }
}

/// Lauf 15 (P15): Kopf der Zutaten: „Alles da“, wenn nichts fehlt (dasselbe Wort wie auf der Karte), sonst „3 von 4
/// Zutaten da“. Vorher stand „4 von 4 Zutaten da“ neben dem „Alles da“ der Karte doppelt. Getestet.
enum RecipeHave {
    static func text(have: Int, total: Int) -> String {
        have >= total ? T("recipe.allThere") : T("recipe.have", have, total)
    }
}

/// Lauf 16 (F7): eine Rechnung für Rezeptkarte, Vorschlagskarte und Rezeptseite: was wirklich fehlt (ohne Grundvorrat,
/// `Staples.toBuy`), wie viele Zutaten da sind und wie viele das Rezept hat. Vorher nahm die Karte das rohe `missing`
/// („Fehlt: Reis“), die Seite zog den Grundvorrat ab („Alles da“). Getestet.
enum RecipeNeeds {
    struct Count: Equatable {
        let toBuy: [String]
        let have: Int
        let total: Int
    }

    /// `removed`: Zutaten, die das Rezept nutzt, der Nutzer aber abgewählt hat (Vorschlagskarte).
    static func count(uses: [String], missing: [String], removed: Int = 0, staples: [String], language: String) -> Count {
        let toBuy: [String] = Staples.toBuy(missing, staples: staples, language: language)
        let total: Int = uses.count + missing.count
        let have: Int = max(uses.count - removed, 0) + (missing.count - toBuy.count)
        return Count(toBuy: toBuy, have: have, total: total)
    }

    static func count(_ idea: RecipeIdea, removed: Int = 0, staples: [String], language: String) -> Count {
        count(uses: idea.uses, missing: idea.missing, removed: removed, staples: staples, language: language)
    }
}

/// Lauf 16 (F1): Hinweis unter einer Zutat, die da ist, mit denselben Stufen wie der Kühlschrank (`Pantry.urgency`):
/// drüber → „drüber“ (erst ansehen), heute → „heute verbrauchen“, 1–2 Tage → „noch 1 Tag“, sonst nichts. Vorher stand
/// bei Abgelaufenem „heute verbrauchen“ (`days <= 0`), anders als im Kühlschrank und bei `Pantry.urgentNames`. Getestet.
enum RecipeUseNote {
    /// Lauf 17 (S5): `later` für alles mit Zeit („noch ca. 13 Tage“). Vorher stand bei Eiern gar nichts, im Kühlschrank
    /// aber „noch 13 Tage“: Jede Zutat aus dem Vorrat trägt jetzt ihre Tage.
    enum Kind: Equatable { case none, over, today, soon, later }

    static func kind(daysLeft: Int?) -> Kind {
        guard let daysLeft else { return .none }
        switch Pantry.urgency(daysLeft: daysLeft) {
        case .expired: return .over
        case .today: return .today
        case .soon: return .soon
        case .fine: return .later
        }
    }

    static func text(daysLeft: Int?) -> String? {
        guard let daysLeft else { return nil }
        switch kind(daysLeft: daysLeft) {
        case .over: return T("days.over")
        case .today: return T("recipe.useToday")
        // Lauf 19 (X7): 1–2 Tage „bald verbrauchen“ statt grau „noch ca. 1 Tag“: Feta zählt für „Rettet …“ und ist jetzt
        // wie Reis und Spinat markiert.
        case .soon: return T("recipe.useSoon")
        case .later: return FridgeNote.days(daysLeft)
        case .none: return nil
        }
    }

    /// Grau (nicht hervorgehoben): nur, was Zeit hat. Lauf 19 (X7): „bald“ ist hervorgehoben wie „heute“ (vorher grau),
    /// einheitlich für alles, was bald fällig ist und für „Rettet …“ zählt.
    static func isCalm(_ kind: Kind) -> Bool { kind == .later }

    /// Vorrat zu einer Rezept-Zutat: das früheste noch nicht abgelaufene passende Ding, sonst das früheste abgelaufene.
    /// `pantry` ist nach Datum sortiert (wie die Abfrage der Rezeptseite).
    static func item(for use: String, in pantry: [PantryItem], language: String, now: Date = .now,
                     calendar: Calendar = TextLanguage.calendar) -> PantryItem? {
        let matching: [PantryItem] = pantry.filter { $0.isOpen && Pantry.usesItem(use, $0.name, language: language) }
        return matching.first { $0.daysLeft(now: now, calendar: calendar) >= 0 } ?? matching.first
    }
}

/// Lauf 8 (G8): Maße der Schritt-Liste (große Nummern links, getestet).
enum RecipeSteps {
    static let numberWidth: CGFloat = 28

    /// Lauf 10 (K4): Zeile über „Jetzt kochen“: „5 Schritte · 15 Min.“.
    /// (Lauf 12: nicht mehr über dem Knopf angezeigt; bleibt als Kurzform, z. B. für Tests und Vorlesen.)
    static func summary(_ idea: RecipeIdea) -> String {
        T("recipe.steps", idea.steps.count) + " · " + T("recipe.minutes", idea.minutes)
    }

    /// Lauf 12 (M5): Beschriftung der Taste: „Jetzt kochen · 5 Schritte“ (bei einem Schritt nur „Jetzt kochen“).
    /// Lauf 17 (S4): nur noch „Jetzt kochen“; „5 Schritte“ steht schon als Überschrift der Schritt-Karte darüber.
    static func buttonTitle(_ idea: RecipeIdea) -> String {
        T("recipe.start")
    }
}

/// Lauf 20 „Zeitleiste“ (E-3): Maße und Texte der Zutaten-Kacheln auf der Rezeptseite (getestet).
enum RecipeTiles {
    /// Gericht oben links (weiße Kachel). Lauf 23 (AF5): 88 statt 128 pt; der Titel steht darüber in voller Breite.
    static let pictureSize: CGFloat = 88
    /// Lauf 23 (AF5): Abstand zwischen Titel und Bildzeile (und den Zeilen darunter im Kopf).
    static let headerGap: CGFloat = 12
    /// Bildfeld in einer Zutaten-Kachel.
    static let tilePicture: CGFloat = 38
    /// Lauf 25 (AJ7): Innenrand und Abstand Bild–Name in der Kachel; kleinere Ersatzschrift für einzeilige Namen.
    static let tilePadding: CGFloat = 10
    static let tileGap: CGFloat = 10
    static let nameFallbackFont: Font = .subheadline.weight(.semibold)

    /// Lauf 25 (AJ7): im Bild „4-rezept“ (Lauf 24) nachgemessen: Name ab x 81, Kachel bis 201, also rund 110 pt Platz;
    /// „Reis (gekocht)“ brauchte in 16 pt rund 112 (zweizeilig), in 15 pt rund 105 (passt einzeilig).
    static let measuredNameWidth: CGFloat = 110

    /// Lauf 25 (AJ7): Breite für den Namen in einer Kachel bei zwei Kacheln je Reihe.
    static func nameWidth(screenWidth: CGFloat) -> CGFloat {
        let tile: CGFloat = (screenWidth - 2 * Kitchen.edge - spacing) / 2
        return tile - 2 * tilePadding - tilePicture - tileGap
    }
    static let minHeight: CGFloat = 60
    static let spacing: CGFloat = 10

    /// Zwei Kacheln je Reihe, ab den Accessibility-Größen eine.
    static func columnCount(_ size: DynamicTypeSize) -> Int { size.isAccessibilitySize ? 1 : 2 }

    /// Lauf 23 (AF4): Inhalt einer Kachel: Zutat da, fehlt (kann auf die Liste) oder Grundvorrat.
    enum Cell: Equatable {
        case use(String)
        case missing(String)
        case staple(String)
    }

    /// Lauf 23 (AF4): Kacheln in Reihen zu `columns` (die letzte Reihe darf kürzer sein).
    static func rows<Item>(_ items: [Item], columns: Int) -> [[Item]] {
        let size: Int = max(columns, 1)
        return stride(from: 0, to: items.count, by: size).map { start in
            Array(items[start..<min(start + size, items.count)])
        }
    }

    /// Lauf 23 (AF5): „15 Min. · 2 Portionen“ (eine Zeile mit einem Symbol statt zweier Angaben mit eigenem Symbol).
    static func facts(minutes: Int, servings: Int) -> String {
        T("recipe.minutes", minutes) + " · " + T("recipe.servings", servings)
    }

    /// „ZUTATEN · ALLES DA“ (ohne Zusatz nur „ZUTATEN“).
    static func header(_ have: String?) -> String {
        let base: String = T("recipe.ingredients")
        guard let have, !have.isEmpty else { return base.uppercased() }
        return (base + " · " + have).uppercased()
    }

    /// Tag einer Zutat aus dem Vorrat in der Sprache der Zeitleiste: drüber, heute, morgen, in 2 Tagen, später.
    /// Ohne passenden Vorrat `nil`. Dieselben Grenzen wie `TimelineDays.index` und `Pantry.urgency`.
    /// Lauf 21 (AC1, AC14): dieselben Wörter wie die Zeitleiste und mit Schätzung („Heute · geschätzt“,
    /// `TimelineDays.groupNote`), vorher „heute“ ohne Hinweis.
    /// Lauf 23 (AF4): nur der Tag („Heute“, „Morgen“, „In 2 Tagen“, „Später“), farbig wie in der Zeitleiste; „geschätzt“
    /// steht einmal als Fußnote unter den Kacheln (`recipe.daysEstimated`). Abgelaufenes bleibt rot „drüber“.
    static func day(daysLeft: Int?) -> (text: String, kind: TimelineKind)? {
        guard let daysLeft else { return nil }
        let group: (text: String, kind: TimelineKind) = TimelineDays.groupNote(daysLeft: daysLeft, withDays: false)
        if daysLeft < 0 { return group }
        return (text: TimelineDays.groupTitles[TimelineDays.index(daysLeft: daysLeft)], kind: group.kind)
    }

    /// Lauf 21 (AC10): 24 statt 18 pt zwischen den Schritten.
    static let stepGap: CGFloat = 24
    /// Lauf 24 (AI3): „Jetzt kochen“ steht als letzte Zeile im Inhalt: 8 pt mehr Luft über dem Knopf (zum Abstand der
    /// Seite von 20 pt), 24 pt darunter bis zum Ende. Es gibt keinen festen Knopf mehr, unter dem etwas halb stehen kann.
    static let buttonTop: CGFloat = 8
    static let endGap: CGFloat = 24
    /// Lauf 25 (AJ6): fester Knopf unten. Verlauf über dem Knopf (wie über der Menüleiste) und Abstand zum Home-Balken.
    /// Nachgemessen im Bild „4-rezept“ (Lauf 24, 414 × 900 px ≈ 1 pt/px): Knopf begann bei y 885, 15 pt über dem
    /// Bildrand, also fast ganz verdeckt. Jetzt: Unterkante = 896 − 34 (Home-Balken) − 8 = 854, Oberkante 800, ganz sichtbar.
    static let barFade: CGFloat = KitchenBottomFade.fade
    static let barBottom: CGFloat = 8
    static let measuredCutButtonTop: CGFloat = 885
    static let screenHeight: CGFloat = 896
    static let homeIndicator: CGFloat = 34
    static var fixedButtonBottom: CGFloat { screenHeight - homeIndicator - barBottom }
    static var fixedButtonTop: CGFloat { fixedButtonBottom - Kitchen.buttonHeight }
    /// Eine Fußnotenzeile in einer Kachel (Tag oder Menge) mit Abstand.
    static let tileLine: CGFloat = 18
    static let tileLineGap: CGFloat = 2

    /// Lauf 23 (AF4, AF5): Nachrechnung neu, gemessen im Bild „4-rezept“ von Lauf 22 (414 × 900 px für 414 × 896 pt,
    /// ≈ 1 px je pt): Knopf ab 799, Dock-Linie 782; Schritt 3 („6 Min.“) begann schon bei 771 und lag unter der Linie
    /// (die Rechnung von Lauf 21 kannte den zweizeiligen Titel und die zweizeilige kcal-Zeile nicht). Kopf damals 158 pt
    /// (Titelblock neben der Bildkachel: Titel zwei Zeilen, Zeit/Portionen und kcal drei Zeilen, Kapsel), Kacheln 115
    /// (Reis: Name zwei Zeilen, „Heute ·“/„geschätzt“, Menge) und 95 pt (Feta, Eier). Ein Schritt mit zwei Zeilen 44 pt.
    /// Jetzt: Kopf = Titel eine Zeile + 12 + Bildkachel 88 (der Text daneben ist mit 72 pt niedriger), je Kachel eine
    /// Tageszeile weniger, dafür die Fußnote „Tage geschätzt“. Getestet (`testLauf21DesignRecipeStepsEndWhole`,
    /// `testLauf23DesignRecipeHeaderCalm`).
    static let measuredDockLine: CGFloat = 782
    static let measuredThirdStepTop: CGFloat = 771
    static let measuredHeader: CGFloat = 158
    static let measuredTileRows: CGFloat = 115 + 95
    static let stepTwoLines: CGFloat = 44
    static let titleLine: CGFloat = 28
    static let footnoteLine: CGFloat = 18
    static var header: CGFloat { titleLine + headerGap + pictureSize }
    static var tileRows: CGFloat { measuredTileRows - 2 * (tileLine + tileLineGap) }
    static var shift: CGFloat { (header - measuredHeader) + (tileRows - measuredTileRows) + footnoteLine }
    static var thirdStepTop: CGFloat { measuredThirdStepTop + shift }
    static var thirdStepBottom: CGFloat { thirdStepTop + stepTwoLines }
    static var fourthStepTop: CGFloat { thirdStepBottom + stepGap }
}

/// Lauf 20 „Zeitleiste“ (E-3): Minuten-Leiste der Schritte. Start jedes Schritts = Summe der Zeiten davor (aus dem
/// Schritt-Text, `Pantry.timerMinutes`). Die Minute steht nur, wenn sie sich ändert („0 Min.“, „4 Min.“, „6 Min.“, –, –).
/// Nennt kein Schritt eine Zeit, stehen Nummern da („1“, „2“, …), damit nichts erfunden wirkt. Getestet.
enum RecipeMinutes {
    static let column: CGFloat = 64
    static let lane: CGFloat = 24
    static let dot: CGFloat = 9

    static func starts(_ steps: [String]) -> [Int] {
        var out: [Int] = []
        var running: Int = 0
        for step in steps {
            out.append(running)
            running += Pantry.timerMinutes(in: step) ?? 0
        }
        return out
    }

    /// Lauf 25 (AJ5): Zeitmarken nur, wenn JEDER Schritt eine Zeit nennt und (mit `total`) die Summe der Zeiten die
    /// Kopfangabe „15 Min.“ ergibt. Sonst Nummern „1“…„5“ für alle Schritte. Vorher: Marken nur bei 3 von 5 Schritten
    /// („0 Min.“, „4 Min.“, „6 Min.“, –, –) und Summe 6 gegen „15 Min.“ im Kopf (Bild „4-rezept“, Lauf 24).
    static func showsMinutes(_ steps: [String], total: Int? = nil) -> Bool {
        guard !steps.isEmpty else { return false }
        let times: [Int] = steps.compactMap { Pantry.timerMinutes(in: $0) }
        guard times.count == steps.count else { return false }
        guard let total else { return true }
        return times.reduce(0, +) == total
    }

    /// Lauf 25 (AJ5): für jeden Schritt eine Marke: Startminute („0 Min.“, „4 Min.“, …) oder Nummer („1“, „2“, …).
    static func labels(_ steps: [String], total: Int? = nil) -> [String] {
        guard showsMinutes(steps, total: total) else {
            return steps.indices.map { String($0 + 1) }
        }
        return starts(steps).map { T("recipe.minutes", $0) }
    }

    /// Lauf 25 (AJ5): Breite der linken Spalte: 64 pt für „15 Min.“, für Nummern so schmal wie die alten Nummern (28 pt).
    static func columnWidth(_ steps: [String], total: Int? = nil) -> CGFloat {
        showsMinutes(steps, total: total) ? column : RecipeSteps.numberWidth
    }
}

/// Linie und Punkt der Minuten-Leiste (Punkt 9 pt in Tinte, Linie in der Farbe der Zeitleiste).
struct StepLane: View {
    let isFirst: Bool
    let isLast: Bool

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(isFirst ? Color.clear : Kitchen.timeline)
                .frame(width: TimelineLayout.lineWidth, height: 6)
            Circle()
                .fill(Kitchen.ink)
                .frame(width: RecipeMinutes.dot, height: RecipeMinutes.dot)
            Rectangle()
                .fill(isLast ? Color.clear : Kitchen.timeline)
                .frame(width: TimelineLayout.lineWidth)
                .frame(maxHeight: .infinity)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .accessibilityHidden(true)
    }
}

/// Lauf 7 (Rest): Farbe des Kurzzeitweckers. Auch „fertig“ in Espresso: Rot bleibt „heute verbrauchen“ (getestet).
enum TimerLook {
    static func tint(secondsLeft: Int) -> Color {
        Kitchen.ink
    }
}

/// Lauf 7 (E12): Rezepte in zwei Abschnitten, offene zuerst, Gekochtes darunter (getestet). Lauf 8 (G11): gedämpft ist
/// nur noch das Bild der gekochten Karte, nicht die Schrift.
enum SavedRecipeSections {
    static let cookedOpacity: Double = 0.72

    /// Lauf 19 (X13): Kopf des zugeklappten Abschnitts mit der Zahl („Schon gekocht (2)“) statt einer Namenszeile.
    static func cookedTitle(_ count: Int) -> String {
        T("saved.cooked.titleCount", count)
    }

    static func split(_ recipes: [SavedRecipe]) -> (open: [SavedRecipe], cooked: [SavedRecipe]) {
        (recipes.filter { $0.cookedAt == nil }, recipes.filter { $0.cookedAt != nil })
    }
}

/// Lauf 17 (S19): Das gestrichelte Feld „Neue Rezepte“ füllt Leere unter wenigen Karten (Lauf 8, G11), höchstens drei.
enum SavedRecipesLayout {
    static let newCardMaxRecipes: Int = 3

    static func showsNewCard(count: Int) -> Bool { count <= newCardMaxRecipes }
}

/// Lauf 18 (V3): Reihenfolge unter „Rezepte“ an einer Stelle (getestet gegen die Ergebnis-Seite): offene nach Rettung,
/// bei Gleichstand das neuere zuerst; danach die gekochten. Gekochtes ist zu Beginn zugeklappt.
enum SavedRecipeOrder {
    static let cookedOpenByDefault: Bool = false

    static func ordered(_ recipes: [SavedRecipe], rescues: (SavedRecipe) -> Int) -> [SavedRecipe] {
        let open: [SavedRecipe] = recipes.filter { $0.cookedAt == nil }.sorted { a, b in
            let ra: Int = rescues(a)
            let rb: Int = rescues(b)
            return ra != rb ? ra > rb : a.savedAt > b.savedAt
        }
        return open + recipes.filter { $0.cookedAt != nil }
    }
}

// Lauf 21 (Aufräumen): `RecipeFold` (Nachrechnung mit dem großen Bild oben, Lauf 18) entfällt; die Nachrechnung der
// heutigen Seite steht in `RecipeTiles` (Messwerte aus Lauf 20).

/// Alle gespeicherten Rezepte (Design D3, Lauf 5): Überschrift in New York, Karten mit gezeichnetem Gericht, oben das
/// Rezept, das am meisten bald Fälliges verbraucht.
struct SavedRecipesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    /// Lauf 23 (AF11): offene Einträge der Einkaufsliste, damit die Karte „Nudeln auf der Liste“ statt „Fehlt“ sagt.
    @Query(sort: \ShoppingItem.addedAt) private var shopping: [ShoppingItem]
    let onScan: () -> Void
    /// Lauf 25 (AJ15): Profil oben rechts wie auf allen vier Reitern (`ProfileButton`).
    var onOpenProfile: () -> Void = {}
    /// Nur für das Bildschirmfoto „4-rezept“ (`-shotRecipe YES`): das oberste Rezept öffnen, sobald Daten da sind.
    @State private var shotRecipe: SavedRecipe?
    @State private var didShotRecipe = false

    /// Lauf 25 (AJ15): ausdrücklich, damit `RootView` (andere Datei) beide Aktionen übergeben kann.
    init(onScan: @escaping () -> Void, onOpenProfile: @escaping () -> Void = {}) {
        self.onScan = onScan
        self.onOpenProfile = onOpenProfile
    }

    private var urgent: [String] { Pantry.urgentNames(pantry) }

    /// Lauf 22 (AD1): dieselbe Funktion wie Start-Streifen und Rezeptseite.
    private func rescues(_ recipe: SavedRecipe) -> Int {
        Pantry.rescueCount(recipe, pantry: pantry)
    }

    /// Lauf 18 (V4): Gekochtes standardmäßig zugeklappt (eine Zeile „Schon gekocht“ mit Namen und „4 gerettet“), damit
    /// die drei offenen Rezepte aus dem Foto und der ganze Abschnitt in Ruhelage über der Leiste stehen.
    @State private var showCooked = SavedRecipeOrder.cookedOpenByDefault

    /// Offene zuerst (meiste Rettung oben, dann neueste), danach die gekochten.
    private var ordered: [SavedRecipe] {
        SavedRecipeOrder.ordered(recipes, rescues: rescues)
    }

    var body: some View {
        NavigationStack {
            Group {
                if recipes.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        // Lauf 25 (AJ15): auch leer die Kopfzeile mit Profil (gleiche Stelle wie auf allen Reitern).
                        KitchenHeader(title: T("tab.recipes")) { ProfileButton(action: onOpenProfile) }
                            .padding(.horizontal, Kitchen.edge)
                            .padding(.top, 8)
                        EmptyStateView(systemImage: "book", title: T("saved.empty.title"), message: T("saved.empty.body"),
                                       actionTitle: T("scan.title"), action: onScan)
                            .frame(maxHeight: .infinity)
                    }
                } else {
                    // D7: Karten in voller Breite (20 pt Rand), ohne Pfeil der Liste; Löschen über langes Drücken.
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            // Lauf 25 (AJ15): Profil oben rechts in der Zeile über dem Titel, wie auf Start, Einkauf und
                            // Gerettet (vorher nur auf Start und Gerettet).
                            KitchenHeader(title: T("tab.recipes")) { ProfileButton(action: onOpenProfile) }
                            // Lauf 10 (K11): „Beispieldaten“ dezent als Kopfzeile unter dem Titel.
                            SampleDataNote()
                            let profile = RecipeSafety.profile()
                            let parts = SavedRecipeSections.split(ordered)
                            // Lauf 10 (K14): Die erste Karte bekommt eine Überschrift wie „Schon gekocht“ darunter.
                            if !parts.open.isEmpty {
                                sectionTitle(T("saved.open.title"))
                                    .padding(.top, 6)
                            }
                            ForEach(parts.open) { recipe in
                                card(recipe, diet: profile.diet, allergies: profile.allergies)
                            }
                            // Lauf 7 (E12): Gekochtes in einem eigenen, gedimmten Abschnitt „Schon gekocht“.
                            if !parts.cooked.isEmpty {
                                // Lauf 18 (V4): eine Zeile zum Aufklappen statt zweier großer Karten, die in Ruhelage halb
                                // unter der Leiste lagen.
                                cookedToggle(parts.cooked)
                                    .padding(.top, parts.open.isEmpty ? 6 : 12)
                                if showCooked {
                                    // Lauf 8 (G11): Text voll lesbar; nur das Bild ist gedämpft und trägt ein Häkchen (`RecipeCard`).
                                    ForEach(parts.cooked) { recipe in
                                        card(recipe, diet: profile.diet, allergies: profile.allergies)
                                    }
                                }
                            }
                            // Lauf 8 (G11): Feld „Neue Rezepte“ statt leerer Fläche unter wenigen Karten. Lauf 17 (S19):
                            // nur bei wenigen Karten (`SavedRecipesLayout`); bei vier und mehr lief es in Ruhelage halb
                            // unter die Menüleiste, und Platz zu füllen gibt es dann nicht.
                            if SavedRecipesLayout.showsNewCard(count: recipes.count) {
                                newRecipesCard
                                    .padding(.top, 4)
                            }
                        }
                        .padding(.horizontal, Kitchen.edge)
                        .padding(.top, 8)
                        // Lauf 12 (M1): Leiste (safeArea) + Streifen (`kitchenBarEdge`) + `endPadding`.
                        .padding(.bottom, Kitchen.endPadding)
                    }
                    .kitchenBarEdge()
                }
            }
            .undoBar()
            .background(Kitchen.background.ignoresSafeArea())
            .navigationTitle(T("tab.recipes"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $shotRecipe) { recipe in RecipeDetailView(saved: recipe) }
            .onChange(of: recipes.count, initial: true) { _, count in
                guard UserDefaults.standard.bool(forKey: "shotRecipe"), !didShotRecipe, count > 0 else { return }
                didShotRecipe = true
                shotRecipe = ordered.first
            }
        }
    }

    /// Lauf 10 (K14): Abschnitts-Überschrift („Noch offen“ seit Lauf 11, „Schon gekocht“), klein, halbfett, Warmgrau.
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Kitchen.secondary)
            .accessibilityAddTraits(.isHeader)
    }

    /// Lauf 18 (V4): Zeile „Schon gekocht“ mit den Namen, grün „4 gerettet“ und Pfeil; Tippen klappt die Karten auf.
    /// Lauf 19 (X13): statt der abgeschnittenen Namen („Paprika-Kartoffeln und Gem…“) die Zahl im Titel:
    /// „Schon gekocht (2)“. Die Namen stehen nach dem Aufklappen auf den Karten. Weggelassen: Namenszeile.
    private func cookedToggle(_ cooked: [SavedRecipe]) -> some View {
        let rescued: Int = cooked.reduce(0) { $0 + $1.rescuedItems }
        return Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.25)) { showCooked.toggle() }
        } label: {
            HStack(spacing: 10) {
                Text(SavedRecipeSections.cookedTitle(cooked.count))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 6)
                if rescued > 0 {
                    // Lauf 22 (AD10): grüne Kapsel ohne Symbol, der Text reicht.
                    KitchenPill(text: T("recipe.rescuedDone", rescued), kind: .saved)
                        .fixedSize()
                }
                Image(systemName: showCooked ? "chevron.up" : "chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Kitchen.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .kitchenCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isHeader)
        .accessibilityHint(showCooked ? T("saved.cooked.hide") : T("saved.cooked.show"))
    }

    /// Lauf 8 (G11): gestricheltes Feld mit Kamera: ein neues Foto bringt neue Rezepte.
    private var newRecipesCard: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "camera")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(Kitchen.ink)
                    .frame(width: 52, height: 52)
                    .background(Kitchen.neutralFill, in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("saved.new.title")).font(Kitchen.titleCard).foregroundStyle(Kitchen.ink)
                    Text(T("saved.new.sub")).font(.footnote).foregroundStyle(Kitchen.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.secondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous)
                    .strokeBorder(Kitchen.secondary.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
            .contentShape(RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func card(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> some View {
        NavigationLink { RecipeDetailView(saved: recipe) } label: {
            RecipeCard(recipe: recipe, rescues: rescues(recipe),
                       warning: warning(recipe, diet: diet, allergies: allergies),
                       rescued: recipe.rescuedItems,
                       urgent: urgent,
                       onList: shopping.filter { !$0.done }.map(\.name))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) { delete(recipe) } label: {
                Label(T("saved.delete"), systemImage: "trash")
            }
        }
        .accessibilityAction(named: T("saved.delete")) { delete(recipe) }
    }

    /// J11: Passt ein gespeichertes Rezept nicht mehr zu Ernährung oder Allergien, steht es auf der Karte.
    private func warning(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> String? {
        // Lauf 13 (AC1): ein Satz, Allergie-Treffer vor Ernährungs-Konflikt (`RecipeSafety.note`).
        recipe.note(diet: diet, allergies: allergies)
    }

    private func delete(_ recipe: SavedRecipe) {
        let backup = KitchenBackup.Recipe(recipe)
        let context: ModelContext = self.context
        withAnimation(.easeInOut(duration: 0.25)) { context.delete(recipe) }
        guard context.keep() else { return }
        // Zurück mit Foto und altem Zeitpunkt, also an denselben Platz.
        UndoCenter.shared.propose(T("undo.deleted", backup.title)) {
            withAnimation(.easeInOut(duration: 0.25)) { context.insert(backup.model()) }
            return context.keep()
        }
    }
}
