import SwiftUI
import PhotoCore

/// „Wann sofort anrufen?“: Warnzeichen, eigene Nummer, Notruf. Immer gratis, ohne Internet, ohne Auswertung.
struct UrgentView: View {
    @Environment(\.openURL) private var openURL
    /// Nach Geburt oder Verlust gelten andere Zeichen (und keine Kindsbewegungen mehr).
    let afterwards: Bool

    init(afterwards: Bool = PregnancyPhase.current().isClosed) { self.afterwards = afterwards }

    private var emergency: String? { Warning.emergencyNumber(region: PhotoCore.AppLanguage.region) }

    var body: some View {
        List {
            NumberSection()
            Section {
                ForEach(Warning.emergency, id: \.self) { key in
                    // Weiche Trennstelle: In den größten Schriften brach das Wort sonst ohne Strich mitten in der Silbe.
                    Text(T("urgent.sos.\(key)").replacingOccurrences(of: "Bewusstlosigkeit", with: "Bewusst\u{00AD}losigkeit")).font(Pass.body(17)).foregroundStyle(Pass.ink).padding(.vertical, 4)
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
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink).textCase(nil)
    }
}

/// Weg zu den Warnzeichen aus einer Liste. Ohne Hörer: Die Zeile ruft nicht an.
struct UrgentLink: View {
    var body: some View {
        NavigationLink { UrgentView() } label: { Text(T("urgent.title")).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink) }
    }
}

/// Nummer zum Reden („TelefonSeelsorge, 0800 1110111“).
struct TalkLineLink: View {
    let line: Warning.TalkLine

    var body: some View {
        if let url = Warning.telURL(line.number) {
            Link("\(line.name) \(line.number)", destination: url).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
        }
    }
}

/// Nummer der Klinik oder Hebamme eintragen und mit einem Tipp anrufen.
struct NumberSection: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(Warning.numberKey) private var number = ""
    @FocusState private var editing: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Section {
            TextField(T("urgent.number"), text: $number)
                .keyboardType(.phonePad)
                .focused($editing)
                // Das Feld kürzt statt umzubrechen: In den größten Schriften so groß, dass die ganze Nummer dasteht.
                .font(typeSize.isAccessibilitySize ? .system(size: 28) : .body)
                .frame(minHeight: 44)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button(T("common.done")) { editing = false }
                    }
                }
            if let url = Warning.telURL(number) {
                Button { openURL(url) } label: {
                    // Die Nummer bricht nie um: Am Zeilenende ging in den größten Schriften eine Ziffer verloren.
                    HStack(spacing: 10) {
                        Image(systemName: "phone.fill").accessibilityHidden(true)
                        Text(T("urgent.call", number)).lineLimit(1).minimumScaleFactor(0.4)
                    }
                }
                    .buttonStyle(PassButtonStyle(height: 50))
                    .listRowSeparator(.hidden)
            }
        } footer: {
            // Steht schon eine Nummer da, fordert der Satz nicht mehr zum Eintragen auf.
            if Warning.telURL(number) == nil { Text(T("urgent.number.footer")) }
        }
    }
}

/// Dieselbe Nummer als eigene Seite, erreichbar aus „Ich“ und von den Zählern.
struct NumberView: View {
    var body: some View {
        List { NumberSection() }
            .passBackground()
            .navigationTitle(T("profile.number"))
            .navigationBarTitleDisplayMode(.inline)
    }
}
