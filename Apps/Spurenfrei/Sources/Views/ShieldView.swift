import SwiftUI
import SwiftData
import PhotoCore

/// Start „Prüfen“: was ich meide, kompakt auf Weiß, darunter die letzten Prüfungen und der Knopf zur Kamera.
struct ShieldView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    private let household = HouseholdState()
    let onScan: () -> Void
    let onOpen: (Check) -> Void
    let onShowShelf: () -> Void

    @State private var showsCard = false
    @State private var choosing = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let profile = household.profile
        NavigationStack {
            Group {
                if isLarge {
                    Page {
                        top(profile)
                        // Größte Schrift: beide Wege gleich darunter, danach die Liste.
                        VStack(spacing: 10) {
                            if profile.isEmpty { chooseButton }
                            scanButton(profile)
                            if !profile.isEmpty { Button(T("home.card")) { showCard() }.buttonStyle(.quiet) }
                            freeLine
                        }
                        .padding(.horizontal, sideMargin)
                        recent(profile)
                    }
                } else {
                    Page {
                        top(profile)
                        recent(profile)
                    } actions: {
                        freeLine
                        scanButton(profile)
                        if profile.isEmpty { chooseButton }
                    }
                }
            }
            .pageBar(onBerry: profile.isEmpty)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { PersonMenu(household: household, onBerry: profile.isEmpty) }.withoutCapsule()
            }
        }
        .sheet(isPresented: $choosing) { PersonEditorSheet(personID: household.person.id) }
        .fullScreenCover(isPresented: $showsCard) {
            FullCardView(profile: profile, name: household.person.isMe ? nil : household.person.name) { showsCard = false }
        }
    }

    private func showCard() {
        showsCard = true
        Achievements.noteCardShown(context: context, badges: badges)
    }

    // MARK: Eigenes Profil

    /// Solange nichts ausgewählt ist, trägt die Fläche den leeren Stand. Sobald eigene Wörter da sind, stehen sie auf Weiß.
    @ViewBuilder
    private func top(_ profile: AllergyProfile) -> some View {
        if profile.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                avoidTitle
                Big(T("home.profile.empty"), 34)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.top, 8)
            .padding(.bottom, 20)
            .berryPlane()
            CrumbleEdge(recipe: .short(seed: 5))
        } else {
            own(profile)
        }
    }

    /// Leicht und in einem Satz auf Weiß: Das ist mein Suchauftrag, keine Warnung. Beere gibt es hier nur bei Treffern.
    private func own(_ profile: AllergyProfile) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if isLarge {
                Text(profile.severity.title).font(.body)
                Text(T("home.avoid")).font(.body.weight(.semibold)).accessibilityAddTraits(.isHeader)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        avoidHead(profile).fixedSize()
                        Spacer(minLength: 0)
                        cardPill
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        cardPill
                        avoidHead(profile)
                    }
                }
            }
            AvoidWords(words: profile.words)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, sideMargin)
        .padding(.top, 8)
        .padding(.bottom, isLarge ? 20 : 4)
    }

    /// Überschrift und Stärke, zusammen so hoch wie der Knopf daneben und immer am Seitenrand.
    private func avoidHead(_ profile: AllergyProfile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            avoidTitle
            Text(profile.severity.title).font(.subheadline).foregroundStyle(Palette.soft)
        }
    }

    private var avoidTitle: some View {
        Text(T("home.avoid")).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
    }

    private var cardPill: some View {
        Button { showCard() } label: {
            Label(T("home.card"), systemImage: "doc.text").lineLimit(1).fixedSize()
        }
        .buttonStyle(PillButtonStyle(onBerry: false))
    }

    // MARK: Knopf

    /// Fotografieren ist der Hauptknopf, sobald etwas ausgewählt ist. Vorher führt „Zutaten auswählen“.
    @ViewBuilder
    private func scanButton(_ profile: AllergyProfile) -> some View {
        let button = Button(action: onScan) {
            Label(isLarge ? T("home.scan.short") : (checks.isEmpty ? T("home.first") : T("home.scan")), systemImage: "camera")
        }
        .accessibilityLabel(T("home.scan"))
        if profile.isEmpty { button.buttonStyle(.quiet) } else { button.buttonStyle(.ink) }
    }

    private var chooseButton: some View {
        Button(T("home.choose")) { choosing = true }.buttonStyle(.ink)
    }

    /// Wie viele Gratis-Prüfungen übrig sind, klein beim Knopf.
    @ViewBuilder
    private var freeLine: some View {
        if !core.purchases.hasAccess && core.gate.paidScansLeft == 0 {
            let left = core.gate.freeScansLeft
            Text(left == 0 ? T("home.free.none") : (left == 1 ? T("home.free.one") : T("home.free", left)))
                .font(.footnote)
                .foregroundStyle(Palette.soft)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Zuletzt

    @ViewBuilder
    private func recent(_ profile: AllergyProfile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if profile.isEmpty {
                Text(T("report.noProfile")).font(.body).fixedSize(horizontal: false, vertical: true).padding(.bottom, checks.isEmpty ? 0 : 24)
            }
            if checks.isEmpty && profile.isEmpty {
                EmptyView()
            } else if checks.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("home.empty.title")).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
                    Text(T("home.empty.body")).font(.body).foregroundStyle(Palette.soft)
                }
                .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("home.last")).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader).padding(.bottom, 4)
                let items = checks.prefix(2).compactMap { ShelfItem($0, profile: profile) }
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    if index > 0 { HairLine() }
                    Button { onOpen(item.check) } label: {
                        HStack(spacing: 12) {
                            if !isLarge, let sign = ProductSign(page: item.page, verdict: item.verdict) { ProductSignView(sign: sign) }
                            RowLabel(item.check.displayName) { CheckSummaryText(item: item) }
                        }
                    }
                    .buttonStyle(.plain)
                }
                let due = ShelfInsights.dueForRecheck(checks)
                if !due.isEmpty {
                    HairLine()
                    Button(action: onShowShelf) {
                        RowLabel(ShelfInsights.recheckTitle(due.map(\.displayName))) {
                            Text(due.count == 1 ? T("home.recheck.sub.one") : T("home.recheck.sub"))
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            if household.profile.severity == .severe && !household.profile.isEmpty { emergency.padding(.top, 24) }
        }
        .padding(.horizontal, sideMargin)
        .padding(.top, 20)
    }

    private var emergency: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("home.emergency.title")).font(.body.weight(.semibold))
            Text(T("home.emergency.body")).font(.subheadline).foregroundStyle(Palette.soft)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// „Enthält Haselnüsse, Kiwi, dazu Spuren“: die Treffer in Beere, der Rest ruhig.
struct CheckSummaryText: View {
    let item: ShelfItem

    var body: some View {
        if item.verdict.contains.isEmpty || item.page == .noProfile {
            Text(item.page == .nothingFound ? T("shelf.none") : item.summary)
        } else {
            sentence
        }
    }

    private var sentence: Text {
        var text = Text(T("report.contains") + " ")
        for (index, word) in item.containedWords.enumerated() {
            if index > 0 { text = text + Text(verbatim: ", ") }
            text = text + Text(word).fontWeight(.semibold).foregroundStyle(Palette.berryText)
        }
        return item.verdict.traces.isEmpty ? text : text + Text(T("shelf.andTraces"))
    }
}
