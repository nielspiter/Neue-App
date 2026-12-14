import SwiftUI
import PhotoCore

/// Kurze Seite nach dem Fragebogen: drei Schritte und der schnellste Weg zum Speichern.
struct ReadyView: View {
    let onContinue: () -> Void
    @State private var tapped = false

    private var steps: [(String, String, String)] {
        [
            ("square.and.arrow.down", T("ready.step1.title"), T("ready.step1.text")),
            ("calendar", T("ready.step2.title"), T("ready.step2.text")),
            ("basket", T("ready.step3.title"), T("ready.step3.text"))
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Kicker(T("ready.kicker"), color: Palette.tomato)
                    Text(T("ready.title"))
                        .font(.heft(.largeTitle))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("ready.sub"))
                        .font(.body)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 24)

                VStack(spacing: 0) {
                    ForEach(steps.indices, id: \.self) { i in
                        let step = steps[i]
                        HStack(alignment: .top, spacing: 14) {
                            ZStack {
                                Circle().strokeBorder(Palette.tomato, lineWidth: 1.2)
                                Text("\(i + 1)")
                                    .font(.heft(.headline))
                                    .foregroundStyle(Palette.tomato)
                            }
                            .frame(width: 34, height: 34)
                            VStack(alignment: .leading, spacing: 3) {
                                Label(step.1, systemImage: step.0)
                                    .font(.headline)
                                    .foregroundStyle(Palette.ink)
                                Text(step.2)
                                    .font(.subheadline)
                                    .foregroundStyle(Palette.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 12)
                        .accessibilityElement(children: .combine)
                        if i < steps.count - 1 {
                            Divider().overlay(Palette.line)
                        }
                    }
                }
                .heftCard(padding: 16)

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title3)
                        .foregroundStyle(Palette.basil)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("ready.fast.title"))
                            .font(.subheadline.weight(.bold))
                        Text(T("ready.fast.text"))
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Palette.basil)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.basilSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                guard !tapped else { return }
                tapped = true
                Haptics.tap()
                onContinue()
            } label: {
                Text(T("ready.continue"))
            }
            .buttonStyle(FilledButtonStyle())
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Palette.paper)
        }
        .paperBackground()
    }
}
