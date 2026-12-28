import StreamChat
import StreamChatSwiftUI
import SwiftUI

@main
struct MyApp: App {
    @State private var streamChat: StreamChat
    @State private var session: AppSession

    init() {
        let chatClient = ChatClient(config: ChatClientConfig(apiKey: .init(StreamConfig.apiKey)))
        _streamChat = State(wrappedValue: StreamChat(chatClient: chatClient, appearance: .marketplace()))
        _session = State(wrappedValue: AppSession(chatClient: chatClient))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .tint(Brand.blue)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        if let user = session.currentUser {
            MainTabView(user: user)
                .id(user.id)
        } else {
            SignInView()
        }
    }
}
