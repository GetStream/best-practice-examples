import Foundation

/// Demo configuration. Tokens are non-expiring user tokens minted with the Stream CLI.
/// In production, fetch tokens from your backend with a `TokenProvider` instead.
enum StreamConfig {
    static let apiKey = "YOUR_STREAM_API_KEY"

    static let demoUsers: [DemoUser] = [
        DemoUser(
            id: "maya_seller",
            name: "Maya Chen",
            imageURL: URL(string: "https://randomuser.me/api/portraits/women/44.jpg"),
            role: .seller,
            location: "Mission District, San Francisco",
            token: "DEMO_USER_TOKEN"
        ),
        DemoUser(
            id: "kofi_seller",
            name: "Kofi Mensah",
            imageURL: URL(string: "https://randomuser.me/api/portraits/men/32.jpg"),
            role: .seller,
            location: "Oakland, CA",
            token: "DEMO_USER_TOKEN"
        ),
        DemoUser(
            id: "jordan_buyer",
            name: "Jordan Lee",
            imageURL: URL(string: "https://randomuser.me/api/portraits/men/46.jpg"),
            role: .buyer,
            location: "Berkeley, CA",
            token: "DEMO_USER_TOKEN"
        ),
        DemoUser(
            id: "amara_buyer",
            name: "Amara Okafor",
            imageURL: URL(string: "https://randomuser.me/api/portraits/women/65.jpg"),
            role: .buyer,
            location: "San Jose, CA",
            token: "DEMO_USER_TOKEN"
        ),
    ]
}
