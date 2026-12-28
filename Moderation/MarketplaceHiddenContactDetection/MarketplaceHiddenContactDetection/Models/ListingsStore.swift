import Combine
import Foundation
import Observation
import StreamChat
import UIKit

/// The result of publishing a listing, decided by the Stream moderation policy on `chat:marketplace`.
enum PublishOutcome: Equatable {
    /// The listing passed every check.
    case published(Listing)
    /// The listing is live, but blocklist rules masked contact details in the text.
    case publishedMasked(Listing, maskedText: String)
    /// The policy removed the listing, for example a phone number or QR code in a photo.
    case blocked(reasons: [String])
}

@MainActor
@Observable
final class ListingsStore {
    static let channelId = ChannelId(type: .custom("marketplace"), id: "listings")

    private(set) var listings: [Listing] = []
    private(set) var isLoading = false
    var loadError: String?

    private let chat: Chat
    private var cancellable: AnyCancellable?

    init(chatClient: ChatClient) {
        chat = chatClient.makeChat(with: ChannelQuery(cid: Self.channelId, pageSize: 100))
    }

    func load() async {
        guard cancellable == nil else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            try await chat.get(watch: true)
            cancellable = chat.state.$messages
                .receive(on: DispatchQueue.main)
                .sink { [weak self] messages in
                    self?.listings = messages.reversed().compactMap(Listing.init(message:))
                }
        } catch {
            loadError = error.localizedDescription
        }
    }

    func publish(
        title: String,
        description: String,
        price: Double,
        category: ListingCategory,
        condition: ListingCondition,
        location: String,
        photos: [UIImage]
    ) async throws -> PublishOutcome {
        let attachments = try photos.map { image in
            try AnyAttachmentPayload(localFileURL: Self.writeJPEG(image), attachmentType: .image)
        }
        let text = description.isEmpty ? title : "\(title)\n\n\(description)"
        let message = try await chat.sendMessage(
            with: text,
            attachments: attachments,
            extraData: [
                "listing_price": .number(price),
                "listing_currency": .string("USD"),
                "listing_category": .string(category.rawValue),
                "listing_condition": .string(condition.rawValue),
                "listing_location": .string(location),
            ],
            messageId: "listing-\(UUID().uuidString.lowercased().prefix(12))"
        )
        return Self.outcome(for: message)
    }

    func report(_ listing: Listing, reason: String) async throws {
        try await chat.flagMessage(listing.id, reason: reason)
    }

    static func outcome(for message: ChatMessage) -> PublishOutcome {
        let details = message.moderationDetails
        if message.type == .error || details?.action == .remove {
            let reasons = (details?.imageHarms ?? []) + (details?.textHarms ?? []) + (details?.blocklistsMatched ?? [])
            return .blocked(reasons: reasons)
        }
        guard let listing = Listing(message: message) else { return .blocked(reasons: []) }
        if listing.hasMaskedText {
            return .publishedMasked(listing, maskedText: message.text)
        }
        return .published(listing)
    }

    private static func writeJPEG(_ image: UIImage) throws -> URL {
        let maxSide: CGFloat = 1600
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let resized = UIGraphicsImageRenderer(size: size).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        guard let data = resized.jpegData(compressionQuality: 0.85) else {
            throw CocoaError(.fileWriteUnknown)
        }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("jpg")
        try data.write(to: url)
        return url
    }
}
