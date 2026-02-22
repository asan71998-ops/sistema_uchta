//
//  FinancePlaceholderView.swift
//  sistema_uchta
//

import SwiftUI

struct FinancePlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "rublesign.circle")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(String(localized: "sidebar.finance"))
                .font(.title2)
            Text("Раздел «Финансы» — доходы, расходы, аналитика.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(String(localized: "sidebar.finance"))
    }
}
