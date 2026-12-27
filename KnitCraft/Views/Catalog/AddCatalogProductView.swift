import SwiftUI

struct AddCatalogProductView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var brand = ""
    @State private var category: ProductCategory = .yarn
    @State private var priceText = "12.00"
    @State private var summary = ""
    @State private var yarnWeight: YarnWeight = .worsted
    @State private var fiberContent = "100% Merino Wool"
    @State private var yardageText = "218"
    @State private var gramsText = "100"
    @State private var colorwayName = "Terracotta"
    @State private var selectedSwatchHex = "B85D43"
    @State private var material = "Bamboo"
    @State private var sizeSpec = "US 8 / 5.0 mm"

    private let swatchPresets: [(String, String)] = [
        ("Terracotta", "B85D43"),
        ("Sage", "5E7A66"),
        ("Honey", "C78D3B"),
        ("Plum", "7A546E"),
        ("Slate", "4E6070"),
        ("Oatmeal", "D5C4AE"),
        ("Indigo", "3D5473"),
        ("Forest", "486653")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Product Basics") {
                    TextField("Product Name", text: $name)
                    TextField("Brand / Maker", text: $brand)
                    Picker("Category", selection: $category) {
                        ForEach(ProductCategory.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    TextField("Price (USD)", text: $priceText)
                        .keyboardType(.decimalPad)
                    TextField("Short Description", text: $summary)
                }

                if category == .yarn {
                    Section("Yarn Specifications") {
                        Picker("Weight", selection: $yarnWeight) {
                            ForEach(YarnWeight.allCases) { weight in
                                Text(weight.badgeLabel).tag(weight)
                            }
                        }
                        TextField("Fiber Content", text: $fiberContent)
                        TextField("Yards per Skein", text: $yardageText)
                            .keyboardType(.numberPad)
                        TextField("Grams per Skein", text: $gramsText)
                            .keyboardType(.numberPad)
                        TextField("Colorway Name", text: $colorwayName)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(swatchPresets, id: \.1) { preset in
                                    Button {
                                        selectedSwatchHex = preset.1
                                        if colorwayName.isEmpty || swatchPresets.map(\.0).contains(colorwayName) {
                                            colorwayName = preset.0
                                        }
                                    } label: {
                                        YarnSwatchBadge(hex: preset.1, size: 34, isSelected: selectedSwatchHex == preset.1)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                } else {
                    Section("Tool / Kit Details") {
                        TextField("Material", text: $material)
                        TextField("Size / Spec", text: $sizeSpec)
                    }
                }
            }
            .navigationTitle("Add Catalog Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        saveProduct()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func saveProduct() {
        let price = Double(priceText) ?? 0
        let yds = Int(yardageText) ?? 200
        let grams = Int(gramsText) ?? 100
        let cleanSummary = summary.trimmingCharacters(in: .whitespaces)
        let product = CatalogProduct(
            name: name.trimmingCharacters(in: .whitespaces),
            brand: brand.trimmingCharacters(in: .whitespaces).isEmpty ? "Custom Brand" : brand.trimmingCharacters(in: .whitespaces),
            category: category,
            priceUSD: max(0, price),
            rating: 5.0,
            summary: cleanSummary.isEmpty ? "Custom item added to your KnitCraft catalog." : cleanSummary,
            details: cleanSummary.isEmpty ? "User-added catalog entry." : cleanSummary,
            isCustom: true,
            yarnWeight: category == .yarn ? yarnWeight : nil,
            fiberContent: category == .yarn ? fiberContent : nil,
            yardagePerSkein: category == .yarn ? yds : nil,
            metersPerSkein: category == .yarn ? Int((Double(yds) * KnittingCalculators.yardsToMetersFactor).rounded()) : nil,
            gramsPerSkein: category == .yarn ? grams : nil,
            recommendedNeedleUS: category == .yarn ? yarnWeight.needleRangeUS : nil,
            recommendedNeedleMM: category == .yarn ? yarnWeight.needleRangeMM : nil,
            colorways: category == .yarn ? [YarnColorway(name: colorwayName.isEmpty ? "Custom" : colorwayName, hex: selectedSwatchHex)] : [],
            material: category == .yarn ? nil : material,
            sizeSpec: category == .yarn ? nil : sizeSpec
        )
        store.addCatalogProduct(product)
    }
}
