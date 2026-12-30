import SwiftUI

/// Seite nach dem Fragebogen: so entstehen Hausrunden, in vier Schritten. Nach dem Standort fragt iOS erst beim ersten Start einer Einheit (`Recorder.start`).
struct PlanView: View {
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageTitle(T("plan.title"))
                VStack(spacing: 0) {
                    ForEach(1..<5) { step in
                        if step > 1 { Rectangle().fill(S.hair).frame(height: 1) }
                        HStack(alignment: .top, spacing: 14) {
                            Text(verbatim: "\(step)").font(S.light(36)).foregroundStyle(S.ink).monospacedDigit().hrLine(36, 32)
                                .frame(minWidth: 28, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("plan.s\(step)")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                                Text(T("plan.s\(step).d")).font(S.text(15)).foregroundStyle(S.sub)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 14)
                        .accessibilityElement(children: .combine)
                    }
                }
                Text(T("plan.private")).font(S.text(14)).foregroundStyle(S.sub)
            }
            .padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                onContinue()
            } label: { Text(T("plan.go")) }
            .buttonStyle(StartButtonStyle())
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(S.bg)
        }
        .hrScreen()
    }
}
