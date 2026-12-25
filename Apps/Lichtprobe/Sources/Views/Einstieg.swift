import SwiftUI
import PhotoCore

/// Rahmen der App: beim ersten Start der Einstieg, danach die vier Reiter; darüber die Bezahlseite.
/// Eigener Rahmen statt `CoreRoot`, weil Einstieg und Bezahlseite hier aus dem Probestreifen gebaut sind.
struct Wurzel: View {
    /// Ablage des Kerns für den Stand des Einstiegs: 0 = Anfang, 2 = fertig. `core.resetOnboarding()` löscht sie.
    static let standKey = "core.stage"
    static let fertig = 2

    @Environment(CoreServices.self) private var core
    @AppStorage(Wurzel.standKey) private var stand = 0
    @Bindable var pruefung: Pruefung
    let serie: Serie
    @Binding var tab: String

    var body: some View {
        @Bindable var core = core
        Group {
            if stand == Self.fertig {
                RootView(pruefung: pruefung, serie: serie, tab: $tab)
            } else {
                Einstieg {
                    core.wantsImmediateScan = true
                    withAnimation(.easeInOut) { stand = Self.fertig }
                }
            }
        }
        .tint(Farbe.cyan)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            VollSeite(eigenes: pruefung.istBeispiel ? nil : pruefung.vorschau) { core.isPaywallPresented = false }
                .environment(core)
        }
    }
}

/// Erster Start: ein Foto in fünf Belichtungen bis an den Rand, ein Satz, ein Knopf.
struct Einstieg: View {
    let weiter: () -> Void
    @State private var bilder: [UIImage] = []
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        VStack(spacing: 0) {
            FuenfFelder(bilder: bilder)
                .frame(maxHeight: schrift.isAccessibilitySize ? 220 : .infinity)
                .background(Farbe.flaeche)
                .ignoresSafeArea(edges: .top)
            // Nur sehr große Schrift braucht Rollen, sonst bestimmt der Satz seine Höhe selbst.
            if schrift.isAccessibilitySize { ScrollView { satz }.scrollBounceBehavior(.basedOnSize) } else { satz }
            HauptKnopf(titel: T("q.finish"), aktion: weiter)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .laborGrund()
        .task { if bilder.isEmpty { bilder = await FuenfFelder.belichtungen("kuehl", kraeftig: true) } }
    }

    private var satz: some View {
        Text(T("q.welcome.title"))
            .font(.system(.title, design: .default, weight: .semibold))
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 16)
    }
}
