import SwiftUI

/// Seite nach dem Fragebogen: so entstehen Hausrunden, in vier Schritten. Fragt hier nach dem Standort (nur während der Aufzeichnung).
struct PlanView: View {
    let onContinue: () -> Void
    @Environment(Recorder.self) private var recorder

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title")).font(S.head(30)).foregroundStyle(S.ink)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    ForEach(1..<5) { step in
                        if step > 1 { Rectangle().fill(S.hair).frame(height: 1) }
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(verbatim: "\(step)").font(S.light(34)).foregroundStyle(S.ink).monospacedDigit()
                                .frame(minWidth: 28, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("plan.s\(step)")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                                Text(T("plan.s\(step).d")).font(S.text(15)).foregroundStyle(S.sub)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, minHeight: 84, alignment: .leading)
                        .padding(.vertical, 6)
                        .accessibilityElement(children: .combine)
                    }
                }
                Text(T("plan.private")).font(S.text(14)).foregroundStyle(S.sub)
            }
            .padding(16)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                recorder.requestPermission()
                onContinue()
            } label: { Text(T("plan.go")) }
            .buttonStyle(StartButtonStyle())
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(S.bg)
        }
        .hrScreen()
    }
}
