//
//  ReportsPlaceholderView.swift
//  sistema_uchta
//

import SwiftUI

struct ReportsPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(String(localized: "sidebar.reports"))
                .font(.title2)
            Text("Раздел «Отчёты» — продажи, остатки, прибыль, экспорт в PDF.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(String(localized: "sidebar.reports"))
    }
}
