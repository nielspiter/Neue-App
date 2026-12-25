import SwiftUI
import PhotoCore

/// Kurze Einweisung vor dem ersten Foto: drei Bilder-Schritte, damit schon das erste Foto vergleichbar wird.
struct IntroSheet: View {
    @Environment(\.theme) private var theme
    let onStart: () -> Void

    private let steps: [(symbol: String, title: String, detail: String)] = [
        ("window.vertical.open", T("intro.1.title"), T("intro.1.detail")),
        ("doc.fill", T("intro.2.title"), T("intro.2.detail")),
        ("bolt.slash.fill", T("intro.3.title"), T("intro.3.detail")),
        ("mouth.fill", T("intro.4.title"), T("intro.4.detail"))
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    Text(T("intro.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
                        .padding(.top, 28)
                    Text(T("intro.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                                    .fill(theme.accent.opacity(0.12))
                                Image(systemName: step.symbol).font(.title2).foregroundStyle(theme.accent)
                            }
                            .frame(width: 56, height: 56)
                            .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(index + 1). \(step.title)").font(theme.font(.headline, weight: .bold))
                                Text(step.detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
            Button(T("intro.go"), action: onStart)
                .buttonStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .screenBackground()
    }
}
