import SwiftUI

struct CatalogView: View {
    @Environment(KnitCraftStore.self) private var store
    @State private var searchText = ""
    @State private var selectedCategory: ProductCategory?
    @State private var selectedWeight: YarnWeight?
    @State private var sortOption: CatalogSortOption = .featured
    @State private var showingAddProduct = false

    enum CatalogSortOption: String, CaseIterable, Identifiable {
        case featured
        case priceLowToHigh
        case priceHighToLow
        case name

        var id: String { rawValue }

        var label: String {
            switch self {
            case .featured: return "Featured"
            case .priceLowToHigh: return "Price: Low to High"
            case .priceHighToLow: return "Price: High to Low"
            case .name: return "Name (A–Z)"
            }
        }
    }

    private var filteredProducts: [CatalogProduct] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        var results = store.catalog.filter { product in
            let matchesCategory = selectedCategory == nil || product.category == selectedCategory
            let matchesWeight = selectedWeight == nil || product.yarnWeight == selectedWeight
            let matchesSearch = trimmed.isEmpty ||
                product.name.localizedCaseInsensitiveContains(trimmed) ||
                product.brand.localizedCaseInsensitiveContains(trimmed) ||
                product.summary.localizedCaseInsensitiveContains(trimmed) ||
                (product.fiberContent?.localizedCaseInsensitiveContains(trimmed) ?? false)
            return matchesCategory && matchesWeight && matchesSearch
        }

        switch sortOption {
        case .featured:
            break
        case .priceLowToHigh:
            results.sort { $0.priceUSD < $1.priceUSD }
        case .priceHighToLow:
            results.sort { $0.priceUSD > $1.priceUSD }
        case .name:
            results.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
        return results
    }

    private var shouldShowWeightFilter: Bool {
        selectedCategory == nil || selectedCategory == .yarn
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    categoryFilterRow
                    if shouldShowWeightFilter {
                        yarnWeightFilterRow
                    }

                    HStack {
                        Text("\(filteredProducts.count) item\(filteredProducts.count == 1 ? "" : "s")")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Menu {
                            Picker("Sort By", selection: $sortOption) {
                                ForEach(CatalogSortOption.allCases) { option in
                                    Text(option.label).tag(option)
                                }
                            }
                        } label: {
                            Label(sortOption.label, systemImage: "arrow.up.arrow.down")
                                .font(.caption.weight(.semibold))
                        }
                    }

                    if filteredProducts.isEmpty {
                        ContentUnavailableView(
                            "No Products Found",
                            systemImage: "magnifyingglass",
                            description: Text("Adjust your filters or add a custom yarn or tool with the + button.")
                        )
                        .padding(.top, 32)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filteredProducts) { product in
                                NavigationLink {
                                    ProductDetailView(productID: product.id)
                                } label: {
                                    CatalogProductCard(product: product)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .background(KnitTheme.pageBackground)
            .navigationTitle("Catalog")
            .searchable(text: $searchText, prompt: "Search yarn, fiber, brand, needles")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddProduct = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Add Custom Product")
                }
            }
            .sheet(isPresented: $showingAddProduct) {
                AddCatalogProductView()
            }
        }
    }

    private var categoryFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChipButton(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(ProductCategory.allCases) { category in
                    FilterChipButton(
                        title: category.shortLabel,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = selectedCategory == category ? nil : category
                        if selectedCategory != nil && selectedCategory != .yarn {
                            selectedWeight = nil
                        }
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var yarnWeightFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                FilterChipButton(title: "Any Weight", isSelected: selectedWeight == nil) {
                    selectedWeight = nil
                }
                ForEach([YarnWeight.lace, .fingering, .sport, .dk, .worsted, .bulky, .superBulky]) { weight in
                    Button {
                        selectedWeight = selectedWeight == weight ? nil : weight
                    } label: {
                        Text(weight.badgeLabel)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(selectedWeight == weight ? KnitTheme.sage : KnitTheme.cardBackground, in: Capsule())
                            .foregroundStyle(selectedWeight == weight ? Color.white : Color.secondary)
                            .overlay(
                                Capsule().stroke(selectedWeight == weight ? Color.clear : KnitTheme.subtleBorder, lineWidth: 0.75)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct CatalogProductCard: View {
    let product: CatalogProduct

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(hex: product.primaryColorHex).opacity(0.14))
                    .frame(height: 92)

                if product.category == .yarn && !product.colorways.isEmpty {
                    HStack(spacing: -8) {
                        ForEach(product.colorways.prefix(4)) { swatch in
                            YarnSwatchBadge(hex: swatch.hex, size: 32)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: 92)
                } else {
                    Image(systemName: product.category.systemImage)
                        .font(.system(size: 32, weight: .medium))
                        .foregroundStyle(Color(hex: product.primaryColorHex))
                        .frame(maxWidth: .infinity, maxHeight: 92)
                }

                Text(product.specBadgeText)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(KnitTheme.cardBackground.opacity(0.92), in: Capsule())
                    .foregroundStyle(.primary)
                    .padding(6)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(product.brand.uppercased())
                    .font(.caption2.weight(.semibold))
                    .tracking(0.5)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(product.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 4)

                HStack {
                    Text(product.formattedPrice)
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundStyle(KnitTheme.accent)
                    Spacer()
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(KnitTheme.ochre)
                        Text(String(format: "%.1f", product.rating))
                            .font(.caption2.weight(.medium).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .knitCard(padding: 10, cornerRadius: 16)
    }
}
