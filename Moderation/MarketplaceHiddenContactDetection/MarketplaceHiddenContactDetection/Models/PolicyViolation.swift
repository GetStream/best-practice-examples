import Foundation
import StreamChat

/// A moderation decision on something the current user sent, shown to them as a policy warning.
struct PolicyViolation: Identifiable, Equatable {
    enum Kind: Equatable {
        /// A photo showed a phone number, email, QR code or link, so the message was removed.
        case photoBlocked
        /// The text asked to move the chat or payment off Marketplace, so the message was removed.
        case messageBlocked
        /// Blocklist rules masked contact details; the message was delivered with `⚹⚹⚹⚹`.
        case contactHidden(maskedText: String)
    }

    let id: String
    let kind: Kind

    /// Classifies a message the current user sent, after the server has returned its moderation result.
    /// - Parameter hadImage: Whether the message carried an image before moderation, since a removed
    ///   message can come back without its attachments.
    init?(message: ChatMessage, hadImage: Bool = false) {
        let details = message.moderationDetails
        let removed = message.type == .error || details?.action == .remove || details?.action == .bounce
        if removed {
            let imageFlagged = !(details?.imageHarms ?? []).isEmpty
            let hasImage = hadImage || !message.imageAttachments.isEmpty
            kind = imageFlagged || hasImage ? .photoBlocked : .messageBlocked
        } else if message.localState == nil, message.text.contains("⚹") {
            kind = .contactHidden(maskedText: message.text)
        } else {
            return nil
        }
        id = message.id
    }

    var title: String {
        switch kind {
        case .photoBlocked: "Your photo wasn't sent"
        case .messageBlocked: "Your message wasn't sent"
        case .contactHidden: "We hid contact details in your message"
        }
    }

    var message: String {
        switch kind {
        case .photoBlocked:
            "It shows contact details, such as a phone number, an email, a QR code or a link to another app. Sharing contact details in photos goes against Marketplace policies."
        case .messageBlocked:
            "It asks to move the conversation or the payment off Marketplace. Deals outside Marketplace aren't covered by Purchase Protection and go against our policies."
        case .contactHidden:
            "Sharing phone numbers, emails or links, even spelled out in words, goes against Marketplace policies. Keep the conversation here so the deal stays protected."
        }
    }

    var symbol: String {
        switch kind {
        case .photoBlocked: "photo.badge.exclamationmark"
        case .messageBlocked: "hand.raised.fill"
        case .contactHidden: "eye.slash.circle.fill"
        }
    }

    var isBlocked: Bool {
        if case .contactHidden = kind { return false }
        return true
    }
}
