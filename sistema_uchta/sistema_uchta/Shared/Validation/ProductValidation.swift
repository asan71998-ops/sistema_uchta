//
//  ProductValidation.swift
//  sistema_uchta
//

import Foundation

struct ProductValidationError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

enum ProductValidator {

    static func validate(
        name: String?,
        sku: String?,
        purchasePrice: Decimal?,
        salePrice: Decimal?,
        quantity: Decimal?
    ) -> Error? {
        let name = (name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            return ProductValidationError(message: NSLocalizedString("product.error.name_required", comment: ""))
        }
        if let p = purchasePrice, p < 0 {
            return ProductValidationError(message: NSLocalizedString("product.error.purchase_negative", comment: ""))
        }
        if let p = salePrice, p < 0 {
            return ProductValidationError(message: NSLocalizedString("product.error.sale_negative", comment: ""))
        }
        if let q = quantity, q < 0 {
            return ProductValidationError(message: NSLocalizedString("product.error.quantity_negative", comment: ""))
        }
        return nil
    }
}
