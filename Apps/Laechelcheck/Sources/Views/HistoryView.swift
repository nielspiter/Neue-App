import SwiftUI
import SwiftData
import PhotoCore

enum HistoryRoute: Hashable {
    case compare
    case photo(UUID)
}

/// Verlauf: alle Fotos als Streifen untereinander, das früheste oben (wie überall in der App), daneben die geschätzte Stufe. Die Spanne steht beim Foto.
struct HistoryView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @Binding var path: [HistoryRoute]
    let onScan: () -> Void
    @State private var showsAll = false
    /// Gedrückt halten löscht nicht sofort: Ein Foto kommt nicht zurück.
    @State private var pendingDelete: SmileCheck?

    private var oldestFirst: [SmileCheck] { checks.reversed() }
    /// Bei vielen Fotos bleiben das erste und die letzten vier sichtbar, damit das neueste nicht weit unten liegt.
    private var hiddenCount: Int { showsAll ? 0 : Self.hidden(of: checks.count) }

    nonisolated static func hidden(of count: Int) -> Int { count > 6 ? count - 5 : 0 }

    private var comparable: [SmileCheck] { TrendSet.comparable(checks) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            page
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.history"))
                .navigationDestination(for: HistoryRoute.self) { route in
                    switch route {
                    case .compare: ComparePage()
                    case .photo(let id): PhotoPage(id: id)
                    }
                }
        }
    }

    private var page: some View {
        ZStack(alignment: .top) {
            ScreenReader {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 14) {
                            // „Von 9 auf 6“ steht direkt unter der Zahl, auch bei größter Schrift.
                            VStack(alignment: .leading, spacing: 4) {
                                TitleText(title)
                                Text(subtitle).font(.body).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
                                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            if isLarge {
                                if comparable.count >= 2 { largePair }
                                buttons.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                            }
                        }
                        .padding(.horizontal, Smile.margin)
                        .padding(.top, 14)
                        .padding(.bottom, 14)
                        LazyVStack(alignment: .leading, spacing: isLarge ? 24 : 0) {
                            if hiddenCount > 0 {
                                ForEach(oldestFirst.prefix(1)) { check in row(check) }
                                moreButton
                                ForEach(oldestFirst.suffix(4)) { check in row(check) }
                            } else {
                                ForEach(oldestFirst) { check in row(check) }
                            }
                        }
                        if checks.isEmpty { emptyStrips } else {
                            Text(T("history.delete.hint")).font(.footnote).foregroundStyle(Smile.mute)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(Smile.margin)
                        }
                    }
                }
            }
            StatusCover()
        }
        .background(Smile.page.ignoresSafeArea())
        .bottomActions(isShown: !isLarge) { buttons }
        .confirmationDialog(T("history.delete.confirm"), isPresented: isAskingDelete, titleVisibility: .visible, presenting: pendingDelete) { check in
            Button(T("history.delete"), role: .destructive) { delete(check) }
        }
    }

    private var isAskingDelete: Binding<Bool> {
        Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })
    }

    /// Größte Schrift: erstes und neuestes Foto stehen vor den Knöpfen, damit der Vergleich im ersten Bild liegt.
    private var largePair: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let first = SmileStory.start(comparable) { CheckStrip(check: first, height: 72) }
            if let newest = comparable.first { CheckStrip(check: newest, height: 72) }
        }
        .padding(.horizontal, -Smile.margin)
    }

    /// Noch leer: die Plätze für die ersten beiden Fotos mit ihrem Datum.
    private var emptyStrips: some View {
        VStack(spacing: 0) {
            SheetStrip(label: T("tab.today"), height: 150, title: T("sheet.first.title"), detail: T("sheet.first.detail"))
            SheetStrip(label: Day.short(PhotoRhythm.nextPhoto(after: .now) ?? .now), height: 150,
                       title: T("sheet.second.title"), detail: T("sheet.second.detail"))
            Rule()
        }
    }

    private var moreButton: some View {
        Button { showsAll = true } label: {
            Text(T("history.between", hiddenCount)).font(.subheadline.weight(.semibold)).foregroundStyle(Smile.accent)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .padding(.horizontal, Smile.margin)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var title: String {
        if checks.isEmpty { return T("history.empty.title") }
        return SmileStory.overall(comparable)?.title ?? T("today.nonePoor.title")
    }

    /// Die eine graue Zeile. Welches Foto nicht zählt, steht in seiner Reihe.
    private var subtitle: String {
        if checks.isEmpty { return T("history.empty.body") }
        return comparable.isEmpty ? T("history.counts.many", 0, checks.count) : scale ?? T("history.scale")
    }

    /// Bei einer echten Veränderung stehen die beiden Stufen da, aus denen sich der Titel ergibt; ist es zu früh, wie viele Fotos fehlen.
    private var scale: String? {
        guard let comparison = SmileStory.comparison(comparable) else { return nil }
        switch comparison.trend {
        case .brighter, .darker:
            return T("history.fromTo.mean", ShadeTrend.step(comparison.first), ShadeTrend.step(comparison.last))
        case .tooEarly: return SmileStory.overall(comparable)?.detail
        case .withinNoise, .notComparable: return nil
        }
    }

    @ViewBuilder
    private var buttons: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            if comparable.count >= 2 {
                Button(T("history.compare")) { path.append(.compare) }.buttonStyle(PillStyle(.soft))
            }
            Button {
                Haptics.tap()
                onScan()
            } label: {
                CameraLabel(T("scan.button"))
            }
            .buttonStyle(PillStyle())
        }
    }

    @ViewBuilder
    private func row(_ check: SmileCheck) -> some View {
        if !check.isGone { shownRow(check) }
    }

    private func shownRow(_ check: SmileCheck) -> some View {
        Button { path.append(.photo(check.id)) } label: {
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 14))
            layout {
                CheckStrip(check: check, height: 96, isSmall: true)
                value(check)
                    .frame(width: isLarge ? nil : 114, alignment: .leading)
                    .padding(.horizontal, isLarge ? Smile.margin : 0)
                    // `CheckStrip` spricht Datum, Spanne und Vergleichbarkeit schon vor.
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) { pendingDelete = check } label: { Label(T("history.delete"), systemImage: "trash") }
        }
        .accessibilityAction(named: T("history.delete")) { pendingDelete = check }
    }

    @ViewBuilder
    private func value(_ check: SmileCheck) -> some View {
        if check.countsInTrend {
            VStack(alignment: .leading, spacing: 3) {
                Text(T("history.step", check.stage)).font(.title3.weight(.semibold)).foregroundStyle(Smile.ink)
                MiniLadder(stage: check.stage, width: isLarge ? 240 : 96, isNewest: check.id == comparable.first?.id)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        } else {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("history.notCounted")).font(.subheadline.weight(.semibold))
                Text(SmileStory.poorReason(check.analysis?.conditions, light: check.light)).font(.footnote)
            }
            .foregroundStyle(Smile.lamp)
            .minimumScaleFactor(0.7)
        }
    }

    private func delete(_ check: SmileCheck) {
        context.delete(check)
        guard context.sichernOderMelden() else { return }
        PhotoRhythm.replan(context)
    }
}

/// Ein Foto aus dem Verlauf: Spanne, Licht und Löschen.
struct PhotoPage: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    let id: UUID
    @State private var confirmDelete = false

    private var check: SmileCheck? { checks.first { $0.id == id } }

    var body: some View {
        ScrollView {
            if let check { content(check) }
        }
        .background(Smile.page.ignoresSafeArea())
        .navigationTitle(check.map { Day.long($0.date) } ?? "")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ check: SmileCheck) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            CheckStrip(check: check, height: 260).padding(.horizontal, -Smile.margin)
            if check.countsInTrend {
                TitleBlock(title: T("group.\(ShadeScale.group(of: check.stage))"), detail: T("result.range", check.lowStage, check.highStage))
                ShadeLadder(range: check.lowStage...max(check.lowStage, check.highStage), label: Day.short(check.date))
            } else {
                TitleBlock(title: T("poor.notCounted"), detail: SmileStory.poorReason(check.analysis?.conditions, light: check.light))
            }
            if let conditions = check.analysis?.conditions {
                Fact(title: T("result.comparability.\(check.comparability.rawValue)"), detail: SmileStory.conditions(conditions, light: check.light))
            }
            if let hint = check.analysis?.checkWithDentist, hint.suggested { DentistHintView(reason: hint.reason) }
            if check.whiteningRaw != WhiteningMethod.none.rawValue, let method = WhiteningMethod(rawValue: check.whiteningRaw) {
                Fact(title: T("result.whitening"), detail: method.title)
            }
            Text(T("result.short")).font(.footnote).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
            Button(T("history.delete"), role: .destructive) { confirmDelete = true }
                .buttonStyle(PillStyle(.soft))
                .confirmationDialog(T("history.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button(T("history.delete"), role: .destructive) { delete(check) }
                }
        }
        .padding(.horizontal, Smile.margin)
        .padding(.bottom, 28)
    }

    private func delete(_ check: SmileCheck) {
        dismiss()
        context.delete(check)
        guard context.sichernOderMelden() else { return }
        PhotoRhythm.replan(context)
    }
}
