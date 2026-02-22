//
//  ClientsPlaceholderView.swift
//  sistema_uchta
//

import SwiftUI

struct ClientsPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.2")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(String(localized: "sidebar.clients"))
                .font(.title2)
            Text("Раздел «Клиенты» будет реализован по аналогии с «Товары».")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(String(localized: "sidebar.clients"))
    }
}
