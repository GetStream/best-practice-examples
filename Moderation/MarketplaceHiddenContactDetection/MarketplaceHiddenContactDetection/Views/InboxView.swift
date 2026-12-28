import StreamChat
import StreamChatSwiftUI
import SwiftUI

struct InboxView: View {
    @Injected(\.chatClient) private var chatClient
    @State private var channelListController: ChatChannelListController?

    var body: some View {
        Group {
            if let channelListController {
                ChatChannelListView(
                    viewFactory: MarketplaceChatFactory.shared,
                    channelListController: channelListController,
                    title: "Inbox"
                )
            } else {
                ProgressView()
            }
        }
        .task {
            guard channelListController == nil, let userId = chatClient.currentUserId else { return }
            channelListController = chatClient.channelListController(
                query: ChannelListQuery(
                    filter: .and([
                        .equal(.type, to: .messaging),
                        .containMembers(userIds: [userId]),
                    ]),
                    sort: [Sorting(key: .lastMessageAt, isAscending: false)]
                )
            )
        }
    }
}
