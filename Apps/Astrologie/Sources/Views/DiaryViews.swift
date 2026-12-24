import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch-Eintrag sichern: nach dem Foto (mit dem, was die KI darin liest) oder ohne Foto (gratis, ohne Auswertung);
/// mit `editing` einen gespeicherten Eintrag ändern.
/// Stimmung und Satz bleiben auf dem Gerät; die Transite des Tages werden hier auf dem Gerät dazugerechnet.
struct DiaryEntrySheet: View {
    let image: UIImage?
    let reading: DiaryReading?
    let birth: BirthData?
    let editing: DiaryEntry?
    let onDone: (_ saved: Bool) -> Void

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var companions: [Companion]
    /// nil, bis jemand wählt: Eine vorausgewählte Stimmung ginge ungeprüft in den Muster-Bericht ein.
    @State private var mood: Int?
    @State private var text: String
    @State private var date: Date
    @State private var saveFailed = false
    @State private var confirmDiscard = false
    @State private var isSaved = false
    private let firstDate: Date

    init(image: UIImage?, reading: DiaryReading?, birth: BirthData?, editing: DiaryEntry? = nil, onDone: @escaping (Bool) -> Void) {
        self.image = image ?? editing?.photo.flatMap(UIImage.init(data:))
        self.reading = reading
        self.birth = birth
        self.editing = editing
        self.onDone = onDone
        _mood = State(initialValue: editing?.mood)
        _text = State(initialValue: editing?.text ?? "")
        firstDate = editing?.day ?? DiaryDay.suggested(now: SkyClock.now)
        _date = State(initialValue: editing?.day ?? DiaryDay.suggested(now: SkyClock.now))
    }

    private var dayChanged: Bool { !Calendar.current.isDate(date, inSameDayAs: firstDate) }

    /// Gibt es etwas zu verlieren? Dann schließt das Blatt nicht ohne Rückfrage.
    private var hasChanges: Bool {
        !isSaved && (mood != editing?.mood || text != (editing?.text ?? "") || dayChanged
                      || reading != nil || (editing == nil && image != nil))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let image { DiaryPhoto(image: image, height: 220) }
                    if let reading, !reading.keywords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            InkLabel(text: T("diary.seen"))
                            FlowRow(items: reading.keywords)
                        }
                    }
                    if let reading, !reading.reflection.isEmpty {
                        Text(reading.reflection)
                            .font(InkFont.text(17))
                            .foregroundStyle(Ink.ink)
                    }
                    DatePicker(selection: $date, in: ...max(SkyClock.now, firstDate), displayedComponents: .date) {
                        Text(T("diary.day")).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        InkLabel(text: T("diary.mood"))
                        MoodPicker(mood: $mood)
                        if mood == nil {
                            Text(reading?.guessKey.map { T($0) } ?? T("diary.mood.missing"))
                                .font(InkFont.small()).foregroundStyle(Ink.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        InkLabel(text: T("diary.sentence"))
                        TextField(T("diary.sentence.placeholder"), text: $text, axis: .vertical)
                            .lineLimit(2...5)
                            .padding(14)
                            .background(Ink.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    if reading?.needsSupport == true || SupportCheck.needsHelp(text) { HelpNote() }
                    Text(T("diary.private"))
                        .font(InkFont.small(12))
                        .foregroundStyle(Ink.mute)
                }
                .padding(20)
            }
            .background(Ink.sheet.ignoresSafeArea())
            .navigationTitle(editing.map { DateText.day($0.day) } ?? T("diary.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if hasChanges { confirmDiscard = true } else { onDone(false) } }
                }
            }
            .safeAreaInset(edge: .bottom) {
                InkButton(title: T(editing == nil ? "diary.save" : "common.save"), action: save)
                    .disabled(mood == nil)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Ink.sheet.ignoresSafeArea())
            }
            .alert(T("diary.save.failed"), isPresented: $saveFailed) { Button("OK", role: .cancel) {} }
            .confirmationDialog(T("diary.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("diary.discard"), role: .destructive) { onDone(false) }
                Button(T("diary.keep"), role: .cancel) {}
            }
            .interactiveDismissDisabled(hasChanges)
        }
        .dynamicTypeSize(...InkFont.largest)
    }

    private func save() {
        // Zweimal schnell getippt darf den Tag nicht doppelt sichern.
        guard let mood, !isSaved else { return }
        do {
            if let editing {
                try DiaryStore.update(editing, mood: mood, text: text, date: dayChanged ? date : nil, context: context)
            } else {
                try DiaryStore.add(mood: mood, text: text, photo: image, reading: reading, birth: birth, date: date, context: context)
                Achievements.evaluate(days: DiaryStore.countDays(context: context), companions: companions.count, badges: badges)
            }
            isSaved = true
            onDone(true)
        } catch {
            saveFailed = true
        }
    }
}

/// Ruhiger Hilfe-Hinweis bei belastenden Worten, mit antippbarer Adresse.
struct HelpNote: View {
    /// Weltweites Verzeichnis kostenloser Krisen-Telefone und -Chats, nach Land.
    static let url = URL(string: "https://findahelpline.com")!

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("help.line"))
                .font(InkFont.text(15))
                .foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
            Link(destination: Self.url) {
                HStack(spacing: 6) {
                    Text(verbatim: "findahelpline.com").underline()
                    Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold))
                }
                .font(InkFont.text(16, weight: .semibold))
                .foregroundStyle(Ink.midnight)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Ink.mist, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct DiaryPhoto: View {
    let image: UIImage
    let height: CGFloat

    var body: some View {
        // Feste Fläche, Bild als Auflage: Ein breites Bild schiebt die Seite nicht über den Rand.
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipShape(RoundedRectangle(cornerRadius: Ink.radius, style: .continuous))
            .accessibilityLabel(T("diary.photo.a11y"))
    }
}

/// Stimmung in 5 Stufen als feine Punkte-Reihe (kein Emoji, SOLL 9).
struct MoodPicker: View {
    @Binding var mood: Int?

    var body: some View {
        HStack(spacing: 10) {
            ForEach(1...5, id: \.self) { level in
                Button {
                    mood = level
                } label: {
                    VStack(spacing: 6) {
                        Circle()
                            .fill(level <= (mood ?? 0) ? Ink.midnight : Ink.line)
                            .frame(width: 14 + CGFloat(level) * 4, height: 14 + CGFloat(level) * 4)
                            .frame(height: 36)
                        Text(T("mood.\(level)"))
                            .font(InkFont.small(12))
                            .foregroundStyle(level == mood ? Ink.ink : Ink.mute)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("mood.\(level)"))
                .accessibilityAddTraits(level == mood ? .isSelected : [])
            }
        }
    }
}

/// Stichworte als feine Pillen, umbrechend.
struct FlowRow: View {
    let items: [String]

    var body: some View {
        FlowLayout(spacing: 6) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, text in
                Text(text)
                    .font(InkFont.small())
                    .foregroundStyle(Ink.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .overlay(Capsule().stroke(Ink.line, lineWidth: 1))
            }
        }
    }
}

/// Umbruch nach Breite: so viele Pillen je Zeile, wie passen.
struct FlowLayout: Layout {
    var spacing: CGFloat

    private func rows(_ width: CGFloat, _ subviews: Subviews) -> [(origin: CGPoint, size: CGSize)] {
        var out: [(origin: CGPoint, size: CGSize)] = []
        var x: CGFloat = 0, y: CGFloat = 0, height: CGFloat = 0
        for view in subviews {
            var size = view.sizeThatFits(.unspecified)
            size.width = min(size.width, width)
            if x > 0, x + size.width > width { x = 0; y += height + spacing; height = 0 }
            out.append((CGPoint(x: x, y: y), size))
            x += size.width + spacing
            height = max(height, size.height)
        }
        return out
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let placed = rows(proposal.width ?? .infinity, subviews)
        return CGSize(width: placed.map { $0.origin.x + $0.size.width }.max() ?? 0, height: placed.map { $0.origin.y + $0.size.height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, place) in zip(subviews, rows(bounds.width, subviews)) {
            view.place(at: CGPoint(x: bounds.minX + place.origin.x, y: bounds.minY + place.origin.y), proposal: ProposedViewSize(place.size))
        }
    }
}

/// Einfache Prüfung auf belastende Worte im Tagebuch-Satz (SOLL P10). Zeigt nur einen ruhigen Hilfe-Hinweis, bewertet nichts, speichert
/// nichts, sendet nichts. Geprüft werden immer alle Sprachen: Viele schreiben nicht in der Sprache der App. Lieber einmal zu viel.
enum SupportCheck {
    /// Wortfolgen in Kleinbuchstaben ohne Akzente und Satzzeichen (so wird auch der Satz verglichen); ein Treffer beginnt am Wortanfang.
    static let phrases: [String: [String]] = [
        "de": ["suizid", "selbstmord", "mich umbringen", "mich umzubringen", "bringe mich um", "bring mich um", "nicht mehr leben", "will sterben", "mochte sterben",
               "wurde am liebsten sterben", "lieber tot", "ware tot", "nicht mehr aufwachen", "das leben nehmen", "leben beenden", "will nicht mehr da sein", "mochte nicht mehr da sein",
               "keinen sinn mehr", "mich ritzen", "mich geritzt", "ritze mich", "mich selbst verletz", "verletze mich selbst", "mir etwas antun",
               "mir was antun"],
        "en": ["suicide", "suicidal", "kill myself", "killing myself", "want to die", "wanna die", "wish i was dead", "wish i were dead",
               "better off dead", "end my life", "take my own life", "dont want to live", "do not want to live", "dont want to be here anymore",
               "no reason to live", "self harm", "selfharm", "want to hurt myself", "hurting myself", "cutting myself"],
        "fr": ["suicide", "suicidaire", "me suicider", "me tuer", "envie de mourir", "veux mourir", "voudrais mourir", "plus envie de vivre",
               "veux plus vivre", "en finir avec la vie", "mettre fin a mes jours", "mieux mort", "me faire du mal", "me mutiler", "me scarifi"],
        "es": ["suicid", "matarme", "quiero morir", "quisiera morir", "querer morir", "ganas de morir", "no quiero vivir", "no quiero seguir viviendo",
               "quitarme la vida", "acabar con mi vida", "estaria mejor muert", "hacerme dano", "me hago dano", "autolesi", "cortarme los brazos", "cortarme las venas"],
        "it": ["suicid", "uccidermi", "ammazzarmi", "voglio morire", "vorrei morire", "voglia di morire", "non voglio piu vivere", "togliermi la vita",
               "farla finita", "vorrei essere mort", "farmi del male", "mi faccio del male", "autolesion", "tagliarmi le vene", "tagliarmi le braccia"],
        "pt": ["suicid", "matar me", "me matar", "quero morrer", "queria morrer", "vontade de morrer", "nao quero viver", "nao quero mais viver",
               "tirar a minha vida", "acabar com a minha vida", "estar morto", "estar morta", "magoar me", "me machucar", "automutila", "cortar os pulsos"],
        "nl": ["zelfmoord", "suicide", "mezelf van kant", "wil dood", "wil sterven", "wil niet meer leven", "niet meer leven", "was ik maar dood",
               "einde aan mijn leven", "van het leven beroven", "mezelf pijn doen", "mezelf snijden", "snijd mezelf", "zelfbeschadig"],
        "pl": ["samoboj", "zabic sie", "sie zabic", "zabije sie", "sie zabije", "chce umrzec", "chcialbym umrzec", "chcialabym umrzec", "nie chce zyc",
               "nie chce juz zyc", "odebrac sobie zycie", "skonczyc ze soba", "wolalbym nie zyc", "wolalabym nie zyc", "zrobic sobie krzywde",
               "krzywdze sie", "okaleczam", "okaleczyc sie", "tne sie"]
    ]

    static func normalized(_ text: String) -> String {
        let plain = text.replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "Ł", with: "l")
            .replacingOccurrences(of: "'", with: "").replacingOccurrences(of: "’", with: "")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX")).lowercased()
        let words = plain.map { $0.isLetter || $0.isNumber ? $0 : " " }
        return " " + String(words).split(separator: " ").joined(separator: " ") + " "
    }

    static func needsHelp(_ text: String) -> Bool {
        let sentence = normalized(text)
        return phrases.values.contains { list in list.contains { sentence.contains(" " + $0) } }
    }
}

// MARK: Übersicht

/// Kurzer Blick auf das Tagebuch auf „Heute“; Antippen führt zum ganzen Tagebuch.
struct DiaryTeaser: View {
    let onOpen: () -> Void
    @Query(sort: \DiaryEntry.createdAt, order: .reverse) private var entries: [DiaryEntry]

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("diary.header")).font(InkFont.title(20)).foregroundStyle(Ink.ink)
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.mute)
                }
                if entries.isEmpty {
                    Text(T("diary.empty")).font(InkFont.text(15)).foregroundStyle(Ink.mute).multilineTextAlignment(.leading)
                } else {
                    CurrentMoodStrip(entries: entries)
                    if let last = entries.first { DiaryRow(entry: last) }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Bereich „Tagebuch“: Stimmungs-Verlauf, Muster-Bericht und alle Tage mit Foto (SOLL V2).
struct DiaryScreen: View {
    let birth: BirthData?
    let onPhoto: () -> Void
    let onText: () -> Void

    @Environment(CoreServices.self) private var core
    @Query(sort: \DiaryEntry.createdAt, order: .reverse) private var entries: [DiaryEntry]
    @State private var path: [DiaryEntry] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    PageTitle(text: T("diary.title")) {
                        if !entries.isEmpty {
                            Menu {
                                Button { onPhoto() } label: { Label(T("today.diary.photo"), systemImage: "camera") }
                                Button { onText() } label: { Label(T("today.diary.text"), systemImage: "square.and.pencil") }
                            } label: {
                                Image(systemName: "plus").font(.system(size: 20, weight: .medium)).foregroundStyle(Ink.midnight)
                                    .frame(width: 44, height: 44)
                            }
                            .accessibilityLabel(T("diary.add"))
                        }
                    }
                    if entries.isEmpty {
                        empty
                    } else {
                        CurrentMoodStrip(entries: entries)
                        PatternSection(entries: entries, birth: birth)
                        ForEach(months) { month in
                            VStack(alignment: .leading, spacing: 0) {
                                Text(DateText.month(month.start)).font(InkFont.title(18)).foregroundStyle(Ink.ink).padding(.bottom, 4)
                                    .accessibilityAddTraits(.isHeader)
                                ForEach(month.entries) { entry in
                                    NavigationLink(value: entry) { DiaryRow(entry: entry).padding(.vertical, 12) }.buttonStyle(.plain)
                                    Divider().overlay(Ink.line)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DiaryEntry.self) { entry in
                DiaryDetail(entry: entry, birth: birth)
            }
        }
        .onAppear(perform: openForScreenshot)
    }

    private struct Month: Identifiable {
        let start: Date
        let entries: [DiaryEntry]
        var id: Date { start }
    }

    private var months: [Month] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: entries) { calendar.dateInterval(of: .month, for: $0.day)?.start ?? $0.day }
        return groups.keys.sorted(by: >).map { Month(start: $0, entries: groups[$0] ?? []) }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("diary.empty")).font(InkFont.text(17)).foregroundStyle(Ink.mute)
            InkButton(title: T("today.diary.photo"), systemImage: "camera", action: onPhoto)
            InkLink(title: T("today.diary.text"), action: onText).frame(maxWidth: .infinity)
        }
    }

    /// Nur für Bildschirmfotos (`-shotEntry YES`): den neuesten Eintrag mit Foto öffnen.
    private func openForScreenshot() {
        guard UserDefaults.standard.bool(forKey: "shotEntry"), path.isEmpty, let entry = entries.first(where: { $0.photo != nil }) else { return }
        path = [entry]
    }
}

/// Eine Zeile im Tagebuch: Foto (oder Stimmungspunkt), Tag, Satz, Stichworte.
struct DiaryRow: View {
    let entry: DiaryEntry
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            if let thumb = Thumbnails.image(for: entry) {
                Color.clear.frame(width: 64, height: 64)
                    .overlay { Image(uiImage: thumb).resizable().scaledToFill() }
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .accessibilityLabel(T("diary.photo.a11y"))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(DateText.day(entry.day)).font(InkFont.small()).foregroundStyle(Ink.mute)
                if typeSize.isAccessibilitySize { MoodMark(mood: entry.mood) }
                if !entry.text.isEmpty {
                    Text(entry.text).font(InkFont.text(16)).foregroundStyle(Ink.ink).multilineTextAlignment(.leading).lineLimit(3)
                }
                if !entry.keywords.isEmpty {
                    Text(entry.keywords.joined(separator: " · ")).font(InkFont.small(12)).foregroundStyle(Ink.mute).lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            if !typeSize.isAccessibilitySize { MoodMark(mood: entry.mood) }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Stimmung als kurzes Wort mit Punkt, dessen Größe der Stufe folgt.
struct MoodMark: View {
    let mood: Int

    var body: some View {
        HStack(spacing: 6) {
            Text(T("mood.\(min(5, max(1, mood)))")).font(InkFont.small()).foregroundStyle(Ink.mute)
            Circle().fill(Ink.midnight).frame(width: 4 + CGFloat(mood) * 1.6, height: 4 + CGFloat(mood) * 1.6).frame(width: 12, height: 12)
        }
        .fixedSize()
    }
}

/// Kleine Vorschaubilder, einmal gerechnet (die Liste bleibt auch mit vielen Fotos flüssig).
@MainActor
enum Thumbnails {
    private static let cache = NSCache<NSString, UIImage>()

    /// Beim Löschen: keine verkleinerten Fotos im Speicher behalten.
    static func clear() { cache.removeAllObjects() }

    static func image(for entry: DiaryEntry) -> UIImage? {
        let key = "\(entry.persistentModelID.hashValue)|\(entry.createdAt.timeIntervalSince1970)" as NSString
        if let known = cache.object(forKey: key) { return known }
        guard let data = entry.photo, let image = UIImage(data: data) else { return nil }
        let scale = 192 / max(1, min(image.size.width, image.size.height))
        let small = image.preparingThumbnail(of: CGSize(width: image.size.width * scale, height: image.size.height * scale)) ?? image
        cache.setObject(small, forKey: key)
        return small
    }
}

/// Ein Tag im Tagebuch: ansehen, ändern, löschen.
struct DiaryDetail: View {
    let entry: DiaryEntry
    let birth: BirthData?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmDelete = false
    @State private var deleteFailed = false
    @State private var isGone = false

    var body: some View {
        ScrollView {
            if !isGone {
                VStack(alignment: .leading, spacing: 20) {
                    if let image = entry.photo.flatMap(UIImage.init(data:)) { DiaryPhoto(image: image, height: 300) }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(DateText.day(entry.day)).font(InkFont.title(22)).foregroundStyle(Ink.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        MoodMark(mood: entry.mood)
                    }
                    if !entry.text.isEmpty { Text(entry.text).font(InkFont.text(18)).foregroundStyle(Ink.ink) }
                    if !entry.keywords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            InkLabel(text: T("diary.seen"))
                            FlowRow(items: entry.keywords)
                        }
                    }
                    if !entry.reflection.isEmpty { Text(entry.reflection).font(InkFont.text(16)).foregroundStyle(Ink.mute) }
                    let transits = DiaryStore.transitKeys(of: entry, birth: birth)
                    if !transits.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            InkLabel(text: T("diary.transits"))
                            ForEach(transits.prefix(3), id: \.self) { key in
                                Text(TransitText.label(key: key)).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                            }
                        }
                    }
                    if SupportCheck.needsHelp(entry.text) { HelpNote() }
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Text(T("diary.delete")).font(InkFont.text(15)).foregroundStyle(.red).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
        }
        .background(Ink.sheet.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { Button(T("diary.edit")) { editing = true } }
        }
        .sheet(isPresented: $editing) {
            DiaryEntrySheet(image: nil, reading: nil, birth: birth, editing: entry) { _ in editing = false }
        }
        .confirmationDialog(T("diary.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("diary.delete"), role: .destructive, action: delete)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("diary.delete.message"))
        }
        .alert(T("diary.save.failed"), isPresented: $deleteFailed) { Button("OK", role: .cancel) {} }
    }

    private func delete() {
        isGone = true   // Die Ansicht darf den gelöschten Eintrag nicht mehr lesen.
        do {
            try DiaryStore.delete(entry, context: context)
            dismiss()
        } catch {
            isGone = false
            deleteFailed = true
        }
    }
}

/// Muster-Bericht (SOLL V2): ehrlicher Satz mit Anzahl; „kein Zusammenhang“ ist ein gleichwertiges Ergebnis.
struct PatternSection: View {
    @Environment(CoreServices.self) private var core
    let entries: [DiaryEntry]
    let birth: BirthData?
    /// Einmal je Änderung im Hintergrund gerechnet, nicht bei jedem Zeichnen; nil = wird gerade gerechnet.
    @State private var report: PatternReport?

    private struct Source: Equatable {
        let birth: BirthData?
        let records: [PatternReport.Record]
    }

    private var source: Source {
        Source(birth: birth, records: entries.map { PatternReport.Record(date: $0.createdAt, zone: $0.zone, mood: $0.mood) })
    }

    /// Muster-Bericht gehört zu Plus (Bezahlseite: Gratis „–“). Bildschirmfotos der CI zeigen ihn mit Beispieldaten.
    private var showsReport: Bool { core.purchases.hasAccess || UserDefaults.standard.bool(forKey: "seedDemo") }

    var body: some View {
        InkCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("pattern.title")).font(InkFont.text(16, weight: .semibold)).foregroundStyle(Ink.ink)
                if birth == nil {
                    // Ohne Geburtsdaten gibt es keine Transite, also auch nichts zu vergleichen.
                    Text(T("setup.title")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                } else if let report {
                    content(report)
                } else {
                    ProgressView()
                }
            }
        }
        .task(id: source) { await calculate(source) }
    }

    @ViewBuilder private func content(_ report: PatternReport) -> some View {
        if !report.isReady {
            Text(PatternText.wait(max(PatternReport.minimumDays - report.days, 0))).font(InkFont.text(15)).foregroundStyle(Ink.mute)
        } else if !showsReport {
            Button { core.isPaywallPresented = true } label: {
                HStack {
                    Text(T("pattern.locked", report.checkedDays)).font(InkFont.text(15)).foregroundStyle(Ink.ink)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "lock").foregroundStyle(Ink.midnight)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            if report.findings.isEmpty {
                Text(T("pattern.none", report.checkedDays)).font(InkFont.text(16)).foregroundStyle(Ink.ink)
            }
            ForEach(report.findings, id: \.key) { finding in
                Text(T("pattern.finding", finding.days, TransitText.label(key: finding.key),
                       finding.moodWith.oneDecimal, finding.moodWithout.oneDecimal))
                    .font(InkFont.text(16))
                    .foregroundStyle(Ink.ink)
            }
            if !report.findings.isEmpty { Text(T("pattern.caveat")).font(InkFont.small()).foregroundStyle(Ink.mute) }
            Text(T("pattern.next", report.nextCheck)).font(InkFont.small()).foregroundStyle(Ink.mute)
        }
    }

    @MainActor private func calculate(_ source: Source) async {
        guard let birth = source.birth else { report = nil; return }
        let result = await Task.detached(priority: .userInitiated) {
            PatternReport.make(records: source.records, natal: NatalChart(birth: birth).reliable)
        }.value
        if !Task.isCancelled { report = result }
    }
}

enum PatternText {
    /// „Noch 1 Tag …“ oder „Noch 5 Tage …“.
    static func wait(_ days: Int) -> String { days == 1 ? T("pattern.wait.one") : T("pattern.wait", days) }
}

/// Der Streifen zum heutigen Tag; rückt um Mitternacht von selbst weiter.
struct CurrentMoodStrip: View {
    let entries: [DiaryEntry]

    var body: some View {
        TimelineView(.everyMinute) { _ in
            MoodStrip(points: MoodStrip.points(entries.map { (date: $0.day, mood: $0.mood) }, now: SkyClock.now))
        }
    }
}

/// Stimmung der letzten 28 Kalendertage als Punkt-Streifen (Höhe = Stimmung; Tage ohne Eintrag bleiben leer).
struct MoodStrip: View {
    struct Point: Equatable {
        /// 0 = vor 27 Tagen, 27 = heute.
        let day: Int
        let mood: Double
    }

    let points: [Point]

    private var spoken: String {
        guard !points.isEmpty else { return "" }
        let average = points.map(\.mood).reduce(0, +) / Double(points.count)
        return T("diary.strip.value", points.count, average.oneDecimal)
    }

    static func points(_ entries: [(date: Date, mood: Int)], now: Date = .now, calendar: Calendar = .current) -> [Point] {
        let today = calendar.startOfDay(for: now)
        let groups = Dictionary(grouping: entries) { calendar.dateComponents([.day], from: calendar.startOfDay(for: $0.date), to: today).day ?? 99 }
        return groups.filter { (0..<28).contains($0.key) }
            .map { Point(day: 27 - $0.key, mood: Double($0.value.map(\.mood).reduce(0, +)) / Double($0.value.count)) }
            .sorted { $0.day < $1.day }
    }

    var body: some View {
        VStack(spacing: 6) {
            Canvas { context, size in
                for i in 0..<3 {
                    var line = Path()
                    let y = 4 + (size.height - 8) * CGFloat(i) / 2
                    line.move(to: CGPoint(x: 0, y: y))
                    line.addLine(to: CGPoint(x: size.width, y: y))
                    context.stroke(line, with: .color(Ink.line), lineWidth: 1)
                }
                for p in points {
                    let x = 4 + (size.width - 8) * CGFloat(p.day) / 27
                    let y = 4 + (size.height - 8) * (1 - CGFloat(p.mood - 1) / 4)
                    context.fill(Path(ellipseIn: CGRect(x: x - 4, y: y - 4, width: 8, height: 8)), with: .color(Ink.midnight))
                }
            }
            .frame(height: 64)
            HStack {
                Text(T("diary.strip.from"))
                Spacer()
                Text(T("tab.today"))
            }
            .font(InkFont.small(12))
            .foregroundStyle(Ink.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("diary.strip.a11y"))
        .accessibilityValue(spoken)
    }
}
