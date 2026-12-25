import SwiftUI
import SwiftData
import PhotoCore

/// Start „Prüfen“: was ich meide, groß auf der Fläche, darunter die letzten Prüfungen und der Knopf zur Kamera.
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
    let onShowProfile: () -> Void

    @State private var showsCard = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let profile = household.profile
        NavigationStack {
            Group {
                if isLarge {
                    Page {
                        plane(profile)
                        CrumbleEdge(recipe: .short(seed: 5))
                        // Größte Schrift: beide Wege gleich unter der Fläche, danach die Liste.
                        VStack(spacing: 10) {
                            mainButton(profile)
                            if !profile.isEmpty { Button(T("home.card")) { showCard() }.buttonStyle(.quiet) }
                            freeLine
                        }
                        .padding(.horizontal, sideMargin)
                        recent(profile)
                    }
                } else {
                    Page {
                        plane(profile)
                        CrumbleEdge(recipe: .short(seed: 5))
                        recent(profile)
                    } actions: {
                        freeLine
                        mainButton(profile)
                    }
                }
            }
            .pageBar(onBerry: true)
            .toolbar { ToolbarItem(placement: .topBarLeading) { PersonMenu(household: household, onBerry: true) }.withoutCapsule() }
        }
        .fullScreenCover(isPresented: $showsCard) {
            FullCardView(profile: profile, name: household.person.isMe ? nil : household.person.name) { showsCard = false }
        }
    }

    private func showCard() {
        showsCard = true
        Achievements.noteCardShown(context: context, badges: badges)
    }

    // MARK: Fläche

    private func plane(_ profile: AllergyProfile) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if isLarge {
                VStack(alignment: .leading, spacing: 0) {
                    Text(profile.severity.title).font(.body)
                    Text(T("home.avoid")).font(.body.weight(.semibold))
                }
                .fixedSize(horizontal: false, vertical: true)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(T("home.avoid")).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    if !profile.isEmpty { Text(profile.severity.title).font(.subheadline) }
                }
            }
            if profile.isEmpty {
                Big(T("home.profile.empty"), 34)
                Button(T("home.choose"), action: onShowProfile).buttonStyle(PillButtonStyle(onBerry: true)).padding(.top, 14)
            } else {
                // Die Pille steht neben dem letzten Wort, bei langem Wort darunter.
                let beside = (profile.words.last?.count ?? 0) <= 8
                ZStack(alignment: .bottomTrailing) {
                    AvoidWords(words: profile.words).frame(maxWidth: .infinity, alignment: .leading)
                    if !isLarge && beside { cardPill }
                }
                if !isLarge && !beside { cardPill.padding(.top, 14) }
            }
        }
        .padding(.horizontal, sideMargin)
        .padding(.top, 8)
        .padding(.bottom, 20)
        .berryPlane()
    }

    private var cardPill: some View {
        Button { showCard() } label: {
            Label(T("home.card"), systemImage: "doc.text").lineLimit(1).fixedSize()
        }
        .buttonStyle(PillButtonStyle(onBerry: true))
    }

    // MARK: Knopf

    private func mainButton(_ profile: AllergyProfile) -> some View {
        Button(action: onScan) {
            Label(isLarge ? T("home.scan.short") : (checks.isEmpty ? T("home.first") : T("home.scan")), systemImage: "camera")
        }
        .buttonStyle(.ink)
        .accessibilityLabel(T("home.scan"))
    }

    /// Wie viele Gratis-Prüfungen übrig sind, klein beim Knopf.
    @ViewBuilder
    private var freeLine: some View {
        if !core.purchases.hasAccess && core.gate.paidScansLeft == 0 {
            let left = core.gate.freeScansLeft
            Text(left == 0 ? T("home.free.none") : (left == 1 ? T("home.free.one") : T("home.free", left)))
                .font(.footnote)
                .foregroundStyle(Palette.soft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
    }

    // MARK: Zuletzt

    @ViewBuilder
    private func recent(_ profile: AllergyProfile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if checks.isEmpty {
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
                        RowLabel(item.check.displayName) { CheckSummaryText(item: item) }
                    }
                    .buttonStyle(.plain)
                }
                let due = ShelfInsights.dueForRecheck(checks).count
                if due > 0 {
                    HairLine()
                    Button(action: onShowShelf) {
                        RowLabel(due == 1 ? T("home.recheck.title.one") : T("home.recheck.title", due)) { Text(T("home.recheck.sub")) }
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
