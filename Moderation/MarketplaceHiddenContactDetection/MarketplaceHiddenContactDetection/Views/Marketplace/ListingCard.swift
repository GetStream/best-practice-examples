import SwiftUI

struct ListingCard: View {
    let listing: Listing

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay { RemoteImage(url: listing.imageURLs.first) }
                .clipShape(.rect(cornerRadius: 12))
                .overlay(alignment: .topLeading) {
                    if listing.hasMaskedText {
                        Label("Contact hidden", systemImage: "eye.slash.fill")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .glassEffect(.regular, in: .capsule)
                            .padding(8)
                    }
                }

            Text(listing.formattedPrice)
                .font(.headline)
                .foregroundStyle(Brand.textPrimary)
            Text(listing.title)
                .font(.subheadline)
                .foregroundStyle(Brand.textPrimary)
                .lineLimit(2, reservesSpace: true)
            Text(listing.location)
                .font(.caption)
                .foregroundStyle(Brand.textSecondary)
                .lineLimit(1)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the listing")
    }
}
