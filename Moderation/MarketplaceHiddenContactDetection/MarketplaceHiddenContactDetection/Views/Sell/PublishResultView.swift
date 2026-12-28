import SwiftUI

struct PublishResultView: View {
    let outcome: PublishOutcome
    /// Called with `true` when the listing went live and the form should reset.
    let onClose: (Bool) -> Void
    @State private var detent: PresentationDetent

    init(outcome: PublishOutcome, onClose: @escaping (Bool) -> Void) {
        self.outcome = outcome
        self.onClose = onClose
        if case .published = outcome {
            _detent = State(initialValue: .medium)
        } else {
            _detent = State(initialValue: .large)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if case .published = outcome {
                    Image(systemName: symbol)
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(tint)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(title)
                            .font(.title2.bold())
                            .foregroundStyle(Brand.textPrimary)
                            .accessibilityIdentifier("publish.result.title")
                        Text(message)
                            .font(.body)
                            .foregroundStyle(Brand.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    PolicyWarningHeader(
                        symbol: symbol,
                        tint: tint,
                        title: title,
                        message: message,
                        titleIdentifier: "publish.result.title"
                    )
                }

                switch outcome {
                case .publishedMasked(_, let maskedText):
                    VStack(alignment: .leading, spacing: 6) {
                        Text("What buyers see")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Brand.textSecondary)
                        Text(maskedText)
                            .font(.callout)
                            .foregroundStyle(Brand.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Brand.canvas, in: .rect(cornerRadius: 12))
                            .accessibilityIdentifier("publish.result.maskedText")
                    }
                case .blocked(let reasons) where !reasons.isEmpty:
                    Text("Detected: \(reasons.joined(separator: ", "))")
                        .font(.footnote.monospaced())
                        .foregroundStyle(Brand.textSecondary)
                default:
                    EmptyView()
                }

                if !isClean {
                    PolicyRulesCard()
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button(action: { onClose(isLive) }) {
                Text(isLive ? "Done" : "Edit listing")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .accessibilityIdentifier("publish.result.close")
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 12)
            .background(SheetButtonFade())
        }
        .presentationDetents([.medium, .large], selection: $detent)
    }

    private var isClean: Bool {
        if case .published = outcome { return true }
        return false
    }

    private var isLive: Bool {
        if case .blocked = outcome { return false }
        return true
    }

    private var symbol: String {
        switch outcome {
        case .published: "checkmark.seal.fill"
        case .publishedMasked: "eye.slash.circle.fill"
        case .blocked: "hand.raised.fill"
        }
    }

    private var tint: Color {
        switch outcome {
        case .published: Brand.success
        case .publishedMasked: Brand.warning
        case .blocked: Brand.danger
        }
    }

    private var title: String {
        switch outcome {
        case .published: "Your listing is live"
        case .publishedMasked: "Live, with contact details hidden"
        case .blocked: "Listing not published"
        }
    }

    private var message: String {
        switch outcome {
        case .published:
            "Buyers nearby can now find it and message you in the app."
        case .publishedMasked:
            "Your text included contact details, which goes against Marketplace policies, so we hid them. Buyers reach you with the Message button, which keeps the deal covered by Purchase Protection."
        case .blocked:
            "A photo or the description contains contact details, such as a phone number, an email, a QR code or a link to another app. This goes against Marketplace policies. Remove them and try again."
        }
    }
}
