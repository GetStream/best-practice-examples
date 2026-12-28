import PhotosUI
import SwiftUI

struct SellView: View {
    let user: DemoUser
    let onPublished: () -> Void

    @Environment(ListingsStore.self) private var store
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var photos: [UIImage] = []
    @State private var title = ""
    @State private var priceText = ""
    @State private var category: ListingCategory = .electronics
    @State private var condition: ListingCondition = .good
    @State private var details = ""
    @State private var isPublishing = false
    @State private var outcome: PublishOutcome?
    @State private var errorMessage: String?

    private var price: Double? { Double(priceText.replacingOccurrences(of: ",", with: "")) }
    private var canPublish: Bool {
        !photos.isEmpty && !title.trimmingCharacters(in: .whitespaces).isEmpty && price != nil && !isPublishing
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    photoStrip
                } header: {
                    Text("Photos")
                } footer: {
                    Text("Photos are scanned for phone numbers, emails, QR codes and links to other apps.")
                }

                Section("About the item") {
                    TextField("Title", text: $title)
                        .textInputAutocapitalization(.sentences)
                        .accessibilityIdentifier("sell.title")
                    TextField("Price", text: $priceText, prompt: Text("Price in USD"))
                        .keyboardType(.decimalPad)
                        .accessibilityIdentifier("sell.price")
                    Picker("Category", selection: $category) {
                        ForEach(ListingCategory.allCases) { Label($0.rawValue, systemImage: $0.symbol).tag($0) }
                    }
                    Picker("Condition", selection: $condition) {
                        ForEach(ListingCondition.allCases) { Text($0.rawValue).tag($0) }
                    }
                }

                Section {
                    TextField("Describe your item", text: $details, axis: .vertical)
                        .lineLimit(4...10)
                        .accessibilityIdentifier("sell.description")
                } header: {
                    Text("Description")
                } footer: {
                    Text("Buyers contact you with the Message button, so leave out phone numbers, emails and social handles.")
                }

                Section("Location") {
                    Label(user.location, systemImage: "mappin.and.ellipse")
                        .foregroundStyle(Brand.textSecondary)
                }

                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Brand.danger)
                    }
                }
            }
            .navigationTitle("New listing")
            .safeAreaInset(edge: .bottom) {
                Button(action: publish) {
                    HStack(spacing: 8) {
                        if isPublishing { ProgressView().tint(.white) }
                        Text(isPublishing ? "Checking your listing" : "Publish")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .disabled(!canPublish)
                .accessibilityIdentifier("sell.publish")
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
            }
            .onChange(of: pickerItems) { _, items in
                Task { await loadPhotos(items) }
            }
            .sheet(item: Binding(get: { outcome.map(OutcomeBox.init) }, set: { outcome = $0?.outcome })) { box in
                PublishResultView(outcome: box.outcome) { shouldReset in
                    outcome = nil
                    if shouldReset {
                        reset()
                        onPublished()
                    }
                }
            }
        }
    }

    private var photoStrip: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                PhotosPicker(selection: $pickerItems, maxSelectionCount: 4, matching: .images) {
                    VStack(spacing: 6) {
                        Image(systemName: "photo.badge.plus")
                            .font(.title2)
                        Text(photos.isEmpty ? "Add photos" : "Edit")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(Brand.blue)
                    .frame(width: 96, height: 96)
                    .background(Brand.blueTint, in: .rect(cornerRadius: 14))
                }
                .accessibilityLabel(photos.isEmpty ? "Add photos" : "Change photos")

                #if DEBUG
                Menu {
                    ForEach(TestPhoto.allCases) { photo in
                        Button(photo.title) {
                            if let image = photo.image { photos = [image] }
                        }
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: "testtube.2")
                            .font(.title2)
                        Text("Test photos")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(Brand.textSecondary)
                    .frame(width: 96, height: 96)
                    .background(Brand.canvas, in: .rect(cornerRadius: 14))
                }
                .accessibilityIdentifier("sell.testPhotos")
                #endif

                ForEach(photos.indices, id: \.self) { index in
                    Image(uiImage: photos[index])
                        .resizable()
                        .scaledToFill()
                        .frame(width: 96, height: 96)
                        .clipShape(.rect(cornerRadius: 14))
                        .accessibilityLabel("Photo \(index + 1)")
                }
            }
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
    }

    private func loadPhotos(_ items: [PhotosPickerItem]) async {
        var loaded: [UIImage] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                loaded.append(image)
            }
        }
        photos = loaded
    }

    private func publish() {
        guard let price, canPublish else { return }
        isPublishing = true
        errorMessage = nil
        Task {
            defer { isPublishing = false }
            do {
                outcome = try await store.publish(
                    title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                    description: details.trimmingCharacters(in: .whitespacesAndNewlines),
                    price: price,
                    category: category,
                    condition: condition,
                    location: user.location,
                    photos: photos
                )
            } catch {
                errorMessage = "Couldn't publish. \(error.localizedDescription)"
            }
        }
    }

    private func reset() {
        pickerItems = []
        photos = []
        title = ""
        priceText = ""
        details = ""
        category = .electronics
        condition = .good
    }
}

private struct OutcomeBox: Identifiable {
    let outcome: PublishOutcome
    var id: String {
        switch outcome {
        case .published(let listing), .publishedMasked(let listing, _): listing.id
        case .blocked(let reasons): "blocked-\(reasons.joined())"
        }
    }
}
