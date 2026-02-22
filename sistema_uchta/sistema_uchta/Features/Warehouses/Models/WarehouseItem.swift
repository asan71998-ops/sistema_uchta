//
//  WarehouseItem.swift
//  sistema_uchta
//

import Foundation

struct WarehouseItem: Identifiable, Equatable {
    var id: UUID
    var name: String
    var address: String
    var createdAt: Date
    var updatedAt: Date

    static func from(_ entity: WarehouseEntity) -> WarehouseItem? {
        guard let id = entity.id, let name = entity.name else { return nil }
        return WarehouseItem(
            id: id,
            name: name,
            address: entity.address ?? "",
            createdAt: entity.createdAt ?? Date(),
            updatedAt: entity.updatedAt ?? Date()
        )
    }
}
