import SwiftUI
import SwiftData
import PhotoCore

/// Zwei Checks im Großen: die Naht über die ganze Breite, Datum als Menü. „Nebeneinander“ steht im Menü oben rechts
/// und ist bei sehr großer Schrift und bei Fotos, die sich nicht vergleichen lassen, die einzige Ansicht.
struct ComparePage: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]

    @State private var picked: HairZone?
    @State private var beforeID: UUID?
    @State private var afterID: UUID?
    @State private var sideBySide = false

    private struct Pair {
        let before: HairCheck
        let after: HairCheck
        /// Beide Checks zählen für den Verlauf: Nur dann dürfen die Fotos aneinanderstoßen.
        var isReliable: Bool { before.countsForTrend && after.countsForTrend }
    }

    /// Zuerst der Bereich mit der deutlichsten Veränderung, sonst der aus dem Fragebogen.
    private var zone: HairZone {
        if let picked { return picked }
        let trend = checks.filter(\.countsForTrend)
        var wishes: [HairZone] = []
        if let first = trend.first, let last = trend.last, first !== last, let analysis = last.analysis,
           let changed = HairMath.change(from: first.analysis, to: analysis).zone {
            wishes.append(changed)
        }
        if let focus = planStore.plan?.focusZone { wishes.append(focus) }
        wishes += HairZone.allCases
        return wishes.first { pair($0) != nil } ?? .hairline
    }

    /// Gewähltes Paar, immer in zeitlicher Folge; ohne Auswahl der Vorschlag aus `HairMath`.
    private func pair(_ zone: HairZone) -> Pair? {
        guard let standard = HairMath.comparePair(checks, zone: zone) else { return nil }
        let list = choices(zone)
        let first = list.first { $0.id == beforeID } ?? standard.before
        let second = list.first { $0.id == afterID } ?? standard.after
        guard first !== second else { return Pair(before: standard.before, after: standard.after) }
        return first.date <= second.date ? Pair(before: first, after: second) : Pair(before: second, after: first)
    }

    /// Checks mit Foto dieses Bereichs; nur daraus lässt sich wählen.
    private func choices(_ zone: HairZone) -> [HairCheck] { checks.filter { $0.zonePhoto(zone) != nil } }

    private func trend(_ pair: Pair, _ zone: HairZone) -> HairMath.Trend? {
        guard pair.isReliable, let analysis = pair.after.analysis else { return nil }
        return HairMath.change(from: pair.before.analysis, to: analysis).trends[zone]
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let zone = self.zone
        let pair = self.pair(zone)
        GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            let total = geo.size.height + top + geo.safeAreaInsets.bottom
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    picture(pair, zone: zone, top: top)
                        .frame(height: min(600, total * (isLarge ? 0.5 : 0.66)))
                    SampleNote()
                    VStack(alignment: .leading, spacing: 0) {
                        Text(title(pair, zone)).sectionTitle()
                        if let pair {
                            Text(sentence(pair)).font(.body).foregroundStyle(Ink.muted)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 2)
                        }
                        ZoneTiles(tiles: HairZone.allCases.map(tile), selection: Binding(get: { zone }, set: { picked = $0 }), height: 56)
                            .padding(.top, 14)
                        if HairZone.allCases.contains(where: { tile($0).step == .medium }) { MediumNote().padding(.top, 10) }
                        Text(T("result.short")).font(.footnote).foregroundStyle(Ink.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 12)
                    }
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, ScreenshotSupport.showsSamples ? 8 : 18)
                    .padding(.bottom, 24)
                }
            }
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .top) {
                HStack {
                    Button { dismiss() } label: { RoundIcon(symbol: "chevron.left", onPhoto: true) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                        .accessibilityIdentifier("compare.close")
                    Spacer()
                    if !isLarge, pair?.isReliable == true { modeMenu }
                }
                .padding(.horizontal, Ink.margin)
                .padding(.top, 2)
            }
        }
        .background(Ink.page.ignoresSafeArea())
        .statusBarHidden()
    }

    private var modeMenu: some View {
        Menu {
            Picker(T("timeline.mode"), selection: $sideBySide) {
                Text(T("timeline.mode.seam")).tag(false)
                Text(T("timeline.mode.side")).tag(true)
            }
        } label: {
            RoundIcon(symbol: "ellipsis", onPhoto: true)
        }
        .accessibilityLabel(T("timeline.mode"))
    }

    private func picture(_ pair: Pair?, zone: HairZone, top: CGFloat) -> some View {
        ZoneCompare(zone: zone, before: pair?.before.zoneImage(zone), after: pair?.after.zoneImage(zone),
                    joined: pair?.isReliable == true && !sideBySide && !isLarge, labelTop: top + 54, marks: marksChange(pair, zone)) {
            if let pair { dateMenu(T("timeline.before"), selected: pair.before, zone: zone) { choose(before: $0, after: pair.after) } }
        } trailing: {
            if let pair { dateMenu(T("timeline.after"), selected: pair.after, zone: zone) { choose(before: pair.before, after: $0) } }
        }
    }

    private func marksChange(_ pair: Pair?, _ zone: HairZone) -> Bool {
        guard let pair, let trend = trend(pair, zone) else { return false }
        guard !HairMath.isTooSoon(last: pair.before.date, now: pair.after.date) else { return false }
        return trend != .stable
    }

    private func choose(before: HairCheck, after: HairCheck) {
        beforeID = before.id
        afterID = after.id
    }

    private func dateMenu(_ title: String, selected: HairCheck, zone: HairZone, choose: @escaping (HairCheck) -> Void) -> some View {
        Menu {
            ForEach(choices(zone)) { check in
                Button(check.date.mediumDay) { choose(check) }
            }
        } label: {
            HStack(spacing: 6) {
                PhotoLabel(text: selected.date.shortDay)
                Image(systemName: "chevron.down").font(.footnote.weight(.bold)).foregroundStyle(.white)
            }
            .frame(minWidth: 44, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("\(title): \(selected.date.fullDay)")
    }

    // MARK: Worte

    private func title(_ pair: Pair?, _ zone: HairZone) -> String {
        guard let pair else { return T("timeline.noZone.body", zone.title) }
        guard pair.isReliable else {
            return pair.before.isImported || pair.after.isImported ? T("timeline.imported") : T("verdict.notComparable")
        }
        switch trend(pair, zone) {
        case .up: return T("verdict.zone.denser", zone.title)
        case .down: return T("verdict.zone.thinner", zone.title)
        case .stable: return T("verdict.unchanged")
        case nil: return zone.title
        }
    }

    private func sentence(_ pair: Pair) -> String {
        let weeks = HairMath.weeksBetween(pair.before.date, pair.after.date)
        let apart = weeks < 1 ? T("result.apart.days") : T("timeline.weeks", weeks)
        let isPlain = pair.isReliable || pair.before.isImported || pair.after.isImported
        return isPlain ? apart : T("timeline.notComparable") + " " + apart
    }

    private func tile(_ zone: HairZone) -> ZoneTile {
        guard let pair = self.pair(zone) else { return ZoneTile(zone: zone, level: T("result.missing")) }
        let old = HairMath.heldLevels(of: pair.before, in: checks)[zone]
        let new = HairMath.heldLevels(of: pair.after, in: checks)[zone]
        let change = HairWords.pairChange(old: old, new: new, trend: trend(pair, zone))
        return ZoneTile(zone: zone, before: pair.before.zoneImage(zone), after: pair.after.zoneImage(zone), joined: pair.isReliable,
                        change: change,
                        step: pair.after.isImported ? nil : new,
                        level: pair.after.isImported ? nil : new?.label,
                        note: old == new ? nil : HairWords.note(old: old, new: new, trend: trend(pair, zone)))
    }
}
