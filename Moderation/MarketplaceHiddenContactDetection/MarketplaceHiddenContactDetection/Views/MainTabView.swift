import StreamChat
import StreamChatSwiftUI
import SwiftUI

enum AppTab: Hashable {
    case browse
    case sell
    case inbox
    case profile
}

struct MainTabView: View {
    let user: DemoUser

    @Injected(\.chatClient) private var chatClient
    @State private var store: ListingsStore?
    @State private var selection: AppTab = .browse

    var body: some View {
        Group {
            if let store {
                TabView(selection: $selection) {
                    Tab("Marketplace", systemImage: "storefront", value: AppTab.browse) {
                        MarketplaceView(onSell: { selection = .sell })
                    }
                    Tab("Sell", systemImage: "plus.square", value: AppTab.sell) {
                        SellView(user: user, onPublished: { selection = .browse })
                    }
                    Tab("Inbox", systemImage: "message", value: AppTab.inbox) {
                        InboxView()
                    }
                    Tab("You", systemImage: "person.crop.circle", value: AppTab.profile) {
                        ProfileView(user: user)
                    }
                }
                .tabViewStyle(.sidebarAdaptable)
                .tabBarMinimizeBehavior(.onScrollDown)
                .environment(store)
            } else {
                ProgressView()
            }
        }
        .task {
            if store == nil {
                let store = ListingsStore(chatClient: chatClient)
                self.store = store
                await store.load()
            }
        }
    }
}
