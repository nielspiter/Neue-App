import SwiftUI
import PhotoCore
import UniformTypeIdentifiers

/// Startseite „Heute“: der Tagessatz, darunter der Winkel, aus dem er kommt, die Aussage, Tun und Lassen, ein Hauptknopf.
struct TodayView: View {
    let birth: BirthData?
    let sensors: SkySensors
    let onPhoto: () -> Void
    let onText: () -> Void
    let onSetup: () -> Void
    let onOpenDiary: () -> Void
    let onOpenSky: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showAllHints = false
    @State private var showTransits = UserDefaults.standard.bool(forKey: "shotTransits")
    /// Vorschau auf die nächsten Tage; aufgeklappt für Bildschirmfotos mit `-shotOutlook YES`.
    @State private var showOutlook = UserDefaults.standard.bool(forKey: "shotOutlook")
    @State private var proof: ProofItem?
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private var big: Bool { typeSize.isAccessibilitySize }
    private var ease: Animation? { reduceMotion ? nil : .easeOut(duration: 0.2) }

    var body: some View {
        Group {
            if LookVariant.shown(lookRaw) == .bold {
                GeometryReader { geo in
                    skyPage(TodayRoom(width: geo.size.width, viewport: geo.size.height, isBig: big, top: geo.safeAreaInsets.top))
                }
            } else {
                page
            }
        }
        .task(id: scenePhase) { if scenePhase == .active { sensors.refreshIfStale() } }
        .sheet(item: $proof) { item in
            ProofView(proof: item.proof, tips: item.tips, birth: birth, place: SkyPlace.current(birth: birth),
                      onSky: { proof = nil; onOpenSky() }, onClose: { proof = nil })
        }
        .onChange(of: birth, initial: true) { _, _ in openProofForScreenshot() }
    }

    private var page: some View {
        // Nach einem neuen Standort neu zeichnen.
        let _ = sensors.fixes
        return TimelineView(.periodic(from: .now, by: 60)) { _ in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    let now = SkyClock.now
                    if let birth {
                        let natal = NatalChart(birth: birth).reliable
                        day(DailyReading(natal: natal, date: now), birth: birth, natal: natal, now: now)
                    } else {
                        VStack(alignment: .leading, spacing: 18) {
                            PageTitle(text: T("tab.today"))
                            // Zeigt schon, worum es geht: der Mond von heute und die Stelle, die noch fehlt.
                            WelcomeDome().padding(.horizontal, -Ink.gutter)
                            SetupCard(onSetup: onSetup)
                        }
                        .padding(.horizontal, Ink.gutter)
                    }
                    protection.padding(.horizontal, Ink.gutter).padding(.top, 20)
                }
                .padding(.bottom, 24)
            }
            .defaultScrollAnchor(ShotArgs.anchor)
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
            .fadesIntoTabBar()
        }
    }

    private var protection: some View {
        Text(T("note.entertainment"))
            .font(InkFont.small())
            .foregroundStyle(Ink.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Neue Gestaltung (`LookVariant.bold`)

    /// Der Himmel reicht bis hinter die Uhr. Die Leiste ist leer und fast durchsichtig: Nur über sie lässt sich die Uhr auf dem dunklen Himmel
    /// hell stellen (wie in `SkyScreen`). Gemessen wird außerhalb des `NavigationStack`, dort kommt der Platz der Menüleiste an.
    private func skyPage(_ room: TodayRoom) -> some View {
        // Nach einem neuen Standort neu zeichnen.
        let _ = sensors.fixes
        return NavigationStack {
            TimelineView(.periodic(from: .now, by: 60)) { _ in
                ZStack(alignment: .top) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) { newPage(room, now: SkyClock.now) }
                            .padding(.bottom, 24)
                            // Beim Ziehen nach unten kommt über dem Himmel nichts Helles hervor.
                            .background(alignment: .top) { TodaySky.top.frame(height: 600).offset(y: -600) }
                    }
                    .defaultScrollAnchor(ShotArgs.anchor)
                    .clearsTabBar()
                    .hidesTopEdgeGlow()
                    .fadesIntoTabBar()
                    // Beim Rollen läuft nichts unter der Uhr durch.
                    TodaySky.top.frame(height: room.top).allowsHitTesting(false).accessibilityHidden(true)
                }
                .ignoresSafeArea(edges: .top)
            }
            .background(Ink.sheet.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.black.opacity(0.01), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    @ViewBuilder private func newPage(_ room: TodayRoom, now: Date) -> some View {
        if let birth {
            let sample = StageSample.current(birth: birth, now: now)
            newDay(DailyReading(natal: sample.natal, date: sample.date), birth: birth, natal: sample.natal, now: sample.date, room: room)
        } else {
            SkyFirst(room: room, id: "welcome \(typeSize)") {
                TodaySky(headline: T("tab.today"), scene: .welcome(at: now), words: .welcome, room: room)
                VStack(alignment: .leading, spacing: 18) {
                    SetupCard(onSetup: onSetup)
                    newProtection
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Ink.gutter)
                .padding(.top, 18)
            }
        }
    }

    /// Bild und Worte des Tages: der Winkel, am ruhigen Tag oder ohne Ort nur der Mond.
    private func picture(_ reading: DailyReading, natal: [Planet: EclipticPosition], place: SkyPlace?, now: Date) -> (scene: StageScene, words: StageWords) {
        if let place, let lead = reading.lead, let found = TransitProof(hit: lead, natal: natal, reference: reading.reference) {
            let angle = AngleScene(proof: found, place: place)
            return (scene: StageScene(angle), words: StageWords(angle))
        }
        var words = StageWords.quiet(at: now)
        if reading.lead != nil { words.sentence = TransitText.because(reading) }
        return (scene: StageScene.quiet(at: now, place: place), words: words)
    }

    @ViewBuilder private func newDay(_ reading: DailyReading, birth: BirthData, natal: [Planet: EclipticPosition], now: Date, room: TodayRoom) -> some View {
        let place = SkyPlace.current(birth: birth)
        let headline = T(reading.headlineKey)
        let shown = picture(reading, natal: natal, place: place, now: now)
        SkyFirst(room: room, id: "\(headline) \(typeSize)") {
            // Antippen öffnet wie die Zeile unter den Tipps „So gerechnet“ mit Grad und Jahr.
            TodaySky(day: big ? DateText.dayShort(now) : DateText.day(now), headline: headline, scene: shown.scene, words: shown.words, room: room)
                .contentShape(Rectangle())
                .onTapGesture { showLead(reading, natal: natal) }
            firstBlock(reading, natal: natal, sentence: shown.words.sentence ?? "", isCompact: room.isCompact)
        }
        VStack(alignment: .leading, spacing: 0) {
            if big { tipsBlock(reading, natal: natal, isCompact: false).padding(.top, 20) }
            DiaryTeaser(onOpen: onOpenDiary).padding(.top, 48)
            outlook(natal: natal, now: now).padding(.top, 16)
            transits(reading, natal: natal)
            share(reading, now: now, place: place).padding(.top, 8)
            if let note = place?.note {
                Text(note).font(InkFont.small()).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
        .padding(.horizontal, Ink.gutter)
    }

    private func showLead(_ reading: DailyReading, natal: [Planet: EclipticPosition]) {
        if let lead = reading.lead { show(lead, natal: natal, reference: reading.reference, tips: reading) }
    }

    /// Ein Satz, woher der Tag kommt, und wofür er gut ist; dann die Tipps mit der Zeile zum Warum, Knopf und Schutzhinweis. Bei großer Schrift
    /// kommt der Knopf vor den Tipps.
    private func firstBlock(_ reading: DailyReading, natal: [Planet: EclipticPosition], sentence: String, isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            reasonText(sentence, advice: TransitText.dayAdvice(reading))
                .font(InkFont.text(isCompact ? 16 : 17))
                .foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
                .contentShape(Rectangle())
                .onTapGesture { showLead(reading, natal: natal) }
                .padding(.top, isCompact ? 10 : 16)
                .padding(.bottom, isCompact ? 4 : 12)
            if !big { tipsBlock(reading, natal: natal, isCompact: isCompact) }
            DayEntryMenu(onPhoto: onPhoto, onText: onText).padding(.top, big ? 14 : (isCompact ? 2 : 6))
            newProtection.padding(.top, isCompact ? 6 : 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Ink.gutter)
    }

    /// „Der Mond steht heute dort, wo Mars bei deiner Geburt stand. Gut für Tatkraft.“
    private func reasonText(_ sentence: String, advice: String) -> Text {
        let first = Text(sentence + " ")
        let second = Text(advice + ".").fontWeight(.semibold)
        return first + second
    }

    /// Derselbe Hinweis, ganz, immer sichtbar und gut lesbar (kleiner verlor im Blindvergleich r82 0:3). Die Farbe hat auf dem Grund mehr als 4,5 zu 1 Kontrast.
    private var newProtection: some View {
        Text(T("note.entertainment"))
            .font(InkFont.small(14))
            .foregroundStyle(Ink.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Die zwei Tipps und ganz am Ende die Zeile, die weiterführt: zum Warum und allen Tipps, am ruhigen Tag nur zu mehr Tipps.
    private func tipsBlock(_ reading: DailyReading, natal: [Planet: EclipticPosition], isCompact: Bool) -> some View {
        let isQuiet: Bool = reading.lead == nil
        return VStack(alignment: .leading, spacing: 0) {
            DayTips(reading: reading, limit: isQuiet && showAllHints ? 3 : 1, isTight: isCompact, isClear: true)
            if let lead = reading.lead {
                linkRow(T("today.whyall"), arrow: "chevron.right", isCompact: isCompact) {
                    show(lead, natal: natal, reference: reading.reference, tips: reading)
                }
                .accessibilityHint(T("proof.open"))
            } else {
                linkRow(T(showAllHints ? "today.less" : "today.more"), arrow: showAllHints ? "chevron.up" : "chevron.down", isCompact: isCompact) {
                    withAnimation(ease) { showAllHints.toggle() }
                }
            }
        }
    }

    /// Lesbare Zeile mit Pfeil; auf dem SE flacher, die Tippfläche bleibt 44 Punkt hoch.
    private func linkRow(_ title: String, arrow: String, isCompact: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(InkFont.text(15, weight: .medium))
                    .foregroundStyle(Ink.midnight)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                RowArrow(systemImage: arrow)
            }
            .frame(maxWidth: .infinity, minHeight: isCompact ? 34 : 44, alignment: .leading)
            .contentShape(Rectangle().inset(by: isCompact ? -5 : 0))
        }
        .buttonStyle(.plain)
    }

    private func show(_ hit: TransitHit, natal: [Planet: EclipticPosition], reference: Date, tips: DailyReading? = nil) {
        guard let found = TransitProof(hit: hit, natal: natal, reference: reference) else { return }
        proof = ProofItem(proof: found, tips: tips)
    }

    /// Nur für Bildschirmfotos (`-shotProof YES`).
    private func openProofForScreenshot() {
        guard UserDefaults.standard.bool(forKey: "shotProof"), proof == nil, let birth else { return }
        let natal = NatalChart(birth: birth).reliable
        let reading = DailyReading(natal: natal, date: SkyClock.now)
        if let lead = reading.lead { show(lead, natal: natal, reference: reading.reference, tips: reading) }
    }

    @ViewBuilder private func day(_ reading: DailyReading, birth: BirthData, natal: [Planet: EclipticPosition], now: Date) -> some View {
        let place = SkyPlace.current(birth: birth)
        VStack(alignment: .leading, spacing: 4) {
            Text(big ? DateText.dayShort(now) : DateText.day(now)).font(InkFont.text(15)).foregroundStyle(Ink.mute)
            Headline(text: T(reading.headlineKey))
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.top, 8)
        if let lead = reading.lead, let place, let item = TransitProof(hit: lead, natal: natal, reference: reading.reference) {
            AngleDome(scene: AngleScene(proof: item, place: place), year: DateText.year(birth))
                .padding(.top, big ? 10 : 18)
        }
        VStack(alignment: .leading, spacing: 0) {
            reason(reading, natal: natal)
            // Große Schrift: Der Hauptknopf steht vor Rechnung und Tipps, damit er im ersten Bild liegt.
            if big {
                entryButtons.padding(.top, 8)
                proofRow(reading, natal: natal).padding(.top, 20)
            }
            DayTips(reading: reading, limit: showAllHints ? 3 : 1).padding(.top, big ? 8 : 0)
            if big, reading.lead == nil { moreTips }
            if !big { entryButtons.padding(.top, 6) }
            DiaryTeaser(onOpen: onOpenDiary).padding(.top, 48)
            outlook(natal: natal, now: now).padding(.top, 16)
            transits(reading, natal: natal)
            share(reading, now: now, place: place).padding(.top, 8)
            // Für welchen Ort der Horizont im Bild gilt, solange es nicht der eigene Standort ist.
            if let note = place?.note {
                Text(note).font(InkFont.small()).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
        .padding(.horizontal, Ink.gutter)
    }

    // MARK: Das Thema, führt zu Rechnung und Tipps

    /// Ein Satz verbindet Winkel und Rat; Antippen öffnet die Seite zum Thema. An ruhigen Tagen gibt es keinen Winkel, dann steht hier das.
    @ViewBuilder private func reason(_ reading: DailyReading, natal: [Planet: EclipticPosition]) -> some View {
        if let lead = reading.lead {
            Button { show(lead, natal: natal, reference: reading.reference, tips: reading) } label: {
                HStack(spacing: 8) {
                    BridgeLine(hit: lead)
                    if !big { RowArrow() }
                }
                .padding(.vertical, big ? 12 : 3)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("proof.open"))
        } else {
            HStack(spacing: 12) {
                Text(TransitText.because(reading)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !big { moreTips }
            }
            .padding(.vertical, big ? 12 : 0)
        }
    }

    /// Große Schrift: eigene Zeile zur Rechnung.
    @ViewBuilder private func proofRow(_ reading: DailyReading, natal: [Planet: EclipticPosition]) -> some View {
        if let lead = reading.lead {
            Button { show(lead, natal: natal, reference: reading.reference, tips: reading) } label: {
                VStack(spacing: 0) {
                    Hairline()
                    HStack {
                        Text(T("proof.title")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                        Spacer(minLength: 8)
                        RowArrow()
                    }
                    .frame(minHeight: 54)
                    Hairline()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Tag eintragen

    /// Foto oder nur Text nebeneinander; sind die Wörter zu lang, untereinander.
    private var entryButtons: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                InkButton(title: T("today.diary.photo"), systemImage: "camera", action: onPhoto)
                SoftButton(title: T("today.diary.text"), action: onText).fixedSize(horizontal: true, vertical: false)
            }
            VStack(spacing: 10) {
                InkButton(title: T("today.diary.photo"), systemImage: "camera", action: onPhoto)
                SoftButton(title: T("today.diary.text"), action: onText)
            }
        }
    }

    /// Nur an ruhigen Tagen ohne eigenes Thema; sonst stehen alle Tipps auf der Seite zum Thema.
    private var moreTips: some View {
        Button {
            withAnimation(ease) { showAllHints.toggle() }
        } label: {
            Text(T(showAllHints ? "today.less" : "today.more")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Teilen

    private func share(_ reading: DailyReading, now: Date, place: SkyPlace?) -> some View {
        let card = DayCard(headline: T(reading.headlineKey), reason: TransitText.because(reading),
                           day: DateText.day(now), look: place.map { MoonLook(at: now, place: $0) } ?? MoonLook(at: now))
        return ShareLink(item: card, preview: SharePreview(T("today.share"))) {
            Label(T("today.share"), systemImage: "square.and.arrow.up")
                .font(InkFont.text(15, weight: .medium))
                .foregroundStyle(Ink.midnight)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
    }

    // MARK: Ausblick

    /// Morgen und die sechs Tage danach: je Tag der Tagessatz und der Winkel, aus dem er kommt.
    private func outlook(natal: [Planet: EclipticPosition], now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            Button {
                withAnimation(ease) { showOutlook.toggle() }
            } label: {
                HStack {
                    Text(T("outlook.title")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    RowArrow(systemImage: showOutlook ? "chevron.up" : "chevron.down")
                }
                .frame(minHeight: 54)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showOutlook {
                Hairline()
                ForEach(Array(Outlook.readings(natal: natal, from: now).enumerated()), id: \.offset) { index, reading in
                    outlookRow(reading, isTomorrow: index == 0)
                    Hairline()
                }
                Text(T("outlook.note")).font(InkFont.small()).foregroundStyle(Ink.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
        }
    }

    private func outlookRow(_ reading: DailyReading, isTomorrow: Bool) -> some View {
        let day = DateText.day(reading.reference)
        return VStack(alignment: .leading, spacing: 2) {
            Text(isTomorrow ? T("outlook.tomorrow", day) : day.firstUpper).font(InkFont.small()).foregroundStyle(Ink.mute)
            Text(T(reading.headlineKey)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
            Text(TransitText.because(reading)).font(InkFont.small()).foregroundStyle(Ink.mute)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Tiefer schauen

    private static let shownTransits = 8

    /// Beim Mond die Uhrzeit des genauen Winkels, sonst der Abstand in Grad.
    private func strength(_ hit: TransitHit) -> String {
        if let time = hit.exactAt { return birth?.timeKnown == true ? DateText.time(time) : "" }
        return T("today.orb", hit.exactness.oneDecimal)
    }

    private func transits(_ reading: DailyReading, natal: [Planet: EclipticPosition]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            Button {
                withAnimation(ease) { showTransits.toggle() }
            } label: {
                HStack {
                    Text(T("today.deeper")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                    Spacer()
                    RowArrow(systemImage: showTransits ? "chevron.up" : "chevron.down")
                }
                .frame(minHeight: 54)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Hairline()
            if showTransits {
                ForEach(Array(reading.hits.prefix(Self.shownTransits).enumerated()), id: \.offset) { _, hit in
                    transitRow(hit, reading: reading, natal: natal)
                    Hairline()
                }
                Text(T(birth?.timeKnown == true ? "today.deeper.note.time" : "today.deeper.note"))
                    .font(InkFont.small()).foregroundStyle(Ink.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
        }
    }

    private func transitRow(_ hit: TransitHit, reading: DailyReading, natal: [Planet: EclipticPosition]) -> some View {
        Button { show(hit, natal: natal, reference: reading.reference) } label: {
            HStack(alignment: .top, spacing: 12) {
                AstroGlyph(planet: hit.transiting, size: 20)
                VStack(alignment: .leading, spacing: 2) {
                    Text(TransitText.plain(hit)).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                    Text([TransitText.term(hit.kind), strength(hit)].filter { !$0.isEmpty }.joined(separator: ", "))
                        .font(InkFont.small()).foregroundStyle(Ink.mute)
                    if let window = Transits.window(hit, natal: natal, at: hit.exactAt ?? reading.reference) {
                        Text(DateText.window(window)).font(InkFont.small()).foregroundStyle(Ink.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                RowArrow().padding(.top, 4)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("proof.open"))
    }
}

/// „Mond günstig zu Saturn: gut für Ausdauer“. Bei großer Schrift bricht der Satz um; sonst steht er in einer Zeile oder, wenn er zu lang
/// ist, in zwei kleineren: erst der Winkel, dann der Rat. So bleibt die Zeile immer gleich hoch.
struct BridgeLine: View {
    let hit: TransitHit
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let parts = TransitText.bridge(hit)
        let whole = T("bridge.fmt", parts.angle, parts.advice)
        Group {
            if typeSize.isAccessibilitySize {
                Text(whole).font(InkFont.text(17, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
            } else {
                ViewThatFits(in: .horizontal) {
                    Text(whole).font(InkFont.text(17, weight: .semibold)).lineLimit(1)
                    Text(whole).font(InkFont.text(16, weight: .semibold)).lineLimit(1)
                    twoLines(parts.angle, parts.advice.firstUpper)
                }
            }
        }
        .foregroundStyle(Ink.ink)
        .multilineTextAlignment(.leading)
    }

    private func twoLines(_ angle: String, _ advice: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(angle).font(InkFont.text(15))
            Text(advice).font(InkFont.text(15, weight: .semibold))
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// „Eher tun“ und „Eher lassen“: auf „Heute“ je ein Tipp, auf der Seite zum Thema alle drei.
struct DayTips: View {
    let reading: DailyReading
    let limit: Int
    /// iPhone SE, neue Gestaltung: etwas engere Zeilen.
    var isTight = false
    /// Neue Gestaltung: Der Tipp ist groß und halbfett, das Wort davor leise, und ein Zeichen steht vor jedem der beiden Wörter (Haken, Kreuz). Nie nur eine Farbe.
    var isClear = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var openHint: String?

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isClear, !big { Hairline() }
            hintRow(title: T("today.do"), symbol: "checkmark.circle.fill", hints: reading.dos)
            if !big { Hairline() }
            hintRow(title: T("today.dont"), symbol: "xmark.circle", hints: reading.donts)
        }
    }

    /// Schrift der Tipps.
    private var tipSize: CGFloat {
        if big { return 17 }
        return isClear ? (isTight ? 16 : 17) : 15
    }
    private var tipWeight: Font.Weight { isClear ? .semibold : .regular }

    /// In der neuen Gestaltung ist die Spalte so breit wie das längere der beiden Wörter samt Zeichen; der Tipp bekommt den Rest.
    private var labelWidth: CGFloat? {
        if big { return nil }
        return isClear ? TodayRoom.tipLabelWidth([T("today.do"), T("today.dont")]) : TodayRoom.tipLabel
    }

    @ViewBuilder private func label(_ title: String, symbol: String) -> some View {
        if isClear {
            HStack(alignment: .firstTextBaseline, spacing: TodayRoom.tipSymbolGap) {
                Image(systemName: symbol)
                    .foregroundStyle(Ink.midnight)
                    .frame(width: TodayRoom.tipSymbol)
                    .accessibilityHidden(true)
                Text(title)
            }
        } else {
            Text(title)
        }
    }

    private func hintRow(title: String, symbol: String, hints: [DailyHint]) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: isClear ? 10 : 12))
        return layout {
            label(title, symbol: symbol)
                .font(InkFont.text(big ? 17 : 15, weight: isClear ? .medium : .semibold)).foregroundStyle(isClear ? Ink.mute : Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: labelWidth, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(hints.prefix(limit)) { hint in hintLine(hint) }
            }
        }
        .padding(.vertical, isTight ? 3 : (isClear ? 9 : 6))
    }

    /// Auf dem SE in einer Zeile, wenn es geht; sonst eine Spur kleiner und umbrochen, nie gekürzt.
    @ViewBuilder private func tipText(_ text: String) -> some View {
        if isTight, !big {
            ViewThatFits(in: .horizontal) {
                Text(text).font(InkFont.text(tipSize, weight: tipWeight)).lineLimit(1)
                Text(text).font(InkFont.text(15, weight: tipWeight))
            }
        } else {
            Text(text).font(InkFont.text(tipSize, weight: tipWeight))
        }
    }

    /// Ein Tipp; Antippen zeigt, aus welchem Winkel er kommt.
    private func hintLine(_ hint: DailyHint) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { openHint = openHint == hint.key ? nil : hint.key }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                tipText(T(hint.key)).foregroundStyle(Ink.ink)
                if openHint == hint.key {
                    Text(hint.hit.map { TransitText.plain($0) + " " + TransitText.term($0.kind) + "." } ?? T("why.generic"))
                        .font(InkFont.small()).foregroundStyle(Ink.mute)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Kurze Tipps stehen eng untereinander: Die Tippfläche reicht über die Zeile hinaus.
            .contentShape(Rectangle().inset(by: -4))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("today.why.hint"))
    }
}

/// Hinweis, solange die Geburtsdaten fehlen.
struct SetupCard: View {
    let onSetup: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("setup.title")).font(InkFont.text(20, weight: .semibold)).foregroundStyle(Ink.ink)
            Text(T("setup.text")).font(InkFont.text(17)).foregroundStyle(Ink.ink)
            InkButton(title: T("setup.button"), action: onSetup).padding(.top, 6)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Tagessatz als Bild zum Teilen. Enthält keine Geburtsdaten und keinen Ort. Das Bild entsteht erst beim Teilen.
struct DayCard: Transferable {
    let headline: String
    let reason: String
    let day: String
    let look: MoonLook

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { card in try await card.png() }
    }

    enum Failure: Error { case render }

    @MainActor func png() throws -> Data {
        let renderer = ImageRenderer(content: DayCardView(card: self).environment(\.colorScheme, .light))
        renderer.scale = 3
        guard let data = renderer.uiImage?.pngData() else { throw Failure.render }
        return data
    }
}

/// 360 × 450 pt (4 : 5), als Bild 1080 × 1350: der Himmel mit dem Mond von heute, darunter der Satz.
struct DayCardView: View {
    let card: DayCard

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                Color(hex: 0x1B2350)
                MoonDisc(look: card.look).frame(width: 104, height: 104)
            }
            .frame(width: 360, height: 168)
            VStack(alignment: .leading, spacing: 0) {
                Text(card.day).font(.system(size: 14)).foregroundStyle(Color(hex: 0x5B6275))
                Text(card.headline).font(.system(size: 27, weight: .semibold)).tracking(-0.6).foregroundStyle(Color(hex: 0x111318)).padding(.top, 6)
                    .minimumScaleFactor(0.7)
                Text(card.reason).font(.system(size: 14)).foregroundStyle(Color(hex: 0x111318)).padding(.top, 12)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 10)
                Text("Aspekta").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color(hex: 0x1B2350))
            }
            .padding(24)
            .frame(width: 360, height: 282, alignment: .topLeading)
        }
        .frame(width: 360, height: 450)
        .background(Color.white)
    }
}

/// Tag und Geburtsstellen für die neue Gestaltung. Für Bildschirmfotos (nur Debug) wählt `-shotKind square` den nächsten Tag, dessen
/// Satz von diesem Winkel kommt; `-shotKind none` zeigt einen Tag ohne Winkel.
struct StageSample {
    let natal: [Planet: EclipticPosition]
    let date: Date

    static func current(birth: BirthData, now: Date) -> StageSample {
        let natal = NatalChart(birth: birth).reliable
        #if DEBUG
        if let wish = UserDefaults.standard.string(forKey: "shotKind") {
            if wish == "none" { return StageSample(natal: [:], date: now) }
            if let day = firstDay(wish, natal: natal, from: now) { return StageSample(natal: natal, date: day) }
        }
        #endif
        return StageSample(natal: natal, date: now)
    }

    /// Erster Tag ab `now`, dessen Satz von diesem Winkel kommt.
    static func firstDay(_ kind: String, natal: [Planet: EclipticPosition], from now: Date) -> Date? {
        for offset in 0..<120 {
            let date = now.addingTimeInterval(Double(offset) * 86_400)
            if let lead = DailyReading(natal: natal, date: date).lead, "\(lead.kind)" == kind { return date }
        }
        return nil
    }
}

private extension View {
    /// Ab iOS 26 hellt das System den Rand unter der Uhr auf. Auf dem dunklen Himmel sieht das wie ein Streifen aus.
    @ViewBuilder func hidesTopEdgeGlow() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            scrollEdgeEffectHidden(true, for: .top)
        } else {
            self
        }
        #else
        self
        #endif
    }
}
