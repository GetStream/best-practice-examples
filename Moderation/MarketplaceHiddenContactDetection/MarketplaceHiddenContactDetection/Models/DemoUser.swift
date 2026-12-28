import Foundation

struct DemoUser: Identifiable, Hashable {
    enum Role: String {
        case seller
        case buyer

        var label: String {
            switch self {
            case .seller: "Seller"
            case .buyer: "Buyer"
            }
        }
    }

    let id: String
    let name: String
    let imageURL: URL?
    let role: Role
    let location: String
    let token: String
}
