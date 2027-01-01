import SwiftUI
import UIKit
import PhotoCore
import UniformTypeIdentifiers

/// Nach dem Löschen: wie viele Bilder weg sind, der Balken vom Start nach Speicherplatz, in dem ihr Anteil verblasst, und wann der Platz frei wird.
/// Bewusst „gelöscht“ und nicht „frei“: Frei wird er erst, wenn „Zuletzt gelöscht“ geleert ist (Entscheidung 15.12.2026).
struct BalanceView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let result: DeletionResult
    @State private var fall: Double = 0
    @State private var showsHelp = false

    /// Ohne Bewegung steht der Balken sofort fertig da, ebenso auf Bildschirmfotos.
    private var isStill: Bool { reduceMotion || ShotCurtain.shared.goal != nil }

    var body: some View {
        LPage(title: "", head: .bare, trailing: AnyView(share), foot: AnyView(done), footRolls: false) {
            Text(result.headline).lFont(.welcome).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("balance.count")
            if result.refused > 0 {
                Text(TCount("gone.left", result.refused)).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                    .accessibilityIdentifier("balance.refused")
            }
            SpaceBand(areas: result.areas.map(\.kind), bytes: result.areas.map(\.total), freed: result.areas.map(\.freed), fall: isStill ? 1 : fall).padding(.top, 18)
            VStack(alignment: .leading, spacing: 2) {
                BigNumber(bytes: result.bytes, isEstimate: result.isEstimate)
                Text(T("balance.free")).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 16)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(result.freeLine)
            Button { showsHelp = true } label: { Text(T("balance.helpLink")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle(kind: .soft))
                .padding(.top, 14)
                .accessibilityIdentifier("balance.help")
            if !result.kept.isEmpty {
                keptPhotos.padding(.top, 28)
                if result.remaining.bytes > 0 { left.padding(.top, 14) }
            } else if result.remaining.bytes > 0, let report = store.report {
                SectionHead(title: T("balance.remaining"), value: Fmt.size(result.remaining)).padding(.top, 28)
                SpaceField(areas: FieldArea.all(report), height: LStyle.fieldHeight,
                           captions: typeSize.isAccessibilitySize ? [:] : StartView.captions(report)).padding(.top, 10)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .task { await fade() }
        .onceShown(if: ScreenshotSupport.opens("help")) { showsHelp = true }
        .shotReady(.balance)
        .saldoDialog($showsHelp, title: T("balance.undoTitle"), message: helpText)
        .shotCurtain()
    }

    /// Der Anteil, der weg ist, verblasst im Balken; ein leiser Tick, wenn er steht. Zusammen eine Sekunde, nichts ist dabei gesperrt.
    private func fade() async {
        guard !isStill else { return }
        withAnimation(.easeInOut(duration: 0.8).delay(0.2)) { fall = 1 }
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        if !Task.isCancelled { Haptics.tick() }
    }

    /// Aus jeder durchgesehenen Serie das Bild, das geblieben ist.
    private var keptPhotos: some View {
        let shown = Array(result.kept.prefix(result.kept.count > 8 ? 7 : 8)), more = result.kept.count - shown.count
        return VStack(alignment: .leading, spacing: 10) {
            SectionHead(title: "\(result.kept.count) " + KeptText.label(result.kept.count))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 4) {
                ForEach(shown) { item in
                    Tile(item: item).frame(maxWidth: .infinity).frame(height: 80)
                        .verdict(.stays, size: 22)
                }
                // Die Überschrift nennt alle; was hier nicht zu sehen ist, zählt das letzte Feld.
                if more > 0 { MoreCount(count: more).frame(height: 80) }
            }
            .accessibilityHidden(true)
        }
    }

    private var left: some View { LineRow(title: T("balance.remaining"), value: Fmt.size(result.remaining), strongValue: true) }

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

/// „+34“ in einem eigenen Feld neben den Bildern, nie auf einem Motiv.
struct MoreCount: View {
    let count: Int

    var body: some View {
        RoundedRectangle(cornerRadius: LStyle.thumbRadius, style: .continuous).fill(LStyle.card)
            .overlay { Text("+\(count)").font(.custom(LType.strong, fixedSize: 20)).foregroundStyle(LStyle.fg) }
    }
}

extension DeletionResult {
    /// „106 Bilder gelöscht“. Aus dem Durchgang und bei Videos können auch Videos dabei sein.
    var headline: String { TCount(area == nil || area == .videos ? "gone.mixed" : "gone.photos", count) }

    /// „Bis zu 1,05 GB werden frei, sobald …“: nie, dass der Platz schon frei ist.
    var freeLine: String { T("balance.helpLine", Fmt.size(ByteSum(bytes: bytes, isEstimate: isEstimate))) }
}

/// Das Ergebnis als freistehendes Bild: Anzahl, Balken und Größe, keine Fotos.
struct ResultCard: View {
    let result: DeletionResult

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(result.headline).lFont(.welcome).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            SpaceBand(areas: result.areas.map(\.kind), bytes: result.areas.map(\.total), freed: result.areas.map(\.freed), height: 40).padding(.top, 18)
            Text(result.freeLine).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 18)
            Text("FotoSaldo").lFont(.smallStrong).foregroundStyle(LStyle.mute).padding(.top, 18)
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
