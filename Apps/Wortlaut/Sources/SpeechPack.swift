import Speech
import SwiftUI

/// Sprachpaket der neuen Erkennung (ab iOS 26) für eine Sprache: gibt es eins, liegt es schon hier, wird es geladen?
/// Geladen wird nur auf Tipp und direkt von Apple.
@MainActor
@Observable
final class SpeechPack {
    enum State: Equatable {
        /// Noch nicht geprüft oder kein Paket für dieses iPhone und diese Sprache.
        case none
        case available, loading, ready, failed
    }

    private(set) var state = State.none
    /// Ganz ohne Internet abschreiben geht, mit dem Paket oder mit der bisherigen Erkennung.
    private(set) var worksOffline = true
    @ObservationIgnored private var languageCode = ""

    init(state: State = .none) { self.state = state }

    /// Anbieten lohnt sich auch dann, wenn die bisherige Erkennung schon geht: Die neue ist für lange Gespräche gebaut.
    var isOffered: Bool { state == .available || state == .loading || state == .failed }

    func check(_ code: String) async {
        languageCode = code
        let old = ProfileView.isOnDevice(code)
        var found = State.none
        if #available(iOS 26.0, *) {
            if await SpeechAssets.ready(code) != nil {
                found = .ready
            } else if await SpeechAssets.supported(code) != nil {
                found = .available
            }
        }
        // Inzwischen wurde eine andere Sprache gewählt oder das Laden begonnen.
        guard languageCode == code, state != .loading else { return }
        state = found
        worksOffline = old || found == .ready
    }

    func load() async {
        guard #available(iOS 26.0, *), state != .loading else { return }
        let code = languageCode
        state = .loading
        do { try await SpeechAssets.install(code) } catch {
            state = .failed
            return
        }
        // Zeigt danach den wirklichen Stand, auch wenn beim Laden die Sprache gewechselt wurde.
        state = .none
        await check(languageCode)
        if languageCode == code, state == .available { state = .failed }
    }
}

/// Knopf „Sprachpaket von Apple laden“ mit Fortschritt und Fehlermeldung.
struct SpeechPackButton: View {
    let pack: SpeechPack
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button { Task { await pack.load() } } label: {
                HStack(spacing: 10) {
                    if pack.state == .loading { ProgressView() }
                    Text(pack.state == .loading ? T("me.language.loading") : T("me.language.load"))
                        .fontWeight(.semibold)
                        .underline(pack.state != .loading)
                        .multilineTextAlignment(.leading)
                }
                .foregroundStyle(P.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(pack.state == .loading)
            .accessibilityIdentifier("pack.load")
            if pack.state == .failed { Text(T("me.language.loadFailed")).font(.footnote).foregroundStyle(P.danger) }
        }
    }
}
