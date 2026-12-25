import SwiftUI
import SwiftData
import PhotoCore

/// Entdecken: Verse nach Thema, Suche und Gebetsliste.
struct DiscoverView: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.discoverPath) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("tab.discover")).font(AppFont.pageTitle).foregroundStyle(Palette.ink)
                    .titleSize()
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 24).padding(.top, 8)
                Picker(T("tab.discover"), selection: $nav.discoverSection) {
                    Text(T("discover.topics")).tag(0)
                    Text(T("discover.search")).tag(1)
                    Text(T("discover.prayers")).tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 24)
                switch nav.discoverSection {
                case 1:
                    SearchContent { ref in nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse) }
                case 2:
                    PrayerList()
                default:
                    TopicList()
                }
            }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: VerseTopic.self) { TopicDetail(topic: $0) }
        }
        .onAppear {
            // Bildschirmfotos: `-seedDemo YES -showDiscover YES` öffnet die Suche.
            if ShotArgs.once("showDiscover") { nav.discoverSection = 1 }
        }
    }
}

/// Themen mit ausgewählten Versen (eigene Auswahl, nur Stellenangaben; Text aus der gemeinfreien Übersetzung).
struct VerseTopic: Identifiable, Hashable {
    let id: String
    let refs: [VerseRef]
    var title: String { T("vtopic.\(id)") }

    static func r(_ b: String, _ c: Int, _ v: Int) -> VerseRef { VerseRef(book: b, chapter: c, verse: v) }

    static let all: [VerseTopic] = [
        VerseTopic(id: "comfort", refs: [r("PSA", 23, 4), r("MAT", 11, 28), r("2CO", 1, 3), r("PSA", 34, 18), r("REV", 21, 4), r("ISA", 66, 13)]),
        VerseTopic(id: "fear", refs: [r("ISA", 41, 10), r("JOS", 1, 9), r("PSA", 27, 1), r("2TI", 1, 7), r("1JN", 4, 18), r("PSA", 56, 3)]),
        VerseTopic(id: "hope", refs: [r("ROM", 15, 13), r("JER", 29, 11), r("LAM", 3, 26), r("ISA", 40, 31), r("HEB", 11, 1), r("ROM", 5, 5)]),
        VerseTopic(id: "peace", refs: [r("JHN", 14, 27), r("PHP", 4, 7), r("ISA", 26, 3), r("PSA", 4, 8), r("MAT", 5, 9), r("COL", 3, 15)]),
        VerseTopic(id: "thanks", refs: [r("PSA", 103, 2), r("1TH", 5, 18), r("PSA", 118, 24), r("COL", 3, 17), r("PSA", 136, 1), r("EPH", 5, 20)]),
        VerseTopic(id: "love", refs: [r("JHN", 3, 16), r("1CO", 13, 4), r("1CO", 13, 13), r("ROM", 8, 38), r("1JN", 4, 8), r("JHN", 15, 13)]),
        VerseTopic(id: "forgive", refs: [r("PSA", 103, 12), r("1JN", 1, 9), r("COL", 3, 13), r("ISA", 1, 18), r("EPH", 4, 32), r("MIC", 7, 18)]),
        VerseTopic(id: "trust", refs: [r("PRO", 3, 5), r("PSA", 37, 5), r("PSA", 46, 1), r("ISA", 43, 2), r("1PE", 5, 7), r("MAT", 6, 26)])
    ]
}

struct TopicList: View {
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(VerseTopic.all) { topic in
                    NavigationLink(value: topic) { row(topic) }
                        .buttonStyle(.plain)
                    .hairlineBelow()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
    }

    /// Der erste Vers des Themas in der Leseschrift, darüber leise der Name.
    private func row(_ topic: VerseTopic) -> some View {
        let text = topic.refs.first.flatMap { Bible.text(translation)?.text($0) }.map(Bible.quote) ?? ""
        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(topic.title).font(.headline).foregroundStyle(Palette.ink)
                Text(text)
                    .font(AppFont.scripture(17))
                    .foregroundStyle(Palette.muted)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

struct TopicDetail: View {
    let topic: VerseTopic
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(topic.refs, id: \.self) { ref in
                    Button { nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(Bible.quote(Bible.text(translation)?.text(ref) ?? ""))
                                .font(AppFont.scripture(20)).foregroundStyle(Palette.ink)
                                .lineSpacing(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(ref.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                        }
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .hairlineBelow()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .paperBackground()
        .navigationTitle(topic.title)
    }
}

/// Gebetsliste: eigene Anliegen, „erhört“ abhaken (mit Abo; ansehen und das erste Anliegen gratis).
struct PrayerList: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Prayer.created, order: .reverse) private var prayers: [Prayer]
    @State private var draft = ""
    @State private var showPlus = false
    @FocusState private var focused: Bool

    var body: some View {
        List {
            Section {
                AdaptiveStack(spacing: 8) {
                    TextField(T("prayer.placeholder"), text: $draft,
                              prompt: Text(T("prayer.placeholder")).foregroundStyle(Palette.hint), axis: .vertical)
                        .focused($focused)
                    Button(T("prayer.add")) { add() }
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .fontWeight(.semibold)
                }
                .frame(minHeight: 44)
                .listRowBackground(Palette.card)
            } footer: {
                Text(T("prayer.private"))
            }
            let openOnes = prayers.filter { $0.answeredAt == nil }
            let answered = prayers.filter { $0.answeredAt != nil }
            if !openOnes.isEmpty {
                Section(T("prayer.open")) {
                    ForEach(openOnes) { p in row(p) }
                        .onDelete { idx in remove(idx, from: openOnes) }
                }
            }
            if !answered.isEmpty {
                Section(T("prayer.answered")) {
                    ForEach(answered) { p in row(p) }
                        .onDelete { idx in remove(idx, from: answered) }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .contentMargins(.top, 8, for: .scrollContent)
        .listSectionSpacing(.compact)
        .plusPage($showPlus)
    }

    private func remove(_ offsets: IndexSet, from list: [Prayer]) {
        for i in offsets { context.delete(list[i]) }
        try? context.save()
    }

    private func row(_ p: Prayer) -> some View {
        Button {
            p.answeredAt = p.answeredAt == nil ? .now : nil
            try? context.save()
            Haptics.tick()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: p.answeredAt == nil ? "circle" : "checkmark.circle.fill")
                    .foregroundStyle(p.answeredAt == nil ? Palette.muted : Palette.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(p.text).foregroundStyle(Palette.ink)
                    Text(p.answeredAt.map { T("prayer.answeredOn", $0.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale))) }
                         ?? T("prayer.since", p.created.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale))))
                        .font(.footnote).foregroundStyle(Palette.muted)
                }
            }
        }
        .accessibilityHint(T("prayer.hint"))
    }

    private func add() {
        if !core.purchases.hasAccess && prayers.count >= FreeLimits.prayers {
            showPlus = true
            return
        }
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        context.insert(Prayer(text: text))
        try? context.save()
        draft = ""
        focused = false
    }
}
