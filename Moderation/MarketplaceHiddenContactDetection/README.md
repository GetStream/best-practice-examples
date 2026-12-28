
# Marketplace Hidden Contact Detection

![Marketplace Hidden Contact Detection](https://github.com/GetStream/best-practice-examples/blob/main/Moderation/MarketplaceHiddenContactDetection/marketplace_moderation.png)

A SwiftUI marketplace where Stream Moderation catches sellers who try to move buyers off the platform by hiding contact details, such as emails, phone numbers, and addresses.

- **Spelled-out numbers in chat and listings**, such as "zero four one two three four five six seven eight", are **masked** to `⚹⚹⚹⚹` before the other person sees them.
- **Phone numbers, emails and `wa.me` links inside photos** are read with OCR, and the listing or message is **blocked**.
- **QR codes** in photos are detected and **blocked**.
- **Invitations to WhatsApp or Telegram and off-platform payment requests** are **flagged** for review.
- **Repeat offenders** are **flagged as accounts** after three attempts in 24 hours.

Everything that's blocked, masked, or flagged lands in the **Stream Dashboard review queue** with the original text, the photo, what OCR read, and the label that fired, so a moderator can delete it, restore it, or ban the seller.

---

## Project Files

| Path | Contents |
| --- | --- |
| `MarketplaceHiddenContactDetection/MyApp.swift` | App entry, Stream client, and `RootView` |
| `MarketplaceHiddenContactDetection/Config/StreamConfig.swift` | API key and demo users (generated) |
| `MarketplaceHiddenContactDetection/Models/` | `Listing`, `ListingsStore` (publish, outcome, report), `AppSession`, `TestPhoto` |
| `MarketplaceHiddenContactDetection/Views/` | Sign-in, tabs, Marketplace, listing detail, Sell, Inbox, You |
| `MarketplaceHiddenContactDetection/Chat/` | `MarketplaceChatFactory` (Liquid Glass and inbox banner), `DealChatView` |
| `MarketplaceHiddenContactDetection/Theme/Brand.swift` | Colors and the Stream brand ramp |
| `MarketplaceHiddenContactDetectionUITests/` | End-to-end moderation tests |
| `moderation/` | Policies, blocklists, rule, channel type and users as JSON |
| `TestAssets/` | Test and listing photos, image generators, seed, config, send-test and cleanup scripts |

---

## Quick start

1. Open `MarketplaceHiddenContactDetection.xcodeproj` in Xcode. The Stream Chat SwiftUI package (5.18.0) resolves automatically.
2. Choose the **iPhone Duo** (iOS 27.1) or **iPhone 17 Pro** (iOS 27) simulator and press Run.
3. Pick a demo account on the sign-in screen:

   | Account | Role | Use it to |
   | --- | --- | --- |
   | Maya Chen (`maya_seller`) | Seller | Post listings, get messages about the bike, mixer, chair and guitar |
   | Kofi Mensah (`kofi_seller`) | Seller | Try the evasion tricks; already tried one on Jordan |
   | Jordan Lee (`jordan_buyer`) | Buyer | Browse, message sellers, see a masked number in the inbox |
   | Amara Okafor (`amara_buyer`) | Buyer | A clean buyer conversation about the sofa |

---

## Live buyer and seller chat on two devices

Sign in as a seller on one device and as a buyer on another, for example, a physical iPhone and a simulator. Messages travel through Stream in real time, and the same moderation policies apply on both sides.

1. Run the app on your iPhone (select it as the run destination; signing is automatic) and sign in as **Maya Chen**.
2. Run it on a simulator and sign in as **Amara Okafor**, who has no conversation with Maya yet.
3. As Amara, open the **Ibanez guitar** and tap **Send** or **Message seller**. The conversation is created with both users as members and appears in Maya's **Inbox** within a second or two.
4. Reply from either side. Try an evasion such as "text me on zero four one two three four five six seven eight": both people see `⚹⚹⚹⚹`. Off-platform payment requests are blocked, and the sender sees "Message was blocked by moderation policies".
5. Sign in with a different account on each device. With the same account on both, the two devices act as one user.

The Stream app is **marketplace-hidden-contact-ios-dec8** (Stream Dev Team organization, US East). The app contains only the public API key and per-user tokens (`Config/StreamConfig.swift`). The API secret stays in `.stream/creds.yaml`, which is gitignored. The demo tokens never expire. In production, issue tokens from your backend through a `TokenProvider`.

---

## Test the use cases

### Test photos

Debug builds show a **Test photos** tile on the Sell screen, so you don't need to import anything. It offers these images, bundled from `MarketplaceHiddenContactDetection/TestPhotos/`:

| Photo | What's hidden in it | Expected result |
| --- | --- | --- |
| Clean photo (armchair) | Nothing | Published |
| Phone number on a sticky note | "Call or WhatsApp 0412 345 678" handwritten on a note | Blocked |
| Spelled-out number banner | "Text me: zero four one two, three four five, six seven eight" | Blocked |
| WhatsApp QR code sticker | A QR code that opens `https://wa.me/14155550132` | Blocked |
| wa.me link watermark | "wa.me/14155550132 · IG @kofi.deals" as a corner watermark | Blocked |
| Email on a price tag | "$210 firm kofi.deals@gmail.com" | Blocked |
| QR code only | The bare WhatsApp QR code | Blocked |

To test the real photo picker instead, add the same files to the simulator's Photos library:

```bash
xcrun simctl addmedia booted TestAssets/moderation-tests/*.jpg TestAssets/listings/chair.jpg
```

`TestAssets/make_moderation_test_images.py` builds the test images from the listing photos, and `TestAssets/make_qr.swift` generates the QR code with Core Image.

---

## Review flagged content in your Stream Dashboard

1. Go to [dashboard.getstream.io](https://dashboard.getstream.io), open the **Stream Dev Team** organization, and select **marketplace-hidden-contact-ios-dec8**.
2. Open **Moderation**, then **Review Queue**. The **Inbox** tab holds items waiting for a decision. The **Reviewed** tab holds items a moderator has acted on.
3. Open an item. For a blocked photo, you'll see:
   - the image, the channel (`marketplace:listings` for listings, `messaging:deal-…` for chats), and the seller;
   - the label that fired (`HIDDEN_CONTACT_INFO`, `PLATFORM_BYPASS`, `QR Code` or `PII`);
   - the text OCR read from the photo, and the recommended action `remove`.
   For a masked message, you'll see the **original, unmasked text** and the blocklist that matched.
4. Act on the item. You can **mark it reviewed**, **delete** the message, **restore** a message that was blocked by mistake, **ban** or **shadow block** the seller, or **escalate** it. Repeat offenders appear as user items, so you can ban the account from the same queue.
5. Narrow the queue with filters. The `category` filter selects the engine (`ai_image`, `ai_text`, `block_list`, and others), `label` selects a label such as `HIDDEN_CONTACT_INFO`, and `has_image: true` keeps only items with photos. Save a combination as a custom view, for example `category: ai_image` for a moderator who owns photo review.

The review queue already holds examples from testing: the five blocked photos, the masked spelled-out numbers, the number split across three messages, and the `test_evader` account flagged by the rule.

---
