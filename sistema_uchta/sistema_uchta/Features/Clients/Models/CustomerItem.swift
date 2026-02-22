//
//  CustomerItem.swift
//  sistema_uchta
//

import Foundation

struct CustomerItem: Identifiable, Equatable {
    var id: UUID
    var name: String
    var phone: String
    var email: String
    var inn: String
    var address: String
    var createdAt: Date
    var updatedAt: Date

    static func from(_ entity: CustomerEntity) -> CustomerItem? {
        guard let id = entity.id, let name = entity.name else { return nil }
        return CustomerItem(
            id: id,
            name: name,
            phone: entity.phone ?? "",
            email: entity.email ?? "",
            inn: entity.inn ?? "",
            address: entity.address ?? "",
            createdAt: entity.createdAt ?? Date(),
            updatedAt: entity.updatedAt ?? Date()
        )
    }
}
