//
//  SalesViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class SalesViewModel: ObservableObject {

    @Published var documents: [SaleDocumentSummary] = []
    @Published var errorMessage: String?
    @Published var selectedDocumentId: UUID?
    @Published var showEditSheet = false
    @Published var showPrintSheet = false

    private let repository = SaleRepository()
    private let productRepo = ProductRepository()
    private let customerRepo = CustomerRepository()

    var products: [ProductItem] { (try? productRepo.fetchAll()) ?? [] }
    var customers: [CustomerItem] { (try? customerRepo.fetchAll()) ?? [] }

    init() {
        loadDocuments()
    }

    func loadDocuments() {
        do {
            documents = try repository.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openNew() {
        selectedDocumentId = nil
        showEditSheet = true
    }

    func openEdit(id: UUID) {
        selectedDocumentId = id
        showEditSheet = true
    }

    func post(id: UUID) {
        do {
            try repository.postDocument(id: id)
            loadDocuments()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func cancel(id: UUID) {
        do {
            try repository.cancelDocument(id: id)
            loadDocuments()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteDraft(id: UUID) {
        do {
            try repository.deleteDraft(id: id)
            documents.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func printReceipt(id: UUID) {
        selectedDocumentId = id
        showPrintSheet = true
    }

    func clearError() { errorMessage = nil }
}
