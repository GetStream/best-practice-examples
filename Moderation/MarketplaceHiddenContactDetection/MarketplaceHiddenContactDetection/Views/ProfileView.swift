import SwiftUI

struct ProfileView: View {
    let user: DemoUser

    @Environment(AppSession.self) private var session
    @Environment(ListingsStore.self) private var store
    @State private var isSigningOut = false

    private var myListings: [Listing] { store.listings.filter { $0.sellerId == user.id } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        AvatarView(url: user.imageURL, name: user.name, size: 60)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(user.name)
                                .font(.title3.bold())
                            Text("\(user.role.label) · \(user.location)")
                                .font(.subheadline)
                                .foregroundStyle(Brand.textSecondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("Your listings") {
                    if myListings.isEmpty {
                        Text("Nothing listed yet. Tap Sell to create a listing.")
                            .foregroundStyle(Brand.textSecondary)
                    }
                    ForEach(myListings) { listing in
                        NavigationLink(value: listing) {
                            HStack(spacing: 12) {
                                RemoteImage(url: listing.imageURLs.first)
                                    .frame(width: 52, height: 52)
                                    .clipShape(.rect(cornerRadius: 10))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(listing.title).lineLimit(1)
                                    Text(listing.formattedPrice)
                                        .font(.subheadline)
                                        .foregroundStyle(Brand.textSecondary)
                                }
                            }
                        }
                    }
                }

                Section {
                    protection("Phone numbers and emails", "Digits, spelled-out numbers like \"zero four one two\" and \"name at gmail dot com\" are masked in messages and listings.", "textformat.123")
                    protection("Photos", "Text in photos is read and checked. Photos with phone numbers, emails, QR codes or app links are blocked.", "photo.badge.exclamationmark")
                    protection("Off-platform requests", "Invitations to WhatsApp, Telegram or text, and requests to pay by Zelle or wire, are flagged for review.", "arrow.up.forward.app")
                    protection("Repeat attempts", "Accounts that keep trying to share contact details are sent to our safety team.", "person.badge.shield.checkmark")
                } header: {
                    Text("How we keep you safe")
                }

                Section {
                    Button(role: .destructive) {
                        isSigningOut = true
                        Task { await session.signOut() }
                    } label: {
                        HStack {
                            Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                            if isSigningOut {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isSigningOut)
                }
            }
            .navigationTitle("You")
            .navigationDestination(for: Listing.self) { ListingDetailView(listing: $0) }
        }
    }

    private func protection(_ title: String, _ detail: String, _ symbol: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Brand.textSecondary)
            }
        } icon: {
            Image(systemName: symbol).foregroundStyle(Brand.blue)
        }
        .padding(.vertical, 2)
    }
}
