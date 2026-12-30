import SwiftUI
import SwiftData
import UIKit
import UserNotifications

/// Unter einer Wache, die die App nicht selbst prüft: links der Grund, rechts die eine Handlung, die hilft.
struct StoerungsZeile: View {
    let stoerung: Stoerung
    /// Für VoiceOver: zu welcher Wache die Handlung gehört.
    let name: String
    let behebe: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        FlexRow {
            Text(stoerung.grund).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            Handlung(title: stoerung.tat, action: behebe).fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
                .accessibilityLabel(stoerung.tat + ", " + name)
                .accessibilityIdentifier("fixWatch")
        }
        .frame(minHeight: 32)
    }
}

/// Link nachtragen oder Preis eintragen, aus der Liste und von der Seite einer Wache. Geht der Link nicht, sagt ein Fenster warum.
struct Behebung: ViewModifier {
    @Binding var linkFuer: Watch?
    @Binding var preisFuer: Watch?
    @Environment(\.modelContext) private var context
    @State private var eingabe = ""
    @State private var fehlt = false
    @State private var grund = ""

    private var fragt: Binding<Bool> { Binding(get: { linkFuer != nil }, set: { if !$0 { linkFuer = nil } }) }

    func body(content: Content) -> some View {
        content
            .alert(T(linkFuer.map(Pruefstand.hatLink) == true ? "shops.add" : "shops.addLink"), isPresented: fragt, presenting: linkFuer) { w in
                TextField(T("add.way.link"), text: $eingabe).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button(T("action.cancel"), role: .cancel) { eingabe = "" }
                Button(T("action.save")) { sichere(w) }
            }
            .alert(grund, isPresented: $fehlt) { Button {} label: { Text(verbatim: "OK") } }
            .sheet(item: $preisFuer) { ManualPriceSheet(watch: $0) }
    }

    private func sichere(_ w: Watch) {
        let hindernis = w.nimmLink(eingabe)
        eingabe = ""
        Task {
            if let hindernis {
                grund = hindernis
                // Erst muss das erste Fenster zu sein, sonst verschluckt iOS das zweite.
                try? await Task.sleep(for: .milliseconds(500))
                fehlt = true
                return
            }
            guard context.halteFest() else { return }
            await WatchService.check(w)
            try? context.save()
        }
    }
}

/// Fragt nach dem Versand. Ist der Betrag nicht lesbar, sagt es ein zweites Fenster.
struct VersandFrage: ViewModifier {
    let watch: Watch
    @Binding var offen: Bool
    /// Steht beim Öffnen schon im Feld.
    @Binding var eingabe: String
    @Environment(\.modelContext) private var context
    @State private var fehlt = false
    @State private var grund = ""

    func body(content: Content) -> some View {
        content
            .alert(T("add.shipping"), isPresented: $offen) {
                TextField(T("add.shipping"), text: $eingabe).keyboardType(.decimalPad)
                Button(T("action.cancel"), role: .cancel) {}
                Button(T("action.save"), action: sichere)
            }
            .alert(grund, isPresented: $fehlt) { Button {} label: { Text(verbatim: "OK") } }
    }

    private func sichere() {
        guard let hindernis = watch.nimmVersand(eingabe) else {
            context.halteFest()
            return
        }
        grund = hindernis
        Task {
            // Erst muss das erste Fenster zu sein, sonst verschluckt iOS das zweite.
            try? await Task.sleep(for: .milliseconds(500))
            fehlt = true
        }
    }
}

/// Mitteilungen sind aus. Ein Tipp öffnet die Mitteilungs-Einstellungen dieser App.
struct MitteilungenAus: View {
    let text: String
    @Environment(\.openURL) private var openURL

    var body: some View {
        FlexRow {
            Image(systemName: "bell.slash").font(.system(size: 18, weight: .medium)).frame(width: 22).foregroundStyle(Palette.up).accessibilityHidden(true)
            Text(text).schrift(.neben).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Handlung(title: T("list.notif.open")) {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
            .accessibilityIdentifier("openNotificationSettings")
        }
        .padding(.vertical, 10)
        .frame(minHeight: 52)
        .overlay(alignment: .top) { GaugeRule() }
        .overlay(alignment: .bottom) { GaugeRule() }
    }
}

/// Merkt sich, ob Mitteilungen in den iPhone-Einstellungen abgeschaltet sind, auch nach der Rückkehr von dort.
struct Mitteilungsstand: ViewModifier {
    @Binding var aus: Bool
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .task { await sieNach() }
            .onChange(of: phase) { _, neu in
                if neu == .active { Task { await sieNach() } }
            }
    }

    @MainActor private func sieNach() async {
        guard !ShotDemo.isShot else { return aus = ShotDemo.problems }
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        aus = settings.authorizationStatus == .denied
    }
}
