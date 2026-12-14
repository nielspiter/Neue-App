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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    WegHeader(title: T("auto.explain.title")) {
                        Button { dismiss() } label: { WegIcon(kind: .close, size: 22).foregroundStyle(W.fg) }
                            .buttonStyle(.plain)
                            .frame(minWidth: 44, minHeight: 44)
                            .accessibilityLabel(T("common.close"))
                    }
                    WegSign {
                        Text(T("auto.explain.lead"))
                            .weg(.bodyStrong)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        WegRule(thick: true)
                        block(T("auto.explain.how.title"), T("auto.explain.how"))
                        WegRule()
                        block(T("auto.explain.saved.title"), T("auto.explain.saved"))
                        WegRule()
                        block(T("auto.explain.apple.title"), T("auto.explain.apple"))
                        WegRule()
                        block(T("auto.explain.off.title"), T("auto.explain.off"))
                        WegRule(thick: true)
                    }
                    if tracker.permission == .denied {
                        Text(T("auto.explain.denied")).weg(.bodyStrong).foregroundStyle(W.fg)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        HStack(alignment: .top, spacing: 12) {
                            WegIcon(kind: .lock, size: 20).foregroundStyle(W.fg)
                            Text(T("auto.explain.ask")).weg(.note).foregroundStyle(W.fg)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .wegFrame(fill: Color.clear, dashed: true)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 16)
                .padding(.bottom, 12)
            }
            VStack(spacing: 8) {
                if tracker.permission == .denied {
                    BlockButton(title: T("auto.settings"), glyph: .arrowRight) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        dismiss()
                    }
                } else {
                    BlockButton(title: T("auto.explain.go"), glyph: .arrowRight) {
                        tracker.requestPermission()
                        Haptics.tap()
                        dismiss()
                    }
                }
                BlockButton(title: T("auto.explain.later"), outlined: true) { dismiss() }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(W.bg)
        }
        .wegScreen()
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).weg(.label).foregroundStyle(W.fg)
            Text(text).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}
