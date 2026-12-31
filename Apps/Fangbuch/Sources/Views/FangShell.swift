import SwiftUI
import PhotoCore

/// Menüleiste der App: vier Reiter, der gewählte in Schriftfarbe. Alle Zeichen liegen in gleich hohen Feldern, darum stehen die Wörter
/// auf einer Linie. Die Leiste liegt unter dem Inhalt, nie darüber: Sie verdeckt nichts. Der Weg zur Kamera steht auf „Heute“ als
/// voller Knopf darüber (`scanBar`), auf den anderen Reitern leise neben dem Titel (`FangTabTitle`).
struct FangShell: View {
    let tabs: [ShellTab]
    @Binding var selection: String
    /// Neue Gestaltung auf „Heute“: Das Wasser reicht bis unter die Leiste, ihre Schrift ist dann hell.
    var isUnderWater = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        .tag(tab.id)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            .overlay(alignment: .bottom) { CatchUndoBar() }
            bar
        }
        .background(FangStyle.paper.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bar: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(tabs) { item($0) }
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .padding(.bottom, 2)
        // Vor dem Grund: Nur die Zeichen wechseln in die dunkle Fassung, die Wassertiefe folgt dem Gerät.
        .environment(\.colorScheme, isUnderWater ? .dark : scheme)
        .background((isUnderWater ? BoldWater.deep : FangStyle.paper).ignoresSafeArea(edges: .bottom))
        // Trennt auf Unterseiten ohne festen Knopf den rollenden Text von der Leiste.
        .overlay(alignment: .top) {
            if !isUnderWater { Rectangle().fill(FangStyle.hairline).frame(height: 1).accessibilityHidden(true) }
        }
    }

    private func item(_ tab: ShellTab) -> some View {
        let isOn = selection == tab.id
        return Button {
            if !isOn { Haptics.tick() }
            selection = tab.id
        } label: {
            VStack(spacing: 2) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: isOn ? .semibold : .regular))
                    .symbolVariant(isOn ? .fill : .none)
                    .frame(height: 30)
                // Wie bei der Leiste des Systems wächst das Wort nicht mit; langes Drücken zeigt den Reiter groß.
                Text(tab.title)
                    .font(.system(size: 11, weight: isOn ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(isOn ? FangStyle.ink : FangStyle.sub)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Der volle Knopf „Fang fotografieren“ über der Menüleiste, nur auf „Heute“.
private struct ScanBar: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onScan: () -> Void

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                Haptics.tap()
                onScan()
            } label: {
                if typeSize.isAccessibilitySize {
                    Text(T("scan.short")).lineLimit(1)
                } else {
                    HStack(spacing: 10) {
                        Image(systemName: "camera").font(.system(size: 18, weight: .semibold)).accessibilityHidden(true)
                        Text(T("scan.button"))
                    }
                }
            }
            .buttonStyle(FangPrimaryButtonStyle())
            .accessibilityLabel(T("scan.button"))
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, typeSize.isAccessibilitySize ? 12 : 16)
            .padding(.bottom, 8)
            // Der Inhalt läuft weich aus, statt an einer harten Kante abzubrechen. Sehr große Schrift trennt eine Linie.
            .background {
                VStack(spacing: 0) {
                    if typeSize.isAccessibilitySize {
                        Rectangle().fill(FangStyle.hairline).frame(height: 1)
                    } else {
                        LinearGradient(colors: [FangStyle.paper.opacity(0), FangStyle.paper], startPoint: .top, endPoint: .bottom)
                            .frame(height: 16)
                    }
                    FangStyle.paper
                }
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
            }
        }
    }
}

extension View {
    func scanBar(_ onScan: @escaping () -> Void) -> some View { modifier(ScanBar(onScan: onScan)) }
}
