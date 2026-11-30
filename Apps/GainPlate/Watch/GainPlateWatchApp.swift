import SwiftUI

/// GainPlate auf der Apple Watch (Zeilen 188–193 des Abgleichs): heute gegessen (mit Spanne), Eiweiß, Schnellwert,
/// Favoriten mit Portion, Tagesverlauf mit „Nochmal“ und Gewicht. Gespeichert wird alles auf dem iPhone; die Uhr zeigt
/// nur die Tageswerte, die das iPhone schickt. Fotos und KI gibt es auf der Uhr nicht (dafür braucht es das iPhone).
@main
struct GainPlateWatchApp: App {
    @StateObject private var store = WatchStore.shared

    var body: some Scene {
        WindowGroup {
            WatchHomeView()
                .environmentObject(store)
                .onAppear { store.activate() }
        }
    }
}

/// Übersetzte Texte der Uhr (eigene Localizable.strings, DE und EN).
func WT(_ key: String, _ args: CVarArg...) -> String {
    let format = NSLocalizedString(key, comment: "")
    return args.isEmpty ? format : String(format: format, arguments: args)
}
