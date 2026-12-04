import Foundation
import MessageUI
import UIKit

class TTLiveAgentWidgetEmailComposer: NSObject {

    func open(from controller: UIViewController, subject: String? = nil, topicTitle: String? = nil) {
        guard let email = TTLiveAgentWidget.shared.supportEmail else {
            return
        }

        let toRecipents = [email]
        let emailSubject = subject ?? TTLiveAgentWidget.shared.supportEmailSubject
        var emailBody = "\n\n\n------"

        if let footer = TTLiveAgentWidget.shared.supportEmailFooterProvider?() {
            for (key, value) in footer.sorted(by: { $0.key < $1.key }) {
                emailBody += "\n\(key): \(value)"
            }
        }

        if let topic = topicTitle {
            emailBody += "\nTopic: \(topic)"
        }

        if MFMailComposeViewController.canSendMail() {
            let mailController = MFMailComposeViewController()
            mailController.setSubject(emailSubject)
            mailController.mailComposeDelegate = self
            mailController.setToRecipients(toRecipents)
            mailController.setMessageBody(emailBody, isHTML: false)

            controller.present(mailController, animated: true)
        } else {
            // On Mac Catalyst or if the system Mail app is not installed the MFMailComposeViewController.canSendMail() returns false.
            // So we open the default mail app via mailto url. If there is no app for mailto (or the url can't be created),
            // the mail unavailable handler is called (or a default alert is shown).
            guard let mailtoURL = TTLiveAgentWidgetEmailComposer.mailtoURL(recipients: toRecipents, subject: emailSubject, body: emailBody) else {
                mailUnavailable(from: controller)
                return
            }
            UIApplication.shared.open(mailtoURL, options: [:]) { [weak self, weak controller] success in
                guard !success, let self = self, let controller = controller else {
                    return
                }
                self.mailUnavailable(from: controller)
            }
        }
    }

    /// Builds `mailto:` url with properly percent encoded recipients, subject and body (RFC 6068).
    ///
    /// `URL(string:)` returns nil for unencoded spaces and new lines on iOS 16 and older,
    /// `URLComponents.queryItems` doesn't encode `&`, `=` and `+` inside values, so the query is encoded manually.
    static func mailtoURL(recipients: [String], subject: String?, body: String?) -> URL? {
        guard !recipients.isEmpty else {
            return nil
        }
        var components = URLComponents()
        components.scheme = "mailto"
        components.percentEncodedPath = recipients
            .compactMap { $0.addingPercentEncoding(withAllowedCharacters: mailtoAddressAllowed) }
            .joined(separator: ",")
        var query: [String] = []
        if let subject = subject, let value = subject.addingPercentEncoding(withAllowedCharacters: mailtoQueryValueAllowed) {
            query.append("subject=\(value)")
        }
        if let body = body, let value = body.addingPercentEncoding(withAllowedCharacters: mailtoQueryValueAllowed) {
            query.append("body=\(value)")
        }
        if !query.isEmpty {
            components.percentEncodedQuery = query.joined(separator: "&")
        }
        return components.url
    }

    private static let mailtoAddressAllowed: CharacterSet = {
        var set = CharacterSet.urlPathAllowed
        set.remove(charactersIn: ",?#/")
        return set
    }()

    private static let mailtoQueryValueAllowed: CharacterSet = {
        var set = CharacterSet.urlQueryAllowed
        set.remove(charactersIn: "&=+?#")
        return set
    }()

    private func mailUnavailable(from controller: UIViewController) {
        let widget = TTLiveAgentWidget.shared
        if let handler = widget.mailUnavailableHandler {
            handler(controller)
            return
        }
        let strings = widget.strings
        let message = strings.mailUnavailableMessage
            .replacingOccurrences(of: "%@", with: widget.supportEmail ?? "")
        let alert = UIAlertController(title: strings.mailUnavailableTitle, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: strings.ok, style: .cancel))
        var presenter = controller
        while let presented = presenter.presentedViewController, !presented.isBeingDismissed {
            presenter = presented
        }
        presenter.present(alert, animated: true)
    }

}

// MARK: - MFMailComposeViewControllerDelegate

extension TTLiveAgentWidgetEmailComposer: MFMailComposeViewControllerDelegate {

    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true)
    }

}
