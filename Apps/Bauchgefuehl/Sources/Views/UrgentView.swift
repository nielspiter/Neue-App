import SwiftUI
import PhotoCore

/// „Wann sofort anrufen?“: Notruf und Notfallzeichen zuerst, dann Klinik oder Hebamme mit ihren Zeichen.
/// Die Nummer wird auf einer eigenen Seite eingetragen. Immer gratis, ohne Internet, ohne Auswertung.
struct UrgentView: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(Warning.numberKey) private var number = ""
    /// Nach Geburt oder Verlust gelten andere Zeichen (und keine Kindsbewegungen mehr).
    let afterwards: Bool

    init(afterwards: Bool = PregnancyPhase.current().isClosed) { self.afterwards = afterwards }

    private var emergency: String? { Warning.emergencyNumber(region: PhotoCore.AppLanguage.region) }

    var body: some View {
        List {
            emergencySection
            callSection
            if Warning.telURL(number) != nil {
                Section { numberLink(T("urgent.number.change")) }
            }
        }
        .passBackground()
        .navigationTitle(T("urgent.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var emergencySection: some View {
        Section {
            if let emergency, let url = Warning.telURL(emergency) {
                Button { openURL(url) } label: { CallLabel(text: T("urgent.sos.button", emergency)) }
                    .buttonStyle(PassButtonStyle())
                    .listRowSeparator(.hidden)
            }
            ForEach(Warning.emergency, id: \.self) { key in
                // Weiche Trennstelle: In den größten Schriften brach das Wort sonst ohne Strich mitten in der Silbe.
                sign(T("urgent.sos.\(key)").replacingOccurrences(of: "Bewusstlosigkeit", with: "Bewusst\u{00AD}losigkeit"))
            }
        } header: {
            heading(T("urgent.sos.title"))
        } footer: {
            if emergency != nil { Text(T("urgent.sos.region", Warning.regionName(PhotoCore.AppLanguage.region))) }
        }
    }

    private var callSection: some View {
        Section {
            if let url = Warning.telURL(number) {
                Button { openURL(url) } label: { CallLabel(text: T("urgent.call", number)) }
                    .buttonStyle(PassOutlineStyle())
                    .listRowSeparator(.hidden)
            } else {
                numberLink(T("call.add"))
            }
            ForEach(afterwards ? Warning.afterwards : Warning.callNow, id: \.self) { key in
                sign(T(afterwards ? "urgent.after.\(key)" : "urgent.call.\(key)"))
            }
            // Gehört zu „Gedanken, dir etwas anzutun“, dem letzten Punkt der Liste.
            if let line = Warning.talkLine(region: PhotoCore.AppLanguage.region) { TalkLineLink(line: line) }
        } header: {
            heading(T("urgent.call.title"))
        } footer: {
            Text(T("urgent.call.footer") + "\n\n" + T("urgent.source"))
        }
    }

    private func sign(_ text: String) -> some View {
        Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink).padding(.vertical, 4)
    }

    private func numberLink(_ title: String) -> some View {
        NavigationLink { NumberView() } label: { Text(title).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink) }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink).textCase(nil)
    }
}

/// Hörer und Nummer. Die Nummer bricht nie um: Am Zeilenende ging in den größten Schriften eine Ziffer verloren.
struct CallLabel: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "phone.fill").accessibilityHidden(true)
            Text(text).lineLimit(1).minimumScaleFactor(0.4)
        }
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
                Button { openURL(url) } label: { CallLabel(text: T("urgent.call", number)) }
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
