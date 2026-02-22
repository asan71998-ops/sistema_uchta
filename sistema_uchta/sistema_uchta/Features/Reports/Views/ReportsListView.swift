//
//  ReportsListView.swift
//  sistema_uchta
//

import SwiftUI

struct ReportsListView: View {

    @StateObject private var viewModel = ReportsViewModel()

    var body: some View {
        VStack(spacing: 0) {
            if let msg = viewModel.errorMessage {
                ErrorBanner(message: msg) { viewModel.clearError() }
                    .padding()
            }
            toolbar
            Picker(NSLocalizedString("reports.type", comment: ""), selection: $viewModel.activeReport) {
                Text(NSLocalizedString("reports.sales", comment: "")).tag(ReportsViewModel.ReportType.sales)
                Text(NSLocalizedString("reports.stock", comment: "")).tag(ReportsViewModel.ReportType.stock)
                Text(NSLocalizedString("reports.profit", comment: "")).tag(ReportsViewModel.ReportType.profit)
            }
            .pickerStyle(.segmented)
            .padding()
            if viewModel.activeReport != .stock {
                HStack {
                    DatePicker(NSLocalizedString("finance.from", comment: ""), selection: $viewModel.dateFrom, displayedComponents: .date)
                    DatePicker(NSLocalizedString("finance.to", comment: ""), selection: $viewModel.dateTo, displayedComponents: .date)
                }
                .padding(.horizontal)
            }
            reportContent
        }
        .navigationTitle(NSLocalizedString("sidebar.reports", comment: ""))
        .onChange(of: viewModel.activeReport) { _ in viewModel.loadReport() }
        .onChange(of: viewModel.dateFrom) { _ in viewModel.loadReport() }
        .onChange(of: viewModel.dateTo) { _ in viewModel.loadReport() }
        .onAppear { viewModel.loadReport() }
    }

    private var toolbar: some View {
        HStack {
            Spacer()
            Button(NSLocalizedString("reports.export_pdf", comment: "")) {
                viewModel.exportPDF()
            }
        }
        .padding()
    }

    @ViewBuilder
    private var reportContent: some View {
        switch viewModel.activeReport {
        case .sales:
            Table(viewModel.salesRows) {
                TableColumn(NSLocalizedString("sale.number", comment: "")) { r in Text(r.number) }
                TableColumn(NSLocalizedString("sale.date", comment: "")) { r in Text(r.date.shortDateString) }
                TableColumn(NSLocalizedString("sale.customer", comment: "")) { r in Text(r.customerName ?? "—") }
                TableColumn(NSLocalizedString("sale.total", comment: "")) { r in Text(formatDecimal(r.total)) }
            }
            .tableStyle(.bordered(alternatesRowBackgrounds: true))
        case .stock:
            Table(viewModel.stockRows) {
                TableColumn(NSLocalizedString("product.name", comment: "")) { r in Text(r.name) }
                TableColumn(NSLocalizedString("product.sku", comment: "")) { r in Text(r.sku) }
                TableColumn(NSLocalizedString("product.category", comment: "")) { r in Text(r.category) }
                TableColumn(NSLocalizedString("product.quantity", comment: "")) { r in Text("\(r.quantity) \(r.unit)") }
                TableColumn(NSLocalizedString("product.sale_price", comment: "")) { r in Text(formatDecimal(r.salePrice)) }
            }
            .tableStyle(.bordered(alternatesRowBackgrounds: true))
        case .profit:
            if let p = viewModel.profitData {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(NSLocalizedString("reports.revenue", comment: "")).font(.subheadline).foregroundStyle(.secondary)
                            Text(formatDecimal(p.salesTotal)).font(.title2)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(NSLocalizedString("reports.cost", comment: "")).font(.subheadline).foregroundStyle(.secondary)
                            Text(formatDecimal(p.costTotal)).font(.title2)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(NSLocalizedString("reports.profit", comment: "")).font(.subheadline).foregroundStyle(.secondary)
                            Text(formatDecimal(p.profit)).font(.title2).foregroundStyle(p.profit >= 0 ? .green : .red)
                        }
                    }
                    .padding()
                    Table(p.rows) {
                        TableColumn(NSLocalizedString("product.name", comment: "")) { r in Text(r.name) }
                        TableColumn(NSLocalizedString("product.quantity", comment: "")) { r in Text(formatDecimal(r.quantity)) }
                        TableColumn(NSLocalizedString("reports.sale_amount", comment: "")) { r in Text(formatDecimal(r.saleAmount)) }
                        TableColumn(NSLocalizedString("reports.cost_amount", comment: "")) { r in Text(formatDecimal(r.costAmount)) }
                        TableColumn(NSLocalizedString("reports.profit", comment: "")) { r in Text(formatDecimal(r.profit)) }
                    }
                    .tableStyle(.bordered(alternatesRowBackgrounds: true))
                }
            }
        }
    }

    private func formatDecimal(_ d: Decimal) -> String {
        NumberFormatter.localizedString(from: NSDecimalNumber(decimal: d), number: .decimal)
    }
}
