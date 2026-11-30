import SwiftUI
import SwiftData
import PhotoCore

/// Erste Karte auf „Heute“: eine Ess-Entscheidung statt eines zweiten Foto-Knopfs (Prüfung 30.11.).
/// Oben in einer Zeile, was noch fehlt (gerundet, mit „etwa“; als Spanne, solange Schätzungen drin sind), darunter genau eine kleine Idee
/// aus der festen Liste. „Andere Idee“ blättert weiter und trägt nichts ein, „Als gegessen eintragen“ trägt sie ein.
/// Ist das Ziel erreicht oder wahrscheinlich erreicht, drängt die Karte nicht zu mehr Essen.
/// Schutz geht vor Tageskarte (G-14): In einem Schutzfall gibt es weder Rest-kcal noch Idee noch „Als gegessen eintragen“,
/// nur eine ruhige Karte mit Hinweis und Hilfe. Eintragen geht weiter über Foto, Suche und Text.
struct TodayNextStepCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core

    /// Mahlzeiten des gezeigten Tages.
    let meals: [Meal]
    let kcalTarget: Double
    let proteinTarget: Double
    let appetite: String?
    let streak: Int
    let onScan: () -> Void
    /// Schutzfall aus dem Plan; `.none` zeigt die normale Karte.
    var protection: Protection = .none

    /// „Das esse ich nicht“ aus dem Profil: nie als Idee vorschlagen (G-A19).
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    @State private var ideaIndex = 0
    @State private var showHelp = false
    @State private var booked: BookedEntry?

    var body: some View {
        let totals = meals.totals
        let span = meals.kcalSpan
        let state = NextStepState.make(total: totals.kcal, low: span.low, high: span.high, target: kcalTarget)
        VStack(alignment: .leading, spacing: 8) {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    if protection.isActive {
                        protectedContent
                    } else {
                        switch state {
                        case .open:
                            openContent(totals: totals, span: span)
                        case .likely:
                            doneContent(icon: "checkmark.seal", title: T("nextcard.likely"), detail: T("nextcard.likely.d"))
                        case .reached:
                            doneContent(icon: "checkmark.seal.fill", title: T("nextcard.reached"), detail: T("nextcard.reached.d"))
                        }
                    }
                }
            }
            if let booked {
                UndoBanner(text: T("nextcard.booked", booked.name)) {
                    booked.undo(in: context)
                    Haptics.tap()
                    withAnimation(.snappy) { self.booked = nil }
                }
            }
            statusRow
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView() }
        }
        .task(id: booked?.token) {
            guard booked != nil else { return }
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            withAnimation(.snappy) { booked = nil }
        }
    }

    // MARK: Noch offen

    @ViewBuilder
    private func openContent(totals: Nutrients, span: (low: Double, high: Double)) -> some View {
        // Eine Zeile statt Zahl plus Spanne darunter (Prüfung 30.11.): gerundet, nie genauer als die Schätzung.
        heading(icon: "fork.knife", title: remainingTitle(totals: totals, span: span))
        let ideas = FillUpFood.ranked(remainingKcal: kcalTarget - totals.kcal,
                                      remainingProtein: proteinTarget - totals.protein,
                                      appetite: appetite,
                                      excluding: FoodExclusion.decode(exclusionsRaw))
        if let food = NextStepState.idea(ideas, index: ideaIndex) {
            Divider()
            Text(T("nextcard.idea")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Image(systemName: food.drinkable ? "cup.and.saucer.fill" : "fork.knife")
                    .font(.headline)
                    .foregroundStyle(theme.accent)
                    .frame(width: 40, height: 40)
                    .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(food.name).font(theme.font(.headline, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("+\(food.kcal.whole) kcal · +\(food.protein.whole) g \(T("macro.proteinShort"))")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            if appetite == "hard", food.drinkable {
                Text(T("nextcard.drinkHint")).font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                eat(food)
            } label: {
                Label(T("nextcard.eat"), systemImage: "checkmark")
            }
            .buttonStyle(.primary)
            HStack(spacing: 8) {
                if ideas.count > 1 {
                    Button {
                        withAnimation(.snappy) { ideaIndex += 1 }
                        Haptics.tick()
                    } label: {
                        Label(T("nextcard.other"), systemImage: "arrow.triangle.2.circlepath")
                            .frame(minHeight: 44)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accent)
                }
                Spacer(minLength: 8)
                photoLink
            }
            SourceNote(.calculated, source: T("fill.source"))
        } else {
            photoLink
        }
    }

    private func remainingTitle(totals: Nutrients, span: (low: Double, high: Double)) -> String {
        switch NextStepState.remaining(target: kcalTarget, total: totals.kcal, low: span.low, high: span.high,
                                       hasEstimates: meals.hasEstimates) {
        case .about(let kcal): return T("nextcard.remaining.approx", kcal.whole)
        case .range(let low, let high): return T("nextcard.remaining.range", low.whole, high.whole)
        }
    }

    // MARK: Schutzfall

    /// Ruhige Karte ohne Zahlen bis zum Ziel und ohne Essens-Idee; Hinweis wie beim Start und der Weg zur Hilfe.
    @ViewBuilder
    private var protectedContent: some View {
        heading(icon: "heart", title: T("protect.today.title"))
        Text(T("protect.today.d")).font(.subheadline).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        ForEach(protection.safetyTexts, id: \.self) { text in
            Text(text).font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        HStack(spacing: 8) {
            Button(T("safety.help")) { showHelp = true }
                .buttonStyle(.bordered)
                .tint(theme.accent)
            Spacer(minLength: 8)
            photoLink
        }
    }

    // MARK: Ziel erreicht oder wahrscheinlich erreicht

    @ViewBuilder
    private func doneContent(icon: String, title: String, detail: String) -> some View {
        heading(icon: icon, title: title)
        Text(detail).font(.subheadline).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func heading(icon: String, title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(theme.onAccent)
                .frame(width: 44, height: 44)
                .background(theme.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("nextcard.label")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                Text(title).font(theme.font(.headline, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Kleiner Zweitweg zum Foto; der starke Foto-Einstieg ist der Knopf in der Menüleiste.
    private var photoLink: some View {
        Button(action: onScan) {
            Label(T("nextcard.photo"), systemImage: "camera")
                .frame(minHeight: 44)
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }

    /// Serie und Gratis-Fotos: weiter da, aber leise unter der Karte statt in der ersten Zeile.
    @ViewBuilder
    private var statusRow: some View {
        let showsFree = !core.purchases.hasAccess
        if streak > 0 || showsFree {
            HStack(spacing: 16) {
                if streak > 0 {
                    Label(streak == 1 ? T("nextcard.streak.one") : T("nextcard.streak", streak), systemImage: "flame")
                }
                if showsFree {
                    Label(T("nextcard.free", core.gate.freeScansLeft), systemImage: "camera")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
        }
    }

    private func eat(_ food: FillUpFood) {
        let meal = Meal(name: food.name, kcal: food.kcal, protein: food.protein, origin: .list)
        context.insert(meal)
        try? context.save()
        Haptics.success()
        let entry = BookedEntry(meal)
        withAnimation(.snappy) {
            ideaIndex = 0
            booked = entry
        }
    }
}

/// Kleine Leiste nach einem Eintrag mit einem Tipp: „Shake eingetragen · Rückgängig“. Verschwindet nach einigen Sekunden.
struct UndoBanner: View {
    @Environment(\.theme) private var theme
    let text: String
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent)
                .accessibilityHidden(true)
            Text(text).font(.footnote.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button(action: onUndo) {
                Text(T("nextcard.undo")).font(.footnote.weight(.bold))
                    .frame(minHeight: 44)
            }
            .foregroundStyle(theme.accent)
        }
        .padding(.horizontal, 14)
        .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
