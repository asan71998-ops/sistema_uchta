//
//  WarehouseViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class WarehouseViewModel: ObservableObject {

    @Published var operations: [WarehouseOperationItem] = []
    @Published var errorMessage: String?
    @Published var showOperationSheet = false
    @Published var operationType: String = "in"  // in, out, transfer

    private let repository = WarehouseRepository()
    private let productRepo = ProductRepository()

    var products: [ProductItem] { (try? productRepo.fetchAll()) ?? [] }

    init() {
        loadOperations()
    }

    func loadOperations() {
        do {
            operations = try repository.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func performReceipt(productId: UUID, quantity: Decimal, documentNumber: String, comment: String) {
        do {
            try repository.receipt(productId: productId, quantity: quantity, documentNumber: documentNumber, comment: comment)
            loadOperations()
            showOperationSheet = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func performWriteOff(productId: UUID, quantity: Decimal, documentNumber: String, comment: String) {
        do {
            try repository.writeOff(productId: productId, quantity: quantity, documentNumber: documentNumber, comment: comment)
            loadOperations()
            showOperationSheet = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func performTransfer(productId: UUID, quantity: Decimal, documentNumber: String, comment: String) {
        do {
            try repository.transfer(productId: productId, quantity: quantity, documentNumber: documentNumber, comment: comment)
            loadOperations()
            showOperationSheet = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() { errorMessage = nil }
}
