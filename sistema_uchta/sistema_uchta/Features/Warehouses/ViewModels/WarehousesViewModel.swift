//
//  WarehousesViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class WarehousesViewModel: ObservableObject {

    @Published var items: [WarehouseItem] = []
    @Published var errorMessage: String?
    @Published var selectedWarehouseId: UUID?
    @Published var showEditSheet = false

    private let repository = WarehouseListRepository()

    init() {
        loadWarehouses()
    }

    func loadWarehouses() {
        do {
            items = try repository.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteWarehouse(id: UUID) {
        do {
            try repository.delete(id: id)
            items.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openEdit(warehouse: WarehouseItem?) {
        selectedWarehouseId = warehouse?.id
        showEditSheet = true
    }

    func onWarehouseSaved() {
        showEditSheet = false
        selectedWarehouseId = nil
        loadWarehouses()
    }

    func clearError() { errorMessage = nil }
}
