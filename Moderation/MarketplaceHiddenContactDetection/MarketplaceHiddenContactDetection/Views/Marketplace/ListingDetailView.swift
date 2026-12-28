import StreamChat
import StreamChatSwiftUI
import SwiftUI

struct ListingDetailView: View {
    let listing: Listing

    @Environment(ListingsStore.self) private var store
    @Injected(\.chatClient) private var chatClient
    @State private var quickMessage = "Hi, is this still available?"
    @State private var openChat: DealChatRoute?
    @State private var reportConfirmation: String?

    private var isOwnListing: Bool { chatClient.currentUserId == listing.sellerId }

    var body: some View {
        arrangedContent
            .background(Brand.canvas)
            .navigationTitle(listing.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarPinnedTrailing) {
                    Menu {
                        Button {
                            Task { await report("Hidden contact details in listing") }
                        } label: {
                            Label("Report hidden contact info", systemImage: "phone.badge.waveform")
                        }
                        Button {
                            Task { await report("Suspected scam listing") }
                        } label: {
                            Label("Report scam", systemImage: "exclamationmark.shield")
                        }
                    } label: {
                        Label("Report", systemImage: "flag")
                    }
                    .disabled(isOwnListing)
                }
            }
            .navigationDestination(item: $openChat) { route in
                DealChatView(listing: listing, firstMessage: route.firstMessage)
            }
            .alert("Report", isPresented: Binding(
                get: { reportConfirmation != nil },
                set: { if !$0 { reportConfirmation = nil } }
            )) {
                Button("OK") {}
            } message: {
                Text(reportConfirmation ?? "")
            }
    }

    @ViewBuilder
    private var arrangedContent: some View {
        if #available(iOS 27.1, *) {
            // Photos and details sit side by side when unfolded or in landscape, and stack in portrait.
            ArrangementView {
                gallery
            } secondary: {
                ScrollView { details }
            }
            .arrangementViewStyle(.split)
        } else {
            GeometryReader { proxy in
                if proxy.size.width > proxy.size.height {
                    HStack(spacing: 0) {
                        gallery.frame(width: proxy.size.width * 0.5)
                        ScrollView { details }
                    }
                } else {
                    ScrollView {
                        gallery.frame(height: min(proxy.size.width, proxy.size.height * 0.55))
                        details
                    }
                }
            }
        }
    }

    private var gallery: some View {
        TabView {
            if listing.imageURLs.isEmpty {
                RemoteImage(url: nil)
            }
            ForEach(listing.imageURLs, id: \.self) { url in
                RemoteImage(url: url, contentMode: .fill)
                    .backgroundExtensionEffect()
                    .clipped()
            }
        }
        .tabViewStyle(.page(indexDisplayMode: listing.imageURLs.count > 1 ? .automatic : .never))
        .background(Color.black.opacity(0.04))
        .accessibilityLabel("Photos of \(listing.title)")
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(listing.title)
                    .font(.title2.bold())
                    .foregroundStyle(Brand.textPrimary)
                Text(listing.formattedPrice)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Brand.textPrimary)
                Text("Listed \(listing.createdAt, format: .relative(presentation: .named)) in \(listing.location)")
                    .font(.subheadline)
                    .foregroundStyle(Brand.textSecondary)
            }

            if isOwnListing {
                SafetyBanner(
                    symbol: "person.crop.circle.badge.checkmark",
                    title: "This is your listing",
                    message: "Buyers message you from here. Their messages show up in your Inbox."
                )
            } else {
                messageSellerCard
            }

            if listing.hasMaskedText {
                SafetyBanner(
                    symbol: "eye.slash.fill",
                    title: "Contact details hidden",
                    message: "This listing contained contact details, which Marketplace hid. Message the seller here to stay covered by Purchase Protection.",
                    tint: Brand.warning
                )
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Details")
                    .font(.headline)
                    .foregroundStyle(Brand.textPrimary)
                detailRow("Condition", listing.condition)
                detailRow("Category", listing.category)
                if !listing.details.isEmpty {
                    Text(listing.details)
                        .font(.body)
                        .foregroundStyle(Brand.textPrimary)
                        .padding(.top, 4)
                }
            }

            Divider()

            HStack(spacing: 12) {
                AvatarView(url: listing.sellerImageURL, name: listing.sellerName, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Seller information")
                        .font(.caption)
                        .foregroundStyle(Brand.textSecondary)
                    Text(listing.sellerName)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Brand.textPrimary)
                }
            }

            SafetyBanner(
                symbol: "checkmark.shield.fill",
                title: "Purchase Protection",
                message: "Pay and chat in Marketplace. Deals moved to WhatsApp, text messages or bank transfers aren't covered."
            )
        }
        .padding(20)
        .frame(maxWidth: 640, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var messageSellerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Send seller a message", systemImage: "message.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Brand.textPrimary)
            HStack(spacing: 10) {
                TextField("Message", text: $quickMessage)
                    .accessibilityIdentifier("listing.quickMessage")
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(Brand.canvas, in: .capsule)
                    .submitLabel(.send)
                    .onSubmit(sendQuickMessage)
                Button("Send", action: sendQuickMessage)
                    .buttonStyle(.glassProminent)
                    .accessibilityIdentifier("listing.quickSend")
                    .disabled(quickMessage.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Button {
                openChat = DealChatRoute(firstMessage: nil)
            } label: {
                Label("Message seller", systemImage: "bubble.left.and.bubble.right.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
        }
        .padding(16)
        .background(Brand.card, in: .rect(cornerRadius: 18))
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(Brand.textSecondary)
            Spacer()
            Text(value)
                .foregroundStyle(Brand.textPrimary)
        }
        .font(.subheadline)
    }

    private func sendQuickMessage() {
        let text = quickMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        openChat = DealChatRoute(firstMessage: text)
    }

    private func report(_ reason: String) async {
        do {
            try await store.report(listing, reason: reason)
            reportConfirmation = "Our team will review this listing in the moderation queue."
        } catch {
            reportConfirmation = "We couldn't send your report. \(error.localizedDescription)"
        }
    }
}

struct DealChatRoute: Hashable, Identifiable {
    let id = UUID()
    let firstMessage: String?
}
