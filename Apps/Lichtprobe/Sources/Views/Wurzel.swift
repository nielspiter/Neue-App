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

    /// Das gerade gerichtete eigene Foto steht auf der Bezahlseite an erster Stelle.
    private var eigenes: Bildwerk.Paar? {
        guard !pruefung.istBeispiel, let vorher = pruefung.vorschauBild, let nachher = pruefung.gerichtet, pruefung.korrektur != Korrektur() else { return nil }
        return Bildwerk.Paar(vorher: vorher, nachher: nachher)
    }

    var body: some View {
        @Bindable var core = core
        Group {
            if stand == Self.fertig {
                RootView(pruefung: pruefung, serie: serie, tab: $tab)
            } else {
                // Erster Start: dieselbe Seite wie später, nur ohne Menüleiste.
                StartSeite {
                    core.wantsImmediateScan = true
                    withAnimation(.easeInOut) { stand = Self.fertig }
                } beispiel: {
                    stand = Self.fertig
                    Task { await pruefung.beispielLaden() }
                }
            }
        }
        .tint(Farbe.akzent)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            VollSeite(eigenes: eigenes) { core.isPaywallPresented = false }
                .environment(core)
        }
    }
}
