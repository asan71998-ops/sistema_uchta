//
//  WarehousePlaceholderView.swift
//  sistema_uchta
//

import SwiftUI

struct WarehousePlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "building.2")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(String(localized: "sidebar.warehouse"))
                .font(.title2)
            Text("Раздел «Склад» — приход, списание, перемещение.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(String(localized: "sidebar.warehouse"))
    }
}
