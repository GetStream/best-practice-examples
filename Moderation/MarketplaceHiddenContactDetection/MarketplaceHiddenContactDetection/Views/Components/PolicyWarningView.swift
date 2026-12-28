import SwiftUI

/// Pops up right after moderation masks or removes something the user sent in chat.
struct PolicyWarningView: View {
    let violation: PolicyViolation
    let onDismiss: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PolicyWarningHeader(
                    symbol: violation.symbol,
                    tint: violation.isBlocked ? Brand.danger : Brand.warning,
                    title: violation.title,
                    message: violation.message,
                    titleIdentifier: "policyWarning.title"
                )

                if case .contactHidden(let maskedText) = violation.kind {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("What they see")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Brand.textSecondary)
                        Text(maskedText)
                            .font(.callout)
                            .foregroundStyle(Brand.textPrimary)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Brand.canvas, in: .rect(cornerRadius: 12))
                    }
                }

                PolicyRulesCard()
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button(action: onDismiss) {
                Text("I understand")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .accessibilityIdentifier("policyWarning.dismiss")
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 12)
            .background(SheetButtonFade())
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled()
    }
}

/// Icon, "Policy warning" eyebrow, title and explanation shared by the chat and listing warnings.
struct PolicyWarningHeader: View {
    let symbol: String
    let tint: Color
    let title: String
    let message: String
    var titleIdentifier = "policyWarning.title"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(tint)
                .accessibilityHidden(true)

            Label("Policy warning", systemImage: "exclamationmark.shield.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Brand.danger)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Brand.danger.opacity(0.1), in: .capsule)

            Text(title)
                .font(.title2.bold())
                .foregroundStyle(Brand.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(titleIdentifier)

            Text(message)
                .font(.body)
                .foregroundStyle(Brand.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Fades scrolled content out behind a sheet's pinned bottom button.
struct SheetButtonFade: View {
    var body: some View {
        LinearGradient(
            stops: [.init(color: .white.opacity(0), location: 0), .init(color: .white, location: 0.4)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

/// The contact-info rules and what happens on repeat attempts.
struct PolicyRulesCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Marketplace contact policy")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Brand.textPrimary)
            rule("phone.down.fill", "No phone numbers, emails or social handles, including numbers spelled out in words")
            rule("qrcode", "No QR codes or contact details in photos")
            rule("arrow.up.forward.app.fill", "No invitations to chat or pay in other apps")
            Divider()
            Text("Repeated attempts are sent to our safety team and can restrict your account.")
                .font(.footnote)
                .foregroundStyle(Brand.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Brand.canvas, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }

    private func rule(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Brand.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(Brand.danger)
        }
    }
}
