import SwiftUI
import PhotoCore

/// „Wann sofort anrufen?“: Warnzeichen, eigene Nummer, Notruf. Immer gratis, ohne Internet, ohne Auswertung.
struct UrgentView: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(Warning.numberKey) private var number = ""
    @FocusState private var editing: Bool
    /// Nach Geburt oder Verlust gelten andere Zeichen (und keine Kindsbewegungen mehr).
    let afterwards: Bool

    init(afterwards: Bool = PregnancyPhase.current().isClosed) { self.afterwards = afterwards }

    private var emergency: String? { Warning.emergencyNumber(region: PhotoCore.AppLanguage.region) }

    var body: some View {
        List {
            Section {
                TextField(T("urgent.number"), text: $number)
                    .keyboardType(.phonePad)
                    .focused($editing)
                    .frame(minHeight: 44)
                if let url = Warning.telURL(number) {
                    Button { openURL(url) } label: { Label(T("urgent.call", number), systemImage: "phone.fill") }
                        .buttonStyle(PassButtonStyle(height: 50))
                        .listRowSeparator(.hidden)
                }
            } footer: {
                Text(T("urgent.number.footer"))
            }
            Section {
                ForEach(Warning.emergency, id: \.self) { key in
                    Text(T("urgent.sos.\(key)")).font(Pass.body(17)).foregroundStyle(Pass.ink).padding(.vertical, 4)
                }
                if let emergency, let url = Warning.telURL(emergency) {
                    Button { openURL(url) } label: { Label(T("urgent.sos.button", emergency), systemImage: "phone.fill") }
                        .buttonStyle(PassLinkStyle())
                }
            } header: {
                heading(T("urgent.sos.title"))
            } footer: {
                if emergency != nil { Text(T("urgent.sos.region", Warning.regionName(PhotoCore.AppLanguage.region))) }
            }
            Section {
                ForEach(afterwards ? Warning.afterwards : Warning.callNow, id: \.self) { key in
                    Text(T(afterwards ? "urgent.after.\(key)" : "urgent.call.\(key)")).font(Pass.body(17)).foregroundStyle(Pass.ink)
                        .padding(.vertical, 4)
                }
                // Gehört zu „Gedanken, dir etwas anzutun“, dem letzten Punkt der Liste.
                if let line = Warning.talkLine(region: PhotoCore.AppLanguage.region) { TalkLineLink(line: line) }
            } header: {
                heading(T("urgent.call.title"))
            } footer: {
                Text(T("urgent.call.footer") + "\n\n" + T("urgent.source"))
            }
        }
        .passBackground()
        .navigationTitle(T("urgent.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { editing = false }
            }
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink).textCase(nil)
    }
}

/// Nummer zum Reden („TelefonSeelsorge, 0800 1110111“).
struct TalkLineLink: View {
    let line: Warning.TalkLine

    var body: some View {
        if let url = Warning.telURL(line.number) {
            Link("\(line.name) \(line.number)", destination: url).font(Pass.body(17, bold: true)).foregroundStyle(Pass.stamp)
        }
    }
}

/// Verweis auf die Warnzeichen, überall gleich.
struct UrgentLink: View {
    var body: some View {
        NavigationLink { UrgentView() } label: { Label(T("urgent.title"), systemImage: "phone").foregroundStyle(Pass.stamp) }
    }
}
