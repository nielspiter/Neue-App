import SwiftUI
import UIKit
import PhotoCore

/// „Antwort melden“: falsche, gefährliche oder beleidigende Antworten der KI. Die App schickt nichts von selbst:
/// Der Nutzer sieht die ganze Meldung und verschickt sie aus seiner Mail-App. Fotos gehen nie mit.
struct ReportSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var reason: AnswerReport.Reason = .wrong
    @State private var includesNote = true
    @State private var isCopied = false
    @State private var mailFailed = false

    let zettel: Zettel

    init(zettel: Zettel) {
        self.zettel = zettel
    }

    private var message: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        return AnswerReport.text(zettel: zettel, reason: reason, includesNote: includesNote, version: version)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Look.gap) {
                    Text(T("report.title"))
                        .font(Look.screenTitle)
                        .foregroundStyle(Look.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("report.question"))
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                    VStack(spacing: 0) {
                        ForEach(AnswerReport.Reason.allCases) { item in reasonRow(item) }
                    }
                    Toggle(isOn: $includesNote) {
                        Text(T("report.include")).font(Look.body).foregroundStyle(Look.ink)
                    }
                    .tint(Look.accent)
                    .frame(minHeight: 48)
                    preview
                    Text(T("report.privacy"))
                        .font(Look.small)
                        .foregroundStyle(Look.mute)
                    if mailFailed { NoticeLine(text: T("report.mailFailed"), color: Look.ink) }
                    if isCopied { NoticeLine(text: T("report.copied"), color: Look.ink) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(Look.gutter)
            }
            VStack(spacing: Look.tight) {
                sendButtons
                Button(T("common.close")) { dismiss() }.buttonStyle(.wordOutlined)
            }
            .padding(Look.gutter)
            .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.border) }
        }
        .background(Look.paper.ignoresSafeArea())
        .onChange(of: message) { _, _ in isCopied = false }
    }

    private func reasonRow(_ item: AnswerReport.Reason) -> some View {
        Button { reason = item } label: {
            HStack(spacing: 14) {
                Image(systemName: reason == item ? "checkmark.circle.fill" : "circle")
                    .font(Look.sectionTitle)
                    .foregroundStyle(reason == item ? Look.accent : Look.mute)
                    .accessibilityHidden(true)
                Text(item.title)
                    .font(Look.lead)
                    .foregroundStyle(Look.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 52)
            .overlay(alignment: .bottom) { Rectangle().fill(Look.rule).frame(height: Look.hairline) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(reason == item ? .isSelected : [])
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("report.preview")).font(Look.capsLabel).foregroundStyle(Look.mute)
            Text(verbatim: message).font(Look.small).foregroundStyle(Look.ink)
        }
        .boxed()
    }

    @ViewBuilder
    private var sendButtons: some View {
        if let address = AnswerReport.address() {
            Button(T("report.mail")) {
                guard let url = AnswerReport.mailURL(address: address, subject: T("report.subject"), body: message) else {
                    mailFailed = true
                    return
                }
                openURL(url) { accepted in mailFailed = !accepted }
            }
            .buttonStyle(.word)
            if mailFailed { copyButton(.outlined) }
        } else {
            // Noch keine Adresse hinterlegt: Text kopieren und auf der Hilfe-Seite einfügen.
            copyButton(.filled)
            if let support = core.config.legal.support {
                Button(T("report.openSupport")) { openURL(support) }.buttonStyle(.wordOutlined)
            }
        }
    }

    private func copyButton(_ kind: WordButtonStyle.Kind) -> some View {
        Button(T("report.copy")) {
            UIPasteboard.general.string = message
            isCopied = true
        }
        .buttonStyle(WordButtonStyle(kind: kind))
    }
}
