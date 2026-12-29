/stream-cli /stream-react Build a marketplace platform that integrates Stream Moderation to catch hidden contact information, such as phone numbers in images and spelled-out numbers in in-app messages. On some marketplace platforms, sellers hide phone numbers inside images or write them as ‘zero four one two’ to dodge out moderation filters. Implement Stream Moderation tools and policies to catch seller manipulations like these. Read the Stream Moderation docs to implement the PII and PLATFORM_BYPASS labels, text-in-image detection, QR code detection, and the mask action so spelled-out numbers are caught.

- https://getstream.io/chat/solutions/marketplaces/
- https://getstream.io/moderation/
- https://getstream.io/moderation/docs/node/engines/ai-text/
- https://getstream.io/moderation/docs/node/engines/image-moderation/
- https://getstream.io/moderation/docs/node/integrations/custom-content/

Read about Stream moderation, add your best features, and integrate hidden phone number and spell-out detection use cases into the platform. 

Note: The aims of the app include the following:

- Revenue: once buyers and sellers swap numbers, they can skip the commission on this deal and every repeat deal.
- Fraud: scams usually start by moving the buyer to WhatsApp, SMS, or Telegram, where payments can't be reversed, and the platform can't see the messages.
- Disputes: buyer protection and refunds only work for deals that stay on the platform.
- Trust: users blame the marketplace where they met the scammer.
- Abuse signal: a seller who disguises a number is deliberately evading your filters, which makes the account worth reviewing.
- Privacy: in-app messaging protects users from harassment and unwanted contact.
