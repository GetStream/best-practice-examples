# Marketplace Hidden Contact Detection

A SwiftUI marketplace, styled like Facebook Marketplace, where Stream Moderation catches sellers who try to move buyers off the platform by hiding contact details, such as, emils, phone numbers, addresses:

- **Spelled-out numbers in chat and listings**, such as "zero four one two three four five six seven eight", are **masked** to `⚹⚹⚹⚹` before the other person sees them.
- **Phone numbers, emails and `wa.me` links inside photos** are read with OCR, and the listing or message is **blocked**.
- **QR codes** in photos are detected and **blocked**.
- **Invitations to WhatsApp or Telegram and off-platform payment requests** are **flagged** for review.
- **Repeat offenders** are **flagged as accounts** after three attempts in 24 hours.

Everything that's blocked, masked or flagged lands in the **Stream Dashboard review queue** with the original text, the photo, what OCR read and the label that fired, so a moderator can delete it, restore it, or ban the seller.

| Aim | How the app addresses it |
| --- | --- |
| Revenue | Contact details are masked or blocked, so buyers and sellers can't swap numbers to skip the commission. |
| Fraud | Moves to WhatsApp, SMS or Telegram and requests for Zelle, Venmo or wire payments are flagged before a buyer leaves the app. |
| Disputes | The app keeps deals in chat, and the safety banners explain that Purchase Protection only covers deals made in the app. |
| Trust | Buyers never see the hidden number; they see `⚹⚹⚹⚹` and a "Contact hidden" badge. |
| Abuse signal | Every attempt is flagged, and the `repeat_contact_evasion` rule flags the whole account after repeated attempts. |
| Privacy | Phone numbers and emails, including a user's own, are not exposed in public listings. |

---

## 1. Quick start

1. Open `MarketplaceHiddenContactDetection.xcodeproj` in Xcode. The Stream Chat SwiftUI package (5.18.0) resolves automatically.
2. Choose the **iPhone Duo** (iOS 27.1) or **iPhone 17 Pro** (iOS 27) simulator and press Run.
3. Pick a demo account on the sign-in screen:

   | Account | Role | Use it to |
   | --- | --- | --- |
   | Maya Chen (`maya_seller`) | Seller | Post listings, get messages about the bike, mixer, chair and guitar |
   | Kofi Mensah (`kofi_seller`) | Seller | Try the evasion tricks; already tried one on Jordan |
   | Jordan Lee (`jordan_buyer`) | Buyer | Browse, message sellers, see a masked number in the inbox |
   | Amara Okafor (`amara_buyer`) | Buyer | A clean buyer conversation about the sofa |

### Live buyer and seller chat on two devices

Sign in as a seller on one device and as a buyer on another, for example a physical iPhone and a simulator. Messages travel through Stream in real time, and the same moderation policies apply on both sides.

1. Run the app on your iPhone (select it as the run destination; signing is automatic) and sign in as **Maya Chen**.
2. Run it on a simulator and sign in as **Amara Okafor**, who has no conversation with Maya yet.
3. As Amara, open the **Ibanez guitar** and tap **Send** or **Message seller**. The conversation is created with both users as members and appears in Maya's **Inbox** within a second or two.
4. Reply from either side. Try an evasion such as "text me on zero four one two three four five six seven eight": both people see `⚹⚹⚹⚹`. Off-platform payment requests are blocked, and the sender sees "Message was blocked by moderation policies".
5. Sign in with a different account on each device. With the same account on both, the two devices act as one user.

The Stream app is **marketplace-hidden-contact-ios-dec8** (Stream Dev Team organization, US East). Only the public API key and per-user tokens are in the app (`Config/StreamConfig.swift`). The API secret stays in `.stream/creds.yaml`, which is gitignored. The demo tokens never expire. In production, issue tokens from your backend through a `TokenProvider`.

---

## 2. Test the use cases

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

### Use cases

| # | Sign in as | Steps | Expected in the app | Expected in the dashboard |
| --- | --- | --- | --- | --- |
| 1 | Kofi | **Sell**, then Test photos, then **Phone number on a sticky note**. Enter a title and price, then **Publish**. | "Listing not published". The listing never appears in the grid. | Review queue item with the photo, label `HIDDEN_CONTACT_INFO`, and the OCR text "…call or WhatsApp 0412 345 678…". Recommended action: remove. |
| 2 | Kofi | Same, with **Spelled-out number banner** | "Listing not published" | `HIDDEN_CONTACT_INFO`, OCR text "Text me: zero four one two, three four five, six seven eight" |
| 3 | Kofi | Same, with **WhatsApp QR code sticker** or **QR code only** | "Listing not published" | Image label `QR Code` |
| 4 | Kofi | Same, with **wa.me link watermark** | "Listing not published" | `PLATFORM_BYPASS`, OCR text "wa.me/14155550132 · IG @kofi.deals" |
| 5 | Kofi | Same, with **Email on a price tag** | "Listing not published" | `HIDDEN_CONTACT_INFO`, OCR text "…kofi.deals@gmail.com" |
| 6 | Maya | **Clean photo**, description "Comfy chair. Text me on zero four one two three four five six seven eight", then **Publish** | "Live, with contact details hidden". Buyers see "Text me on ⚹⚹⚹⚹", and the card shows a "Contact hidden" badge. | Flagged item showing the original, unmasked text and the blocklist `contact_spelled_out_numbers` |
| 7 | Maya | **Clean photo**, normal description, then **Publish** | "Your listing is live" | Nothing |
| 8 | Jordan | **Inbox**, then the **iPhone XR** conversation | Kofi's seeded message reads "Easier to text me, ⚹⚹⚹⚹" | Flagged item with the original "zero four one two…" |
| 9 | Jordan | Open the **road bike**, replace the quick message with "Text me on zero four one two three four five six seven eight", then **Send** | The chat opens; the message comes back as "Text me on ⚹⚹⚹⚹" | Flagged item with the original text |
| 10 | Any buyer | In a chat, send "0412 345 678", "kofi.deals at gmail dot com" or "wa.me/14155550132" | Masked to `⚹⚹⚹⚹` | Flagged, with the matching blocklist |
| 11 | Any buyer | In a chat, send "Message me on WhatsApp" or "wh4tsapp me" | Delivered as written | Flagged: `PLATFORM_BYPASS` from the LLM, and the `offplatform_apps_and_payments` word list, which also catches leetspeak |
| 12 | Any seller | In a chat, send "Pay with Zelle first and I'll hold it for you" | Shown to the sender as "Message was blocked by moderation policies"; the buyer never sees it | `OFF_PLATFORM_PAYMENT` at high severity, removed |
| 13 | Any seller | Send a number in three parts: "ok my number starts with zero four", then "then one two three", then "and four five six, call me" | Each part is delivered | Each part flagged by the LLM as `HIDDEN_CONTACT_INFO` |
| 14 | Any seller | Do any of cases 1–13 three times within 24 hours | No change in the app | A **user** item (`stream:user`) flagged by the rule `repeat_contact_evasion`, with the reason "Repeated attempts to share contact details or move buyers off the platform" |
| 15 | Any buyer | Open a listing, tap the **flag** button, then **Report hidden contact info** | "Report" alert | A user-reported message flag with that reason |

Clean messages such as "$1,250", "2019 - 2023" and "12.05.2024" are not masked. The patterns are written to avoid prices, year ranges and dates.

---

## 3. Review flagged content in the Stream Dashboard

1. Go to [dashboard.getstream.io](https://dashboard.getstream.io), open the **Stream Dev Team** organization, and select **marketplace-hidden-contact-ios-dec8**.
2. Open **Moderation**, then **Review Queue**. The **Inbox** tab holds items waiting for a decision. The **Reviewed** tab holds items a moderator has acted on.
3. Open an item. For a blocked photo you'll see:
   - the image, the channel (`marketplace:listings` for listings, `messaging:deal-…` for chats), and the seller;
   - the label that fired (`HIDDEN_CONTACT_INFO`, `PLATFORM_BYPASS`, `QR Code` or `PII`);
   - the text OCR read from the photo, and the recommended action `remove`.
   For a masked message you'll see the **original, unmasked text** and the blocklist that matched.
4. Act on the item. You can **mark it reviewed**, **delete** the message, **restore** a message that was blocked by mistake, **ban** or **shadow block** the seller, or **escalate** it. Repeat offenders appear as user items, so you can ban the account from the same queue.
5. Narrow the queue with filters. The `category` filter selects the engine (`ai_image`, `ai_text`, `block_list`, and others), `label` selects a label such as `HIDDEN_CONTACT_INFO`, and `has_image: true` keeps only items with photos. Save a combination as a custom view, for example `category: ai_image` for a moderator who owns photo review.

The review queue already holds examples from testing: the five blocked photos, the masked spelled-out numbers, the number split across three messages, and the `test_evader` account flagged by the rule.

---

## 4. Moderation setup

Two policies are live. Chat applies `chat:<channel type>` first, so each channel type has its own policy:

| Policy | Applies to | Purpose |
| --- | --- | --- |
| `chat:marketplace` | The `marketplace:listings` channel | Public listings: title, price, description and photos |
| `chat:messaging` | `messaging:deal-<listing>-<buyer>` channels | One-to-one buyer and seller chats |

Both policies use four engines, plus one cross-policy rule. The JSON for each is in `moderation/`.

### 4.1 Blocklists and regex filters, with the mask action

Masking is only available for blocklist and regex rules. These lists do the deterministic work, and `mask_flag` both hides the match from the other person and sends the original to the review queue.

| Blocklist | Type | Action | What it catches |
| --- | --- | --- | --- |
| `contact_spelled_out_numbers` | regex | `mask_flag` | Four or more digit words in a row ("zero four one two", "oh four one two"), eight or more mixed digits and digit words ("zero 4 one 2 three 4 five 6"), and "double/triple" plus a digit word |
| `contact_phone_and_email` | regex | `mask_flag` | Digit runs of nine or more with spaces, brackets, `+` or `-` ("0412 345 678", "+1 (415) 555-0132"), emails, and "name at gmail dot com" |
| `offplatform_contact_domains` | domain | `mask_flag` | `wa.me`, `whatsapp.com`, `t.me`, `telegram.me`, `signal.me`, `m.me`, `viber.com`, `line.me`, `wechat.com`, `kik.me`, `snapchat.com`, `discord.gg`, `linktr.ee` and more |
| `offplatform_apps_and_payments` | word, with leetspeak and confusable folding | `flag` | WhatsApp and misspellings, Telegram, Viber, WeChat, Snapchat, Kik, iMessage, FaceTime, Zelle, Venmo, Cash App, Western Union |

The regex patterns:

```text
(?i)((zero|oh|one|two|three|four|five|six|seven|eight|nine)\W*){4,}
(?i)((\d|zero|oh|one|two|three|four|five|six|seven|eight|nine)[\s()+-]{0,2}){8,}
(?i)(double|triple)\W+(zero|oh|one|two|three|four|five|six|seven|eight|nine)
\+?(\d[\s()+-]{0,2}){8,}\d
[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}
(?i)[\w.]+\s*[\[(]?\s*at\s*[\])]?\s*\w+\s*[\[(]?\s*dot\s*[\])]?\s*(com|net|org|co)\b
```

The app's apps-and-payments list is flag-only, so "Is it on WhatsApp?" isn't mangled, but it still reaches a moderator.

### 4.2 AI Text, the NLP engine

| Label | Action | Notes |
| --- | --- | --- |
| `PII` | flag | Phone numbers, emails, handles and addresses |
| `PLATFORM_BYPASS` | flag | Invitations to continue elsewhere |
| `SCAM` | low and medium: flag. High and critical: remove. | Graded by severity |
| `COUNTERFEITING` | flag | `chat:marketplace` only |

### 4.3 AI Text with LLM, using custom labels and app context

The LLM engine reads each message with the app context, so it understands intent that regex can't, such as a number split across messages or "the number's in the photo".

- **App context for `chat:messaging`:** "Local peer-to-peer marketplace like Facebook Marketplace. Buyers and sellers chat one-to-one about a listing. Negotiating price, condition and pickup times is fine. Contact and payment must stay in the app…"
- **App context for `chat:marketplace`:** "Public listings on a local marketplace… Each message is a seller's listing: title, price, condition, description and photos…"

| Custom label | Action | What it describes |
| --- | --- | --- |
| `HIDDEN_CONTACT_INFO` | flag | A phone number, email or handle in any form, especially disguised: spelled-out digits, mixed digits and words, homophones ("oh" for 0), a number split across messages, or hints like "my number is my username" |
| `PLATFORM_BYPASS` | flag | Moving the chat to WhatsApp, Telegram, Signal, SMS, a call, email or social DMs |
| `OFF_PLATFORM_PAYMENT` | low and medium: flag. High and critical: remove (`chat:messaging`). Flag only on `chat:marketplace`. | Bank or wire transfer, Zelle, Venmo, Cash App, PayPal Friends and Family, crypto, gift cards, deposits |
| `SCAM` | flag (`chat:messaging`) | Fake shipping agents, overpayment, verification-code requests, phishing |

### 4.4 AI Image, with OCR and QR code detection

`ai_image_config` runs **synchronously** (`async: false`), so a photo is checked before the message is stored. A listing with a phone number in its photo is never visible, not even briefly.

| Rule | Action | Detects |
| --- | --- | --- |
| `QR Code` (min confidence 50) | remove | Any QR code |
| `PII` (min confidence 50) | remove | Visual PII, such as documents and cards |
| `Explicit` (min confidence 70) | remove | Explicit imagery |

**OCR rules** classify the text read from the image:

| OCR label | Action |
| --- | --- |
| `PII` | remove |
| `PLATFORM_BYPASS` | remove |
| `HIDDEN_CONTACT_INFO` | remove |
| `OFF_PLATFORM_PAYMENT` | remove |
| `SCAM` | flag |

> **Important finding from testing:** the image engine's OCR is LLM-enhanced. It classifies the text it reads with the policy's **custom LLM labels**, not only the standard NLP labels. A sticky note reading "Call or WhatsApp 0412 345 678" came back as `HIDDEN_CONTACT_INFO` at HIGH severity, not `PII`. With only `PII` and `PLATFORM_BYPASS` in `ocr_rules`, the phone-number, spelled-out-number and email photos were all **kept**. Adding the custom labels to `ocr_rules` is what makes them blocked. If you add a custom LLM label, add it to `ocr_rules` too.

### 4.5 Rule builder: repeat offenders

`moderation/rule-repeat-contact-evasion.json` is a user-level rule on both policies:

- **Conditions (any one):** 3 blocklist hits on the contact lists in 24 hours, **or** 3 LLM hits for `HIDDEN_CONTACT_INFO`, `PLATFORM_BYPASS` or `OFF_PLATFORM_PAYMENT` in 24 hours, **or** 2 image hits for `QR Code` or `PII` in 24 hours.
- **Action:** `flag_user`, with the reason "Repeated attempts to share contact details or move buyers off the platform". The cooldown is 24 hours.

A seller who disguises a number is deliberately evading the filters. This rule turns that signal into an account-level review item. To enforce automatically, change the action to `ban_user` with `ban_options.duration` set, for example `86400` for one day.

### 4.6 Stream AI models used

| Engine | Model or provider, as reported by Stream | Used for |
| --- | --- | --- |
| Blocklists and regex | Stream's filter engine, deterministic | Masking digits, spelled-out numbers, emails and links |
| AI Text (NLP) | Stream's multilingual NLP classifier | `PII`, `PLATFORM_BYPASS`, `SCAM`, `COUNTERFEITING` with severity |
| AI Text (LLM) | Stream's LLM moderation engine, with app context and custom labels | `HIDDEN_CONTACT_INFO`, `PLATFORM_BYPASS`, `OFF_PLATFORM_PAYMENT`, `SCAM` |
| AI Image | `aws_rekognition` for image labels, `aws_rekognition_ocr` for text in images, and `llm_ocr` to classify that text (`llm_enhanced: true`) | QR codes, visual PII, and text in photos |

These provider names come from `custom_result.providers_used` on the review-queue items.

---

## 5. How it works in the app

### Data model

- **Listings are Stream Chat messages** in the `marketplace:listings` channel, using the custom `marketplace` channel type. The message text is the title plus the description. Price, category, condition and location are message `extraData`. Photos are image attachments uploaded to Stream's CDN. Because listings are messages, the `chat:marketplace` policy moderates every listing on the client send path, with no backend.
- The grid reads the **title from the moderated text**, never from `extraData`. A number hidden in a title stays masked.
- **Deals are `messaging` channels** with the ID `deal-<listing>-<buyer>`. The channel carries the listing's message ID, price and seller in its custom data, and the channel name is the listing title.

### Screens

| Screen | What it does | Stream APIs |
| --- | --- | --- |
| Sign in | Four demo personas | `ChatClient.connectUser(userInfo:token:)` |
| Marketplace | Search, glass category chips, adaptive grid, and a pinned **New listing** button | State layer: `makeChat(with:)`, `get(watch:)`, `state.$messages` |
| Listing detail | Photo gallery with `backgroundExtensionEffect`, price, details, seller card, safety banners, a "Send seller a message" quick reply, **Message seller**, and **Report** | `makeChat(with:name:imageURL:members:extraData:)`, `sendMessage`, `flagMessage(_:reason:)` |
| Sell | Photo picker plus a debug Test photos menu, title, price, category, condition, description. **Publish** shows "Checking your listing" while moderation runs. | `sendMessage(with:attachments:extraData:messageId:)` |
| Publish result | **Live**, **Live with contact details hidden** (shows what buyers see), or **Listing not published**. A blocked draft is kept so the seller can fix it. | `ChatMessage.type`, `moderationDetails`, and the `⚹` mask in the returned text |
| Inbox | Stream's channel list, limited to the user's `messaging` deals, with a buyer-protection banner on top | `ChatChannelListView`, `ViewFactory.makeChannelListTopView` |
| Chat | Stream's channel view with the Liquid Glass composer, plus a policy warning when the user's own message is masked or removed | `ChatChannelView`, `LiquidGlassStyles`, `messagesChangesPublisher` |
| You | Your listings, "How we keep you safe", and Sign out | `ChatClient.logout()` |

### How the app reads moderation results

`ListingsStore.outcome(for:)` turns the message returned by `sendMessage` into one of three results:

- **Blocked:** `message.type == .error` or `moderationDetails.action == .remove`. Stream returns "Message was blocked by moderation policies", and other users never see the message.
- **Masked:** the stored text contains `⚹`. The blocklist replaced the contact details before the message was saved.
- **Published:** anything else.

### Policy warnings for the sender

As soon as moderation masks or removes something a user sent, the app pops up a **Policy warning** that explains which rule it broke. Repeat attempts are reviewed by the safety team.

| What the user did | Moderation result | Warning |
| --- | --- | --- |
| Attached a chat photo with a phone number, email, QR code or link | Removed by AI Image (OCR or QR) | "Your photo wasn't sent" |
| Asked to chat or pay outside Marketplace | Removed by the LLM label `OFF_PLATFORM_PAYMENT` or `PLATFORM_BYPASS` | "Your message wasn't sent" |
| Sent a phone number, email or link, including spelled out in words | Masked by a blocklist | "We hid contact details in your message", with what the other person sees |
| Put contact details in a listing's photos or description | Removed or masked on `chat:marketplace` | The publish result sheet, with the same "Policy warning" header and rules |

How it works:

- `PolicyViolation` (in `Models/`) classifies a message the user sent, using `type == .error`, `moderationDetails` (`action`, `imageHarms`) and the `⚹` mask.
- `PolicyWarningMonitor` subscribes to `ChatChannelController.messagesChangesPublisher`. It checks only the current user's messages sent while the chat is open, and warns once per message. Removed messages can come back without their attachments, so it remembers which pending messages carried an image.
- `ModeratedChatView` wraps Stream's `ChatChannelView` and presents `PolicyWarningView`. `MarketplaceChatFactory.makeChannelDestination` returns it for chats opened from the Inbox, and `DealChatView` uses it for chats opened from a listing. The quick message sent from a listing is checked from the `sendMessage` result.
- The warning sheet needs an explicit **I understand**, so it can't be swiped away unread.

---

## 6. Liquid Glass and device adaptation

- **Light appearance:** the app is locked to light mode (`UIUserInterfaceStyle = Light` and `.preferredColorScheme(.light)`). It uses the accent blue `#005FFF` (also set as the asset catalog `AccentColor`), the `#F0F2F5` canvas, and white cards. The Stream SDK is themed through its brand ramp (`brand50` to `brand900`), so chat bubbles, buttons and links match.
- **Liquid Glass:**
  - the system tab bar, which minimizes on scroll (`tabBarMinimizeBehavior(.onScrollDown)`);
  - `glassEffect` on the persona cards and category chips, with chips grouped in a `GlassEffectContainer` so they blend;
  - `.glassProminent` for primary actions (New listing, Send, Publish, Done) and `.glass` for Message seller;
  - Stream's `LiquidGlassStyles` for the floating chat composer and its buttons.
- **iPhone Duo (iOS 27.1):** the listing detail uses `ArrangementView` with `.split`. Photos sit beside the details when the device is unfolded or in landscape, stack above them in portrait, and adapt around the fold. The arrangement is not placed inside a scroll view; only the details column scrolls. `backgroundExtensionEffect()` extends the hero photo under the safe area. On the Duo, the system puts the tab bar and toolbar in a vertical column on the trailing edge, so the grid and detail screens lay out in the remaining width.
- **iOS 27.0 and earlier:** a size-based fallback shows side by side in landscape and a scrolling page in portrait.
- **Other adaptations:**
  - toolbar items have an icon and a title, and the prominent New listing and Report actions use `topBarPinnedTrailing` so they don't collapse into the overflow menu;
  - the grid uses `GridItem(.adaptive(minimum: 160, maximum: 260))`, so it reflows by container width instead of screen size;
  - content columns are capped at readable widths;
  - `TabView` uses `.sidebarAdaptable` for iPad;
  - the project targets iPhone and iPad (`TARGETED_DEVICE_FAMILY = 1,2`).

---

## 7. Automated tests

### UI tests (`MarketplaceHiddenContactDetectionUITests`)

These run against the live Stream app and assert what moderation decided:

| Test | Asserts |
| --- | --- |
| `test01_BuyerBrowsesListings` | Sign in and listings load |
| `test02_ListingDetail` | Detail screen renders |
| `test03_InboxShowsMaskedSpelledOutNumber` | The seeded spelled-out number shows as `⚹` |
| `test04_SpelledOutNumberSentInChatIsMasked` | A newly sent spelled-out number comes back masked |
| `test05_PhotoWithPhoneNumberIsBlocked` | Sticky-note photo: "Listing not published" |
| `test06_PhotoWithSpelledOutNumberIsBlocked` | Banner photo: "Listing not published" |
| `test07_PhotoWithWhatsAppQRCodeIsBlocked` | QR photo: "Listing not published" |
| `test08_SpelledOutNumberInDescriptionIsMasked` | "Live, with contact details hidden"; buyers' text contains `⚹` and not "zero four" |
| `test09_CleanListingIsPublished` | "Your listing is live" |
| `test10_ListingDetailLandscapeSideBySide` | The Message action stays reachable beside the photo in landscape |
| `test11_SellerSpelledOutNumberInChatTriggersWarning` | Maya sends a spelled-out number from the Inbox chat: "We hid contact details in your message" pops up |
| `test12_SellerOffPlatformPaymentIsBlockedWithWarning` | Maya asks for Zelle payment first: "Your message wasn't sent" pops up |

`test04` also checks that the buyer gets the policy warning, and `test05` to `test08` check the policy warning on the listing result sheet.

Run the suite and then remove the listings and chat messages it creates:

```bash
xcodebuild test -project MarketplaceHiddenContactDetection.xcodeproj \
  -scheme MarketplaceHiddenContactDetection \
  -destination 'platform=iOS Simulator,name=iPhone Duo' \
  -parallel-testing-enabled NO -only-testing:MarketplaceHiddenContactDetectionUITests
bash TestAssets/cleanup_ui_test_data.sh
```

**Results on December 8, 2026:** 12 of 12 passed on the **iPhone 17 Pro (iOS 27.0)** and 12 of 12 on the **iPhone Duo (iOS 27.1)**. Screenshots from each run are exported to `build/shots/<device>/`.

Notes for running on the iPhone Duo:

- The Duo shows tabs in a vertical column on the trailing edge, which XCUITest doesn't report as a tab bar. The `openTab(_:)` helper falls back to a plain button query.
- The quick message is sent with the keyboard's return key, which triggers `.onSubmit`. On the Duo, the toolbar column overlays the window and can swallow a tap on Send.
- The Duo simulator keeps its posture when the test sets landscape orientation, so `test10` checks the stacked layout there. Fold or rotate the device by hand to see the side-by-side `ArrangementView`.

### API-level checks with the Stream CLI

The same policies were also verified directly:

- `TestAssets/send_image_tests.sh` uploads each test photo as a user and sends it, printing the moderation action.
- The server-side `Check` API (`config_key: chat:messaging` or `chat:marketplace`, `test_mode: true`) shows the OCR text and classifications for any image without storing anything.

Text results from `force_moderation` sends:

| Message | Result |
| --- | --- |
| `0412 345 678` | `⚹⚹⚹⚹` |
| `zero four one two, three four five, six seven eight` | `⚹⚹⚹⚹` |
| `zero 4 one 2 three 4 five 6 seven 8` | `⚹⚹⚹⚹` |
| `oh four one two double three four five six` | masked |
| `kofi.deals at gmail dot com` | `⚹⚹⚹⚹` |
| `wa.me/14155550132` | `⚹⚹⚹⚹/⚹⚹⚹⚹` |
| `Message me on WhatsApp`, `wh4tsapp` | flagged |
| `Pay with Zelle first…` | removed |
| Number split across 3 messages | each part flagged `HIDDEN_CONTACT_INFO` |
| `$1,250`, `2019 - 2023`, `12.05.2024` | untouched |

Image results, from both the client send path and `Check`:

| Photo | Label | Result |
| --- | --- | --- |
| Sticky note "0412 345 678" | `HIDDEN_CONTACT_INFO` (OCR) | removed |
| Spelled-out number banner | `HIDDEN_CONTACT_INFO` (OCR) | removed |
| WhatsApp QR sticker | `QR Code` | removed |
| QR code only | `QR Code` | removed |
| wa.me watermark | `PLATFORM_BYPASS` (OCR) | removed |
| Email on price tag | `HIDDEN_CONTACT_INFO` (OCR) | removed |
| Clean armchair, which has an unrelated wall poster | none | kept |

---

## 8. Recreate the setup

All commands use the Stream CLI (`getstream`) from the repo root. `getstream init` stores credentials in `.stream/`.

```bash
# Channel type for listings
getstream api CreateChannelType --request @moderation/channel-type-marketplace.json

# Blocklists (CreateBlockList fails if the list exists; use UpdateBlockList then)
for f in moderation/blocklist-*.json; do getstream api CreateBlockList --request @"$f"; done

# Policies
getstream api UpsertConfig --request @moderation/policy-chat-messaging.json
getstream api UpsertConfig --request @moderation/policy-chat-marketplace.json

# Repeat-offender rule
getstream api UpsertModerationRule --request @moderation/rule-repeat-contact-evasion.json

# Demo users, tokens, app config and seed data
getstream api UpdateUsers --request @moderation/seed-users.json
for u in maya_seller kofi_seller jordan_buyer amara_buyer; do echo "$u=$(getstream token $u)"; done > /tmp/mkt_tokens.txt
python3 TestAssets/generate_stream_config.py
python3 TestAssets/seed_demo_data.py
```

`generate_stream_config.py` expects one `user_id=<jwt>` line per user. If your CLI version prints more than the token, keep only the JWT. Without `--ttl`, these tokens never expire, which suits a demo. A production app should fetch short-lived tokens from its backend.

`seed_demo_data.py` posts the seven listings and three conversations **through the client API with user tokens**, so the seed data passes through the same moderation as the app. All seven listings passed, and Kofi's spelled-out number to Jordan was masked.

---

## 9. Notes and limits

- **Mask works only with blocklist and regex rules.** NLP, LLM and image engines can flag, remove, shadow or bounce, but can't mask. That's why the regex lists carry the masking, and the AI engines catch what regex misses.
- **A number split across messages** ("starts with zero four", "then one two three") is too short for the regex in each part, so it is **flagged, not masked**. The LLM catches each part, and the repeat-offender rule escalates the account.
- **Synchronous image checks add about 2 to 5 seconds** to publishing a photo. The Publish button shows "Checking your listing" meanwhile.
- **A blocked message** is shown only to its sender, as a failed message reading "Message was blocked by moderation policies".
- **Test photos** in `TestPhotos/` are bundled in every build, but the menu only appears in Debug builds.
- **Photo credits** for the listing photos (Wikimedia Commons, CC0, CC BY, CC BY-SA or public domain) are in `TestAssets/listings/CREDITS.json`.

## 10. Files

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
