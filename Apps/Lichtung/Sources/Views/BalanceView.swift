import SwiftUI
import UIKit
import PhotoCore
import UniformTypeIdentifiers

/// Nach dem Löschen: die Zahl, gleich darunter, wann der Platz wirklich frei wird, dann dasselbe Feld wie am Start. Was weg ist, ist
/// hellblau. Bewusst „Gelöscht“ und nicht „Frei“: Platz wird erst frei, wenn „Zuletzt gelöscht“ geleert ist (Entscheidung 15.12.2026).
struct BalanceView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let result: DeletionResult
    @State private var isRevealed = false
    @State private var counted: Double = 0
    @State private var showsHelp = false

    var body: some View {
        LPage(title: T("balance.title"), trailing: AnyView(share), foot: AnyView(done)) {
            CountingNumber(bytes: counted, isEstimate: result.isEstimate)
                .padding(.top, 6)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Fmt.size(ByteSum(bytes: result.bytes, isEstimate: result.isEstimate)))
            Text(TCount(result.area == .series ? "gone.series" : "balance.deleted", result.count)).lFont(.body).foregroundStyle(LStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("balance.count")
            Text(T("balance.helpLine")).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            TextLink(title: T("balance.helpLink")) { showsHelp = true }
            SpaceField(areas: Self.field(result, report: store.report),
                       height: typeSize.isAccessibilitySize ? 220 : LStyle.fieldHeight,
                       captions: typeSize.isAccessibilitySize ? [:] : Self.captions(result, report: store.report),
                       kept: result.kept, isRevealed: isRevealed || reduceMotion)
                .padding(.top, 6)
            // Bei Bedienhilfen-Schrift stehen Namen und Beträge als Zeilen darunter statt an den Flächen.
            if typeSize.isAccessibilitySize {
                let captions = Self.captions(result, report: store.report)
                ForEach(result.areas.map { $0.kind?.rawValue ?? "other" }, id: \.self) { id in
                    if let caption = captions[id] {
                        LineRow(title: caption.title, value: caption.value)
                        ThinRule()
                    }
                }
            }
            if result.remaining.bytes > 0 {
                LineRow(title: T("balance.remaining"), value: Fmt.size(result.remaining), strongValue: true).padding(.top, 6)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .onAppear(perform: reveal)
        .saldoDialog($showsHelp, title: T("balance.undoTitle"), message: helpText)
    }

    /// Erst verschwinden die Kacheln, dann zählt die Zahl hoch.
    private func reveal() {
        isRevealed = true
        if reduceMotion {
            counted = Double(result.bytes)
        } else {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) { counted = Double(result.bytes) }
        }
    }

    static func field(_ result: DeletionResult, report: LibraryReport?) -> [FieldArea] {
        result.areas.map { area in
            FieldArea(id: area.kind?.rawValue ?? "other", bytes: area.total,
                      items: area.kind.flatMap { kind in report.map { FieldArea.pictures(kind, $0) } } ?? [],
                      freed: Double(area.freed) / Double(max(1, area.total)))
        }
    }

    /// Unter jeder Fläche: was davon noch weg kann, oder „Gelöscht“. Die Beträge ergeben zusammen „Kann noch weg“.
    static func captions(_ result: DeletionResult, report: LibraryReport?) -> [String: FieldCaption] {
        let left = ByteFormat.aligned(result.areas.map(\.remaining))
        var captions: [String: FieldCaption] = [:]
        for (area, bytes) in zip(result.areas, left) {
            let isEstimate = area.kind.flatMap { report?.sum($0).isEstimate } ?? false
            captions[area.kind?.rawValue ?? "other"] = FieldCaption(
                title: area.kind?.title ?? T("area.other"),
                value: area.remaining > 0 ? Fmt.size(ByteSum(bytes: bytes, isEstimate: isEstimate)) : T("balance.title"))
        }
        return captions
    }

    private var done: some View {
        Button { dismiss() } label: { Text(T("balance.done")).frame(maxWidth: .infinity) }
            .buttonStyle(LButtonStyle())
            .accessibilityIdentifier("balance.done")
    }

    private var helpText: String {
        let way = [T("balance.step1"), T("balance.step2"), T("balance.step3"), T("balance.step4")].joined(separator: " › ")
        return T("balance.explain") + "\n\n" + way + "\n\n" + T("balance.notMeasured")
    }

    private var share: some View {
        ShareLink(item: SharedResult(result: result), preview: SharePreview("FotoSaldo")) { RoundFace(symbol: "square.and.arrow.up") }
            .accessibilityLabel(T("balance.share"))
    }
}

/// Große Zahl, die beim Öffnen hochzählt.
private struct CountingNumber: View, Animatable {
    var bytes: Double
    let isEstimate: Bool

    var animatableData: Double {
        get { bytes }
        set { bytes = newValue }
    }

    var body: some View { BigNumber(bytes: Int64(bytes), isEstimate: isEstimate) }
}

/// Das Ergebnis als freistehendes Bild: Zahl und Feld, nur blaue und graue Flächen, keine Fotos.
struct ResultCard: View {
    let result: DeletionResult

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("balance.title")).lFont(.title).foregroundStyle(LStyle.fg)
            BigNumber(bytes: result.bytes, isEstimate: result.isEstimate)
            Text(TCount("balance.deleted", result.count)).lFont(.body).foregroundStyle(LStyle.mute)
            SpaceField(areas: BalanceView.field(result, report: nil), height: 220, showsPhotos: false).padding(.top, 16)
            Text("FotoSaldo").lFont(.smallStrong).foregroundStyle(LStyle.mute).padding(.top, 14)
        }
        .padding(24)
        .background(LStyle.bg)
    }
}

/// Das Bild zum Teilen. Gezeichnet wird erst, wenn wirklich geteilt wird.
struct SharedResult: Transferable {
    let result: DeletionResult

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { shared in
            try await shared.png()
        }
        .suggestedFileName("FotoSaldo.png")
    }

    @MainActor func png() throws -> Data {
        let renderer = ImageRenderer(content: ResultCard(result: result)
            .frame(width: 390).environment(\.colorScheme, .light).environment(\.dynamicTypeSize, .large))
        renderer.scale = 3
        guard let data = renderer.uiImage?.pngData() else { throw CocoaError(.fileWriteUnknown) }
        return data
    }
}
