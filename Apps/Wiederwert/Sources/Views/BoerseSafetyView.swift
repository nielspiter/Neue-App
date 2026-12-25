import SwiftUI
import PhotoCore

/// WW-0084 (nur mit `NewSurface.isOn`): Profil › „Verbinden mit Börsen“. Notschalter für alle, je Börse Ausschalter,
/// Zustimmung mit Datum und was heute noch geht. Regeln in `BoerseSafety`. Ohne eigene Animation.
struct BoerseSafetyView: View {
    /// Zum Neuzeichnen nach einer Änderung (gelesen wird über `BoerseSafety`).
    @State private var tick = 0
    @State private var consentFor: Boerse?

    var body: some View {
        let _ = tick
        let now = Date()
        Form {
            Section {
                Toggle(isOn: Binding(get: { BoerseSafety.isAllOff() }, set: { BoerseSafety.setAllOff($0); tick += 1 })) {
                    ProfileToggleLabel(title: T("safety.allOff"), note: T("safety.allOff.note"))
                }
            } footer: {
                Text(T("safety.lead", BoerseSafety.dailyLimit))
            }
            Section {
                ForEach(BoerseSetup.load().boersen) { boerse in
                    row(boerse, now: now)
                }
            } header: {
                Text(T("safety.perBoerse"))
            } footer: {
                Text(T("safety.privacy"))
            }
        }
        .navigationTitle(T("safety.title"))
        .sheet(item: $consentFor) { boerse in
            BoerseConsentSheet(boerse: boerse) { agreed in
                if agreed { BoerseSafety.giveConsent(boerse.id, now: .now) }
                consentFor = nil
                tick += 1
            }
        }
    }

    @ViewBuilder
    private func row(_ boerse: Boerse, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(boerse.name, isOn: Binding(get: { BoerseSafety.isEnabled(boerse.id) },
                                              set: { BoerseSafety.setEnabled(boerse.id, $0); tick += 1 }))
                .disabled(BoerseSafety.isAllOff())
            if let date = BoerseSafety.consentDate(boerse.id) {
                Text(T("safety.consent.given", date.formatted(date: .abbreviated, time: .omitted)))
                    .textRole(.note).foregroundStyle(Color.quietText)
                Text(T("safety.remaining", BoerseSafety.remaining(boerse.id, on: now), BoerseSafety.dailyLimit))
                    .textRole(.note).foregroundStyle(Color.quietText)
                Button(T("safety.consent.revoke")) {
                    BoerseSafety.revokeConsent(boerse.id)
                    tick += 1
                }
                .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            } else {
                Button(T("safety.consent.read")) { consentFor = boerse }
                    .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            }
        }
    }
}

/// Ehrlicher Hinweis je Börse vor dem ersten Verbinden. Zustimmen nur mit eigenem Tipp; Abbrechen ändert nichts.
struct BoerseConsentSheet: View {
    let boerse: Boerse
    let onDone: (Bool) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("safety.consent.title", boerse.name)).textRole(.title)
                        .fixedSize(horizontal: false, vertical: true)
                        .sectionHeader()
                    ForEach(BoerseSafetyText.points(for: boerse), id: \.self) { point in
                        Label(point, systemImage: "checkmark.shield")
                            .textRole(.body)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("safety.consent.risk", boerse.name)).textRole(.bodyStrong)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        onDone(true)
                    } label: {
                        Text(T("safety.consent.agree")).frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(16)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Group { Button { onDone(false) } label: { BarCloseLabel(T("common.cancel")) } }.barInk() }
            }
        }
    }
}

/// Die Punkte des Hinweises (für Test und Oberfläche gleich).
enum BoerseSafetyText {
    static func points(for boerse: Boerse) -> [String] {
        [T("safety.point.login", boerse.name), T("safety.point.password"), T("safety.point.publish", boerse.name),
         T("safety.point.data"), T("safety.point.limit", BoerseSafety.dailyLimit), T("safety.point.off")]
    }
}
