//
//  WarehouseListView.swift
//  sistema_uchta
//

import SwiftUI

struct WarehouseListView: View {

    @StateObject private var viewModel = WarehouseViewModel()
    @State private var sheetOperationType: String = "in"

    var body: some View {
        VStack(spacing: 0) {
            if let msg = viewModel.errorMessage {
                ErrorBanner(message: msg) { viewModel.clearError() }
                    .padding()
            }
            toolbar
            Table(viewModel.operations) {
                TableColumn(NSLocalizedString("warehouse.date", comment: "")) { op in
                    Text(op.createdAt.shortDateString)
                }
                TableColumn(NSLocalizedString("warehouse.type", comment: "")) { op in
                    Text(typeLabel(op.operationType))
                }
                TableColumn(NSLocalizedString("product.name", comment: "")) { op in
                    Text(op.productName)
                }
                TableColumn(NSLocalizedString("product.quantity", comment: "")) { op in
                    Text(formatDecimal(op.quantity))
                }
                TableColumn(NSLocalizedString("warehouse.doc_number", comment: "")) { op in
                    Text(op.documentNumber)
                }
                TableColumn(NSLocalizedString("warehouse.comment", comment: "")) { op in
                    Text(op.comment)
                }
            }
            .tableStyle(.bordered(alternatesRowBackgrounds: true))
        }
        .navigationTitle(NSLocalizedString("sidebar.warehouse", comment: ""))
        .sheet(isPresented: $viewModel.showOperationSheet) {
            WarehouseOperationFormView(
                operationType: sheetOperationType,
                products: viewModel.products,
                onReceipt: viewModel.performReceipt,
                onWriteOff: viewModel.performWriteOff,
                onTransfer: viewModel.performTransfer,
                onCancel: { viewModel.showOperationSheet = false }
            )
        }
    }

    private var toolbar: some View {
        HStack {
            Button(NSLocalizedString("warehouse.receipt", comment: "")) {
                sheetOperationType = "in"
                viewModel.showOperationSheet = true
            }
            Button(NSLocalizedString("warehouse.write_off", comment: "")) {
                sheetOperationType = "out"
                viewModel.showOperationSheet = true
            }
            Button(NSLocalizedString("warehouse.transfer", comment: "")) {
                sheetOperationType = "transfer"
                viewModel.showOperationSheet = true
            }
            Spacer()
        }
        .padding()
    }

    private func typeLabel(_ t: String) -> String {
        switch t {
        case "in": return NSLocalizedString("warehouse.receipt", comment: "")
        case "out": return NSLocalizedString("warehouse.write_off", comment: "")
        case "transfer": return NSLocalizedString("warehouse.transfer", comment: "")
        default: return t
        }
    }

    private func formatDecimal(_ d: Decimal) -> String {
        NumberFormatter.localizedString(from: NSDecimalNumber(decimal: d), number: .decimal)
    }
}
