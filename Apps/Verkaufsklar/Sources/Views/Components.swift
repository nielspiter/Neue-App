import SwiftUI
import UIKit
import PhotoCore

/// Vorschaubild eines Gegenstands (quadratisch, mit Symbol, wenn kein Foto da ist).
struct ItemThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var symbol: String = "shippingbox.fill"
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.1)
                    Image(systemName: symbol).font(.system(size: size * 0.38, weight: .semibold)).foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Kleines farbiges Kürzel einer Plattform, z. B. für "online auf".
struct PlatformMark: View {
    @Environment(\.theme) private var theme
    let platform: String
    var active = true

    var body: some View {
        let tint = Marketplaces.find(platform)?.tint ?? theme.accent
        Text(Platforms.name(platform))
            .font(theme.font(.caption2, weight: .bold))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .foregroundStyle(active ? .white : tint)
            .background(active ? AnyShapeStyle(tint) : AnyShapeStyle(tint.opacity(0.12)), in: Capsule())
    }
}

/// Eignung einer Plattform als Punkt mit Text.
struct FitLabel: View {
    @Environment(\.theme) private var theme
    let fit: String

    var body: some View {
        Label {
            Text(Platforms.fitTitle(fit))
        } icon: {
            Circle().fill(color).frame(width: 8, height: 8)
        }
        .font(theme.font(.caption, weight: .semibold))
        .foregroundStyle(color)
    }

    private var color: Color {
        switch fit {
        case "great": return .green
        case "poor": return .red
        default: return .orange
        }
    }
}

/// Stand des Verkaufs als kleine Zeile.
struct StagePill: View {
    @Environment(\.theme) private var theme
    let stage: SaleStage

    var body: some View {
        let (text, icon, tint): (String, String, Color) = {
            switch stage {
            case .ready: return (T("stage.ready"), "doc.text.fill", .orange)
            case .listed: return (T("stage.listed"), "antenna.radiowaves.left.and.right", theme.accent)
            case .sold: return (T("stage.sold"), "shippingbox.fill", .purple)
            case .done: return (T("stage.done"), "checkmark.circle.fill", .green)
            }
        }()
        Label(text, systemImage: icon)
            .font(theme.font(.caption, weight: .semibold))
            .foregroundStyle(tint)
    }
}

/// Karte mit Text und Kopieren-Knopf.
struct CopyCard<Accessory: View>: View {
    @Environment(\.theme) private var theme
    let label: String
    let text: String
    let onCopy: () -> Void
    @ViewBuilder var accessory: () -> Accessory

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text(label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    accessory()
                    Spacer()
                    Button {
                        UIPasteboard.general.string = text
                        Haptics.tick()
                        onCopy()
                    } label: {
                        Label(T("common.copy"), systemImage: "doc.on.doc")
                            .font(theme.font(.caption, weight: .semibold))
                    }
                    .tint(theme.accent)
                    .accessibilityLabel(T("common.copy.a11y", label))
                }
                Text(text)
                    .font(theme.font(.body))
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

extension CopyCard where Accessory == EmptyView {
    init(label: String, text: String, onCopy: @escaping () -> Void) {
        self.init(label: label, text: text, onCopy: onCopy, accessory: { EmptyView() })
    }
}

/// Kurze Rückmeldung unten im Bild ("Titel kopiert").
struct ToastModifier: ViewModifier {
    @Environment(\.theme) private var theme
    @Binding var message: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message {
                    Label(message, systemImage: "checkmark.circle.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(.regularMaterial, in: Capsule())
                        .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                        .padding(.bottom, 24)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .task(id: message) {
                            try? await Task.sleep(nanoseconds: 1_900_000_000)
                            withAnimation { self.message = nil }
                        }
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: message)
    }
}

extension View {
    func toast(_ message: Binding<String?>) -> some View { modifier(ToastModifier(message: message)) }
}

/// Teilen-Menü des Systems für Fotos (und Text), z. B. "Bilder sichern" oder direkt in eine andere App.
struct ActivitySheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Querlaufende Fotoreihe.
struct PhotoStrip: View {
    @Environment(\.theme) private var theme
    let images: [UIImage]
    var height: CGFloat = 150
    var symbol = "shippingbox.fill"

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                if images.isEmpty {
                    ZStack {
                        theme.accent.opacity(0.08)
                        Image(systemName: symbol).font(.system(size: 40, weight: .semibold)).foregroundStyle(theme.accent)
                    }
                    .frame(width: height * 0.85, height: height)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                }
                ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                    Image(uiImage: image)
                        .resizable().scaledToFill()
                        .frame(width: index == 0 ? height * 0.85 : height * 0.62, height: height)
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        .overlay(alignment: .topLeading) {
                            if index == 0 && images.count > 1 {
                                Text(T("photos.cover"))
                                    .font(theme.font(.caption2, weight: .bold))
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(.thinMaterial, in: Capsule())
                                    .padding(8)
                            }
                        }
                        .accessibilityLabel(T("photos.a11y", index + 1, images.count))
                }
            }
        }
    }
}
