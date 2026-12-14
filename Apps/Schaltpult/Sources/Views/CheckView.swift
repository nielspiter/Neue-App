import SwiftUI

/// „Prüfstrecke in 4 Zeilen“ (Platz 1): vier Prüfpunkte als Strecke mit Lampe und Klartext-Antwort,
/// darunter genau ein nächster Schritt.
struct CheckView: View {
    @Environment(TVStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var result: ConnectionCheck?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("check.title"))
                    Text(store.current?.subtitle ?? T("pult.status.none"))
                        .font(StyleFont.text(15)).foregroundStyle(Palette.sub).padding(.bottom, 16)
                    if let result {
                        ForEach(Array(result.lines.enumerated()), id: \.offset) { i, line in
                            row(i + 1, line, last: i == result.lines.count - 1)
                        }
                        Panel {
                            FieldTitle(text: T("check.next"))
                            Text(T(result.nextStepKey ?? "check.allGood"))
                                .font(StyleFont.text(17, bold: true)).foregroundStyle(Palette.ink)
                            if let d = store.current, !result.allGood {
                                ForEach(Guide.steps(for: d.brand), id: \.self) { key in
                                    Text("· " + T(key)).font(StyleFont.text(14)).foregroundStyle(Palette.sub)
                                }
                            }
                        }
                        .padding(.top, 16)
                    } else {
                        ProgressView().tint(Palette.accent).frame(maxWidth: .infinity).padding(40)
                    }
                    SignalButton(title: T("check.again"), symbol: "arrow.clockwise", filled: false) { Task { await run() } }
                        .padding(.top, 16)
                }
                .padding(16)
            }
            .stellwerkBackground()
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(T("common.done")) { dismiss() }.foregroundStyle(Palette.accent) } }
        }
        .task { await run() }
    }

    private func row(_ n: Int, _ line: ConnectionCheck.Line, last: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Lamp(state: lamp(line.status), size: 18)
                if !last { Rectangle().fill(Palette.ink).frame(width: Palette.rule).frame(maxHeight: .infinity) }
            }
            .frame(width: 18)
            VStack(alignment: .leading, spacing: 3) {
                Text("\(n) · " + T(line.key)).font(StyleFont.label(16)).textCase(.uppercase).foregroundStyle(Palette.ink)
                Text(line.ms.map { T(line.detailKey) + " · \($0) ms" } ?? T(line.detailKey))
                    .font(StyleFont.text(14)).foregroundStyle(Palette.sub)
            }
            .padding(.bottom, 18)
            Spacer()
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func lamp(_ s: ConnectionCheck.Status) -> Lamp.Status {
        switch s {
        case .ok: .ok
        case .warn: .warn
        case .fail: .fail
        case .pending: .off
        }
    }

    private func run() async {
        result = nil
        result = await store.check()
    }
}
