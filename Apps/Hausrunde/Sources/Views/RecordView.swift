import SwiftUI
import PhotoCore

/// Aufzeichnen: auf einer Hausrunde das Rennen gegen dich auf der Form der Runde, darunter der Abstand zur Bestzeit groß,
/// Zeit · Tempo · Strecke, Pause-Block und Ende durch Halten (verhindert versehentliches Beenden in der Tasche).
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
            Spacer(minLength: 8)
            hero
            Spacer(minLength: 8)
            metrics
            Spacer(minLength: 12)
            controls
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        // Ein Blick beim Laufen: Alles bleibt ohne Scrollen auf einem Bildschirm. Die wichtigste Zahl ist schon 112 Punkt groß,
        // deshalb wachsen die übrigen Texte nur bis zur letzten normalen Stufe mit.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .hrScreen()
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
        HStack {
            Button { onClose(nil) } label: {
                Image(systemName: "chevron.down").font(.system(size: 18, weight: .bold)).foregroundStyle(S.ink)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("rec.minimize"))
            Text(rec.target?.name ?? rec.sport.title).font(S.text(17, weight: .medium)).foregroundStyle(S.ink).lineLimit(1)
            Spacer()
            HStack(spacing: 3) {
                Text("GPS").font(small(13, medium: true)).foregroundStyle(S.sub)
                ForEach(0..<3, id: \.self) { i in
                    Capsule().fill(i < rec.gpsQuality ? S.ok : S.hair).frame(width: 5, height: 6 + CGFloat(i) * 3)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("rec.gps.a11y", rec.gpsQuality))
        }
    }

    /// Größte Zahl: Abstand zur Bestzeit (mit Plus) oder die Zeit.
    @ViewBuilder private var hero: some View {
        if let target = rec.target, core.purchases.hasAccess || DemoData.requested, let gap = rec.gap {
            let same = Int(gap.rounded()) == 0
            VStack(spacing: 8) {
                RouteRace(shape: raceShape(target.shape), mine: rec.distance, best: RouteBook.distance(at: rec.moving, in: target.best),
                          names: (T("rec.legend.you"), T("routes.best")), big: big)
                    .frame(maxWidth: 340, minHeight: big ? 170 : 150, maxHeight: 280)
                VStack(spacing: 8) {
                    Text(Units.gapPlain(gap))
                        .font(S.num(112)).lineLimit(1).minimumScaleFactor(0.5).monospacedDigit()
                        // Jost bringt viel Luft über und unter der Zahl mit: Zahl und Wort gehören zusammen.
                        .padding(.vertical, -16)
                    Text(T(same ? "rec.even" : (gap > 0 ? "rec.behindYou" : "rec.aheadYou")))
                        .font(S.text(24, weight: .medium)).multilineTextAlignment(.center)
                }
                .foregroundStyle(same ? S.ink : (gap > 0 ? S.behind : S.ahead))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(same ? T("rec.even") : T(gap > 0 ? "rec.behind.a11y" : "rec.ahead.a11y", Int(abs(gap).rounded())))
                if rec.phase == .autoPaused {
                    Text(T("rec.autoPaused")).font(S.text(15, weight: .medium)).foregroundStyle(S.sub)
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("rec.time")).font(big ? S.fixed(20) : S.label).foregroundStyle(S.sub)
                Text(RouteMath.durationText(rec.moving))
                    .font(S.num(112)).foregroundStyle(S.ink)
                    .minimumScaleFactor(0.5).lineLimit(1).monospacedDigit()
                if rec.target != nil {
                    Button { showsPlus = true } label: {
                        Text(T("rec.livePlus")).font(small(14, medium: true)).underline().foregroundStyle(S.ink)
                    }
                    .buttonStyle(.plain)
                } else if rec.phase == .autoPaused {
                    Text(T("rec.autoPaused")).font(S.text(15, weight: .medium)).foregroundStyle(S.sub)
                }
            }
        }
    }

    /// Wer die Runde andersherum läuft, sieht sich an der richtigen Stelle: Die Linie beginnt dann an ihrem Ende.
    private func raceShape(_ shape: [GeoPoint]) -> [GeoPoint] {
        RouteMatcher.startsReversed(rec.points, shape) ? RouteMath.reversed(shape) : shape
    }

    private var metrics: some View {
        let showsTime = rec.target != nil && (core.purchases.hasAccess || DemoData.requested)
        let goal = rec.target.map { "/ \(Units.distance($0.length)) \(Units.distanceUnit)" } ?? Units.distanceUnit
        // Ab großer Schrift untereinander: Drei Spalten wären zu klein zum Lesen.
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            if showsTime {
                metric(T("rec.time"), RouteMath.durationText(rec.moving), "")
                divider
            }
            if rec.sport.showsSpeed {
                metric(T("rec.speed"), Units.speed(seconds: rec.moving, meters: rec.distance), Units.speedUnit)
            } else {
                metric(T("rec.pace"), Units.pace(seconds: rec.moving, meters: rec.distance), Units.paceUnit)
            }
            divider
            metric(T("rec.distance"), Units.distanceLive(rec.distance), goal)
        }
        .padding(.vertical, stacked ? 4 : 10)
        .background(S.card)
        .hrCardEdge()
    }

    @ViewBuilder private var divider: some View {
        if stacked { Rectangle().fill(S.hair).frame(height: 1).padding(.horizontal, 16) } else { Rectangle().fill(S.hair).frame(width: 1.5, height: 44) }
    }

    @ViewBuilder private func metric(_ title: String, _ value: String, _ unit: String) -> some View {
        let number = Text(value).font(S.num(30)).foregroundStyle(S.ink).monospacedDigit()
        if stacked {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(title).font(small(14)).foregroundStyle(S.sub)
                Spacer(minLength: 8)
                number
                if !unit.isEmpty { Text(unit).font(small(14)).foregroundStyle(S.sub) }
            }
            .lineLimit(1)
            .padding(.horizontal, 16)
            .accessibilityElement(children: .combine)
        } else {
            VStack(spacing: 2) {
                Text(title).font(small(14)).foregroundStyle(S.sub).lineLimit(1)
                number.lineLimit(1)
                // Einheit unter der Zahl: Daneben passt sie beim Laufen nicht lesbar hin.
                Text(unit.isEmpty ? " " : unit).font(small(14)).foregroundStyle(S.sub).lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
        }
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
            .buttonStyle(StartButtonStyle(color: S.ac, height: 64))

            VStack(spacing: 3) {
                Text(T("rec.end")).font(S.text(17, weight: .medium)).foregroundStyle(S.warn)
                Text(T("rec.hold")).font(small(13)).foregroundStyle(S.sub).lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(alignment: .leading) {
                GeometryReader { geo in
                    Rectangle().fill(S.warn.opacity(0.15))
                        .frame(width: holding ? geo.size.width : 0)
                        .animation(holding ? .linear(duration: 2) : .easeOut(duration: 0.2), value: holding)
                }
            }
            .background(S.card)
            .hrCardEdge()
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
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(S.card)
        .hrCardEdge()
    }

    static func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
    }
}
