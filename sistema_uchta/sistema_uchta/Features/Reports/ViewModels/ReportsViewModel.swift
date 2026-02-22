//
//  ReportsViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class ReportsViewModel: ObservableObject {

    @Published var dateFrom: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @Published var dateTo: Date = Date()
    @Published var activeReport: ReportType = .sales
    @Published var salesRows: [SalesReportRow] = []
    @Published var stockRows: [StockReportRow] = []
    @Published var profitData: ProfitReportData?
    @Published var errorMessage: String?

    enum ReportType: String, CaseIterable {
        case sales
        case stock
        case profit
    }

    func loadReport() {
        errorMessage = nil
        do {
            switch activeReport {
            case .sales:
                salesRows = try ReportService.salesReport(from: dateFrom, to: dateTo)
            case .stock:
                stockRows = try ReportService.stockReport()
            case .profit:
                profitData = try ReportService.profitReport(from: dateFrom, to: dateTo)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func exportPDF() {
        do {
            let content: String
            let title: String
            switch activeReport {
            case .sales:
                title = NSLocalizedString("reports.sales", comment: "")
                content = salesRows.map { "\($0.number)\t\($0.date.shortDateString)\t\($0.customerName ?? "")\t\($0.total)" }.joined(separator: "\n")
            case .stock:
                title = NSLocalizedString("reports.stock", comment: "")
                content = stockRows.map { "\($0.name)\t\($0.sku)\t\($0.quantity) \($0.unit)\t\($0.salePrice)" }.joined(separator: "\n")
            case .profit:
                title = NSLocalizedString("reports.profit", comment: "")
                guard let p = profitData else { return }
                content = "Выручка: \(p.salesTotal)\nСебестоимость: \(p.costTotal)\nПрибыль: \(p.profit)\n\n" +
                    p.rows.map { "\($0.name)\t\($0.profit)" }.joined(separator: "\n")
            }
            let data = ReportService.exportPDF(title: title, content: content)
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.pdf]
            panel.nameFieldStringValue = "\(activeReport.rawValue)_\(Date().timeIntervalSince1970).pdf"
            panel.begin { response in
                if response == .OK, let url = panel.url {
                    try? data.write(to: url)
                }
            }
        }
    }

    func clearError() { errorMessage = nil }
}
