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

/// Unterkante des ersten Bilds einer Seite, von der Oberkante des Inhalts gezählt.
struct PostFold: Equatable {
    /// Bis hierhin ist beim Öffnen alles klar zu sehen.
    var limit: CGFloat
    /// Ab hier ist nichts mehr zu sehen: hinter dem Knopf oder unter dem Rand des iPhones.
    var next: CGFloat

    /// Höhe des weichen Rands über `FootBar`.
    static let fade: CGFloat = 32

    /// `above`: was über dem Inhalt steht, `foot`: Höhe des festen Knopfs, `under`: wie weit Inhalt ohne Knopf noch unter dem Strich
    /// zum Wischen durchscheint. `nil`, solange noch nichts gemessen ist.
    static func make(page: CGFloat, above: CGFloat, foot: CGFloat = 0, under: CGFloat = 36) -> PostFold? {
        guard page > above + foot else { return nil }
        let room: CGFloat = page - above - foot
        return foot > 0 ? PostFold(limit: room - fade, next: room) : PostFold(limit: room, next: room + under)
    }
}

private struct PostFoldKey: EnvironmentKey {
    static let defaultValue: PostFold? = nil
}

extension EnvironmentValues {
    var postFold: PostFold? {
        get { self[PostFoldKey.self] }
        set { self[PostFoldKey.self] = newValue }
    }
}

/// Blöcke untereinander wie in einem `VStack`. Was beim Öffnen unten angeschnitten oder halb verblasst wäre, rutscht ganz darunter:
/// Über Knopf und Leiste steht nie eine halbe Zeile.
struct FoldStack: Layout {
    var fold: PostFold?
    /// So viel darf leer bleiben. Einstieg und Bezahlseite auf dem kleinen iPhone erlauben mehr, damit dort nie eine Zeile angeschnitten ist.
    var gap: CGFloat = FoldStack.maxGap
    /// Platz für einen Hinweis über der Unterkante, falls nicht alles auf das erste Bild passt.
    var cue: CGFloat = 0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: arrange(width: width, subviews: subviews).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = arrange(width: bounds.width, subviews: subviews).tops
        let offer = ProposedViewSize(width: bounds.width, height: nil)
        for (index, top) in tops.enumerated() {
            let point = CGPoint(x: bounds.minX, y: bounds.minY + top)
            subviews[index].place(at: point, anchor: .topLeading, proposal: offer)
        }
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> (tops: [CGFloat], height: CGFloat) {
        let offer = ProposedViewSize(width: width, height: nil)
        let heights: [CGFloat] = subviews.map { $0.sizeThatFits(offer).height }
        let tops = Self.tops(heights: heights, fold: Self.fold(fold, leaving: cue, for: heights), gap: gap)
        guard let top = tops.last, let height = heights.last else { return ([], 0) }
        return (tops, top + height)
    }

    /// Passt alles auf das erste Bild, braucht es keinen Hinweis und keinen Platz dafür.
    static func fold(_ fold: PostFold?, leaving cue: CGFloat, for heights: [CGFloat]) -> PostFold? {
        guard let fold, cue > 0 else { return fold }
        let total: CGFloat = heights.reduce(0, +)
        return total <= fold.limit ? fold : PostFold(limit: fold.limit - cue, next: fold.next)
    }

    /// So viel darf höchstens leer bleiben. Mehr wäre beim Rollen als Loch in der Seite zu sehen.
    static let maxGap: CGFloat = 40

    /// Oberkante jedes Blocks. Ist von ihm mehr als `gap` zu sehen, steht er, wo er ist.
    static func tops(heights: [CGFloat], fold: PostFold?, gap: CGFloat = FoldStack.maxGap) -> [CGFloat] {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            if let fold, height > 0, y < fold.next, y + height > fold.limit, fold.limit - y <= gap { y = fold.next }
            tops.append(y)
            y += height
        }
        return tops
    }
}

/// `FoldStack` mit der Unterkante der Seite, auf der er steht (`SubPage` misst sie).
struct FoldColumn<Content: View>: View {
    @Environment(\.postFold) private var fold
    @ViewBuilder let content: Content

    var body: some View {
        FoldStack(fold: fold) { content }
    }
}

extension View {
    /// Merkt sich die Höhe dieser Ansicht. `onlyGrows`: Die Tastatur zählt nicht mit, sonst springt der Inhalt beim Schreiben.
    func readsHeight(_ height: Binding<CGFloat>, onlyGrows: Bool = false) -> some View {
        background {
            GeometryReader { proxy in
                let value: CGFloat = proxy.size.height
                Color.clear
                    .onAppear { height.wrappedValue = onlyGrows ? max(height.wrappedValue, value) : value }
                    .onChange(of: value) { _, new in height.wrappedValue = onlyGrows ? max(height.wrappedValue, new) : new }
            }
        }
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
    @State private var pageHeight: CGFloat = 0
    @State private var barHeight: CGFloat = 0
    @State private var footHeight: CGFloat = 0

    /// In den größten Schriften bliebe sonst fast eine halbe Seite leer; dort zeigt die angeschnittene Zeile, dass es weitergeht.
    private var fold: PostFold? {
        typeSize.isAccessibilitySize ? nil : PostFold.make(page: pageHeight, above: barHeight + 8, foot: footHeight)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content.environment(\.postFold, fold)
                if typeSize.isAccessibilitySize { foot.padding(.top, 24) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Post.margin)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) { TopBar(title: title, action: onBack) { accessory }.readsHeight($barHeight) }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize, Foot.self != EmptyView.self { FootBar { foot }.readsHeight($footHeight) }
        }
        .background(Palette.surface.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .background { SwipeBack() }
        .readsHeight($pageHeight, onlyGrows: true)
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
