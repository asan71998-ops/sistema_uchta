//
//  SalesPlaceholderView.swift
//  sistema_uchta
//

import SwiftUI

struct SalesPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "cart")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(String(localized: "sidebar.sales"))
                .font(.title2)
            Text("Раздел «Продажи» — создание документов, позиции, печать чека.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(String(localized: "sidebar.sales"))
    }
}
