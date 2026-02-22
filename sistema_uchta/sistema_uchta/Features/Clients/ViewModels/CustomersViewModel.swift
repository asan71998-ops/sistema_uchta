//
//  CustomersViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class CustomersViewModel: ObservableObject {

    @Published var items: [CustomerItem] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?
    @Published var selectedCustomerId: UUID?
    @Published var showEditSheet = false
    @Published var showHistorySheet = false
    @Published var purchaseHistory: [CustomerPurchaseRecord] = []

    private let repository = CustomerRepository()

    init() {
        loadCustomers()
    }

    func loadCustomers() {
        do {
            items = try repository.fetchAll(search: searchText)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteCustomer(id: UUID) {
        do {
            try repository.delete(id: id)
            items.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openEdit(customer: CustomerItem?) {
        selectedCustomerId = customer?.id
        showEditSheet = true
    }

    func openHistory(customerId: UUID) {
        selectedCustomerId = customerId
        do {
            purchaseHistory = try repository.purchaseHistory(customerId: customerId)
            showHistorySheet = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func onCustomerSaved() {
        showEditSheet = false
        selectedCustomerId = nil
        loadCustomers()
    }

    func clearError() { errorMessage = nil }
}
