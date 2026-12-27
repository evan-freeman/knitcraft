import SwiftUI

struct AddNeedleView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var type: NeedleType = .circular
    @State private var selectedEntry: NeedleSizeEntry = KnittingCalculators.closestNeedle(forMM: 5.0)
    @State private var cableLengthText = "24"
    @State private var material = "Bamboo"
    @State private var brand = ""
    @State private var inUseProjectTitle = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Needle / Hook") {
                    Picker("Type", selection: $type) {
                        ForEach(NeedleType.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    Picker("Size", selection: $selectedEntry) {
                        ForEach(KnittingCalculators.needleConversionTable) { entry in
                            Text("\(entry.us) (\(entry.formattedMM))").tag(entry)
                        }
                    }
                    if type == .circular || type == .interchangeable {
                        TextField("Cable Length (inches)", text: $cableLengthText)
                            .keyboardType(.numberPad)
                    }
                    TextField("Material (e.g., Bamboo, Steel)", text: $material)
                    TextField("Brand (optional)", text: $brand)
                }

                Section("Status & Notes") {
                    TextField("Currently In Use For (optional)", text: $inUseProjectTitle)
                    TextField("Notes", text: $notes)
                }
            }
            .navigationTitle("Add Needle or Hook")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let cable = (type == .circular || type == .interchangeable) ? Int(cableLengthText) : nil
                        let needle = NeedleItem(
                            type: type,
                            sizeUS: selectedEntry.us,
                            sizeMM: selectedEntry.mm,
                            cableLengthInches: cable,
                            material: material.isEmpty ? "Standard" : material,
                            brand: brand,
                            inUseProjectTitle: inUseProjectTitle.isEmpty ? nil : inUseProjectTitle,
                            notes: notes
                        )
                        store.addNeedle(needle)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
