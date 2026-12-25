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

    @State private var showsCard = false
    @State private var choosing = false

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
                        plane(profile)
                        CrumbleEdge(recipe: .short(seed: 5))
                        recent(profile)
                    } actions: {
                        freeLine
                        scanButton(profile)
                        if profile.isEmpty { chooseButton }
                    }
                }
            }
            .pageBar(onBerry: true)
            .toolbar { ToolbarItem(placement: .topBarLeading) { PersonMenu(household: household, onBerry: true) }.withoutCapsule() }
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
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        avoidTitle
                        Spacer(minLength: 0)
                        severity(profile)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        avoidTitle
                        severity(profile)
                    }
                }
            }
            if profile.isEmpty {
                Big(T("home.profile.empty"), 34)
            } else if isLarge {
                AvoidWords(words: profile.words)
            } else {
                wordsWithCard(profile.words)
            }
        }
        .padding(.horizontal, sideMargin)
        .padding(.top, 8)
        .padding(.bottom, 20)
        .berryPlane()
    }

    private var avoidTitle: some View {
        Text(T("home.avoid")).font(.title2.weight(.semibold)).lineLimit(1).fixedSize().accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func severity(_ profile: AllergyProfile) -> some View {
        if !profile.isEmpty { Text(profile.severity.title).font(.subheadline).lineLimit(1).fixedSize() }
    }

    /// Die Pille steht neben dem letzten Wort, wenn beide wirklich nebeneinander passen, sonst darunter.
    private func wordsWithCard(_ words: [String]) -> some View {
        let size = AvoidWords.size(for: words.count)
        return VStack(alignment: .leading, spacing: 0) {
            if words.count > 1 { AvoidWords(words: Array(words.dropLast()), size: size) }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 12) {
                    Big(words.last ?? "", size).fixedSize()
                    Spacer(minLength: 0)
                    cardPill
                }
                VStack(alignment: .leading, spacing: 14) {
                    Big(words.last ?? "", size)
                    cardPill
                }
            }
        }
    }

    private var cardPill: some View {
        Button { showCard() } label: {
            Label(T("home.card"), systemImage: "doc.text").lineLimit(1).fixedSize()
        }
        .buttonStyle(PillButtonStyle(onBerry: true))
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
