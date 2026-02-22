//
//  ProductFormViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class ProductFormViewModel: ObservableObject {

    @Published var name: String = ""
    @Published var sku: String = ""
    @Published var category: String = ""
    @Published var purchasePrice: Decimal = 0
    @Published var salePrice: Decimal = 0
    @Published var quantity: Decimal = 0
    @Published var unit: String = "шт"
    @Published var barcode: String = ""
    @Published var okpd2: String = ""
    @Published var warehouseId: UUID?
    @Published var validationError: String?
    @Published var lastSaveError: Error?

    private let productId: UUID?
    private let repository = ProductRepository()
    private let warehouseRepo = WarehouseListRepository()
    private var loaded = false

    var warehouses: [WarehouseItem] { (try? warehouseRepo.fetchAll()) ?? [] }

    init(productId: UUID?) {
        self.productId = productId
    }

    func loadIfNeeded() {
        guard !loaded, let id = productId else {
            loaded = true
            return
        }
        loaded = true
        guard let entity = try? repository.fetch(by: id) else { return }
        name = entity.name ?? ""
        sku = entity.sku ?? ""
        category = entity.category ?? ""
        purchasePrice = entity.purchasePrice?.asDecimal ?? 0
        salePrice = entity.salePrice?.asDecimal ?? 0
        quantity = entity.quantity?.asDecimal ?? 0
        unit = entity.unit ?? "шт"
        barcode = entity.barcode ?? ""
        okpd2 = entity.okpd2 ?? ""
        warehouseId = entity.warehouseId
    }

    func save() {
        validationError = nil
        lastSaveError = nil
        if let err = ProductValidator.validate(
            name: name,
            sku: sku,
            purchasePrice: purchasePrice,
            salePrice: salePrice,
            quantity: quantity
        ) {
            validationError = err.localizedDescription
            return
        }
        do {
            if let id = productId {
                _ = try repository.update(
                    id: id,
                    name: name,
                    sku: sku,
                    category: category,
                    purchasePrice: purchasePrice,
                    salePrice: salePrice,
                    quantity: quantity,
                    unit: unit,
                    barcode: barcode.isEmpty ? nil : barcode,
                    okpd2: okpd2.isEmpty ? nil : okpd2,
                    warehouseId: warehouseId
                )
            } else {
                _ = try repository.create(
                    name: name,
                    sku: sku,
                    category: category,
                    purchasePrice: purchasePrice,
                    salePrice: salePrice,
                    quantity: quantity,
                    unit: unit,
                    barcode: barcode.isEmpty ? nil : barcode,
                    okpd2: okpd2.isEmpty ? nil : okpd2,
                    warehouseId: warehouseId
                )
            }
        } catch {
            lastSaveError = error
            validationError = error.localizedDescription
        }
    }

    func clearValidationError() {
        validationError = nil
    }
}
