import SwiftUI
import PhotoCore

extension Growth {
    /// Um wie viel die Fläche gewachsen ist, soweit sich zwei Fotos vergleichen lassen. Dieselbe Reihenfolge wie `compare`.
    static func ratio(_ before: Sample, _ now: Sample) -> Double? {
        if before.measured, now.measured, before.areaCm2 > 0 { return now.areaCm2 / before.areaCm2 }
        if let old = before.outline, let new = now.outline, old.isComparable(to: new), old.share > 0 { return new.share / old.share }
        guard before.rated, now.rated, before.measured == now.measured, before.areaCm2 > 0 else { return nil }
        return now.areaCm2 / before.areaCm2
    }

    /// Deutlich größer: Der Fleck wirkt größer als auf zwei früheren Fotos, oder er ist doppelt so breit und doppelt so hoch.
    static func isMarked(_ samples: [Sample]) -> Bool {
        guard let now = samples.last else { return false }
        let smaller: [Sample] = samples.dropLast().filter { compare($0, now).trend == .growing }
        if smaller.count >= 2 { return true }
        return smaller.contains { (ratio($0, now) ?? 0) >= 4 }
    }
}

extension Spot {
    /// Ernstfall auf „Prüfen“: Fachleute stehen aus, und es eilt oder der Fleck ist deutlich größer geworden.
    func isSerious(_ decision: RemovalDecision?) -> Bool {
        guard !isResolved, let decision, decision.awaitsProfessional else { return false }
        if decision.urgency == .actNow { return true }
        return trend == .growing && Growth.isMarked(timeline.map(\.sample))
    }
}

/// Maße des neuen Starts.
enum WandStartLayout {
    /// So viel Höhe brauchen Überschrift und Zeilen; den Rest bekommt das Foto. `page`: von oben bis über die Knöpfe.
    static func photoHeight(page: CGFloat, serious: Bool) -> CGFloat {
        let small: Bool = isSmall(page: page)
        let text: CGFloat = small ? 302 : (serious ? 390 : 318)
        return min(max(page - text, 210), 430)
    }

    /// iPhone SE (537 pt), nicht iPhone mini (657 pt).
    static func isSmall(page: CGFloat) -> Bool { page < 600 }
}

/// Neue Gestaltung von „Prüfen“ (`LookVariant.bold`): Foto bis unter die Uhr mit datierten Kringeln, ein Satz, die Dringlichkeit und,
/// wenn es ernst ist, die Warnung mit dem Weg zur Mängelanzeige.
struct WandStart<Footer: View>: View {
    let spot: Spot
    let others: [Spot]
    let headline: String
    /// Welche Stelle gemeint ist und wann das nächste Kontrollfoto dran ist.
    let status: String
    let onOpen: (Spot) -> Void
    let onRecheck: (Spot) -> Void
    let onLetter: (Spot) -> Void
    /// Hinweis zu Erinnerungen, Mediathek und Datenschutz wie bisher.
    @ViewBuilder let footer: () -> Footer

    private var decision: RemovalDecision? { AppRecipe.decision(for: spot) }

    private var letterIsNext: Bool {
        spot.facts(isTenant: AppRecipe.isTenant, sensitive: AppRecipe.isSensitive, householdKnown: AppRecipe.householdKnown,
                   airingActive: false).letterIsNext
    }

    var body: some View {
        let decision = self.decision
        let serious: Bool = spot.isSerious(decision)
        GeometryReader { geo in
            let top: CGFloat = geo.safeAreaInsets.top
            let page: CGFloat = geo.size.height + top
            let height: CGFloat = WandStartLayout.photoHeight(page: page, serious: serious)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    picture(top: top).frame(height: height)
                    Hairline()
                    text(decision, serious: serious, small: WandStartLayout.isSmall(page: page))
                        .padding(.horizontal, Style.gutter)
                        .padding(.bottom, 24)
                }
                .overlay(alignment: .top) { ClockShield(height: top, photo: height) }
            }
            .softBottomEdge()
            .ignoresSafeArea(edges: .top)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { buttons(serious: serious) }
        .wandBackground()
    }

    private func picture(top: CGFloat) -> some View {
        let timeline: [SpotCheck] = spot.timeline
        let rings: [DatedRing] = RingPick.rings(timeline)
        let image: UIImage? = timeline.last?.photo.flatMap(UIImage.init(data:))
        return Button { onOpen(spot) } label: {
            if let image {
                RingPicture(image: image, rings: rings, top: top)
            } else {
                WallPicture(image: nil, kind: spot.kind)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("a11y.wall", spot.title))
        .accessibilityValue(rings.map(\.day).joined(separator: ", "))
    }

    @ViewBuilder private func text(_ decision: RemovalDecision?, serious: Bool, small: Bool) -> some View {
        // Im Ernstfall drängt schon die Überschrift; dass der Fleck größer wirkt, steht gleich darunter.
        PageTitle(text: serious ? T("home.hero.now", spot.room.inRoom) : headline, style: small ? .title : .largeTitle)
            .padding(.top, small ? 10 : 16)
        if let level = decision?.urgency {
            Button { onOpen(spot) } label: { urgency(level, serious: serious) }
                .buttonStyle(.plain)
                .accessibilityHint(T("a11y.openSpot"))
        }
        if serious, let decision {
            if spot.trend == .growing {
                Text(spot.trendLine)
                    .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.warn)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 8)
            }
            NextStepBox(decision: decision).padding(.bottom, 9)
        }
        Text(status)
            .font(Style.text(17)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, small ? 10 : 14)
        if !others.isEmpty {
            Hairline()
            ForEach(others) { other in
                Button { onOpen(other) } label: { SpotRow(spot: other, last: other.id == others.last?.id) }.buttonStyle(.plain)
            }
        }
        footer()
    }

    /// Sonst eine ruhige Zeile mit Punkt; im Ernstfall eine gefüllte Fläche mit Frist („Bald handeln · nächste Tage“).
    @ViewBuilder private func urgency(_ level: Urgency, serious: Bool) -> some View {
        if serious {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill").accessibilityHidden(true)
                Text(level.line).fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).accessibilityHidden(true)
            }
            .font(Style.heading(17))
            .foregroundStyle(Style.paper)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 14).padding(.vertical, 7)
            .background(level.tint, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(.top, 4)
            .padding(.bottom, 4)
            .contentShape(Rectangle())
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                UrgencyDot(level: level)
                Text(level.title).font(Style.heading(17))
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).accessibilityHidden(true)
            }
            .foregroundStyle(level.tint)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
    }

    /// Wie im Entwurf ohne Linie; die Mängelanzeige steht nur dann vorn, wenn sie auch auf der Seite der Stelle ansteht.
    private func buttons(serious: Bool) -> some View {
        Group {
            if serious && letterIsNext {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { letter; recheck(T("spots.recheck"), primary: false) }
                    VStack(spacing: 8) { letter; recheck(T("spots.recheck"), primary: false) }
                }
            } else {
                recheck(T("home.due.button"), primary: true)
            }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 8).padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background(Style.paper)
    }

    private var letter: some View {
        Button(T("spot.letter")) { onLetter(spot) }.buttonStyle(WandPairButtonStyle(primary: true))
    }

    private func recheck(_ title: String, primary: Bool) -> some View {
        Button { onRecheck(spot) } label: { Label(title, systemImage: "camera") }
            .buttonStyle(WandPairButtonStyle(primary: primary))
            .accessibilityLabel(T("a11y.recheck", spot.title))
    }
}

/// Zwei gleich hohe Knöpfe nebeneinander: schwarz und blassblau.
private struct WandPairButtonStyle: ButtonStyle {
    let primary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, weight: .semibold))
            .foregroundStyle(primary ? Style.paper : Style.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.vertical, 14)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(primary ? Style.ink : Style.soft, in: RoundedRectangle(cornerRadius: 27))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 27))
    }
}

/// Damit die Uhr lesbar bleibt: über dem Foto ein zarter Schleier, sobald der Text darunter läuft, der Grund der Seite.
private struct ClockShield: View {
    let height: CGFloat
    let photo: CGFloat

    var body: some View {
        // Zwei getrennte Effekte: Verschachtelt läse der innere schon die verschobene Lage.
        ZStack(alignment: .top) {
            EdgeFade(solidEdge: .top).opacity(0.6)
                .visualEffect { content, geometry in
                    content.offset(y: max(0, -geometry.frame(in: .global).minY))
                }
            Style.paper
                .visualEffect { [height, photo] content, geometry in
                    let gone: CGFloat = max(0, -geometry.frame(in: .global).minY)
                    let start: CGFloat = photo - 2 * height
                    let share: CGFloat = min(1, max(0, (gone - start) / max(1, height)))
                    return content.offset(y: gone).opacity(Double(share))
                }
        }
        .frame(height: height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
