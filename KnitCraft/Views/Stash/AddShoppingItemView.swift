import SwiftUI

struct AddShoppingItemView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var brand = ""
    @State private var category: ProductCategory = .yarn
    @State private var colorwayName = ""
    @State private var quantity = 1
    @State private var unitPriceText = "14.00"
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Item Name", text: $name)
                    TextField("Brand (optional)", text: $brand)
                    Picker("Category", selection: $category) {
                        ForEach(ProductCategory.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    if category == .yarn {
                        TextField("Colorway (optional)", text: $colorwayName)
                    }
                }

                Section("Quantity & Price") {
                    Stepper("Quantity: \(quantity)", value: $quantity, in: 1...30)
                    TextField("Estimated Unit Price (USD)", text: $unitPriceText)
                        .keyboardType(.decimalPad)
                    TextField("Notes (e.g., match dye lot)", text: $notes)
                }
            }
            .navigationTitle("Add Shopping Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let item = ShoppingItem(
                            name: name.trimmingCharacters(in: .whitespaces),
                            brand: brand.trimmingCharacters(in: .whitespaces),
                            category: category,
                            colorwayName: colorwayName.trimmingCharacters(in: .whitespaces).isEmpty ? nil : colorwayName.trimmingCharacters(in: .whitespaces),
                            colorwayHex: category == .yarn ? "B85D43" : nil,
                            quantity: quantity,
                            estimatedUnitPrice: max(0, Double(unitPriceText) ?? 0),
                            notes: notes,
                            yarnWeight: category == .yarn ? .worsted : nil,
                            yardsPerSkein: category == .yarn ? 200 : nil
                        )
                        store.addCustomShoppingItem(item)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
