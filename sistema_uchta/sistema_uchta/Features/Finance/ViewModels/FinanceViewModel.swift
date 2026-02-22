//
//  FinanceViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI

@MainActor
final class FinanceViewModel: ObservableObject {

    @Published var entries: [FinancialEntryItem] = []
    @Published var dateFrom: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @Published var dateTo: Date = Date()
    @Published var errorMessage: String?
    @Published var showAddSheet = false
    @Published var addAsIncome: Bool = true

    private let repository = FinancialRepository()

    init() {
        loadEntries()
    }

    func loadEntries() {
        do {
            entries = try repository.fetchAll(from: dateFrom, to: dateTo)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addEntry(amount: Decimal, date: Date, comment: String) {
        do {
            if addAsIncome {
                try repository.addIncome(amount: amount, date: date, comment: comment)
            } else {
                try repository.addExpense(amount: amount, date: date, comment: comment)
            }
            loadEntries()
            showAddSheet = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(id: UUID) {
        do {
            try repository.delete(id: id)
            entries.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var chartData: (income: Decimal, expense: Decimal) {
        (try? repository.totals(from: dateFrom, to: dateTo)) ?? (0, 0)
    }

    func clearError() { errorMessage = nil }
}
