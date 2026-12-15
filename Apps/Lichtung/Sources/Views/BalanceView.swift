import SwiftUI
import PhotoCore

/// Bilanz nach dem Löschen (Fassung 2, Platz 1 „Auszug“ c1 + Astra-Übernahmen): Kopf „Gelöscht“, große Zahl,
/// Posten mit −MB in einer Karte, „Kann noch weg“, Hinweis „Noch 30 Tage zurückholbar“ mit dem Weg zu „Zuletzt
/// gelöscht“, 6-Monats-Balken und der ehrliche Satz „tatsächlich frei: nicht gemessen“.
struct BalanceView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let result: DeletionResult

    var body: some View {
        let parts = ByteFormat.parts(result.bytes)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("balance.kicker", Fmt.dayTime(result.date))).textRole(.note).foregroundStyle(LStyle.mute)
                    Text(T("balance.title")).lFont(.head(28)).foregroundStyle(LStyle.fg)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text(parts.number).lFont(.display(64)).lineLimit(1).minimumScaleFactor(0.5)
                        Text(parts.unit).lFont(.display(28))
                    }
                    .foregroundStyle(LStyle.fg)
                    Text(T("balance.deleted", result.count)).textRole(.body).foregroundStyle(LStyle.mute)
                }
                .accessibilityElement(children: .combine)

                statement
                trashCard
                history

                Button(T("balance.done")) { dismiss() }
                    .buttonStyle(LButtonStyle(kind: .black))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding(LStyle.gutter)
        }
        .lichtBackground()
    }

    /// Auszug: Posten mit −MB, darunter „Kann noch weg“.
    private var statement: some View {
        VStack(spacing: 0) {
            ForEach(Array(result.lines.enumerated()), id: \.offset) { i, line in
                row(line.title, "−" + Fmt.bytes(line.bytes), strong: false)
                if i < result.lines.count - 1 { ThinRule() }
            }
            if !result.lines.isEmpty {
                Rectangle().fill(LStyle.fg).frame(height: 1)
            }
            row(T("balance.remaining"), Fmt.bytes(result.remaining), strong: true)
        }
        .lCard(padding: 16)
    }

    private func row(_ title: String, _ value: String, strong: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).textRole(strong ? .bodyStrong : .body).foregroundStyle(LStyle.fg).lineLimit(2)
            Spacer(minLength: 8)
            Text(value).lFont(.mono(16, .semibold)).foregroundStyle(LStyle.fg)
        }
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }

    /// „Noch 30 Tage zurückholbar“ + Weg in die Fotos-App.
    private var trashCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("balance.undoTitle")).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
            Text(T("balance.explain")).textRole(.note).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            Text([T("balance.step1"), T("balance.step2"), T("balance.step3"), T("balance.step4")].joined(separator: " › "))
                .textRole(.note).foregroundStyle(LStyle.mute)
            Button {
                if let url = URL(string: "photos-redirect://") { openURL(url) }
            } label: {
                Label(T("balance.openPhotos"), systemImage: "arrow.up.right")
                    .textRole(.bodyStrong).foregroundStyle(LStyle.ac)
            }
            .padding(.top, 2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: LStyle.radius, style: .continuous).fill(LStyle.ac2))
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
                Text(Fmt.bytes(months.reduce(0) { $0 + $1.1 })).lFont(.mono(14, .semibold)).foregroundStyle(LStyle.fg)
            }
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(months.enumerated()), id: \.offset) { i, m in
                    VStack(spacing: 6) {
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(i == months.count - 1 ? LStyle.ac : LStyle.tint)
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
