//
//  ClientsListView.swift
//  sistema_uchta
//

import SwiftUI

struct ClientsListView: View {

    @StateObject private var viewModel = CustomersViewModel()

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            if let msg = viewModel.errorMessage {
                ErrorBanner(message: msg) { viewModel.clearError() }
                    .padding()
            }
            Table(viewModel.items, selection: $viewModel.selectedCustomerId) {
                TableColumn(NSLocalizedString("customer.name", comment: "")) { item in
                    Text(item.name)
                }
                TableColumn(NSLocalizedString("customer.phone", comment: "")) { item in
                    Text(item.phone)
                }
                TableColumn(NSLocalizedString("customer.email", comment: "")) { item in
                    Text(item.email)
                }
                TableColumn(NSLocalizedString("customer.inn", comment: "")) { item in
                    Text(item.inn)
                }
                TableColumn(NSLocalizedString("common.actions", comment: "")) { item in
                    HStack(spacing: 8) {
                        Button(NSLocalizedString("products.edit", comment: "")) {
                            viewModel.openEdit(customer: item)
                        }
                        Button(NSLocalizedString("customer.purchase_history", comment: "")) {
                            viewModel.openHistory(customerId: item.id)
                        }
                        Button(NSLocalizedString("products.delete", comment: ""), role: .destructive) {
                            viewModel.deleteCustomer(id: item.id)
                        }
                    }
                }
            }
            .tableStyle(.bordered(alternatesRowBackgrounds: true))
        }
        .navigationTitle(NSLocalizedString("sidebar.clients", comment: ""))
        .sheet(isPresented: $viewModel.showEditSheet) {
            CustomerEditView(
                customerId: viewModel.selectedCustomerId,
                onSave: { viewModel.onCustomerSaved() },
                onCancel: { viewModel.showEditSheet = false; viewModel.selectedCustomerId = nil }
            )
        }
        .sheet(isPresented: $viewModel.showHistorySheet) {
            CustomerPurchaseHistoryView(
                items: viewModel.purchaseHistory,
                onClose: { viewModel.showHistorySheet = false }
            )
        }
        .onChange(of: viewModel.searchText) { _ in viewModel.loadCustomers() }
    }

    private var toolbar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(NSLocalizedString("customer.search_placeholder", comment: ""), text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 280)
            Spacer()
            Button(action: { viewModel.openEdit(customer: nil) }) {
                Label(NSLocalizedString("customer.add", comment: ""), systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
