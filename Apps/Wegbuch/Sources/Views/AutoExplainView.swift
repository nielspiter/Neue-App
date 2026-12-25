import SwiftUI
import UIKit
import PhotoCore

/// Erklärschritt vor der Standort-Abfrage (ehrlich: wofür, was gespeichert wird, was das iPhone verlässt, abschaltbar).
/// Erst „Weiter zur Abfrage“ löst die Systemabfrage aus; „Nicht jetzt“ lässt alles wie bisher.
struct AutoExplainView: View {
    @Environment(AutoTracker.self) private var tracker
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        let denied: Bool = tracker.permission == .denied
        WegPage(T("auto.explain.title"), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("auto.explain.lead")).weg(.body).foregroundStyle(W.fg)
                    .padding(.top, 6)
                example.padding(.top, 14).padding(.bottom, 14)
                block(T("auto.explain.how.title"), T("auto.explain.how"))
                block(T("auto.explain.saved.title"), T("auto.explain.saved"))
                block(T("auto.explain.apple.title"), T("auto.explain.apple"))
                block(T("auto.explain.off.title"), T("auto.explain.off"))
                Text(denied ? T("auto.explain.denied") : T("auto.explain.ask")).weg(.bodyStrong).foregroundStyle(W.fg)
                    .padding(.top, 18)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wegMargin()
        } foot: {
            VStack(spacing: 2) {
                Button(denied ? T("auto.settings") : T("auto.explain.go")) {
                    if denied {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } else {
                        tracker.requestPermission()
                        Haptics.tap()
                    }
                    dismiss()
                }
                .buttonStyle(WegButtonStyle())
                WegTextButton(title: T("auto.explain.later"), ink: W.fg, centered: true) { dismiss() }
            }
        }
    }

    /// So liegt eine erkannte Fahrt im Eingang: gelb, bis die Fahrtart feststeht.
    private var example: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoadStrip(before: .booked(.commute), main: .open, after: .ahead, label: TripText.km(13), km: 13, showsStands: false,
                      height: 76)
                .padding(.horizontal, -W.margin)
            Text(T("legend.open")).wegNote()
        }
        .accessibilityElement(children: .combine)
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).weg(.section).foregroundStyle(W.fg)
            Text(text).weg(.body).foregroundStyle(W.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 13)
        .overlay(alignment: .top) { WegRule() }
        .accessibilityElement(children: .combine)
    }
}
