//
//  FinanceListView.swift
//  sistema_uchta
//

import SwiftUI

struct FinanceListView: View {

    @StateObject private var viewModel = FinanceViewModel()

    var body: some View {
        VStack(spacing: 0) {
            if let msg = viewModel.errorMessage {
                ErrorBanner(message: msg) { viewModel.clearError() }
                    .padding()
            }
            toolbar
            HStack(alignment: .top, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(NSLocalizedString("finance.income", comment: ""))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(formatDecimal(viewModel.chartData.income))
                        .font(.title2)
                        .foregroundStyle(.green)
                    Text(NSLocalizedString("finance.expense", comment: ""))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(formatDecimal(viewModel.chartData.expense))
                        .font(.title2)
                        .foregroundStyle(.red)
                }
                .padding()
                .frame(maxWidth: 200, alignment: .leading)
                .background(Color(nsColor: .windowBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Table(viewModel.entries) {
                    TableColumn(NSLocalizedString("finance.date", comment: "")) { e in
                        Text(e.date.shortDateString)
                    }
                    TableColumn(NSLocalizedString("finance.type", comment: "")) { e in
                        Text(e.type == "income" ? NSLocalizedString("finance.income", comment: "") : NSLocalizedString("finance.expense", comment: ""))
                            .foregroundStyle(e.type == "income" ? .green : .red)
                    }
                    TableColumn(NSLocalizedString("finance.amount", comment: "")) { e in
                        Text(formatDecimal(e.amount))
                    }
                    TableColumn(NSLocalizedString("finance.comment", comment: "")) { e in
                        Text(e.comment)
                    }
                    TableColumn(NSLocalizedString("common.actions", comment: "")) { e in
                        Button(NSLocalizedString("common.delete", comment: ""), role: .destructive) {
                            viewModel.delete(id: e.id)
                        }
                    }
                }
                .tableStyle(.bordered(alternatesRowBackgrounds: true))
            }
        }
        .navigationTitle(NSLocalizedString("sidebar.finance", comment: ""))
        .sheet(isPresented: $viewModel.showAddSheet) {
            FinanceAddEntryView(
                isIncome: viewModel.addAsIncome,
                onSave: { amount, date, comment in viewModel.addEntry(amount: amount, date: date, comment: comment) },
                onCancel: { viewModel.showAddSheet = false }
            )
        }
        .onChange(of: viewModel.dateFrom) { _ in viewModel.loadEntries() }
        .onChange(of: viewModel.dateTo) { _ in viewModel.loadEntries() }
    }

    private var toolbar: some View {
        HStack {
            DatePicker(NSLocalizedString("finance.from", comment: ""), selection: $viewModel.dateFrom, displayedComponents: .date)
                .frame(width: 160)
            DatePicker(NSLocalizedString("finance.to", comment: ""), selection: $viewModel.dateTo, displayedComponents: .date)
                .frame(width: 160)
            Spacer()
            Button(NSLocalizedString("finance.add_income", comment: "")) {
                viewModel.addAsIncome = true
                viewModel.showAddSheet = true
            }
            Button(NSLocalizedString("finance.add_expense", comment: "")) {
                viewModel.addAsIncome = false
                viewModel.showAddSheet = true
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func formatDecimal(_ d: Decimal) -> String {
        NumberFormatter.localizedString(from: NSDecimalNumber(decimal: d), number: .decimal)
    }
}
