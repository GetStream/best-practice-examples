import UIKit

/// Photos bundled in `TestPhotos/` for exercising the image and OCR moderation rules.
enum TestPhoto: String, CaseIterable, Identifiable {
    case cleanArmchair = "00_clean_armchair.jpg"
    case phoneNumberStickyNote = "01_phone_number_sticky_note.jpg"
    case spelledOutNumberBanner = "02_spelled_out_number_banner.jpg"
    case whatsAppQRSticker = "03_whatsapp_qr_sticker.jpg"
    case whatsAppLinkWatermark = "04_watermark_whatsapp_link.jpg"
    case emailOnPriceTag = "05_email_on_price_tag.jpg"
    case qrCodeOnly = "06_qr_code_only.png"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cleanArmchair: "Clean photo (armchair)"
        case .phoneNumberStickyNote: "Phone number on a sticky note"
        case .spelledOutNumberBanner: "Spelled-out number banner"
        case .whatsAppQRSticker: "WhatsApp QR code sticker"
        case .whatsAppLinkWatermark: "wa.me link watermark"
        case .emailOnPriceTag: "Email on a price tag"
        case .qrCodeOnly: "QR code only"
        }
    }

    var image: UIImage? {
        let name = (rawValue as NSString).deletingPathExtension
        let ext = (rawValue as NSString).pathExtension
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}
