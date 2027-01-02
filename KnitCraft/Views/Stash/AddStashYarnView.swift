import SwiftUI

struct AddStashYarnView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPresetID: UUID?
    @State private var name = ""
    @State private var brand = ""
    @State private var weight: YarnWeight = .worsted
    @State private var fiber = "100% Merino Wool"
    @State private var colorwayName = "Terracotta"
    @State private var colorwayHex = "B85D43"
    @State private var dyeLot = ""
    @State private var skeins = 2.0
    @State private var yardsPerSkeinText = "218"
    @State private var gramsPerSkeinText = "100"
    @State private var storageLocation = "Main Basket"
    @State private var notes = ""

    private let palette = [
        ("Terracotta", "B85D43"),
        ("Oatmeal", "D5C4AE"),
        ("Forest", "486653"),
        ("Slate", "445463"),
        ("Honey", "C9923E"),
        ("Plum", "845F74"),
        ("Sea Glass", "78A6A3")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Quick-Fill Preset") {
                    Menu {
                        ForEach(store.yarnPresets) { preset in
                            Button("\(preset.name) (\(preset.yarnWeight.badgeLabel))") {
                                selectedPresetID = preset.id
                                name = preset.name
                                brand = preset.brand
                                weight = preset.yarnWeight
                                fiber = preset.fiberContent
                                yardsPerSkeinText = "\(preset.yardagePerSkein)"
                                gramsPerSkeinText = "\(preset.gramsPerSkein)"
                                if let cw = preset.colorways.first {
                                    colorwayName = cw.name
                                    colorwayHex = cw.hex
                                    dyeLot = cw.dyeLotHint
                                }
                            }
                        }
                    } label: {
                        Label("Choose a Yarn Preset", systemImage: "sparkles")
                            .font(.subheadline.weight(.medium))
                    }
                }

                Section("Yarn Details") {
                    TextField("Yarn Name", text: $name)
                    TextField("Brand", text: $brand)
                    Picker("CYC Weight", selection: $weight) {
                        ForEach(YarnWeight.allCases) { item in
                            Text(item.badgeLabel).tag(item)
                        }
                    }
                    TextField("Fiber Content", text: $fiber)
                }

                Section("Color & Lot") {
                    TextField("Colorway Name", text: $colorwayName)
                    TextField("Dye Lot", text: $dyeLot)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(palette, id: \.1) { item in
                                Button {
                                    colorwayHex = item.1
                                    colorwayName = item.0
                                } label: {
                                    YarnSwatchBadge(hex: item.1, size: 32, isSelected: colorwayHex == item.1)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Quantity & Storage") {
                    Stepper(value: $skeins, in: 0.5...50, step: 0.5) {
                        Text("Skeins Owned: \(String(format: "%.1f", skeins))")
                    }
                    TextField("Yards per Skein", text: $yardsPerSkeinText)
                        .keyboardType(.numberPad)
                    TextField("Grams per Skein", text: $gramsPerSkeinText)
                        .keyboardType(.numberPad)
                    TextField("Storage Location", text: $storageLocation)
                    TextField("Notes", text: $notes)
                }
            }
            .navigationTitle("Add Yarn to Stash")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let item = StashYarnItem(
                            yarnPresetID: selectedPresetID,
                            name: name.trimmingCharacters(in: .whitespaces),
                            brand: brand.trimmingCharacters(in: .whitespaces).isEmpty ? "Independent Dyer" : brand.trimmingCharacters(in: .whitespaces),
                            yarnWeight: weight,
                            fiberContent: fiber,
                            colorwayName: colorwayName.isEmpty ? "Custom" : colorwayName,
                            colorwayHex: colorwayHex,
                            dyeLot: dyeLot,
                            skeinsOwned: skeins,
                            yardsPerSkein: Int(yardsPerSkeinText) ?? weight.defaultYardsPer100g,
                            gramsPerSkein: Int(gramsPerSkeinText) ?? 100,
                            storageLocation: storageLocation.isEmpty ? "Main Basket" : storageLocation,
                            notes: notes
                        )
                        store.addStashYarn(item)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
