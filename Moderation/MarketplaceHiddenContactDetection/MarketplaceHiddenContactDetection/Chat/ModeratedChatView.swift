import StreamChat
import StreamChatSwiftUI
import SwiftUI

/// Stream's channel view with a policy warning that pops up when the user's own message is masked or removed.
struct ModeratedChatView: View {
    let channelController: ChatChannelController
    var scrollToMessage: ChatMessage?
    var isInSplitView = false
    /// A violation detected before the chat opened, such as the quick message sent from a listing.
    var initialViolation: PolicyViolation?

    @Injected(\.chatClient) private var chatClient
    @State private var monitor = PolicyWarningMonitor()

    var body: some View {
        ChatChannelView(
            viewFactory: MarketplaceChatFactory.shared,
            channelController: channelController,
            scrollToMessage: scrollToMessage,
            isInSplitView: isInSplitView
        )
        .task {
            if let initialViolation {
                monitor.warn(initialViolation)
            }
            if let userId = chatClient.currentUserId {
                monitor.start(channelController, userId: userId)
            }
        }
        .sheet(item: $monitor.violation) { violation in
            PolicyWarningView(violation: violation) {
                monitor.violation = nil
            }
        }
    }
}
