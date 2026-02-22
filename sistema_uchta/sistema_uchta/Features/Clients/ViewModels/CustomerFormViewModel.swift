//
//  CustomerFormViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class CustomerFormViewModel: ObservableObject {

    @Published var name: String = ""
    @Published var phone: String = ""
    @Published var email: String = ""
    @Published var inn: String = ""
    @Published var address: String = ""
    @Published var validationError: String?

    private let customerId: UUID?
    private let repository = CustomerRepository()
    private var loaded = false

    init(customerId: UUID?) {
        self.customerId = customerId
    }

    func loadIfNeeded() {
        guard !loaded, let id = customerId else { loaded = true; return }
        loaded = true
        guard let entity = try? repository.fetch(by: id) else { return }
        name = entity.name ?? ""
        phone = entity.phone ?? ""
        email = entity.email ?? ""
        inn = entity.inn ?? ""
        address = entity.address ?? ""
    }

    func save() {
        validationError = nil
        if let err = CustomerValidator.validate(name: name) {
            validationError = err.localizedDescription
            return
        }
        do {
            if let id = customerId {
                _ = try repository.update(id: id, name: name, phone: phone, email: email, inn: inn, address: address)
            } else {
                _ = try repository.create(name: name, phone: phone, email: email, inn: inn, address: address)
            }
        } catch {
            validationError = error.localizedDescription
        }
    }
}
