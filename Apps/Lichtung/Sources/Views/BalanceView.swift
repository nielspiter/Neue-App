import SwiftUI
import PhotoCore

/// Bilanz nach dem Löschen (Entwurf 2 „Ehrliche Bilanz mit Weg dorthin“): große Zahl, Maßstab „jetzt frei / frei
/// nach Leeren“, der Weg zu „Zuletzt gelöscht“ in vier Kästen und die Monats-Bilanz.
struct BalanceView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let result: DeletionResult

    var body: some View {
        let parts = ByteFormat.parts(result.bytes)
        let month = store.ledger.month(result.date)
        let added = store.report?.monthItems.reduce(Int64(0)) { $0 + $1.bytes } ?? 0
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("balance.kicker", Fmt.dayTime(result.date))).lFont(.label).foregroundStyle(LStyle.mute)
                HStack(alignment: .lastTextBaseline, spacing: 10) {
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text(parts.number).lFont(.display(80)).lineLimit(1).minimumScaleFactor(0.5)
                        Text(parts.unit).lFont(.head(26))
                    }
                    .foregroundStyle(LStyle.fg)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("balance.deleted", result.count)).textRole(.note).foregroundStyle(LStyle.fg)
                        Text(T("balance.inTrash")).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                    }
                }
                .accessibilityElement(children: .combine)

                freeScale

                Text(T("balance.explain")).textRole(.body).foregroundStyle(LStyle.fg)
                steps

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("balance.month", Fmt.month(result.date))).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                        Spacer()
                        Text(T("balance.air", Fmt.bytes(max(0, month.freed - added))))
                            .lFont(.mono(12, .bold)).foregroundStyle(month.freed >= added ? LStyle.ok : LStyle.mute)
                    }
                    HeavyRule()
                    line(T("balance.freed"), Fmt.bytes(month.freed), bold: true)
                    line(T("balance.added"), Fmt.bytes(added), bold: false)
                    ForEach(AreaKind.allCases) { area in
                        if let bytes = month.byArea[area.rawValue], bytes > 0 {
                            line(area.title + " · " + T("balance.items", month.countByArea[area.rawValue] ?? 0), Fmt.bytes(bytes), bold: false)
                        }
                    }
                    if let bytes = month.byArea["pass"], bytes > 0 {
                        line(T("tab.pass") + " · " + T("balance.items", month.countByArea["pass"] ?? 0), Fmt.bytes(bytes), bold: false)
                    }
                }
                .padding(.top, 6)

                HStack(spacing: 10) {
                    Button(T("balance.openPhotos")) {
                        if let url = URL(string: "photos-redirect://") { openURL(url) }
                    }
                    .buttonStyle(LButtonStyle(kind: .outline))
                    Button(T("balance.done")) { dismiss() }
                        .buttonStyle(LButtonStyle(kind: .black))
                }
                .padding(.top, 6)
            }
            .padding(LStyle.gutter)
        }
        .lichtBackground()
    }

    /// Maßstab: jetzt frei (noch nichts) gegen frei nach Leeren (schraffiert).
    private var freeScale: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Canvas { context, size in
                        var x: CGFloat = -size.height
                        while x < size.width {
                            var p = Path()
                            p.move(to: CGPoint(x: x, y: size.height))
                            p.addLine(to: CGPoint(x: x + size.height, y: 0))
                            context.stroke(p, with: .color(LStyle.fg), lineWidth: 1)
                            x += 6
                        }
                    }
                    Rectangle().fill(LStyle.ac).frame(width: 3)
                }
                .frame(width: geo.size.width, height: 18)
                .overlay(Rectangle().strokeBorder(LStyle.fg, lineWidth: 1))
            }
            .frame(height: 18)
            HStack {
                Text(T("balance.nowFree")).lFont(.mono(11, .bold)).foregroundStyle(LStyle.ac)
                Spacer()
                Text(T("balance.afterEmpty", Fmt.bytes(result.bytes))).lFont(.mono(11, .bold)).foregroundStyle(LStyle.fg)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var steps: some View {
        HStack(spacing: 6) {
            step(1, T("balance.step1"))
            step(2, T("balance.step2"))
            step(3, T("balance.step3"))
            step(4, T("balance.step4"))
        }
    }

    private func step(_ n: Int, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(n)").lFont(.mono(12, .bold)).foregroundStyle(LStyle.ac)
            Text(text).textRole(.note).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 74, alignment: .topLeading)
        .overlay(Rectangle().strokeBorder(LStyle.fg, lineWidth: 1.5))
    }

    private func line(_ title: String, _ value: String, bold: Bool) -> some View {
        HStack {
            Text(title).textRole(bold ? .bodyStrong : .body).foregroundStyle(LStyle.fg)
            Spacer()
            Text(value).lFont(.mono(13, bold ? .bold : .medium)).foregroundStyle(LStyle.fg)
        }
        .padding(.vertical, 4)
        .overlay(alignment: .bottom) { ThinRule() }
    }
}
