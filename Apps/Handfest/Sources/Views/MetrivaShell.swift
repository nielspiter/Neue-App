import SwiftUI
import PhotoCore

/// Menüleiste der App: Rechnungen · Angebote · [+ Neu] · Kunden · Mehr.
/// Eigene Leiste statt der des Kerns, weil sie auf Unterseiten ganz verschwindet: Beim Schreiben und Senden gehört der
/// untere Rand allein der Summe und dem Hauptknopf (Prüfbericht D1). Der Plus-Knopf ist Limette, damit je Bildschirm
/// höchstens ein schwarzer Knopf steht (D4).
struct MetrivaShell<Invoices: View, Offers: View, Customers: View, More: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var selection: String
    let hidesBar: Bool
    let onNew: () -> Void
    @ViewBuilder let invoices: () -> Invoices
    @ViewBuilder let offers: () -> Offers
    @ViewBuilder let customers: () -> Customers
    @ViewBuilder let more: () -> More
    @State private var barHeight: CGFloat = 66

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                page(invoices(), id: "invoices")
                page(offers(), id: "offers")
                page(customers(), id: "customers")
                page(more(), id: "more")
            }
            if !hidesBar {
                bar
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(key: ShellBarHeight.self, value: proxy.size.height)
                        }
                    }
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.15) : .snappy(duration: 0.25), value: hidesBar)
        .onPreferenceChange(ShellBarHeight.self) { if $0 > 0 { barHeight = $0 } }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private func page<Content: View>(_ content: Content, id: String) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: hidesBar ? 0 : barHeight).allowsHitTesting(false)
            }
            .tag(id)
            .toolbar(.hidden, for: .tabBar)
    }

    private var bar: some View {
        HStack(alignment: .top, spacing: 0) {
            tab("invoices", T("tab.invoices"), "doc.text")
            tab("offers", T("tab.offers"), "doc.badge.clock")
            Button {
                onNew()
            } label: {
                VStack(spacing: 3) {
                    Image(systemName: "plus")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x101418))
                        .frame(width: 52, height: 52)
                        .background(AppRecipe.lime, in: Circle())
                    if !typeSize.isAccessibilitySize {
                        Text(T("tab.new")).font(.caption2.weight(.medium)).foregroundStyle(Palette.ink).lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .offset(y: -14)
            .padding(.bottom, -14)
            .accessibilityLabel(T("new.a11y"))
            tab("customers", T("tab.customers"), "person.2")
            tab("more", T("tab.more"), "ellipsis")
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .background {
            Palette.card
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) { Rectangle().fill(Palette.edge).frame(height: 1) }
        }
    }

    private func tab(_ id: String, _ title: String, _ symbol: String) -> some View {
        let selected = selection == id
        return Button {
            selection = id
        } label: {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: selected ? .semibold : .regular))
                    .symbolVariant(selected ? .fill : .none)
                    .frame(height: 24)
                if !typeSize.isAccessibilitySize {
                    Text(title)
                        .font(.caption2.weight(selected ? .semibold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .foregroundStyle(selected ? Palette.ink : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityShowsLargeContentViewer { Label(title, systemImage: symbol) }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct ShellBarHeight: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Kopf einer Hauptseite: Titel ganz oben (ohne leere Zeile darüber), rechts Platz für einen Knopf.
struct PageHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center) {
            Text(title)
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing()
        }
        .frame(minHeight: 44)
    }
}

extension PageHeader where Trailing == EmptyView {
    init(title: String) { self.init(title: title) { EmptyView() } }
}

/// Suchfeld im Stil der App (ersetzt das des Systems, das eine leere Zeile über dem Titel erzwingt).
struct SearchBox: View {
    let prompt: String
    @Binding var text: String
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted).accessibilityHidden(true)
            TextField(prompt, text: $text)
                .focused($focused)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !text.isEmpty || focused {
                Button {
                    text = ""
                    focused = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Palette.faint)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.trailing, -12)
                .accessibilityLabel(T("common.cancel"))
            }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 44)
        .background(Palette.field, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
