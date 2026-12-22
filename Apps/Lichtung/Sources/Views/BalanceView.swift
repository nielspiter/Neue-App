import SwiftUI
import UIKit
import PhotoCore
import UniformTypeIdentifiers

/// Bilanz nach dem Löschen (Lichtung-D4): ein Kassenzettel mit gezahnter Unterkante. Die Posten laufen nacheinander ein,
/// unten die doppelt unterstrichene Summe. Bewusst „Gelöscht“ und nicht „Frei“: Platz wird erst frei, wenn
/// „Zuletzt gelöscht“ geleert ist (Entscheidung 15.12.2026).
struct BalanceView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let result: DeletionResult
    @State private var revealed = false
    @State private var showsHelp = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text(T("balance.title")).lFont(.head(28)).foregroundStyle(LStyle.fg)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    ShareLink(item: SharedReceipt(result: result), preview: SharePreview("FotoSaldo")) {
                        Image(systemName: "square.and.arrow.up").font(.system(size: 19, weight: .medium)).foregroundStyle(LStyle.fg)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(T("balance.share"))
                }
                Receipt(result: result, revealed: revealed, animated: !reduceMotion)
                    .shadow(color: Color.black.opacity(0.07), radius: 10, x: 0, y: 5)
                help
                if result.remaining > 0 {
                    HStack {
                        Text(T("balance.remaining")).foregroundStyle(LStyle.fg)
                        Spacer(minLength: 8)
                        Text(Fmt.bytes(result.remaining)).foregroundStyle(LStyle.sub)
                    }
                    .textRole(.body)
                    .accessibilityElement(children: .combine)
                }
                history
                Button { dismiss() } label: { Text(T("balance.done")).frame(maxWidth: .infinity) }
                    .buttonStyle(LButtonStyle())
                    .accessibilityIdentifier("balance.done")
            }
            .padding(LStyle.gutter)
        }
        .lichtBackground()
        .onAppear { revealed = true }
        .alert(T("balance.undoTitle"), isPresented: $showsHelp) {
            Button(T("balance.openPhotos")) { openPhotos() }
            Button(T("action.ok"), role: .cancel) {}
        } message: {
            Text(T("balance.explain") + "\n\n"
                 + [T("balance.step1"), T("balance.step2"), T("balance.step3"), T("balance.step4")].joined(separator: " › "))
        }
    }

    /// Eine Zeile plus Verweis; die ganze Erklärung öffnet sich auf Tippen.
    private var help: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("balance.helpLine")).font(.system(.subheadline)).foregroundStyle(LStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
            Button { showsHelp = true } label: {
                Text(T("balance.helpLink")).font(.system(.subheadline, weight: .semibold)).foregroundStyle(LStyle.ac)
                    .frame(minHeight: 32).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func openPhotos() {
        if let url = URL(string: "photos-redirect://") { openURL(url) }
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
            HStack(alignment: .firstTextBaseline) {
                Text(T("balance.sixMonths")).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                Spacer()
                Text(Fmt.bytes(months.reduce(0) { $0 + $1.1 })).lFont(.mono(15, .semibold)).foregroundStyle(LStyle.fg)
            }
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(months.enumerated()), id: \.offset) { i, m in
                    VStack(spacing: 6) {
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(i == months.count - 1 ? LStyle.ac : LStyle.color(.videos))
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
        .lCard(padding: 16)
        .accessibilityElement(children: .combine)
    }
}

/// Der Zettel selbst: Kopf, Posten, doppelt unterstrichene Summe. Wird auch als Bild geteilt.
struct Receipt: View {
    let result: DeletionResult
    var revealed = true
    var animated = false

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 2) {
                Text("FotoSaldo").textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                Text(T("balance.kicker", Fmt.dayTime(result.date))).textRole(.note).foregroundStyle(LStyle.mute)
            }
            .padding(.top, 20)
            .padding(.bottom, 14)
            dashes
            VStack(spacing: 10) {
                ForEach(Array(result.lines.enumerated()), id: \.offset) { i, line in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(line.title).lineLimit(2)
                        Spacer(minLength: 8)
                        Text("−" + Fmt.bytes(line.bytes))
                    }
                    .textRole(.body)
                    .foregroundStyle(LStyle.fg)
                    .accessibilityElement(children: .combine)
                    .modifier(RunIn(index: i, revealed: revealed, animated: animated))
                }
            }
            .padding(.vertical, 14)
            dashes
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("balance.title")).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                    Text(T("balance.deleted", result.count)).textRole(.note).foregroundStyle(LStyle.mute)
                        .accessibilityIdentifier("balance.count")
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 3) {
                    Text(Fmt.bytes(result.bytes)).lFont(.mono(28, .semibold)).foregroundStyle(LStyle.fg)
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Rectangle().fill(LStyle.fg).frame(height: 1.5)
                    Rectangle().fill(LStyle.fg).frame(height: 1.5)
                }
                .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.top, 14)
            .padding(.bottom, 28)
            .modifier(RunIn(index: result.lines.count, revealed: revealed, animated: animated))
        }
        .padding(.horizontal, 20)
        .background(ReceiptShape(tooth: 6).fill(LStyle.card))
    }

    private var dashes: some View {
        Line().stroke(LStyle.edge, style: StrokeStyle(lineWidth: 1, dash: [4, 4])).frame(height: 1).accessibilityHidden(true)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            Path { p in
                p.move(to: CGPoint(x: rect.minX, y: rect.midY))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            }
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

/// Streifen mit gezahnter Unterkante.
struct ReceiptShape: Shape {
    var tooth: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        let count = max(1, Int((rect.width / (tooth * 2)).rounded()))
        let step = rect.width / CGFloat(count)
        let base = rect.maxY - tooth
        return Path { p in
            p.move(to: CGPoint(x: rect.minX, y: rect.minY + 4))
            p.addQuadCurve(to: CGPoint(x: rect.minX + 4, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX - 4, y: rect.minY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + 4), control: CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: base))
            for i in 0..<count {
                let right = rect.maxX - CGFloat(i) * step
                p.addLine(to: CGPoint(x: right - step / 2, y: rect.maxY))
                p.addLine(to: CGPoint(x: right - step, y: base))
            }
            p.closeSubpath()
        }
    }
}
