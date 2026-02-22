//
//  ProductItem.swift
//  sistema_uchta
//
//  DTO для отображения товара в списке и формах.
//

import Foundation

struct ProductItem: Identifiable, Equatable {
    var id: UUID
    var name: String
    var sku: String
    var category: String
    var purchasePrice: Decimal
    var salePrice: Decimal
    var quantity: Decimal
    var unit: String
    var barcode: String?
    var okpd2: String?
    var warehouseId: UUID?
    var warehouseName: String?
    var createdAt: Date
    var updatedAt: Date

    static func from(_ entity: ProductEntity, warehouseName: String? = nil) -> ProductItem? {
        guard let id = entity.id,
              let name = entity.name else { return nil }
        return ProductItem(
            id: id,
            name: name,
            sku: entity.sku ?? "",
            category: entity.category ?? "",
            purchasePrice: entity.purchasePrice?.asDecimal ?? 0,
            salePrice: entity.salePrice?.asDecimal ?? 0,
            quantity: entity.quantity?.asDecimal ?? 0,
            unit: entity.unit ?? "шт",
            barcode: entity.barcode,
            okpd2: entity.okpd2,
            warehouseId: entity.warehouseId,
            warehouseName: warehouseName,
            createdAt: entity.createdAt ?? Date(),
            updatedAt: entity.updatedAt ?? Date()
        )
    }
}
