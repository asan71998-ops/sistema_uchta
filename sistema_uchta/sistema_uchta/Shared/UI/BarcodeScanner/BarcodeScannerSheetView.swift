//
//  BarcodeScannerSheetView.swift
//  sistema_uchta
//

import SwiftUI

struct BarcodeScannerSheetView: View {

    var onScan: (String) -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(NSLocalizedString("barcode.scan_title", comment: ""))
                    .font(.headline)
                Spacer()
                Button(NSLocalizedString("common.cancel", comment: "")) {
                    onCancel()
                }
            }
            .padding()
            Text(NSLocalizedString("barcode.scan_hint", comment: ""))
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            BarcodeScannerView(onScan: onScan, onCancel: onCancel)
                .frame(minWidth: 400, minHeight: 300)
        }
        .frame(minWidth: 420, minHeight: 380)
    }
}
