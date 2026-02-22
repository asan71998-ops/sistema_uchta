//
//  ProductsListView.swift
//  sistema_uchta
//

import SwiftUI

struct ProductsListView: View {

    @StateObject private var viewModel = ProductsViewModel()
    @State private var showBarcodeScanner = false

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            if let msg = viewModel.errorMessage {
                ErrorBanner(message: msg) { viewModel.clearError() }
                    .padding()
            }
            Table(viewModel.items, selection: $viewModel.selectedProductId) {
                TableColumn(NSLocalizedString("product.name", comment: "")) { item in
                    Text(item.name)
                }
                TableColumn(NSLocalizedString("product.sku", comment: "")) { item in
                    Text(item.sku)
                }
                TableColumn(NSLocalizedString("product.category", comment: "")) { item in
                    Text(item.category)
                }
                TableColumn(NSLocalizedString("product.purchase_price", comment: "")) { item in
                    Text(formatDecimal(item.purchasePrice))
                }
                TableColumn(NSLocalizedString("product.sale_price", comment: "")) { item in
                    Text(formatDecimal(item.salePrice))
                }
                TableColumn(NSLocalizedString("product.quantity", comment: "")) { item in
                    Text("\(item.quantity) \(item.unit)")
                }
                TableColumn(NSLocalizedString("product.warehouse", comment: "")) { item in
                    Text(item.warehouseName ?? "—")
                }
                TableColumn(NSLocalizedString("product.barcode", comment: "")) { item in
                    Text(item.barcode ?? "—")
                }
                TableColumn(NSLocalizedString("product.okpd2", comment: "")) { item in
                    Text(item.okpd2 ?? "—")
                }
                TableColumn(NSLocalizedString("common.actions", comment: "")) { item in
                    HStack(spacing: 8) {
                        Button(NSLocalizedString("products.edit", comment: "")) {
                            viewModel.openEdit(product: item)
                        }
                        Button(NSLocalizedString("products.history", comment: "")) {
                            viewModel.openHistory(productId: item.id)
                        }
                        Button(NSLocalizedString("products.delete", comment: ""), role: .destructive) {
                            viewModel.deleteProduct(id: item.id)
                        }
                    }
                }
            }
            .tableStyle(.bordered(alternatesRowBackgrounds: true))
        }
        .navigationTitle(NSLocalizedString("products.title", comment: ""))
        .sheet(isPresented: $viewModel.showEditSheet) {
            ProductEditView(
                productId: viewModel.selectedProductId,
                onSave: { viewModel.onProductSaved() },
                onCancel: { viewModel.showEditSheet = false; viewModel.selectedProductId = nil }
            )
        }
        .sheet(isPresented: $viewModel.showHistorySheet) {
            ProductHistoryView(
                items: viewModel.historyItems,
                onClose: { viewModel.showHistorySheet = false }
            )
        }
        .sheet(isPresented: $viewModel.showImportSheet) {
            ProductImportView(
                onSelect: { url in viewModel.performImport(from: url) },
                result: viewModel.importResult,
                onDismiss: { viewModel.clearImportResult() }
            )
        }
        .sheet(isPresented: $showBarcodeScanner) {
            BarcodeScannerSheetView(
                onScan: { code in
                    viewModel.searchText = code
                    showBarcodeScanner = false
                    viewModel.loadProducts()
                },
                onCancel: { showBarcodeScanner = false }
            )
        }
        .onChange(of: viewModel.searchText) { _ in viewModel.loadProducts() }
        .onChange(of: viewModel.selectedCategory) { _ in viewModel.loadProducts() }
    }

    private var toolbar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(NSLocalizedString("products.search_placeholder", comment: ""), text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 200)
            Picker("Категория", selection: $viewModel.selectedCategory) {
                Text("Все").tag("")
                ForEach(viewModel.categories, id: \.self) { cat in
                    Text(cat).tag(cat)
                }
            }
            .frame(width: 160)
            Spacer()
            Button(action: { showBarcodeScanner = true }) {
                Label(NSLocalizedString("barcode.scan_title", comment: ""), systemImage: "barcode.viewfinder")
            }
            Button(action: { viewModel.exportCSV() }) {
                Label(NSLocalizedString("products.export_csv", comment: ""), systemImage: "square.and.arrow.up")
            }
            Button(action: { viewModel.importCSV() }) {
                Label(NSLocalizedString("products.import_csv", comment: ""), systemImage: "square.and.arrow.down")
            }
            Button(action: { viewModel.openEdit(product: nil) }) {
                Label(NSLocalizedString("products.add", comment: ""), systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func formatDecimal(_ d: Decimal) -> String {
        let n = NSDecimalNumber(decimal: d)
        return NumberFormatter.localizedString(from: n, number: .decimal)
    }
}
