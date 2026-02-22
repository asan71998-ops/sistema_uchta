//
//  CustomerValidation.swift
//  sistema_uchta
//

import Foundation

struct CustomerValidationError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

enum CustomerValidator {
    static func validate(name: String?) -> Error? {
        let name = (name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            return CustomerValidationError(message: NSLocalizedString("customer.error.name_required", comment: ""))
        }
        return nil
    }
}
