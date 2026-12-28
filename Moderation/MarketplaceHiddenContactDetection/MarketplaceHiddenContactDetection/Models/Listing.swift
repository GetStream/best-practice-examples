import Foundation
import StreamChat

enum ListingCategory: String, CaseIterable, Identifiable {
    case electronics = "Electronics"
    case furniture = "Furniture"
    case homeAndKitchen = "Home & Kitchen"
    case sports = "Sports & Outdoors"
    case music = "Musical Instruments"
    case other = "Other"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .electronics: "iphone.gen3"
        case .furniture: "sofa"
        case .homeAndKitchen: "frying.pan"
        case .sports: "bicycle"
        case .music: "guitars"
        case .other: "shippingbox"
        }
    }
}

enum ListingCondition: String, CaseIterable, Identifiable {
    case new = "New"
    case likeNew = "Like new"
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"

    var id: String { rawValue }
}

/// A marketplace listing. Listings are Stream Chat messages in the `marketplace:listings`
/// channel, so every title, description and photo passes through the moderation policy.
struct Listing: Identifiable, Hashable {
    let id: MessageId
    let title: String
    let details: String
    let price: Double
    let category: String
    let condition: String
    let location: String
    let imageURLs: [URL]
    let sellerId: UserId
    let sellerName: String
    let sellerImageURL: URL?
    let createdAt: Date
    /// True when moderation masked contact details in the title or description.
    let hasMaskedText: Bool

    static let maskCharacter: Character = "⚹"

    init?(message: ChatMessage) {
        guard message.type == .regular,
              message.deletedAt == nil,
              message.localState == nil,
              message.moderationDetails?.action != .remove
        else { return nil }

        // The title is read from the moderated text, never from extraData, so masked contact
        // details in a title stay masked.
        let lines = message.text.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: false)
        let title = lines.first.map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) } ?? ""
        guard !title.isEmpty else { return nil }

        id = message.id
        self.title = title
        details = lines.count > 1 ? String(lines[1]).trimmingCharacters(in: .whitespacesAndNewlines) : ""
        price = message.extraData["listing_price"]?.numberValue ?? 0
        category = message.extraData["listing_category"]?.stringValue ?? ListingCategory.other.rawValue
        condition = message.extraData["listing_condition"]?.stringValue ?? ""
        location = message.extraData["listing_location"]?.stringValue ?? ""
        imageURLs = message.imageAttachments.map(\.imageURL)
        sellerId = message.author.id
        sellerName = message.author.name ?? message.author.id
        sellerImageURL = message.author.imageURL
        createdAt = message.createdAt
        hasMaskedText = message.text.contains(Self.maskCharacter)
    }

    var formattedPrice: String {
        price == 0
            ? "Free"
            : price.formatted(.currency(code: "USD").precision(.fractionLength(0)).locale(Locale(identifier: "en_US")))
    }

    /// A stable key for deal channel ids: `listing-bike-maya` becomes `bike-maya`.
    var dealKey: String {
        let key = id.hasPrefix("listing-") ? String(id.dropFirst("listing-".count)) : String(id.prefix(12))
        return key.filter { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
    }

    func dealChannelId(buyerId: UserId) -> ChannelId {
        ChannelId(type: .messaging, id: "deal-\(dealKey)-\(buyerId)")
    }
}
