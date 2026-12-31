import PhotoCore
import SwiftUI

// Neue Gestaltung (`LookVariant.bold`) von Start und erster Durchsicht: große Zahl, darunter ein Bildfeld (`BoldField.swift`).

/// Eine echte Gruppe: das Bild, das nach dem Vorschlag der App bleibt, und was dafür gehen kann.
struct PictureGroup: Identifiable, Equatable {
    let stays: LibItem
    let goes: [LibItem]

    var id: String { stays.id }

    /// Die größten Gruppen eines Bereichs. Nur Serien und Duplikate haben welche; ohne Vorschlag gibt es keine Gruppe.
    static func all(_ area: AreaKind, _ report: LibraryReport, most: Int) -> [PictureGroup] {
        switch area {
        case .series:
            let groups: [PictureGroup] = report.series.prefix(most).compactMap { series in
                let away: [LibItem] = series.deletable().map(\.item)
                guard !away.isEmpty, series.members.indices.contains(series.keepIndex) else { return nil }
                return PictureGroup(stays: series.members[series.keepIndex].item, goes: away)
            }
            return groups
        case .duplicates:
            let spared: Set<String> = report.spared ?? []
            let groups: [PictureGroup] = report.duplicates.prefix(most).compactMap { group in
                let away: [LibItem] = group.extras.filter { !spared.contains($0.id) }
                guard let first = group.items.first, !away.isEmpty else { return nil }
                return PictureGroup(stays: first, goes: away)
            }
            return groups
        case .expired, .oldScreenshots, .videos, .blurry:
            return []
        }
    }
}

/// Der Start mit Funden: große Zahl, Bildfeld, große Videos, zuletzt „Unscharf“. Jeder Bereich öffnet sich über sein Bild oder seinen Namen.
struct BoldFilled: View {
    let report: LibraryReport
    /// Läuft gerade eine neue Durchsicht?
    let isScanning: Bool
    /// Hinweis zum begrenzten Zugriff, steht vor der Zahl.
    var notice: AnyView? = nil
    /// Vorgemerktes, steht ganz unten.
    let marked: AnyView
    /// Die neuesten Bilder, die bleiben: Sie stehen da, wenn es noch nichts mit Betrag gibt.
    let kept: [LibItem]
    let onInfo: () -> Void
    let onOpen: (AreaKind) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var onlyVideos: Bool { report.proposed.bytes == 0 && report.bytes(.videos) > 0 }
    /// Noch ohne Betrag („8 zum Prüfen“), dazu alles, wovon nur Verschontes übrig ist.
    private var unread: [AreaKind] { StartView.rows(report).filter { report.bytes($0) == 0 } }

    var body: some View {
        SaldoPage(report: report, tap: .open(onOpen)) {
            if let notice { notice.padding(.top, 8) }
            number
            info.padding(.bottom, LStyle.isShortScreen ? 0 : 6)
        } after: {
            ForEach(unread) { area in
                rule
                Button { onOpen(area) } label: {
                    LineRow(title: area.title, value: StartView.openValue(area, report), opens: true, minHeight: 50)
                }
                .buttonStyle(.plain)
                .accessibilityHint(AreaText.detail(area, report))
                .accessibilityIdentifier("start.area.\(area.rawValue)")
            }
            if !onlyVideos, report.bytes(.videos) > 0 {
                rule
                ownChoice(.videos)
            }
        } tail: {
            if report.count(.blurry) > 0 {
                ThinRule()
                ownChoice(.blurry)
            }
            if SaldoPlan.areas(report).isEmpty { KeptGrid(photos: kept).padding(.bottom, 8) }
            marked
        }
    }

    private var rule: some View { ThinRule().padding(.top, LStyle.isShortScreen ? 5 : 10) }

    private var number: some View {
        let main: ByteSum = onlyVideos ? report.sum(.videos) : report.proposed
        return BigNumber(bytes: main.bytes, isEstimate: main.isEstimate, size: BoldNumber.size)
            .modifier(BoldNumber())
            .accessibilityLabel(T("start.saldo.a11y", Fmt.size(main)))
            .overlay(alignment: .trailing) {
                if isScanning { ProgressView().controlSize(.small).accessibilityLabel(T("scan.running")) }
            }
    }

    /// „können weg“, die Anzahl und das „i“: Dahinter steht auch, dass der Platz erst mit leerem „Zuletzt gelöscht“ frei wird.
    private var info: some View {
        let photos: Int = SaldoPlan.areas(report).reduce(0) { $0 + report.photos($1).count }
        return Button(action: onInfo) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 7) { infoParts(photos) }.lineLimit(1).fixedSize()
                VStack(alignment: .leading, spacing: 2) { infoParts(photos) }.fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("start.info"))
        .accessibilityIdentifier("start.info")
    }

    @ViewBuilder private func infoParts(_ photos: Int) -> some View {
        if onlyVideos {
            Text(T("start.onlyVideos")).lFont(.strong).foregroundStyle(LStyle.fg)
        } else {
            Text(T("start.canGo")).lFont(.section).foregroundStyle(LStyle.fg)
            Text(StartView.count(photos)).lFont(.body).foregroundStyle(LStyle.mute)
        }
        Image(systemName: "info.circle").lFont(.body).foregroundStyle(LStyle.mute)
    }

    /// Große Videos und Unscharfes: nicht mitgezählt, hier wählt man selbst.
    private func ownChoice(_ area: AreaKind) -> some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let sum = Text(StartView.size(area, report) ?? "").lFont(.body).foregroundStyle(LStyle.mute)
        return Button { onOpen(area) } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(area.title).lFont(.body).foregroundStyle(LStyle.fg)
                    if isLarge { sum }
                    Text(T("videos.pick")).lFont(.small).foregroundStyle(LStyle.mute)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !isLarge { sum.lineLimit(1).fixedSize() }
                Chevron()
            }
            .padding(.vertical, isLarge ? 10 : 0)
            .frame(minHeight: LStyle.isShortScreen ? 50 : 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(AreaText.detail(area, report))
        .accessibilityIdentifier("start.area.\(area.rawValue)")
    }
}

/// Die große Zahl ganz oben, ohne Seitentitel: Der Leerraum der Schrift über und unter den Ziffern fällt zum Teil weg.
struct BoldNumber: ViewModifier {
    @MainActor static var size: CGFloat { LStyle.isShortScreen ? 64 : 84 }

    func body(content: Content) -> some View {
        content
            .padding(.top, -8)
            .padding(.bottom, LStyle.isShortScreen ? -12 : -10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Erste Durchsicht in der neuen Gestaltung: Anteil als Zahl und Balken, darunter die Funde schon im selben Bildfeld wie danach auf dem Start.
/// Antippen zeigt hier nur das Bild groß.
struct BoldScanning: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewing: LibItem?

    var body: some View {
        content.mediaViewer($viewing)
    }

    @ViewBuilder private var content: some View {
        if !store.finds.isEmpty, let report = store.foundSoFar {
            SaldoPage(report: report, tap: .view({ viewing = $0 })) {
                state.accessibilityElement(children: .combine)
                // Beides gehört ins erste Bild, noch vor die Funde: Nichts wird hochgeladen, nichts ist schon gelöscht.
                Hint(T("scan.running.detail")).padding(.top, 4)
                Hint(T("scan.found.hint")).padding(.top, 4).padding(.bottom, LStyle.isShortScreen ? 10 : 14)
            } after: {
                EmptyView()
            } tail: {
                EmptyView()
            }
            .accessibilityIdentifier("scan.found")
        } else {
            VStack(alignment: .leading, spacing: 0) {
                state.accessibilityElement(children: .combine)
                Text(T("scan.running")).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                Text(T("scan.running.detail")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            }
        }
    }

    private var state: some View {
        let percent: Int = Int((store.progress * 100).rounded())
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(percent)").font(.custom(LType.light, fixedSize: BoldNumber.size)).tracking(-3)
                Text("%").font(.custom(LType.light, fixedSize: BoldNumber.size / 2))
            }
            .foregroundStyle(LStyle.fg)
            .modifier(BoldNumber())
            ShareBar(fraction: store.progress)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.3), value: store.progress)
                .padding(.top, 10)
            if !store.finds.isEmpty {
                Text(foundText).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
        }
    }

    private var foundText: String {
        let amount: String = T("scan.found", Fmt.size(store.finds))
        return amount + ", " + TCount("series.count", store.finds.count)
    }
}
