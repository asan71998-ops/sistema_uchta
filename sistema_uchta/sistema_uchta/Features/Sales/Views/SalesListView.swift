//
//  SalesListView.swift
//  sistema_uchta
//

import SwiftUI

struct SalesListView: View {

    @StateObject private var viewModel = SalesViewModel()

    var body: some View {
        VStack(spacing: 0) {
            if let msg = viewModel.errorMessage {
                ErrorBanner(message: msg) { viewModel.clearError() }
                    .padding()
            }
            toolbar
            Table(viewModel.documents, selection: $viewModel.selectedDocumentId) {
                TableColumn(NSLocalizedString("sale.number", comment: "")) { doc in
                    Text(doc.number)
                }
                TableColumn(NSLocalizedString("sale.status", comment: "")) { doc in
                    Text(statusLabel(doc.status))
                }
                TableColumn(NSLocalizedString("sale.date", comment: "")) { doc in
                    Text(doc.createdAt.shortDateString)
                }
                TableColumn(NSLocalizedString("sale.customer", comment: "")) { doc in
                    Text(doc.customerName ?? "—")
                }
                TableColumn(NSLocalizedString("sale.total", comment: "")) { doc in
                    Text(formatDecimal(doc.totalAmount))
                }
                TableColumn(NSLocalizedString("common.actions", comment: "")) { doc in
                    HStack(spacing: 8) {
                        if doc.status == "draft" {
                            Button(NSLocalizedString("products.edit", comment: "")) {
                                viewModel.openEdit(id: doc.id)
                            }
                            Button(NSLocalizedString("sale.post", comment: "")) {
                                viewModel.post(id: doc.id)
                            }
                            Button(NSLocalizedString("products.delete", comment: ""), role: .destructive) {
                                viewModel.deleteDraft(id: doc.id)
                            }
                        } else if doc.status == "posted" {
                            Button(NSLocalizedString("sale.print_receipt", comment: "")) {
                                viewModel.printReceipt(id: doc.id)
                            }
                            Button(NSLocalizedString("sale.cancel", comment: ""), role: .destructive) {
                                viewModel.cancel(id: doc.id)
                            }
                        }
                    }
                }
            }
            .tableStyle(.bordered(alternatesRowBackgrounds: true))
        }
        .navigationTitle(NSLocalizedString("sidebar.sales", comment: ""))
        .sheet(isPresented: $viewModel.showEditSheet) {
            SaleDocumentEditView(
                documentId: viewModel.selectedDocumentId,
                onSave: { viewModel.loadDocuments(); viewModel.showEditSheet = false; viewModel.selectedDocumentId = nil },
                onCancel: { viewModel.showEditSheet = false; viewModel.selectedDocumentId = nil }
            )
        }
        .sheet(isPresented: $viewModel.showPrintSheet) {
            if let id = viewModel.selectedDocumentId,
               let (doc, items) = try? SaleRepository().fetchDocument(id: id) {
                let customerName = doc.customerId.flatMap { try? CustomerRepository().fetch(by: $0)?.name }
                let data = SalePDFService.generateReceipt(
                    number: doc.number ?? "",
                    date: doc.createdAt ?? Date(),
                    customerName: customerName,
                    items: items,
                    total: doc.totalAmount?.asDecimal ?? 0
                )
                PDFPreviewView(data: data, onClose: { viewModel.showPrintSheet = false })
            }
        }
    }

    private var toolbar: some View {
        HStack {
            Spacer()
            Button(action: { viewModel.openNew() }) {
                Label(NSLocalizedString("sale.new", comment: ""), systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func statusLabel(_ s: String) -> String {
        switch s {
        case "draft": return NSLocalizedString("sale.status_draft", comment: "")
        case "posted": return NSLocalizedString("sale.status_posted", comment: "")
        case "cancelled": return NSLocalizedString("sale.status_cancelled", comment: "")
        default: return s
        }
    }

    private func formatDecimal(_ d: Decimal) -> String {
        NumberFormatter.localizedString(from: NSDecimalNumber(decimal: d), number: .decimal)
    }
}
