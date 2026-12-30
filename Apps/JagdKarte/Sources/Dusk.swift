import SwiftUI
import SwiftData
import PhotoCore

/// Aussehen der App. Vorgabe „ab Sonnenuntergang dunkel“: Im Revier blendet sonst das helle Display,
/// auch wenn das iPhone selbst auf „hell“ steht.
enum DuskMode: String, CaseIterable, Identifiable {
    case auto, system, dark
    static let storageKey = "jk.dusk"

    var id: String { rawValue }
    var title: String { T("look.\(rawValue)") }

    /// `nil` = wie das iPhone. Ohne bekannten Ort wird nichts geraten.
    func scheme(at now: Date, place: Coord?, calendar: Calendar = TextLanguage.calendar) -> ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .auto:
            guard let place else { return nil }
            let day = Astro.day(now, lat: place.lat, lon: place.lon, calendar: calendar)
            guard let rise = day.sunrise, let set = day.sunset else { return nil }
            return now < rise || now >= set ? .dark : nil
        }
    }
}

/// Die offene Seite braucht dunkle Flächen: die Karte als Luftbild. Heller Kopf und helles Blatt darüber wurden schmutzig grau, und nur so sind
/// auch Uhr und Akku weiß.
struct DarkPage: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = value || nextValue() }
}

/// Schaltet das Aussehen der ganzen App nach dem Stand der Sonne im Revier.
struct DuskLook: ViewModifier {
    @AppStorage(DuskMode.storageKey) private var raw = DuskMode.auto.rawValue
    @AppStorage("map.revier") private var revierRaw = ""
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = ScreenshotSupport.now
    @State private var isDarkPage = false

    private var place: Coord? { (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first)?.center }

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(DarkPage.self) { isDarkPage = $0 }
            .preferredColorScheme(isDarkPage ? .dark : (DuskMode(rawValue: raw) ?? .auto).scheme(at: now, place: place))
            .onChange(of: scenePhase) { _, phase in if phase == .active { now = ScreenshotSupport.now } }
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(60))
                    now = ScreenshotSupport.now
                }
            }
    }
}
