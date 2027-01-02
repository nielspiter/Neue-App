import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Entdecken: ein großer Vers zum Thema des Tages über dem Buchbild dieses Themas (Buchseiten als Landschaft), darunter die weiteren
/// Themen, jedes mit einem Ausschnitt seines Fotos und einem ganzen kurzen Vers. Die Suche steht oben rechts.
struct DiscoverView: View {
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Environment(\.dynamicTypeSize) private var typeSize

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    /// Sehr große Schrift: Zwei verbundene Schlusswörter passen nicht in eine Zeile und ließen das Wort davor allein stehen.
    private func joined(_ text: String) -> String {
        typeSize.isAccessibilitySize ? text : AppRecipe.keepLastWordsTogether(text)
    }

    var body: some View {
        @Bindable var nav = nav
        let today = VerseTopic.all[DailyTopic.index(for: nav.today)]
        NavigationStack(path: $nav.discoverPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabTitle(title: T("tab.discover")) {
                        RoundButton(symbol: "magnifyingglass", label: T("search.title")) { nav.discoverPath = [.search] }
                            .padding(.trailing, -8)
                    }
                    stage(today).padding(.top, 4)
                    topicList(without: today).padding(.top, 2)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .statusBarCover()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DiscoverRoute.self) { route in
                switch route {
                case .search:
                    SearchPage()
                case .topic(let id):
                    if let topic = VerseTopic.all.first(where: { $0.id == id }) { TopicDetail(topic: topic) }
                }
            }
        }
        .onAppear {
            // Bildschirmfotos: `-seedDemo YES -showDiscover YES` öffnet die Suche.
            if ShotArgs.once("showDiscover") { nav.discoverPath = [.search] }
        }
    }

    // MARK: Thema des Tages

    /// Oben im Dunkelblau des Bildes der Vers des Themas, unten frei das Buch. Die Stelle öffnet den Leser, alles andere die Seite des Themas
    /// mit allen Versen.
    private func stage(_ topic: VerseTopic) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(topic.title)
                .font(.body.weight(.semibold))
                .accessibilityLabel("\(T("discover.today")): \(topic.title)")
                .accessibilityAddTraits(.isHeader)
            dayVerse(topic)
            // Hier liegt das Buch: Auf den hellen Seiten steht nie weiße Schrift.
            Spacer(minLength: TopicPhoto.height(.book))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background { TopicPhoto(name: topic.bookPhoto, series: .book) }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture { nav.discoverPath = [.topic(topic.id)] }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func dayVerse(_ topic: VerseTopic) -> some View {
        let bible = Bible.text(translation)
        if let ref = DailyTopic.verse(topic, text: { bible?.text($0) }), let text = bible?.text(ref) {
            let shown = Bible.lines(Bible.quote(text), book: ref.book, in: translation)
            Text(Bible.quoted(joined(shown)))
                .font(AppFont.scripture(28, relativeTo: .title))
                .lineSpacing(1)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    verseLink(ref)
                    Spacer(minLength: 0)
                    allVerses(topic)
                }
                VStack(alignment: .leading, spacing: 0) {
                    verseLink(ref)
                    allVerses(topic)
                }
            }
            .font(.subheadline.weight(.semibold))
        }
    }

    private func verseLink(_ ref: VerseRef) -> some View {
        Button { nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse) } label: {
            Text(ref.label.unbroken)
                .lineLimit(1)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("action.read"))
    }

    private func allVerses(_ topic: VerseTopic) -> some View {
        Button { nav.discoverPath = [.topic(topic.id)] } label: {
            HStack(spacing: 5) {
                Text(T("discover.allVerses")).lineLimit(1)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Weitere Themen

    private func topicList(without today: VerseTopic) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(VerseTopic.all.filter { $0.id != today.id }) { topic in
                NavigationLink(value: DiscoverRoute.topic(topic.id)) { TopicRow(topic: topic, translation: translation) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                    .hairlineBelow()
            }
        }
    }
}

/// Zeile eines Themas: Ausschnitt aus seinem Foto, sein Name und sein kürzester Vers, ganz.
struct TopicRow: View {
    let topic: VerseTopic
    let translation: Translation
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let bible = Bible.text(translation)
        let ref = DailyTopic.shortest(topic) { bible?.text($0) }
        let verse = ref.flatMap { bible?.text($0) } ?? ""
        let shown = Bible.lines(Bible.quote(verse), book: ref?.book ?? "", in: translation)
        AdaptiveStack(alignment: .top, spacing: 14) {
            TopicThumb(name: topic.photo)
            VStack(alignment: .leading, spacing: 3) {
                Text(topic.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                Text(typeSize.isAccessibilitySize ? shown : AppRecipe.keepLastWordsTogether(shown))
                    .font(AppFont.scripture(16))
                    .lineSpacing(16 * 0.13)
                    .foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

/// Das Bild eines Themas als Bühne für weiße Schrift. Oben ist es von selbst tiefblau, das Motiv liegt im unteren Teil; es bleibt unten am
/// Rand, auch wenn der Vers die Bühne höher macht. Reine Zierde, in beiden Erscheinungsbildern gleich.
private struct TopicPhoto: View {
    /// Buchseiten als Landschaft (Entdecken) oder das Foto des Themas (Seite mit allen Versen).
    enum Series { case book, photo }

    let name: String
    let series: Series

    /// Farbe des Bildes am oberen Rand.
    private var shade: Color {
        switch series {
        case .book: return Color(red: 1 / 255, green: 12 / 255, blue: 72 / 255)
        case .photo: return Color(red: 0, green: 13 / 255, blue: 59 / 255)
        }
    }

    /// So hoch reicht das Motiv auf allen acht Bildern der Reihe vom unteren Rand, gerechnet auf die Breite der Bühne.
    @MainActor static func height(_ series: Series) -> CGFloat {
        let width = min(UIScreen.main.bounds.width - 48, 520)
        return width * (series == .book ? 0.64 : 0.68)
    }

    var body: some View {
        shade
            .overlay(alignment: .bottom) {
                if let photo = BookImage.load(name) {
                    Image(uiImage: photo).resizable().scaledToFit()
                        // Immer so breit wie die Bühne: Ist sie niedriger als das Bild, fällt oben etwas Blau weg, nie ein Streifen am Rand.
                        .fixedSize(horizontal: false, vertical: true)
                        // Ein hoher Vers macht die Bühne höher als das Bild: Dann läuft es oben weich in seine Farbe aus.
                        .mask { LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.14)) }
                }
            }
            .clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Kleiner, aufgehellter Ausschnitt aus dem Foto des Themas vor der Zeile eines Themas.
private struct TopicThumb: View {
    let name: String

    var body: some View {
        if let photo = BookImage.load(name + "-klein") {
            Image(uiImage: photo).resizable().scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
        }
    }
}

/// Themen mit ausgewählten Versen (eigene Auswahl, nur Stellenangaben; Text aus der gemeinfreien Übersetzung).
struct VerseTopic: Identifiable, Hashable {
    let id: String
    let refs: [VerseRef]
    var title: String { T("vtopic.\(id)") }
    /// Foto des Themas, je Thema ein eigenes Motiv aus derselben Reihe, nie ein Buch; der Ausschnitt für die Liste heißt `<photo>-klein`.
    var photo: String {
        switch id {
        case "comfort": return "bild-trost"
        case "fear": return "bild-angst"
        case "hope": return "bild-hoffnung"
        case "peace": return "bild-frieden"
        case "thanks": return "bild-dank"
        case "love": return "bild-liebe"
        case "forgive": return "bild-vergebung"
        default: return "bild-vertrauen"
        }
    }
    /// Buchbild des Themas für die Bühne auf „Entdecken“: `bild-trost` wird zu `buch-thema-trost`.
    var bookPhoto: String { photo.replacingOccurrences(of: "bild-", with: "buch-thema-") }
    /// Plätze der Bücher dieses Themas in der Bibel, je Buch einer.
    var books: [Int] { Set(refs.compactMap { Bible.order[$0.book] }).sorted() }
    /// Buchnamen in der Reihenfolge der Verse, immer ungekürzt: „Psalmen, Matthäus“.
    func bookNames(most: Int = .max) -> String {
        var seen: Set<String> = []
        let codes = refs.map(\.book).filter { seen.insert($0).inserted }
        return codes.prefix(most).map { Bible.book($0)?.name ?? $0 }.joined(separator: ", ")
    }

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

struct TopicDetail: View {
    let topic: VerseTopic
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(topic.bookNames())
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: TopicPhoto.height(.photo))
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .background { TopicPhoto(name: topic.photo, series: .photo) }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.top, 8)
                .padding(.bottom, 8)
                ForEach(topic.refs, id: \.self) { ref in
                    Button { nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(Bible.lines(Bible.quote(Bible.text(translation)?.text(ref) ?? ""), book: ref.book, in: translation))
                                .font(AppFont.scripture(20, relativeTo: .title3)).foregroundStyle(Palette.ink)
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
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .subPage(topic.title)
    }
}

/// Gebete (unter „Ich“): eigene Anliegen groß und ruhig, erhörte darunter kleiner mit Datum. Löschen über „…“ oder langes Drücken.
struct PrayersPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Prayer.created, order: .reverse) private var prayers: [Prayer]
    @State private var draft = ""
    @State private var showPlus = false
    @State private var undo: UndoOffer?
    @FocusState private var focused: Bool

    private var isEmptyDraft: Bool { draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var needsPlus: Bool { FreeLimits.isReached(prayers.count, FreeLimits.prayers, hasAccess: core.purchases.hasAccess) }

    var body: some View {
        let open = prayers.filter { $0.answeredAt == nil }
        let answered = prayers.filter { $0.answeredAt != nil }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Das eigene Anliegen zuerst, danach das Feld für ein weiteres.
                if !open.isEmpty {
                    SectionLabel(T("prayer.open"))
                    ForEach(open) { openRow($0) }
                }
                Group { if needsPlus { plusEntry } else { entry } }
                    .padding(.top, open.isEmpty ? 0 : 24)
                if !answered.isEmpty {
                    SectionLabel(T("prayer.answered")).padding(.top, 32)
                    ForEach(answered) { answeredRow($0) }
                }
                Text(T("prayer.privateShort"))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .undoBar($undo)
        .subPage(T("discover.prayers"))
        .plusPage($showPlus)
        // Zurück ohne „Plus“-Knopf: Das angefangene Gebet steht beim nächsten Mal noch da.
        .onAppear { if isEmptyDraft { draft = NoteDraft.prayer() } }
        .onChange(of: draft) { _, text in NoteDraft.keepPrayer(text) }
    }

    private var entry: some View {
        HStack(spacing: 8) {
            TextField(T("prayer.placeholder"), text: $draft,
                      prompt: Text(T("prayer.placeholder")).foregroundStyle(Palette.hint), axis: .vertical)
                .font(.body)
                .foregroundStyle(Palette.ink)
                .focused($focused)
                .padding(.vertical, 14)
            Button(action: add) {
                Image(systemName: "plus")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(isEmptyDraft ? Palette.muted : Palette.onAccent)
                    .frame(width: 44, height: 44)
                    .background(isEmptyDraft ? Palette.track : Palette.accent, in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(isEmptyDraft)
            .accessibilityLabel(T("prayer.add"))
        }
        .padding(.leading, 16)
        .padding(.trailing, 6)
        .frame(minHeight: 56)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    /// Gratis ist ein Anliegen. Statt eines Felds, das erst nach dem Tippen absagt, steht hier gleich „Plus“.
    private var plusEntry: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button { showPlus = true } label: {
                HStack(spacing: 12) {
                    Text(T("prayer.more")).font(.body).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    PlusTag()
                    RowArrow()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(minHeight: 56)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Text(T("prayer.freeNote"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func openRow(_ prayer: Prayer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 4) {
                Text(prayer.text)
                    .font(.title)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .titleSize()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
                RowMenu(name: prayer.text) { delete(prayer) }.padding(.trailing, -12)
            }
            AdaptiveStack(spacing: 12) {
                Text(T("prayer.since", Self.day(prayer.created)))
                    .font(.subheadline).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { setAnswered(prayer, true) } label: { LinkLabel(T("prayer.markAnswered")) }
                    .buttonStyle(.plain)
            }
            .padding(.bottom, 6)
        }
        .contentShape(Rectangle())
        .contextMenu { deleteButton(prayer) }
        .hairlineBelow()
    }

    private func answeredRow(_ prayer: Prayer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 4) {
                Text(prayer.text)
                    .font(.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
                RowMenu(name: prayer.text) { delete(prayer) }.padding(.trailing, -12)
            }
            AdaptiveStack(spacing: 12) {
                Text(T("prayer.answeredOn", Self.day(prayer.answeredAt ?? prayer.created)))
                    .font(.subheadline).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { setAnswered(prayer, false) } label: { LinkLabel(T("part.reopen")) }
                    .buttonStyle(.plain)
            }
        }
        .contentShape(Rectangle())
        .contextMenu { deleteButton(prayer) }
        .hairlineBelow()
    }

    private func deleteButton(_ prayer: Prayer) -> some View {
        Button(role: .destructive) { delete(prayer) } label: { Label(T("common.delete"), systemImage: "trash") }
    }

    private func delete(_ prayer: Prayer) {
        let text = prayer.text, created = prayer.created, answeredAt = prayer.answeredAt
        withAnimation { context.delete(prayer) }
        guard context.keep() else { return }
        undo = UndoOffer {
            let back = Prayer(text: text)
            back.created = created
            back.answeredAt = answeredAt
            withAnimation { context.insert(back) }
            return context.keep()
        }
    }

    /// „14. Dezember“, aus einem anderen Jahr mit Jahreszahl.
    static func day(_ date: Date, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> String {
        let isThisYear = isSameYear(date, now, calendar)
        let style: Date.FormatStyle = isThisYear ? .dateTime.day().month(.wide) : .dateTime.day().month(.wide).year()
        return date.text(style, device: calendar).unbroken
    }

    /// „21. Jan. 2027“: für das Ende eines Plans neben „Alle Tage“, auf schmalen iPhones in einer Zeile.
    static func shortDay(_ date: Date, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> String {
        let style: Date.FormatStyle = isSameYear(date, now, calendar) ? .dateTime.day().month(.abbreviated)
            : .dateTime.day().month(.abbreviated).year()
        return date.text(style, device: calendar).unbroken
    }

    private static func isSameYear(_ a: Date, _ b: Date, _ calendar: Calendar) -> Bool {
        let own = calendar.inGregorian
        return own.component(.year, from: a) == own.component(.year, from: b)
    }

    private func setAnswered(_ prayer: Prayer, _ isAnswered: Bool) {
        withAnimation { prayer.answeredAt = isAnswered ? CoreClock.now : nil }
        if context.keep() { Haptics.tick() }
    }

    private func add() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !needsPlus else { return }
        // Ein neues Anliegen belegt den freien Platz: Das gelöschte kommt dann nicht mehr dazu.
        undo = nil
        withAnimation { context.insert(Prayer(text: text)) }
        // Ging es nicht, bleibt der Text im Feld.
        guard context.keep() else { return }
        draft = ""
        focused = false
    }
}
