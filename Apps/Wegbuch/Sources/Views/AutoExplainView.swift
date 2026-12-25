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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                WegCloseButton { dismiss() }
                Text(T("auto.explain.title")).weg(.screenTitle).foregroundStyle(W.fg)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .accessibilityAddTraits(.isHeader)
                Text(T("auto.explain.lead")).weg(.body).foregroundStyle(W.fg)
                    .padding(.top, 6)
                    .padding(.bottom, 14)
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
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 2) {
                Button {
                    if denied {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } else {
                        tracker.requestPermission()
                        Haptics.tap()
                    }
                    dismiss()
                } label: {
                    Text(denied ? T("auto.settings") : T("auto.explain.go"))
                }
                .buttonStyle(WegButtonStyle())
                WegTextButton(title: T("auto.explain.later"), centered: true) { dismiss() }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .wegMargin()
            .padding(.top, 6)
            .padding(.bottom, 8)
            .background(W.bg)
            .wegTopFade()
        }
        .wegScreen()
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).weg(.rowTitle).foregroundStyle(W.fg)
            Text(text).weg(.body).foregroundStyle(W.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 13)
        .overlay(alignment: .top) { WegRule() }
        .accessibilityElement(children: .combine)
    }
}
