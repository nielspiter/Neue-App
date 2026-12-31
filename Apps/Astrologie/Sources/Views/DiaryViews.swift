import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch-Eintrag sichern: nach dem Foto (mit dem, was die KI darin liest) oder ohne Foto (gratis, ohne Auswertung);
/// mit `editing` einen gespeicherten Eintrag ändern.
/// Stimmung und Satz bleiben auf dem Gerät; die Transite des Tages werden hier auf dem Gerät dazugerechnet.
struct DiaryEntrySheet: View {
    let image: UIImage?
    let reading: DiaryReading?
    /// Hat das Foto für `reading` das iPhone verlassen? Nur dann steht das da.
    let wasSent: Bool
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
    @State private var fits: Bool?
    @State private var saveFailed = false
    @State private var confirmDiscard = false
    @State private var isSaved = false
    /// Zählt Tipps auf die Hilfe-Zeile; ab dem ersten steht der Hinweis offen da. `-shotHelp YES`: nur für Bildschirmfotos.
    @State private var helpTaps = UserDefaults.standard.bool(forKey: "shotHelp") ? 1 : 0
    @FocusState private var isWriting: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    private let firstDate: Date

    private var big: Bool { typeSize.isAccessibilitySize }

    /// `preset`: Vorbelegung für Bildschirmfotos (`-shotDay YES`) und für die auf der leeren Tagebuch-Seite angetippte Stimmung.
    init(image: UIImage?, reading: DiaryReading?, wasSent: Bool = true, birth: BirthData?, editing: DiaryEntry? = nil, preset: (mood: Int, text: String)? = nil, onDone: @escaping (Bool) -> Void) {
        self.image = image ?? editing?.photo.flatMap(UIImage.init(data:))
        self.reading = reading
        self.wasSent = wasSent
        self.birth = birth
        self.editing = editing
        self.onDone = onDone
        _mood = State(initialValue: preset?.mood ?? editing?.mood)
        _text = State(initialValue: preset?.text ?? editing?.text ?? "")
        _fits = State(initialValue: editing?.fits)
        firstDate = editing?.day ?? DiaryDay.suggested(now: SkyClock.now)
        _date = State(initialValue: editing?.day ?? DiaryDay.suggested(now: SkyClock.now))
    }

    private var dayChanged: Bool { !Calendar.current.isDate(date, inSameDayAs: firstDate) }

    /// Gibt es etwas zu verlieren? Dann schließt das Blatt nicht ohne Rückfrage.
    private var hasChanges: Bool {
        !isSaved && (mood != editing?.mood || text != (editing?.text ?? "") || dayChanged
                      || fits != editing?.fits || reading != nil || (editing == nil && image != nil))
    }

    var body: some View {
        ScrollViewReader { page in
            form
                .onChange(of: helpTaps, initial: true) { _, taps in
                    guard taps > 0 else { return }
                    isWriting = false
                    // Erst wenn die Tastatur weg ist, steht fest, wo der Hinweis zu sehen ist.
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(400))
                        withAnimation { page.scrollTo(Self.helpID, anchor: .center) }
                    }
                }
        }
    }

    private static let helpID = "help"

    private var needsSupport: Bool { reading?.needsSupport == true || SupportCheck.needsHelp(text) }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let image { DiaryPhoto(image: image, height: 194) }
                if let reading { seen(reading).padding(.top, 10) }
                Headline(text: T("diary.mood")).padding(.top, image == nil ? 4 : 18)
                MoodPicker(mood: $mood).padding(.top, 14)
                if mood == nil {
                    Text(reading?.guessKey.map { T($0) } ?? T("diary.mood.missing"))
                        .font(InkFont.small()).foregroundStyle(Ink.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                InkLabel(text: T("diary.sentence")).padding(.top, 22)
                TextField(T("diary.sentence.placeholder"), text: $text, axis: .vertical)
                    .font(InkFont.text(17))
                    .lineLimit(1...5)
                    .focused($isWriting)
                    .padding(16)
                    .background(Ink.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.top, 8)
                Text(T("diary.private")).font(InkFont.small()).foregroundStyle(Ink.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                switch HelpOffer.look(isDetected: needsSupport, isOpen: helpTaps > 0) {
                case .note: HelpNote().padding(.top, 16).id(Self.helpID)
                // Sonst steht die Zeile fest über dem Knopf (`EntryBar`), auch über der Tastatur.
                case .link: if big { HelpLink { helpTaps += 1 } }
                }
                if let reading, !reading.reflection.isEmpty {
                    InkLabel(text: T("diary.reflection")).padding(.top, 22)
                    Text(reading.reflection).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                }
                DatePicker(selection: $date, in: ...max(SkyClock.now, firstDate), displayedComponents: .date) {
                    InkLabel(text: T("diary.day"))
                }
                .padding(.top, 20)
                // Region Saudi-Arabien: Ohne Vorgabe zeigte das Rad islamische Daten.
                .environment(\.calendar, TextLanguage.calendar)
                // Ein anderer Tag hat einen anderen Satz.
                .onChange(of: date) { _, _ in fits = dayChanged ? nil : editing?.fits }
                if let birth { fitQuestion(birth).padding(.top, 20) }
                // Bei großer Schrift rollt der Knopf mit, statt den halben Bildschirm zu verdecken.
                if big { EntryBar.saveButton(isNew: editing == nil, canSave: mood != nil, onSave: save).padding(.top, 20) }
            }
            .padding(.horizontal, Ink.gutter)
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) { head }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big { EntryBar(isNew: editing == nil, canSave: mood != nil, onHelp: { helpTaps += 1 }, onSave: save) }
        }
        .background(Ink.sheet.ignoresSafeArea())
        .alert(T("diary.save.failed"), isPresented: $saveFailed) { Button("OK", role: .cancel) {} }
        .confirmationDialog(T("diary.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("diary.discard"), role: .destructive) { onDone(false) }
            Button(T("diary.keep"), role: .cancel) {}
        }
        .interactiveDismissDisabled(hasChanges)
        .dynamicTypeSize(...InkFont.largest)
        .task {
            // Nur für Bildschirmfotos: mit offener Tastatur.
            guard UserDefaults.standard.bool(forKey: "shotKeyboard") else { return }
            try? await Task.sleep(for: .milliseconds(600))
            isWriting = true
        }
    }

    /// Kreuz links, in der Mitte der Tag, zu dem der Eintrag gehört.
    private var head: some View {
        HStack(spacing: 8) {
            RoundButton(systemImage: "xmark", label: T("common.cancel")) { if hasChanges { confirmDiscard = true } else { onDone(false) } }
            Text(dayTitle)
                .font(InkFont.text(17, weight: .semibold))
                .foregroundStyle(Ink.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.top, 10)
        .padding(.bottom, 14)
        .background(Ink.sheet.ignoresSafeArea())
    }

    private var dayTitle: String {
        let today = Calendar.current.isDate(date, inSameDayAs: SkyClock.now)
        return today ? T("diary.today", DateText.dayMonth(date)) : (big ? DateText.dayMonth(date) : DateText.day(date))
    }

    /// Freiwillig: Passte der Satz zum gewählten Tag? Nochmal antippen nimmt die Antwort zurück.
    private func fitQuestion(_ birth: BirthData) -> some View {
        let sentence = DailyReading(natal: NatalChart(birth: birth).reliable, date: date)
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 28))
        return VStack(alignment: .leading, spacing: 4) {
            InkLabel(text: T("diary.fit.question"))
            Text(T(sentence.headlineKey)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
            layout {
                fitChoice(true, title: T("diary.fit.yes"))
                fitChoice(false, title: T("diary.fit.no"))
            }
        }
    }

    private func fitChoice(_ value: Bool, title: String) -> some View {
        let isOn = fits == value
        return Button {
            Haptics.tick()
            fits = isOn ? nil : value
        } label: {
            HStack(spacing: 8) {
                Circle().fill(isOn ? Ink.midnight : Color.clear)
                    .overlay { Circle().stroke(isOn ? Ink.midnight : Ink.mute, lineWidth: 2) }
                    .frame(width: 18, height: 18)
                    .accessibilityHidden(true)
                Text(title).font(InkFont.text(17, weight: isOn ? .semibold : .regular)).foregroundStyle(Ink.ink)
            }
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Satz unter den Stichworten; nil, wenn nichts verschickt wurde.
    static func sentNote(wasSent: Bool) -> String? { wasSent ? T("diary.photo.sent") : nil }

    /// Was die Auswertung erkannt hat, und dass das Foto dafür das iPhone verlassen hat. Nur nach einer Auswertung.
    private func seen(_ reading: DiaryReading) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if !reading.keywords.isEmpty {
                Text(T("diary.seen") + ": " + reading.keywords.joined(separator: ", ")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
            }
            if let note = Self.sentNote(wasSent: wasSent) { Text(note).font(InkFont.small()).foregroundStyle(Ink.mute) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func save() {
        // Zweimal schnell getippt darf den Tag nicht doppelt sichern.
        guard let mood, !isSaved else { return }
        do {
            if let editing {
                try DiaryStore.update(editing, mood: mood, text: text, date: dayChanged ? date : nil, fits: fits, context: context)
            } else {
                try DiaryStore.add(mood: mood, text: text, photo: image, reading: reading, birth: birth, date: date, fits: fits, context: context)
                Achievements.evaluate(days: DiaryStore.countDays(context: context), companions: companions.count, badges: badges)
            }
            isSaved = true
            Haptics.success()
            onDone(true)
        } catch {
            saveFailed = true
        }
    }
}

/// Unterer Rand des Blatts: die Hilfe-Zeile und der Knopf. Er steht fest, auch über der Tastatur; ein Foto oder ein langer Satz verdeckt die Hilfe nie.
struct EntryBar: View {
    let isNew: Bool
    let canSave: Bool
    let onHelp: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HelpLink(action: onHelp)
            Self.saveButton(isNew: isNew, canSave: canSave, onSave: onSave)
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.bottom, 10)
        .background(Ink.sheet.ignoresSafeArea())
    }

    static func saveButton(isNew: Bool, canSave: Bool, onSave: @escaping () -> Void) -> some View {
        InkButton(title: T(isNew ? "diary.save" : "common.save"), action: onSave).disabled(!canSave)
    }
}

/// Ruhiger Hilfe-Hinweis: das Krisentelefon des Landes zum Antippen, darunter das weltweite Verzeichnis.
struct HelpNote: View {
    var line: CrisisLine? = CrisisLine.current
    /// Weltweites Verzeichnis kostenloser Krisen-Telefone und -Chats, nach Land.
    static let url = URL(string: "https://findahelpline.com")!

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("help.line"))
                .font(InkFont.text(15))
                .foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let line, let dial = line.dialURL {
                Link(destination: dial) {
                    HStack(spacing: 8) {
                        Image(systemName: "phone.fill").font(.system(size: 15, weight: .semibold)).accessibilityHidden(true)
                        Text(T("help.call", line.display)).underline()
                    }
                    .font(InkFont.text(19, weight: .semibold))
                    .foregroundStyle(Ink.midnight)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                Text(line.detail).font(InkFont.small()).foregroundStyle(Ink.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("help.more")).font(InkFont.text(15)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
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
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Ink.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Hilfe ist immer erreichbar: nach belastenden Worten steht der Hinweis gleich da, sonst eine leise Zeile, die ihn öffnet.
/// So hängt das Angebot nie allein an der Erkennung (`SupportCheck`).
struct HelpOffer: View {
    enum Look { case note, link }
    static func look(isDetected: Bool, isOpen: Bool) -> Look { isDetected || isOpen ? .note : .link }

    var isDetected = false
    /// `-shotHelp YES`: nur für Bildschirmfotos.
    @State private var isOpen = UserDefaults.standard.bool(forKey: "shotHelp")

    var body: some View {
        switch Self.look(isDetected: isDetected, isOpen: isOpen) {
        case .note: HelpNote().padding(.top, 16)
        case .link:
            HelpLink { isOpen = true }
        }
    }
}

/// Die leise Zeile „Dir geht es nicht gut?“.
struct HelpLink: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(T("help.open")).font(InkFont.small()).underline().foregroundStyle(Ink.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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

/// Stimmung in fünf Stufen: ein Keil Himmel, der nach rechts breiter wird. Anfangs ist nichts gewählt.
struct MoodPicker: View {
    @Binding var mood: Int?
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Mitte jeder Stufe und Halbmesser auf 353 pt Breite.
    static let places: [CGFloat] = [36, 102, 168, 234, 298]
    static let sizes: [CGFloat] = [5, 8, 11, 14, 17]

    var body: some View {
        if typeSize.isAccessibilitySize { list } else { wedge }
    }

    private var wedge: some View {
        let words = InkFont.scaled(15) * 1.5
        return GeometryReader { geo in
            let s = geo.size.width / 353
            ZStack(alignment: .topLeading) {
                Canvas { context, _ in draw(context, s) }.accessibilityHidden(true)
                ForEach(1...5, id: \.self) { level in
                    Button { choose(level) } label: {
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            Text(T("mood.\(level)"))
                                .font(InkFont.text(15, weight: level == mood ? .semibold : .regular))
                                .foregroundStyle(level == mood ? Ink.ink : Ink.mute)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .frame(height: words)
                        }
                        .frame(width: 64 * s, height: 92 * s + words)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("mood.\(level)"))
                    .accessibilityAddTraits(level == mood ? .isSelected : [])
                    .position(x: Self.places[level - 1] * s, y: (92 * s + words) / 2)
                }
            }
        }
        // Der Keil wächst mit der Breite, die Wörter mit der Schrift.
        .frame(height: 92 * min(1.2, UIScreen.main.bounds.width / 393) + words)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("diary.mood"))
    }

    private func draw(_ context: GraphicsContext, _ s: CGFloat) {
        let middle = 43 * s, end = 350 * s
        // Links stumpf statt spitz, sonst ragt der kleinste Kreis samt Auswahlring heraus.
        let blunt = 12 * s
        let wedge = Path {
            $0.move(to: CGPoint(x: 0, y: middle - blunt))
            $0.addLine(to: CGPoint(x: end, y: 0))
            $0.addQuadCurve(to: CGPoint(x: end, y: 2 * middle), control: CGPoint(x: end + 5 * s, y: middle))
            $0.addLine(to: CGPoint(x: 0, y: middle + blunt))
            $0.closeSubpath()
        }
        context.fill(wedge, with: .color(Ink.sky))
        for level in 1...5 {
            let r = Self.sizes[level - 1] * s, c = CGPoint(x: Self.places[level - 1] * s, y: middle)
            let ring = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
            if level == mood {
                context.fill(ring, with: .color(Ink.onSky))
                context.stroke(Path(ellipseIn: CGRect(x: c.x - r - 5 * s, y: c.y - r - 5 * s, width: 2 * r + 10 * s, height: 2 * r + 10 * s)), with: .color(Ink.onSky), lineWidth: 2)
            } else {
                context.stroke(ring, with: .color(Ink.skyMute), lineWidth: 1.8)
            }
        }
    }

    /// Große Schrift: fünf Zeilen untereinander.
    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(1...5, id: \.self) { level in
                Button { choose(level) } label: {
                    HStack(spacing: 16) {
                        Circle().fill(level == mood ? Ink.midnight : Color.clear)
                            .overlay { Circle().stroke(level == mood ? Ink.midnight : Ink.mute, lineWidth: 2) }
                            .frame(width: Self.sizes[level - 1] * 2, height: Self.sizes[level - 1] * 2)
                            .frame(width: 36)
                        Text(T("mood.\(level)")).font(InkFont.text(17, weight: level == mood ? .semibold : .regular)).foregroundStyle(Ink.ink)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(level == mood ? .isSelected : [])
                Hairline()
            }
        }
    }

    private func choose(_ level: Int) {
        if mood != level { Haptics.tick() }
        mood = level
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
                    .background(Ink.card, in: Capsule())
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

// MARK: Übersicht

/// Kurzer Blick auf das Tagebuch auf „Heute“; Antippen führt zum ganzen Tagebuch.
struct DiaryTeaser: View {
    let onOpen: () -> Void
    @Query(sort: \DiaryEntry.createdAt, order: .reverse) private var entries: [DiaryEntry]

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 8) {
                Hairline()
                HStack(alignment: .firstTextBaseline) {
                    Text(T("diary.header")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                    Spacer()
                    RowArrow()
                }
                .padding(.top, 8)
                if let last = entries.first {
                    DiaryRow(entry: last, showsMonth: true)
                } else {
                    Text(T("diary.empty")).font(InkFont.text(15)).foregroundStyle(Ink.mute).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

enum DiaryRoute: Hashable {
    case entry(DiaryEntry)
    case pattern
}

/// Bereich „Tagebuch“: der letzte Mondumlauf als Scheibe, der Muster-Bericht und alle Tage.
struct DiaryScreen: View {
    let birth: BirthData?
    let onPhoto: () -> Void
    let onText: () -> Void

    @Environment(CoreServices.self) private var core
    @Query(sort: \DiaryEntry.createdAt, order: .reverse) private var entries: [DiaryEntry]
    @State private var path: [DiaryRoute] = []
    /// Einmal je Änderung im Hintergrund gerechnet, nicht bei jedem Zeichnen; nil = wird gerade gerechnet.
    @State private var report: PatternReport?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var startMood: StartMood?

    /// Neue Gestaltung des leeren Tagebuchs.
    private var showsStart: Bool { entries.isEmpty && LookVariant.shown(lookRaw) == .bold }

    private struct Source: Equatable {
        let birth: BirthData?
        let records: [PatternReport.Record]
    }

    private var source: Source {
        Source(birth: birth, records: entries.map { PatternReport.Record(date: $0.createdAt, zone: $0.zone, mood: $0.mood) })
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    if showsStart {
                        DiaryStart(hasBirth: birth != nil, hasAccess: core.purchases.hasAccess,
                                   onMood: { startMood = StartMood(mood: $0) }, onPhoto: onPhoto)
                            .padding(.horizontal, Ink.gutter)
                    } else {
                        content
                    }
                }
                .padding(.bottom, 24)
            }
            .clearsTabBar()
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
            .modifier(UndoHost())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DiaryRoute.self) { route in
                switch route {
                case .entry(let entry): DiaryDetail(entry: entry, birth: birth)
                case .pattern: PatternView(report: report, birth: birth, onAdd: hasEntryToday ? nil : onText)
                }
            }
        }
        .sheet(item: $startMood) { start in
            DiaryEntrySheet(image: nil, reading: nil, birth: birth, preset: (mood: start.mood, text: "")) { _ in startMood = nil }
        }
        .task(id: source) { await calculate(source) }
        .onAppear(perform: openForScreenshot)
    }

    private var hasEntryToday: Bool {
        let today: Date = DiaryDay.suggested(now: SkyClock.now)
        return entries.contains { Calendar.current.isDate($0.day, inSameDayAs: today) }
    }

    @ViewBuilder private var content: some View {
        title.padding(.horizontal, Ink.gutter)
        if let birth { DiaryDisc(entries: entries, birth: birth).padding(.top, 14) } else if entries.isEmpty {
            MonthDisc(dots: [], spoken: "").accessibilityHidden(true).padding(.top, 14).padding(.bottom, 20)
        }
        if entries.isEmpty {
            empty.padding(.horizontal, Ink.gutter)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                patternRow
                Hairline()
                if let review = fitReview { fitSection(review) }
                ForEach(months) { month in monthList(month) }
            }
            .padding(.horizontal, Ink.gutter)
        }
    }

    private var title: some View {
        PageTitle(text: T("diary.title")) {
            if !entries.isEmpty {
                Menu {
                    Button { onPhoto() } label: { Label(T("today.diary.photo"), systemImage: "camera") }
                    Button { onText() } label: { Label(T("today.diary.text"), systemImage: "square.and.pencil") }
                } label: {
                    RoundMark(systemImage: "plus")
                }
                .accessibilityLabel(T("diary.add"))
            }
        }
    }

    // MARK: Himmel und Stimmung

    private var patternRow: some View {
        Button(action: openPattern) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("pattern.title")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                    Text(patternLine).font(InkFont.small()).foregroundStyle(Ink.mute)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if canOpenPattern { RowArrow(systemImage: isLocked ? "lock" : "chevron.right") }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!canOpenPattern)
    }

    private var isLocked: Bool { !core.purchases.hasAccess }
    private var canOpenPattern: Bool { birth != nil && report?.isReady == true }

    private var patternLine: String {
        // Ohne Geburtsdaten gibt es keine Winkel, also auch nichts zu vergleichen.
        guard birth != nil else { return T("setup.title") }
        guard let report else { return T("pattern.working") }
        return PatternText.line(report, isOpen: !isLocked)
    }

    private func openPattern() {
        if isLocked { core.isPaywallPresented = true } else { path.append(.pattern) }
    }

    @MainActor private func calculate(_ source: Source) async {
        guard let birth = source.birth else { report = nil; return }
        let result = await Task.detached(priority: .userInitiated) {
            PatternReport.make(records: source.records, natal: NatalChart(birth: birth).reliable)
        }.value
        guard !Task.isCancelled else { return }
        report = result
        // Nur für Bildschirmfotos (`-shotPattern YES`).
        if UserDefaults.standard.bool(forKey: "shotPattern"), path.isEmpty, result.isReady, !isLocked { path = [.pattern] }
    }

    // MARK: Traf es zu?

    private var fitReview: FitReview? {
        FitReview.make(entries.map { (day: $0.day, written: $0.createdAt, fits: $0.fits) })
    }

    private func fitSection(_ review: FitReview) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("diary.fit.title", DateText.month(review.month))).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                .accessibilityAddTraits(.isHeader)
            fitLine(T("diary.fit.yeslist", review.yes.count, fitDays(review.yes)))
            fitLine(T("diary.fit.nolist", review.no.count, fitDays(review.no)))
            Hairline().padding(.top, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 12)
    }

    private func fitDays(_ days: [Date]) -> String {
        days.isEmpty ? "–" : days.map { DateText.shortDay($0) }.joined(separator: ", ")
    }

    private func fitLine(_ text: String) -> some View {
        Text(text).font(InkFont.text(15)).foregroundStyle(Ink.mute)
    }

    // MARK: Tage

    private struct Month: Identifiable {
        let start: Date
        let entries: [DiaryEntry]
        var id: Date { start }
    }

    private var months: [Month] {
        let calendar = TextLanguage.calendar
        let groups = Dictionary(grouping: entries) { calendar.dateInterval(of: .month, for: $0.day)?.start ?? $0.day }
        return groups.keys.sorted(by: >).map { Month(start: $0, entries: groups[$0] ?? []) }
    }

    @ViewBuilder private func monthList(_ month: Month) -> some View {
        // Der laufende Monat braucht keine Überschrift.
        if !TextLanguage.calendar.isDate(month.start, equalTo: SkyClock.now, toGranularity: .month) {
            Text(DateText.month(month.start)).font(InkFont.text(20, weight: .semibold)).foregroundStyle(Ink.ink)
                .padding(.top, 24).padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)
        }
        ForEach(month.entries) { entry in
            NavigationLink(value: DiaryRoute.entry(entry)) { DiaryRow(entry: entry).padding(.vertical, 9) }.buttonStyle(.plain)
            Hairline()
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("diary.empty")).font(InkFont.text(17)).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true)
            InkButton(title: T("today.diary.photo"), systemImage: "camera", action: onPhoto)
            InkLink(title: T("today.diary.text"), action: onText).frame(maxWidth: .infinity)
        }
        .padding(.top, 20)
    }

    /// Nur für Bildschirmfotos (`-shotEntry YES`): den neuesten Eintrag mit Foto öffnen.
    private func openForScreenshot() {
        guard UserDefaults.standard.bool(forKey: "shotEntry"), path.isEmpty, let entry = entries.first(where: { $0.photo != nil }) else { return }
        path = [.entry(entry)]
    }
}

/// Der letzte Mondumlauf: jeder Tag dort, wo der Mond stand, mit den Fotos am Rand. Leer zeigt sie, wo der erste Tag landen wird.
struct DiaryDisc: View {
    let entries: [DiaryEntry]
    let birth: BirthData

    var body: some View {
        // Rückt um Mitternacht von selbst weiter.
        TimelineView(.everyMinute) { _ in
            let days = MonthDisc.lastOrbit(entries, now: SkyClock.now)
            let sun = NatalChart(birth: birth).positions[.sun]?.longitude ?? 0
            VStack(spacing: 8) {
                MonthDisc(dots: days.map { MonthDot(turn: MonthDisc.turn(.moon, at: $0.createdAt, from: sun), mood: Double($0.mood), photo: Thumbnails.image(for: $0)) },
                          spoken: spoken(days))
                if !entries.isEmpty {
                    Text(T("diary.disc.text", MonthDisc.orbitDays))
                        .font(InkFont.text(15)).foregroundStyle(Ink.mute)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, Ink.gutter)
                        .padding(.bottom, 6)
                }
            }
        }
    }

    private func spoken(_ days: [DiaryEntry]) -> String {
        guard !days.isEmpty else { return T("diary.disc.a11y") }
        let average = Double(days.map(\.mood).reduce(0, +)) / Double(days.count)
        return T("diary.disc.a11y") + ". " + T("diary.strip.value", Set(days.map(\.day)).count, average.oneDecimal)
    }
}

/// Eine Zeile im Tagebuch: Foto (oder ein Punkt so groß wie die Stimmung), Tag, Satz, Stimmung als Wort.
struct DiaryRow: View {
    let entry: DiaryEntry
    var showsMonth = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            mark
            VStack(alignment: .leading, spacing: 2) {
                Text(dayText).font(InkFont.small()).foregroundStyle(Ink.mute)
                if typeSize.isAccessibilitySize { MoodMark(mood: entry.mood) }
                if !line.isEmpty {
                    Text(line).font(InkFont.text(15)).foregroundStyle(Ink.ink).multilineTextAlignment(.leading).lineLimit(3)
                }
            }
            Spacer(minLength: 8)
            if !typeSize.isAccessibilitySize { MoodMark(mood: entry.mood) }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var line: String { entry.text.isEmpty ? entry.keywords.joined(separator: ", ") : entry.text }

    private var dayText: String {
        if Calendar.current.isDate(entry.day, inSameDayAs: SkyClock.now) { return T("tab.today") }
        return showsMonth ? DateText.day(entry.day) : DateText.weekday(entry.day)
    }

    @ViewBuilder private var mark: some View {
        if let thumb = Thumbnails.image(for: entry) {
            Color.clear.frame(width: 42, height: 42)
                .overlay { Image(uiImage: thumb).resizable().scaledToFill() }
                .clipShape(Circle())
                .accessibilityLabel(T("diary.photo.a11y"))
        } else {
            let size = 4 + CGFloat(entry.mood) * 1.8
            Circle().fill(Ink.midnight).frame(width: size, height: size)
                .frame(width: 42, height: 42)
                .background(Ink.card, in: Circle())
                .accessibilityHidden(true)
        }
    }
}

/// Stimmung als Wort.
struct MoodMark: View {
    let mood: Int

    var body: some View {
        Text(T("mood.\(min(5, max(1, mood)))")).font(InkFont.text(15)).foregroundStyle(Ink.mute).fixedSize()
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
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @State private var editing = false
    @State private var deleteFailed = false
    @State private var isGone = false

    var body: some View {
        ScrollView {
            if !isGone {
                VStack(alignment: .leading, spacing: 20) {
                    if let image = entry.photo.flatMap(UIImage.init(data:)) { DiaryPhoto(image: image, height: 300) }
                    VStack(alignment: .leading, spacing: 4) {
                        Headline(text: DateText.day(entry.day))
                        MoodMark(mood: entry.mood)
                    }
                    if !entry.text.isEmpty { Text(entry.text).font(InkFont.text(17)).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true) }
                    if !entry.keywords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            InkLabel(text: T("diary.seen"))
                            FlowRow(items: entry.keywords)
                        }
                    }
                    if !entry.reflection.isEmpty { Text(entry.reflection).font(InkFont.text(17)).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true) }
                    let transits = DiaryStore.transitKeys(of: entry, birth: birth)
                    if !transits.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            InkLabel(text: T("diary.transits"))
                            ForEach(transits.prefix(3), id: \.self) { key in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(TransitText.label(key: key)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                                    if let p = TransitText.parts(key) { Text(TransitText.term(p.kind)).font(InkFont.small()).foregroundStyle(Ink.mute) }
                                }
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }
                    Self.help(for: entry)
                    Button(role: .destructive, action: delete) {
                        Text(T("diary.delete")).font(InkFont.text(15)).foregroundStyle(Ink.danger).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
        }
        .defaultScrollAnchor(ShotArgs.anchor)
        .clearsTabBar()
        .background(Ink.sheet.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { Button(T("diary.edit")) { editing = true } }
        }
        .sheet(isPresented: $editing) {
            DiaryEntrySheet(image: nil, reading: nil, birth: birth, editing: entry) { _ in editing = false }
        }
        .alert(T("diary.save.failed"), isPresented: $deleteFailed) { Button("OK", role: .cancel) {} }
    }

    /// Bei belastenden Worten steht der Hinweis gleich da, sonst die leise Zeile.
    static func help(for entry: DiaryEntry) -> HelpOffer { HelpOffer(isDetected: SupportCheck.needsHelp(entry.text)) }

    private func delete() {
        let backup = EntryBackup(entry)
        let store = context
        isGone = true   // Die Ansicht darf den gelöschten Eintrag nicht mehr lesen.
        do {
            try DiaryStore.delete(entry, context: store)
            undo?.propose(T("undo.entry")) { try backup.restore(context: store) }
            dismiss()
        } catch {
            isGone = false
            deleteFailed = true
        }
    }
}
