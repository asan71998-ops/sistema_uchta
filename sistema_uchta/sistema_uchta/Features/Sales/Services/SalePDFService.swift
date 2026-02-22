//
//  SalePDFService.swift
//  sistema_uchta
//

import AppKit
import Foundation

enum SalePDFService {

    static func generateReceipt(
        number: String,
        date: Date,
        customerName: String?,
        items: [SaleDocumentLineItem],
        total: Decimal
    ) -> Data {
        let pageWidth: CGFloat = 400
        let pageHeight: CGFloat = 600
        let margin: CGFloat = 40
        var y: CGFloat = margin
        let lineHeight: CGFloat = 22

        let formatDate: (Date) -> String = { d in
            let f = DateFormatter()
            f.dateStyle = .medium
            f.timeStyle = .short
            f.locale = Locale(identifier: "ru_RU")
            return f.string(from: d)
        }
        let formatMoney: (Decimal) -> String = { d in
            NumberFormatter.localizedString(from: NSDecimalNumber(decimal: d), number: .decimal)
        }

        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data),
              var ctx = CGContext(consumer: consumer, mediaBox: nil, nil) else { return Data() }

        let mediaBox = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        ctx.beginPDFPage(nil)
        NSGraphicsContext.current?.saveGraphicsState()
        defer { NSGraphicsContext.current?.restoreGraphicsState() }
        let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: true)
        NSGraphicsContext.current = nsCtx

        let attrTitle: [NSAttributedString.Key: Any] = [
            .font: NSFont.boldSystemFont(ofSize: 18),
            .foregroundColor: NSColor.black
        ]
        let attrNormal: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12),
            .foregroundColor: NSColor.black
        ]

        ("Чек продажи №" + number).draw(at: CGPoint(x: margin, y: pageHeight - y - lineHeight), withAttributes: attrTitle)
        y += lineHeight
        ("Дата: " + formatDate(date)).draw(at: CGPoint(x: margin, y: pageHeight - y - lineHeight), withAttributes: attrNormal)
        y += lineHeight
        if let name = customerName, !name.isEmpty {
            ("Клиент: " + name).draw(at: CGPoint(x: margin, y: pageHeight - y - lineHeight), withAttributes: attrNormal)
            y += lineHeight
        }
        y += 10
        for item in items {
            let line = "\(item.productName) — \(item.quantity) × \(formatMoney(item.unitPrice)) = \(formatMoney(item.amount))"
            (line as NSString).draw(at: CGPoint(x: margin, y: pageHeight - y - lineHeight), withAttributes: attrNormal)
            y += lineHeight
        }
        y += 10
        ("Итого: " + formatMoney(total)).draw(at: CGPoint(x: margin, y: pageHeight - y - lineHeight), withAttributes: [.font: NSFont.boldSystemFont(ofSize: 14), .foregroundColor: NSColor.black])

        ctx.endPDFPage()
        ctx.closePDF()
        return data as Data
    }
}
