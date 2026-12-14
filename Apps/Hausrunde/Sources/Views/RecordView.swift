import SwiftUI
import PhotoCore

/// Aufzeichnen (Platz 1 „Aufzeichnen-2“): größte Zahl = Abstand zur Bestzeit (auf einer Hausrunde), Bestzeit-Ich-Leiste,
/// Zeit · Tempo · Strecke, Pause-Block und Ende durch Halten (verhindert versehentliches Beenden in der Tasche).
struct RecordView: View {
    let onClose: (Recording?) -> Void
    @Environment(Recorder.self) private var rec
    @Environment(CoreServices.self) private var core
    @State private var holding = false
    @State private var confirmDiscard = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
            if let target = rec.target {
                routeHeader(target)
            }
            Spacer(minLength: 8)
            hero
            Spacer(minLength: 8)
            metrics
            if let hint = nextHint { Text(hint).font(S.text(14)).foregroundStyle(S.sub).padding(.top, 10) }
            Spacer(minLength: 12)
            controls
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .hrScreen()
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
            Text(rec.sport.title.uppercased()).font(S.label).tracking(1.4).foregroundStyle(S.sub)
            Spacer()
            HStack(spacing: 3) {
                Text("GPS").font(S.text(12, weight: .semibold)).foregroundStyle(S.sub)
                ForEach(0..<3, id: \.self) { i in
                    Rectangle().fill(i < rec.gpsQuality ? S.ink : S.hair).frame(width: 6, height: 6 + CGFloat(i) * 3)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("rec.gps.a11y", rec.gpsQuality))
        }
    }

    private func routeHeader(_ target: RouteTarget) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text((rec.recognizedLive ? T("rec.recognized", target.name) : target.name).uppercased())
                .font(S.text(13, weight: .semibold)).tracking(1.2)
                .foregroundStyle(S.onAc)
                .lineLimit(1)
            Spacer()
            Text("\(Units.distanceLive(rec.distance)) / \(Units.distance(target.length)) \(Units.distanceUnit)")
                .font(S.num(16, bold: false)).foregroundStyle(S.onAc).monospacedDigit()
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(S.ac)
    }

    /// Größte Zahl: Abstand zur Bestzeit (mit Plus) oder die Zeit.
    @ViewBuilder private var hero: some View {
        if let target = rec.target, core.purchases.hasAccess || DemoData.requested, let gap = rec.gap {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("rec.vsYou").uppercased()).font(S.label).tracking(1.4).foregroundStyle(S.sub)
                Text(Units.gap(gap))
                    .font(S.num(112)).foregroundStyle(gap > 0 ? S.ink : S.ok)
                    .minimumScaleFactor(0.5).lineLimit(1).monospacedDigit()
                    .accessibilityLabel(T(gap > 0 ? "rec.behind.a11y" : "rec.ahead.a11y", Int(abs(gap).rounded())))
                let bestDist = RouteBook.distance(at: rec.moving, in: target.best)
                Text(T(gap > 0 ? "rec.behind" : "rec.ahead", RouteMath.durationText(target.bestTime),
                       Int(abs(bestDist - rec.distance).rounded())))
                    .font(S.text(15)).foregroundStyle(S.sub)
                GapTrack(progress: rec.distance / max(target.length, 1), bestProgress: bestDist / max(target.length, 1))
                    .padding(.top, 14)
                HStack(spacing: 16) {
                    legend(color: S.ink, text: T("rec.legend.you"))
                    legend(color: S.flag, text: T("rec.legend.best"))
                    Spacer()
                    Text(T("rec.goal", Units.distance(target.length), Units.distanceUnit)).font(S.text(12)).foregroundStyle(S.sub)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("rec.time").uppercased()).font(S.label).tracking(1.4).foregroundStyle(S.sub)
                Text(RouteMath.durationText(rec.moving))
                    .font(S.num(112)).foregroundStyle(S.ink)
                    .minimumScaleFactor(0.5).lineLimit(1).monospacedDigit()
                if rec.target != nil {
                    Button { core.isPaywallPresented = true } label: {
                        Text(T("rec.livePlus")).font(S.text(14, weight: .medium)).underline().foregroundStyle(S.ink)
                    }
                    .buttonStyle(.plain)
                } else if rec.phase == .autoPaused {
                    Text(T("rec.autoPaused")).font(S.text(15, weight: .medium)).foregroundStyle(S.sub)
                }
            }
        }
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Rectangle().fill(color).frame(width: 10, height: 10).overlay(Rectangle().strokeBorder(S.edge, lineWidth: 1))
            Text(text).font(S.text(12)).foregroundStyle(S.sub)
        }
    }

    private var metrics: some View {
        let showsTime = rec.target != nil && (core.purchases.hasAccess || DemoData.requested)
        return HStack(spacing: 0) {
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
            metric(T("rec.distance"), Units.distanceLive(rec.distance), Units.distanceUnit)
        }
        .padding(.vertical, 10)
        .background(S.card)
        .overlay(Rectangle().strokeBorder(S.edge, lineWidth: S.rule))
    }

    private var divider: some View { Rectangle().fill(S.hair).frame(width: 1.5, height: 44) }

    private func metric(_ title: String, _ value: String, _ unit: String) -> some View {
        VStack(spacing: 2) {
            Text(title).font(S.text(12)).foregroundStyle(S.sub)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value).font(S.num(30)).foregroundStyle(S.ink).monospacedDigit()
                if !unit.isEmpty { Text(unit).font(S.text(12)).foregroundStyle(S.sub) }
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// Hinweis zum nächsten Abschnitt aus der Bestzeit.
    private var nextHint: String? {
        guard let target = rec.target, core.purchases.hasAccess || DemoData.requested else { return nil }
        let splits = RouteMath.splits(target.best, every: Units.unitMeters)
        let next = Int(rec.distance / Units.unitMeters)
        guard next < splits.count else { return nil }
        return T("rec.nextHint", RouteMath.durationText(splits[next]))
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
            .buttonStyle(StartButtonStyle(color: rec.phase == .running ? S.ink : S.ac))

            VStack(spacing: 3) {
                Text(T("rec.end")).font(S.head(20)).textCase(.uppercase).foregroundStyle(S.ink)
                Text(T("rec.hold")).font(S.text(11)).foregroundStyle(S.sub)
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(alignment: .leading) {
                GeometryReader { geo in
                    Rectangle().fill(S.warn.opacity(0.25))
                        .frame(width: holding ? geo.size.width : 0)
                        .animation(holding ? .linear(duration: 1.5) : .easeOut(duration: 0.2), value: holding)
                }
            }
            .background(S.card)
            .overlay(Rectangle().strokeBorder(S.edge, lineWidth: S.rule))
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 1.5, perform: end, onPressingChanged: { holding = $0 })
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
