import SwiftUI
import SwiftData
import PhotoCore

/// Ein Sitz (oder eine andere Einrichtung) allein auf der Karte: Rose mit den guten Winden, seine Geruchsfahne und darunter das Blatt mit
/// Urteil, Lichtende, Winddrehung und den Knöpfen. Nachbarn und Grenze bleiben ausgeblendet, damit nichts verwechselt wird.
/// Läuft hier ein Ansitz, hat die Seite ein eigenes Bild: keine Rose, sondern wohin der Geruch jetzt zieht und wohin nach dem Drehen; darunter die
/// Dauer und als Haupttasten Sichtung und Abschuss.
struct SeatScreen: View {
    let seat: Facility
    let timeline: WindTimeline
    /// Gewählte Stunde der Karte, `nil` = jetzt.
    let hour: Date?
    /// Ein anderer Tag als heute, im Ansitz gewählt; `nil` = heute. Dann gilt alles hier für diesen Tag und kein Ansitz beginnt.
    let otherDay: Date?
    let near: Coord?
    let onEntry: (EntryKind, Coord?, UUID?) -> Void
    let onMove: () -> Void
    let onEdit: () -> Void

    @Environment(MapFocus.self) private var focus
    @Environment(CoreServices.self) private var core
    @Environment(SittingLog.self) private var sittings
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]
    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.revier") private var revierRaw = ""
    @AppStorage("map.rings") private var showRings = false
    /// Gemessene Höhe des Blatts: Die Rose steht mittig zwischen Kopf und Blatt.
    @State private var sheetHeight: CGFloat = 356
    /// Gemessene Höhe der Quellenzeile, in langen Sprachen zwei Zeilen: Die Rose hält Abstand davon.
    @State private var creditsHeight: CGFloat = SeatFrame.creditLine
    @State private var edge = FooterEdge()
    /// Vergessener Ansitz: erst nach dem Ende fragen.
    @State private var correcting: Sitting?
    /// Kam das Kartenbild an? `nil`, solange es noch geholt wird.
    @State private var hasMap: Bool?

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var lineColor: Color { kind == .standard ? AppRecipe.ink : .white }
    /// Auf Luftbildern die Nachtfarben: weiße Schrift mit dunklem Schein.
    private var markScheme: ColorScheme { kind == .standard ? scheme : .dark }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var isSeat: Bool { seat.kind.isSeat }
    private var day: WindTimeline { timeline.starting(at: hour) }
    private var slot: WindSlot? { day.now }
    private var outlook: SeatOutlook { day.outlook(good: good) }
    /// Sitz eines Mitjägers ohne Abo: ansehen ja, Urteil nein.
    private var isLocked: Bool { isSeat && GuestGate.locks(seat.sharedAt, hasAccess: core.purchases.hasAccess, now: focus.clock.now) }
    private var good: [WindDir] { GuestGate.winds(seat, hasAccess: core.purchases.hasAccess, now: focus.clock.now) }
    private var revier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Erste Stunde mit einer anderen Windrichtung: der weiße Zeiger an der Rose, beim laufenden Ansitz die gepunktete Fahne.
    private var turn: WindSlot? { isSeat ? day.turn : nil }
    /// Farbe von Fahne und „Dein Geruch“. Neben der Rose heißt Grün „guter Wind“, darum ist die Fahne eines passenden Sitzes dort grau (auf dem Luftbild
    /// weiß); knapp und unpassend behalten ihre Warnfarbe. Beim laufenden Ansitz ohne Rose trägt die Fahne immer das Urteil.
    private var scentColor: Color {
        if outlook.fit == .unknown { return lineColor }
        if outlook.fit == .good, !isRunningHere { return kind == .standard ? AppRecipe.muted : .white }
        return AppRecipe.flagColor(outlook.fit)
    }
    /// Dieselbe Farbe als Schrift, bei den Warnfarben der dunklere Ton.
    private var scentTextColor: Color {
        if outlook.fit == .unknown { return AppRecipe.ink }
        return outlook.fit == .good ? scentColor : AppRecipe.color(outlook.fit)
    }
    /// Der Sitz, zu dem „Passenden Sitz zeigen“ springt.
    private var better: Facility? {
        guard isSeat, outlook.fit == .borderline || outlook.fit == .bad else { return nil }
        return SeatRanking.best(facilities.filter { $0.kind.isSeat && $0.id != seat.id && $0.belongs(to: revier, known: reviere) && !GuestGate.locks($0.sharedAt, hasAccess: core.purchases.hasAccess, now: focus.clock.now) }, timeline: day, near: near)
    }

    var body: some View {
        GeometryReader { g in
            let top = g.safeAreaInsets.top
            let height = g.size.height + top + g.safeAreaInsets.bottom
            // Bliebe über dem Blatt kein Platz für die Rose, rollt die Seite, statt sie zu verdecken.
            let notes: [WindDir: String] = isSeat && !isRunningHere ? ringNotes : [:]
            let foot = creditsHeight + 16
            let isTight = SeatFrame.isTight(screen: height, headBottom: top + 88, sheet: sheetHeight, foot: foot, notes: notes, width: g.size.width)
            Group {
                if big || isTight {
                    // Karte und Blatt rollen zusammen. Bei sehr großer Schrift bleibt der Hauptknopf fest unten, sonst schnitte der Rand ihn an.
                    VStack(spacing: 0) {
                        ScrollView {
                            VStack(spacing: 0) {
                                // Bei sehr großer Schrift ein niedrigeres Bild: Das Urteil steht im ersten Blick.
                                picture(big ? largeFrame(g.size.width) : SeatFrame(width: g.size.width, rolling: top + 88, foot: foot, notes: notes),
                                        fade: top + (big ? 150 : 112))
                                    .overlay(alignment: .top) { head.padding(.top, top) }
                                    .overlay(alignment: .bottom) { credits.padding(.horizontal, 20).padding(.bottom, SeatFrame.overlap + 10) }
                                sheet.padding(.bottom, big ? 40 : max(g.safeAreaInsets.bottom, 16)).jkSheet()
                                    .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { sheetHeight = $0 }
                                    .padding(.top, -SeatFrame.overlap)
                            }
                            .jkEnds(edge)
                        }
                        if big, isSeat, !isRunningHere {
                            beginButton
                                .padding(.horizontal, 20)
                                .padding(.top, 10)
                                .padding(.bottom, max(g.safeAreaInsets.bottom, 12))
                                .jkFooter(edge)
                        }
                    }
                    .background(AppRecipe.page)
                } else {
                    let frame = SeatFrame(width: g.size.width, screen: height, headBottom: top + 88, sheet: sheetHeight, foot: foot, notes: notes)
                    ZStack(alignment: .bottom) {
                        VStack(spacing: 0) {
                            picture(frame, fade: top + 112)
                            Spacer(minLength: 0)
                        }
                        credits.padding(.horizontal, 20).padding(.bottom, sheetHeight + 10)
                        sheet
                            .padding(.bottom, max(g.safeAreaInsets.bottom, 16))
                            .jkSheet()
                            .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { sheetHeight = $0 }
                    }
                    .background(AppRecipe.page)
                }
            }
            .frame(height: height)
            .ignoresSafeArea()
            .overlay(alignment: .top) { if !big && !isTight { head } }
        }
        .accessibilityAction(.escape) { close() }
        .sheet(item: $correcting) { item in
            SittingSheet(sitting: item) { start, end in
                sittings.correct(item.id, start: start, end: end)
                showLog()
            } onDelete: {
                sittings.remove(item.id)
            }
        }
    }

    private func close() { focus.seatID = nil }

    /// Beim laufenden Ansitz ohne Rose noch niedriger, damit „Abschuss“ nicht unten angeschnitten ist.
    private func largeFrame(_ width: CGFloat) -> SeatFrame {
        // Zwei Quellenzeilen brauchen mehr Platz unter der Rose.
        let more = creditsHeight - SeatFrame.creditLine
        return isRunningHere ? SeatFrame(width: width, height: 450, mid: 290, ring: 84) : SeatFrame(width: width, height: 520 + more, mid: 312, ring: 84)
    }

    // MARK: Karte

    /// Kartenbild, Kreise, Fahne, Rose und Sitz rechnen alle mit derselben Abbildung (`SeatFrame.map`). Früher lag die Rose über einer
    /// laufenden Karte und fragte sie, wo der Sitz gerade steht; auf zwei Geräten stand er dadurch am falschen Ort.
    private func picture(_ frame: SeatFrame, fade: CGFloat) -> some View {
        let map = frame.map(around: seat.coord)
        return ZStack(alignment: .topLeading) {
            // Immer die blasse Karte, auch in sehr großer Schrift: Auf kräftigem Wald stünden Rose und Fahne Grün auf Grün.
            MapImage(fit: map, size: frame.size, kind: kind, isCalm: true) { hasMap = $0 }
            // Das Luftbild tritt gleichmäßig zurück wie die blasse Karte: Buchstaben, Fahne und Rose bleiben auch über Wald klar.
            if kind != .standard { Color.black.opacity(0.32) }
            Canvas { ctx, _ in
                guard isSeat else { return }
                if showRings {
                    for meters in SeatFrame.circles {
                        let r = map.length(meters: meters)
                        let circle = Path(ellipseIn: CGRect(x: frame.mid.x - r, y: frame.mid.y - r, width: 2 * r, height: 2 * r))
                        ctx.stroke(circle, with: .color(lineColor.opacity(0.4)), lineWidth: 1)
                    }
                }
                if let slot {
                    let room = isRunningHere ? reach(frame, fade) : frame.ring - 8
                    // Endet 4 Punkte vor der Rose; beim laufenden Ansitz gibt es keine, dort hat sie ihre echte Länge.
                    let length = min(map.length(meters: ScentFlag.length(slot.strength)), room)
                    if isRunningHere, let turn {
                        // Nach dem Drehen: nur der Umriss, gepunktet heißt überall „noch nicht“.
                        let shape = WindArt.shape(at: frame.mid, length: min(map.length(meters: ScentFlag.length(turn.strength)), room), bearing: turn.direction.scentDegrees)
                        let fit = WindFit.rate(wind: turn.direction, good: good)
                        ctx.fill(shape, with: .color(AppRecipe.page.opacity(0.35)))
                        ctx.stroke(shape, with: .color(fit == .unknown ? lineColor : AppRecipe.flagColor(fit)),
                                   style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round, dash: [0.1, 5.5]))
                    }
                    WindArt.plume(ctx, at: frame.mid, length: length, bearing: slot.direction.scentDegrees, color: scentColor, lineWidth: 1.6)
                }
            }
            .environment(\.colorScheme, markScheme)
            // Nachts scheinen Apples helle Ortsnamen durch die lange Fahne des laufenden Ansitzes, statt darunter zu verschwinden.
            .blendMode(isRunningHere && kind == .standard && scheme == .dark ? .lighten : .normal)
            Group {
                marks(frame, map).position(frame.mid)
                if isRunningHere { times(frame, map, reach(frame, fade)) }
            }
            .environment(\.colorScheme, markScheme)
        }
        .frame(width: frame.size.width, height: frame.size.height)
        .overlay(alignment: .top) {
            let drawn: [Gradient.Stop] = [.init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page.opacity(0.92), location: 0.72),
                                          .init(color: AppRecipe.page.opacity(0), location: 1)]
            LinearGradient(stops: kind == .standard ? drawn : HeadFade.stops, startPoint: .top, endPoint: .bottom)
                .frame(height: kind == .standard ? fade : fade + 28)
        }
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenPicture)
    }

    /// Beim laufenden Ansitz sagt nur das Bild, wohin der Wind dreht; vorgelesen steht es darum dabei.
    private var spokenPicture: String {
        guard let slot else { return seat.kind.title }
        if otherDay != nil { return windLine + ", " + outlook.fit.title }
        let now = [WindText.spoken(slot.direction, slot.strength), SeatText.source(slot), outlook.fit.title].compactMap { $0 }.joined(separator: ", ")
        guard isRunningHere, let turn else { return now }
        return now + ", " + SeatText.hour(turn.date) + ": " + WindText.spoken(turn.direction, turn.strength) + ", " + WindFit.rate(wind: turn.direction, good: good).title
    }

    /// So lang darf eine Fahne ohne Rose sein: bis kurz unter den Kopf, seitlich mit Platz für die Uhrzeit.
    private func reach(_ frame: SeatFrame, _ fade: CGFloat) -> CGFloat {
        max(min(frame.mid.y - fade - 4, frame.size.width / 2 - 44, 168), 60)
    }

    /// „jetzt“ an der Spitze der Fahne, „16 Uhr“ im Umriss der späteren oder, wo er dort die Punkte berührte, daneben. Dreht der Wind nicht, steht nichts da.
    @ViewBuilder private func times(_ frame: SeatFrame, _ map: RevierFit, _ room: CGFloat) -> some View {
        if let slot, let turn {
            let now = min(map.length(meters: ScentFlag.length(slot.strength)), room) + 14
            let later = min(map.length(meters: ScentFlag.length(turn.strength)), room)
            let nowText = notes[slot.direction] ?? "", laterText = notes[turn.direction] ?? ""
            time(nowText, at: WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: now, bearing: slot.direction.scentDegrees), frame)
            time(laterText, at: SeatFrame.laterLabel(length: later, box: box(laterText), bearing: turn.direction.scentDegrees, away: slot.direction.scentDegrees), frame)
        }
    }

    private var timeSize: CGFloat { big ? 20 : 16 }

    private func box(_ text: String) -> CGSize {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: timeSize, weight: .semibold)])
    }

    /// `offset`: Mitte der Schrift, vom Sitz aus.
    private func time(_ text: String, at offset: CGPoint, _ frame: SeatFrame) -> some View {
        let half = box(text).width / 2 + 10
        return Text(text).font(.system(size: timeSize, weight: .semibold)).foregroundStyle(AppRecipe.ink).lineLimit(1).fixedSize()
            .modifier(Halo())
            .position(x: min(max(frame.mid.x + offset.x, half), frame.size.width - half), y: frame.mid.y + offset.y)
    }

    /// Quellen von Karte und Wind auf der Karte, knapp über dem Blatt; in langen Sprachen untereinander.
    private var credits: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                mapCredit
                Spacer(minLength: 0)
                weatherCredit
            }
            VStack(alignment: .leading, spacing: 4) {
                weatherCredit
                mapCredit
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // Eine Zeile auch bei sehr großer Schrift, sonst läge sie über der Windrose.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { creditsHeight = max($0, SeatFrame.creditLine) }
        .modifier(Halo())
        .environment(\.colorScheme, markScheme)
    }

    /// Herkunft des Kartenbilds; kam keines an, steht statt des Hinweises da, dass es fehlt.
    @ViewBuilder private var mapCredit: some View {
        if hasMap == true {
            MapCredit(isStrong: kind != .standard)
        } else if hasMap == false {
            Text(T("map.missing")).jk(13).foregroundStyle(AppRecipe.ink).lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    @ViewBuilder private var weatherCredit: some View {
        if isSeat, slot?.isApple == true { WeatherCredit(isStrong: kind != .standard) }
    }

    /// Rose, Entfernungen und Zeichen, alle um denselben Mittelpunkt.
    private func marks(_ frame: SeatFrame, _ map: RevierFit) -> some View {
        ZStack {
            if isSeat {
                if showRings {
                    let bearing = SeatFrame.labelBearing(slot?.direction)
                    ForEach(SeatFrame.circles, id: \.self) { meters in
                        let p = WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: map.length(meters: meters), bearing: bearing)
                        Text(meters == SeatFrame.circles.last ? "\(Int(meters))\u{00A0}m" : "\(Int(meters))")
                            .font(.system(size: 11, weight: .medium)).foregroundStyle(AppRecipe.ink).modifier(Halo())
                            .offset(x: p.x, y: p.y)
                    }
                }
                if !isRunningHere {
                    // Auf Luftbildern nur der Schein der Buchstaben: Dort wäre der Grund ein fleckiger Hof.
                    if kind == .standard { letterGround(frame.ring) }
                    WindRing(good: good, wind: slot?.direction, radius: frame.ring, labels: .main, labelSize: big ? 20 : kind == .standard ? 15 : 16,
                             later: turn?.direction, notes: ringNotes, reach: frame.size.width / 2 - 8, isStrong: kind != .standard)
                        .modifier(Halo())
                }
                if !big, !isRunningHere, let bearing = goodWindBearing(frame.ring) {
                    let p = WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: frame.ring * 0.63, bearing: bearing)
                    Text(T("seat.goodWind")).font(.system(size: 15, weight: .semibold)).foregroundStyle(AppRecipe.good)
                        .multilineTextAlignment(.center).lineLimit(2).frame(width: 62).modifier(Halo())
                        .offset(x: p.x, y: p.y)
                }
                if !big, !isRunningHere, frame.ring >= 96, let slot {
                    let bearing = SeatFrame.scentLabel(slot.direction.scentDegrees, beside: goodWindBearing(frame.ring))
                    let p = WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: frame.ring * 0.6, bearing: bearing)
                    // In der Farbe der Fahne, neben der es steht.
                    Text(T("welcome.scent")).font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(scentTextColor)
                        .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8).frame(width: 62).modifier(Halo())
                        .offset(x: p.x, y: p.y)
                }
                // Das Urteil steht groß im Blatt; am Zeichen genügt die Farbe. Ohne Urteil in Worten bliebe der Haken dran.
                SeatPin(fit: outlook.fit, radius: isRunningHere ? 27 : 22, showsMark: false)
            } else {
                Circle().fill(AppRecipe.page).overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: 3)).frame(width: 22, height: 22)
            }
        }
        .fixedSize()
        .allowsHitTesting(false)
    }

    /// Weicher Grund unter den Buchstaben außen am Kranz: Dort stünden sonst Apples Ortsnamen dicht an „W“ oder „NO“.
    private func letterGround(_ ring: CGFloat) -> some View {
        let edge = ring + (big ? 58 : 46), calm = AppRecipe.page.opacity(0.78), clear = AppRecipe.page.opacity(0)
        let stops: [Gradient.Stop] = [
            .init(color: clear, location: (ring - 2) / edge), .init(color: calm, location: (ring + 6) / edge),
            .init(color: calm, location: (ring + 30) / edge), .init(color: clear, location: 1)
        ]
        return Circle()
            .fill(RadialGradient(stops: stops, center: .center, startRadius: 0, endRadius: edge))
            .frame(width: 2 * edge, height: 2 * edge)
    }

    /// Wo „guter Wind“ in der Rose steht; `nil` = kein Platz, dann erklärt eine Zeile im Blatt den grünen Bogen.
    private func goodWindBearing(_ ring: CGFloat) -> Double? {
        let font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        let widest = T("seat.goodWind").split(separator: " ").map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        guard ring >= 96, widest <= 60 else { return nil }
        return SeatFrame.labelInArc(good: good, wind: slot?.direction, later: turn?.direction)
    }

    /// „Wind jetzt“ und „Wind 16 Uhr“ an den Zeigern der Rose; ein älterer Wert nennt seine Uhrzeit.
    private var ringNotes: [WindDir: String] {
        guard let slot else { return [:] }
        var result = [slot.direction: SeatText.pointer(slot)]
        if let turn { result[turn.direction] = T("seat.wind.at", SeatText.hour(turn.date)) }
        return result
    }

    /// „jetzt“ und „16 Uhr“ an den beiden Fahnen des laufenden Ansitzes. Dreht der Wind nicht, gibt es nur eine und nichts zu erklären.
    private var notes: [WindDir: String] {
        guard let slot, let turn else { return [:] }
        return [slot.direction: SeatText.tip(slot), turn.direction: SeatText.tip(turn)]
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(seat.name).jk(28, .semibold).foregroundStyle(AppRecipe.ink)
                    .lineLimit(big ? 2 : 1).minimumScaleFactor(0.7)
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(.isHeader)
                Text(isSeat ? windLine : seat.kind.title).jk(17).foregroundStyle(AppRecipe.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            moreMenu
            Button(action: close) { RoundIcon(symbol: "xmark", floats: kind != .standard) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
        .padding(.top, 2)
        .padding(.horizontal, 20)
    }

    private var windLine: String { SeatText.windLine(slot, day: otherDay) }

    // MARK: Blatt

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isRunningHere, let running = sittings.running { runningPart(running) } else { restingPart }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var restingPart: some View {
        if isSeat, let later = SeatText.later(outlook) {
            // Die Antwort zuerst: ab wann. Dass es jetzt noch nicht so weit ist, steht gleich darunter mit Zeichen und Farbe.
            Text(later).jk(30, .semibold).foregroundStyle(AppRecipe.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            FitLabel(fit: outlook.fit, text: SeatText.atPresent(outlook.fit, slot: slot), size: 17).padding(.top, 4)
        } else if isSeat {
            // Die Uhrzeit groß; dass dann das Büchsenlicht endet, steht in der Zeile darunter.
            FitLabel(fit: outlook.fit, text: SeatText.now(outlook) ?? seat.kind.title, size: SeatText.now(outlook) == nil ? 24 : 30)
                .accessibilityAddTraits(.isHeader)
        } else {
            Text(seat.kind.title).jk(24, .semibold).foregroundStyle(AppRecipe.ink)
        }
        // Sehr große Schrift: Der Hauptknopf steht fest am unteren Rand.
        if big, isSeat { runningElsewhere.padding(.top, 14) }
        Group {
            if let lightLine { lightLine.jk(17).padding(.top, big ? 14 : 5) }
            if let restingLine { Text(restingLine).jk(17).foregroundStyle(AppRecipe.ink).padding(.top, 2) }
            if isSeat, !good.isEmpty, big || goodWindBearing(SeatFrame.maxRing) == nil { legend.padding(.top, 10) }
        }
        .fixedSize(horizontal: false, vertical: true)
        if isLocked {
            Button(T("share.offer")) { focus.showsPremium = true }.buttonStyle(JKQuietStyle(minHeight: 46)).padding(.top, 10)
        }
        middle
        if isSeat {
            VStack(alignment: .leading, spacing: 10) {
                entryPair { kind in entryButton(kind).buttonStyle(JKQuietStyle(minHeight: big ? 60 : 44)) }
                if !big {
                    runningElsewhere
                    beginButton
                }
            }
            .padding(.top, 14)
        } else {
            Button(T("seat.sighting")) { onEntry(.sighting, seat.coord, nil) }.buttonStyle(.jkPrimary).padding(.top, 14)
        }
    }

    /// Laufender Ansitz: Dauer und Licht, ob es noch passt, dann eintragen. Beenden braucht man einmal, darum steht es leise darunter.
    @ViewBuilder private func runningPart(_ running: Sitting) -> some View {
        RunningSittingHead(sitting: running, place: seat.coord)
        if outlook.fit != .unknown {
            FitLabel(fit: outlook.fit, text: SeatText.headline(outlook), size: 17).padding(.top, 14)
            if outlook.fit != .good, let line {
                Text(line).jk(15).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
            }
        }
        entryPair { kind in entryButton(kind).buttonStyle(.jkPrimary) }.padding(.top, 18)
        Button(action: toggleSitting) {
            Text(T("sitting.finish")).jk(16, .semibold).foregroundStyle(AppRecipe.ink)
                .frame(maxWidth: .infinity, minHeight: big ? 60 : 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 6)
    }

    /// Eine Zeile zwischen Urteil und Knöpfen: der bessere Sitz, sonst der jüngste Eintrag von hier.
    @ViewBuilder private var middle: some View {
        if let better {
            betterRow(better).padding(.top, 14)
        } else if let last {
            JKLine().padding(.top, 14)
            lastRow(last)
        }
    }

    /// „16:59, noch 2 Std. 53 Min.“, nur wenn der Sitz bis dahin passt.
    private var lightLine: Text? {
        guard isSeat, outlook.fitsToTheEnd, let end = outlook.goodUntil else { return nil }
        let left = T("sit.remaining", end.timeIntervalSince(focus.clock.now).hoursMinutes)
        let until = Text(T("light.until", end.clock)).foregroundStyle(AppRecipe.ink)
        let rest = Text(", " + left + " (" + T("sit.guide") + ")").foregroundStyle(AppRecipe.muted)
        return until + rest
    }

    /// Kleiner Kranz wie oben: Was dort grün ist, passt.
    private var legend: some View {
        HStack(alignment: .center, spacing: 12) {
            WindRing(good: good, wind: nil, radius: 10, width: 5, labels: .none)
            Text(T("seat.legend", orList(good.map(\.title)))).jk(15).foregroundStyle(AppRecipe.ink)
        }
        .accessibilityElement(children: .combine)
    }

    private var line: String? {
        guard isSeat else { return seat.lastCheck.map { T("seat.checkedOn", $0.shortDay) } }
        if isLocked { return T("share.locked") }
        return SeatText.advice(outlook, good: good, wind: slot?.direction, turn: turn)
    }

    /// Steht „Passt ab“ schon groß darüber, sagt die Zeile nur noch, welcher Wind fehlt.
    private var restingLine: String? {
        guard isSeat, SeatText.later(outlook) != nil else { return line }
        return SeatText.advice(outlook, good: good, wind: slot?.direction, turn: turn, tellsWhen: false)
    }

    /// Der jüngste Eintrag von hier.
    private struct LastEntry {
        let species: Species
        let title: String
        let date: Date
        var weight: Double?
    }

    private var last: LastEntry? {
        let harvest = harvests.first { $0.facilityID == seat.id }, sighting = sightings.first { $0.facilityID == seat.id }
        if let sighting, harvest.map({ $0.date < sighting.date }) ?? true {
            return LastEntry(species: sighting.species, title: T("log.sighting.title", sighting.count, sighting.species.title), date: sighting.date)
        }
        return harvest.map { LastEntry(species: $0.species, title: $0.entryTitle, date: $0.date, weight: $0.weightKg) }
    }

    /// Trittsiegel, Name, Tag und Gewicht. Kein Pfeil: Die Zeile öffnet nichts.
    private func lastRow(_ entry: LastEntry) -> some View {
        HStack(spacing: 12) {
            if !big {
                TrackIcon(species: entry.species, size: 27).frame(width: 44, height: 44).background(AppRecipe.soft, in: Circle())
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(entry.title).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                Text(T("seat.last.here", entry.date.longDay)).jk(15).foregroundStyle(AppRecipe.muted)
                if big, let weight = entry.weight { Text(T("form.kg", WeightInput.text(weight))).jk(17).foregroundStyle(AppRecipe.ink) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if !big, let weight = entry.weight { Text(T("form.kg", WeightInput.text(weight))).jk(17).monospacedDigit().foregroundStyle(AppRecipe.ink) }
        }
        .frame(minHeight: 68)
        .accessibilityElement(children: .combine)
    }

    // MARK: Ansitz und Einträge

    private var isRunningHere: Bool { otherDay == nil && sittings.running?.seatID == seat.id }

    private func showLog() {
        focus.logPart = .sittings
        focus.seatID = nil
        focus.tab = "log"
    }

    private func toggleSitting() {
        let now = ScreenshotSupport.now
        // Ein vergessener Ansitz bekommt sein Ende von Hand, auch wenn man hier einen neuen beginnen will.
        if let running = sittings.running, sittings.isForgotten(now: now) { correcting = running; return }
        Haptics.success()
        if isRunningHere {
            sittings.finish(at: now)
            showLog()
        } else {
            sittings.begin(seatID: seat.id, name: seat.name, revierID: seat.revierID, at: now)
        }
    }

    /// Läuft anderswo ein Ansitz, steht hier wo.
    @ViewBuilder private var runningElsewhere: some View {
        if otherDay == nil, let running = sittings.running {
            Text(T("sitting.elsewhere", running.seatName, running.startText())).jk(15).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Ansitz beginnen“. An einem anderen Tag führt der Knopf zurück zu heute.
    @ViewBuilder private var beginButton: some View {
        if otherDay != nil {
            Button(T("seat.today")) { focus.open(seat.id) }.buttonStyle(.jkPrimary)
        } else {
            Button(T(sittings.running == nil ? "sitting.begin" : "sitting.switch"), action: toggleSitting).buttonStyle(.jkPrimary)
        }
    }

    /// Abschuss und Sichtung nebeneinander, bei sehr großer Schrift untereinander.
    private func entryPair(@ViewBuilder _ button: (EntryKind) -> some View) -> some View {
        let layout = big ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            button(.harvest)
            button(.sighting)
        }
    }

    private func entryButton(_ kind: EntryKind) -> some View {
        Button { onEntry(kind, seat.coord, seat.id) } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus").accessibilityHidden(true)
                Text(kind.title).lineLimit(1).minimumScaleFactor(0.7)
            }
        }
    }

    /// Der bessere Sitz mit Rose, Name und Urteil statt eines schwarzen Knopfs: Man sieht vor dem Tippen, wohin es geht.
    private func betterRow(_ better: Facility) -> some View {
        Button { Haptics.tap(); focus.open(better.id, on: otherDay) } label: {
            HStack(spacing: 14) {
                if !big {
                    ZStack {
                        WindRing(good: better.goodWinds, wind: slot?.direction, radius: 21, width: 5, labels: .none)
                        SeatIcon(size: 22, line: 1.9).foregroundStyle(AppRecipe.ink)
                    }
                    .frame(width: 50, height: 50)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("seat.showBetter")).jk(13, .medium).foregroundStyle(AppRecipe.muted)
                    Text(better.name).jk(18, .semibold).foregroundStyle(AppRecipe.ink)
                    FitLabel(fit: .good, text: SeatText.state(day.outlook(good: better.goodWinds)))
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").jk(15, .medium).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
            .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(AppRecipe.flagGood, lineWidth: 2) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var moreMenu: some View {
        Menu {
            if isRunningHere { Button(role: .destructive) { sittings.discard() } label: { Label(T("sitting.discard"), systemImage: "trash") } }
            if isSeat { Toggle(isOn: $showRings) { Label(T("seat.rings"), systemImage: "circle.circle") } }
            Button(action: onMove) { Label(T("move.button"), systemImage: "arrow.up.and.down.and.arrow.left.and.right") }
            Button(action: onEdit) { Label(T("facility.edit"), systemImage: "pencil") }
        } label: {
            RoundIcon(symbol: "ellipsis", floats: kind != .standard)
        }
        .accessibilityLabel(T("seat.more"))
    }
}

/// Maße der Sitzansicht: wo der Sitz im Bild steht und wie groß die Rose ist. Der Maßstab hängt nur daran, nie an einer laufenden Karte.
struct SeatFrame: Equatable {
    static let maxRing: CGFloat = 112
    /// Kleiner wird die Rose nicht; reicht auch das nicht, rollt die Seite.
    static let minRing: CGFloat = 60
    /// Höhe einer Quellenzeile über dem Blatt.
    static let creditLine: CGFloat = 14
    /// So weit reicht das Bild unter die runden Ecken des Blatts.
    static let overlap: CGFloat = 30
    /// Entfernungskreise in Metern.
    static let circles = [100.0, 200.0, 300.0]

    let size: CGSize
    let mid: CGPoint
    /// Halbmesser der Rose.
    let ring: CGFloat

    init(width: CGFloat, height: CGFloat, mid: CGFloat, ring: CGFloat) {
        size = CGSize(width: width, height: height)
        self.mid = CGPoint(x: width / 2, y: mid)
        self.ring = ring
    }

    /// Mittig zwischen Kopf und Blatt; auf kleinen iPhones schrumpft die Rose, statt unter das Blatt zu geraten.
    /// `foot`: Platz für die Quellenzeile knapp über dem Blatt. `notes`: Worte an den Zeigern der Rose („Wind jetzt“).
    init(width: CGFloat, screen: CGFloat, headBottom: CGFloat, sheet: CGFloat, foot: CGFloat = 0, notes: [WindDir: String] = [:]) {
        let free = max(screen - sheet - headBottom - foot, 0)
        func outside(_ ring: CGFloat) -> (above: CGFloat, below: CGFloat) {
            (Self.outside(notes, above: true, ring: ring, width: width), Self.outside(notes, above: false, ring: ring, width: width))
        }
        var ring = Self.maxRing, words = outside(Self.maxRing)
        while ring > Self.minRing, 2 * ring + words.above + words.below > free {
            ring = max(ring - 0.5, Self.minRing)
            words = outside(ring)
        }
        let spare = max(free - 2 * ring - words.above - words.below, 0)
        self.init(width: width, height: max(screen - sheet + Self.overlap, headBottom + 2 * ring), mid: headBottom + words.above + ring + spare / 2, ring: ring)
    }

    /// So viel Platz brauchen Buchstaben und Worte außen am Kranz, darüber oder darunter: Sonst läge „Wind jetzt“ auf der Quellenzeile.
    static func outside(_ notes: [WindDir: String], above: Bool, ring: CGFloat, width: CGFloat) -> CGFloat {
        let usual: CGFloat = 30
        let straight: WindDir = above ? .n : .s
        // Zeiger, Buchstabe und Zeile stehen genau übereinander.
        if notes[straight] != nil { return 48 }
        let sides: [WindDir] = above ? [.ne, .nw] : [.se, .sw]
        let words: [String] = sides.compactMap { notes[$0] }
        guard !words.isEmpty else { return usual }
        // Wie `WindRing` an den Schrägen setzt: Was dort nicht bis zum Bildrand passt, bekommt eine zweite Zeile.
        let free = width / 2 - (ring + 25) * 0.71 - 17
        let font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        let isSplit = words.contains { ($0 as NSString).size(withAttributes: [.font: font]).width > free }
        let line: CGFloat = isSplit ? 17 : 0
        return max(44 + line - ring * 0.29, usual)
    }

    /// Maße der rollenden Seite auf kleinen iPhones: Die Rose behält ihren Platz, das Blatt folgt darunter.
    init(width: CGFloat, rolling headBottom: CGFloat, foot: CGFloat = 30, notes: [WindDir: String] = [:]) {
        let ring: CGFloat = 84
        let above = Self.outside(notes, above: true, ring: ring, width: width), below = Self.outside(notes, above: false, ring: ring, width: width)
        self.init(width: width, height: headBottom + 2 * ring + above + below + foot + Self.overlap, mid: headBottom + above + ring, ring: ring)
    }

    /// Zwischen Kopf und Blatt ist weniger Platz, als die kleinste Rose mit ihren Worten braucht.
    static func isTight(screen: CGFloat, headBottom: CGFloat, sheet: CGFloat, foot: CGFloat = 30, notes: [WindDir: String] = [:], width: CGFloat = 375) -> Bool {
        let above = outside(notes, above: true, ring: minRing, width: width), below = outside(notes, above: false, ring: minRing, width: width)
        return screen - headBottom - sheet - foot < 2 * minRing + above + below
    }

    /// Wo die Uhrzeit der späteren Fahne steht, vom Sitz aus: in ihrem gepunkteten Umriss, wenn sie dort ringsum frei ist, sonst daneben auf der Seite,
    /// die der jetzigen Fahne (`away`) abgewandt ist.
    static func laterLabel(length: CGFloat, box: CGSize, bearing: Double, away: Double) -> CGPoint {
        let a = bearing * .pi / 180, sine = CGFloat(abs(sin(a))), cosine = CGFloat(abs(cos(a)))
        // Halbe Ausdehnung der Schrift längs und quer zur Fahne.
        let along = (box.width * sine + box.height * cosine) / 2, across = (box.width * cosine + box.height * sine) / 2
        let slope = CGFloat(tan(ScentFlag.halfAngle * .pi / 180)), middle = length * 0.66
        if across + 5 <= (middle - along) * slope { return WindArt.place(CGPoint(x: 0.66, y: 0), from: .zero, length: length, bearing: bearing) }
        let turn = (away - bearing + 540).truncatingRemainder(dividingBy: 360) - 180
        // Quer positiv heißt im Uhrzeigersinn.
        let side: CGFloat = turn > 0 ? -1 : 1
        let beside = length * 0.26 + across + 8
        return WindArt.place(CGPoint(x: 0.7, y: side * beside / max(length, 1)), from: .zero, length: length, bearing: bearing)
    }

    /// Wo „Dein Geruch“ in der Rose steht: neben der Fahne, auf der Seite, die weiter von „guter Wind“ weg ist.
    static func scentLabel(_ scent: Double, beside good: Double?) -> Double {
        let sides = [scent + 60, scent - 60].map { ($0 + 360).truncatingRemainder(dividingBy: 360) }
        guard let good else { return sides[0] }
        func distance(_ a: Double) -> Double { abs((a - good + 540).truncatingRemainder(dividingBy: 360) - 180) }
        return distance(sides[1]) > distance(sides[0]) + 1 ? sides[1] : sides[0]
    }

    /// Richtung, in der „guter Wind“ innen am grünen Bogen steht: möglichst in der Mitte des längsten zusammenhängenden Bogens, aber weder auf einem
    /// Zeiger noch auf der Fahne. `nil` bei nur einer Richtung oder wenn nichts frei ist.
    static func labelInArc(good: [WindDir], wind: WindDir?, later: WindDir?) -> Double? {
        let all = WindDir.allCases
        // Längster Bogen: von jeder Richtung aus zählen, wie viele im Uhrzeigersinn folgen.
        let runs = all.indices.filter { good.contains(all[$0]) }.map { start in
            (start: start, count: all.indices.prefix { good.contains(all[(start + $0) % all.count]) }.count)
        }
        guard let run = runs.max(by: { $0.count < $1.count }), run.count >= 2 else { return nil }
        let middle = all[run.start].degrees + Double(run.count - 1) * 22.5
        let reach = Double(run.count) * 22.5 - 15
        func distance(_ a: Double, _ b: Double) -> Double { abs((a - b + 540).truncatingRemainder(dividingBy: 360) - 180) }
        let pointers = [wind, later].compactMap { $0?.degrees }
        for step in stride(from: 0.0, through: reach, by: 7.5) {
            for bearing in [middle + step, middle - step] {
                let isFree = pointers.allSatisfy { distance(bearing, $0) >= 15 } && (wind.map { distance(bearing, $0.scentDegrees) >= 50 } ?? true)
                if isFree { return (bearing + 360).truncatingRemainder(dividingBy: 360) }
            }
        }
        return nil
    }

    /// Eine Abbildung für Kartenbild, Grenze, Kreise und Fahne; der Sitz liegt immer genau auf `mid`. 300 m reichen bis kurz vor die Rose.
    func map(around seat: Coord) -> RevierFit { RevierFit(around: seat, meters: 300, radius: ring * 0.78, mid: mid) }

    /// Die Zahlen an den Kreisen stehen schräg unten, wo weder Fahne noch Windzeiger liegen.
    static func labelBearing(_ wind: WindDir?) -> Double { wind == .se || wind == .nw ? 225 : 135 }
}
