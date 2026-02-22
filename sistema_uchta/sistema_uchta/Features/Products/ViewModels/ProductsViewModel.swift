//
//  ProductsViewModel.swift
//  sistema_uchta
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class ProductsViewModel: ObservableObject {

    @Published var items: [ProductItem] = []
    @Published var searchText: String = ""
    @Published var selectedCategory: String = ""
    @Published var categories: [String] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var selectedProductId: UUID?
    @Published var showEditSheet = false
    @Published var showHistorySheet = false
    @Published var showImportSheet = false
    @Published var historyItems: [ProductHistoryItem] = []
    @Published var importResult: (imported: Int, errors: [String])?

    private let repository = ProductRepository()
    private var loadTask: Task<Void, Never>?

    init() {
        loadCategories()
        loadProducts()
    }

    func loadProducts() {
        loadTask?.cancel()
        loadTask = Task {
            isLoading = true
            defer { isLoading = false }
            do {
                let cat = selectedCategory.isEmpty ? nil : selectedCategory
                items = try repository.fetchAll(search: searchText, category: cat)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func loadCategories() {
        do {
            categories = try repository.allCategories()
        } catch {
            categories = []
        }
    }

    func deleteProduct(id: UUID) {
        do {
            try repository.delete(id: id)
            items.removeAll { $0.id == id }
            loadCategories()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openEdit(product: ProductItem?) {
        selectedProductId = product?.id
        showEditSheet = true
    }

    func openHistory(productId: UUID) {
        selectedProductId = productId
        do {
            historyItems = try repository.history(productId: productId)
            showHistorySheet = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func onProductSaved() {
        showEditSheet = false
        selectedProductId = nil
        loadProducts()
        loadCategories()
    }

    func exportCSV() {
        let data = ProductCSVService.exportCSV(items: items)
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType.commaSeparatedText, UTType.plainText]
        panel.nameFieldStringValue = "products_\(formattedDate()).csv"
        panel.message = NSLocalizedString("products.export_csv", comment: "")
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            try? data.write(to: url)
        }
    }

    func importCSV() {
        showImportSheet = true
    }

    func performImport(from url: URL) {
        guard let data = try? Data(contentsOf: url) else {
            errorMessage = "Не удалось прочитать файл"
            return
        }
        let context = CoreDataStack.shared.newBackgroundContext()
        context.performAndWait {
            do {
                let result = try ProductCSVService.importCSV(data: data, context: context)
                try context.save()
                DispatchQueue.main.async {
                    self.importResult = result
                    self.loadProducts()
                    self.loadCategories()
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func clearError() { errorMessage = nil }
    func clearImportResult() { importResult = nil; showImportSheet = false }

    private func formattedDate() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd_HH-mm"
        return f.string(from: Date())
    }
}
