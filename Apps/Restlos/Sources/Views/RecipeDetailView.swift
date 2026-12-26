import SwiftUI
import SwiftData
import PhotoCore

/// Ein Rezept: Übersicht, dann ein Schritt je Seite, am Ende „Restlos gegessen“.
struct RecipeDetailView: View {
    private enum Phase { case overview, cooking, eaten }

    /// Eine Zutat nach dem Kochen, zum Richtigstellen.
    private struct Rest: Identifiable {
        let item: PantryItem
        /// Menge vor dem Kochen.
        let before: String
        /// Ausgerechnete Restmenge, falls die Angaben das hergeben.
        let left: String?
        var isGone: Bool
        var id: PersistentIdentifier { item.persistentModelID }
    }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy) private var pantry: [PantryItem]
    let saved: SavedRecipe
    /// Nach „Fertig“; ohne Angabe schließt sich nur diese Seite.
    var onFinished: (() -> Void)?

    @State private var phase: Phase = .overview
    @State private var step = 0
    @State private var timerEnd: Date?
    @State private var addedToList = false
    @State private var confirmDelete = false
    @State private var rests: [Rest] = []
    /// Was heute weg muss und hier gekocht wird: kippt über die Kante ins Rot. Den Fortschritt sagt „Schritt 4 von 5“.
    @State private var rettet: Faellig?
    @ScaledMetric(relativeTo: .largeTitle) private var stepSize: CGFloat = 42
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 38
    @ScaledMetric(relativeTo: .title2) private var dueSize: CGFloat = 30
    @ScaledMetric(relativeTo: .title2) private var dueSizeLarge: CGFloat = 27

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if let idea = saved.idea {
                switch phase {
                case .overview: overview(idea)
                case .cooking: cooking(idea)
                case .eaten: eaten(idea)
                }
            } else {
                VStack(alignment: .leading) { closeButton; Spacer() }.frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .seite()
        .onChange(of: phase) { _, new in UIApplication.shared.isIdleTimerDisabled = new == .cooking }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onAppear(perform: openForScreenshots)
    }

    private var closeButton: some View {
        RunderKnopf(symbol: "xmark", label: T("common.close")) { dismiss() }
            .padding(.leading, Kante.rand)
            .padding(.top, 8)
    }

    // MARK: Übersicht

    private func overview(_ idea: RecipeIdea) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    closeButton
                    Spacer()
                    RunderKnopf(symbol: "trash", label: T("recipe.delete")) { confirmDelete = true }
                        .padding(.trailing, Kante.rand)
                        .padding(.top, 8)
                }
                let platz = Kante.breite - 2 * Kante.rand
                let size = Kante.passend(idea.title, titleSize, platz: platz)
                Text(idea.title)
                    .font(.system(size: size, weight: .semibold)).tracking(-0.025 * size)
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 24)
                    .padding(.bottom, 4)
                    .accessibilityAddTraits(.isHeader)
                if let datei = Beispielbild.datei(idea) {
                    GerichtFoto(datei: datei, hoehe: isLarge ? 200 : 280).padding(.top, 10)
                }
                Brett(dicke: 12, farbe: Kante.tinte)
                VStack(alignment: .leading, spacing: 8) {
                    Text(facts(idea)).foregroundStyle(Kante.grau)
                    if let cooked = saved.cookedAt {
                        Text(T("recipe.cookedOn", cooked.formatted(.dateTime.day().month(.wide)))).foregroundStyle(Kante.grau)
                    }
                    warnings(idea)
                }
                .padding(.horizontal, Kante.rand)
                .padding(.top, 14)

                heading(T("recipe.youHave"))
                ForEach(RecipeOrder.usesByDays(idea, pantry.map(\.faellig)), id: \.index) { use in useRow(idea, use) }
                Text(T("recipe.basics")).font(.subheadline).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand).padding(.top, 12)
                if !idea.missing.isEmpty { missing(idea) }

                heading(idea.steps.count == 1 ? T("recipe.steps.one") : T("recipe.steps", idea.steps.count))
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(idea.steps.enumerated()), id: \.offset) { index, text in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("\(index + 1)").fontWeight(.semibold).monospacedDigit().foregroundStyle(Kante.grau)
                            Text(Kante.gebunden(text))
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, Kante.rand)
                .padding(.top, 12)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 44)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !idea.steps.isEmpty {
                Button(step == 0 ? T("recipe.begin") : T("recipe.resume", step + 1)) { startCooking(idea) }
                    .buttonStyle(KantenKnopf())
                    .padding(.horizontal, Kante.rand)
                    .padding(.vertical, 12)
                    .background(Kante.grund)
                    .weicherRand(true, hoehe: 44)
            }
        }
        .confirmationDialog(T("recipe.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("recipe.delete"), role: .destructive) {
                // Erst schließen, dann löschen: Die Seite zeigt das Rezept noch, während sie verschwindet.
                let recipe = saved, context = self.context
                dismiss()
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    context.delete(recipe)
                    try? context.save()
                }
            }
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(.title3.weight(.semibold)).padding(.horizontal, Kante.rand).padding(.top, 30).accessibilityAddTraits(.isHeader)
    }

    /// „20 Min, 2 Portionen, einfach, ca. 360 bis 540 kcal je Portion“.
    private func facts(_ idea: RecipeIdea) -> String {
        let level: String
        switch idea.difficulty {
        case "easy": level = T("recipe.easy")
        case "hard": level = T("recipe.hard")
        default: level = T("recipe.medium")
        }
        let servings = idea.servings == 1 ? T("recipe.servings.one") : T("recipe.servings", idea.servings)
        return [T("recipe.minutes", idea.minutes), servings, level, idea.kcalText].joined(separator: ", ")
    }

    /// Allergie, Ernährung und verdorbenes Fleisch stehen immer vor den Zutaten.
    @ViewBuilder
    private func warnings(_ idea: RecipeIdea) -> some View {
        let answers = OnboardingStore.load()
        let hits = AllergyCheck.hits(in: idea, allergies: answers.list("allergies").filter { $0 != "none" })
        let conflicts = DietCheck.conflicts(in: idea, diet: answers["diet"])
        let expired = RecipeChoice.expired(idea, items: pantry)
        if !hits.isEmpty { Warnung(text: T("recipe.allergyWarn", hits.map { T("q.allergies.\($0)") }.joined(separator: ", "))) }
        if !conflicts.isEmpty { Warnung(text: T("recipe.dietWarn", conflicts.joined(separator: ", "))) }
        if !expired.isEmpty { Warnung(text: T("recipe.expiredMeat", expired.map(\.name).joined(separator: ", "))) }
    }

    private func useRow(_ idea: RecipeIdea, _ use: RecipeOrder.Use) -> some View {
        // Wie im Kühlschrank: Hervorgehoben ist nur, was heute weg muss.
        FachZeile(name: use.name, rechts: use.days.map(Tage.kurz) ?? "", menge: idea.amount(ofUse: use.index) ?? "",
                  rot: (use.days ?? 99) <= 0)
            .accessibilityElement(children: .combine)
    }

    private func missing(_ idea: RecipeIdea) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            heading(T("recipe.toBuy"))
            ForEach(idea.missing, id: \.self) { name in
                HohlWort(name: name, groesse: 28).padding(.horizontal, Kante.rand).padding(.top, 14).padding(.bottom, 6)
                Brett(dicke: 1)
            }
            Button { addMissing(idea) } label: {
                Label(T(addedToList ? "recipe.onList" : "recipe.addToList"), systemImage: addedToList ? "checkmark" : "bag")
            }
            .buttonStyle(KantenKnopf(hell: true))
            .disabled(addedToList)
            .padding(.horizontal, Kante.rand)
            .padding(.top, 16)
        }
    }

    private func addMissing(_ idea: RecipeIdea) {
        let existing = Set(((try? context.fetch(FetchDescriptor<ShoppingItem>())) ?? []).filter { !$0.done }.map { Pantry.normalized($0.name) })
        for name in idea.missing where !existing.contains(Pantry.normalized(name)) {
            context.insert(ShoppingItem(name: name, fromRecipe: idea.title))
        }
        try? context.save()
        Haptics.success()
        withAnimation { addedToList = true }
    }

    // MARK: Kochen

    private func startCooking(_ idea: RecipeIdea) {
        Haptics.tap()
        rettet = RecipeOrder.used(idea, pantry.map(\.faellig)).first { $0.days <= 0 }
        step = min(step, max(idea.steps.count - 1, 0))
        withAnimation(.easeInOut(duration: 0.25)) { phase = .cooking }
    }

    private func cooking(_ idea: RecipeIdea) -> some View {
        let text = idea.steps.indices.contains(step) ? Kante.gebunden(idea.steps[step]) : ""
        let isLast = step >= idea.steps.count - 1
        let platz = Kante.breite - 2 * Kante.rand
        // Ein langer Schritt bleibt auch in größter Schrift möglichst ganz im Bild.
        let size = Kante.passend(text, min(stepSize, isLarge && text.count > 45 ? 44 : 72), platz: platz)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    RunderKnopf(symbol: "xmark", label: T("recipe.pause")) { withAnimation { phase = .overview } }
                    Text(T("recipe.stepOf", step + 1, idea.steps.count)).foregroundStyle(Kante.grau)
                }
                .padding(.top, 8)
                cookingEdge(idea)
                    .padding(.horizontal, -Kante.rand)
                    .padding(.top, isLarge ? 12 : 20)
                Text(text)
                    .font(.system(size: size, weight: .semibold))
                    .tracking(-0.025 * size)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isLarge ? 16 : 30)
                    .id(step)
                    .transition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                if !isLarge { timer(Pantry.timerMinutes(in: text)).padding(.top, 24) }
                if !isLast {
                    Text(T("recipe.after")).foregroundStyle(Kante.grau).padding(.top, 36)
                    Text(Kante.gebunden(idea.steps[step + 1])).font(.title3).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
                }
                if step == 0 {
                    Text(T("recipe.screenOn")).font(.subheadline).foregroundStyle(Kante.grau)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 36)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Kante.rand)
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 8) {
                // Größte Schrift: Der Zeitgeber steht fest über den Knöpfen und ist so immer ganz zu sehen.
                if isLarge { timer(Pantry.timerMinutes(in: text)) }
                stepButtons(idea, isLast: isLast)
            }
            .padding(.horizontal, Kante.rand)
            .padding(.vertical, 12)
            .background(Kante.grund)
            .weicherRand(isLarge)
        }
    }

    /// Fälliges kippt ins Rot, darunter „heute“. Ist nichts fällig, zeigt das schwarze Brett den Fortschritt.
    @ViewBuilder
    private func cookingEdge(_ idea: RecipeIdea) -> some View {
        if let rettet {
            Group {
                if isLarge {
                    dueStraight(rettet)
                } else {
                    KippFach(name: rettet.name, groesse: dueSize, kante: Kante.rotBreite(gross: false), imRot: Tage.kurz(rettet.days))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(rettet.name), \(Tage.lang(rettet.days))")
        } else {
            FortschrittsBrett(fertig: step, alle: idea.steps.count)
        }
    }

    /// Größte Schrift: Das Wort steht gerade im Seitenrand, „heute“ im Rot darunter.
    private func dueStraight(_ due: Faellig) -> some View {
        let size = Kante.passend(due.name, dueSizeLarge, platz: Kante.breite - 2 * Kante.rand)
        return VStack(alignment: .leading, spacing: 0) {
            Text(due.name)
                .font(.system(size: size, weight: .semibold)).tracking(-0.025 * size)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Kante.rand)
                .padding(.bottom, 8)
            Text(Tage.kurz(due.days)).font(.title3.weight(.semibold)).foregroundStyle(Color.white)
                .padding(.horizontal, 12).padding(.vertical, 4).background(Kante.rot)
                .padding(.leading, Kante.rand).padding(.bottom, 16)
            Brett()
        }
    }

    @ViewBuilder
    private func stepButtons(_ idea: RecipeIdea, isLast: Bool) -> some View {
        let back = Button(T("recipe.back")) { withAnimation(.easeInOut(duration: 0.3)) { step -= 1 } }.buttonStyle(KantenKnopf(hell: true))
        let next = Button(T(isLast ? "recipe.finish" : "recipe.next")) { advance(idea, isLast: isLast) }.buttonStyle(KantenKnopf())
        if step == 0 {
            next
        } else if isLarge {
            // Nebeneinander, damit vom Schritt darüber genug zu sehen ist.
            HStack(spacing: 10) {
                Button { withAnimation(.easeInOut(duration: 0.3)) { step -= 1 } } label: { Image(systemName: "chevron.left") }
                    .buttonStyle(KantenKnopf(hell: true))
                    .frame(width: 84)
                    .accessibilityLabel(T("recipe.back"))
                next
            }
        } else {
            HStack(spacing: 10) { back.frame(width: 104); next }
        }
    }

    @ViewBuilder
    private func timer(_ minutes: Int?) -> some View {
        if let timerEnd {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let left = max(0, Int(timerEnd.timeIntervalSince(timeline.date).rounded(.up)))
                Button(action: stopTimer) {
                    Label(left == 0 ? T("recipe.timer.done") : T("recipe.timer.running", String(format: "%d:%02d", left / 60, left % 60)),
                          systemImage: left == 0 ? "bell" : "timer")
                        .monospacedDigit()
                }
                .buttonStyle(KantenKnopf(hell: true))
                .accessibilityHint(T("recipe.timer.stop"))
            }
            .frame(maxWidth: isLarge ? .infinity : 236)
        } else if let minutes {
            Button { startTimer(minutes: minutes) } label: { Label(T("recipe.timer", minutes), systemImage: "timer") }
                .buttonStyle(KantenKnopf(hell: true))
                .frame(maxWidth: isLarge ? .infinity : 196)
        }
    }

    private func startTimer(minutes: Int) {
        Haptics.tap()
        let end = Date.now.addingTimeInterval(Double(minutes) * 60)
        let title = saved.title
        timerEnd = end
        Task { @MainActor in
            guard await Reminders.requestPermission(), timerEnd == end else { return }
            await Reminders.scheduleOnce(id: "restlos.timer", at: end, title: title, body: minutes == 1 ? T("recipe.timer.notify.one") : T("recipe.timer.notify", minutes))
        }
    }

    private func stopTimer() {
        Reminders.cancel(["restlos.timer"])
        timerEnd = nil
    }

    private func advance(_ idea: RecipeIdea, isLast: Bool) {
        Haptics.success()
        if let end = timerEnd, end <= .now { stopTimer() }
        if isLast { finish(idea) } else { withAnimation(.easeInOut(duration: 0.35)) { step += 1 } }
    }

    // MARK: Gegessen

    /// Nur was wirklich leer ist, gilt als gegessen. Bleibt laut Menge etwas übrig, bleibt die Zutat im Kühlschrank.
    private func finish(_ idea: RecipeIdea) {
        stopTimer()
        if saved.cookedAt == nil {
            saved.cookedAt = .now
        } else {
            // Noch einmal gekocht: zählt als eigenes Gericht.
            let again = SavedRecipe(idea: idea, photo: nil)
            again.cookedAt = .now
            context.insert(again)
        }
        rests = pantry.compactMap { item -> Rest? in
            guard let index = idea.uses.firstIndex(where: { Pantry.matches($0, item.name) }) else { return nil }
            switch Leftover.after(have: item.amount, used: idea.amount(ofUse: index)) {
            case .gone: return Rest(item: item, before: item.amount, left: nil, isGone: true)
            case .rest(let amount): return Rest(item: item, before: item.amount, left: amount, isGone: false)
            case .some: return Rest(item: item, before: item.amount, left: nil, isGone: false)
            }
        }
        for rest in rests { apply(rest) }
        PantryActions.save(context)
        Achievements.evaluate(context: context, badges: badges)
        withAnimation(.easeInOut(duration: 0.3)) { phase = .eaten }
    }

    private func apply(_ rest: Rest) {
        rest.item.usedAt = rest.isGone ? .now : nil
        rest.item.amount = rest.isGone ? rest.before : (rest.left ?? rest.before)
    }

    private func toggle(_ rest: Rest) {
        guard let index = rests.firstIndex(where: { $0.id == rest.id }) else { return }
        Haptics.tick()
        rests[index].isGone.toggle()
        apply(rests[index])
        PantryActions.save(context)
    }

    private func eaten(_ idea: RecipeIdea) -> some View {
        let size = Kante.passend(T("eaten.title"), 74, platz: Kante.breite - 2 * Kante.rand)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(idea.title).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand).padding(.top, 32)
                Text(T("eaten.title"))
                    .font(.system(size: size, weight: .semibold)).tracking(-0.04 * size).lineSpacing(-0.1 * size)
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 6)
                    .accessibilityAddTraits(.isHeader)
                Brett(dicke: 12, farbe: Kante.tinte)
                if !rests.isEmpty {
                    Text(T("eaten.question")).font(.title3).padding(.horizontal, Kante.rand).padding(.top, 24).padding(.bottom, 10)
                    ForEach(rests) { rest in restRow(rest) }
                }
                if let next = pantry.first(where: { !$0.isUnsafe() }) {
                    // Muss auch das Nächste noch heute weg, steht „heute“ daneben im Rot.
                    let days = next.daysLeft()
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("eaten.next")).font(.subheadline).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand)
                        if days <= 0 {
                            FachZeile(name: next.name, rechts: Tage.kurz(days), haupt: 22, rot: true)
                        } else {
                            // Ohne Linie: gehört nicht zur Liste zum Antippen darüber.
                            HStack(alignment: .firstTextBaseline) {
                                Text(next.name).font(.title2.weight(.semibold))
                                Spacer(minLength: 12)
                                Text(Tage.lang(days)).foregroundStyle(Kante.grau)
                            }
                            .padding(.horizontal, Kante.rand)
                            .padding(.top, 2)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .padding(.top, 36)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("common.done")) { if let onFinished { onFinished() } else { dismiss() } }
                .buttonStyle(KantenKnopf())
                .padding(.horizontal, Kante.rand)
                .padding(.vertical, 12)
                .background(Kante.grund)
        }
    }

    /// Der Haken beantwortet die Frage darüber: angehakt = davon ist noch etwas da.
    private func restRow(_ rest: Rest) -> some View {
        let state = rest.isGone ? T("eaten.gone") : rest.left.map { T("eaten.left", $0) } ?? T("eaten.some")
        return Button { toggle(rest) } label: {
            FachZeile(name: rest.item.name, rechts: state, haken: !rest.isGone, betont: !rest.isGone)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(rest.item.name), \(state)")
        .accessibilityHint(T("eaten.hint"))
        .accessibilityAddTraits(rest.isGone ? .isButton : [.isButton, .isSelected])
    }

    // MARK: Bildschirmfotos

    /// Nur für Bildschirmfotos: `-openRecipe cook -shotStep 4` oder `-openRecipe eaten`.
    private func openForScreenshots() {
        #if DEBUG
        guard phase == .overview, let wanted = UserDefaults.standard.string(forKey: "openRecipe"), let idea = saved.idea else { return }
        if wanted == "cook" {
            step = max(UserDefaults.standard.integer(forKey: "shotStep") - 1, 0)
            startCooking(idea)
        } else if wanted == "eaten" {
            finish(idea)
        }
        #endif
    }
}
