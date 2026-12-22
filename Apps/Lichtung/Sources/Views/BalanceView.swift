import SwiftUI
import UIKit
import PhotoCore
import UniformTypeIdentifiers

/// Bilanz nach dem Löschen: der Auszug mit allen Posten. Sie laufen nacheinander ein, unten die doppelt unterstrichene Summe und die
/// Abrisskante, darunter, was danach kommt. Bewusst „Gelöscht“ und nicht „Frei“: Platz wird erst frei, wenn
/// „Zuletzt gelöscht“ geleert ist (Entscheidung 15.12.2026).
struct BalanceView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let result: DeletionResult
    @State private var revealed = false
    @State private var showsHelp = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(title: T("balance.title"), trailing: AnyView(share), allowsBack: false)
                        Text(T("balance.kicker", Fmt.dayTime(result.date))).textRole(.note).foregroundStyle(LStyle.mute)
                        ReceiptBody(result: result, revealed: revealed, animated: !reduceMotion).padding(.top, 14)
                    }
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                    // Beim Ziehen nach unten bleibt die Fläche oben weiß.
                    .background(LStyle.card.padding(.top, -600))
                    TearEdge()
                    VStack(alignment: .leading, spacing: 0) {
                        help
                        if result.remaining.bytes > 0 {
                            LedgerRow(title: T("balance.remaining"), value: Fmt.size(result.remaining)).padding(.top, 4)
                        }
                        history.padding(.top, 14)
                    }
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 16)
                    .padding(.bottom, 16)
                }
            }
            Button { dismiss() } label: { Text(T("balance.done")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle())
                .accessibilityIdentifier("balance.done")
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 12)
                .padding(.bottom, 14)
        }
        .background(LStyle.bg.ignoresSafeArea())
        .onAppear { revealed = true }
        .alert(T("balance.undoTitle"), isPresented: $showsHelp) {
            Button(T("action.ok"), role: .cancel) {}
        } message: {
            Text(T("balance.explain") + "\n\n"
                 + [T("balance.step1"), T("balance.step2"), T("balance.step3"), T("balance.step4")].joined(separator: " › "))
        }
    }

    private var share: some View {
        ShareLink(item: SharedReceipt(result: result), preview: SharePreview("FotoSaldo")) {
            Image(systemName: "square.and.arrow.up").font(.system(size: 19, weight: .medium)).foregroundStyle(LStyle.fg)
                .frame(width: 44, height: 44, alignment: .trailing)
        }
        .accessibilityLabel(T("balance.share"))
    }

    /// Eine Zeile plus Verweis; die ganze Erklärung öffnet sich auf Tippen.
    private var help: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("balance.helpLine")).font(.system(.subheadline)).foregroundStyle(LStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
            Button { showsHelp = true } label: {
                Text(T("balance.helpLink")).font(.system(.subheadline, weight: .semibold)).foregroundStyle(LStyle.link)
                    .frame(minHeight: 32).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Letzte 6 Monate: gelöscht je Monat als Säulen, laufender Monat in Akzent.
    private var history: some View {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year, .month], from: result.date)) ?? result.date
        let months: [(Date, Int64)] = (0..<6).reversed().compactMap { back in
            guard let d = cal.date(byAdding: .month, value: -back, to: start) else { return nil }
            return (d, store.ledger.month(d).freed)
        }
        let top = max(1, months.map(\.1).max() ?? 1)
        return VStack(alignment: .leading, spacing: 12) {
            SectionHead(title: T("balance.sixMonths"),
                        value: Fmt.size(ByteSum(bytes: months.reduce(0) { $0 + $1.1 }, isEstimate: store.ledger.totalIsEstimate)))
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(months.enumerated()), id: \.offset) { i, m in
                    VStack(spacing: 6) {
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(i == months.count - 1 ? LStyle.ac : LStyle.past)
                            .frame(height: max(4, 72 * CGFloat(Double(m.1) / Double(top))))
                        Text(Fmt.monthShort(m.0)).lFont(.mono(11, .medium)).foregroundStyle(LStyle.mute).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 96)
            .accessibilityHidden(true)
            Text(T("balance.notMeasured")).textRole(.note).foregroundStyle(LStyle.mute)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Posten und Summe: laufen beim Öffnen nacheinander ein.
struct ReceiptBody: View {
    let result: DeletionResult
    var revealed = true
    var animated = false

    var body: some View {
        VStack(spacing: 0) {
            DashRule()
            VStack(spacing: 0) {
                ForEach(Array(result.lines.enumerated()), id: \.offset) { i, line in
                    LedgerRow(title: line.title, value: "−" + Fmt.size(ByteSum(bytes: line.bytes, isEstimate: line.isEstimate)), minHeight: 38)
                        .modifier(RunIn(index: i, revealed: revealed, animated: animated))
                }
            }
            .padding(.vertical, 8)
            DashRule()
            TotalRow(title: T("balance.title"), value: Fmt.size(ByteSum(bytes: result.bytes, isEstimate: result.isEstimate)),
                     note: T("balance.deleted", result.count), size: 28, countID: "balance.count")
                .padding(.top, 14)
                .modifier(RunIn(index: result.lines.count, revealed: revealed, animated: animated))
        }
    }
}

/// Derselbe Auszug mit Kopf und Abrisskante als freistehendes Bild.
struct Receipt: View {
    let result: DeletionResult

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text("FotoSaldo").lFont(.head(22)).foregroundStyle(LStyle.fg)
                Text(T("balance.kicker", Fmt.dayTime(result.date))).textRole(.note).foregroundStyle(LStyle.mute)
                ReceiptBody(result: result).padding(.top, 14)
            }
            .padding(20)
            .background(LStyle.card)
            TearEdge()
        }
    }
}

/// Der Zettel als Bild zum Teilen. Gezeichnet wird erst, wenn wirklich geteilt wird, nicht schon beim Öffnen der Bilanz.
struct SharedReceipt: Transferable {
    let result: DeletionResult

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { receipt in
            try await receipt.png()
        }
        .suggestedFileName("FotoSaldo.png")
    }

    @MainActor func png() throws -> Data {
        let renderer = ImageRenderer(content: Receipt(result: result)
            .frame(width: 340).padding(20).background(Color(white: 0.96)).environment(\.colorScheme, .light))
        renderer.scale = 3
        guard let data = renderer.uiImage?.pngData() else { throw CocoaError(.fileWriteUnknown) }
        return data
    }
}

/// Zeile läuft von oben ein, je 60 ms später als die davor.
private struct RunIn: ViewModifier {
    let index: Int
    let revealed: Bool
    let animated: Bool

    func body(content: Content) -> some View {
        content
            .opacity(revealed || !animated ? 1 : 0)
            .offset(y: revealed || !animated ? 0 : -10)
            .animation(animated ? .easeOut(duration: 0.28).delay(0.15 + 0.06 * Double(index)) : nil, value: revealed)
    }
}
