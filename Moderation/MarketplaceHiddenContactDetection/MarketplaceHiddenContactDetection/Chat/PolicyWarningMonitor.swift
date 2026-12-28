import Combine
import Foundation
import Observation
import StreamChat

/// Watches the current user's messages in one channel and raises a warning when moderation masks or removes one.
@MainActor
@Observable
final class PolicyWarningMonitor {
    var violation: PolicyViolation?

    @ObservationIgnored private var cancellable: AnyCancellable?
    @ObservationIgnored private var warnedIds: Set<MessageId> = []
    @ObservationIgnored private var idsWithImages: Set<MessageId> = []
    /// Only messages sent while the chat is open trigger a warning, not older ones in the history.
    @ObservationIgnored private let startedAt = Date().addingTimeInterval(-5)

    func start(_ controller: ChatChannelController, userId: UserId) {
        guard cancellable == nil else { return }
        cancellable = controller.messagesChangesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] changes in
                self?.inspect(changes.map(\.item), userId: userId)
            }
    }

    func warn(_ violation: PolicyViolation) {
        guard warnedIds.insert(violation.id).inserted else { return }
        self.violation = violation
    }

    private func inspect(_ messages: [ChatMessage], userId: UserId) {
        for message in messages where message.author.id == userId && message.createdAt >= startedAt {
            if !message.imageAttachments.isEmpty {
                idsWithImages.insert(message.id)
            }
            if let violation = PolicyViolation(message: message, hadImage: idsWithImages.contains(message.id)) {
                warn(violation)
            }
        }
    }
}
