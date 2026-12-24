import SwiftUI
import PhotoCore
import UniformTypeIdentifiers

/// Texte rund um Transite (Planet, Aspekt, Zeichen) an einer Stelle.
enum TransitText {
    static func body(_ b: Body) -> String { T("body.\(b.rawValue)") }
    static func aspect(_ k: AspectKind) -> String { T("aspect.\(k)") }
    static func sign(_ s: Sign) -> String { T(s.key) }

    /// „Mond Quadrat Geburts-Sonne“.
    static func why(_ hit: TransitHit) -> String {
        T("why.fmt", body(hit.transiting), aspect(hit.kind), body(hit.natal))
    }

    /// Aus einem Tagebuch-Schlüssel wie "moon.square.sun" (oder "tone.good" aus dem Muster-Bericht).
    static func label(key: String) -> String {
        if key == "tone.good" || key == "tone.hard" { return T("pattern.\(key)") }
        let parts = key.split(separator: ".").map(String.init)
        guard parts.count == 3, let a = Body(rawValue: parts[0]), let n = Body(rawValue: parts[2]),
              let k = AspectKind.allCases.first(where: { "\($0)" == parts[1] }) else { return key }
        return T("why.fmt", body(a), aspect(k), body(n))
    }

    static func sign(of longitude: Double) -> Sign { Sign(longitude: longitude) }

    /// „Krebs“ oder, wenn ohne Geburtszeit zwei Zeichen möglich sind, „Krebs oder Löwe“ (ohne Geburtsort auch drei).
    static func signs(_ list: [Sign]) -> String {
        guard list.count > 1, let last = list.last else { return list.map(sign).joined() }
        return T("sign.or", list.dropLast().map(sign).joined(separator: ", "), sign(last))
    }

    /// Wo ein Körper bei der Geburt stand, nur so genau wie bekannt: „14° Krebs“, „Krebs oder Löwe“, wenn das Zeichen ohne Uhrzeit offen ist,
    /// und nil, wenn die Stelle geraten wäre (Mond ohne Geburtszeit).
    static func birthPosition(_ chart: NatalChart, _ body: Body) -> String? {
        guard let p = chart.reliable[body] else { return nil }
        return chart.uncertainSigns[body].map(signs) ?? degree(p.longitude)
    }

    /// Der Grund unter dem Tagessatz: genau der Transit, aus dem er kommt. „Heute“ beim Mond, sonst „in diesen Tagen“.
    /// `exact`: mit Uhrzeit des genauen Winkels; nur bei bekannter Geburtszeit sinnvoll.
    static func because(_ reading: DailyReading, exact: Bool = false) -> String {
        guard let lead = reading.lead else { return T("today.because.none") }
        guard let time = lead.exactAt else { return T("today.because.days", why(lead)) }
        return exact ? T("today.because.exact", why(lead), DateText.time(time)) : T("today.because", why(lead))
    }

    /// „14° Zwillinge“.
    static func degree(_ longitude: Double) -> String {
        let l = Ephemeris.norm(longitude)
        return "\(Int(l.truncatingRemainder(dividingBy: 30)))° \(sign(sign(of: l)))"
    }
}

/// Startseite „Heute“ (SOLL P3, Bildschirm 1): Himmelsbogen, Tagessatz mit Grund, Tun und Lassen nebeneinander, ein Hauptknopf (D1–D3).
struct TodayView: View {
    let birth: BirthData?
    let sensors: SkySensors
    let onPhoto: () -> Void
    let onText: () -> Void
    let onSetup: () -> Void
    let onOpenDiary: () -> Void
    let onOpenSky: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var openHint: String?
    @State private var showAllHints = false
    @State private var showTransits = UserDefaults.standard.bool(forKey: "shotTransits")
    @State private var proof: ProofItem?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        // Nach einem neuen Standort neu zeichnen.
        let _ = sensors.fixes
        TimelineView(.periodic(from: .now, by: 60)) { _ in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    let now = SkyClock.now
                    if let birth {
                        let natal = NatalChart(birth: birth).reliable
                        let reading = DailyReading(natal: natal, date: now)
                        if let place = SkyPlace.current(birth: birth) {
                            let sky = SkyArcModel.cached(date: now, place: place)
                            SkyArc(model: sky)
                            header(reading, sky: sky, now: now, natal: natal)
                        }
                        hints(reading)
                        actions
                        DiaryTeaser(onOpen: onOpenDiary)
                        transits(reading, natal: natal)
                        share(reading, now: now)
                    } else {
                        PageTitle(text: T("tab.today"))
                        SetupCard(onSetup: onSetup)
                    }
                    Text(T("note.entertainment"))
                        .font(InkFont.small(12))
                        .foregroundStyle(Ink.mute)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .defaultScrollAnchor(ShotArgs.anchor)
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
        }
        .task(id: scenePhase) { if scenePhase == .active { sensors.refreshIfStale() } }
        .sheet(item: $proof) { item in
            ProofView(proof: item.proof, timeKnown: birth?.timeKnown == true, place: SkyPlace.current(birth: birth),
                      onSky: { proof = nil; onOpenSky() }, onClose: { proof = nil })
        }
        .onChange(of: birth, initial: true) { _, _ in openProofForScreenshot() }
    }

    private func show(_ hit: TransitHit, natal: [Planet: EclipticPosition], reference: Date) {
        proof = TransitProof(hit: hit, natal: natal, reference: reference).map(ProofItem.init(proof:))
    }

    /// Nur für Bildschirmfotos (`-shotProof YES`).
    private func openProofForScreenshot() {
        guard UserDefaults.standard.bool(forKey: "shotProof"), proof == nil, let birth else { return }
        let natal = NatalChart(birth: birth).reliable
        let reading = DailyReading(natal: natal, date: SkyClock.now)
        if let lead = reading.lead { show(lead, natal: natal, reference: reading.reference) }
    }

    private func header(_ reading: DailyReading, sky: SkyArcModel, now: Date, natal: [Planet: EclipticPosition]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(DateText.day(now)).font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.ink)
                Text(T("today.moonline", T(sky.phase.name.key), TransitText.sign(sky.moonSign)))
                    .font(InkFont.small()).foregroundStyle(Ink.mute)
                if let note = sky.place.note {
                    Text(note).font(InkFont.small()).foregroundStyle(Ink.mute)
                }
            }
            Text(T(reading.headlineKey))
                .font(InkFont.lead(26))
                .foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(TransitText.because(reading, exact: birth?.timeKnown == true))
                .font(InkFont.small())
                .foregroundStyle(Ink.midnight)
                .fixedSize(horizontal: false, vertical: true)
            if let lead = reading.lead {
                InkLink(title: T("proof.open")) { show(lead, natal: natal, reference: reading.reference) }
                    .padding(.vertical, -8)
            }
        }
    }

    // MARK: Tun und Lassen (D3)

    private func hints(_ reading: DailyReading) -> some View {
        let stacked = typeSize >= .xxLarge
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        return VStack(alignment: .leading, spacing: 4) {
            layout {
                hintColumn(title: T("today.do"), hints: reading.dos, showsMore: false)
                hintColumn(title: T("today.dont"), hints: reading.donts, showsMore: true)
            }
        }
    }

    private func hintColumn(title: String, hints: [DailyHint], showsMore: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.midnight)
                Spacer(minLength: 4)
                if showsMore {
                    Button(T(showAllHints ? "today.less" : "today.more")) { withAnimation(.easeOut(duration: 0.2)) { showAllHints.toggle() } }
                        .font(InkFont.small())
                        .foregroundStyle(Ink.mute)
                        .buttonStyle(.plain)
                        .contentShape(Rectangle().inset(by: -14))
                }
            }
            ForEach(hints.prefix(showAllHints ? 3 : 2)) { hint in
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { openHint = openHint == hint.key ? nil : hint.key }
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T(hint.key)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if openHint == hint.key {
                            Text(hint.hit.map(TransitText.why) ?? T("why.generic"))
                                .font(InkFont.small(12))
                                .foregroundStyle(Ink.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("today.why.hint"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    // MARK: Ein Hauptknopf (D2)

    private var actions: some View {
        VStack(spacing: 2) {
            InkButton(title: T("today.diary.photo"), systemImage: "camera", action: onPhoto)
            InkLink(title: T("today.diary.text"), action: onText)
                .frame(maxWidth: .infinity)
        }
    }

    private func share(_ reading: DailyReading, now: Date) -> some View {
        let card = DayCard(headline: T(reading.headlineKey), reason: TransitText.because(reading),
                           day: DateText.day(now), illuminated: MoonPhase(at: now).illuminated, waxing: MoonPhase(at: now).isWaxing)
        return ShareLink(item: card, preview: SharePreview(T("today.share"))) {
            Label(T("today.share"), systemImage: "square.and.arrow.up")
                .font(InkFont.text(15, weight: .medium))
                .foregroundStyle(Ink.midnight)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
    }

    // MARK: Tiefer schauen (SOLL P4)

    private static let shownTransits = 8

    /// Beim Mond die Uhrzeit des genauen Winkels, sonst der Abstand in Grad.
    private func strength(_ hit: TransitHit) -> String {
        if let time = hit.exactAt { return birth?.timeKnown == true ? DateText.time(time) : "" }
        return T("today.orb", hit.exactness.oneDecimal)
    }

    private func transits(_ reading: DailyReading, natal: [Planet: EclipticPosition]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation { showTransits.toggle() }
            } label: {
                HStack {
                    Text(T("today.deeper")).font(InkFont.title(18)).foregroundStyle(Ink.ink)
                    Spacer()
                    Image(systemName: showTransits ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.mute)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showTransits {
                ForEach(Array(reading.hits.prefix(Self.shownTransits).enumerated()), id: \.offset) { _, hit in
                    Button { show(hit, natal: natal, reference: reading.reference) } label: {
                    HStack(alignment: .top, spacing: 10) {
                        AstroGlyph(planet: hit.transiting, size: 20)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(TransitText.why(hit)).font(InkFont.text(16)).foregroundStyle(Ink.ink).multilineTextAlignment(.leading)
                            if typeSize.isAccessibilitySize, !strength(hit).isEmpty {
                                Text(strength(hit)).font(InkFont.mono()).foregroundStyle(Ink.mute)
                            }
                            if let window = Transits.window(hit, natal: natal, at: hit.exactAt ?? reading.reference) {
                                Text(DateText.window(window)).font(InkFont.small()).foregroundStyle(Ink.mute)
                            }
                        }
                        Spacer(minLength: 8)
                        if !typeSize.isAccessibilitySize {
                            Text(strength(hit)).font(InkFont.mono()).foregroundStyle(Ink.mute)
                        }
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(Ink.mute).padding(.top, 4)
                    }
                    .frame(minHeight: 44, alignment: .top)
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .combine)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("proof.open"))
                }
                Text(T(birth?.timeKnown == true ? "today.deeper.note.time" : "today.deeper.note")).font(InkFont.small(12)).foregroundStyle(Ink.mute)
            }
        }
    }
}

/// Hinweis, solange die Geburtsdaten fehlen.
struct SetupCard: View {
    let onSetup: () -> Void

    var body: some View {
        InkCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("setup.title")).font(InkFont.title(20)).foregroundStyle(Ink.ink)
                Text(T("setup.text")).font(InkFont.text(16)).foregroundStyle(Ink.mute)
                InkButton(title: T("setup.button"), action: onSetup)
            }
        }
    }
}

/// Tagessatz als Bild zum Teilen (SOLL P7). Enthält keine Geburtsdaten und keinen Ort. Das Bild entsteht erst beim Teilen.
struct DayCard: Transferable {
    let headline: String
    let reason: String
    let day: String
    let illuminated: Double
    let waxing: Bool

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

/// 360 × 450 pt (4 : 5), als Bild 1080 × 1350.
struct DayCardView: View {
    let card: DayCard

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MoonDisc(illuminated: card.illuminated, brightSide: card.waxing ? 90 : 270).frame(width: 64, height: 64)
            Spacer()
            Text(card.day).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color(hex: 0x5B6275))
            Text(card.headline).font(.system(size: 27)).foregroundStyle(Color(hex: 0x111318)).padding(.top, 10)
                .minimumScaleFactor(0.7)
            Text(card.reason).font(.system(size: 14)).foregroundStyle(Color(hex: 0x1B2350)).padding(.top, 12)
            Spacer()
            Text("Aspekta").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color(hex: 0x1B2350))
        }
        .padding(32)
        .frame(width: 360, height: 450, alignment: .leading)
        .background(Color(hex: 0xF5F7FB))
    }
}
