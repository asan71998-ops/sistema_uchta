//
//  ProductImportView.swift
//  sistema_uchta
//

import SwiftUI
import UniformTypeIdentifiers

struct ProductImportView: View {
    let onSelect: (URL) -> Void
    let result: (imported: Int, errors: [String])?
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(NSLocalizedString("products.import_csv", comment: ""))
                    .font(.headline)
                Spacer()
                Button(NSLocalizedString("product.cancel", comment: "")) { onDismiss() }
            }
            if let res = result {
                Text("Импортировано: \(res.imported)")
                    .foregroundStyle(.secondary)
                if !res.errors.isEmpty {
                    Text("Ошибки (\(res.errors.count)):")
                        .font(.subheadline.weight(.medium))
                    ScrollView {
                        Text(res.errors.joined(separator: "\n"))
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 120)
                }
                Button("Закрыть") { onDismiss() }
            } else {
                Button("Выбрать CSV-файл") {
                    let panel = NSOpenPanel()
                    panel.allowedContentTypes = [.commaSeparatedText, .plainText]
                    panel.canChooseDirectories = false
                    panel.canChooseFiles = true
                    panel.begin { response in
                        if response == .OK, let url = panel.url {
                            onSelect(url)
                        }
                    }
                }
            }
        }
        .padding(24)
        .frame(minWidth: 400, minHeight: 200)
    }
}
