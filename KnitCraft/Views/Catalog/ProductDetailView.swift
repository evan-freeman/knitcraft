import SwiftUI

struct ProductDetailView: View {
    @Environment(KnitCraftStore.self) private var store
    let productID: UUID

    @State private var selectedColorIndex = 0
    @State private var showingAddToStash = false
    @State private var showingStartProject = false
    @State private var stashSkeins = 2.0
    @State private var stashDyeLot = ""
    @State private var stashLocation = "Main Basket"
    @State private var shoppingQuantity = 1
    @State private var feedbackBanner: String?

    private var product: CatalogProduct? {
        store.product(by: productID)
    }

    var body: some View {
        Group {
            if let product {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        heroSection(product)

                        if product.category == .yarn && !product.colorways.isEmpty {
                            colorwayPickerCard(product)
                        }

                        actionButtonsCard(product)
                        specsCard(product)

                        if !product.includedItems.isEmpty {
                            includedItemsCard(product)
                        }

                        detailsAndCareCard(product)

                        let linkedProjects = store.projectsUsing(productID: product.id)
                        if !linkedProjects.isEmpty {
                            linkedProjectsCard(linkedProjects)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }
                .background(KnitTheme.pageBackground)
                .navigationTitle(product.brand)
                .navigationBarTitleDisplayMode(.inline)
                .overlay(alignment: .bottom) {
                    if let feedbackBanner {
                        Text(feedbackBanner)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.primary.opacity(0.88), in: Capsule())
                            .padding(.bottom, 16)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: feedbackBanner)
                .sheet(isPresented: $showingAddToStash) {
                    addToStashSheet(product)
                }
                .sheet(isPresented: $showingStartProject) {
                    AddEditProjectView(
                        preselectedProduct: product,
                        preselectedColorway: activeColorway(for: product)
                    )
                }
            } else {
                ContentUnavailableView(
                    "Product Unavailable",
                    systemImage: "bag",
                    description: Text("This item could not be found in the catalog.")
                )
            }
        }
    }

    private func activeColorway(for product: CatalogProduct) -> YarnColorway? {
        guard !product.colorways.isEmpty else { return nil }
        return product.colorways.indices.contains(selectedColorIndex) ? product.colorways[selectedColorIndex] : product.colorways[0]
    }

    private func heroSection(_ product: CatalogProduct) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if product.category == .yarn {
                YarnSkeinBanner(colorways: product.colorways, selectedIndex: selectedColorIndex, title: product.name)
            } else {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(hex: product.primaryColorHex).opacity(0.18))
                        .frame(height: 155)
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(product.category.displayName.uppercased())
                                .font(.caption.weight(.bold))
                                .tracking(1)
                                .foregroundStyle(Color(hex: product.primaryColorHex))
                            Text(product.name)
                                .font(.system(.title2, design: .serif).weight(.bold))
                        }
                        Spacer()
                        Image(systemName: product.category.systemImage)
                            .font(.system(size: 52, weight: .light))
                            .foregroundStyle(Color(hex: product.primaryColorHex).opacity(0.75))
                    }
                    .padding(18)
                }
            }

            HStack(alignment: .firstTextBaseline) {
                Text(product.formattedPrice)
                    .font(.system(.title, design: .rounded).weight(.bold).monospacedDigit())
                    .foregroundStyle(KnitTheme.accent)
                if product.category == .yarn {
                    Text("/ skein")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(KnitTheme.ochre)
                    Text(String(format: "%.1f", product.rating))
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                }
            }

            Text(product.summary)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    private func colorwayPickerCard(_ product: CatalogProduct) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Colorway")
                    .font(KnitTheme.sectionHeader)
                Spacer()
                if let current = activeColorway(for: product) {
                    Text("\(current.name) • \(current.dyeLotHint)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(Array(product.colorways.enumerated()), id: \.element.id) { index, colorway in
                        Button {
                            selectedColorIndex = index
                        } label: {
                            VStack(spacing: 6) {
                                YarnSwatchBadge(hex: colorway.hex, size: 42, isSelected: index == selectedColorIndex)
                                Text(colorway.name)
                                    .font(.caption2.weight(index == selectedColorIndex ? .bold : .regular))
                                    .foregroundStyle(index == selectedColorIndex ? .primary : .secondary)
                                    .lineLimit(1)
                            }
                            .frame(width: 72)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 4)
            }
        }
        .knitCard()
    }

    private func actionButtonsCard(_ product: CatalogProduct) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Stepper("Qty: \(shoppingQuantity)", value: $shoppingQuantity, in: 1...20)
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: 140)
                Button {
                    store.addToShoppingList(
                        from: product,
                        colorway: activeColorway(for: product),
                        quantity: shoppingQuantity
                    )
                    showFeedback("Added \(shoppingQuantity) to Shopping List")
                } label: {
                    Label("Add to List", systemImage: "cart.badge.plus")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(KnitTheme.accent)
            }

            HStack(spacing: 10) {
                if product.category == .yarn {
                    Button {
                        stashDyeLot = activeColorway(for: product)?.dyeLotHint ?? ""
                        showingAddToStash = true
                    } label: {
                        Label("Add to Stash", systemImage: "archivebox.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                    .tint(KnitTheme.sage)

                    Button {
                        showingStartProject = true
                    } label: {
                        Label("Start Project", systemImage: "plus.square")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                } else if product.category == .needles || product.category == .hooks {
                    Button {
                        let mm = KnitCraftStore.extractFirstDouble(from: product.recommendedNeedleMM) ?? 5.0
                        let needle = NeedleItem(
                            catalogProductID: product.id,
                            type: product.category == .hooks ? .crochetHook : (product.name.lowercased().contains("double-pointed") ? .doublePointed : .circular),
                            sizeUS: product.recommendedNeedleUS ?? "US 8",
                            sizeMM: mm,
                            material: product.material ?? "Standard",
                            brand: product.brand
                        )
                        store.addNeedle(needle)
                        showFeedback("Added to Needle Inventory")
                    } label: {
                        Label("Add to Needle Inventory", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                    .tint(KnitTheme.sage)
                }
            }
        }
        .knitCard()
    }

    private func specsCard(_ product: CatalogProduct) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Specifications")
                .font(KnitTheme.sectionHeader)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 12) {
                if let weight = product.yarnWeight {
                    SpecItem(label: "Yarn Weight", value: weight.badgeLabel)
                }
                if let fiber = product.fiberContent {
                    SpecItem(label: "Fiber Content", value: fiber)
                }
                if let yds = product.yardagePerSkein, let m = product.metersPerSkein {
                    SpecItem(label: "Length / Skein", value: "\(yds) yds (\(m) m)")
                }
                if let grams = product.gramsPerSkein {
                    SpecItem(label: "Skein Weight", value: "\(grams) g")
                }
                if let needleUS = product.recommendedNeedleUS {
                    SpecItem(label: "Needle Size", value: "\(needleUS) (\(product.recommendedNeedleMM ?? ""))")
                }
                if let sts = product.gaugeStitchesPer4In, let rows = product.gaugeRowsPer4In {
                    SpecItem(label: "Gauge (4 in)", value: "\(Int(sts)) sts × \(Int(rows)) rows")
                }
                if let material = product.material {
                    SpecItem(label: "Material", value: material)
                }
                if let sizeSpec = product.sizeSpec {
                    SpecItem(label: "Sizing", value: sizeSpec)
                }
            }
        }
        .knitCard()
    }

    private func includedItemsCard(_ product: CatalogProduct) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What's Included")
                .font(KnitTheme.sectionHeader)
            ForEach(product.includedItems, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(KnitTheme.sage)
                        .padding(.top, 3)
                    Text(item)
                        .font(.subheadline)
                }
            }
        }
        .knitCard()
    }

    private func detailsAndCareCard(_ product: CatalogProduct) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("About This Product")
                .font(KnitTheme.sectionHeader)
            Text(product.details)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Divider()
            Label("Care Instructions", systemImage: "drop")
                .font(.subheadline.weight(.semibold))
            Text(product.careInstructions)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .knitCard()
    }

    private func linkedProjectsCard(_ projects: [KnittingProject]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Projects Using This Product")
                .font(KnitTheme.sectionHeader)
            ForEach(projects) { project in
                NavigationLink {
                    ProjectDetailView(projectID: project.id)
                } label: {
                    HStack {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(hex: project.accentHex))
                            .frame(width: 4, height: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(project.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text("\(project.status.displayName) • Row \(project.counter.currentRow)/\(project.counter.targetRows)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(8)
                    .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .knitCard()
    }

    private func addToStashSheet(_ product: CatalogProduct) -> some View {
        NavigationStack {
            Form {
                if let colorway = activeColorway(for: product) {
                    Section("Selected Colorway") {
                        HStack(spacing: 12) {
                            YarnSwatchBadge(hex: colorway.hex, size: 32)
                            Text(colorway.name)
                                .font(.headline)
                        }
                    }
                }
                Section("Inventory Details") {
                    Stepper(value: $stashSkeins, in: 0.5...50, step: 0.5) {
                        Text("Skeins: \(String(format: "%.1f", stashSkeins))")
                    }
                    TextField("Dye Lot", text: $stashDyeLot)
                    TextField("Storage Location", text: $stashLocation)
                }
            }
            .navigationTitle("Add to Yarn Stash")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddToStash = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let cw = activeColorway(for: product) ?? YarnColorway(name: "Natural", hex: product.primaryColorHex)
                        store.addYarnToStash(
                            from: product,
                            colorway: cw,
                            skeins: stashSkeins,
                            dyeLot: stashDyeLot,
                            location: stashLocation
                        )
                        showingAddToStash = false
                        showFeedback("Added \(String(format: "%.1f", stashSkeins)) skeins to Stash")
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func showFeedback(_ message: String) {
        feedbackBanner = message
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            await MainActor.run {
                if feedbackBanner == message {
                    feedbackBanner = nil
                }
            }
        }
    }
}
