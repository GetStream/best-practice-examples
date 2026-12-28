import StreamChat
import StreamChatSwiftUI
import SwiftUI

/// Opens the one-to-one buyer and seller conversation for a listing, creating it on first use.
struct DealChatView: View {
    let listing: Listing
    let firstMessage: String?

    @Injected(\.chatClient) private var chatClient
    @State private var channelController: ChatChannelController?
    @State private var errorMessage: String?
    @State private var firstMessageViolation: PolicyViolation?

    var body: some View {
        Group {
            if let channelController {
                ModeratedChatView(
                    channelController: channelController,
                    initialViolation: firstMessageViolation
                )
            } else if let errorMessage {
                ContentUnavailableView(
                    "Couldn't open the conversation",
                    systemImage: "exclamationmark.bubble",
                    description: Text(errorMessage)
                )
            } else {
                ProgressView("Opening conversation")
            }
        }
        .task { await open() }
    }

    private func open() async {
        guard channelController == nil, let buyerId = chatClient.currentUserId else { return }
        let cid = listing.dealChannelId(buyerId: buyerId)
        do {
            let chat = try chatClient.makeChat(
                with: cid,
                name: listing.title,
                imageURL: listing.imageURLs.first,
                members: [listing.sellerId],
                extraData: [
                    "listing_message_id": .string(listing.id),
                    "listing_price": .number(listing.price),
                    "listing_seller_id": .string(listing.sellerId),
                ]
            )
            try await chat.get(watch: true)
            if let firstMessage {
                let sent = try await chat.sendMessage(with: firstMessage)
                firstMessageViolation = PolicyViolation(message: sent)
            }
            channelController = chatClient.channelController(for: cid)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
