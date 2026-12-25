import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: das persönliche Tisch-Ranking. Erst groß die beste Wahl, dann zwei Alternativen,
/// dann was man lieber lässt. Ein klarer nächster Schritt: "Das nehme ich".
struct MenuResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let analysis: MenuAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn ein Gericht gewählt wurde.
    let onDone: (Bool) -> Void

    /// Bildschirmfoto „alle Gerichte“ (`-shotAllDishes YES`): Liste offen und oben.
    private let showsAllFirst = UserDefaults.standard.bool(forKey: "shotAllDishes")
    @State private var readExpanded = UserDefaults.standard.bool(forKey: "shotAllDishes")
    @State private var visit: Visit?
    @State private var expandedRank = 1
    @State private var waiterDish: TopDish?
    @State private var renaming = false
    @State private var nameDraft = ""
    @State private var appeared = false

    private var profile: DinerProfile { DinerProfile(answers: OnboardingStore.load()) }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    content
                } else {
                    EmptyStateView(systemImage: "menucard", title: T("result.none.title"),
                                   message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(visit?.chosenRank != nil) }
                }
            }
        }
        .onAppear(perform: saveVisit)
        .fullScreenCover(item: $waiterDish) { dish in
            WaiterCardView(dish: dish, language: analysis.restaurant.menuLanguage,
                           allergyQuestion: analysis.allergyQuestion,
                           allergyQuestionTranslation: analysis.allergyQuestionTranslation,
                           allergies: profile.allergies) { waiterDish = nil }
        }
        .alert(T("result.rename.title"), isPresented: $renaming) {
            TextField(T("result.rename.placeholder"), text: $nameDraft)
            Button(T("common.save")) { rename() }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if showsAllFirst { readSection }
                SectionHeader(T("result.best"))
                ForEach(Array(analysis.top.enumerated()), id: \.element.id) { index, dish in
                    if index == 1 { SectionHeader(T("result.alternatives")) }
                    DishCard(
                        dish: dish,
                        currency: analysis.currency,
                        expanded: expandedRank == dish.rank,
                        isChosen: visit?.chosenRank == dish.rank,
                        onExpand: { withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { expandedRank = dish.rank } },
                        onChoose: { choose(dish) },
                        onWaiter: { showWaiter(dish) }
                    )
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 24)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2 + Double(index) * 0.12), value: appeared)
                }
                if !analysis.avoid.isEmpty { avoidSection }
                if !showsAllFirst { readSection }
                notes
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { if visit?.chosenRank != nil { doneBar } }
        .onAppear { appeared = true }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(spacing: 14) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(width: 76, height: 92)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    nameDraft = visit?.restaurantName ?? analysis.restaurant.name
                    renaming = true
                } label: {
                    HStack(spacing: 6) {
                        Text(visit?.displayName ?? (analysis.restaurant.name.isEmpty ? T("place.unknown") : analysis.restaurant.name))
                            .font(theme.heading(.title2))
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(.primary)
                        Image(systemName: "pencil").font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .accessibilityHint(T("result.rename.title"))
                if !analysis.restaurant.cuisine.isEmpty {
                    Text(analysis.restaurant.cuisine).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                FlowLayout(spacing: 6) {
                    InfoPill(profile.goal.title, systemImage: profile.goal.symbol, tint: theme.accent)
                    ForEach(profile.restrictions) { restriction in
                        InfoPill(restriction.title, systemImage: restriction.symbol, tint: .secondary)
                    }
                    ForEach(profile.dislikes, id: \.self) { item in
                        InfoPill(T("result.dislike", item), systemImage: "hand.thumbsdown", tint: .secondary)
                    }
                }
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: Lieber nicht

    private var avoidSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("result.avoid"))
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(analysis.avoid, id: \.self) { item in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "hand.raised.fill")
                                .foregroundStyle(.secondary)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.dish).font(theme.font(.subheadline, weight: .semibold))
                                Text(item.reason).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }

    // MARK: Was gelesen wurde

    /// Zeigt alle gelesenen Gerichte, damit man prüfen kann, ob die Karte richtig erkannt wurde.
    private var readSection: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                DisclosureGroup(isExpanded: $readExpanded) {
                    let groups = analysis.groupedDishes()
                    if groups.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(analysis.dishesRead, id: \.self) { name in
                                Text("• " + name).font(theme.font(.footnote)).frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(.top, 8)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(groups) { entry in
                                VStack(alignment: .leading, spacing: 4) {
                                    Label(entry.group.title, systemImage: groupSymbol(entry.group))
                                        .font(theme.font(.caption, weight: .semibold))
                                        .foregroundStyle(groupTint(entry.group))
                                    ForEach(entry.names, id: \.self) { name in
                                        Text(name)
                                            .font(theme.font(.footnote))
                                            .foregroundStyle(entry.group == .clash ? .secondary : .primary)
                                            .strikethrough(entry.group == .clash, color: .secondary)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                } label: {
                    Label(T("result.read", analysis.dishesRead.count), systemImage: "text.viewfinder")
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                .tint(theme.accent)
                Button(action: onRetake) {
                    Label(T("result.read.wrong"), systemImage: "camera.rotate")
                        .font(theme.font(.footnote, weight: .medium))
                }
                .tint(theme.accent)
            }
        }
    }

    private func groupSymbol(_ group: DishFit.Group) -> String {
        switch group {
        case .top: return "star.fill"
        case .good: return "checkmark.circle.fill"
        case .ok: return "circle"
        case .poor: return "minus.circle"
        case .clash: return "nosign"
        }
    }

    private func groupTint(_ group: DishFit.Group) -> Color {
        switch group {
        case .top, .good: return theme.accent
        case .ok, .poor: return .secondary
        case .clash: return .orange
        }
    }

    // MARK: Hinweise

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !analysis.allergenNote.isEmpty || !profile.restrictions.isEmpty {
                Card {
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            if !analysis.allergenNote.isEmpty { Text(analysis.allergenNote) }
                            Text(T("result.allergen.ask")).foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "exclamationmark.shield.fill").foregroundStyle(.orange)
                    }
                    .font(theme.font(.footnote))
                }
            }
            if !analysis.tip.isEmpty {
                Label(analysis.tip, systemImage: "lightbulb.fill")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
            MedicalDisclaimer(text: T("result.estimate"))
        }
    }

    private var doneBar: some View {
        VStack(spacing: 6) {
            Text(T("result.enjoy")).font(theme.font(.subheadline, weight: .semibold))
            Button(T("result.done")) { onDone(true) }
                .buttonStyle(.primary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    // MARK: Aktionen

    private func saveVisit() {
        guard visit == nil, analysis.isUsable else { return }
        let new = Visit(analysis: analysis, goal: profile.goal, photo: ImagePrep.thumbnailJPEG(image))
        context.insert(new)
        try? context.save()
        visit = new
        Achievements.evaluate(context: context, badges: badges)
    }

    private func choose(_ dish: TopDish) {
        guard let visit else { return }
        visit.choose(dish)
        try? context.save()
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func showWaiter(_ dish: TopDish) {
        waiterDish = dish
        guard let visit else { return }
        visit.usedWaiterCard = true
        if visit.chosenRank == nil { visit.choose(dish) }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func rename() {
        let name = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        visit?.restaurantName = name
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Ein Gericht im Ranking. Aufgeklappt mit Begründung, Bestell-Tipps und Knöpfen.
struct DishCard: View {
    @Environment(\.theme) private var theme
    let dish: TopDish
    let currency: String
    let expanded: Bool
    let isChosen: Bool
    let onExpand: () -> Void
    let onChoose: () -> Void
    let onWaiter: () -> Void

    @State private var showsKcal = false

    var body: some View {
        Card(padding: expanded ? 20 : 14) {
            VStack(alignment: .leading, spacing: 14) {
                titleRow
                if expanded {
                    FitMeter(score: dish.fitScore)
                    Text(dish.why).font(theme.font(.body))
                    if !visibleTags.isEmpty {
                        FlowLayout(spacing: 6) { ForEach(visibleTags, id: \.self) { Chip($0) } }
                    }
                    FlowLayout(spacing: 8) {
                        Button { withAnimation { showsKcal.toggle() } } label: {
                            InfoPill(showsKcal ? MenuInsights.kcalText(dish) : MenuInsights.heavinessText(dish),
                                     systemImage: "flame", tint: .secondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("dish.kcal.hint"))
                        InfoPill(T("protein.\(dish.protein)"), systemImage: "bolt.heart", tint: .secondary)
                    }
                    certaintyRow
                    if !dish.orderTips.isEmpty { tips }
                    if !dish.watchOut.isEmpty { watchOut }
                    buttons
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            if isChosen {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(theme.accent)
                    .background(Circle().fill(Color.cardBackground))
                    .offset(x: 6, y: -6)
                    .accessibilityLabel(T("dish.chosen"))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { if !expanded { onExpand() } }
        .accessibilityAddTraits(expanded ? [] : .isButton)
    }

    private var titleRow: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(dish.rank)")
                .font(.system(expanded ? .title2 : .headline, design: theme.fontDesign, weight: .bold))
                .foregroundStyle(dish.rank == 1 ? theme.onAccent : theme.accent)
                .frame(width: expanded ? 44 : 32, height: expanded ? 44 : 32)
                .background(Circle().fill(dish.rank == 1 ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.12))))
                .accessibilityLabel(T("dish.rank", dish.rank))
            VStack(alignment: .leading, spacing: 3) {
                Text(dish.dish)
                    .font(expanded ? theme.heading(.title3) : theme.font(.headline, weight: .semibold))
                    .multilineTextAlignment(.leading)
                if dish.showsOriginal {
                    Text(dish.originalName).font(theme.font(.footnote)).italic().foregroundStyle(.secondary)
                }
                if !expanded {
                    Text(MenuInsights.fitWord(dish.fitScore))
                        .font(theme.font(.caption, weight: .medium))
                        .foregroundStyle(theme.accent)
                }
            }
            Spacer(minLength: 4)
            if let price = MenuInsights.priceText(dish.price, currency: currency) {
                Text(price).font(theme.font(.subheadline, weight: .semibold)).monospacedDigit()
            }
            if !expanded {
                Image(systemName: "chevron.down").font(.footnote).foregroundStyle(.secondary).padding(.top, 2)
            }
        }
    }

    /// Wie sicher die Einschätzung ist, mit kurzem Grund (z. B. "Soße unbekannt").
    /// Schlagworte ohne Doppelungen zu den Pillen darunter (Schwere, Eiweiß).
    private var visibleTags: [String] {
        let pills = [T("protein.\(dish.protein)"), MenuInsights.heavinessText(dish)].map { $0.lowercased() }
        let weightWords = ["leicht", "light", "schwer", "heavy", "deftig", "hearty"]
        return dish.tags.filter { tag in
            let lower = tag.lowercased()
            return !pills.contains { $0 == lower || $0.contains(lower) || lower.contains($0) }
                && !weightWords.contains { lower.contains($0) }
        }
    }

    private var certaintyRow: some View {
        let level = ["high", "medium", "low"].contains(dish.certainty) ? dish.certainty : "medium"
        return Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("certainty.\(level)")).font(theme.font(.footnote, weight: .semibold))
                if !dish.certaintyReason.isEmpty {
                    Text(dish.certaintyReason).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        } icon: {
            Image(systemName: level == "high" ? "checkmark.seal" : level == "medium" ? "questionmark.circle" : "exclamationmark.circle")
                .foregroundStyle(level == "low" ? Color.orange : theme.accent)
        }
        .accessibilityElement(children: .combine)
    }

    private var tips: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("dish.tips")).font(theme.font(.subheadline, weight: .semibold))
            ForEach(dish.orderTips, id: \.self) { tip in
                Label(tip, systemImage: "checkmark")
                    .font(theme.font(.subheadline))
                    .labelStyle(TipLabelStyle(tint: theme.accent))
            }
        }
    }

    private var watchOut: some View {
        Label {
            Text(T("dish.watch", dish.watchOut.joined(separator: ", ")))
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
        }
        .font(theme.font(.footnote))
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button(action: onChoose) {
                Label(isChosen ? T("dish.chosen") : T("dish.choose"), systemImage: isChosen ? "checkmark" : "hand.point.up.left.fill")
            }
            .buttonStyle(.primary)
            .disabled(isChosen)
            if !dish.orderPhrase.isEmpty {
                Button(action: onWaiter) { Label(T("dish.waiter"), systemImage: "text.bubble.fill") }
                    .buttonStyle(.secondary)
            }
        }
    }
}

/// Passung als Wort mit vier Stufen. Bewusst ohne Zahl: eine Zahl von 0 bis 100 täuscht eine Genauigkeit vor,
/// die eine Zeile auf der Speisekarte nicht hergibt.
struct FitMeter: View {
    @Environment(\.theme) private var theme
    let score: Int

    var body: some View {
        let level = MenuInsights.fitLevel(score)
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(MenuInsights.fitWord(score))
                    .font(theme.heading(.title3))
                    .foregroundStyle(theme.accent)
                Spacer()
                Text(T("dish.fit.label")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            HStack(spacing: 4) {
                ForEach(0..<4, id: \.self) { index in
                    Capsule()
                        .fill(index < level ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.18)))
                        .frame(height: 8)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("dish.fit.a11y", MenuInsights.fitWord(score)))
    }
}

struct TipLabelStyle: LabelStyle {
    let tint: Color
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            configuration.icon.foregroundStyle(tint).font(.footnote.weight(.bold))
            configuration.title
        }
    }
}
