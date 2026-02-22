//
//  WarehouseFormViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class WarehouseFormViewModel: ObservableObject {

    @Published var name: String = ""
    @Published var address: String = ""
    @Published var validationError: String?

    private let warehouseId: UUID?
    private let repository = WarehouseListRepository()
    private var loaded = false

    init(warehouseId: UUID?) {
        self.warehouseId = warehouseId
    }

    func loadIfNeeded() {
        guard !loaded, let id = warehouseId else { loaded = true; return }
        loaded = true
        guard let entity = try? repository.fetch(by: id) else { return }
        name = entity.name ?? ""
        address = entity.address ?? ""
    }

    func save() {
        validationError = nil
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if n.isEmpty {
            validationError = NSLocalizedString("warehouse.error.name_required", comment: "")
            return
        }
        do {
            if let id = warehouseId {
                _ = try repository.update(id: id, name: n, address: address)
            } else {
                _ = try repository.create(name: n, address: address)
            }
        } catch {
            validationError = error.localizedDescription
        }
    }
}
