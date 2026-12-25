import SwiftUI
import UIKit
import PhotoCore

/// Runder Knopf im Kopf einer Seite, 44 Punkt.
struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.field, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Kopf einer Seite: links zurück oder schließen, daneben der Name. Deckt den Streifen hinter der Uhr.
struct TopBar<Trailing: View>: View {
    var title = ""
    var subtitle = ""
    var symbol = "chevron.left"
    var label = CoreText.current("common.back")
    let action: () -> Void
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            RoundButton(symbol: symbol, label: label, action: action)
            VStack(alignment: .leading, spacing: 1) {
                if !title.isEmpty {
                    Text(title).font(.post(size: 17, strong: true)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                }
                if !subtitle.isEmpty { Text(subtitle).font(.post(.subheadline)).foregroundStyle(Palette.soft) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            // Der Kopf bleibt schmal, damit bei großer Schrift Platz für den Inhalt ist.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Spacer(minLength: 0)
            trailing
        }
        .padding(.horizontal, Post.margin)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.surface, ignoresSafeAreaEdges: .top)
    }
}

extension TopBar where Trailing == EmptyView {
    init(title: String = "", subtitle: String = "", symbol: String = "chevron.left", label: String = CoreText.current("common.back"),
         action: @escaping () -> Void) {
        self.init(title: title, subtitle: subtitle, symbol: symbol, label: label, action: action, trailing: { EmptyView() })
    }
}

/// Unterseite: Kopf, rollender Inhalt, unten auf Wunsch der Hauptknopf (bei sehr großer Schrift rollt er mit).
struct SubPage<Content: View, Foot: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    /// Knopf rechts im Kopf.
    var accessory: AnyView? = nil
    let onBack: () -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let foot: Foot

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content
                if typeSize.isAccessibilitySize { foot.padding(.top, 24) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Post.margin)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) { TopBar(title: title, action: onBack) { accessory } }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize, Foot.self != EmptyView.self { FootBar { foot } }
        }
        .background(Palette.surface.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .background { SwipeBack() }
    }
}

extension SubPage where Foot == EmptyView {
    init(title: String, onBack: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.init(title: title, onBack: onBack, content: content, foot: { EmptyView() })
    }
}

/// Fester Streifen für den Hauptknopf.
struct FootBar<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.horizontal, Post.margin)
            .padding(.vertical, 10)
            .background(Palette.surface, ignoresSafeAreaEdges: .bottom)
            // Rollender Text läuft weich unter den Knopf, statt mitten in der Zeile abgeschnitten zu werden.
            .overlay(alignment: .top) {
                LinearGradient(colors: [Palette.surface.opacity(0), Palette.surface], startPoint: .top, endPoint: .bottom)
                    .frame(height: 32)
                    .offset(y: -32)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// Zeile zum Antippen: Titel, Nebentext, Pfeil.
struct PostRow: View {
    let title: String
    var detail = ""
    var strong = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.post(size: 17, strong: strong)).foregroundStyle(Palette.ink)
                    if !detail.isEmpty {
                        Text(detail).font(.post(.subheadline)).foregroundStyle(Palette.soft).lineLimit(3)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, minHeight: detail.isEmpty ? 56 : 76, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) { Rule() }
    }
}

struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Palette.soft)
            .accessibilityHidden(true)
    }
}

/// Zurück durch Wischen vom Rand, auch wenn die Leiste von iOS ausgeblendet ist.
struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { Host() }
    func updateUIViewController(_ controller: UIViewController, context: Context) {}

    private final class Host: UIViewController, UIGestureRecognizerDelegate {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.delegate = self
            navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
        }
    }
}
