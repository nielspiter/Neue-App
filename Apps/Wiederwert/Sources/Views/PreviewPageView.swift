import SwiftUI
import PhotoCore

/// WW-0211: Seite „Vorschau“ (nur Test-Fassungen, siehe `PreviewPage`). Je Punkt ein Schalter mit Erklärung; ab Werk aus.
struct PreviewPageView: View {
    /// WW-0216: gewählter Name für den Bereich (leer = ab Werk „Stapel“).
    @AppStorage(AreaName.choiceKey) private var areaChoice = ""
    /// WW-0248: Reihenfolge im Profil (leer = ab Werk wie bisher).
    @AppStorage(ProfileOrder.defaultsKey) private var profileOrder = ""
    /// WW-0268 bis WW-0270: offene Entscheidungen (leer = wie jetzt).
    @AppStorage(EarningsRing.defaultsKey) private var earningsRing = ""
    @AppStorage(PhotoChangeReanalyze.defaultsKey) private var photoChange = ""
    @AppStorage(PriceRecommendation.defaultsKey) private var recommendation = ""

    var body: some View {
        Form {
            Section {
                Text(T("labs.lead")).fixedSize(horizontal: false, vertical: true)
            }
            ForEach(PreviewPage.items) { item in
                Section {
                    PreviewToggle(item: item)
                } footer: {
                    Text(T(item.noteKey)).foregroundStyle(Color.quietText)
                }
            }
            Section {
                Picker(T("labs.area"), selection: $areaChoice) {
                    Text(verbatim: AreaName.table[AreaName.language]?["{Area}"] ?? "").tag("")
                    ForEach(AreaName.candidates) { candidate in
                        Text(verbatim: candidate.forms[AreaName.language]?["{Area}"] ?? candidate.id).tag(candidate.id)
                    }
                }
                .pickerStyle(.navigationLink)
            } footer: {
                Text(T("labs.area.note")).foregroundStyle(Color.quietText)
            }
            Section {
                Picker(T("labs.profileOrder"), selection: $profileOrder) {
                    Text(T("labs.profileOrder.standard")).tag("")
                    ForEach(ProfileOrder.allCases) { order in
                        Text(T(order.titleKey)).tag(order.rawValue)
                    }
                }
                .pickerStyle(.navigationLink)
            } footer: {
                Text(T("labs.profileOrder.note")).foregroundStyle(Color.quietText)
            }
            // WW-0268: Ring auf der Einnahmen-Seite.
            Section {
                Picker(T("labs.ring"), selection: $earningsRing) {
                    Text(T("labs.choice.asNow")).tag("")
                    ForEach(EarningsRing.allCases) { choice in
                        Text(T(choice.titleKey)).tag(choice.rawValue)
                    }
                }
                .pickerStyle(.navigationLink)
            } footer: {
                Text(T("labs.ring.note")).foregroundStyle(Color.quietText)
            }
            // WW-0269: nach dem Ändern der Fotos einer Sache.
            Section {
                Picker(T("labs.photoChange"), selection: $photoChange) {
                    Text(T("labs.choice.asNow")).tag("")
                    ForEach(PhotoChangeReanalyze.allCases) { choice in
                        Text(T(choice.titleKey)).tag(choice.rawValue)
                    }
                }
                .pickerStyle(.navigationLink)
            } footer: {
                Text(T("labs.photoChange.note")).foregroundStyle(Color.quietText)
            }
            // WW-0270: empfohlener Preis.
            Section {
                Picker(T("labs.recommend"), selection: $recommendation) {
                    Text(T("labs.choice.asNow")).tag("")
                    ForEach(PriceRecommendation.allCases) { choice in
                        Text(T(choice.titleKey)).tag(choice.rawValue)
                    }
                }
                .pickerStyle(.navigationLink)
            } footer: {
                Text(T("labs.recommend.note")).foregroundStyle(Color.quietText)
            }
        }
        .navigationTitle(T("labs.title"))
    }
}

private struct PreviewToggle: View {
    let item: PreviewPage.Item
    @AppStorage private var on: Bool
    /// WW-0249 (A8): „Neuer Ablauf“ an → „Anzeige je Börse“ an und gesperrt.
    @AppStorage(NewFlow.defaultsKey) private var newFlowOn = false

    init(item: PreviewPage.Item) {
        self.item = item
        _on = AppStorage(wrappedValue: false, item.defaultsKey)
    }

    var body: some View {
        if item.defaultsKey == PreviewFlag.ads.rawValue, newFlowOn, NewSurface.isOn {
            Toggle(isOn: .constant(true)) {
                Text(T(item.titleKey)).fixedSize(horizontal: false, vertical: true)
            }
            .disabled(true)
            Text(T("labs.ads.coupled")).fixedSize(horizontal: false, vertical: true)
        } else {
            Toggle(isOn: $on) {
                Text(T(item.titleKey)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Zeile im Profil, die zur Vorschau führt (nur, wenn `PreviewPage.isAvailable`).
struct PreviewPageSection: View {
    var body: some View {
        Section {
            NavigationLink {
                PreviewPageView()
            } label: {
                // Nur der Titel (Lauf 48440780300: zweizeiliger Zweittext als abgeschnitten gemeldet); Erklärung auf der Seite.
                Text(T("labs.title"))
            }
            .profileRow()
        }
    }
}
