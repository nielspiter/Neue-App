import SwiftUI

/// Der Entdecken-Moment: Foto im Rahmen, Scan-Strahl, wechselnde Texte, leichte Vibration.
struct DiscoveryView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let steps: [String]

    @State private var stepIndex = 0
    @State private var beamDown = false
    @State private var appeared = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .blur(radius: 30)
                .opacity(0.45)

            VStack(spacing: 34) {
                Spacer()
                photoFrame
                VStack(spacing: 14) {
                    Text(steps.isEmpty ? "" : steps[stepIndex])
                        .font(theme.font(.title3, weight: .semibold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .id(stepIndex)
                        .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                    HStack(spacing: 8) {
                        ForEach(steps.indices, id: \.self) { index in
                            Capsule()
                                .fill(index <= stepIndex ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.white.opacity(0.25)))
                                .frame(width: index == stepIndex ? 26 : 8, height: 8)
                        }
                    }
                    .animation(.spring, value: stepIndex)
                }
                .frame(height: 90)
                Spacer()
            }
            .padding(.horizontal, 28)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L("discovery.accessibility"))
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { appeared = true }
            withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) { beamDown = true }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulse = true }
        }
        .task {
            guard steps.count > 1 else { return }
            for index in 1..<steps.count {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
                Haptics.tick()
                withAnimation(.spring(response: 0.4)) { stepIndex = index }
            }
        }
    }

    private var photoFrame: some View {
        let side: CGFloat = 260
        return ZStack(alignment: .top) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipped()
            // Scan-Strahl
            LinearGradient(colors: [theme.accent.opacity(0), theme.accent.opacity(0.55), theme.accentSecondary.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 70)
                .overlay(alignment: .center) {
                    Rectangle().fill(.white.opacity(0.9)).frame(height: 2).shadow(color: theme.accent, radius: 8)
                }
                .offset(y: beamDown ? side - 70 : 0)
                .blendMode(.screen)
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(theme.gradient, lineWidth: 4)
                .shadow(color: theme.accent.opacity(pulse ? 0.9 : 0.3), radius: pulse ? 22 : 8)
        }
        .scaleEffect(appeared ? 1 : 0.7)
        .rotationEffect(.degrees(appeared ? 0 : -6))
        .opacity(appeared ? 1 : 0)
    }
}
