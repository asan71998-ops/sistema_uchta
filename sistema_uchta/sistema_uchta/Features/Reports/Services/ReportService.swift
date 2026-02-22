//
//  ReportService.swift
//  sistema_uchta
//

import AppKit
import Foundation
import PDFKit

struct SalesReportRow: Identifiable {
    let id = UUID()
    let number: String
    let date: Date
    let customerName: String?
    let total: Decimal
}

struct StockReportRow: Identifiable {
    let id: UUID
    let name: String
    let sku: String
    let category: String
    let quantity: Decimal
    let unit: String
    let salePrice: Decimal
}

struct ProfitReportRow: Identifiable {
    let id = UUID()
    let name: String
    let quantity: Decimal
    let saleAmount: Decimal
    let costAmount: Decimal
    let profit: Decimal
}

struct ProfitReportData {
    let salesTotal: Decimal
    let costTotal: Decimal
    let profit: Decimal
    let rows: [ProfitReportRow]
}

enum ReportService {

    static func salesReport(from: Date, to: Date) throws -> [SalesReportRow] {
        let repo = SaleRepository()
        let all = try repo.fetchAll()
        return all
            .filter { $0.status == "posted" && $0.createdAt >= from && $0.createdAt <= to }
            .map { SalesReportRow(number: $0.number, date: $0.createdAt, customerName: $0.customerName, total: $0.totalAmount) }
    }

    static func stockReport() throws -> [StockReportRow] {
        let items = try ProductRepository().fetchAll()
        return items.map { StockReportRow(id: $0.id, name: $0.name, sku: $0.sku, category: $0.category, quantity: $0.quantity, unit: $0.unit, salePrice: $0.salePrice) }
    }

    static func profitReport(from: Date, to: Date) throws -> ProfitReportData {
        let saleRepo = SaleRepository()
        let productRepo = ProductRepository()
        let docs = try saleRepo.fetchAll().filter { $0.status == "posted" && $0.createdAt >= from && $0.createdAt <= to }
        var salesTotal: Decimal = 0
        var costTotal: Decimal = 0
        var rows: [ProfitReportRow] = []
        for doc in docs {
            guard let (_, items) = try? saleRepo.fetchDocument(id: doc.id) else { continue }
            for line in items {
                salesTotal += line.amount
                guard let product = try? productRepo.fetch(by: line.productId),
                      let cost = product.purchasePrice?.asDecimal else { continue }
                let costAmount = cost * line.quantity
                costTotal += costAmount
                let lineProfit = line.amount - costAmount
                rows.append(ProfitReportRow(name: line.productName, quantity: line.quantity, saleAmount: line.amount, costAmount: costAmount, profit: lineProfit))
            }
        }
        return ProfitReportData(salesTotal: salesTotal, costTotal: costTotal, profit: salesTotal - costTotal, rows: rows)
    }

    static func exportPDF(title: String, content: String) -> Data {
        let pageWidth: CGFloat = 595
        let pageHeight: CGFloat = 842
        let margin: CGFloat = 50
        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data),
              var ctx = CGContext(consumer: consumer, mediaBox: nil, nil) else { return Data() }
        let mediaBox = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        ctx.beginPDFPage(nil)
        NSGraphicsContext.current?.saveGraphicsState()
        let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: true)
        NSGraphicsContext.current = nsCtx
        let attrTitle: [NSAttributedString.Key: Any] = [.font: NSFont.boldSystemFont(ofSize: 16), .foregroundColor: NSColor.black]
        let attrBody: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 10), .foregroundColor: NSColor.black]
        (title as NSString).draw(at: CGPoint(x: margin, y: pageHeight - margin - 24), withAttributes: attrTitle)
        (content as NSString).draw(in: CGRect(x: margin, y: margin, width: pageWidth - 2 * margin, height: pageHeight - 2 * margin - 40), withAttributes: attrBody)
        NSGraphicsContext.current?.restoreGraphicsState()
        ctx.endPDFPage()
        ctx.closePDF()
        return data as Data
    }
}
