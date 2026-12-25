import SwiftUI
import UIKit
import PhotoCore

/// GP-0116: Karten „Schritte“ und „Verbrannt“ oben auf der dritten Wischseite von „Heute“ (nur Stufe 2, nur mit Apple
/// Health, nicht im Schutzfall; Regeln in `Z2Activity`). Werte werden nur gelesen und angezeigt, nicht gespeichert.
/// Ohne Freigabe: eine Karte mit Knopf, der die beiden Arten einschaltet und Apples Abfrage startet. Kommen danach keine
/// Werte, führt ein Knopf zu den iPhone-Einstellungen (vorhandener Weg D65).
struct Z2ActivityCards: View {
    let day: Date
    let isToday: Bool
    /// Karte „Verbrannt“ nur, wenn Zahlen zu Bewegung erlaubt sind (`Z2Activity.showsBurned`).
    let showsBurned: Bool
    @AppStorage(HealthSettings.readSteps) private var readSteps = false
    @AppStorage(HealthSettings.readActiveEnergy) private var readEnergy = false
    @Environment(\.openURL) private var openURL
    @State private var asking = false

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var store: Z2ActivityStore { Z2ActivityStore.shared }
    private var needsAccess: Bool { !readSteps || (showsBurned && !readEnergy) }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if readSteps || (showsBurned && readEnergy) {
                Z2XxlStack(alignment: .top, spacing: style.spacing.s) {
                    if readSteps { stepsTile }
                    if showsBurned && readEnergy { burnedTile }
                }
                if let line = bonusLine {
                    Text(line)
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, style.spacing.xs)
                }
                if showsNoDataHint { noDataHint }
            }
            if needsAccess { accessCard }
        }
    }

    // MARK: Kacheln

    private var stepsTile: some View {
        let value: Double? = store.stepCount(on: day)
        return tile(title: T("gp116.steps.title"), symbol: "figure.walk",
                    value: value.map { $0.rounded().whole },
                    caption: T(isToday ? "gp116.caption.today" : "gp116.caption.day"),
                    spoken: value.map { T("gp116.steps.a11y", Int($0.rounded())) } ?? T("gp116.none.a11y", T("gp116.steps.title")))
    }

    private var burnedTile: some View {
        let value: Double? = store.burnedKcal(on: day)
        return tile(title: T("gp116.burned.title"), symbol: "flame",
                    value: value.map { T("gp116.burned.value", Int($0.rounded())) },
                    caption: T("gp116.burned.caption"),
                    spoken: value.map { T("gp116.burned.a11y", Int($0.rounded())) } ?? T("gp116.none.a11y", T("gp116.burned.title")))
    }

    private func tile(title: String, symbol: String, value: String?, caption: String, spoken: String) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
            Text(value ?? "–")
                .font(.title2.weight(.bold)).monospacedDigit()
                .z2NumberLine(minScale: 0.7)
                .foregroundColor(style.primaryText.color)
            Text(caption)
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    /// Satz unter den Kacheln: was die verbrannten Kalorien mit dem Tagesziel machen (nur mit Zahlen-Karte).
    private var bonusLine: String? {
        guard showsBurned && readEnergy else { return nil }
        // GP-0178: verbrannte Kalorien zählen nie zum Tagesziel (Masterplan Nr. 1, E10).
        guard Z2Activity.addsToGoal else { return T("gp178.bonus.separate") }
        guard store.optedIn else { return T("gp116.bonus.off") }
        let bonus: Double = Z2Activity.goalBonus(burnedKcal: store.burnedKcal(on: day), optedIn: true, protection: false, active: true)
        guard bonus > 0 else { return nil }
        return T("gp116.bonus.on", Int(bonus), Int(Z2Activity.maxBonusKcal))
    }

    /// Eingeschaltet, gelesen, aber nichts gekommen: vielleicht in Apple Health abgelehnt.
    private var showsNoDataHint: Bool {
        guard store.isLoaded(day) else { return false }
        let stepsMissing: Bool = readSteps && store.stepCount(on: day) == nil
        let burnedMissing: Bool = showsBurned && readEnergy && store.burnedKcal(on: day) == nil
        return stepsMissing || burnedMissing
    }

    private var noDataHint: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("gp116.nodata"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            settingsButton
        }
        .padding(.horizontal, style.spacing.xs)
    }

    // MARK: Ohne Freigabe

    private var accessCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Label(T("gp116.access.title"), systemImage: "heart.text.square")
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            Text(T(showsBurned ? "gp116.access.body" : "gp116.access.bodySteps"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Task { await allow() }
            } label: {
                Text(T("gp116.access.button"))
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
            .disabled(asking)
            .accessibilityHint(T("gp116.access.hint"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// D65: Erlaubnis später in den iPhone-Einstellungen ändern.
    private var settingsButton: some View {
        Button {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        } label: {
            Label(T("ns.health.guide.button"), systemImage: "gear")
                .font(.footnote.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(SurfaceSecondaryButtonStyle())
    }

    /// Schaltet die fehlenden Arten ein und startet Apples Abfrage (fragt nur, was noch nie gefragt wurde).
    private func allow() async {
        asking = true
        defer { asking = false }
        readSteps = true
        if showsBurned { readEnergy = true }
        _ = await HealthBridge.requestAccess()
        await store.load(day: day)
        Haptics.success()
    }
}
