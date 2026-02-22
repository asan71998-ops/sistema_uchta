//
//  WarehousesListView.swift
//  sistema_uchta
//

import SwiftUI

struct WarehousesListView: View {

    @StateObject private var viewModel = WarehousesViewModel()

    var body: some View {
        VStack(spacing: 0) {
            if let msg = viewModel.errorMessage {
                ErrorBanner(message: msg) { viewModel.clearError() }
                    .padding()
            }
            toolbar
            Table(viewModel.items, selection: $viewModel.selectedWarehouseId) {
                TableColumn(NSLocalizedString("warehouse.name", comment: "")) { item in
                    Text(item.name)
                }
                TableColumn(NSLocalizedString("warehouse.address", comment: "")) { item in
                    Text(item.address)
                }
                TableColumn(NSLocalizedString("common.actions", comment: "")) { item in
                    HStack(spacing: 8) {
                        Button(NSLocalizedString("products.edit", comment: "")) {
                            viewModel.openEdit(warehouse: item)
                        }
                        Button(NSLocalizedString("products.delete", comment: ""), role: .destructive) {
                            viewModel.deleteWarehouse(id: item.id)
                        }
                    }
                }
            }
            .tableStyle(.bordered(alternatesRowBackgrounds: true))
        }
        .navigationTitle(NSLocalizedString("sidebar.warehouses", comment: ""))
        .sheet(isPresented: $viewModel.showEditSheet) {
            WarehouseEditView(
                warehouseId: viewModel.selectedWarehouseId,
                onSave: { viewModel.onWarehouseSaved() },
                onCancel: { viewModel.showEditSheet = false; viewModel.selectedWarehouseId = nil }
            )
        }
    }

    private var toolbar: some View {
        HStack {
            Spacer()
            Button(action: { viewModel.openEdit(warehouse: nil) }) {
                Label(NSLocalizedString("warehouse.add", comment: ""), systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
