import SwiftUI
import UIKit

/// Lichtmesser (Soll P7): große leichte Zahl, Stufe als fünf feine Balken, Einordnung in Worten. Ehrlich als Schätzwert.
struct LightMeterView: View {
    /// Lichtbedarf der Pflanze 0–4 (-1 = ohne Pflanze/unbekannt) und ihr Name, wenn aus dem Garten geöffnet.
    var target: Int = -1
    var plantName: String = ""
    @StateObject private var meter = LightMeter()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    private var level: Int { LightMath.level(lux: meter.lux) }
    private static let levelKeys = ["light.level.0", "light.level.1", "light.level.2", "light.level.3", "light.level.4"]
    private static let fitKeys = ["light.fits.0", "light.fits.1", "light.fits.2", "light.fits.3", "light.fits.4"]

    var body: some View {
        NavigationStack {
            ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(T("light.hint"))
                    .font(HerbFont.text(15))
                    .foregroundStyle(Herb.mute)
                if meter.denied {
                    Sheet {
                        Text(T("light.denied"))
                            .font(HerbFont.text(15))
                            .foregroundStyle(Herb.ink)
                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        } label: {
                            Text(T("notif.denied.open"))
                        }
                        .buttonStyle(OutlineButtonStyle())
                        .padding(.top, 12)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(meter.running && meter.lux > 0 ? "≈ \(Double(LightMath.rounded(meter.lux)).whole)" : "–")
                                .font(.system(size: 56, weight: .light, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(Herb.ink)
                                .contentTransition(.numericText())
                            Text("lx")
                                .font(HerbFont.scaled(20, design: .rounded))
                                .foregroundStyle(Herb.mute)
                        }
                        Text(meter.lux > 0 ? T(Self.levelKeys[level]) : T("light.waiting"))
                            .font(HerbFont.text(20, weight: .bold))
                            .foregroundStyle(Herb.violet)
                    }
                    .accessibilityElement(children: .combine)
                    HStack(spacing: 6) {
                        ForEach(0..<5, id: \.self) { index in
                            Capsule()
                                .fill(index <= level && meter.lux > 0 ? Herb.violet : Herb.line)
                                .frame(height: 6)
                        }
                    }
                    .accessibilityHidden(true)
                    Sheet {
                        if let verdict = LightMath.fits(level: level, target: target), meter.lux > 0 {
                            Text(T(verdict < 0 ? "light.plant.dark" : verdict > 0 ? "light.plant.bright" : "light.plant.fits", plantName))
                                .font(HerbFont.text(16, weight: .bold))
                                .foregroundStyle(verdict == 0 ? Herb.violet : Herb.warn)
                                .padding(.bottom, 4)
                        }
                        Text(meter.lux > 0 ? T(Self.fitKeys[level]) : T("light.waiting.body"))
                            .font(HerbFont.text(15))
                            .foregroundStyle(Herb.ink)
                    }
                }
                Text(T("light.note"))
                    .font(HerbFont.text(12))
                    .foregroundStyle(Herb.mute)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            }
            .herbSheet()
            .navigationTitle(T("light.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("light.done")) { dismiss() }
                }
            }
        }
        .onAppear { meter.start() }
        .onDisappear { meter.stop() }
    }
}
