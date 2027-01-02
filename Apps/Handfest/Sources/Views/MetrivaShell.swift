import SwiftUI
import PhotoCore

/// Menüleiste der App: Rechnungen · Angebote · [+ Neu] · Kunden · Mehr.
/// Eigene Leiste statt der des Kerns, weil sie auf Unterseiten ganz verschwindet: Beim Schreiben und Senden gehört der
/// untere Rand allein der Summe und dem Hauptknopf (Prüfbericht D1). „Neu“ ist die schwarze Kapsel in der Mitte; der
/// gewählte Bereich ist schwarz und fett, sonst nichts.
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
    /// Was die Leiste samt Streifen darunter vom unteren Bildschirmrand aus verdeckt.
    @State private var barCover: CGFloat = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                page(invoices(), id: "invoices")
                page(offers(), id: "offers")
                page(customers(), id: "customers")
                page(more(), id: "more")
            }
            .environment(\.shellBarCover, barCover)
            if !hidesBar {
                bar
                    .background {
                        GeometryReader { proxy in
                            Color.clear
                                .preference(key: ShellBarHeight.self, value: proxy.size.height)
                                .preference(key: ShellBarCover.self, value: proxy.size.height + proxy.safeAreaInsets.bottom)
                        }
                    }
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.15) : .snappy(duration: 0.25), value: hidesBar)
        .onPreferenceChange(ShellBarHeight.self) { if $0 > 0 { barHeight = $0 } }
        .onPreferenceChange(ShellBarCover.self) { if $0 > 0 { barCover = $0 } }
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
            tab("offers", T("tab.offers"), "checkmark.rectangle.portrait")
            newButton
            tab("customers", T("tab.customers"), "person.2")
            tab("more", T("tab.more"), "ellipsis")
        }
        .padding(.horizontal, 6)
        .padding(.top, 5)
        .background {
            Palette.canvas
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) { Hairline() }
        }
    }

    private var newButton: some View {
        let isLarge = typeSize.isAccessibilitySize
        return Button {
            onNew()
        } label: {
            VStack(spacing: 2) {
                Image(systemName: "plus")
                    .font(.system(size: isLarge ? 24 : 18, weight: .semibold))
                    .foregroundStyle(Palette.onButton)
                    .frame(width: isLarge ? 60 : 46, height: isLarge ? 42 : 31)
                    .background(Palette.button, in: Capsule())
                if !isLarge { word(T("tab.new"), isSelected: true) }
            }
            .frame(maxWidth: .infinity, minHeight: 49)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("new.a11y"))
        .accessibilityShowsLargeContentViewer { Label(T("tab.new"), systemImage: "plus") }
    }

    private func word(_ text: String, isSelected: Bool) -> some View {
        Text(text)
            .font(.appSize(11.5, isSelected ? .semibold : .medium, relativeTo: .caption2))
            .foregroundStyle(isSelected ? Palette.ink : Palette.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }

    private func tab(_ id: String, _ title: String, _ symbol: String) -> some View {
        let isSelected = selection == id
        let isLarge = typeSize.isAccessibilitySize
        return Button {
            selection = id
        } label: {
            VStack(spacing: 2) {
                Image(systemName: symbol)
                    .font(.system(size: isLarge ? 28 : 20, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Palette.ink : Palette.muted)
                    .frame(height: isLarge ? 42 : 31)
                if !isLarge { word(title, isSelected: isSelected) }
            }
            .frame(maxWidth: .infinity, minHeight: 49)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityShowsLargeContentViewer { Label(title, systemImage: symbol) }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ShellBarHeight: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

private struct ShellBarCover: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

private struct ShellBarCoverKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// So viel verdeckt die Menüleiste vom unteren Bildschirmrand aus; 0 = noch nicht gemessen.
    var shellBarCover: CGFloat {
        get { self[ShellBarCoverKey.self] }
        set { self[ShellBarCoverKey.self] = newValue }
    }
}

/// Kopf einer Hauptseite: Titel ganz oben (ohne leere Zeile darüber), rechts Platz für einen Knopf.
struct PageHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center) {
            Text(title)
                .font(.app(.largeTitle, .semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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

/// Lupe im Kopf einer Seite: Das Suchfeld erscheint erst, wenn jemand sucht.
struct SearchToggle: View {
    @Binding var isSearching: Bool
    @Binding var text: String
    var ground: Color = Palette.soft
    var ink: Color = Palette.ink

    var body: some View {
        Button {
            withMotion(.snappy(duration: 0.2)) { isSearching.toggle() }
            if !isSearching { text = "" }
        } label: {
            RoundIcon(symbol: isSearching ? "xmark" : "magnifyingglass", ground: ground, ink: ink)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isSearching ? T("common.close") : T("common.search"))
    }
}

/// Suchfeld im Stil der App (ersetzt das des Systems, das eine leere Zeile über dem Titel erzwingt).
struct SearchBox: View {
    let prompt: String
    @Binding var text: String
    /// Eben aufgeklappt: gleich tippen. Steht das Feld immer da, wartet es auf einen Tipp.
    var isFocusedAtOnce = true
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted).accessibilityHidden(true)
            TextField(prompt, text: $text)
                .focused($focused)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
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
        .onAppear { if isFocusedAtOnce { focused = true } }
        .padding(.horizontal, 12)
        .frame(minHeight: 44)
        .background(Palette.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
