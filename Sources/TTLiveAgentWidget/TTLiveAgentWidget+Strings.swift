import Foundation

extension TTLiveAgentWidget {
    
    public struct Strings {
        public let widgetTitle: String
        public let contactUs: String
        public let other: String
        public let questions: String
        public let needMoreHelp: String
        public let rateApp: String
        
        /// Title of the alert shown when no email can be sent (no Mail account and no app for `mailto:`).
        public var mailUnavailableTitle = "Email is not configured"
        /// Message of the alert shown when no email can be sent. `%@` is replaced with `supportEmail`.
        public var mailUnavailableMessage = "Please set up an email account or contact us at %@."
        /// Title of the button that closes the alert.
        public var ok = "OK"
        
        public init(widgetTitle: String, contactUs: String, other: String, questions: String, needMoreHelp: String, rateApp: String) {
            self.widgetTitle = widgetTitle
            self.contactUs = contactUs
            self.other = other
            self.questions = questions
            self.needMoreHelp = needMoreHelp
            self.rateApp = rateApp
        }
        
        static var `default` = Strings(
            widgetTitle: "Help",
            contactUs: "Contact us",
            other: "Other",
            questions: "Questions",
            needMoreHelp: "Need more help?",
            rateApp: "Rate App"
        )
    }
    
}
