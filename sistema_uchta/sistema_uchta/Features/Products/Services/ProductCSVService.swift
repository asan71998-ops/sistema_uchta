//
//  ProductCSVService.swift
//  sistema_uchta
//
//  Импорт и экспорт товаров в CSV.
//

import CoreData
import Foundation
import UniformTypeIdentifiers

struct ProductCSVService {

    static let columns = ["name", "sku", "category", "purchasePrice", "salePrice", "quantity", "unit"]
    private static let separator: Character = ";"
    private static let encoding: String.Encoding = .utf8

    static func exportCSV(items: [ProductItem]) -> Data {
        let header = columns.joined(separator: String(separator))
        let rows = items.map { item in
            [
                escape(item.name),
                escape(item.sku),
                escape(item.category),
                "\(item.purchasePrice)",
                "\(item.salePrice)",
                "\(item.quantity)",
                escape(item.unit)
            ].joined(separator: String(separator))
        }
        let content = ([header] + rows).joined(separator: "\n")
        return Data(content.utf8)
    }

    static func importCSV(data: Data, context: NSManagedObjectContext) throws -> (imported: Int, errors: [String]) {
        guard let text = String(data: data, encoding: encoding) else {
            throw NSError(domain: "ProductCSV", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid encoding"])
        }
        let lines = text.components(separatedBy: .newlines).filter { !$0.isEmpty }
        guard !lines.isEmpty else { return (0, ["Файл пуст"]) }
        let header = lines[0].split(separator: separator).map { String($0).trimmingCharacters(in: .whitespaces) }
        let nameIdx = header.firstIndex(of: "name") ?? 0
        let skuIdx = header.firstIndex(of: "sku") ?? 1
        let catIdx = header.firstIndex(of: "category") ?? 2
        let purchIdx = header.firstIndex(of: "purchasePrice") ?? 3
        let saleIdx = header.firstIndex(of: "salePrice") ?? 4
        let qtyIdx = header.firstIndex(of: "quantity") ?? 5
        let unitIdx = header.firstIndex(of: "unit") ?? 6
        var imported = 0
        var errors: [String] = []
        let repo = ProductRepository(context: context)
        for (index, line) in lines.dropFirst().enumerated() {
            let parts = line.split(separator: separator, omittingEmptySubsequences: false).map { String($0).trimmingCharacters(in: CharacterSet(charactersIn: "\"")) }
            guard parts.count > max(nameIdx, skuIdx, catIdx, purchIdx, saleIdx, qtyIdx, unitIdx) else {
                errors.append("Строка \(index + 2): недостаточно колонок")
                continue
            }
            let name = parts[nameIdx]
            guard !name.isEmpty else {
                errors.append("Строка \(index + 2): пустое название")
                continue
            }
            let purchase = Decimal(string: parts.count > purchIdx ? parts[purchIdx] : "0") ?? 0
            let sale = Decimal(string: parts.count > saleIdx ? parts[saleIdx] : "0") ?? 0
            let qty = Decimal(string: parts.count > qtyIdx ? parts[qtyIdx] : "0") ?? 0
            let unit = parts.count > unitIdx ? parts[unitIdx] : "шт"
            do {
                _ = try repo.create(
                    name: name,
                    sku: parts.count > skuIdx ? parts[skuIdx] : "",
                    category: parts.count > catIdx ? parts[catIdx] : "",
                    purchasePrice: purchase,
                    salePrice: sale,
                    quantity: qty,
                    unit: unit
                )
                imported += 1
            } catch {
                errors.append("Строка \(index + 2): \(error.localizedDescription)")
            }
        }
        return (imported, errors)
    }

    private static func escape(_ s: String) -> String {
        if s.contains(separator) || s.contains("\"") || s.contains("\n") {
            return "\"\(s.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return s
    }
}
