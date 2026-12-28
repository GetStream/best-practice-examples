import SwiftUI

struct MarketplaceView: View {
    let onSell: () -> Void

    @Environment(ListingsStore.self) private var store
    @State private var searchText = ""
    @State private var category: ListingCategory?

    private let columns = [GridItem(.adaptive(minimum: 160, maximum: 260), spacing: 12, alignment: .top)]

    private var filtered: [Listing] {
        store.listings.filter { listing in
            (category == nil || listing.category == category?.rawValue)
                && (searchText.isEmpty || listing.title.localizedStandardContains(searchText)
                    || listing.details.localizedStandardContains(searchText))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    CategoryChips(selection: $category)

                    HStack(alignment: .firstTextBaseline) {
                        Text(category?.rawValue ?? "Today's picks")
                            .font(.title3.bold())
                            .foregroundStyle(Brand.textPrimary)
                        Spacer()
                        Label("San Francisco · 40 mi", systemImage: "location.fill")
                            .font(.subheadline)
                            .foregroundStyle(Brand.blue)
                            .labelStyle(.titleAndIcon)
                    }
                    .padding(.horizontal, 16)

                    content
                }
                .padding(.vertical, 8)
            }
            .background(Brand.canvas)
            .navigationTitle("Marketplace")
            .toolbarTitleDisplayMode(.inlineLarge)
            .searchable(text: $searchText, prompt: "Search Marketplace")
            .toolbar {
                ToolbarItem(placement: .topBarPinnedTrailing) {
                    Button(action: onSell) {
                        Label("New listing", systemImage: "plus")
                    }
                    .buttonStyle(.glassProminent)
                }
            }
            .navigationDestination(for: Listing.self) { listing in
                ListingDetailView(listing: listing)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if store.isLoading && store.listings.isEmpty {
            ProgressView("Loading listings")
                .frame(maxWidth: .infinity, minHeight: 240)
        } else if let error = store.loadError, store.listings.isEmpty {
            ContentUnavailableView("Couldn't load listings", systemImage: "wifi.exclamationmark", description: Text(error))
        } else if filtered.isEmpty {
            ContentUnavailableView(
                searchText.isEmpty ? "No listings yet" : "No results",
                systemImage: "magnifyingglass",
                description: Text(searchText.isEmpty ? "Be the first to sell something nearby." : "Try a different search.")
            )
        } else {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(filtered) { listing in
                    NavigationLink(value: listing) {
                        ListingCard(listing: listing)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("listing.\(listing.id)")
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

private struct CategoryChips: View {
    @Binding var selection: ListingCategory?

    var body: some View {
        ScrollView(.horizontal) {
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    chip(title: "All", symbol: "square.grid.2x2", isSelected: selection == nil) {
                        selection = nil
                    }
                    ForEach(ListingCategory.allCases) { category in
                        chip(title: category.rawValue, symbol: category.symbol, isSelected: selection == category) {
                            selection = selection == category ? nil : category
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
        }
        .scrollIndicators(.hidden)
    }

    private func chip(title: String, symbol: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .white : Brand.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
        }
        .buttonStyle(.plain)
        .glassEffect(
            isSelected ? .regular.tint(Brand.blue).interactive() : .regular.interactive(),
            in: .capsule
        )
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
