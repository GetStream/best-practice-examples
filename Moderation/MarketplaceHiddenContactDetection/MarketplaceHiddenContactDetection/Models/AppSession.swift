import Foundation
import Observation
import StreamChat

@MainActor
@Observable
final class AppSession {
    private(set) var currentUser: DemoUser?
    private(set) var connectingUserId: String?
    var errorMessage: String?

    let chatClient: ChatClient

    init(chatClient: ChatClient) {
        self.chatClient = chatClient
    }

    func signIn(as user: DemoUser) async {
        guard connectingUserId == nil else { return }
        connectingUserId = user.id
        errorMessage = nil
        defer { connectingUserId = nil }

        do {
            try await chatClient.connectUser(
                userInfo: UserInfo(id: user.id, name: user.name, imageURL: user.imageURL),
                token: Token(stringLiteral: user.token)
            )
            currentUser = user
        } catch {
            errorMessage = "Couldn't sign in as \(user.name). \(error.localizedDescription)"
        }
    }

    func signOut() async {
        // Wait for logout to finish before another user connects; the SDK keeps a local database.
        await chatClient.logout()
        currentUser = nil
    }
}
