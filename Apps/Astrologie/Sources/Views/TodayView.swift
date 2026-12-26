import SwiftUI
import PhotoCore
import UniformTypeIdentifiers

/// Startseite „Heute“: der Tagessatz, darunter der Winkel, aus dem er kommt, das Thema, Tun und Lassen, ein Hauptknopf.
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
    @State private var openHint: String?
    @State private var showAllHints = false
    @State private var showTransits = UserDefaults.standard.bool(forKey: "shotTransits")
    @State private var proof: ProofItem?
    @Environment(\.scenePhase) private var scenePhase

    private var big: Bool { typeSize.isAccessibilitySize }
    private var ease: Animation? { reduceMotion ? nil : .easeOut(duration: 0.2) }

    var body: some View {
        // Nach einem neuen Standort neu zeichnen.
        let _ = sensors.fixes
        TimelineView(.periodic(from: .now, by: 60)) { _ in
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
                    Text(T("note.entertainment"))
                        .font(InkFont.small())
                        .foregroundStyle(Ink.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Ink.gutter)
                        .padding(.top, 20)
                }
                .padding(.bottom, 24)
            }
            .defaultScrollAnchor(ShotArgs.anchor)
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
            .overlay(alignment: .bottom) { fade }
        }
        .task(id: scenePhase) { if scenePhase == .active { sensors.refreshIfStale() } }
        .sheet(item: $proof) { item in
            ProofView(proof: item.proof, birth: birth, place: SkyPlace.current(birth: birth),
                      onSky: { proof = nil; onOpenSky() }, onClose: { proof = nil })
        }
        .onChange(of: birth, initial: true) { _, _ in openProofForScreenshot() }
    }

    /// Über der Menüleiste läuft der Inhalt weich aus: Ihr Strich liegt nie auf einem angeschnittenen Foto.
    private var fade: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Ink.sheet.opacity(0), Ink.sheet], startPoint: .top, endPoint: .bottom).frame(height: 24)
            // Bis unter die Leiste: Der sichere Bereich endet höher als ihr Strich, dazwischen schaute der Text wieder hervor.
            Ink.sheet.frame(height: 4).background(Ink.sheet, ignoresSafeAreaEdges: .bottom)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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
            HStack(spacing: 12) {
                reason(reading, natal: natal)
                if !big { moreTips }
            }
            // Große Schrift: Der Hauptknopf steht vor Rechnung und Tipps, damit er im ersten Bild liegt.
            if big {
                entryButtons.padding(.top, 8)
                proofRow(reading, natal: natal).padding(.top, 20)
            }
            hints(reading).padding(.top, big ? 8 : 0)
            if !big { entryButtons.padding(.top, 6) }
            DiaryTeaser(onOpen: onOpenDiary).padding(.top, 24)
            transits(reading, natal: natal).padding(.top, 16)
            share(reading, now: now, place: place).padding(.top, 8)
            // Für welchen Ort der Horizont im Bild gilt, solange es nicht der eigene Standort ist.
            if let note = place?.note {
                Text(note).font(InkFont.small()).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
        .padding(.horizontal, Ink.gutter)
    }

    // MARK: Das Thema, führt zur Rechnung

    /// Nur das Thema im Alltagswort. Welcher Winkel dahintersteht und wann er genau wird, steht in „So gerechnet“.
    private func reasonText(_ reading: DailyReading) -> String {
        guard let lead = reading.lead else { return TransitText.because(reading) }
        return T("today.topic", T("topic.\(lead.natal.rawValue)"))
    }

    private func reason(_ reading: DailyReading, natal: [Planet: EclipticPosition]) -> some View {
        Button {
            if let lead = reading.lead { show(lead, natal: natal, reference: reading.reference) }
        } label: {
            HStack(spacing: 8) {
                Text(reasonText(reading))
                    .font(InkFont.text(17, weight: reading.lead == nil ? .regular : .semibold)).foregroundStyle(Ink.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if reading.lead != nil, !big { RowArrow() }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(reading.lead == nil)
        .accessibilityElement(children: .combine)
        .accessibilityHint(reading.lead == nil ? "" : T("proof.open"))
    }

    /// Große Schrift: eigene Zeile zur Rechnung.
    @ViewBuilder private func proofRow(_ reading: DailyReading, natal: [Planet: EclipticPosition]) -> some View {
        if let lead = reading.lead {
            Button { show(lead, natal: natal, reference: reading.reference) } label: {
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

    // MARK: Tun und Lassen

    private func hints(_ reading: DailyReading) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            hintRow(title: T("today.do"), hints: reading.dos)
            if !big { Hairline() }
            hintRow(title: T("today.dont"), hints: reading.donts)
            // Sonst steht der Knopf rechts in der Themenzeile.
            if big { moreTips }
        }
    }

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

    private func hintRow(title: String, hints: [DailyHint]) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            Text(title).font(InkFont.text(big ? 17 : 15, weight: .semibold)).foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: big ? nil : min(150, 98 * InkFont.scaled(15) / 15), alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(hints.prefix(showAllHints ? 3 : 1)) { hint in hintLine(hint) }
            }
        }
        .padding(.vertical, 6)
    }

    /// Ein Tipp; Antippen zeigt, aus welchem Winkel er kommt.
    private func hintLine(_ hint: DailyHint) -> some View {
        Button {
            withAnimation(ease) { openHint = openHint == hint.key ? nil : hint.key }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(T(hint.key)).font(InkFont.text(big ? 17 : 15)).foregroundStyle(Ink.ink)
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
