import SwiftUI
import PhotoCore

/// Aufzeichnen: auf einer Hausrunde das Rennen gegen dich auf der Form der Runde, darunter der Abstand zur Bestzeit groß,
/// Zeit · Tempo · Strecke, Pause und Ende durch Halten (verhindert versehentliches Beenden in der Tasche).
/// Pausiert sieht auf einen Blick anders aus: blasse Strecke, und statt der Zahl steht das Wort.
struct RecordView: View {
    let onClose: (Recording?) -> Void
    @Environment(Recorder.self) private var rec
    @Environment(CoreServices.self) private var core
    @State private var holding = false
    @State private var confirmDiscard = false
    @State private var showsPlus = false
    /// Schriftgröße des iPhones, vor der Begrenzung unten: Bei den größten Stufen bleibt weniger stehen, das aber in mindestens 20 pt.
    @Environment(\.dynamicTypeSize) private var typeSize
    private var big: Bool { typeSize.isAccessibilitySize }
    /// Werte in Zeilen statt in drei Spalten, damit keine Zahl schrumpft oder abgeschnitten wird.
    private var stacked: Bool { typeSize >= .xLarge }
    private func small(_ size: CGFloat, medium: Bool = false) -> Font {
        big ? S.fixed(20, medium: medium) : S.text(size, weight: medium ? .medium : .regular)
    }
    /// „Seerunde erkannt“ steht nur kurz da.
    @State private var showsRecognized = false
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var page = CGSize.zero
    /// Kleines iPhone oder Anzeige „Größerer Text“.
    private var isLow: Bool { page.height > 0 && page.height < 700 }

    /// Vergleich mit der Bestzeit ist frei (Plus oder Beispieldaten).
    private var compares: Bool { core.comparesBest }
    private var isPaused: Bool { rec.phase == .paused || rec.phase == .autoPaused }
    /// Mit Vergleich ist der Abstand die Hauptzahl, sonst die Zeit.
    private var showsGap: Bool { rec.target != nil && compares && rec.gap != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
            if showsRecognized, let target = rec.target {
                Text(T("rec.recognized", target.name)).font(S.text(15, weight: .medium)).foregroundStyle(S.ac)
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(Capsule().fill(S.tint))
                    .transition(.opacity)
            }
            if rec.isBlocked { LocationHint(reduced: rec.access == .reduced, running: rec.isActive).padding(.top, 10) }
            if let target = rec.target, showsGap, let gap = rec.gap {
                // Die Runde steht nah am Kopf; was an Höhe übrig ist, teilt sich vor und nach der großen Zahl.
                Spacer(minLength: 0).frame(maxHeight: 28)
                race(raceShape(target.shape), best: rec.bestDistance)
                Spacer(minLength: 4)
                Group { if isPaused { pausedWords(gap) } else { gapWords(gap) } }.frame(maxWidth: .infinity)
            } else {
                if let target = rec.target, !compares || rec.isUnsure {
                    // Ohne Plus oder ohne sicheren Startort: dieselbe Runde an derselben Stelle, mit dem eigenen Punkt, ohne Bestzeit.
                    Spacer(minLength: 0).frame(maxHeight: 28)
                    race(raceShape(target.shape), best: nil)
                }
                Spacer(minLength: 4)
                time
            }
            Spacer(minLength: 4)
            metrics
            controls.padding(.top, isLow || stacked ? 14 : 26)
        }
        .animation(still ? nil : .easeInOut(duration: 0.2), value: isPaused)
        .padding(.horizontal, 16)
        .padding(.bottom, isLow ? 10 : 0)
        // Ein Blick beim Laufen: Alles bleibt ohne Scrollen auf einem Bildschirm. Die wichtigste Zahl ist schon 104 Punkt groß,
        // deshalb wachsen die übrigen Texte nur bis zur letzten normalen Stufe mit.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        // Immer genau so groß wie der Bildschirm: Sonst maß eine zu hohe Seite sich selbst und hielt das kleine iPhone für ein großes.
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .hrScreen()
        .onGeometryChange(for: CGSize.self) { $0.size } action: { page = $0 }
        .onChange(of: isPaused) { _, now in
            if now, rec.isActive { AccessibilityNotification.Announcement(T("live.paused")).post() }
        }
        .fullScreenCover(isPresented: $showsPlus) { PlusView() }
        .task(id: rec.recognizedLive) {
            // Nicht nach dem Fortsetzen einer alten Einheit und nicht im Beispielbild.
            guard rec.recognizedLive, !rec.isDemo else { return }
            withAnimation { showsRecognized = true }
            try? await Task.sleep(for: .seconds(5))
            withAnimation { showsRecognized = false }
        }
        .confirmationDialog(T("rec.short"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("rec.discard"), role: .destructive) {
                rec.discard()
                onClose(nil)
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: Teile

    private var topBar: some View {
        HStack(spacing: 2) {
            Button { onClose(nil) } label: {
                Image(systemName: "chevron.down").font(.system(size: 18, weight: .bold)).foregroundStyle(S.ink)
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Der Pfeil ist bündig, die Fläche zum Tippen ragt nach links hinaus.
            .padding(.leading, -13)
            .accessibilityLabel(T("rec.minimize"))
            Text(rec.target?.name ?? rec.sport.title).font(big ? S.fixed(22, medium: true) : S.text(17, weight: .medium)).foregroundStyle(S.ink).lineLimit(1)
            Spacer(minLength: 8)
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text("GPS").font(small(13, medium: true)).foregroundStyle(S.sub).padding(.trailing, 3)
                ForEach(0..<3, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2).fill(i < rec.gpsQuality ? S.ok : S.hair).frame(width: 5, height: 7 + CGFloat(i) * 3)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("rec.gps.a11y", rec.gpsQuality))
        }
    }

    /// So hoch wird die Zeichnung höchstens.
    private var raceMost: CGFloat {
        if big { return isLow ? 172 : 240 }
        // Ohne Plus stehen darunter Zeit und Hinweis.
        if !compares || rec.isUnsure, rec.target != nil { return isLow ? (isPaused ? 160 : 204) : (isPaused ? 230 : 290) }
        return isLow ? (page.width < 350 ? 224 : 236) : 330
    }
    private var numberSize: CGFloat { isLow ? 92 : 120 }

    private func race(_ shape: [GeoPoint], best: Double?) -> some View {
        let height = RouteRace.height(shape, width: min(361, max(200, page.width - 32)), most: raceMost)
        let isClose = best.map { abs(rec.distance - $0) < RouteRace.lensReach } ?? false
        return VStack(spacing: 2) {
            RouteRace(shape: shape, mine: rec.distance, best: best, names: (T("rec.legend.you"), T("routes.best")),
                      lens: big ? (isLow ? 40 : 56) : (isLow ? 62 : 70), nameSize: big ? 20 : (isLow ? 15 : 17), namesInLens: !big)
                .frame(maxWidth: 361).frame(height: height)
                .opacity(isPaused ? 0.32 : 1)
            if big, isClose, !isPaused {
                HStack(spacing: 22) {
                    dotName(T("rec.legend.you"), S.ink)
                    dotName(T("routes.best"), S.flag)
                }
                .lineLimit(1)
                .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func dotName(_ name: String, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 14, height: 14)
            Text(name).font(S.fixed(20, medium: true)).foregroundStyle(S.ink)
        }
    }

    /// Ohne Vergleich ist die Zeit die größte Zahl.
    @ViewBuilder private var time: some View {
        if isPaused {
            VStack(spacing: 0) {
                pausedTitle
                Text(RouteMath.durationText(rec.moving)).font(S.fixed(34, medium: true)).foregroundStyle(S.ink).monospacedDigit()
                if rec.phase == .autoPaused { resumeHint.padding(.top, 8) }
                // Steht schon „läuft von selbst weiter“ da, reicht der Platz des kleinen iPhones nicht für beides.
                if rec.target != nil, !compares, rec.phase == .paused || !isLow { livePlus.padding(.top, isLow ? 6 : 12) }
                if compares, rec.isUnsure, rec.phase == .paused || !isLow { unsure.padding(.top, isLow ? 6 : 12) }
            }
            .frame(maxWidth: .infinity)
        } else {
            let hasRoute = rec.target != nil && (!compares || rec.isUnsure), size: CGFloat = hasRoute && isLow ? 84 : 104
            VStack(spacing: 0) {
                Text(RouteMath.durationText(rec.moving)).font(S.fixed(size, medium: true)).tracking(-1).foregroundStyle(S.ink).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.4).padding(.vertical, -size * 0.163)
                Text(T("rec.time")).font(S.fixed(20)).foregroundStyle(S.near)
                if hasRoute { Group { if compares { unsure } else { livePlus } }.padding(.top, isLow ? 6 : 14) }
            }
            .frame(maxWidth: .infinity)
        }
    }

    /// „10“ groß, das „s“ kleiner auf derselben Grundlinie, darunter „hinter deiner Bestzeit“.
    private func gapWords(_ gap: TimeInterval) -> some View {
        let same = Int(gap.rounded()) == 0, parts = Units.gapParts(gap)
        return VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(parts.value).font(S.fixed(numberSize, medium: true)).tracking(-1).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                if let unit = parts.unit { Text(unit).font(S.fixed(numberSize * 0.52, medium: true)) }
            }
            // Jost bringt viel Luft über und unter der Zahl mit: Zahl und Wort gehören zusammen.
            .padding(.vertical, -numberSize * 0.23)
            .padding(.top, isLow ? 4 : 16)
            Text(Self.side(gap)).font(big ? S.fixed(28, medium: true) : S.text(24, weight: .medium)).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(same ? S.ink : (gap > 0 ? S.behind : S.ahead))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spoken(gap))
    }

    /// „hinter deiner Bestzeit“, „vor …“ oder „gleichauf …“.
    static func side(_ gap: TimeInterval) -> String {
        Int(gap.rounded()) == 0 ? T("rec.even") : T(gap > 0 ? "rec.behindYou" : "rec.aheadYou")
    }

    private static func spoken(_ gap: TimeInterval) -> String {
        Int(gap.rounded()) == 0 ? T("rec.even") : T(gap > 0 ? "rec.behind.a11y" : "rec.ahead.a11y", Int(abs(gap).rounded()))
    }

    private var pausedTitle: some View {
        let size: CGFloat = isLow ? 60 : 68
        return Text(T("live.paused")).font(S.fixed(size, medium: true)).foregroundStyle(S.ink).lineLimit(1).minimumScaleFactor(0.5)
            .padding(.vertical, -size * 0.147)
    }

    private var resumeHint: some View {
        Text(T("rec.autoResume")).font(big ? S.fixed(isLow ? 20 : 24) : S.text(17)).foregroundStyle(S.sub).multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Pausiert: keine rote oder grüne Zahl, der Abstand steht klein darunter.
    private func pausedWords(_ gap: TimeInterval) -> some View {
        VStack(spacing: 0) {
            pausedTitle.padding(.top, isLow ? 6 : 18)
            if rec.phase == .autoPaused { resumeHint }
            Text(Int(gap.rounded()) == 0 ? Self.side(gap) : Units.gapPlain(gap) + " " + Self.side(gap))
                .font(big ? S.fixed(24, medium: true) : S.text(17, weight: .medium)).foregroundStyle(S.ink).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, isLow ? 4 : 12)
                .accessibilityLabel(Self.spoken(gap))
        }
    }

    /// Warum hier kein Abstand steht.
    private var unsure: some View {
        Text(T("rec.unsure")).font(big ? S.fixed(20) : S.text(15)).foregroundStyle(S.sub).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
    }

    /// Ohne Plus: Hinweis auf den Live-Abstand, öffnet die Bezahlseite.
    private var livePlus: some View {
        Button { showsPlus = true } label: {
            HStack(spacing: 10) {
                Text(T("rec.livePlus")).font(big ? S.fixed(20, medium: true) : S.text(15, weight: .medium)).lineLimit(1).minimumScaleFactor(0.7)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).accessibilityHidden(true)
            }
            .foregroundStyle(S.ink)
            .padding(.horizontal, 18).frame(minHeight: 44)
            .background(Capsule().fill(S.tint))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Wer die Runde andersherum läuft, sieht sich an der richtigen Stelle: Die Linie beginnt dann an ihrem Ende.
    private func raceShape(_ shape: [GeoPoint]) -> [GeoPoint] {
        RouteMatcher.startsReversed(rec.points, shape) ? RouteMath.reversed(shape) : shape
    }

    private struct Metric {
        var value: String
        var label: String
        var spoken: String
    }

    /// Drei Werte ohne Kasten. Unter der Zahl steht nur, was sie ist: „Zeit“, „min/km“, „von 7,4 km“.
    private var values: [Metric] {
        var out: [Metric] = []
        if showsGap {
            let time = RouteMath.durationText(rec.moving)
            out.append(Metric(value: time, label: T("rec.time"), spoken: "\(T("rec.time")) \(time)"))
        }
        if rec.sport.showsSpeed {
            let speed = Units.speed(seconds: rec.moving, meters: rec.distance)
            out.append(Metric(value: speed, label: Units.speedUnit, spoken: "\(T("rec.speed")) \(speed) \(Units.speedUnit)"))
        } else {
            let pace = Units.pace(seconds: rec.moving, meters: rec.distance)
            out.append(Metric(value: pace, label: Units.paceUnitLong, spoken: "\(T("rec.pace")) \(pace) \(Units.paceUnitLong)"))
        }
        let way = Units.distanceLive(rec.distance)
        let goal = rec.target.map { T("rec.of", Units.distance($0.length), Units.distanceUnit) } ?? Units.distanceUnit
        out.append(Metric(value: way, label: goal, spoken: "\(T("rec.distance")) \(way) \(goal)"))
        return out
    }

    @ViewBuilder private var metrics: some View {
        let values = self.values
        if stacked {
            // Ab großer Schrift untereinander: Drei Spalten wären zu klein zum Lesen.
            VStack(spacing: 0) { ForEach(values, id: \.label) { line($0) } }
        } else {
            let sizes = Self.sizes(values.map(\.value), labels: values.map(\.label), width: page.width - 32, most: isLow ? 40 : 46)
            HStack(spacing: 0) {
                ForEach(values.indices, id: \.self) { i in
                    if i > 0 { Spacer(minLength: 8) }
                    column(values[i], sizes)
                }
            }
            .padding(.horizontal, values.count < 3 ? 40 : 0)
        }
    }

    /// Größte Schrift, in der alle Werte gleich groß nebeneinander passen, mit mindestens 14 pt dazwischen: Die Ziffern sind im Laufen zu lesen, und keine
    /// Spalte schrumpft für sich.
    static func sizes(_ values: [String], labels: [String], width: CGFloat, most: CGFloat) -> (value: CGFloat, label: CGFloat) {
        guard width > 0 else { return (value: most, label: 17) }
        // Alle Ziffern so breit wie die 0: So springt nichts, wenn die Uhr weiterläuft.
        let wide = values.map { text in TextWidth.of(String(text.map { $0.isNumber ? "0" : $0 }), "Jost-Medium", 100) / 100 }
        let words = labels.map { TextWidth.of($0, "Jost-Regular", 100) / 100 }
        let gaps = 14 * CGFloat(max(0, values.count - 1))
        var value = most, label: CGFloat = 17
        func total() -> CGFloat {
            var sum = gaps
            for (a, b) in zip(wide, words) { sum += max(a * value, b * label) }
            return sum
        }
        while value > 20, total() > width {
            value -= 1
            if value < 28 { label = max(14, label - 0.5) }
        }
        return (value: value, label: label)
    }

    private func column(_ one: Metric, _ sizes: (value: CGFloat, label: CGFloat)) -> some View {
        VStack(spacing: 0) {
            Text(one.value).font(S.fixed(sizes.value, medium: true)).foregroundStyle(S.ink).monospacedDigit().padding(.vertical, -sizes.value * 0.13)
            Text(one.label).font(S.fixed(sizes.label)).foregroundStyle(S.near)
        }
        .lineLimit(1).fixedSize(horizontal: true, vertical: false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(one.spoken)
    }

    private func line(_ one: Metric) -> some View {
        let size: CGFloat = isLow ? 34 : 40
        return VStack(spacing: 0) {
            Hairline()
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(one.label).font(S.fixed(isLow ? 22 : 24)).foregroundStyle(S.near)
                Spacer(minLength: 8)
                Text(one.value).font(S.fixed(size, medium: true)).foregroundStyle(S.ink).monospacedDigit().padding(.vertical, -size * 0.15)
            }
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(minHeight: isLow ? 42 : 52)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(one.spoken)
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                if rec.phase == .running { rec.pause() } else { rec.resume() }
                Haptics.tap()
            } label: {
                Label(rec.phase == .running ? T("rec.pause") : T("rec.resume"),
                      systemImage: rec.phase == .running ? "pause.fill" : "play.fill")
            }
            .buttonStyle(StartButtonStyle(color: S.ac, height: isLow ? 64 : 72))

            VStack(spacing: 0) {
                Text(T("rec.end")).font(S.text(17, weight: .medium)).foregroundStyle(S.warn)
                Text(T("rec.hold")).font(small(14)).foregroundStyle(S.sub).lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: isLow ? 64 : 72)
            .background(alignment: .leading) {
                GeometryReader { geo in
                    Rectangle().fill(S.warn.opacity(0.15))
                        .frame(width: holding ? geo.size.width : 0)
                        .animation(holding ? .linear(duration: 2) : .easeOut(duration: 0.2), value: holding)
                }
            }
            .background(S.tint)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 2, perform: end, onPressingChanged: { holding = $0 })
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { end() }
        }
    }

    private func end() {
        holding = false
        if rec.distance < 50 {
            confirmDiscard = true
            return
        }
        Haptics.success()
        onClose(rec.finish())
    }
}

/// Hinweis ohne genauen Standort: Ohne Freigabe gibt es keine Strecke, deshalb läuft auch keine Uhr.
struct LocationHint: View {
    let reduced: Bool
    /// Freigabe während einer Einheit entzogen: Sie ist pausiert und gesichert.
    var running = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T(running ? "loc.lost" : (reduced ? "loc.reduced" : "loc.denied"))).font(S.text(15)).foregroundStyle(S.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("loc.settings"), action: Self.openSettings).buttonStyle(OutlineButtonStyle())
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Hairline() }
    }

    static func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
    }
}
