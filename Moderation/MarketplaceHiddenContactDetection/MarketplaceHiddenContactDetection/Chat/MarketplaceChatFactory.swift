import StreamChat
import StreamChatSwiftUI
import SwiftUI

/// Chat UI factory. `LiquidGlassStyles` gives the composer and its buttons the floating glass treatment.
final class MarketplaceChatFactory: ViewFactory {
    @Injected(\.chatClient) var chatClient

    static let shared = MarketplaceChatFactory()

    var styles = LiquidGlassStyles()

    private init() {}

    func makeChannelDestination(options: ChannelDestinationOptions) -> @MainActor (ChannelSelectionInfo) -> ModeratedChatView {
        { [chatClient] selectionInfo in
            ModeratedChatView(
                channelController: chatClient.channelController(for: selectionInfo.channel.cid),
                scrollToMessage: selectionInfo.message,
                isInSplitView: options.isInSplitView
            )
        }
    }

    func makeChannelListTopView(options: ChannelListTopViewOptions) -> some View {
        SafetyBanner(
            symbol: "checkmark.shield.fill",
            title: "Keep chats and payments on Marketplace",
            message: "Purchase Protection only covers deals made here. Phone numbers, emails and links to other apps are hidden automatically."
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}
