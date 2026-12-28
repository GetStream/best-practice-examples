import StreamChat
import StreamChatSwiftUI
import SwiftUI
import UIKit

enum Brand {
    static let blue = Color(hex: 0x005FFF)
    static let blueTint = Color(hex: 0xEBF2FF)
    static let canvas = Color(hex: 0xF0F2F5)
    static let card = Color.white
    static let textPrimary = Color(hex: 0x050505)
    static let textSecondary = Color(hex: 0x65676B)
    static let divider = Color(hex: 0xE4E6EB)
    static let success = Color(hex: 0x31A24C)
    static let warning = Color(hex: 0xF7B928)
    static let danger = Color(hex: 0xE41E3F)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

extension Appearance {
    /// Brand ramp built around the #005FFF accent. Most of the SDK's semantic tokens derive from it.
    static func marketplace() -> Appearance {
        let colors = Appearance.ColorPalette()
        colors.brand50 = UIColor(hex: 0xEBF2FF)
        colors.brand100 = UIColor(hex: 0xD6E4FF)
        colors.brand150 = UIColor(hex: 0xBDD4FF)
        colors.brand200 = UIColor(hex: 0x99BDFF)
        colors.brand300 = UIColor(hex: 0x5C95FF)
        colors.brand400 = UIColor(hex: 0x2E78FF)
        colors.brand500 = UIColor(hex: 0x005FFF)
        colors.brand600 = UIColor(hex: 0x004ED6)
        colors.brand700 = UIColor(hex: 0x003EAD)
        colors.brand800 = UIColor(hex: 0x002F85)
        colors.brand900 = UIColor(hex: 0x00215E)
        colors.accentPrimary = UIColor(hex: 0x005FFF)
        colors.navigationBarTintColor = UIColor(hex: 0x005FFF)

        let appearance = Appearance()
        appearance.colorPalette = colors
        return appearance
    }
}
