import SwiftUI
import MessageUI

/// Rechnung oder Angebot direkt per Mail aus der App senden (Abgleich mit 46 Videos: Leitbild sendet mit Kundenadresse
/// vorbelegt). Die Mail geht über die Mail-App des iPhones; die App selbst hat keinen Server.
struct MailDraft: Identifiable {
    let id = UUID()
    var recipient: String
    var subject: String
    var body: String
    var attachments: [URL]
}

struct MailComposer: UIViewControllerRepresentable {
    let draft: MailDraft
    /// `.sent`, wenn die Mail wirklich gesendet (oder in den Ausgang gelegt) wurde; `.failed` muss der Nutzer erfahren.
    let onFinish: (MFMailComposeResult) -> Void

    static var canSend: Bool { MFMailComposeViewController.canSendMail() }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let mail = MFMailComposeViewController()
        mail.mailComposeDelegate = context.coordinator
        if !draft.recipient.isEmpty { mail.setToRecipients([draft.recipient]) }
        mail.setSubject(draft.subject)
        mail.setMessageBody(draft.body, isHTML: false)
        for url in draft.attachments {
            guard let data = try? Data(contentsOf: url) else { continue }
            let type = url.pathExtension.lowercased() == "pdf" ? "application/pdf" : "application/xml"
            mail.addAttachmentData(data, mimeType: type, fileName: url.lastPathComponent)
        }
        return mail
    }

    func updateUIViewController(_ controller: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let onFinish: (MFMailComposeResult) -> Void
        init(onFinish: @escaping (MFMailComposeResult) -> Void) { self.onFinish = onFinish }

        func mailComposeController(_ controller: MFMailComposeViewController,
                                   didFinishWith result: MFMailComposeResult, error: Error?) {
            // Das Blatt schließt SwiftUI über die Bindung (`sheet(item:)`), nicht der Controller selbst.
            onFinish(error == nil ? result : .failed)
        }
    }
}
