import SwiftUI

struct SignInView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header

                VStack(alignment: .leading, spacing: 12) {
                    Text("Choose a demo account")
                        .font(.headline)
                        .foregroundStyle(Brand.textPrimary)

                    GlassEffectContainer(spacing: 12) {
                        VStack(spacing: 12) {
                            ForEach(StreamConfig.demoUsers) { user in
                                PersonaButton(user: user, isConnecting: session.connectingUserId == user.id) {
                                    Task { await session.signIn(as: user) }
                                }
                                .disabled(session.connectingUserId != nil)
                            }
                        }
                    }
                }

                if let error = session.errorMessage {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(Brand.danger)
                }

                SafetyBanner(
                    symbol: "eye.trianglebadge.exclamationmark",
                    title: "Hidden contact detection is on",
                    message: "Stream Moderation checks every listing, photo and message for phone numbers, spelled-out digits, QR codes and links that move deals off the platform."
                )
            }
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background {
            LinearGradient(
                colors: [Brand.blueTint, Brand.canvas, .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "storefront.fill")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(Brand.blue, in: .rect(cornerRadius: 18))
                .accessibilityHidden(true)
            Text("Marketplace")
                .font(.largeTitle.bold())
                .foregroundStyle(Brand.textPrimary)
            Text("Buy and sell locally. Every deal stays protected in the app.")
                .font(.body)
                .foregroundStyle(Brand.textSecondary)
        }
        .padding(.top, 24)
    }
}

private struct PersonaButton: View {
    let user: DemoUser
    let isConnecting: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                AvatarView(url: user.imageURL, name: user.name, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(user.name)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Brand.textPrimary)
                    Text(user.location)
                        .font(.subheadline)
                        .foregroundStyle(Brand.textSecondary)
                }
                Spacer(minLength: 8)
                if isConnecting {
                    ProgressView()
                } else {
                    Text(user.role.label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(user.role == .seller ? Brand.blue : Brand.success)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background((user.role == .seller ? Brand.blue : Brand.success).opacity(0.12), in: .capsule)
                }
            }
            .padding(14)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.tint(.white.opacity(0.6)).interactive(), in: .rect(cornerRadius: 20))
        .accessibilityLabel("Sign in as \(user.name), \(user.role.label), \(user.location)")
        .accessibilityIdentifier("persona.\(user.id)")
    }
}
