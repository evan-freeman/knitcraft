import SwiftUI

struct StashView: View {
    @Environment(KnitCraftStore.self) private var store
    @State private var selectedSection: StashSection = .yarns
    @State private var showingAddSheet = false
    @State private var toastMessage: String?

    enum StashSection: String, CaseIterable, Identifiable {
        case yarns = "Yarn Stash"
        case needles = "Needles"
        case shopping = "Shopping List"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Inventory Section", selection: $selectedSection) {
                    ForEach(StashSection.allCases) { section in
                        Text(section.rawValue).tag(section)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(KnitTheme.pageBackground)

                switch selectedSection {
                case .yarns:
                    yarnStashList
                case .needles:
                    needlesList
                case .shopping:
                    shoppingListView
                }
            }
            .background(KnitTheme.pageBackground)
            .navigationTitle("Stash")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Add Item")
                }
            }
            .overlay(alignment: .bottom) {
                if let toastMessage {
                    Text(toastMessage)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.primary.opacity(0.88), in: Capsule())
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: toastMessage)
            .sheet(isPresented: $showingAddSheet) {
                switch selectedSection {
                case .yarns:
                    AddStashYarnView()
                case .needles:
                    AddNeedleView()
                case .shopping:
                    AddShoppingItemView()
                }
            }
        }
    }

    // MARK: - Yarn Stash

    private var yarnStashList: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    SummaryMiniBox(
                        label: "Total Skeins",
                        value: String(format: "%.1f", store.totalStashSkeins),
                        tint: KnitTheme.accent
                    )
                    SummaryMiniBox(
                        label: "Total Yardage",
                        value: "\(store.totalStashYards) yds",
                        tint: KnitTheme.sage
                    )
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if store.stashYarns.isEmpty {
                ContentUnavailableView(
                    "Yarn Stash Is Empty",
                    systemImage: "archivebox",
                    description: Text("Tap + to log skeins you already own or pick from starter yarn presets.")
                )
                .listRowBackground(Color.clear)
            } else {
                Section("Owned Yarn (\(store.stashYarns.count))") {
                    ForEach(store.stashYarns) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                YarnSwatchBadge(hex: item.colorwayHex, size: 38)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name)
                                        .font(.subheadline.weight(.semibold))
                                    Text("\(item.brand) • \(item.colorwayName)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("\(item.yarnWeight.badgeLabel) • Lot \(item.dyeLot.isEmpty ? "—" : item.dyeLot) • \(item.storageLocation)")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }

                            HStack {
                                Text("\(item.totalYards) yds (\(item.totalMeters) m)")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(KnitTheme.sage)
                                Spacer()
                                HStack(spacing: 10) {
                                    Button {
                                        store.adjustStashSkeins(id: item.id, delta: -0.5)
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title3)
                                            .foregroundStyle(.secondary)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Decrease Skeins")

                                    Text("\(item.formattedSkeins) sk")
                                        .font(.subheadline.weight(.bold).monospacedDigit())
                                        .frame(minWidth: 52)

                                    Button {
                                        store.adjustStashSkeins(id: item.id, delta: 0.5)
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title3)
                                            .foregroundStyle(KnitTheme.accent)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Increase Skeins")
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { offsets in
                        for idx in offsets {
                            store.deleteStashYarn(id: store.stashYarns[idx].id)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Needles & Hooks

    private var groupedNeedles: [(NeedleType, [NeedleItem])] {
        let grouped = Dictionary(grouping: store.needles, by: \.type)
        return NeedleType.allCases.compactMap { type in
            guard let items = grouped[type], !items.isEmpty else { return nil }
            return (type, items.sorted { $0.sizeMM < $1.sizeMM })
        }
    }

    private var needlesList: some View {
        List {
            if store.needles.isEmpty {
                ContentUnavailableView(
                    "No Needles Logged",
                    systemImage: "pencil.and.ruler",
                    description: Text("Track circular, straight, DPNs, and crochet hooks so you never buy duplicates.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(groupedNeedles, id: \.0) { type, items in
                    Section(type.displayName) {
                        ForEach(items) { needle in
                            HStack(spacing: 12) {
                                VStack {
                                    Text(needle.sizeUS)
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(KnitTheme.accent)
                                    Text(needle.formattedMM)
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .frame(width: 60)
                                .padding(.vertical, 6)
                                .background(KnitTheme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(needle.brand.isEmpty ? needle.material : "\(needle.brand) • \(needle.material)")
                                        .font(.subheadline.weight(.semibold))
                                    HStack(spacing: 6) {
                                        if let cable = needle.cableLengthInches {
                                            Text("\(cable)\" cable")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        if let inUse = needle.inUseProjectTitle, !inUse.isEmpty {
                                            Text("In use: \(inUse)")
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(KnitTheme.ochre)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                            .swipeActions {
                                Button(role: .destructive) {
                                    store.deleteNeedle(id: needle.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Shopping List

    private var shoppingListView: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    SummaryMiniBox(
                        label: "Items",
                        value: "\(store.shoppingList.count)",
                        tint: KnitTheme.slate
                    )
                    SummaryMiniBox(
                        label: "Est. Subtotal",
                        value: String(format: "$%.2f", store.shoppingListSubtotal),
                        tint: KnitTheme.accent
                    )
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if store.purchasedShoppingItemsCount > 0 {
                Section {
                    Button {
                        let count = store.movePurchasedItemsToInventory()
                        showToast("Moved \(count) purchased item\(count == 1 ? "" : "s") into inventory")
                    } label: {
                        Label(
                            "Move \(store.purchasedShoppingItemsCount) Purchased Item\(store.purchasedShoppingItemsCount == 1 ? "" : "s") to Stash & Needles",
                            systemImage: "arrow.right.circle.fill"
                        )
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .tint(KnitTheme.sage)
                }
            }

            if store.shoppingList.isEmpty {
                ContentUnavailableView(
                    "Shopping List Clear",
                    systemImage: "cart",
                    description: Text("Tap + to add yarn or notions, or check a project's Materials card to add missing items.")
                )
                .listRowBackground(Color.clear)
            } else {
                Section("To Buy") {
                    ForEach(store.shoppingList) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 10) {
                                Button {
                                    store.toggleShoppingItemPurchased(id: item.id)
                                } label: {
                                    Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(item.isPurchased ? KnitTheme.sage : Color.secondary)
                                }
                                .buttonStyle(.plain)

                                if let hex = item.colorwayHex {
                                    YarnSwatchBadge(hex: hex, size: 26)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name)
                                        .font(.subheadline.weight(.semibold))
                                        .strikethrough(item.isPurchased, color: .secondary)
                                    Text(
                                        (item.brand.isEmpty ? item.category.displayName : item.brand) +
                                        (item.colorwayName.map { " • \($0)" } ?? "")
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Text(item.formattedLineTotal)
                                    .font(.subheadline.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(item.isPurchased ? .secondary : KnitTheme.accent)
                            }

                            HStack {
                                if !item.notes.isEmpty {
                                    Text(item.notes)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer()
                                Stepper(
                                    "Qty: \(item.quantity)",
                                    value: Binding(
                                        get: { item.quantity },
                                        set: { store.updateShoppingItemQuantity(id: item.id, quantity: $0) }
                                    ),
                                    in: 1...30
                                )
                                .font(.caption.weight(.medium))
                                .frame(maxWidth: 150)
                            }
                        }
                        .padding(.vertical, 3)
                    }
                    .onDelete { offsets in
                        for idx in offsets {
                            store.deleteShoppingItem(id: store.shoppingList[idx].id)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func showToast(_ message: String) {
        toastMessage = message
        Task {
            try? await Task.sleep(for: .seconds(2.4))
            await MainActor.run {
                if toastMessage == message {
                    toastMessage = nil
                }
            }
        }
    }
}

private struct SummaryMiniBox: View {
    let label: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(.caption2.weight(.bold))
                .tracking(0.6)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.bold).monospacedDigit())
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .knitCard(padding: 12, cornerRadius: 14)
    }
}
