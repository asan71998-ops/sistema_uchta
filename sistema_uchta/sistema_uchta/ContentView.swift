//
//  ContentView.swift
//  sistema_uchta
//
//  Основной контейнер: Sidebar + детальный контент.
//

import SwiftUI

enum SidebarSection: String, CaseIterable, Identifiable {
    case products
    case clients
    case sales
    case warehouse
    case warehouses
    case finance
    case reports

    var id: String { rawValue }

    var title: String {
        switch self {
        case .products: return String(localized: "sidebar.products")
        case .clients: return String(localized: "sidebar.clients")
        case .sales: return String(localized: "sidebar.sales")
        case .warehouse: return String(localized: "sidebar.warehouse")
        case .warehouses: return String(localized: "sidebar.warehouses")
        case .finance: return String(localized: "sidebar.finance")
        case .reports: return String(localized: "sidebar.reports")
        }
    }

    var icon: String {
        switch self {
        case .products: return "cube.box"
        case .clients: return "person.2"
        case .sales: return "cart"
        case .warehouse: return "building.2"
        case .warehouses: return "archivebox"
        case .finance: return "rublesign.circle"
        case .reports: return "chart.bar.doc.horizontal"
        }
    }
}

struct ContentView: View {
    @State private var selection: SidebarSection? = .products

    var body: some View {
        NavigationSplitView {
            List(SidebarSection.allCases, selection: $selection) { section in
                NavigationLink(value: section) {
                    Label(section.title, systemImage: section.icon)
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 280)
        } detail: {
            Group {
                switch selection {
                case .products:
                    ProductsListView()
                case .clients:
                    ClientsListView()
                case .sales:
                    SalesListView()
                case .warehouse:
                    WarehouseListView()
                case .warehouses:
                    WarehousesListView()
                case .finance:
                    FinanceListView()
                case .reports:
                    ReportsListView()
                case .none:
                    Text("Выберите раздел")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(minWidth: 600, minHeight: 400)
        }
    }
}
